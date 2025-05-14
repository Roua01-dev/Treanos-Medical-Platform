// utils/logger.js
const LogEntry = require('../models/LogEntry');

// Create logger utility
const logger = {
  /**
   * Log authentication events
   * @param {String} eventType - Type of event (LOGIN, REGISTER, etc.)
   * @param {Object} user - User object or userId
   * @param {String} message - Log message
   * @param {Object} req - Express request object (optional)
   * @param {Object} metadata - Additional metadata (optional)
   */
  auth: async (eventType, user, message, req = null, metadata = {}) => {
    try {
      const userId = user?._id || user;
      
      const logData = {
        eventType,
        message,
        userId,
        metadata
      };
      
      // Add IP and user agent if request is provided
      if (req) {
        logData.ipAddress = req.ip || req.connection.remoteAddress;
        logData.userAgent = req.headers['user-agent'];
      }
      
      await LogEntry.create(logData);
    } catch (error) {
      console.error('Logging failed:', error.message);
    }
  },
  
  /**
   * Log user management events
   * @param {String} eventType - Type of event (USER_CREATED, USER_UPDATED, etc.)
   * @param {Object} admin - Admin performing the action
   * @param {Object} targetUser - Target user
   * @param {String} message - Log message
   * @param {Object} req - Express request object (optional)
   * @param {Object} metadata - Additional metadata (optional)
   */
  user: async (eventType, admin, targetUser, message, req = null, metadata = {}) => {
    try {
      const adminId = admin?._id || admin;
      const targetId = targetUser?._id || targetUser;
      
      const logData = {
        eventType,
        userId: adminId,
        targetId,
        message,
        metadata
      };
      
      // Add IP and user agent if request is provided
      if (req) {
        logData.ipAddress = req.ip || req.connection.remoteAddress;
        logData.userAgent = req.headers['user-agent'];
      }
      
      await LogEntry.create(logData);
    } catch (error) {
      console.error('User logging failed:', error.message);
    }
  },
  
  /**
   * Log role management events
   * @param {String} eventType - Type of event (ROLE_CREATED, PERMISSION_GRANTED, etc.)
   * @param {Object} admin - Admin performing the action
   * @param {String} roleName - Role name
   * @param {String} message - Log message
   * @param {Object} req - Express request object (optional)
   * @param {Object} metadata - Additional metadata (optional)
   */
  role: async (eventType, admin, roleName, message, req = null, metadata = {}) => {
    try {
      const adminId = admin?._id || admin;
      
      const logData = {
        eventType,
        userId: adminId,
        message,
        metadata: {
          ...metadata,
          roleName
        }
      };
      
      // Add IP and user agent if request is provided
      if (req) {
        logData.ipAddress = req.ip || req.connection.remoteAddress;
        logData.userAgent = req.headers['user-agent'];
      }
      
      await LogEntry.create(logData);
    } catch (error) {
      console.error('Role logging failed:', error.message);
    }
  }
};

module.exports = logger;