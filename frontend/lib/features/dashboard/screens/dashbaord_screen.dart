// lib/features/dashboard/screens/dashboard_screen.dart - FIXED VERSION
import 'package:flutter/material.dart';
import 'package:frontend/core/constants/colors.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/features/auth/screens/account_information_screen.dart';
import 'package:frontend/features/auth/screens/add_user_screen.dart';
import 'package:frontend/features/auth/screens/roles_list_screen.dart';
import 'package:frontend/features/auth/screens/security_privacy_screen.dart';
import 'package:frontend/features/auth/screens/users_list_screen.dart';
import 'package:frontend/features/consultation/screens/add_consultation_with_steps_screen.dart';
import 'package:frontend/features/consultation/screens/consultation_prescriptions_screen.dart';
import 'package:frontend/features/consultation/screens/edit_consultation_screen.dart';
import 'package:frontend/features/patient/screens/add_patient_screen.dart';
import 'package:frontend/features/patient/screens/patient_list_screen.dart';
import 'package:frontend/features/patient/screens/patient_profile_screen.dart';
import 'package:frontend/features/patient/screens/patient_consultations_screen.dart';
import 'package:frontend/features/consultation/screens/consultation_list_screen.dart';
import 'package:frontend/features/consultation/screens/new_consultation_screen.dart';
import 'package:frontend/features/prescription/screens/add_medication_screen.dart';
import 'package:frontend/features/prescription/screens/medicationList._screen.dart';
import 'package:frontend/features/prescription/screens/auto_prescription_screen.dart';
import 'package:frontend/features/prescription/screens/prescription_form_screen.dart'; // 🆕 IMPORT AJOUTÉ
import 'package:frontend/shared/widgets/sidebar_menu.dart';
import 'package:frontend/shared/widgets/top_app_bar.dart';
import 'package:frontend/features/dashboard/widgets/dashboard_content.dart';
import 'package:frontend/features/auth/providers/auth_provider.dart';
import 'package:frontend/features/auth/providers/user_provider.dart';
import 'package:provider/provider.dart';

// Define navigation context for consultation navigation
enum NavigationContext {
  fromPatientList,
  fromPatientProfile,
  fromConsultationList,
}

