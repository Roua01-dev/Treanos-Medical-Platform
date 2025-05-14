// utils/rabbitmq.js
const amqp = require('amqplib');

class RabbitMQ {
  constructor() {
    this.connection = null;
    this.channel = null;
    this.connected = false;
    this.retryCount = 0;
    this.maxRetries = 5;
  }

  async connect() {
    if (this.connected) return;
    
    try {
      // Get connection string from environment with fallback
      const connectionString = process.env.RABBITMQ_URL || 'amqp://localhost';
      this.connection = await amqp.connect(connectionString);
      
      // Handle connection errors and reconnect
      this.connection.on('error', (err) => {
        console.error('RabbitMQ connection error:', err.message);
        this.connected = false;
        this.reconnect();
      });
      
      this.connection.on('close', () => {
        console.log('RabbitMQ connection closed');
        this.connected = false;
        this.reconnect();
      });
      
      // Create channel
      this.channel = await this.connection.createChannel();
      
      // Set up exchanges
      await this.channel.assertExchange('auth-events', 'topic', { durable: true });
      await this.channel.assertExchange('service-events', 'topic', { durable: true });
      
      // Set up queues
      await this.channel.assertQueue('auth-service', { durable: true });
      await this.channel.assertQueue('token-events', { durable: true });
      
      // Bind queues to exchanges
      await this.channel.bindQueue('auth-service', 'service-events', 'auth.*');
      await this.channel.bindQueue('token-events', 'auth-events', 'token.*');
      
      this.connected = true;
      this.retryCount = 0;
      console.log('✅ Connected to RabbitMQ');
    } catch (error) {
      console.error('❌ RabbitMQ connection failed:', error.message);
      this.connected = false;
      this.reconnect();
    }
  }

  async reconnect() {
    if (this.retryCount >= this.maxRetries) {
      console.error(`Failed to reconnect to RabbitMQ after ${this.maxRetries} attempts`);
      return;
    }
    
    this.retryCount++;
    
    // Exponential backoff
    const delay = Math.min(1000 * Math.pow(2, this.retryCount - 1), 30000);
    console.log(`Attempting to reconnect to RabbitMQ in ${delay}ms...`);
    
    setTimeout(async () => {
      await this.connect();
    }, delay);
  }

  async publish(exchange, message, routingKey = '') {
    try {
      if (!this.connected) await this.connect();
      
      // Add timestamp if not present
      if (!message.timestamp) {
        message.timestamp = new Date().toISOString();
      }
      
      return this.channel.publish(
        exchange, 
        routingKey, 
        Buffer.from(JSON.stringify(message)),
        { persistent: true, contentType: 'application/json' }
      );
    } catch (error) {
      console.error('RabbitMQ publish error:', error.message);
      throw error;
    }
  }

  async consume(queue, callback) {
    try {
      if (!this.connected) await this.connect();
      
      return this.channel.consume(queue, (msg) => {
        if (msg) {
          const content = JSON.parse(msg.content.toString());
          callback(content);
          this.channel.ack(msg);
        }
      });
    } catch (error) {
      console.error('RabbitMQ consume error:', error.message);
      throw error;
    }
  }
  
  // Method for communication with other microservices
  async sendToService(serviceName, messageType, data) {
    return this.publish('service-events', {
      type: messageType,
      service: 'auth-service',
      target: serviceName,
      data
    }, `${serviceName}.${messageType}`);
  }
  
  // Specifically for token distribution to other services
  async distributeToken(userId, tokenData) {
    return this.publish('auth-events', {
      type: 'token.issued',
      data: {
        userId,
        tokenData
      }
    }, 'token.issued');
  }
}

// Create singleton instance
const rabbitMQInstance = new RabbitMQ();

module.exports = { rabbitMQ: rabbitMQInstance };