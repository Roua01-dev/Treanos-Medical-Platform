// appointment-service/src/middlewares/auth.js
const jwt = require('jsonwebtoken');
const config = require('../config/config');
const logger = require('../config/logger');

/**
 * Verify JWT token from request header
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Express next middleware function
 */
function verifyToken(req, res, next) {
  // Get token from header
  const token = req.header('x-auth-token') || req.header('authorization')?.replace('Bearer ', '');
  
  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Access denied. No token provided.'
    });
  }
  
  try {
    // Verify token
    const decoded = jwt.verify(token, config.jwt.secret);
    req.user = decoded;
    next();
  } catch (error) {
    logger.error('Token verification failed:', error.message);
    return res.status(401).json({
      success: false,
      message: 'Invalid token'
    });
  }
}

/**
 * Check if user is doctor
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Express next middleware function
 */
function isDoctor(req, res, next) {
  if (req.user && req.user.role === 'doctor') {
    return next();
  }
  
  return res.status(403).json({
    success: false,
    message: 'Access denied. Doctor role required.'
  });
}

/**
 * Check if user is staff (doctor, receptionist, admin)
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Express next middleware function
 */
function isStaff(req, res, next) {
  if (req.user && ['doctor', 'receptionist', 'admin'].includes(req.user.role)) {
    return next();
  }
  
  return res.status(403).json({
    success: false,
    message: 'Access denied. Staff role required.'
  });
}

/**
 * Check if user is admin
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Express next middleware function
 */
function isAdmin(req, res, next) {
  if (req.user && req.user.role === 'admin') {
    return next();
  }
  
  return res.status(403).json({
    success: false,
    message: 'Access denied. Admin role required.'
  });
}

/**
 * Check if user is receptionist
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Express next middleware function
 */
function isReceptionist(req, res, next) {
  if (req.user && req.user.role === 'receptionist') {
    return next();
  }
  
  return res.status(403).json({
    success: false,
    message: 'Access denied. Receptionist role required.'
  });
}

/**
 * Check if user is receptionist or admin
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Express next middleware function
 */
function isReceptionistOrAdmin(req, res, next) {
  if (req.user && ['receptionist', 'admin'].includes(req.user.role)) {
    return next();
  }
  
  return res.status(403).json({
    success: false,
    message: 'Access denied. Receptionist or admin role required.'
  });
}

module.exports = {
  verifyToken,
  isDoctor,
  isStaff,
  isAdmin,
  isReceptionist,
  isReceptionistOrAdmin
};