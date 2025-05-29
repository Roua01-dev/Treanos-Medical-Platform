// routes/authRoutes.js
const express = require('express');
const router = express.Router();
const roleService = require('../services/roleService');
const User = require('../models/User');   
// Controllers
const authController = require('../controllers/authController');
const logController = require('../controllers/logController');
const roleController = require('../controllers/roleController');

// Middlewares
const { 
  authenticate, 
  authorize,
  authenticateService,
  checkRole,
  authorizeAny
} = require('../middlewares/authMiddleware');

const { 
  validateLogin, 
  validateRegister,
  validateRole,
  validateRoleAssignment,
  validateVerificationCode,
  sanitizeInput
} = require('../middlewares/validationMiddleware');

// Rate limiting middleware
const rateLimit = require('express-rate-limit');

// Create rate limiters
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 10, // 10 requests per IP
  message: 'Too many login attempts, please try again later'
});

const registerLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 5, // 5 requests per IP
  message: 'Too many registration attempts, please try again later'
});

const resetLimiter = rateLimit({
  windowMs: 60 * 60 * 1000, // 1 hour
  max: 3, // 3 requests per IP
  message: 'Too many password reset attempts, please try again later'
});

// Apply sanitization to all routes
router.use(sanitizeInput);

// ==================== Public Routes ====================

// Authentication routes
router.post('/login', loginLimiter, validateLogin, authController.login);
router.post('/register', registerLimiter, validateRegister, authController.register);
router.post('/refresh-token', authController.refreshToken);
router.post('/logout', authController.logout);
router.post('/forget-password', resetLimiter, (req, res, next) => {
  const { email } = req.body;
  
  if (!email) {
    return res.status(400).json({ error: 'Email is required' });
  }
  
  // Basic email validation
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailRegex.test(email)) {
    return res.status(400).json({ error: 'Invalid email format' });
  }
  
  next();
}, authController.forgetPassword);

router.post('/change-password', 
  authenticate, // User must be logged in
  (req, res, next) => {
    const { currentPassword, newPassword, confirmPassword } = req.body;
    
    // Basic validation
    if (!currentPassword || !newPassword || !confirmPassword) {
      return res.status(400).json({ 
        error: 'Current password, new password, and confirm password are required' 
      });
    }
    
    if (newPassword !== confirmPassword) {
      return res.status(400).json({ 
        error: 'New password and confirm password do not match' 
      });
    }
    
    if (newPassword.length < 6) {
      return res.status(400).json({ 
        error: 'New password must be at least 6 characters long' 
      });
    }
    
    next();
  }, 
  authController.changePassword
);

// Two-factor authentication routes
router.post('/2fa/send', loginLimiter, authController.send2FACode);
router.post('/2fa/verify', validateVerificationCode, authController.verify2FA);

// Service authentication (for microservice communication)
router.post('/service-token', authController.getServiceToken);

// ==================== Protected Routes ====================

// User routes
router.get('/me', authenticate, (req, res) => {
  res.json({ user: req.user });
});

router.post('/2fa/toggle', authenticate, authController.toggle2FA);

// Log routes
router.get('/logs', 
  authenticate, 
  authorize('view_logs'), 
  logController.getLogs
);

// Get logs for the current user
router.get('/logs/me', 
  authenticate, 
  logController.getMyLogs
);

// Get logs for a specific user
router.get('/logs/user/:userId', 
  authenticate, 
  authorize('view_logs'), 
  logController.getUserLogs
);

// Get logs for a specific resource (new route)
router.get('/logs/resource/:resourceType/:resourceId', 
  authenticate, 
  authorize('view_logs'), 
  logController.getResourceLogs
);

// Get log categories for filtering (replacing the old getEventTypes)
router.get('/logs/categories', 
  authenticate, 
  logController.getLogCategories
);

// Export logs to CSV
router.get('/logs/export', 
  authenticate, 
  authorize('view_logs'), 
  logController.exportLogs
);

// Role management routes
router.get('/roles', 
  authenticate, 
  authorizeAny(['manage_roles', 'assign_role']), 
  roleController.getRoles
);

router.get('/roles/:roleId', 
  authenticate, 
  authorizeAny(['manage_roles', 'assign_role']), 
  roleController.getRoleById
);

router.post('/roles', 
  authenticate, 
  authorize('create_role'), 
  validateRole, 
  roleController.createRole
);

router.put('/roles/:roleId', 
  authenticate, 
  authorize('manage_roles'), 
  validateRole, 
  roleController.updateRole
);

router.delete('/roles/:roleId', 
  authenticate, 
  authorize('manage_roles'), 
  roleController.deleteRole
);

router.post('/assign-role', 
  authenticate, 
  authorize('assign_role'), 
  validateRoleAssignment, 
  roleController.assignRole
);

// NEW ROUTES FOR DYNAMIC PERMISSIONS

// Get all unique permissions from all roles
router.get('/permissions', 
  authenticate, 
  authorizeAny(['manage_roles', 'create_role']), 
  roleController.getAllPermissions
);

// Add a permission to a role
router.post('/roles/:roleId/permissions', 
  authenticate, 
  authorize('manage_roles'), 
  (req, res) => {
    const { roleId } = req.params;
    const { permission } = req.body;
    
    if (!permission) {
      return res.status(400).json({ error: 'Permission name is required' });
    }
    
    roleService.addPermission(roleId, permission, req.user.id, req)
      .then(role => res.json(role))
      .catch(err => res.status(400).json({ error: err.message }));
  }
);

// Remove a permission from a role
router.delete('/roles/:roleId/permissions/:permission', 
  authenticate, 
  authorize('manage_roles'), 
  (req, res) => {
    const { roleId, permission } = req.params;
    
    roleService.removePermission(roleId, permission, req.user.id, req)
      .then(role => res.json(role))
      .catch(err => res.status(400).json({ error: err.message }));
  }
);

// Route to get a user's roles (if you implement multiple roles per user later)
router.get('/users/:userId/roles', 
  authenticate, 
  authorizeAny(['manage_users', 'assign_role']), 
  (req, res) => {
    const { userId } = req.params;
    
    User.findById(userId)
      .populate('role')
      .then(user => {
        if (!user) {
          return res.status(404).json({ error: 'User not found' });
        }
        res.json({ role: user.role });
      })
      .catch(err => res.status(500).json({ error: err.message }));
  }
);

// Service routes (microservice communication)
router.post('/service/validate-token', 
  authenticateService, 
  (req, res) => {
    res.json({ valid: true, service: req.service });
  }
);

module.exports = router;