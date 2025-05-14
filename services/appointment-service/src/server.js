// src/server.js
const express = require('express');
const cors = require('cors');
const cron = require('node-cron');
const config = require('./config/config');
const logger = require('./config/logger');
const { connectDB, disconnectDB } = require('./config/db');
const rabbitmq = require('./config/rabbitmq');
const appointmentRoutes = require('./routes/appointmentRoutes');
const appointmentService = require('./services/appointmentService');

// Initialize Express app
const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// Request logging middleware
app.use((req, res, next) => {
  logger.info(`${req.method} ${req.url}`);
  next();
});

// Routes
app.use('/api/appointments', appointmentRoutes);

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    service: 'appointment-service',
    status: 'healthy',
    timestamp: new Date()
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  logger.error('Unhandled error:', err);
  
  res.status(500).json({
    success: false,
    message: 'Internal server error',
    error: config.env === 'development' ? err.message : undefined
  });
});

// Connect to MongoDB and start server
async function startServer() {
  try {
    // Connect to MongoDB
    await connectDB();
    
    // Connect to RabbitMQ
    await rabbitmq.connect();
    logger.info('Connected to RabbitMQ');
    
    // Schedule appointment reminders using cron
    cron.schedule(config.reminderCron, async () => {
      logger.info('Running appointment reminder scheduler');
      try {
        const result = await appointmentService.scheduleReminders();
        logger.info(`Scheduled ${result.sent} appointment reminders`);
      } catch (error) {
        logger.error('Error scheduling reminders:', error);
      }
    });
    
    // Start server
    const server = app.listen(config.port, () => {
      logger.info(`Appointment service running on port ${config.port}`);
    });
    
    // Graceful shutdown
    const gracefulShutdown = async () => {
      logger.info('Received shutdown signal, closing connections...');
      
      // Close server
      server.close(() => {
        logger.info('HTTP server closed');
      });
      
      // Close RabbitMQ connection
      await rabbitmq.close();
      
      // Close MongoDB connection
      await disconnectDB();
      
      process.exit(0);
    };
    
    // Listen for termination signals
    process.on('SIGTERM', gracefulShutdown);
    process.on('SIGINT', gracefulShutdown);
    
  } catch (error) {
    logger.error('Failed to start server:', error);
    process.exit(1);
  }
}

// Start the server
startServer();

// For testing
module.exports = app;