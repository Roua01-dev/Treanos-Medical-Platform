// routes/authRoutes.js
const express = require('express');
const router = express.Router();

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
  validatePasswordResetRequest,
  validatePasswordReset,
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

// Password reset routes
router.post('/reset-password-request', resetLimiter, validatePasswordResetRequest, authController.requestPasswordReset);
router.post('/reset-password/:token', validatePasswordReset, authController.resetPassword);

// Two-factor authentication routes
router.post('/2fa/send', loginLimiter, validatePasswordResetRequest, authController.send2FACode);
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

router.get('/logs/me', 
  authenticate, 
  logController.getMyLogs
);

router.get('/logs/user/:userId', 
  authenticate, 
  authorize('view_logs'), 
  logController.getUserLogs
);

router.get('/logs/export', 
  authenticate, 
  authorize('view_logs'), 
  logController.exportLogs
);

router.get('/logs/event-types', 
  authenticate, 
  logController.getEventTypes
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

// Service routes (microservice communication)
router.post('/service/validate-token', 
  authenticateService, 
  (req, res) => {
    res.json({ valid: true, service: req.service });
  }
);

module.exports = router;