// services/roleService.js
const Role = require('../models/Role');
const User = require('../models/User');
const logger = require('../utils/logger');
const { rabbitMQ } = require('../utils/rabbitmq');

module.exports = {
  /**
   * Create a new role
   * @param {String} name - Role name
   * @param {Array} permissions - Role permissions (any custom strings)
   * @param {Object} admin - Admin creating the role
   * @param {Object} req - Express request object
   * @returns {Object} Created role
   */
  async createRole(name, permissions, admin, req) {
    // Validation
    if (!name || !permissions || !permissions.length) {
      throw new Error('Name and permissions required');
    }
    
    // Check if role already exists
    const existingRole = await Role.findOne({ name });
    if (existingRole) {
      throw new Error(`Role "${name}" already exists`);
    }
    
    // Create role with custom permissions (no validation against enum)
    const role = await Role.create({ name, permissions });
    
    // Log role creation
    await logger.role('ROLE_CREATED', admin, name, `Role "${name}" created with permissions: ${permissions.join(', ')}`, req);
    
    // Notify other services - Fixed method call
    try {
      await rabbitMQ.sendMessage('user-service-updates', {
        type: 'role.created',
        data: {
          roleId: role._id,
          name: role.name,
          permissions: role.permissions
        }
      });
    } catch (mqError) {
      console.error('Failed to notify other services about role creation:', mqError);
      // Don't fail the role creation if RabbitMQ fails
    }
    
    return role;
  },
  
  /**
   * Update a role
   * @param {String} roleId - Role ID
   * @param {Object} updates - Updates to apply
   * @param {Object} admin - Admin updating the role
   * @param {Object} req - Express request object
   * @returns {Object} Updated role
   */
  async updateRole(roleId, updates, admin, req) {
    // Find role
    const role = await Role.findById(roleId);
    if (!role) {
      throw new Error('Role not found');
    }
    
    // Check if trying to update protected roles
    if (role.name === 'Admin' && updates.name !== 'Admin') {
      throw new Error('Cannot rename Admin role');
    }
    
    // Track changes for logging
    const changes = [];
    
    // Update name if provided
    if (updates.name && updates.name !== role.name) {
      changes.push(`Name changed from "${role.name}" to "${updates.name}"`);
      role.name = updates.name;
    }
    
    // Update permissions if provided - accepting any custom permission strings
    if (updates.permissions) {
      const addedPermissions = updates.permissions.filter(p => !role.permissions.includes(p));
      const removedPermissions = role.permissions.filter(p => !updates.permissions.includes(p));
      
      if (addedPermissions.length) {
        changes.push(`Added permissions: ${addedPermissions.join(', ')}`);
      }
      
      if (removedPermissions.length) {
        changes.push(`Removed permissions: ${removedPermissions.join(', ')}`);
      }
      
      role.permissions = updates.permissions;
    }
    
    // Save only if there are changes
    if (changes.length > 0) {
      await role.save();
      
      // Log role update
      await logger.role('ROLE_UPDATED', admin, role.name, `Role "${role.name}" updated: ${changes.join('; ')}`, req);
      
      // Notify other services - Fixed method call
      try {
        await rabbitMQ.sendMessage('user-service-updates', {
          type: 'role.updated',
          data: {
            roleId: role._id,
            name: role.name,
            permissions: role.permissions
          }
        });
        
        // Find users with this role and update their tokens
        const users = await User.find({ role: roleId });
        for (const user of users) {
          // Generate new service token with updated permissions
          const jwtUtil = require('../utils/jwt');
          const serviceToken = jwtUtil.generateServiceToken({
            userId: user._id,
            role: role.name,
            permissions: role.permissions,
            timestamp: new Date().toISOString()
          });
          
          await rabbitMQ.sendMessage('auth-tokens', {
            type: 'token.updated',
            token: serviceToken,
            userId: user._id.toString(),
            action: 'permission_update'
          });
        }
      } catch (mqError) {
        console.error('Failed to notify other services about role update:', mqError);
        // Don't fail the role update if RabbitMQ fails
      }
    }

    return role;
  },

  /**
   * Delete a role
   * @param {String} roleId - Role ID
   * @param {Object} admin - Admin deleting the role
   * @param {Object} req - Express request object
   * @returns {Boolean} Success status
   */
  async deleteRole(roleId, admin, req) {
    // Find role
    const role = await Role.findById(roleId);
    if (!role) {
      throw new Error('Role not found');
    }
    
    // Check if trying to delete protected roles
    if (['Admin', 'Doctor', 'Secretary', 'User'].includes(role.name)) {
      throw new Error(`Cannot delete default role: ${role.name}`);
    }
    
    // Check if role is assigned to any users
    const usersWithRole = await User.countDocuments({ role: roleId });
    if (usersWithRole > 0) {
      throw new Error(`Cannot delete role "${role.name}" as it is assigned to ${usersWithRole} user(s)`);
    }
    
    // Delete role
    await role.deleteOne();
    
    // Log role deletion
    await logger.role('ROLE_DELETED', admin, role.name, `Role "${role.name}" deleted`, req);
    
    // Notify other services - Fixed method call
    try {
      await rabbitMQ.sendMessage('user-service-updates', {
        type: 'role.deleted',
        data: {
          roleId: role._id,
          name: role.name
        }
      });
    } catch (mqError) {
      console.error('Failed to notify other services about role deletion:', mqError);
      // Don't fail the role deletion if RabbitMQ fails
    }
    
    return true;
  },
  
  /**
   * Get all roles
   * @returns {Array} Roles
   */
  async getRoles() {
    return Role.find().sort('name');
  },
  
  /**
   * Get role by ID
   * @param {String} roleId - Role ID
   * @returns {Object} Role
   */
  async getRoleById(roleId) {
    const role = await Role.findById(roleId);
    if (!role) {
      throw new Error('Role not found');
    }
    
    return role;
  },
  
  /**
   * Assign role to user
   * @param {String} userId - User ID
   * @param {String} roleId - Role ID
   * @param {Object} admin - Admin assigning the role
   * @param {Object} req - Express request object
   * @returns {Object} Updated user
   */
  async assignRole(userId, roleId, admin, req) {
    // Find user
    const user = await User.findById(userId);
    if (!user) {
      throw new Error('User not found');
    }
    
    // Find role
    const role = await Role.findById(roleId);
    if (!role) {
      throw new Error('Role not found');
    }
    
    // Get old role for logging
    const oldRole = await Role.findById(user.role);
    
    // Update user role
    user.role = role._id;
    await user.save();
    
    // Log role assignment
    await logger.user(
      'ROLE_ASSIGNED', 
      admin, 
      user, 
      `Role changed from "${oldRole?.name || 'None'}" to "${role.name}" for user ${user.email}`,
      req
    );
    
    // Notify other services - Fixed method call
    try {
      await rabbitMQ.sendMessage('user-service-updates', {
        type: 'user.role_changed',
        data: {
          userId: user._id,
          roleId: role._id,
          roleName: role.name
        }
      });
    } catch (mqError) {
      console.error('Failed to notify other services about role assignment:', mqError);
      // Don't fail the role assignment if RabbitMQ fails
    }
    
    return user.toJSON();
  },
  
  /**
   * Get all unique permissions from all roles
   * @returns {Array} Unique permission strings
   */
  async getAllPermissions() {
    const roles = await Role.find({}, 'permissions');
    
    // Extract all permissions and remove duplicates
    const allPermissions = new Set();
    
    roles.forEach(role => {
      if (role.permissions && role.permissions.length > 0) {
        role.permissions.forEach(permission => {
          allPermissions.add(permission);
        });
      }
    });
    
    return Array.from(allPermissions).sort();
  },
  
  /**
   * Add a new permission to a role
   * @param {String} roleId - Role ID
   * @param {String} permission - Permission string to add
   * @param {Object} admin - Admin adding the permission
   * @param {Object} req - Express request object
   * @returns {Object} Updated role
   */
  async addPermission(roleId, permission, admin, req) {
    // Find role
    const role = await Role.findById(roleId);
    if (!role) {
      throw new Error('Role not found');
    }
    
    // Check if permission already exists in this role
    if (role.permissions.includes(permission)) {
      throw new Error(`Permission "${permission}" already exists in this role`);
    }
    
    // Add the permission
    role.permissions.push(permission);
    await role.save();
    
    // Log permission addition
    await logger.role(
      'PERMISSION_ADDED', 
      admin, 
      role.name, 
      `Permission "${permission}" added to role "${role.name}"`, 
      req
    );
    
    // Notify other services - Fixed method call
    try {
      await rabbitMQ.sendMessage('user-service-updates', {
        type: 'role.updated',
        data: {
          roleId: role._id,
          name: role.name,
          permissions: role.permissions
        }
      });
    } catch (mqError) {
      console.error('Failed to notify other services about permission addition:', mqError);
      // Don't fail the permission addition if RabbitMQ fails
    }
    
    return role;
  },
  
  /**
   * Remove a permission from a role
   * @param {String} roleId - Role ID
   * @param {String} permission - Permission string to remove
   * @param {Object} admin - Admin removing the permission
   * @param {Object} req - Express request object
   * @returns {Object} Updated role
   */
  async removePermission(roleId, permission, admin, req) {
    // Find role
    const role = await Role.findById(roleId);
    if (!role) {
      throw new Error('Role not found');
    }
    
    // Check if permission exists in this role
    if (!role.permissions.includes(permission)) {
      throw new Error(`Permission "${permission}" does not exist in this role`);
    }
    
    // Remove the permission
    role.permissions = role.permissions.filter(p => p !== permission);
    await role.save();
    
    // Log permission removal
    await logger.role(
      'PERMISSION_REMOVED', 
      admin, 
      role.name, 
      `Permission "${permission}" removed from role "${role.name}"`, 
      req
    );
    
    // Notify other services - Fixed method call
    try {
      await rabbitMQ.sendMessage('user-service-updates', {
        type: 'role.updated',
        data: {
          roleId: role._id,
          name: role.name,
          permissions: role.permissions
        }
      });
    } catch (mqError) {
      console.error('Failed to notify other services about permission removal:', mqError);
      // Don't fail the permission removal if RabbitMQ fails
    }
    
    return role;
  }
};