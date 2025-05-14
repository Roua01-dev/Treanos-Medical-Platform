// appointment-service/src/services/appointmentService.js
const Appointment = require('../models/appointment');
const EmailService = require('./emailService');
const rabbitmq = require('../config/rabbitmq');
const logger = require('../config/logger');
const { QUEUES } = require('../config/rabbitmq');

/**
 * Check for scheduling conflicts
 * @param {Object} params - Parameters for conflict check
 * @returns {Object} - Conflict check result
 */
async function checkForConflicts({ doctorId, date, time, duration, excludeId = null }) {
  try {
    const appointmentDate = new Date(date);
    const startTime = convertTimeToMinutes(time);
    const endTime = startTime + duration;
    
    // Set date range for the day
    const startOfDay = new Date(appointmentDate);
    startOfDay.setHours(0, 0, 0, 0);
    
    const endOfDay = new Date(appointmentDate);
    endOfDay.setHours(23, 59, 59, 999);
    
    // Find appointments for the doctor on that day
    const query = {
      doctorId,
      date: { $gte: startOfDay, $lte: endOfDay },
      status: { $nin: ['Cancelled', 'No-show'] }
    };
    
    // Exclude current appointment if updating
    if (excludeId) {
      query._id = { $ne: excludeId };
    }
    
    const appointments = await Appointment.find(query);
    
    // Check for time conflicts
    for (const appointment of appointments) {
      const existingStartTime = convertTimeToMinutes(appointment.time);
      const existingEndTime = existingStartTime + appointment.duration;
      
      // Check for overlap
      if (
        (startTime >= existingStartTime && startTime < existingEndTime) ||
        (endTime > existingStartTime && endTime <= existingEndTime) ||
        (startTime <= existingStartTime && endTime >= existingEndTime)
      ) {
        return {
          hasConflict: true,
          conflictingAppointment: appointment
        };
      }
    }
    
    return { hasConflict: false };
  } catch (error) {
    logger.error('Error checking for conflicts:', error);
    throw error;
  }
}

/**
 * Convert time string (HH:MM) to minutes since midnight
 * @param {string} time - Time in HH:MM format
 * @returns {number} - Minutes since midnight
 */
function convertTimeToMinutes(time) {
  const [hours, minutes] = time.split(':').map(Number);
  return hours * 60 + minutes;
}

/**
 * Create a new appointment
 * @param {Object} appointmentData - Appointment data
 * @returns {Object} - Created appointment
 */
async function createAppointment(appointmentData) {
  try {
    // Validate required fields
    const requiredFields = ['patientName', 'doctorId', 'doctorName', 'date', 'time', 'type'];
    for (const field of requiredFields) {
      if (!appointmentData[field]) {
        throw new Error(`${field} is required`);
      }
    }
    
    // Check for conflicts
    const { hasConflict, conflictingAppointment } = await checkForConflicts({
      doctorId: appointmentData.doctorId,
      date: appointmentData.date,
      time: appointmentData.time,
      duration: appointmentData.duration || 30
    });
    
    if (hasConflict) {
      return {
        success: false,
        message: 'Scheduling conflict detected',
        conflict: true,
        conflictingAppointment
      };
    }
    
    // Create appointment
    const appointment = new Appointment(appointmentData);
    await appointment.save();
    
    // Publish to RabbitMQ
    await rabbitmq.publish(QUEUES.APPOINTMENT_CREATED, appointment.toObject());
    
    // Send email notification
    if (appointment.patientContact?.email) {
      await EmailService.sendAppointmentCreatedEmail(appointment);
    }
    
    return {
      success: true,
      appointment: appointment.toObject()
    };
  } catch (error) {
    logger.error('Error creating appointment:', error);
    return {
      success: false,
      message: error.message
    };
  }
}

/**
 * Update an existing appointment
 * @param {string} id - Appointment ID
 * @param {Object} updateData - Data to update
 * @returns {Object} - Updated appointment
 */
async function updateAppointment(id, updateData) {
  try {
    // Find appointment
    const appointment = await Appointment.findById(id);
    if (!appointment) {
      return {
        success: false,
        message: 'Appointment not found'
      };
    }
    
    // Check for conflicts if date/time changed
    if (updateData.date || updateData.time) {
      const { hasConflict, conflictingAppointment } = await checkForConflicts({
        doctorId: appointment.doctorId,
        date: updateData.date || appointment.date,
        time: updateData.time || appointment.time,
        duration: updateData.duration || appointment.duration,
        excludeId: id
      });
      
      if (hasConflict) {
        return {
          success: false,
          message: 'Scheduling conflict detected',
          conflict: true,
          conflictingAppointment
        };
      }
    }
    
    // Handle cancellation
    if (updateData.status === 'Cancelled') {
      if (!updateData.cancellationReason) {
        return {
          success: false,
          message: 'Cancellation reason is required'
        };
      }
      updateData.cancellationDate = new Date();
    }
    
    // Update appointment
    const updatedAppointment = await Appointment.findByIdAndUpdate(
      id,
      { $set: updateData },
      { new: true, runValidators: true }
    );
    
    // Publish event based on update type
    if (updateData.status === 'Cancelled') {
      await rabbitmq.publish(QUEUES.APPOINTMENT_CANCELLED, updatedAppointment.toObject());
      if (updatedAppointment.patientContact?.email) {
        await EmailService.sendAppointmentCancelledEmail(updatedAppointment);
      }
    } else {
      await rabbitmq.publish(QUEUES.APPOINTMENT_UPDATED, updatedAppointment.toObject());
      if (updatedAppointment.patientContact?.email) {
        await EmailService.sendAppointmentUpdatedEmail(updatedAppointment);
      }
    }
    
    return {
      success: true,
      appointment: updatedAppointment.toObject()
    };
  } catch (error) {
    logger.error('Error updating appointment:', error);
    return {
      success: false,
      message: error.message
    };
  }
}

