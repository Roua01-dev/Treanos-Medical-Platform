const amqp = require('amqplib');
require('dotenv').config();

let channel, connection;

async function connectRabbitMQ() {
  try {
    connection = await amqp.connect(process.env.RABBITMQ_URL);
    channel = await connection.createChannel();
    console.log('✅ Connected to RabbitMQ');
  } catch (error) {
    console.error('❌ RabbitMQ connection error:', error.message);
    throw error;
  }
}

async function sendMessage(queueName, message) {
  if (!channel) await connectRabbitMQ();
  await channel.assertQueue(queueName, { durable: true });
  channel.sendToQueue(queueName, Buffer.from(JSON.stringify(message)), { persistent: true });
}

module.exports = { connectRabbitMQ, sendMessage };