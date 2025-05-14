// config/db.js
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const User = require('../models/User');
const Role = require('../models/Role');
const LogEntry = require('../models/LogEntry');

const connectDB = async () => {
  try {
    await mongoose.connect(process.env.MONGO_URI, {
      useNewUrlParser: true,
      useUnifiedTopology: true
    });
    console.log('✅ MongoDB connected');
    await initializeRolesAndAdmin();
  } catch (err) {
    console.error('❌ MongoDB connection error:', err.message);
    process.exit(1);
  }
};

const initializeRolesAndAdmin = async () => {
  try {
    // Define all available permissions
    const allPermissions = [
      'create_user',
      'delete_user',
      'create_role',
      'manage_roles',
      'assign_role',
      'manage_users',
      'view_logs',
      'manage_patients'
    ];

    // Create roles if they don't exist
    const roles = [
      { 
        name: 'Admin', 
        permissions: allPermissions 
      },
      { 
        name: 'Doctor', 
        permissions: ['manage_patients', 'view_logs'] 
      },
      { 
        name: 'Secretary', 
        permissions: ['manage_patients'] 
      },
      { 
        name: 'User', 
        permissions: [] 
      }
    ];

    for (const roleData of roles) {
      await Role.findOneAndUpdate(
        { name: roleData.name },
        { permissions: roleData.permissions },
        { upsert: true, new: true }
      );
    }

    // Get Admin role
    const adminRole = await Role.findOne({ name: 'Admin' });
    if (!adminRole) {
      throw new Error('Failed to create Admin role');
    }

    // Create default admin if not exists
    const adminEmail = process.env.ADMIN_EMAIL || 'mejriaziz917@gmail.com';
    const defaultPassword = process.env.DEFAULT_ADMIN_PASSWORD || 'changeme123';
    console.log(defaultPassword)
    const adminExists = await User.findOne({ email: adminEmail });
    if (!adminExists) {
      console.log(adminExists)
      const salt = await bcrypt.genSalt(10);
      const hashedPassword = await bcrypt.hash(defaultPassword, salt);
      console.log("hashedPassword",hashedPassword)
      const adminUser = new User({
        firstname: 'mejry',
        lastname: 'azyz',
        email: adminEmail,
        password: hashedPassword,
        role: adminRole._id,
        emailVerified: true,
        active: true // FIXED: Added the active field set to true
      });

      await adminUser.save();
      
      // Log admin creation
      await LogEntry.create({
        eventType: 'REGISTER',
        userId: adminUser._id,
        message: 'Default admin account created during system initialization'
      });
      
      console.log(`✅ Default admin user created: ${adminEmail}`);
      console.log('⚠️ IMPORTANT: Change the default admin password immediately!');
    } else {
      // FIXED: Ensure existing admin is active
      if (adminExists.active !== true) {
        adminExists.active = true;
        await adminExists.save();
        console.log(`✅ Default admin user updated: ${adminEmail}`);
      }
    }
  } catch (error) {
    console.error('❌ System initialization error:', error.message);
  }
};

module.exports = connectDB;