/**
 * Search and filter appointments
 * @param {Object} filters - Search filters
 * @returns {Object} - Search results
 */
async function getAppointments(filters = {}) {
  try {
    const {
      doctorId,
      patientName,
      date,
      startDate,
      endDate,
      status,
      type,
      limit = 50,
      skip = 0,
      sort = { date: 1, time: 1 }
    } = filters;
    
    // Build query
    const query = {};
    
    if (doctorId) query.doctorId = doctorId;
    if (status) query.status = status;
    if (type) query.type = type;
    
    // Text search for patient name
    if (patientName) {
      query.$text = { $search: patientName };
    }
    
    // Date filtering
    if (date) {
      const searchDate = new Date(date);
      const startOfDay = new Date(searchDate);
      startOfDay.setHours(0, 0, 0, 0);
      
      const endOfDay = new Date(searchDate);
      endOfDay.setHours(23, 59, 59, 999);
      
      query.date = { $gte: startOfDay, $lte: endOfDay };
    } else if (startDate && endDate) {
      query.date = {
        $gte: new Date(startDate),
        $lte: new Date(endDate)
      };
    }
    
    // Execute query
    const appointments = await Appointment.find(query)
      .sort(sort)
      .limit(Number(limit))
      .skip(Number(skip));
    
    const total = await Appointment.countDocuments(query);
    
    return {
      success: true,
      total,
      limit: Number(limit),
      skip: Number(skip),
      appointments: appointments.map(a => a.toObject())
    };
  } catch (error) {
    logger.error('Error fetching appointments:', error);
    return {
      success: false,
      message: error.message
    };
  }
}

/**
 * Get appointment by ID
 * @param {string} id - Appointment ID
 * @returns {Object} - Appointment details
 */
async function getAppointmentById(id) {
  try {
    const appointment = await Appointment.findById(id);
    
    if (!appointment) {
      return {
        success: false,
        message: 'Appointment not found'
      };
    }
    
    return {
      success: true,
      appointment: appointment.toObject()
    };
  } catch (error) {
    logger.error('Error fetching appointment by ID:', error);
    return {
      success: false,
      message: error.message
    };
  }
}

/**
 * Get today's appointments for waiting room
 * @param {string} doctorId - Optional doctor ID to filter
 * @returns {Object} - Today's appointments
 */
async function getTodayAppointments(doctorId) {
  try {
    const today = new Date();
    const startOfDay = new Date(today);
    startOfDay.setHours(0, 0, 0, 0);
    
    const endOfDay = new Date(today);
    endOfDay.setHours(23, 59, 59, 999);
    
    const query = {
      date: { $gte: startOfDay, $lte: endOfDay },
      status: { $nin: ['Cancelled'] }
    };
    
    if (doctorId) {
      query.doctorId = doctorId;
    }
    
    const appointments = await Appointment.find(query)
      .sort({ time: 1 });
    
    return {
      success: true,
      appointments: appointments.map(a => a.toObject())
    };
  } catch (error) {
    logger.error('Error fetching today appointments:', error);
    return {
      success: false,
      message: error.message
    };
  }
}

/**
 * Update appointment status based on waiting room updates
 * @param {Object} data - Status update data
 * @returns {Object} - Update result
 */
async function handleWaitingRoomUpdate(data) {
  try {
    const { appointmentId, status, notes } = data;
    
    // Find appointment
    const appointment = await Appointment.findById(appointmentId);
    if (!appointment) {
      logger.warn(`Waiting room update for non-existent appointment: ${appointmentId}`);
      return {
        success: false,
        message: 'Appointment not found'
      };
    }
    
    // Update status
    appointment.status = status;
    if (notes) {
      appointment.notes = appointment.notes 
        ? `${appointment.notes}\n${notes}` 
        : notes;
    }
    
    await appointment.save();
    
    logger.info(`Updated appointment ${appointmentId} status to ${status}`);
    
    return {
      success: true,
      appointment: appointment.toObject()
    };
  } catch (error) {
    logger.error('Error handling waiting room update:', error);
    return {
      success: false,
      message: error.message
    };
  }
}

/**
 * Schedule appointment reminders for the next day
 * @returns {Object} - Reminder results
 */
async function scheduleReminders() {
  try {
    const tomorrow = new Date();
    tomorrow.setDate(tomorrow.getDate() + 1);
    
    const startOfDay = new Date(tomorrow);
    startOfDay.setHours(0, 0, 0, 0);
    
    const endOfDay = new Date(tomorrow);
    endOfDay.setHours(23, 59, 59, 999);
    
    // Find all scheduled appointments for tomorrow
    const appointments = await Appointment.find({
      date: { $gte: startOfDay, $lte: endOfDay },
      status: 'Scheduled',
      reminderSent: false
    });
    
    let successCount = 0;
    
    for (const appointment of appointments) {
      if (appointment.patientContact?.email) {
        await EmailService.sendAppointmentReminderEmail(appointment);
        
        // Mark reminder as sent
        appointment.reminderSent = true;
        await appointment.save();
        
        successCount++;
      }
    }
    
    logger.info(`Sent ${successCount} appointment reminders for tomorrow`);
    
    return {
      success: true,
      total: appointments.length,
      sent: successCount
    };
  } catch (error) {
    logger.error('Error scheduling reminders:', error);
    return {
      success: false,
      message: error.message
    };
  }
}

module.exports = {
  createAppointment,
  updateAppointment,
  getAppointments,
  getAppointmentById,
  getTodayAppointments,
  handleWaitingRoomUpdate,
  scheduleReminders
};