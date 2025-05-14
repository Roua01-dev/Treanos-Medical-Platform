// models/Role.js
const mongoose = require('mongoose');

const roleSchema = new mongoose.Schema({
  name: { 
    type: String, 
    required: [true, 'Role name is required'],
    unique: true,
    enum: ['Admin', 'Doctor', 'Secretary', 'User']
  },
  permissions: {
    type: [String],
    required: [true, 'Permissions are required'],
    enum: [
      'create_user', 
      'delete_user', 
      'manage_roles', 
      'create_role',
      'assign_role',
      'view_logs', 
      'manage_users',
      'manage_patients'
    ]
  }
}, { timestamps: true });

module.exports = mongoose.model('Role', roleSchema);