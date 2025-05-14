// services/roleService.js
const Role = require('../models/Role');
const User = require('../models/User');
const logger = require('../utils/logger');
const { rabbitMQ } = require('../utils/rabbitmq');

module.exports = {
  /**
   * Create a new role
   * @param {String} name - Role name
   * @param {Array} permissions - Role permissions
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
    
    // Create role
    const role = await Role.create({ name, permissions });
    
    // Log role creation
    await logger.role('ROLE_CREATED', admin, name, `Role "${name}" created with permissions: ${permissions.join(', ')}`, req);
    
    // Notify other services
    await rabbitMQ.sendToService('user-service', 'role.created', {
      roleId: role._id,
      name: role.name,
      permissions: role.permissions
    });
    
    return role;
  },
  
  /**
   * Update a role
   * @param {String} roleId - Role ID
   * @param {Object} updates - Role updates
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
    
    // Update permissions if provided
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
      
      // Notify other services
      await rabbitMQ.sendToService('user-service', 'role.updated', {
        roleId: role._id,
        name: role.name,
        permissions: role.permissions
      });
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
    
    // Notify other services
    await rabbitMQ.sendToService('user-service', 'role.deleted', {
      roleId: role._id,
      name: role.name
    });
    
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
    
    // Notify other services
    await rabbitMQ.sendToService('user-service', 'user.role_changed', {
      userId: user._id,
      roleId: role._id,
      roleName: role.name
    });
    
    return user.toJSON();
  }
};