// services/authService.js
const crypto = require('crypto');
const User = require('../models/User');
const Role = require('../models/Role');
const jwtUtil = require('../utils/jwt');
const emailUtil = require('../utils/email');
const logger = require('../utils/logger');
const { rabbitMQ } = require('../utils/rabbitmq');
const { log } = require('console');
const bcrypt = require('bcryptjs');

// Authentication service
module.exports = {
  /**
   * User login
   * @param {String} email - User email
   * @param {String} password - User password
   * @param {Object} req - Express request object
   * @returns {Object} Login response with tokens
   */
  async login(email, password, req) {
    // Input validation
    if (!email || !password) {
      throw new Error('Email and password required');
    }
    console.log("password input: ",password)
    // Find user and populate role
    const user = await User.findOne({ email }).populate('role');
    if (!user || !user.active) {
      // Log login attempt
      await logger.auth('LOGIN_FAILED', null, 'Invalid credentials', req, { email });
      throw new Error('Invalid credentials');
    }
    const salt = await bcrypt.genSalt(10);
      const hashedPassword = await bcrypt.hash(password, salt);
    // Check password
    const isMatch = await user.comparePassword(hashedPassword);
    if (!isMatch) {
      // Log failed login
      await logger.auth('LOGIN_FAILED', user._id, 'Invalid password', req);
      throw new Error('Invalid credentials');
    }

    // Log login attempt
    await logger.auth('LOGIN_ATTEMPT', user._id, 'Login attempt', req);

    // Handle 2FA if enabled
    if (user.twoFactorEnabled) {
      const code = crypto.randomInt(100000, 999999).toString();
      user.twoFactorCode = code;
      user.twoFactorExpires = new Date(Date.now() + 600000); // 10 minutes
      await user.save();
      
      // Send 2FA code via email
      await emailUtil.sendTemplatedEmail(
        email,
        'twoFactorCode',
        code
      );
      
      // Log 2FA code sent
      await logger.auth('2FA_SENT', user._id, '2FA code sent', req);
      
      return { twoFactorRequired: true, userId: user._id };
    }

    // Update last login time
    user.lastLogin = new Date();
    await user.save();

    // Generate tokens
    const tokenPayload = {
      id: user._id,
      role: user.role.name,
      permissions: user.role.permissions
    };
    
    const accessToken = jwtUtil.generateAccessToken(tokenPayload);
    const refreshToken = jwtUtil.generateRefreshToken(user._id);
    
    // Generate service token for cross-service communication
    const serviceToken = jwtUtil.generateServiceToken({
      userId: user._id,
      role: user.role.name,
      service: 'auth-service'
    });

    // Log successful login
    await logger.auth('LOGIN', user._id, 'Successful login', req);
    
    // Distribute token to other microservices
    await rabbitMQ.distributeToken(user._id, {
      accessToken,
      serviceToken,
      userId: user._id,
      role: user.role.name,
      permissions: user.role.permissions
    });

    // Return user data and tokens
    return { 
      accessToken,
      refreshToken,
      serviceToken,
      user: user.toJSON(), 
      expiresIn: 900 // 15 minutes in seconds
    };
  },

  /**
   * Verify 2FA code
   * @param {String} userId - User ID
   * @param {String} code - 2FA code
   * @param {Object} req - Express request object
   * @returns {Object} Login response with tokens
   */
  async verify2FA(userId, code, req) {
    // Find user with valid 2FA code
    const user = await User.findOne({
      _id: userId,
      twoFactorCode: code,
      twoFactorExpires: { $gt: Date.now() }
    }).populate('role');
    
    if (!user) {
      await logger.auth('2FA_FAILED', userId, 'Invalid 2FA code', req);
      throw new Error('Invalid or expired code');
    }
    
    // Clear 2FA code
    user.twoFactorCode = undefined;
    user.twoFactorExpires = undefined;
    user.lastLogin = new Date();
    await user.save();
    
    // Generate tokens
    const tokenPayload = {
      id: user._id,
      role: user.role.name,
      permissions: user.role.permissions
    };
    
    const accessToken = jwtUtil.generateAccessToken(tokenPayload);
    const refreshToken = jwtUtil.generateRefreshToken(user._id);
    
    // Generate service token
    const serviceToken = jwtUtil.generateServiceToken({
      userId: user._id,
      role: user.role.name,
      service: 'auth-service'
    });
    
    // Log successful 2FA
    await logger.auth('2FA_VERIFIED', user._id, '2FA verified, login successful', req);
    
    // Distribute token to other microservices
    await rabbitMQ.distributeToken(user._id, {
      accessToken,
      serviceToken,
      userId: user._id,
      role: user.role.name,
      permissions: user.role.permissions
    });
    
    return {
      accessToken,
      refreshToken,
      serviceToken,
      user: user.toJSON(),
      expiresIn: 900 // 15 minutes in seconds
    };
  },

  /**
   * User registration
   * @param {Object} userData - User data
   * @param {Object} req - Express request object
   * @returns {Object} Created user
   */
  async register(userData, req) {
    // Validate required fields
    const requiredFields = ['email', 'password', 'firstname', 'lastname', 'role'];
    const missingFields = requiredFields.filter(field => !userData[field]);
    
    if (missingFields.length > 0) {
      throw new Error(`Missing fields: ${missingFields.join(', ')}`);
    }
  
    // Role validation - lookup by name
    const role = await Role.findOne({ name: userData.role });
    if (!role) {
      throw new Error(`Invalid role: ${userData.role}`);
    }
    
    // Specialty validation for doctors
    if (userData.role === 'Doctor' && !userData.specialite) {
      throw new Error('Specialty required for doctors');
    }
  
    // Check if email already exists
    const existingUser = await User.findOne({ email: userData.email });
    if (existingUser) {
      throw new Error('Email already registered');
    }
  
    // Create user - initially with emailVerified = false
    const user = new User({
      ...userData,
      role: role._id,
      emailVerified: false
    });
  
    await user.save();
  
    // Log registration
    await logger.auth('REGISTER', user._id, `Registered as ${userData.role}`, req);
  
    // Send welcome email
    try {
      await emailUtil.sendTemplatedEmail(
        userData.email,
        'welcome',
        user
      );
      
      // Email was sent successfully, mark email as verified
      user.emailVerified = true;
      await user.save();
      
      // Log email verification
      await logger.auth('EMAIL_VERIFIED', user._id, 'Email verified on registration', req);
    } catch (error) {
      // Email failed to send, but don't fail registration
      console.error('Failed to send welcome email:', error);
    }
    
    // Notify other services about new user
    await rabbitMQ.sendToService('user-service', 'user.created', {
      userId: user._id,
      role: role.name,
      email: user.email,
      name: `${user.firstname} ${user.lastname}`
    });
  
    // Get fresh user data with emailVerified status
    const updatedUser = await User.findById(user._id).populate('role');
    return updatedUser.toJSON();
  },
  /**
   * Refresh access token
   * @param {String} refreshToken - Refresh token
   * @returns {Object} New access token
   */
  async refreshToken(refreshToken) {
    if (!refreshToken) {
      throw new Error('Refresh token required');
    }
    
    // Verify refresh token
    const decoded = jwtUtil.verifyRefreshToken(refreshToken);
    
    // Get user with role
    const user = await User.findById(decoded.id).populate('role');
    if (!user || !user.active) {
      throw new Error('Invalid refresh token');
    }
    
    // Generate new access token
    const tokenPayload = {
      id: user._id,
      role: user.role.name,
      permissions: user.role.permissions
    };
    
    const accessToken = jwtUtil.generateAccessToken(tokenPayload);
    
    // Generate new service token
    const serviceToken = jwtUtil.generateServiceToken({
      userId: user._id,
      role: user.role.name,
      service: 'auth-service'
    });
    
    // Distribute token to other microservices
    await rabbitMQ.distributeToken(user._id, {
      accessToken,
      serviceToken,
      userId: user._id,
      role: user.role.name,
      permissions: user.role.permissions
    });
    
    return {
      accessToken,
      serviceToken,
      expiresIn: 900 // 15 minutes in seconds
    };
  },

  /**
   * Request password reset
   * @param {String} email - User email
   * @param {Object} req - Express request object
   */
  async requestPasswordReset(email, req) {
    const user = await User.findOne({ email });
    if (!user) {
      // Don't reveal if user exists for security
      return;
    }

    // Generate reset token
    const token = crypto.randomBytes(32).toString('hex');
    user.resetPasswordToken = token;
    user.resetPasswordExpires = new Date(Date.now() + 3600000); // 1 hour
    await user.save();

    // Send password reset email
    await emailUtil.sendTemplatedEmail(
      email,
      'resetPassword',
      token
    );

    // Log password reset request
    await logger.auth('PASSWORD_RESET_REQUEST', user._id, 'Password reset requested', req);
  },

  /**
   * Reset password
   * @param {String} token - Reset token
   * @param {String} newPassword - New password
   * @param {Object} req - Express request object
   */
  async resetPassword(token, newPassword, req) {
    const user = await User.findOne({
      resetPasswordToken: token,
      resetPasswordExpires: { $gt: Date.now() }
    });

    if (!user) {
      throw new Error('Invalid or expired token');
    }

    // Set new password
    user.password = newPassword;
    user.resetPasswordToken = undefined;
    user.resetPasswordExpires = undefined;
    await user.save();

    // Log password reset
    await logger.auth('PASSWORD_RESET', user._id, 'Password reset successful', req);
    
    // Notify other services about password change
    await rabbitMQ.sendToService('user-service', 'user.password_changed', {
      userId: user._id
    });
  },
  
  /**
   * Send 2FA code
   * @param {String} email - User email
   * @param {Object} req - Express request object
   */
  async send2FACode(email, req) {
    const user = await User.findOne({ email });
    if (!user) {
      throw new Error('User not found');
    }
    
    // Generate 2FA code
    const code = crypto.randomInt(100000, 999999).toString();
    user.twoFactorCode = code;
    user.twoFactorExpires = new Date(Date.now() + 600000); // 10 minutes
    await user.save();
    
    // Send 2FA code via email
    await emailUtil.sendTemplatedEmail(
      email,
      'twoFactorCode',
      code
    );
    
    // Log 2FA code sent
    await logger.auth('2FA_SENT', user._id, '2FA code sent', req);
  },
  
  /**
   * Toggle 2FA for a user
   * @param {String} userId - User ID
   * @param {Boolean} enable - Enable or disable 2FA
   * @param {Object} req - Express request object
   * @returns {Object} Updated user
   */
  async toggle2FA(userId, enable, req) {
    const user = await User.findById(userId);
    if (!user) {
      throw new Error('User not found');
    }
    
    user.twoFactorEnabled = enable;
    await user.save();
    
    // Log 2FA toggle
    await logger.auth(
      enable ? '2FA_ENABLED' : '2FA_DISABLED',
      user._id,
      `2FA ${enable ? 'enabled' : 'disabled'}`,
      req
    );
    
    return user.toJSON();
  },
  
  /**
   * Logout user
   * @param {String} userId - User ID
   * @param {Object} req - Express request object
   */
  async logout(userId, req) {
    // Log logout
    await logger.auth('LOGOUT', userId, 'User logged out', req);
    
    // Notify other services about logout
    await rabbitMQ.sendToService('user-service', 'user.logout', {
      userId
    });
  }
};