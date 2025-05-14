// appointment-service/src/controllers/appointmentController.js
const appointmentService = require('../services/appointmentService');
const logger = require('../config/logger');

/**
 * Create a new appointment
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function createAppointment(req, res) {
  try {
    const result = await appointmentService.createAppointment(req.body);
    
    if (!result.success) {
      return res.status(400).json(result);
    }
    
    res.status(201).json(result);
  } catch (error) {
    logger.error('Error in createAppointment controller:', error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

/**
 * Update an existing appointment
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function updateAppointment(req, res) {
  try {
    const { id } = req.params;
    const result = await appointmentService.updateAppointment(id, req.body);
    
    if (!result.success) {
      return res.status(400).json(result);
    }
    
    res.status(200).json(result);
  } catch (error) {
    logger.error('Error in updateAppointment controller:', error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

/**
 * Get all appointments with filtering
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function getAppointments(req, res) {
  try {
    // Extract filter parameters from query
    const filters = {
      doctorId: req.query.doctorId,
      patientName: req.query.patientName,
      date: req.query.date,
      startDate: req.query.startDate,
      endDate: req.query.endDate,
      status: req.query.status,
      type: req.query.type,
      limit: req.query.limit,
      skip: req.query.skip
    };
    
    // Handle sort parameter
    if (req.query.sort) {
      const [field, order] = req.query.sort.split(':');
      filters.sort = { [field]: order === 'desc' ? -1 : 1 };
    }
    
    const result = await appointmentService.getAppointments(filters);
    res.status(200).json(result);
  } catch (error) {
    logger.error('Error in getAppointments controller:', error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

/**
 * Get appointment by ID
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function getAppointmentById(req, res) {
  try {
    const { id } = req.params;
    const result = await appointmentService.getAppointmentById(id);
    
    if (!result.success) {
      return res.status(404).json(result);
    }
    
    res.status(200).json(result);
  } catch (error) {
    logger.error('Error in getAppointmentById controller:', error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

/**
 * Cancel an appointment
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function cancelAppointment(req, res) {
  try {
    const { id } = req.params;
    const { cancellationReason } = req.body;
    
    if (!cancellationReason) {
      return res.status(400).json({
        success: false,
        message: 'Cancellation reason is required'
      });
    }
    
    const result = await appointmentService.updateAppointment(id, {
      status: 'Cancelled',
      cancellationReason
    });
    
    if (!result.success) {
      return res.status(400).json(result);
    }
    
    res.status(200).json(result);
  } catch (error) {
    logger.error('Error in cancelAppointment controller:', error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

/**
 * Get appointments for specific view (daily, weekly, monthly)
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function getAppointmentsByView(req, res) {
  try {
    const { view } = req.params;
    const { date, doctorId } = req.query;
    
    // Calculate date range based on view
    let startDate, endDate;
    const baseDate = date ? new Date(date) : new Date();
    
    switch (view) {
      case 'daily':
        startDate = new Date(baseDate);
        startDate.setHours(0, 0, 0, 0);
        
        endDate = new Date(baseDate);
        endDate.setHours(23, 59, 59, 999);
        break;
        
      case 'weekly':
        // Get first day of week (Sunday)
        const day = baseDate.getDay();
        startDate = new Date(baseDate);
        startDate.setDate(baseDate.getDate() - day);
        startDate.setHours(0, 0, 0, 0);
        
        endDate = new Date(startDate);
        endDate.setDate(startDate.getDate() + 6);
        endDate.setHours(23, 59, 59, 999);
        break;
        
      case 'monthly':
        startDate = new Date(baseDate.getFullYear(), baseDate.getMonth(), 1);
        startDate.setHours(0, 0, 0, 0);
        
        endDate = new Date(baseDate.getFullYear(), baseDate.getMonth() + 1, 0);
        endDate.setHours(23, 59, 59, 999);
        break;
        
      default:
        return res.status(400).json({
          success: false,
          message: 'Invalid view parameter. Use daily, weekly, or monthly.'
        });
    }
    
    // Get appointments for the date range
    const filters = {
      startDate: startDate.toISOString(),
      endDate: endDate.toISOString(),
      doctorId,
      sort: { date: 1, time: 1 }
    };
    
    const result = await appointmentService.getAppointments(filters);
    
    // Add period information to response
    res.status(200).json({
      ...result,
      view,
      period: {
        start: startDate,
        end: endDate
      }
    });
  } catch (error) {
    logger.error(`Error in getAppointmentsByView (${req.params.view}) controller:`, error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

/**
 * Get today's appointments (for waiting room)
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function getTodayAppointments(req, res) {
  try {
    const { doctorId } = req.query;
    const result = await appointmentService.getTodayAppointments(doctorId);
    
    res.status(200).json(result);
  } catch (error) {
    logger.error('Error in getTodayAppointments controller:', error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

/**
 * Send appointment reminders for tomorrow
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 */
async function sendAppointmentReminders(req, res) {
  try {
    const result = await appointmentService.scheduleReminders();
    res.status(200).json(result);
  } catch (error) {
    logger.error('Error in sendAppointmentReminders controller:', error);
    res.status(500).json({
      success: false,
      message: 'Internal server error',
      error: error.message
    });
  }
}

module.exports = {
  createAppointment,
  updateAppointment,
  getAppointments,
  getAppointmentById,
  cancelAppointment,
  getAppointmentsByView,
  getTodayAppointments,
  sendAppointmentReminders
};