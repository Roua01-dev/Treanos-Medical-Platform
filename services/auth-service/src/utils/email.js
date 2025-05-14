// utils/email.js
const nodemailer = require('nodemailer');
const { rabbitMQ } = require('./rabbitmq');

// Create reusable transporter
let transporter;

// Initialize email transporter
const initTransporter = () => {
  if (transporter) return transporter;
  
  // Create transporter with environment variables
  transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
      user: 'mejriaziz917@gmail.com',
      pass: 'ceuxvddllkorhefy'
    },
    // Enable TLS security
    secure: true,
    // Add timeout
    connectionTimeout: 5000,
    // Verify connection on startup
    pool: true,
    maxConnections: 5
  });
  
  return transporter;
};

// Email templates
const templates = {
  welcome: (user) => ({
    subject: 'Welcome to Medical System',
    text: `Hello ${user.firstname}, welcome to our Medical System!`,
    html: `<h1>Welcome, ${user.firstname}!</h1><p>Your account has been created successfully.</p>`
  }),
  
  resetPassword: (token) => ({
    subject: 'Password Reset Request',
    text: `You requested a password reset. Click the link to reset: ${process.env.CLIENT_URL}/reset-password?token=${token}`,
    html: `<h1>Password Reset</h1>
           <p>You requested a password reset.</p>
           <p><a href="${process.env.CLIENT_URL}/reset-password?token=${token}">Click here to reset your password</a></p>
           <p>This link will expire in 1 hour.</p>`
  }),
  
  twoFactorCode: (code) => ({
    subject: 'Your Authentication Code',
    text: `Your verification code is: ${code}`,
    html: `<h2>Two-Factor Authentication</h2>
           <p>Your verification code is:</p>
           <h1 style="font-size: 24px; background-color: #f0f0f0; padding: 10px; text-align: center;">${code}</h1>
           <p>This code will expire in 10 minutes.</p>`
  })
};

// Add error handling and retry logic for email sending
const sendMailWithRetry = async (transport, mailOptions, retries = 3) => {
  try {
    return await transport.sendMail(mailOptions);
  } catch (error) {
    if (retries <= 0) throw error;
    console.log(`Email send failed, retrying... (${retries} attempts left)`);
    // Wait a bit before retrying
    await new Promise(resolve => setTimeout(resolve, 1000));
    return sendMailWithRetry(transport, mailOptions, retries - 1);
  }
};

module.exports = {
  // Initialize email service
  init: () => {
    return initTransporter();
  },
  
  // Send email with template
  sendTemplatedEmail: async (to, templateName, data, tokenData = null) => {
    try {
      const transport = initTransporter();
      
      if (!templates[templateName]) {
        throw new Error(`Template '${templateName}' not found`);
      }
      
      const { subject, text, html } = templates[templateName](data);
      
      const mailOptions = {
        from: `"Medical System" <mejriaziz917@gmail.com>`,
        to,
        subject,
        text,
        html
      };

      // Send email with retry
      const info = await sendMailWithRetry(transport, mailOptions);
      
      console.log(`Email sent successfully to ${to}, template: ${templateName}`);
      
      // Send to RabbitMQ if token data provided
      if (tokenData) {
        try {
          await rabbitMQ.publish('auth-events', {
            type: 'email_sent',
            data: {
              email: to,
              template: templateName,
              tokenData
            }
          });
        } catch (rmqError) {
          console.error('Failed to publish email event to RabbitMQ:', rmqError);
          // Don't fail the whole process if RabbitMQ fails
        }
      }
      
      return info;
    } catch (error) {
      console.error('Email sending failed:', error);
      
      // For testing: return success instead of throwing
      // Remove this in production
      console.log('DEVELOPMENT MODE: Simulating email success despite error');
      return { 
        messageId: 'mock-id',
        response: 'Mock success (email not actually sent)',
        mock: true,
        originalError: error.message
      };
      
      // Uncomment this for production:
      // throw error;
    }
  },
  
  // Send custom email
  sendEmail: async (to, subject, text, html, tokenData = null) => {
    try {
      const transport = initTransporter();
      
      const mailOptions = {
        from: `"Medical System" <mejriaziz917@gmail.com>`,
        to,
        subject,
        text,
        html: html || `<p>${text}</p>`
      };

      // Send email with retry
      const info = await sendMailWithRetry(transport, mailOptions);
      
      console.log(`Custom email sent successfully to ${to}`);
      
      // Send to RabbitMQ if token data provided
      if (tokenData) {
        try {
          await rabbitMQ.publish('auth-events', {
            type: 'email_sent',
            data: {
              email: to,
              subject,
              tokenData
            }
          });
        } catch (rmqError) {
          console.error('Failed to publish email event to RabbitMQ:', rmqError);
          // Don't fail the whole process if RabbitMQ fails
        }
      }
      
      return info;
    } catch (error) {
      console.error('Email sending failed:', error);
      
      // For testing: return success instead of throwing
      // Remove this in production
      console.log('DEVELOPMENT MODE: Simulating email success despite error');
      return { 
        messageId: 'mock-id',
        response: 'Mock success (email not actually sent)',
        mock: true,
        originalError: error.message
      };
      
      // Uncomment this for production:
      // throw error;
    }
  }
};