// lib/core/models/user.dart
class User {
  final String id;
  final String email;
  final String firstname;
  final String lastname;
  final String? phone;
  final String role;
  final bool active;
  final bool emailVerified;
  final bool twoFactorEnabled;
  final DateTime? lastLogin;
  final String? specialite; // Pour les docteurs
  final List<String> permissions; // Added permissions field

  User({
    required this.id,
    required this.email,
    required this.firstname,
    required this.lastname,
    this.phone,
    required this.role,
    this.active = true,
    this.emailVerified = false,
    this.twoFactorEnabled = false,
    this.lastLogin,
    this.specialite,
    this.permissions = const [], // Default empty list
  });

  String get fullName => '$firstname $lastname';

  factory User.fromJson(Map<String, dynamic> json) {
    List<String> userPermissions = [];

    // Extract permissions from role object or token
    if (json['role'] is Map && json['role']['permissions'] != null) {
      userPermissions = List<String>.from(json['role']['permissions']);
    } else if (json['permissions'] != null) {
      userPermissions = List<String>.from(json['permissions']);
    }

    return User(
      id: json['_id'] ?? json['id'] ?? '',
      email: json['email'] ?? '',
      firstname: json['firstname'] ?? '',
      lastname: json['lastname'] ?? '',
      phone: json['phone'],
      role:
          json['role'] is Map ? json['role']['name'] ?? '' : json['role'] ?? '',
      active: json['active'] ?? true,
      emailVerified: json['emailVerified'] ?? false,
      twoFactorEnabled: json['twoFactorEnabled'] ?? false,
      lastLogin:
          json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      specialite: json['specialite'],
      permissions: userPermissions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstname': firstname,
      'lastname': lastname,
      'phone': phone,
      'role': role,
      'active': active,
      'emailVerified': emailVerified,
      'twoFactorEnabled': twoFactorEnabled,
      'lastLogin': lastLogin?.toIso8601String(),
      'specialite': specialite,
      'permissions': permissions,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? firstname,
    String? lastname,
    String? phone,
    String? role,
    bool? active,
    bool? emailVerified,
    bool? twoFactorEnabled,
    DateTime? lastLogin,
    String? specialite,
    List<String>? permissions,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      active: active ?? this.active,
      emailVerified: emailVerified ?? this.emailVerified,
      twoFactorEnabled: twoFactorEnabled ?? this.twoFactorEnabled,
      lastLogin: lastLogin ?? this.lastLogin,
      specialite: specialite ?? this.specialite,
      permissions: permissions ?? this.permissions,
    );
  }

  @override
  String toString() {
    return 'User{id: $id, email: $email, fullName: $fullName, role: $role, permissions: $permissions}';
  }
}
