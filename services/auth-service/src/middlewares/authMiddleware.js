// middlewares/authMiddleware.js
const jwtUtil = require('../utils/jwt');
const User = require('../models/User');
const Role = require('../models/Role');
const logger = require('../utils/logger');

module.exports = {
  /**
   * Authenticate user with JWT
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  authenticate: async (req, res, next) => {
    try {
      // Get token from cookies or authorization header
      const token = 
        req.cookies?.access_token || 
        req.headers.authorization?.replace('Bearer ', '');
      
      if (!token) {
        return res.status(401).json({ error: 'Authentication required' });
      }
      
      // Verify token
      const decoded = jwtUtil.verifyAccessToken(token);
      
      // Get user from database (optional, but provides latest data)
      const user = await User.findById(decoded.id).populate('role');
      
      if (!user || !user.active) {
        return res.status(401).json({ error: 'User account is disabled or not found' });
      }
      
      // Set user data in request
      req.user = {
        id: user._id,
        email: user.email,
        role: user.role.name,
        permissions: user.role.permissions
      };
      
      next();
    } catch (error) {
      // If token is expired, try to refresh with refresh token
      if (error.name === 'TokenExpiredError' && req.cookies?.refresh_token) {
        return res.status(401).json({ error: 'Token expired', refreshRequired: true });
      }
      
      res.status(401).json({ error: 'Invalid or expired token' });
    }
  },
  
  /**
   * Authenticate service with service token
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  authenticateService: (req, res, next) => {
    try {
      // Get service token from authorization header
      const token = req.headers.authorization?.replace('Service ', '');
      
      if (!token) {
        return res.status(401).json({ error: 'Service authentication required' });
      }
      
      // Verify service token
      const decoded = jwtUtil.verifyServiceToken(token);
      
      // Set service data in request
      req.service = {
        id: decoded.serviceId,
        name: decoded.service
      };
      
      next();
    } catch (error) {
      res.status(401).json({ error: 'Invalid or expired service token' });
    }
  },
  
  /**
   * Check if user has required permission
   * @param {String} requiredPermission - Permission to check
   */
  authorize: (requiredPermission) => (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    
    // Admin role bypass permission check
    if (req.user.role === 'Admin') {
      return next();
    }
    
    // Check if user has required permission
    if (!req.user.permissions.includes(requiredPermission)) {
      // Log authorization failure
      logger.auth(
        'AUTHORIZATION_FAILED',
        req.user.id,
        `Authorization failed for permission: ${requiredPermission}`,
        req
      );
      
      return res.status(403).json({ error: 'Insufficient permissions' });
    }
    
    next();
  },
  
  /**
   * Check if user has any of the required permissions
   * @param {Array} requiredPermissions - Array of permissions to check
   */
  authorizeAny: (requiredPermissions) => (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    
    // Admin role bypass permission check
    if (req.user.role === 'Admin') {
      return next();
    }
    
    // Check if user has any of the required permissions
    const hasPermission = requiredPermissions.some(permission => 
      req.user.permissions.includes(permission)
    );
    
    if (!hasPermission) {
      // Log authorization failure
      logger.auth(
        'AUTHORIZATION_FAILED',
        req.user.id,
        `Authorization failed for permissions: ${requiredPermissions.join(', ')}`,
        req
      );
      
      return res.status(403).json({ error: 'Insufficient permissions' });
    }
    
    next();
  },
  
  /**
   * Check if user has specific role
   * @param {String} role - Role to check
   */
  checkRole: (role) => (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    
    // Admin role bypass role check
    if (req.user.role === 'Admin') {
      return next();
    }
    
    if (req.user.role !== role) {
      return res.status(403).json({ error: 'Unauthorized role access' });
    }
    
    next();
  },
  
  /**
   * Check if user has any of the specified roles
   * @param {Array} roles - Array of roles to check
   */
  checkAnyRole: (roles) => (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    
    // Admin role bypass role check
    if (req.user.role === 'Admin') {
      return next();
    }
    
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ error: 'Unauthorized role access' });
    }
    
    next();
  },
  
  /**
   * Check if user is the owner of a resource
   * @param {Function} getResourceUserId - Function to get user ID from resource
   */
  checkOwnership: (getResourceUserId) => async (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }
    
    // Admin role bypass ownership check
    if (req.user.role === 'Admin') {
      return next();
    }
    
    try {
      // Get resource owner ID using the provided function
      const resourceOwnerId = await getResourceUserId(req);
      
      if (!resourceOwnerId || resourceOwnerId.toString() !== req.user.id.toString()) {
        return res.status(403).json({ error: 'Unauthorized access to this resource' });
      }
      
      next();
    } catch (error) {
      res.status(500).json({ error: 'Failed to verify resource ownership' });
    }
  }
};