// middlewares/validationMiddleware.js
const validator = require('validator');

module.exports = {
  /**
   * Validate user registration
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  validateRegister: (req, res, next) => {
    const { email, password, firstname, lastname, role } = req.body;
    const errors = [];
    
    // Check required fields
    if (!email) errors.push('Email is required');
    if (!password) errors.push('Password is required');
    if (!firstname) errors.push('First name is required');
    if (!lastname) errors.push('Last name is required');
    if (!role) errors.push('Role is required');
    
    // Check email format
    if (email && !validator.isEmail(email)) {
      errors.push('Invalid email format');
    }
    
    // Check password strength
    if (password && password.length < 6) {
      errors.push('Password must be at least 6 characters');
    }
    
    // Check if role is valid
    const validRoles = ['Admin', 'Doctor', 'Secretary', 'User'];
    if (role && !validRoles.includes(role)) {
      errors.push(`Invalid role: ${role}. Must be one of: ${validRoles.join(', ')}`);
    }
    
    // Check if specialty is provided for doctors
    if (role === 'Doctor' && !req.body.specialite) {
      errors.push('Specialty is required for doctors');
    }
    
    // Return errors if any
    if (errors.length > 0) {
      return res.status(400).json({ errors });
    }
    
    next();
  },
  
  /**
   * Validate user login
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  validateLogin: (req, res, next) => {
    const { email, password } = req.body;
    const errors = [];
    
    // Check required fields
    if (!email) errors.push('Email is required');
    if (!password) errors.push('Password is required');
    
    // Check email format
    if (email && !validator.isEmail(email)) {
      errors.push('Invalid email format');
    }
    
    // Return errors if any
    if (errors.length > 0) {
      return res.status(400).json({ errors });
    }
    
    next();
  },
  
  /**
   * Validate password reset request
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  validatePasswordResetRequest: (req, res, next) => {
    const { email } = req.body;
    
    if (!email || !validator.isEmail(email)) {
      return res.status(400).json({ error: 'Valid email is required' });
    }
    
    next();
  },
  
  /**
   * Validate password reset
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  validatePasswordReset: (req, res, next) => {
    const { password, confirmPassword } = req.body;
    const errors = [];
    
    // Check required fields
    if (!password) errors.push('Password is required');
    if (!confirmPassword) errors.push('Confirm password is required');
    
    // Check password strength
    if (password && password.length < 6) {
      errors.push('Password must be at least 6 characters');
    }
    
    // Check if passwords match
    if (password && confirmPassword && password !== confirmPassword) {
      errors.push('Passwords do not match');
    }
    
    // Return errors if any
    if (errors.length > 0) {
      return res.status(400).json({ errors });
    }
    
    next();
  },
  
  /**
   * Validate role creation
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  validateRole: (req, res, next) => {
    const { name, permissions } = req.body;
    const errors = [];
    
    // Check required fields
    if (!name) errors.push('Role name is required');
    if (!permissions || !Array.isArray(permissions)) {
      errors.push('Permissions must be an array');
    }
    
    // Validate permissions
    const validPermissions = [
      'create_user',
      'delete_user',
      'manage_roles',
      'create_role',
      'assign_role',
      'view_logs',
      'manage_users',
      'manage_patients'
    ];
    
    if (permissions && Array.isArray(permissions)) {
      const invalidPermissions = permissions.filter(p => !validPermissions.includes(p));
      
      if (invalidPermissions.length > 0) {
        errors.push(`Invalid permissions: ${invalidPermissions.join(', ')}`);
      }
    }
    
    // Return errors if any
    if (errors.length > 0) {
      return res.status(400).json({ errors });
    }
    
    next();
  },
  
  /**
   * Validate role assignment
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  validateRoleAssignment: (req, res, next) => {
    const { userId, roleId } = req.body;
    
    if (!userId) {
      return res.status(400).json({ error: 'User ID is required' });
    }
    
    if (!roleId) {
      return res.status(400).json({ error: 'Role ID is required' });
    }
    
    next();
  },
  
  /**
   * Validate verification code
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  validateVerificationCode: (req, res, next) => {
    const { userId, code } = req.body;
    
    if (!userId) {
      return res.status(400).json({ error: 'User ID is required' });
    }
    
    if (!code) {
      return res.status(400).json({ error: 'Verification code is required' });
    }
    
    next();
  },
  
  /**
   * Sanitize input to prevent XSS attacks
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   * @param {Function} next - Express next middleware
   */
  sanitizeInput: (req, res, next) => {
    // Sanitize request body
    if (req.body) {
      Object.keys(req.body).forEach(key => {
        if (typeof req.body[key] === 'string') {
          req.body[key] = validator.escape(req.body[key]);
        }
      });
    }
    
    // Sanitize query parameters
    if (req.query) {
      Object.keys(req.query).forEach(key => {
        if (typeof req.query[key] === 'string') {
          req.query[key] = validator.escape(req.query[key]);
        }
      });
    }
    
    next();
  }
};