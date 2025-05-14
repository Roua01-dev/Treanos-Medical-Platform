// controllers/roleController.js
const roleService = require('../services/roleService');

module.exports = {
  /**
   * Get all roles
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   */
  async getRoles(req, res) {
    try {
      const roles = await roleService.getRoles();
      res.json(roles);
    } catch (err) {
      res.status(500).json({ error: err.message });
    }
  },
  
  /**
   * Get role by ID
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   */
  async getRoleById(req, res) {
    try {
      const { roleId } = req.params;
      const role = await roleService.getRoleById(roleId);
      res.json(role);
    } catch (err) {
      res.status(404).json({ error: err.message });
    }
  },
  
  /**
   * Create a new role
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   */
  async createRole(req, res) {
    try {
      const { name, permissions } = req.body;
      
      if (!name || !Array.isArray(permissions)) {
        return res.status(400).json({ error: 'Name and permissions array required' });
      }
      
      const role = await roleService.createRole(name, permissions, req.user.id, req);
      
      res.status(201).json(role);
    } catch (err) {
      res.status(400).json({ error: err.message });
    }
  },
  
  /**
   * Update a role
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   */
  async updateRole(req, res) {
    try {
      const { roleId } = req.params;
      const updates = req.body;
      
      const role = await roleService.updateRole(roleId, updates, req.user.id, req);
      
      res.json(role);
    } catch (err) {
      res.status(400).json({ error: err.message });
    }
  },
  
  /**
   * Delete a role
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   */
  async deleteRole(req, res) {
    try {
      const { roleId } = req.params;
      
      await roleService.deleteRole(roleId, req.user.id, req);
      
      res.json({ message: 'Role deleted successfully' });
    } catch (err) {
      res.status(400).json({ error: err.message });
    }
  },
  
  /**
   * Assign role to user
   * @param {Object} req - Express request
   * @param {Object} res - Express response
   */
  async assignRole(req, res) {
    try {
      const { userId, roleId } = req.body;
      
      if (!userId || !roleId) {
        return res.status(400).json({ error: 'User ID and role ID required' });
      }
      
      const user = await roleService.assignRole(userId, roleId, req.user.id, req);
      
      res.json({ message: 'Role assigned successfully', user });
    } catch (err) {
      res.status(400).json({ error: err.message });
    }
  }
};