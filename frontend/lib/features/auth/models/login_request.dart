// lib/features/auth/models/login_request.dart
import 'package:frontend/core/models/user.dart';

class LoginRequest {
  final String email;
  final String password;

  LoginRequest({
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
    };
  }
}

// lib/features/auth/models/login_response.dart

class LoginResponse {
  final bool twoFactorRequired;
  final String? userId;
  final String? accessToken;
  final String? refreshToken;
  final String? serviceToken;
  final User? user;
  final int? expiresIn;

  LoginResponse({
    this.twoFactorRequired = false,
    this.userId,
    this.accessToken,
    this.refreshToken,
    this.serviceToken,
    this.user,
    this.expiresIn,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      twoFactorRequired: json['twoFactorRequired'] ?? false,
      userId: json['userId'],
      accessToken: json['accessToken'],
      refreshToken: json['refreshToken'],
      serviceToken: json['serviceToken'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      expiresIn: json['expiresIn'],
    );
  }

  bool get isSuccess => accessToken != null || twoFactorRequired;
}

// lib/features/auth/models/two_factor_request.dart
class TwoFactorRequest {
  final String userId;
  final String code;

  TwoFactorRequest({
    required this.userId,
    required this.code,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'code': code,
    };
  }
}

// lib/features/auth/models/forgot_password_request.dart
class ForgotPasswordRequest {
  final String email;

  ForgotPasswordRequest({required this.email});

  Map<String, dynamic> toJson() {
    return {'email': email};
  }
}