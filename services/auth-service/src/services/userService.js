
const User = require('../models/User');
const Role = require('../models/Role');
const bcrypt = require('bcryptjs');
const logger = require('../utils/logger');
const { rabbitmq } = require('../utils/rabbitmq');

module.exports = {
  /**
   * Get all users with populated roles
   */
  async getAllUsers(req) {
    try {
      console.log("🔍 Getting all users...");
      
      const users = await User.find()
        .populate('role', 'name permissions')
        .select('-password -twoFactorCode -twoFactorExpires')
        .sort({ createdAt: -1 });

      console.log(`✅ Found ${users.length} users`);
      
      // Log the access
      await logger.auth("VIEW_USERS", req.user.id, `Viewed all users (${users.length} found)`, req);

      return users;
    } catch (error) {
      console.error("❌ Get all users error:", error);
      throw error;
    }
  },

  /**
   * Get user by ID
   */
  async getUserById(userId, req) {
    try {
      console.log("🔍 Getting user by ID:", userId);
      
      const user = await User.findById(userId)
        .populate('role', 'name permissions')
        .select('-password -twoFactorCode -twoFactorExpires');

      if (!user) {
        throw new Error('User not found');
      }

      console.log("✅ User found:", user.email);
      
      // Log the access
      await logger.auth("VIEW_USER", req.user.id, `Viewed user ${user.email}`, req, { targetUserId: userId });

      return user;
    } catch (error) {
      console.error("❌ Get user by ID error:", error);
      throw error;
    }
  },

  /**
   * Create new user
   */
  async createUser(userData, req) {
    try {
      console.log("🔄 Creating new user:", userData.email);
      
      const { email, password, firstname, lastname, specialite, role: roleId } = userData;

      // Validate required fields
      if (!email || !password || !firstname || !lastname || !roleId) {
        throw new Error('Missing required fields: email, password, firstname, lastname, role');
      }

      // Check if email already exists
      const existingUser = await User.findOne({ email });
      if (existingUser) {
        throw new Error('Email already in use');
      }

      // Validate role
      const role = await Role.findById(roleId);
      if (!role) {
        throw new Error('Invalid role specified');
      }

      // Validate specialty for doctors
      if (role.name === 'Doctor' && !specialite) {
        throw new Error('Specialty is required for doctors');
      }

      // Create user
      const user = new User({
        email,
        password,
        firstname,
        lastname,
        specialite,
        role: roleId,
        emailVerified: true, // Auto-verify for admin-created users
        active: true
      });

      await user.save();
      console.log("✅ User created:", user._id);

      // Get user with populated role for response
      const populatedUser = await User.findById(user._id)
        .populate('role', 'name permissions')
        .select('-password -twoFactorCode -twoFactorExpires');

      // Log the creation
      await logger.auth("CREATE_USER", req.user.id, `Created user ${email} with role ${role.name}`, req, { 
        targetUserId: user._id,
        targetUserEmail: email,
        role: role.name
      });

      // Notify other services
      try {
        await rabbitmq.sendMessage("user-events", {
          type: "user.created",
          userId: user._id.toString(),
          email: user.email,
          role: role.name,
          createdBy: req.user.id,
          timestamp: new Date().toISOString()
        });
      } catch (mqError) {
        console.error("⚠️ Failed to send user creation event:", mqError.message);
      }

      return populatedUser;
    } catch (error) {
      console.error("❌ Create user error:", error);
      throw error;
    }
  },

  /**
   * Update user
   */
  async updateUser(userId, updateData, req) {
    try {
      console.log("🔄 Updating user:", userId);
      
      const user = await User.findById(userId);
      if (!user) {
        throw new Error('User not found');
      }

      // Validate role if being updated
      if (updateData.role) {
        const role = await Role.findById(updateData.role);
        if (!role) {
          throw new Error('Invalid role specified');
        }
        
        // Check specialty requirement for doctors
        if (role.name === 'Doctor' && !updateData.specialite && !user.specialite) {
          throw new Error('Specialty is required for doctors');
        }
      }

      // Handle password update if provided
      if (updateData.password) {
        updateData.password = await bcrypt.hash(updateData.password, 10);
      }

      // Update user
      const updatedUser = await User.findByIdAndUpdate(
        userId,
        { $set: updateData },
        { new: true, runValidators: true }
      ).populate('role', 'name permissions').select('-password -twoFactorCode -twoFactorExpires');

      console.log("✅ User updated:", updatedUser.email);

      // Log the update
      await logger.auth("UPDATE_USER", req.user.id, `Updated user ${updatedUser.email}`, req, { 
        targetUserId: userId,
        updatedFields: Object.keys(updateData)
      });

      // Notify other services
      try {
        await rabbitmq.sendMessage("user-events", {
          type: "user.updated",
          userId: userId,
          email: updatedUser.email,
          updatedBy: req.user.id,
          updatedFields: Object.keys(updateData),
          timestamp: new Date().toISOString()
        });
      } catch (mqError) {
        console.error("⚠️ Failed to send user update event:", mqError.message);
      }

      return updatedUser;
    } catch (error) {
      console.error("❌ Update user error:", error);
      throw error;
    }
  },

  /**
   * Delete user
   */
  async deleteUser(userId, req) {
    try {
      console.log("🗑️ Deleting user:", userId);
      
      const user = await User.findById(userId);
      if (!user) {
        throw new Error('User not found');
      }

      // Prevent self-deletion
      if (userId === req.user.id) {
        throw new Error('Cannot delete your own account');
      }

      await User.findByIdAndDelete(userId);
      console.log("✅ User deleted:", user.email);

      // Log the deletion
      await logger.auth("DELETE_USER", req.user.id, `Deleted user ${user.email}`, req, { 
        targetUserId: userId,
        targetUserEmail: user.email
      });

      // Notify other services
      try {
        await rabbitmq.sendMessage("user-events", {
          type: "user.deleted",
          userId: userId,
          email: user.email,
          deletedBy: req.user.id,
          timestamp: new Date().toISOString()
        });
      } catch (mqError) {
        console.error("⚠️ Failed to send user deletion event:", mqError.message);
      }

      return { message: 'User deleted successfully' };
    } catch (error) {
      console.error("❌ Delete user error:", error);
      throw error;
    }
  },

  /**
   * Toggle user status (active/inactive)
   */
  async toggleUserStatus(userId, req) {
    try {
      console.log("🔄 Toggling user status:", userId);
      
      const user = await User.findById(userId);
      if (!user) {
        throw new Error('User not found');
      }

      // Prevent self-deactivation
      if (userId === req.user.id) {
        throw new Error('Cannot change your own account status');
      }

      // Toggle status
      user.active = !user.active;
      await user.save();

      // Get updated user with populated role
      const updatedUser = await User.findById(userId)
        .populate('role', 'name permissions')
        .select('-password -twoFactorCode -twoFactorExpires');

      const action = user.active ? 'activated' : 'deactivated';
      console.log(`✅ User ${action}:`, user.email);

      // Log the status change
      await logger.auth("TOGGLE_USER_STATUS", req.user.id, `${action} user ${user.email}`, req, { 
        targetUserId: userId,
        newStatus: user.active ? 'active' : 'inactive'
      });

      // Notify other services
      try {
        await rabbitmq.sendMessage("user-events", {
          type: "user.status_changed",
          userId: userId,
          email: user.email,
          newStatus: user.active,
          changedBy: req.user.id,
          timestamp: new Date().toISOString()
        });
      } catch (mqError) {
        console.error("⚠️ Failed to send user status change event:", mqError.message);
      }

      return {
        message: `User ${action} successfully`,
        user: updatedUser
      };
    } catch (error) {
      console.error("❌ Toggle user status error:", error);
      throw error;
    }
  },

  /**
   * Get all roles for user creation/editing
   */
  async getAllRoles(req) {
    try {
      console.log("🔍 Getting all roles...");
      
      const roles = await Role.find().sort({ name: 1 });
      
      console.log(`✅ Found ${roles.length} roles`);
      
      // Log the access
      await logger.auth("VIEW_ROLES", req.user.id, `Viewed all roles`, req);

      return roles;
    } catch (error) {
      console.error("❌ Get all roles error:", error);
      throw error;
    }
  },

  /**
   * Search users by query
   */
  async searchUsers(query, req) {
    try {
      console.log("🔍 Searching users with query:", query);
      
      const searchRegex = new RegExp(query, 'i');
      
      const users = await User.find({
        $or: [
          { firstname: searchRegex },
          { lastname: searchRegex },
          { email: searchRegex },
          { specialite: searchRegex }
        ]
      })
      .populate('role', 'name permissions')
      .select('-password -twoFactorCode -twoFactorExpires')
      .sort({ createdAt: -1 });

      console.log(`✅ Found ${users.length} users matching query`);
      
      // Log the search
      await logger.auth("SEARCH_USERS", req.user.id, `Searched users with query: ${query}`, req, { 
        query,
        resultsCount: users.length
      });

      return users;
    } catch (error) {
      console.error("❌ Search users error:", error);
      throw error;
    }
  }
};