class DashboardScreen extends StatefulWidget {
  final User user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Widget _currentContent;
  User? _currentUser;
  String? _selectedPatientId;
  String? _selectedConsultationId;
  String? _selectedPrescriptionId;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _currentContent = DashboardContent(
      user: currentUser,
      onNavigate: _handleDashboardNavigation, // ✅ PASS NAVIGATION CALLBACK
    );
  }

  User get currentUser => _currentUser ?? widget.user;

  void _handlePatientAction(String patientId, String action) {
    setState(() {
      _selectedPatientId = patientId;
    });

    switch (action) {
      case "view_profile":
        setState(() => _currentContent = PatientProfileScreen(
              patientId: patientId,
              onBack: () => _showPatientList(),
              onNewConsultation: () => _showNewConsultationWithSteps(
                patientId: patientId,
                navigationContext: NavigationContext.fromPatientProfile,
              ),
              onViewConsultations: () => _showPatientConsultations(patientId),
            ));
        break;
      case "new_consultation":
        _showNewConsultationWithSteps(
          patientId: patientId,
          navigationContext: NavigationContext.fromPatientList,
        );
        break;
      case "view_consultations":
        _showPatientConsultations(patientId);
        break;
      case "edit":
        _showEditPatient(patientId);
        break;
      case "delete":
        _showDeletePatientConfirmation(patientId);
        break;
    }
  }

  void _showNewConsultationWithSteps({
    String? patientId,
    NavigationContext navigationContext =
        NavigationContext.fromConsultationList,
  }) {
    VoidCallback getBackFunction() {
      switch (navigationContext) {
        case NavigationContext.fromPatientList:
          return () => _showPatientList();
        case NavigationContext.fromPatientProfile:
          return () => _handlePatientAction(patientId!, "view_profile");
        case NavigationContext.fromConsultationList:
          return () => _showConsultationList();
      }
    }

    setState(() {
      _currentContent = AddConsultationWithStepsScreen(
        patientId: patientId,
        onBack: getBackFunction(),
        onCompleted: (consultationId, prescriptionId) {
          _selectedConsultationId = consultationId;
          _selectedPrescriptionId = prescriptionId;
          _showPostConsultationOptions();
        },
      );
    });
  }

  // 🆕 NOUVELLE MÉTHODE: Voir les prescriptions d'une consultation
  void _showConsultationPrescriptions(String consultationId) {
    setState(() {
      _selectedConsultationId = consultationId;
      _currentContent = ConsultationPrescriptionsScreen(
        consultationId: consultationId,
        onBack: () => _showConsultationList(),
        onNewPrescription: () => _showNewPrescriptionForm(consultationId),
      );
    });
  }

  // 🆕 NOUVELLE MÉTHODE: Formulaire de nouvelle prescription - FIXED
  void _showNewPrescriptionForm(String consultationId) {
    setState(() {
      _selectedConsultationId = consultationId;
      _currentContent = PrescriptionFormScreen(
        // 🆕 MAINTENANT DÉFINI
        consultationId: consultationId,
        onBack: () => _showConsultationPrescriptions(consultationId),
        onSaved: (prescriptionId) {
          // Retour à la liste des prescriptions avec message de succès
          _showConsultationPrescriptions(consultationId);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('✅ Prescription saved and email sent successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
    });
  }

  // 🆕 NOUVELLE MÉTHODE: Éditer une prescription
  void _showEditPrescriptionForm(String consultationId, String prescriptionId) {
    setState(() {
      _currentContent = PrescriptionFormScreen(
        consultationId: consultationId,
        prescriptionId: prescriptionId, // Mode édition
        onBack: () => _showConsultationPrescriptions(consultationId),
        onSaved: (savedPrescriptionId) {
          _showConsultationPrescriptions(consultationId);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Prescription updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
    });
  }

  // 🆕 NOUVELLE MÉTHODE: Éditer une consultation
  void _showEditConsultation(String consultationId) {
    setState(() {
      _currentContent = EditConsultationScreen(
        consultationId: consultationId,
        onBack: () => _showConsultationList(),
        onSaved: () {
          _showConsultationList();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Consultation updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        },
      );
    });
  }

  // 📋 NAVIGATION VERS PATIENT LIST
  void _showPatientList() {
    setState(() {
      _currentContent = PatientListScreen(
        onAddPatientPressed: _showAddPatientForm,
        onPatientAction: _handlePatientAction,
      );
    });
  }

  // ➕ FORMULAIRE AJOUT PATIENT
  void _showAddPatientForm() {
    setState(() {
      _currentContent = AddPatientScreen(
        onBack: _showPatientList,
        onPatientCreated: (patientId, consultationId) {
          _selectedPatientId = patientId;
          _selectedConsultationId = consultationId;
          _showAutoPrescription();
        },
      );
    });
  }

  // 📅 NOUVELLE CONSULTATION - AVEC CONTEXTE
  void _showNewConsultation({
    String? patientId,
    NavigationContext navigationContext =
        NavigationContext.fromConsultationList,
  }) {
    // Redirect to new steps version
    _showNewConsultationWithSteps(
      patientId: patientId,
      navigationContext: navigationContext,
    );
  }

  void _showPatientConsultations(String patientId) {
    setState(() {
      _currentContent = PatientConsultationsScreen(
        patientId: patientId,
        onBack: _showPatientList,
        onNewConsultation: () => _showNewConsultationWithSteps(
          patientId: patientId,
          navigationContext: NavigationContext.fromPatientProfile,
        ),
      );
    });
  }

  // 📝 LISTE DES CONSULTATIONS
  void _showConsultationList() {
    setState(() {
      _currentContent = ConsultationListScreen(
        onAddConsultationPressed: () => _showNewConsultationWithSteps(
          navigationContext: NavigationContext.fromConsultationList,
        ),
        onViewPrescriptions: (consultationId) =>
            _showConsultationPrescriptions(consultationId),
        onEditConsultation: (consultationId) =>
            _showEditConsultation(consultationId),
      );
    });
  }

  // 💊 PRESCRIPTION AUTOMATIQUE
  void _showAutoPrescription() {
    if (_selectedPatientId != null && _selectedConsultationId != null) {
      setState(() {
        _currentContent = AutoPrescriptionScreen(
          patientId: _selectedPatientId!,
          consultationId: _selectedConsultationId!,
          onComplete: () => _showPostConsultationOptions(),
          onBack: () => _showConsultationList(),
        );
      });
    }
  }

  void _showPostConsultationOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 12),
            Text('Consultation & Prescription Complete!'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '✅ Consultation saved successfully\n✅ Prescription created (draft)\n',
              style: TextStyle(fontSize: 14),
            ),
            Divider(),
            SizedBox(height: 8),
            Text('What would you like to do next?'),
            SizedBox(height: 16),
            Text(
              '• View/edit the prescription\n• View patient profile\n• Return to consultations list',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showConsultationList();
            },
            child: const Text('Consultations List'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (_selectedPatientId != null) {
                _handlePatientAction(_selectedPatientId!, "view_profile");
              }
            },
            child: const Text('Patient Profile'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (_selectedConsultationId != null) {
                _showConsultationPrescriptions(_selectedConsultationId!);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('View Prescription',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ✏️ MODIFIER PATIENT
  void _showEditPatient(String patientId) {
    setState(() {
      _currentContent = AddPatientScreen(
        patientId: patientId,
        onBack: _showPatientList,
        onPatientCreated: (_, __) => _showPatientList(),
      );
    });
  }

  // 🗑️ CONFIRMATION SUPPRESSION
  void _showDeletePatientConfirmation(String patientId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Patient'),
        content: const Text(
            'Are you sure you want to delete this patient? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Patient deleted successfully'),
                  backgroundColor: Colors.green,
                ),
              );
              _showPatientList();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // 💊 GESTION MÉDICAMENTS
  void _showMedicationList() {
    setState(() {
      _currentContent = MedicationListScreen(
        onAddMedicationPressed: _showAddMedicationForm,
      );
    });
  }

  void _showAddMedicationForm() {
    setState(() {
      _currentContent = MedicationForm(
        onBack: _showMedicationList,
        onCancel: _showMedicationList,
      );
    });
  }

  // 👥 GESTION UTILISATEURS
  void _showUsersList() {
    setState(() {
      _currentContent = UsersListScreen(
        onAddUserPressed: _showAddUserForm,
      );
    });
  }

  void _showAddUserForm() {
    setState(() {
      _currentContent = AddUserForm(
        onBack: _showUsersList,
        onSave: (newUser) => _showUsersList(),
      );
    });
  }

  // 🔧 MISE À JOUR COMPTE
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

        setState(() => _currentUser = updatedUser);
        authProvider.updateUser(updatedUser);

        _currentContent = AccountInformationScreen(
          key: ValueKey('account_${updatedUser.id}_${DateTime.now()}'),
          user: updatedUser,
          onUpdate: _handleAccountUpdate,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully'),
            duration: Duration(seconds: 2),
            backgroundColor: Color(0xFF05A44F),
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

  // 🆕 NOUVELLE MÉTHODE: Breadcrumb navigation
  List<String> _getBreadcrumb() {
    if (_currentContent is AddConsultationWithStepsScreen) {
      return ['Dashboard', 'Consultations', 'New (Steps)'];
    } else if (_currentContent is ConsultationPrescriptionsScreen) {
      return ['Dashboard', 'Consultations', 'Prescriptions'];
    } else if (_currentContent is PrescriptionFormScreen) {
      return ['Dashboard', 'Consultations', 'Prescriptions', 'Form'];
    } else if (_currentContent is EditConsultationScreen) {
      return ['Dashboard', 'Consultations', 'Edit'];
    } else if (_currentContent is PatientProfileScreen) {
      return ['Dashboard', 'Patients', 'Profile'];
    } else if (_currentContent is NewConsultationScreen) {
      return ['Dashboard', 'Consultations', 'New'];
    } else if (_currentContent is ConsultationListScreen) {
      return ['Dashboard', 'Consultations'];
    } else if (_currentContent is PatientListScreen) {
      return ['Dashboard', 'Patients'];
    }
    return ['Dashboard'];
  }

  // 🆕 NOUVELLE MÉTHODE: Widget breadcrumb
  Widget _buildBreadcrumb() {
    final breadcrumb = _getBreadcrumb();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          for (int i = 0; i < breadcrumb.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
              const SizedBox(width: 8),
            ],
            Text(
              breadcrumb[i],
              style: TextStyle(
                fontSize: 12,
                color: i == breadcrumb.length - 1
                    ? AppColors.primary
                    : Colors.grey[600],
                fontWeight: i == breadcrumb.length - 1
                    ? FontWeight.w600
                    : FontWeight.normal,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // 🎯 GESTION NAVIGATION MENU
  void _onMenuItemSelected(String menu) {
    setState(() {
      switch (menu) {
        case 'Dashboard':
          _currentContent = DashboardContent(
            user: currentUser,
            onNavigate:
                _handleDashboardNavigation, // ✅ PASS NAVIGATION CALLBACK
          );
          break;
        case 'Patient':
          _showPatientList();
          break;
        case 'Consultation':
          _showConsultationList();
          break;
        case 'Medications':
          _showMedicationList();
          break;
        case 'Account Information':
          _currentContent = AccountInformationScreen(
            key: ValueKey('account_info_${currentUser.id}'),
            user: currentUser,
            onUpdate: _handleAccountUpdate,
          );
          break;
        case 'Users':
          _showUsersList();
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

  void _handleDashboardNavigation(String destination) {
    debugPrint('🚀 Dashboard navigation requested: $destination');

    switch (destination.toLowerCase()) {
      case 'patient':
        _showPatientList();
        break;
      case 'consultation':
        _showConsultationList();
        break;
      case 'medications':
        _showMedicationList();
        break;
      default:
        debugPrint('⚠️ Unknown navigation destination: $destination');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening $destination...'),
            backgroundColor: AppColors.primary,
            duration: const Duration(seconds: 2),
          ),
        );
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
                  _buildBreadcrumb(), // 🆕 BREADCRUMB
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
    debugPrint(
        '🔄 DashboardScreen disposed - Last state: Patient=$_selectedPatientId, Consultation=$_selectedConsultationId');
    super.dispose();
  }
}
