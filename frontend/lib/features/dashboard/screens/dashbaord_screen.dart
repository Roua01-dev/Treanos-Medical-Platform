import 'package:flutter/material.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/features/auth/screens/account_information_screen.dart';
import 'package:frontend/features/auth/screens/add_user_screen.dart';
import 'package:frontend/features/auth/screens/roles_list_screen.dart';
import 'package:frontend/features/auth/screens/users_list_screen.dart';
import 'package:frontend/features/patient/screens/add_patient_screen.dart';

import 'package:frontend/features/auth/screens/security_privacy_screen.dart';

import 'package:frontend/features/prescription/screens/medicationList._screen.dart';
import 'package:frontend/features/prescription/screens/add_medication_screen.dart';
import 'package:frontend/shared/widgets/sidebar_menu.dart';
import 'package:frontend/shared/widgets/top_app_bar.dart';
import 'package:frontend/features/dashboard/widgets/dashboard_content.dart';
import 'package:frontend/features/patient/screens/patient_list_screen.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  final User user;
  const DashboardScreen({super.key, required this.user});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Widget _currentContent;
  @override
  void initState() {
    super.initState();
    _currentContent = DashboardContent(user: widget.user);
  }

  void _showAddMedicationForm() {
    setState(() {
      _currentContent = MedicationForm(
        onBack: () {
          setState(() {
            _currentContent = MedicationListScreen(
              onAddMedicationPressed: _showAddMedicationForm,
            );
          });
        },
        onCancel: () {
          setState(() {
            _currentContent = MedicationListScreen(
              onAddMedicationPressed: _showAddMedicationForm,
            );
          });
        },
      );
    });
  }

  void _showAddUserForm() {
    setState(() {
      _currentContent = UsersListScreen(
        onAddUserPressed: () {
          setState(() {
            _currentContent = AddUserForm(
              onBack: () {
                setState(() {
                  _currentContent = UsersListScreen(
                    onAddUserPressed: _showAddUserForm,
                  );
                });
              },
              onSave: (newUser) {
                // Ici vous devriez gérer l'ajout réel de l'utilisateur
                // Pour l'instant, on retourne simplement à la liste
                setState(() {
                  _currentContent = UsersListScreen(
                    onAddUserPressed: _showAddUserForm,
                  );
                });
              },
            );
          });
        },
      );
    });
  }

  void _showAddPatientForm() {
    setState(() {
      _currentContent = AddPatientScreen(
        onBack: () {
          setState(() {
            _currentContent =
                PatientManagementPage(onAddPatientPressed: _showAddPatientForm);
          });
        },
      );
    });
  }

  void _onMenuItemSelected(String menu) {
    setState(() {
      switch (menu) {
        case 'Dashboard':
          _currentContent = DashboardContent(user: widget.user);
          break;
        case 'Patient':
          _currentContent =
              PatientManagementPage(onAddPatientPressed: _showAddPatientForm);
          break;
        case 'Medications':
          _currentContent = MedicationListScreen(
            onAddMedicationPressed: _showAddMedicationForm,
          );
          break;
        case 'Account Information':
          _currentContent = AccountInformationScreen(user: widget.user);
          break;
        case 'Users':
          _currentContent = UsersListScreen(
            onAddUserPressed: _showAddUserForm,
          );
          break;
        case 'Roles':
          _currentContent = const RolesScreen();
          break;
        case 'Security & Privacy':
          _currentContent = const SecurityPrivacyScreen();
          break;
        default:
          _currentContent = const Center(child: Text('Coming soon...'));
      }
    });
  }

  Widget _buildSettingsContent(String title) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getSettingsIcon(title),
            size: 64,
            color: Colors.blueGrey[300],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This is the $title page',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getSettingsIcon(String title) {
    switch (title) {
      case 'Account Information':
        return Icons.account_circle;
      case 'Users Management':
        return Icons.people_alt;
      case 'Roles Management':
        return Icons.admin_panel_settings;
      case 'Security & Privacy Settings':
        return Icons.security;
      default:
        return Icons.settings;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Provider<User>.value(
      value: widget.user,
      child: Scaffold(
        body: Row(
          children: [
            SidebarMenu(onMenuItemSelected: _onMenuItemSelected),
            Expanded(
              child: Column(
                children: [
                  const TopAppBar(), // Maintenant sans paramètre
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: _currentContent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
