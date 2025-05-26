// appointment-service/src/config/rabbitmq.js
const amqp = require('amqplib');
const config = require('./config');
const logger = require('./logger');

// Define queue names
const QUEUES = config.rabbitmq.queues;

let channel, connection;
let isConnected = false;
let connectionPromise = null;

/**
 * Check if connected to RabbitMQ
 * @returns {Boolean} Connection status
 */
function isConnectedToRabbitMQ() {
  return isConnected && channel && connection;
}

/**
 * Connect to RabbitMQ
 * @returns {Promise} Connection promise
 */
async function connect() {
  if (isConnected) return Promise.resolve();
  
  // Prevent multiple simultaneous connection attempts
  if (connectionPromise) {
    return connectionPromise;
  }
  
  connectionPromise = _connect();
  try {
    await connectionPromise;
    return connectionPromise;
  } finally {
    connectionPromise = null;
  }
}

/**
 * Internal connect function with retry
 * @param {Number} retries - Number of retries
 * @param {Number} delay - Delay between retries in ms
 * @returns {Promise} - Connection promise
 */
async function _connect(retries = 5, delay = 5000) {
  let attempt = 0;
  
  while (attempt <= retries) {
    try {
      connection = await amqp.connect(config.rabbitmq.url);
      
      // Handle connection errors
      connection.on('error', (err) => {
        logger.error('RabbitMQ connection error:', err.message);
        isConnected = false;
      });
      
      connection.on('close', () => {
        logger.warn('RabbitMQ connection closed');
        isConnected = false;
        
        // Attempt to reconnect after delay
        setTimeout(() => {
          logger.info('Attempting to reconnect to RabbitMQ...');
          connect().catch(err => {
            logger.error('Failed to reconnect to RabbitMQ:', err.message);
          });
        }, delay);
      });
      
      channel = await connection.createChannel();
      
      // Assert queues
      await channel.assertQueue(QUEUES.authTokens, { durable: true });
      await channel.assertQueue(QUEUES.appointmentCreated, { durable: true });
      await channel.assertQueue(QUEUES.appointmentUpdated, { durable: true });
      await channel.assertQueue(QUEUES.appointmentCancelled, { durable: true });
      
      // Create exchange
      await channel.assertExchange(config.rabbitmq.exchangeName, 'topic', { durable: true });
      
      logger.info('✅ Connected to RabbitMQ');
      isConnected = true;
      return true;
    } catch (error) {
      attempt++;
      
      if (attempt > retries) {
        logger.error('❌ Failed to connect to RabbitMQ after multiple attempts:', error.message);
        throw error;
      }
      
      logger.warn(`RabbitMQ connection attempt ${attempt} failed. Retrying in ${delay}ms...`);
      await new Promise(resolve => setTimeout(resolve, delay));
    }
  }
}

/**
 * Publish message to a queue
 * @param {String} queue - Queue name
 * @param {Object} message - Message to publish
 * @returns {Promise} - Publish result
 */
async function publish(queue, message) {
  if (!isConnected) await connect();
  
  try {
    return channel.sendToQueue(
      queue, 
      Buffer.from(JSON.stringify(message)), 
      { persistent: true }
    );
  } catch (error) {
    logger.error(`Error publishing to queue ${queue}:`, error.message);
    
    // Try to reconnect
    await connect();
    
    // Retry once after reconnecting
    return channel.sendToQueue(
      queue, 
      Buffer.from(JSON.stringify(message)), 
      { persistent: true }
    );
  }
}

/**
 * Publish message to an exchange
 * @param {String} routingKey - Routing key
 * @param {Object} message - Message to publish
 * @returns {Promise} - Publish result
 */
async function publishToExchange(routingKey, message) {
  if (!isConnected) await connect();
  
  try {
    return channel.publish(
      config.rabbitmq.exchangeName,
      routingKey,
      Buffer.from(JSON.stringify(message)),
      { persistent: true }
    );
  } catch (error) {
    logger.error(`Error publishing to exchange with routing key ${routingKey}:`, error.message);
    
    // Try to reconnect
    await connect();
    
    // Retry once after reconnecting
    return channel.publish(
      config.rabbitmq.exchangeName,
      routingKey,
      Buffer.from(JSON.stringify(message)),
      { persistent: true }
    );
  }
}

/**
 * Consume messages from a queue
 * @param {String} queue - Queue name
 * @param {Function} callback - Callback function
 * @returns {Promise} - Consumer tag
 */
async function consume(queue, callback) {
  if (!isConnected) await connect();
  
  try {
    await channel.assertQueue(queue, { durable: true });
    
    return channel.consume(queue, (msg) => {
      if (msg) {
        try {
          const content = JSON.parse(msg.content.toString());
          callback(content);
          channel.ack(msg);
        } catch (error) {
          logger.error(`Error processing message from ${queue}:`, error);
          // Negative acknowledge with requeue
          channel.nack(msg, false, true);
        }
      }
    });
  } catch (error) {
    logger.error(`Error setting up consumer for queue ${queue}:`, error.message);
    
    // Try to reconnect
    await connect();
    
    // Retry once after reconnecting
    await channel.assertQueue(queue, { durable: true });
    
    return channel.consume(queue, (msg) => {
      if (msg) {
        try {
          const content = JSON.parse(msg.content.toString());
          callback(content);
          channel.ack(msg);
        } catch (error) {
          logger.error(`Error processing message from ${queue}:`, error);
          // Negative acknowledge with requeue
          channel.nack(msg, false, true);
        }
      }
    });
  }
}

/**
 * Close connection
 * @returns {Promise} - Close result
 */
async function close() {
  if (channel) await channel.close();
  if (connection) await connection.close();
  isConnected = false;
}

module.exports = {
  connect,
  publish,
  publishToExchange,
  consume,
  close,
  isConnected: isConnectedToRabbitMQ,
  QUEUES: config.rabbitmq.queues // Export the QUEUES object
};