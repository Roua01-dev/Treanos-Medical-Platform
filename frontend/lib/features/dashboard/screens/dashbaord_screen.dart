// lib/features/dashboard/screens/dashboard_screen.dart - Version complète et corrigée
import 'package:flutter/material.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/features/auth/screens/account_information_screen.dart';
import 'package:frontend/features/auth/screens/add_user_screen.dart';
import 'package:frontend/features/auth/screens/roles_list_screen.dart';
import 'package:frontend/features/auth/screens/security_privacy_screen.dart';
import 'package:frontend/features/auth/screens/users_list_screen.dart';
import 'package:frontend/features/patient/screens/add_patient_screen.dart';
import 'package:frontend/features/prescription/screens/add_medication_screen.dart';
import 'package:frontend/features/prescription/screens/medicationList._screen.dart';
import 'package:frontend/shared/widgets/sidebar_menu.dart';
import 'package:frontend/shared/widgets/top_app_bar.dart';
import 'package:frontend/features/dashboard/widgets/dashboard_content.dart';
import 'package:frontend/features/patient/screens/patient_list_screen.dart';

// Import providers for API calls
import 'package:frontend/features/auth/providers/auth_provider.dart';
import 'package:frontend/features/auth/providers/user_provider.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  final User user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Widget _currentContent;
  User? _currentUser; // Nullable pour éviter les erreurs de hot reload

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _currentContent = DashboardContent(user: currentUser);
  }

  // Getter sécurisé qui retourne toujours un User valide
  User get currentUser => _currentUser ?? widget.user;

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
            _currentContent = PatientManagementPage(
              onAddPatientPressed: _showAddPatientForm,
            );
          });
        },
      );
    });
  }

  // // ✅ CORRIGÉ: Handle account information update
  // Future<void> _handleAccountUpdate(Map<String, dynamic> updateData) async {
  //   try {
  //     debugPrint(
  //         '🔄 Dashboard: Handling account update for user ${currentUser.id}');
  //     debugPrint('📝 Update data: $updateData');

  //     // Vérifier que nous avons bien un utilisateur
  //     if (currentUser.id.isEmpty) {
  //       throw Exception('No valid user found for update');
  //     }

  //     // Get the user provider - vérifier qu'il est monté
  //     if (!mounted) {
  //       throw Exception('Widget is no longer mounted');
  //     }

  //     final userProvider = Provider.of<UserProvider>(context, listen: false);
  //     final authProvider = Provider.of<AuthProvider>(context, listen: false);

  //     debugPrint('📡 Calling API to update user...');

  //     // Call the API to update the user
  //     final success = await userProvider.updateUser(
  //       userId: currentUser.id,
  //       firstname: updateData['firstname'],
  //       lastname: updateData['lastname'],
  //       email: updateData['email'],
  //       specialite: updateData['specialite'],
  //     );

  //     if (success) {
  //       debugPrint('✅ User updated successfully in backend');

  //       // ✅ CORRECTION: Créer l'utilisateur mis à jour directement depuis les données
  //       final updatedUser = currentUser.copyWith(
  //         firstname: updateData['firstname'],
  //         lastname: updateData['lastname'],
  //         email: updateData['email'],
  //         specialite: updateData['specialite'],
  //       );

  //       if (mounted) {
  //         setState(() {
  //           _currentUser = updatedUser;
  //         });
  //         debugPrint('✅ Local user state updated');
  //         debugPrint(
  //             '📋 Updated user: ${updatedUser.firstname} ${updatedUser.lastname}');

  //         // Update auth provider if this is the current user
  //         if (authProvider.user?.id == currentUser.id) {
  //           debugPrint(
  //               'ℹ️ This is the current authenticated user - updating auth state');
  //           // Optionally refresh auth state here
  //         }
  //       } else {
  //         debugPrint('⚠️ Widget unmounted, skipping state update');
  //       }
  //     }

  //     else {
  //       final errorMsg = userProvider.errorMessage ?? 'Failed to update user';
  //       debugPrint('❌ Backend update failed: $errorMsg');
  //       throw Exception(errorMsg);
  //     }
  //   } catch (e) {
  //     debugPrint('❌ Error in dashboard account update: $e');
  //     rethrow; // Re-throw to let the AccountInformationScreen handle the error display
  //   }
  // }
  Future<void> _handleAccountUpdate(Map<String, dynamic> updateData) async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await userProvider.updateUser(
        userId: currentUser.id,
        firstname: updateData['firstname'],
        lastname: updateData['lastname'],
        email: updateData['email'],
        specialite: updateData['specialite'],
      );

      if (success && mounted) {
        final updatedUser = currentUser.copyWith(
          firstname: updateData['firstname'],
          lastname: updateData['lastname'],
          email: updateData['email'],
          specialite: updateData['specialite'],
        );

        // Update both local and auth states
        setState(() => _currentUser = updatedUser);
        authProvider.updateUser(updatedUser);

        // Force rebuild the account screen
        _currentContent = AccountInformationScreen(
          key: ValueKey('account_${updatedUser.id}_${DateTime.now()}'),
          user: updatedUser,
          onUpdate: _handleAccountUpdate,
        );

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            duration: Duration(seconds: 2),
            backgroundColor: Color(0xFF05A44F), // Green color
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: ${e.toString()}')),
        );
      }
    }
  }

  void _onMenuItemSelected(String menu) {
    setState(() {
      switch (menu) {
        case 'Dashboard':
          _currentContent = DashboardContent(user: currentUser);
          break;
        case 'Patient':
          _currentContent = PatientManagementPage(
            onAddPatientPressed: _showAddPatientForm,
          );
          break;
        case 'Medications':
          _currentContent = MedicationListScreen(
            onAddMedicationPressed: _showAddMedicationForm,
          );
          break;
        case 'Account Information':
          debugPrint(
              '🔄 Opening Account Information for user: ${currentUser.id}');
          _currentContent = AccountInformationScreen(
            key: ValueKey(
                'account_info_${currentUser.id}'), // Force la recréation
            user: currentUser,
            onUpdate: _handleAccountUpdate,
          );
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
      value: currentUser,
      child: Scaffold(
        body: Row(
          children: [
            SidebarMenu(onMenuItemSelected: _onMenuItemSelected),
            Expanded(
              child: Column(
                children: [
                  const TopAppBar(),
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

  @override
  void dispose() {
    debugPrint('🔄 DashboardScreen disposed');
    super.dispose();
  }
}
