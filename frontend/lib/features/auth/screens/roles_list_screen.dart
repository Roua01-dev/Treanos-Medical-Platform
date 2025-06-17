import 'package:flutter/material.dart';
import 'package:frontend/core/constants/button_styles.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/features/auth/widgets/edit_role_dialog.dart';
import 'package:frontend/features/auth/widgets/role_row.dart';
import 'package:frontend/features/auth/widgets/roles_table_header.dart';

class RolesScreen extends StatefulWidget {
  const RolesScreen({super.key});

  @override
  State<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends State<RolesScreen> {
  List<Map<String, dynamic>> roles = [
    {
      'name': 'Admin',
      'permissions': [
        'create_patient',
        'read_patient',
        'update_patient',
        'delete_patient',
        'create_consultation',
        'read_consultation',
        'update_consultation',
        'delete_consultation',
        'create_prescription',
        'read_prescription',
        'update_prescription',
        'delete_prescription',
        'create_role',
        'read_role',
        'update_role',
        'delete_role',
        'create_users',
        'read_users',
        'update_users',
        'delete_users',
      ],
      'users': ['Admin User', 'Super Admin'],
    },
  ];

  final List<String> allUsers = [
    'Admin User',
    'Super Admin',
    'Dr. Smith',
    'Dr. Johnson',
    'Dr. Williams',
    'Nurse Brown',
    'Nurse Davis',
    'Nurse Miller',
    'Receptionist Wilson',
    'Receptionist Moore'
  ];

  Widget _buildRoleList() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            const RolesTableHeader(),
            const Divider(height: 1, thickness: 1),
            Expanded(
              child: ListView.builder(
                itemCount: roles.length,
                itemBuilder: (context, index) {
                  return RoleRow(
                    role: roles[index],
                    onEditPressed: () => _editRole(index),
                    onDeletePressed: () => _deleteRole(index),
                    onPermissionChanged: (permission, isChecked) =>
                        _confirmPermissionChange(index, permission, isChecked),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmPermissionChange(
      int roleIndex, String permission, bool isChecked) async {
    // If adding permission, no confirmation needed
    if (isChecked) {
      setState(() {
        roles[roleIndex]['permissions'].add(permission);
      });
      return;
    }

    // If removing permission, show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Permission'),
        content: Text(
            'Are you sure you want to remove the "$permission" permission from "${roles[roleIndex]['name']}" role?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        roles[roleIndex]['permissions'].remove(permission);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Permission "$permission" removed successfully'),
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  void _deleteRole(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Role'),
        content: const Text('Are you sure you want to delete this role?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => roles.removeAt(index));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Role deleted successfully')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _editRole(int index) async {
    final updatedRole = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => EditRoleDialog(
        role: roles[index],
        allUsers: allUsers,
        onSave: (updatedRole) async => Navigator.pop(context, updatedRole),
      ),
    );

    if (updatedRole != null) {
      setState(() => roles[index] = updatedRole);
    }
  }

  Future<void> _addRole() async {
    final newRole = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => EditRoleDialog(
        role: const {
          'name': '',
          'permissions': [],
          'users': [],
        },
        allUsers: allUsers,
        onSave: (newRole) async => Navigator.pop(context, newRole),
      ),
    );

    if (newRole != null) {
      setState(() => roles.add(newRole));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Roles Management',
            style: TextStyle(color: Colors.black)),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add, color: Colors.white),
              label:
                  const Text('Add Role', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF05A44F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: _addRole,
            ),
          ),
        ],
      ),
      body: _buildRoleList(),
    );
  }
}
