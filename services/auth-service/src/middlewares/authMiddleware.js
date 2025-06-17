// middlewares/authMiddleware.js - BEST PRACTICE VERSION
const jwtUtil = require('../utils/jwt');
const User = require('../models/User');
const Role = require('../models/Role');
const logger = require('../utils/logger');

module.exports = {
  /**
   * Authenticate user with JWT - BEST PRACTICE
   * Accepte UNIQUEMENT le header Authorization Bearer
   */
  authenticate: async (req, res, next) => {
    try {
      console.log('🔐 Authentication middleware triggered');
      console.log('Authorization header:', req.headers.authorization);
      
      // ✅ UNIQUEMENT Authorization header - BEST PRACTICE pour APIs
      const authHeader = req.headers.authorization;
      
      if (!authHeader) {
        console.log('❌ No Authorization header provided');
        return res.status(401).json({ 
          error: 'Authentication required',
          message: 'Authorization header with Bearer token is required'
        });
      }
      
      if (!authHeader.startsWith('Bearer ')) {
        console.log('❌ Invalid Authorization header format');
        return res.status(401).json({ 
          error: 'Invalid authentication format',
          message: 'Authorization header must start with "Bearer "'
        });
      }
      
      const token = authHeader.substring(7); // Remove 'Bearer ' (7 characters)
      
      if (!token) {
        console.log('❌ No token provided after Bearer');
        return res.status(401).json({ 
          error: 'Authentication required',
          message: 'Bearer token is required'
        });
      }
      
      console.log('✅ Token found in Authorization header');
      
      // Verify token
      console.log('🔍 Verifying JWT token...');
      const decoded = jwtUtil.verifyAccessToken(token);
      console.log('✅ Token decoded successfully:', { 
        id: decoded.id, 
        email: decoded.email, 
        role: decoded.role 
      });
      
      // Get user from database with populated role
      const user = await User.findById(decoded.id).populate('role');
      
      if (!user) {
        console.log('❌ User not found in database');
        return res.status(401).json({ 
          error: 'Invalid token',
          message: 'User not found'
        });
      }
      
      if (!user.active) {
        console.log('❌ User account is inactive');
        return res.status(401).json({ 
          error: 'Account disabled',
          message: 'User account is disabled'
        });
      }
      
      if (!user.role) {
        console.log('❌ User has no role assigned');
        return res.status(401).json({ 
          error: 'Account configuration error',
          message: 'User has no role assigned'
        });
      }
      
      console.log('✅ User authenticated successfully:', user.email);
      console.log('🎭 User role:', user.role.name);
      console.log('🔑 User permissions:', user.role.permissions);
      
      // Set user data in request object
      req.user = {
        id: user._id,
        email: user.email,
        firstname: user.firstname,
        lastname: user.lastname,
        role: user.role.name,
        permissions: user.role.permissions || [],
        active: user.active,
        emailVerified: user.emailVerified
      };
      
      console.log('✅ Authentication successful, proceeding to next middleware');
      next();
      
    } catch (error) {
      console.log('❌ Authentication error:', error.message);
      
      // Handle specific JWT errors
      if (error.name === 'TokenExpiredError') {
        console.log('🔄 Token has expired');
        return res.status(401).json({ 
          error: 'Token expired',
          message: 'Access token has expired',
          refreshRequired: true
        });
      }
      
      if (error.name === 'JsonWebTokenError') {
        console.log('🔧 Invalid JWT token');
        return res.status(401).json({ 
          error: 'Invalid token',
          message: 'JWT token is malformed or invalid'
        });
      }
      
      if (error.name === 'NotBeforeError') {
        console.log('⏰ Token not active yet');
        return res.status(401).json({ 
          error: 'Invalid token',
          message: 'Token is not active yet'
        });
      }
      
      // Database or other errors
      console.error('💥 Unexpected authentication error:', error);
      return res.status(401).json({ 
        error: 'Authentication failed',
        message: 'Unable to authenticate user'
      });
    }
  },
  
  /**
   * Check if user has required permission - BEST PRACTICE
   */
  authorize: (requiredPermission) => {
    return (req, res, next) => {
      try {
        console.log('🛡️ Authorization middleware triggered');
        console.log('Required permission:', requiredPermission);
        
        if (!req.user) {
          console.log('❌ No authenticated user found');
          return res.status(401).json({ 
            error: 'Authentication required',
            message: 'User must be authenticated to access this resource'
          });
        }
        
        console.log('👤 Authorizing user:', req.user.email);
        console.log('🎭 User role:', req.user.role);
        console.log('🔑 User permissions:', req.user.permissions);
        
        // Admin role has all permissions - BEST PRACTICE
        if (req.user.role === 'Admin') {
          console.log('✅ Admin access granted (bypass permission check)');
          return next();
        }
        
        // Check if user has the required permission
        if (!req.user.permissions || !Array.isArray(req.user.permissions)) {
          console.log('❌ User has no permissions array');
          return res.status(403).json({ 
            error: 'Access denied',
            message: 'User has no permissions configured'
          });
        }
        
        if (!req.user.permissions.includes(requiredPermission)) {
          console.log('❌ Permission denied');
          console.log('Required permission:', requiredPermission);
          console.log('User permissions:', req.user.permissions);
          
          // Log authorization failure for audit
          if (logger && logger.auth) {
            try {
              logger.auth(
                'AUTHORIZATION_FAILED',
                req.user.id,
                `Access denied for permission: ${requiredPermission}`,
                req,
                { 
                  requiredPermission,
                  userPermissions: req.user.permissions,
                  userRole: req.user.role
                }
              );
            } catch (logError) {
              console.error('Failed to log authorization failure:', logError);
            }
          }
          
          return res.status(403).json({ 
            error: 'Insufficient permissions',
            message: `This action requires the '${requiredPermission}' permission`,
            required: requiredPermission,
            userRole: req.user.role
          });
        }
        
        console.log('✅ Permission granted:', requiredPermission);
        
        // Log successful authorization
        if (logger && logger.auth) {
          try {
            logger.auth(
              'AUTHORIZATION_SUCCESS',
              req.user.id,
              `Access granted for permission: ${requiredPermission}`,
              req,
              { permission: requiredPermission }
            );
          } catch (logError) {
            console.error('Failed to log authorization success:', logError);
          }
        }
        
        next();
        
      } catch (error) {
        console.error('💥 Authorization middleware error:', error);
        return res.status(500).json({ 
          error: 'Authorization check failed',
          message: 'Unable to verify user permissions'
        });
      }
    };
  },
  
  /**
   * Check if user has ANY of the required permissions - BEST PRACTICE
   */
  authorizeAny: (requiredPermissions) => {
    return (req, res, next) => {
      try {
        console.log('🛡️ AuthorizeAny middleware triggered');
        console.log('Required permissions (any of):', requiredPermissions);
        
        if (!req.user) {
          return res.status(401).json({ 
            error: 'Authentication required',
            message: 'User must be authenticated to access this resource'
          });
        }
        
        if (!Array.isArray(requiredPermissions) || requiredPermissions.length === 0) {
          console.error('❌ Invalid requiredPermissions parameter');
          return res.status(500).json({ 
            error: 'Configuration error',
            message: 'Invalid permission configuration'
          });
        }
        
        // Admin role has all permissions
        if (req.user.role === 'Admin') {
          console.log('✅ Admin access granted (bypass permission check)');
          return next();
        }
        
        // Check if user has any of the required permissions
        const hasPermission = requiredPermissions.some(permission => 
          req.user.permissions && req.user.permissions.includes(permission)
        );
        
        if (!hasPermission) {
          console.log('❌ None of required permissions found');
          console.log('Required (any of):', requiredPermissions);
          console.log('User permissions:', req.user.permissions);
          
          // Log authorization failure
          if (logger && logger.auth) {
            try {
              logger.auth(
                'AUTHORIZATION_FAILED',
                req.user.id,
                `Access denied - requires any of: ${requiredPermissions.join(', ')}`,
                req,
                { requiredPermissions, userPermissions: req.user.permissions }
              );
            } catch (logError) {
              console.error('Failed to log authorization failure:', logError);
            }
          }
          
          return res.status(403).json({ 
            error: 'Insufficient permissions',
            message: `This action requires any of these permissions: ${requiredPermissions.join(', ')}`,
            required: requiredPermissions,
            userRole: req.user.role
          });
        }
        
        const grantedPermission = requiredPermissions.find(permission => 
          req.user.permissions.includes(permission)
        );
        
        console.log('✅ Permission granted:', grantedPermission);
        next();
        
      } catch (error) {
        console.error('💥 AuthorizeAny middleware error:', error);
        return res.status(500).json({ 
          error: 'Authorization check failed',
          message: 'Unable to verify user permissions'
        });
      }
    };
  },
  
  /**
   * Check if user has specific role - BEST PRACTICE
   */
  checkRole: (requiredRole) => {
    return (req, res, next) => {
      try {
        console.log('👑 Role check middleware triggered');
        console.log('Required role:', requiredRole);
        
        if (!req.user) {
          return res.status(401).json({ 
            error: 'Authentication required',
            message: 'User must be authenticated to access this resource'
          });
        }
        
        console.log('User role:', req.user.role);
        
        // Admin role can access everything
        if (req.user.role === 'Admin') {
          console.log('✅ Admin access granted (bypass role check)');
          return next();
        }
        
        if (req.user.role !== requiredRole) {
          console.log('❌ Role check failed');
          
          // Log role authorization failure
          if (logger && logger.auth) {
            try {
              logger.auth(
                'ROLE_AUTHORIZATION_FAILED',
                req.user.id,
                `Role access denied - requires: ${requiredRole}, user has: ${req.user.role}`,
                req,
                { requiredRole, userRole: req.user.role }
              );
            } catch (logError) {
              console.error('Failed to log role authorization failure:', logError);
            }
          }
          
          return res.status(403).json({ 
            error: 'Role access denied',
            message: `This action requires '${requiredRole}' role`,
            required: requiredRole,
            userRole: req.user.role
          });
        }
        
        console.log('✅ Role check passed');
        next();
        
      } catch (error) {
        console.error('💥 Role check middleware error:', error);
        return res.status(500).json({ 
          error: 'Role check failed',
          message: 'Unable to verify user role'
        });
      }
    };
  },
  
  /**
   * Authenticate service with service token - BEST PRACTICE
   */
  authenticateService: (req, res, next) => {
    try {
      console.log('🔧 Service authentication middleware triggered');
      
      const authHeader = req.headers.authorization;
      
      if (!authHeader || !authHeader.startsWith('Service ')) {
        console.log('❌ No Service token provided');
        return res.status(401).json({ 
          error: 'Service authentication required',
          message: 'Authorization header with Service token is required'
        });
      }
      
      const token = authHeader.substring(8); // Remove 'Service ' (8 characters)
      
      if (!token) {
        return res.status(401).json({ 
          error: 'Service authentication required',
          message: 'Service token is required'
        });
      }
      
      // Verify service token
      const decoded = jwtUtil.verifyServiceToken(token);
      
      // Set service data in request
      req.service = {
        id: decoded.serviceId || decoded.id,
        name: decoded.service || decoded.serviceName,
        permissions: decoded.permissions || [],
        issuedAt: decoded.iat
      };
      
      console.log('✅ Service authenticated:', req.service.name);
      next();
      
    } catch (error) {
      console.error('❌ Service authentication error:', error.message);
      
      if (error.name === 'TokenExpiredError') {
        return res.status(401).json({ 
          error: 'Service token expired',
          message: 'Service token has expired'
        });
      }
      
      return res.status(401).json({ 
        error: 'Invalid service token',
        message: 'Service token is invalid or malformed'
      });
    }
  },
  
  /**
   * Optional authentication - user can be anonymous - BEST PRACTICE
   */
  optionalAuth: async (req, res, next) => {
    try {
      const authHeader = req.headers.authorization;
      
      if (!authHeader || !authHeader.startsWith('Bearer ')) {
        console.log('📝 No authentication provided - proceeding as anonymous');
        req.user = null;
        return next();
      }
      
      // If token is provided, validate it
      const token = authHeader.substring(7);
      const decoded = jwtUtil.verifyAccessToken(token);
      const user = await User.findById(decoded.id).populate('role');
      
      if (user && user.active && user.role) {
        req.user = {
          id: user._id,
          email: user.email,
          role: user.role.name,
          permissions: user.role.permissions || []
        };
        console.log('✅ Optional auth - user authenticated:', user.email);
      } else {
        console.log('📝 Optional auth - invalid token, proceeding as anonymous');
        req.user = null;
      }
      
      next();
      
    } catch (error) {
      console.log('📝 Optional auth - token validation failed, proceeding as anonymous');
      req.user = null;
      next();
    }
  }
};