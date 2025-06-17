// lib/features/auth/widgets/edit_user_dialog.dart - Version intégrée avec l'API
import 'package:flutter/material.dart';
import 'package:frontend/core/constants/primary_button.dart';
import 'package:frontend/core/constants/secondary_button.dart';
import 'package:frontend/shared/widgets/forms/form_field.dart';
import 'package:frontend/features/auth/providers/user_provider.dart';
import 'package:provider/provider.dart';

class EditUserDialog extends StatefulWidget {
  final Map<String, dynamic> user;
  final Function(Map<String, dynamic>) onSave;

  const EditUserDialog({
    super.key,
    required this.user,
    required this.onSave,
  });

  @override
  State<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<EditUserDialog> {
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _specialiteController;
  late String? _selectedRoleId;
  late bool _isActive;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _firstNameController =
        TextEditingController(text: widget.user['firstname'] ?? '');
    _lastNameController =
        TextEditingController(text: widget.user['lastname'] ?? '');
    _emailController = TextEditingController(text: widget.user['email'] ?? '');
    _specialiteController =
        TextEditingController(text: widget.user['specialite'] ?? '');
    _selectedRoleId = null; // Will be set when roles are loaded
    _isActive = widget.user['status'] == 'Active';
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _specialiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(
            minWidth: 500,
            maxWidth: 700,
            maxHeight: 750,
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
              const Text(
                'Edit User',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Consumer<UserProvider>(
                    builder: (context, userProvider, child) {
                      final roles = userProvider.roles;

                      // Set initial role ID if not set
                      if (_selectedRoleId == null && roles.isNotEmpty) {
                        final currentRole = roles.firstWhere(
                          (role) => role.name == widget.user['role'],
                          orElse: () => roles.first,
                        );
                        _selectedRoleId = currentRole.id;
                      }

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AppFormField(
                                  label: 'First Name',
                                  controller: _firstNameController,
                                  required: true,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: AppFormField(
                                  label: 'Last Name',
                                  controller: _lastNameController,
                                  required: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          AppFormField(
                            label: 'Email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            required: true,
                          ),
                          const SizedBox(height: 16),
                          AppFormField(
                            label: 'Specialité (pour les docteurs)',
                            controller: _specialiteController,
                            //       hint: 'Ex: Cardiologie, Pneumologie...',
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: roles.isEmpty
                                    ? const CircularProgressIndicator()
                                    : AppDropdownField<String>(
                                        label: 'Role',
                                        value: _selectedRoleId,
                                        items: roles
                                            .map((role) => DropdownMenuItem(
                                                  value: role.id,
                                                  child: Text(role.name),
                                                ))
                                            .toList(),
                                        onChanged: (value) => setState(
                                            () => _selectedRoleId = value),
                                        required: true,
                                      ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 2,
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: _isActive,
                                      onChanged: (value) => setState(
                                          () => _isActive = value ?? true),
                                    ),
                                    const Text('Active'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SecondaryButton(
                    text: 'Cancel',
                    onPressed:
                        _isLoading ? () {} : () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 16),
                  PrimaryButton(
                    text: _isLoading ? 'Saving...' : 'Save',
                    onPressed: _isLoading ? null : _saveChanges,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveChanges() async {
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _selectedRoleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final updatedUserData = {
      'firstname': _firstNameController.text.trim(),
      'lastname': _lastNameController.text.trim(),
      'email': _emailController.text.trim(),
      'specialite': _specialiteController.text.trim(),
      'roleId': _selectedRoleId!,
      'status': _isActive ? 'Active' : 'Blocked',
    };

    try {
      widget.onSave(updatedUserData);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving user: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
