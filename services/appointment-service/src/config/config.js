// appointment-service/src/config/config.js
require('dotenv').config();

module.exports = {
  env: process.env.NODE_ENV || 'development',
  port: process.env.PORT || 3001,
  
  mongo: {
    url: process.env.MONGODB_URI || 'mongodb://localhost:27017/appointment-service',
    options: {
      useNewUrlParser: true,
      useUnifiedTopology: true
    }
  },
  
  rabbitmq: {
    url: process.env.RABBITMQ_URL || 'amqp://localhost'
  },
  
  jwt: {
    secret: process.env.JWT_SECRET || 'your-secret-key',
    expiresIn: process.env.JWT_EXPIRES_IN || '1d'
  },
  
  email: {
    service: process.env.EMAIL_SERVICE || 'gmail',
    auth: {
      user: process.env.EMAIL_USER || '',
      pass: process.env.EMAIL_PASSWORD || ''
    },
    enabled: !!process.env.EMAIL_USER
  },
  
  logs: {
    level: process.env.LOG_LEVEL || 'info'
  },
  
  // Daily cron job for appointment reminders (default: 8:00 AM)
  reminderCron: process.env.REMINDER_CRON || '0 8 * * *'
};