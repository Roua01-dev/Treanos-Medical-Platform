// lib/core/services/permission_service.dart - Version simplifiée
import 'package:flutter/foundation.dart';

class PermissionService {
  static final PermissionService _instance = PermissionService._internal();
  factory PermissionService() => _instance;
  PermissionService._internal();

  List<String> _userPermissions = [];
  String _userRole = '';

  void setUserPermissions(List<String> permissions, String role) {
    _userPermissions = permissions;
    _userRole = role;
    debugPrint('User permissions set: $_userPermissions');
    debugPrint('User role: $_userRole');
  }

  bool hasPermission(String permission) {
    return _userPermissions.contains(permission);
  }

  bool hasRole(String role) {
    return _userRole.toLowerCase() == role.toLowerCase();
  }

  bool hasAnyPermission(List<String> permissions) {
    return permissions.any((permission) => hasPermission(permission));
  }

  bool hasAllPermissions(List<String> permissions) {
    return permissions.every((permission) => hasPermission(permission));
  }

  List<String> get userPermissions => List.unmodifiable(_userPermissions);
  String get userRole => _userRole;

  // ✅ User management - CRUD simplifié
  bool get canViewUser => hasPermission('view_user');
  bool get canCreateUser => hasPermission('create_user');
  bool get canUpdateUser => hasPermission('update_user');
  bool get canDeleteUser => hasPermission('delete_user');

  // Legacy getters for backward compatibility
  bool get canViewUsers => canViewUser;

  // ✅ Role management - CRUD simplifié
  bool get canViewRole => hasPermission('view_role');
  bool get canCreateRole => hasPermission('create_role');
  bool get canUpdateRole => hasPermission('update_role');
  bool get canDeleteRole => hasPermission('delete_role');

  // Legacy getters for backward compatibility
  bool get canManageRoles => canUpdateRole; // Redirection vers update_role

  // ✅ Patient management - CRUD simplifié
  bool get canViewPatient => hasPermission('view_patient');
  bool get canCreatePatient => hasPermission('create_patient');
  bool get canUpdatePatient => hasPermission('update_patient');
  bool get canDeletePatient => hasPermission('delete_patient');

  // ✅ Consultation management - CRUD simplifié
  bool get canViewConsultation => hasPermission('view_consultation');
  bool get canCreateConsultation => hasPermission('create_consultation');
  bool get canUpdateConsultation => hasPermission('update_consultation');
  bool get canDeleteConsultation => hasPermission('delete_consultation');

  // ✅ Prescription management - CRUD simplifié
  bool get canViewPrescription => hasPermission('view_prescription');
  bool get canCreatePrescription => hasPermission('create_prescription');
  bool get canUpdatePrescription => hasPermission('update_prescription');
  bool get canDeletePrescription => hasPermission('delete_prescription');

  // Vérifications de rôles
  bool get isAdmin => hasRole('Admin');
  bool get isDoctor => hasRole('Doctor');
  bool get isSecretary => hasRole('Secretary');
  bool get isReceptionist => hasRole('Receptionist');

  void clearPermissions() {
    _userPermissions.clear();
    _userRole = '';
    debugPrint('User permissions cleared');
  }

  void debugPermissions() {
    debugPrint('=== USER PERMISSIONS DEBUG ===');
    debugPrint('Role: $_userRole');
    debugPrint('Permissions: $_userPermissions');
    debugPrint('Can view user: $canViewUser');
    debugPrint('Can create user: $canCreateUser');
    debugPrint('Can update user: $canUpdateUser');
    debugPrint('Can delete user: $canDeleteUser');
    debugPrint('Can view role: $canViewRole');
    debugPrint('Can create role: $canCreateRole');
    debugPrint('Can update role: $canUpdateRole');
    debugPrint('Can delete role: $canDeleteRole');
    debugPrint('Is Admin: $isAdmin');
    debugPrint('=============================');
  }
}
