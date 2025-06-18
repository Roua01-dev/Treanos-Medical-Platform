// lib/features/auth/widgets/edit_role_dialog.dart - Version avec recherche d'utilisateurs
import 'package:flutter/material.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:frontend/shared/widgets/forms/form_field.dart';

class EditRoleDialog extends StatefulWidget {
  final Map<String, dynamic> role;
  final List<String> allUsers;
  final List<String> allPermissions;
  final Future<void> Function(Map<String, dynamic>) onSave;

  const EditRoleDialog({
    super.key,
    required this.role,
    required this.allUsers,
    required this.allPermissions,
    required this.onSave,
  });

  @override
  State<EditRoleDialog> createState() => _EditRoleDialogState();
}

class _EditRoleDialogState extends State<EditRoleDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController
      _userSearchController; // ✅ Contrôleur pour la recherche
  late List<String> _selectedPermissions;
  late List<String> _selectedUsers;
  bool _isSaving = false;
  String _userSearchQuery = ''; // ✅ Query de recherche

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.role['name']);
    _userSearchController = TextEditingController();
    _selectedPermissions = List.from(widget.role['permissions'] ?? []);
    _selectedUsers = List.from(widget.role['users'] ?? []);

    // ✅ Listener pour la recherche d'utilisateurs
    _userSearchController.addListener(() {
      setState(() {
        _userSearchQuery = _userSearchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _userSearchController.dispose();
    super.dispose();
  }

  // ✅ Filtrer les utilisateurs selon la recherche
  List<String> get _filteredUsers {
    if (_userSearchQuery.isEmpty) {
      return widget.allUsers;
    }
    return widget.allUsers.where((user) {
      return user.toLowerCase().contains(_userSearchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final groupedPermissions = _groupPermissions(widget.allPermissions);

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
                                      child: Text(_selectedPermissions.length ==
                                              widget.allPermissions.length
                                          ? 'Deselect All'
                                          : 'Select All'),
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
                                // ✅ Header avec recherche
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
                                      child: Text(_selectedUsers.length ==
                                              _filteredUsers.length
                                          ? 'Deselect All'
                                          : 'Select All'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),

                                // ✅ Barre de recherche pour les utilisateurs
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: TextField(
                                    controller: _userSearchController,
                                    decoration: InputDecoration(
                                      hintText: 'Search users...',
                                      prefixIcon: Icon(
                                        Icons.search,
                                        size: 18,
                                        color: Colors.grey[600],
                                      ),
                                      suffixIcon: _userSearchQuery.isNotEmpty
                                          ? IconButton(
                                              icon: Icon(
                                                Icons.clear,
                                                size: 18,
                                                color: Colors.grey[600],
                                              ),
                                              onPressed: () {
                                                _userSearchController.clear();
                                              },
                                            )
                                          : null,
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      isDense: true,
                                    ),
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),

                                // ✅ Affichage du nombre d'utilisateurs sélectionnés
                                if (_selectedUsers.isNotEmpty)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue[50],
                                      borderRadius: BorderRadius.circular(4),
                                      border:
                                          Border.all(color: Colors.blue[200]!),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.group,
                                          size: 14,
                                          color: Colors.blue[700],
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${_selectedUsers.length} selected',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue[700],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // ✅ Liste des utilisateurs filtrés
                                Container(
                                  height: 320,
                                  decoration: BoxDecoration(
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: _filteredUsers.isEmpty
                                      ? Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                _userSearchQuery.isNotEmpty
                                                    ? Icons.search_off
                                                    : Icons.people_outline,
                                                size: 32,
                                                color: Colors.grey[400],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                _userSearchQuery.isNotEmpty
                                                    ? 'No users found'
                                                    : 'No users available',
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontSize: 14,
                                                ),
                                              ),
                                              if (_userSearchQuery.isNotEmpty)
                                                Text(
                                                  'Try a different search term',
                                                  style: TextStyle(
                                                    color: Colors.grey[500],
                                                    fontSize: 12,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        )
                                      : Column(
                                          children: [
                                            // ✅ Header avec info de filtrage
                                            if (_userSearchQuery.isNotEmpty)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey[100],
                                                  border: Border(
                                                    bottom: BorderSide(
                                                      color: Colors.grey[300]!,
                                                    ),
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      Icons.filter_list,
                                                      size: 14,
                                                      color: Colors.grey[600],
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      'Showing ${_filteredUsers.length} of ${widget.allUsers.length}',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: Colors.grey[600],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            // Liste scrollable des utilisateurs
                                            Expanded(
                                              child: ListView.builder(
                                                itemCount:
                                                    _filteredUsers.length,
                                                itemBuilder: (context, index) {
                                                  final user =
                                                      _filteredUsers[index];
                                                  final isSelected =
                                                      _selectedUsers
                                                          .contains(user);

                                                  return Container(
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? Colors.blue[50]
                                                          : Colors.transparent,
                                                      border: Border(
                                                        bottom: BorderSide(
                                                          color:
                                                              Colors.grey[200]!,
                                                          width: 0.5,
                                                        ),
                                                      ),
                                                    ),
                                                    child: CheckboxListTile(
                                                      title: Text(
                                                        user,
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          fontWeight: isSelected
                                                              ? FontWeight.w500
                                                              : FontWeight
                                                                  .normal,
                                                          color: isSelected
                                                              ? Colors.blue[800]
                                                              : Colors.black87,
                                                        ),
                                                      ),
                                                      value: isSelected,
                                                      onChanged: (bool? value) {
                                                        setState(() {
                                                          if (value == true) {
                                                            _selectedUsers
                                                                .add(user);
                                                          } else {
                                                            _selectedUsers
                                                                .remove(user);
                                                          }
                                                        });
                                                      },
                                                      dense: true,
                                                      contentPadding:
                                                          const EdgeInsets
                                                              .symmetric(
                                                        horizontal: 8,
                                                        vertical: 0,
                                                      ),
                                                      controlAffinity:
                                                          ListTileControlAffinity
                                                              .leading,
                                                      activeColor:
                                                          Colors.blue[600],
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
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
                    onPressed: _isSaving ? () {} : () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 16),
                  PrimaryButton(
                    text: _isSaving ? 'Saving...' : 'Save',
                    onPressed: _isSaving ? null : _saveChanges,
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
                    tristate: true,
                    onChanged: (value) {
                      setState(() {
                        if (allSelected) {
                          _selectedPermissions
                              .removeWhere((p) => entry.value.contains(p));
                        } else {
                          for (String perm in entry.value) {
                            if (!_selectedPermissions.contains(perm)) {
                              _selectedPermissions.add(perm);
                            }
                          }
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
                          for (String perm in entry.value) {
                            if (!_selectedPermissions.contains(perm)) {
                              _selectedPermissions.add(perm);
                            }
                          }
                        }
                      });
                    },
                    child: Text(
                      allSelected ? 'Deselect All' : 'Select All',
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 12,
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
                  final isSelected = _selectedPermissions.contains(perm);
                  return FilterChip(
                    label: Text(
                      perm.split('_')[0].toUpperCase(),
                      style: const TextStyle(fontSize: 11),
                    ),
                    selected: isSelected,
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
                      color:
                          isSelected ? const Color(0xFF4C9FD7) : Colors.black87,
                      fontWeight:
                          isSelected ? FontWeight.w500 : FontWeight.normal,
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
      if (_selectedPermissions.length == widget.allPermissions.length) {
        _selectedPermissions.clear();
      } else {
        _selectedPermissions = List.from(widget.allPermissions);
      }
    });
  }

  // ✅ Toggle all users (seulement ceux filtrés)
  void _toggleAllUsers() {
    setState(() {
      final filteredUsers = _filteredUsers;
      final allFilteredSelected =
          filteredUsers.every((user) => _selectedUsers.contains(user));

      if (allFilteredSelected) {
        // Retirer tous les utilisateurs filtrés
        _selectedUsers.removeWhere((user) => filteredUsers.contains(user));
      } else {
        // Ajouter tous les utilisateurs filtrés
        for (String user in filteredUsers) {
          if (!_selectedUsers.contains(user)) {
            _selectedUsers.add(user);
          }
        }
      }
    });
  }

  Map<String, List<String>> _groupPermissions(List<String> permissions) {
    final groups = <String, List<String>>{};

    for (var perm in permissions) {
      final parts = perm.split('_');
      if (parts.length >= 2) {
        final entity = parts.length > 2 ? parts.sublist(1).join('_') : parts[1];
        groups.putIfAbsent(entity, () => []).add(perm);
      } else {
        groups.putIfAbsent('general', () => []).add(perm);
      }
    }

    return groups;
  }

  Future<void> _saveChanges() async {
    if (_nameController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a role name'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (_selectedPermissions.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select at least one permission'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final updatedRole = {
        'id': widget.role['id'],
        'name': _nameController.text.trim(),
        'permissions': _selectedPermissions,
        'users': _selectedUsers,
      };

      debugPrint('Saving role: $updatedRole');
      await widget.onSave(updatedRole);
      debugPrint('Role saved successfully in dialog');
    } catch (e) {
      debugPrint('Error saving role in dialog: $e');

      if (mounted) {
        setState(() {
          _isSaving = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving role: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
