// models/LogEntry.js
const mongoose = require('mongoose');

const logSchema = new mongoose.Schema({
  timestamp: { type: Date, default: Date.now, index: true },
  eventType: { 
    type: String,
    required: true,
    enum: [
      'LOGIN', 
      'LOGIN_ATTEMPT',
      'LOGIN_FAILED',
      'LOGOUT',
      'REGISTER', 
      '2FA_SENT',
      '2FA_VERIFIED',
      '2FA_FAILED',
      'PASSWORD_RESET',
      'PASSWORD_RESET_REQUEST',
      'USER_CREATED',
      'USER_UPDATED',
      'USER_DELETED',
      'ROLE_CREATED',
      'ROLE_UPDATED',
      'ROLE_DELETED',
      'PERMISSION_GRANTED',
      'PERMISSION_REVOKED'
    ]
  },
  userId: { 
    type: mongoose.Schema.Types.ObjectId, 
    ref: 'User',
    index: true
  },
  targetId: { 
    type: mongoose.Schema.Types.ObjectId, 
    ref: 'User' 
  },
  message: String,
  ipAddress: String,
  userAgent: String,
  metadata: mongoose.Schema.Types.Mixed
});

// Create indexes for better query performance
logSchema.index({ eventType: 1 });
logSchema.index({ timestamp: 1, userId: 1 });

module.exports = mongoose.model('LogEntry', logSchema);