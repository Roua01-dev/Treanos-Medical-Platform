// appointment-service/src/config/rabbitmq.js
const amqplib = require('amqplib');
const config = require('./config');
const logger = require('./logger');

// Exchange and queue names
const EXCHANGE = 'healthcare';
const QUEUES = {
  APPOINTMENT_CREATED: 'appointment.created',
  APPOINTMENT_UPDATED: 'appointment.updated',
  APPOINTMENT_CANCELLED: 'appointment.cancelled',
  APPOINTMENT_STATUS_CHANGED: 'appointment.status.changed',
  WAITING_ROOM_UPDATES: 'waitingroom.updates'
};

let connection = null;
let channel = null;

/**
 * Connect to RabbitMQ and setup channels
 */
async function connect() {
  try {
    connection = await amqplib.connect(config.rabbitmq.url);
    channel = await connection.createChannel();
    
    // Setup exchange
    await channel.assertExchange(EXCHANGE, 'direct', { durable: true });
    
    // Setup queues and bind to exchange
    await channel.assertQueue(QUEUES.APPOINTMENT_CREATED, { durable: true });
    await channel.assertQueue(QUEUES.APPOINTMENT_UPDATED, { durable: true });
    await channel.assertQueue(QUEUES.APPOINTMENT_CANCELLED, { durable: true });
    await channel.assertQueue(QUEUES.APPOINTMENT_STATUS_CHANGED, { durable: true });
    await channel.assertQueue(QUEUES.WAITING_ROOM_UPDATES, { durable: true });
    
    await channel.bindQueue(QUEUES.APPOINTMENT_CREATED, EXCHANGE, QUEUES.APPOINTMENT_CREATED);
    await channel.bindQueue(QUEUES.APPOINTMENT_UPDATED, EXCHANGE, QUEUES.APPOINTMENT_UPDATED);
    await channel.bindQueue(QUEUES.APPOINTMENT_CANCELLED, EXCHANGE, QUEUES.APPOINTMENT_CANCELLED);
    await channel.bindQueue(QUEUES.APPOINTMENT_STATUS_CHANGED, EXCHANGE, QUEUES.APPOINTMENT_STATUS_CHANGED);
    await channel.bindQueue(QUEUES.WAITING_ROOM_UPDATES, EXCHANGE, QUEUES.WAITING_ROOM_UPDATES);
    
    // Setup consumer for waiting room updates
    await consumeWaitingRoomUpdates();
    
    logger.info('RabbitMQ connected successfully');
    return channel;
  } catch (error) {
    logger.error('RabbitMQ connection error:', error);
    throw error;
  }
}

/**
 * Publish message to a queue
 * @param {string} queue - Queue name
 * @param {Object} data - Message data
 */
async function publish(queue, data) {
  if (!channel) {
    throw new Error('RabbitMQ channel not initialized');
  }
  
  try {
    await channel.publish(
      EXCHANGE,
      queue,
      Buffer.from(JSON.stringify(data)),
      { persistent: true }
    );
    logger.debug(`Published message to ${queue}`);
    return true;
  } catch (error) {
    logger.error(`Error publishing to queue ${queue}:`, error);
    return false;
  }
}

/**
 * Setup consumer for waiting room updates
 */
async function consumeWaitingRoomUpdates() {
  await channel.consume(
    QUEUES.WAITING_ROOM_UPDATES,
    async (message) => {
      if (message) {
        try {
          const content = JSON.parse(message.content.toString());
          logger.debug(`Received message from ${QUEUES.WAITING_ROOM_UPDATES}:`, content);
          
          // Process the message
          const appointmentService = require('../services/appointmentService');
          await appointmentService.handleWaitingRoomUpdate(content);
          
          // Acknowledge the message
          channel.ack(message);
        } catch (error) {
          logger.error('Error processing waiting room update:', error);
          // Negative acknowledge the message to requeue
          channel.nack(message, false, true);
        }
      }
    },
    { noAck: false }
  );
}

/**
 * Close RabbitMQ connection
 */
async function close() {
  if (channel) await channel.close();
  if (connection) await connection.close();
  logger.info('RabbitMQ connection closed');
}

module.exports = {
  connect,
  publish,
  close,
  QUEUES
};