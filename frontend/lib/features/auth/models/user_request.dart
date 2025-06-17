// lib/features/auth/models/user_request.dart - Version avec support du status

class CreateUserRequest {
  final String email;
  final String password;
  final String firstname;
  final String lastname;
  final String? specialite;
  final String role;

  CreateUserRequest({
    required this.email,
    required this.password,
    required this.firstname,
    required this.lastname,
    this.specialite,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'email': email,
      'password': password,
      'firstname': firstname,
      'lastname': lastname,
      'role': role,
    };

    if (specialite != null && specialite!.isNotEmpty) {
      data['specialite'] = specialite;
    }

    return data;
  }
}

class UpdateUserRequest {
  final String? email;
  final String? firstname;
  final String? lastname;
  final String? specialite;
  final String? role;
  final bool? active; // ✅ Ajout du champ active

  UpdateUserRequest({
    this.email,
    this.firstname,
    this.lastname,
    this.specialite,
    this.role,
    this.active, // ✅ Support du status
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (email != null) data['email'] = email;
    if (firstname != null) data['firstname'] = firstname;
    if (lastname != null) data['lastname'] = lastname;
    if (specialite != null) data['specialite'] = specialite;
    if (role != null) data['role'] = role;
    if (active != null) data['active'] = active; // ✅ Inclure le status

    return data;
  }

  // Helper method to check if request has any data
  bool get hasData =>
      email != null ||
      firstname != null ||
      lastname != null ||
      specialite != null ||
      role != null ||
      active != null;
}
