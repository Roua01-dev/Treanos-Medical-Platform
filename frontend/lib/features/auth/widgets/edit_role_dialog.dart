import 'package:flutter/material.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:frontend/shared/widgets/forms/form_field.dart';

class EditRoleDialog extends StatefulWidget {
  final Map<String, dynamic> role;
  final List<String> allUsers;
  final Future<void> Function(Map<String, dynamic>) onSave;

  const EditRoleDialog({
    super.key,
    required this.role,
    required this.allUsers,
    required this.onSave,
  });

  @override
  State<EditRoleDialog> createState() => _EditRoleDialogState();
}

class _EditRoleDialogState extends State<EditRoleDialog> {
  late final TextEditingController _nameController;
  late List<String> _selectedPermissions;
  late List<String> _selectedUsers;
  bool _isSaving = false;

  final List<String> _allPermissions = [
    'create_patient',
    'read_patient',
    'update_patient',
    'delete_patient',
    'create_medical_history',
    'read_medical_history',
    'update_medical_history',
    'delete_medical_history',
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
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.role['name']);
    _selectedPermissions = List.from(widget.role['permissions'] ?? []);
    _selectedUsers = List.from(widget.role['users'] ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groupedPermissions = _groupPermissions(_allPermissions);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(
            minWidth: 800,
            maxWidth: 1000,
            maxHeight: 700,
          ),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.role['name'].isEmpty ? 'Add New Role' : 'Edit Role',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      AppFormField(
                        label: 'Role Name',
                        controller: _nameController,
                        required: true,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Permissions Section
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'PERMISSIONS',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF4C9FD7),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _toggleAllPermissions,
                                      child: const Text('Select All'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ..._buildPermissionGroups(groupedPermissions),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          // Users Section
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'ASSIGNED USERS',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF4C9FD7),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: _toggleAllUsers,
                                      child: const Text('Select All'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  height: 400,
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ListView.builder(
                                    itemCount: widget.allUsers.length,
                                    itemBuilder: (context, index) {
                                      final user = widget.allUsers[index];
                                      return CheckboxListTile(
                                        title: Text(user),
                                        value: _selectedUsers.contains(user),
                                        onChanged: (bool? value) {
                                          setState(() {
                                            if (value == true) {
                                              _selectedUsers.add(user);
                                            } else {
                                              _selectedUsers.remove(user);
                                            }
                                          });
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SecondaryButton(
                    text: 'Cancel',
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 16),
                  PrimaryButton(
                    text: 'Save',
                    onPressed: _isSaving ? () {} : _saveChanges,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPermissionGroups(
      Map<String, List<String>> groupedPermissions) {
    return groupedPermissions.entries.map((entry) {
      final allSelected =
          entry.value.every((p) => _selectedPermissions.contains(p));

      return Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    entry.key.replaceAll('_', ' ').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  const Spacer(),
                  Checkbox(
                    value: allSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedPermissions.addAll(entry.value);
                        } else {
                          _selectedPermissions
                              .removeWhere((p) => entry.value.contains(p));
                        }
                      });
                    },
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        if (allSelected) {
                          _selectedPermissions
                              .removeWhere((p) => entry.value.contains(p));
                        } else {
                          _selectedPermissions.addAll(entry.value);
                        }
                      });
                    },
                    child: Text(
                      'Select All',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: entry.value.map((perm) {
                  return FilterChip(
                    label: Text(perm.split('_')[0]),
                    selected: _selectedPermissions.contains(perm),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedPermissions.add(perm);
                        } else {
                          _selectedPermissions.remove(perm);
                        }
                      });
                    },
                    selectedColor: const Color(0xFF4C9FD7).withOpacity(0.2),
                    checkmarkColor: const Color(0xFF4C9FD7),
                    labelStyle: TextStyle(
                      color: _selectedPermissions.contains(perm)
                          ? const Color(0xFF4C9FD7)
                          : Colors.black,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  void _toggleAllPermissions() {
    setState(() {
      if (_selectedPermissions.length == _allPermissions.length) {
        _selectedPermissions.clear();
      } else {
        _selectedPermissions = List.from(_allPermissions);
      }
    });
  }

  void _toggleAllUsers() {
    setState(() {
      if (_selectedUsers.length == widget.allUsers.length) {
        _selectedUsers.clear();
      } else {
        _selectedUsers = List.from(widget.allUsers);
      }
    });
  }

  Map<String, List<String>> _groupPermissions(List<String> permissions) {
    final groups = <String, List<String>>{};

    for (var perm in permissions) {
      final parts = perm.split('_');
      if (parts.length == 2) {
        final entity = parts[1];
        groups.putIfAbsent(entity, () => []).add(perm);
      }
    }

    return groups;
  }

  Future<void> _saveChanges() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a role name')),
      );
      return;
    }
    setState(() {
      _isSaving = true;
    });

    try {
      final updatedRole = {
        'name': _nameController.text,
        'permissions': _selectedPermissions,
        'users': _selectedUsers,
      };

      debugPrint('Saving role: $updatedRole');
      await widget.onSave(updatedRole);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving role: $e')),
        );
      }
    }
  }
}
