// lib/core/services/permission_service.dart - Version corrigée avec nouvelles permissions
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

  // ✅ Permissions pour la gestion des utilisateurs - CORRIGÉES
  bool get canViewUsers => hasPermission('view_users');
  bool get canCreateUser => hasPermission('create_user');
  bool get canUpdateUser => hasPermission(
      'update_user'); // Backend utilise manage_users pour les updates
  bool get canDeleteUser => hasPermission('delete_user');

  // Permissions pour les patients
  bool get canManagePatients => hasPermission('manage_patients');

  // Permissions pour les rendez-vous
  bool get canCreateAppointment => hasPermission('create_appointment');
  bool get canViewAppointment => hasPermission('view_appointment');
  bool get canUpdateAppointment => hasPermission('update_appointment');
  bool get canCancelAppointment => hasPermission('cancel_appointment');

  // Permissions pour les rôles
  bool get canCreateRole => hasPermission('create_role');
  bool get canManageRoles => hasPermission('manage_roles');
  bool get canAssignRole => hasPermission('assign_role');

  // Permissions pour les logs
  bool get canViewLogs => hasPermission('view_logs');

  // Vérifications de rôles
  bool get isAdmin => hasRole('Admin');
  bool get isDoctor => hasRole('Doctor');
  bool get isNurse => hasRole('Nurse');

  void clearPermissions() {
    _userPermissions.clear();
    _userRole = '';
    debugPrint('User permissions cleared');
  }

  void debugPermissions() {
    debugPrint('=== USER PERMISSIONS DEBUG ===');
    debugPrint('Role: $_userRole');
    debugPrint('Permissions: $_userPermissions');
    debugPrint('Can view users: $canViewUsers');
    debugPrint('Can create user: $canCreateUser');
    debugPrint('Can update user: $canUpdateUser');
    debugPrint('Can delete user: $canDeleteUser');
    debugPrint('Is Admin: $isAdmin');
    debugPrint('=============================');
  }
}
