// appointment-service/src/routes/appointmentRoutes.js
const express = require('express');
const router = express.Router();
const appointmentController = require('../controllers/appointmentController');
const { validateCreateAppointment, validateUpdateAppointment, validateCancelAppointment } = require('../middlewares/validation');
const { verifyToken, isStaff, isDoctor, isReceptionistOrAdmin } = require('../middlewares/auth');

// Apply authentication middleware to all routes
router.use(verifyToken);
router.use(isStaff); // Only staff members can access appointment routes

// Create a new appointment
router.post(
  '/',
  validateCreateAppointment,
  appointmentController.createAppointment
);

// Get appointments with filtering
router.get(
  '/',
  appointmentController.getAppointments
);

// Get appointments by view (daily, weekly, monthly)
router.get(
  '/view/:view',
  appointmentController.getAppointmentsByView
);

// Get today's appointments (for waiting room)
router.get(
  '/today',
  appointmentController.getTodayAppointments
);

// Get appointment by ID
router.get(
  '/:id',
  appointmentController.getAppointmentById
);

// Update an appointment
router.put(
  '/:id',
  validateUpdateAppointment,
  appointmentController.updateAppointment
);

// Cancel an appointment
router.post(
  '/:id/cancel',
  validateCancelAppointment,
  appointmentController.cancelAppointment
);

// System routes - restricted to admin/receptionist
router.post(
  '/system/send-reminders',
  isReceptionistOrAdmin,
  appointmentController.sendAppointmentReminders
);

module.exports = router;