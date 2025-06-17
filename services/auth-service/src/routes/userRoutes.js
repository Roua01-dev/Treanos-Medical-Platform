// routes/userRoutes.js -
const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');
const { authenticate, authorize } = require('../middlewares/authMiddleware');

// Input validation middleware
const { body, param, query, validationResult } = require('express-validator');

// Validation middleware
const handleValidationErrors = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ 
      error: 'Validation failed',
      details: errors.array()
    });
  }
  next();
};

// CORRECTION: User CRUD routes avec permissions mises à jour
router.get('/', 
  authenticate,           // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('view_users'), // ✅ PERMISSION SPÉCIFIQUE
  userController.getAllUsers
);

router.get('/search', 
  authenticate,           // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('view_users'), // ✅ PERMISSION SPÉCIFIQUE
  query('q').trim().isLength({ min: 2 }).withMessage('Search query must be at least 2 characters'),
  handleValidationErrors,
  userController.searchUsers
);

router.get('/:id', 
  authenticate,           // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('view_users'), // ✅ PERMISSION SPÉCIFIQUE
  param('id').isMongoId().withMessage('Invalid user ID'),
  handleValidationErrors,
  userController.getUserById
);

router.post('/', 
  authenticate,             // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('create_users'), // ✅ PERMISSION MISE À JOUR
  [
    body('email').isEmail().withMessage('Valid email is required'),
    body('password').isLength({ min: 6 }).withMessage('Password must be at least 6 characters'),
    body('firstname').trim().notEmpty().withMessage('First name is required'),
    body('lastname').trim().notEmpty().withMessage('Last name is required'),
    body('role').isMongoId().withMessage('Valid role ID is required'),
    body('specialite').optional().trim()
  ],
  handleValidationErrors,
  userController.createUser
);

router.put('/:id', 
  authenticate,             // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('update_users'), // ✅ PERMISSION MISE À JOUR
  [
    param('id').isMongoId().withMessage('Invalid user ID'),
    body('email').optional().isEmail().withMessage('Valid email is required'),
    body('password').optional().isLength({ min: 6 }).withMessage('Password must be at least 6 characters'),
    body('firstname').optional().trim().notEmpty().withMessage('First name cannot be empty'),
    body('lastname').optional().trim().notEmpty().withMessage('Last name cannot be empty'),
    body('role').optional().isMongoId().withMessage('Valid role ID is required'),
    body('specialite').optional().trim()
  ],
  handleValidationErrors,
  userController.updateUser
);

router.delete('/:id', 
  authenticate,             // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('delete_users'), // ✅ PERMISSION MISE À JOUR
  param('id').isMongoId().withMessage('Invalid user ID'),
  handleValidationErrors,
  userController.deleteUser
);

// User status management
router.put('/:id/status', 
  authenticate,             // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('update_users'), // ✅ PERMISSION MISE À JOUR
  param('id').isMongoId().withMessage('Invalid user ID'),
  handleValidationErrors,
  userController.toggleUserStatus
);

// Role management routes
router.get('/roles/all', 
  authenticate,           // ✅ AUTHENTIFICATION OBLIGATOIRE
  authorize('view_users'), // ✅ PERMISSION SPÉCIFIQUE
  userController.getAllRoles
);

module.exports = router;