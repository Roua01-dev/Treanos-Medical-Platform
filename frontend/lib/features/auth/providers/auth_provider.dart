// lib/features/auth/providers/auth_provider.dart - Version mise à jour
import 'package:flutter/foundation.dart';
import 'package:frontend/core/models/user.dart';
import 'package:frontend/core/services/api_service.dart';
import 'package:frontend/core/services/permission_service.dart';
import 'package:frontend/core/services/storage_service.dart';
import 'package:frontend/features/auth/services/auth_api_service.dart';
import 'package:frontend/features/auth/models/login_request.dart';
import 'package:frontend/features/auth/models/login_response.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'dart:convert';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  twoFactorRequired,
  error,
}

class AuthProvider with ChangeNotifier {
  final AuthApiService _authApiService = AuthApiService();
  final ApiService _apiService = ApiService();
  final PermissionService _permissionService = PermissionService();
  final StorageService _storageService = StorageService();

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _accessToken;
  String? _refreshToken;
  String? _serviceToken;
  String? _errorMessage;
  String? _tempUserId;
  String? _tempUserEmail;
  List<String> _userPermissions = [];

  // Getters
  AuthStatus get status => _status;
  User? get user => _user;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  String? get serviceToken => _serviceToken;
  String? get errorMessage => _errorMessage;
  String? get tempUserId => _tempUserId;
  String? get tempUserEmail => _tempUserEmail;
  List<String> get userPermissions => List.unmodifiable(_userPermissions);
  PermissionService get permissionService => _permissionService;

  bool get isAuthenticated =>
      _status == AuthStatus.authenticated && _user != null;
  bool get isLoading => _status == AuthStatus.loading;
  bool get isTwoFactorRequired => _status == AuthStatus.twoFactorRequired;

  Future<bool> login(String email, String password) async {
    try {
      _setStatus(AuthStatus.loading);
      _clearError();

      final request = LoginRequest(email: email, password: password);
      final response = await _authApiService.login(request);

      if (response.success && response.data != null) {
        final loginResponse = response.data!;

        _tempUserId = loginResponse.user?.id ?? loginResponse.userId;
        _tempUserEmail = email;
        _accessToken = loginResponse.accessToken;
        _refreshToken = loginResponse.refreshToken;
        _serviceToken = loginResponse.serviceToken;

        _setStatus(AuthStatus.twoFactorRequired);
        await resend2FACode();
        return true;
      }

      _setError(response.error ?? 'Login failed');
      return false;
    } catch (e) {
      _setError('Login error: $e');
      return false;
    }
  }

  Future<bool> verify2FA(String code) async {
    try {
      _setStatus(AuthStatus.loading);
      _clearError();

      if (_tempUserId == null) {
        _setError('User ID not available for verification');
        return false;
      }

      final request = TwoFactorRequest(userId: _tempUserId!, code: code);
      final response = await _authApiService.verify2FA(request);

      if (response.success && response.data != null) {
        await _handleSuccessfulLogin(response.data!);
        return true;
      }

      _setError(response.error ?? '2FA verification failed');
      _setStatus(AuthStatus.twoFactorRequired);
      return false;
    } catch (e) {
      _setError('2FA verification error: $e');
      _setStatus(AuthStatus.twoFactorRequired);
      return false;
    }
  }

  Future<bool> resend2FACode() async {
    try {
      if (_tempUserEmail == null) {
        _setError('No email available for resending code');
        return false;
      }

      final response = await _authApiService.resend2FACode(_tempUserEmail!);

      if (response.success) {
        debugPrint('2FA code resent successfully');
        return true;
      }

      _setError(response.error ?? 'Failed to resend code');
      return false;
    } catch (e) {
      _setError('Resend code error: $e');
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    try {
      _clearError();

      final request = ForgotPasswordRequest(email: email);
      final response = await _authApiService.forgotPassword(request);

      if (response.success) {
        debugPrint('Password reset email sent');
        return true;
      }

      _setError(response.error ?? 'Failed to send reset email');
      return false;
    } catch (e) {
      _setError('Forgot password error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _authApiService.logout();
    } catch (e) {
      debugPrint('Logout API error: $e');
    } finally {
      await _clearAuthData();
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  // Nouvelle méthode pour gérer une connexion réussie avec permissions
  Future<void> _handleSuccessfulLogin(LoginResponse response) async {
    try {
      _user = response.user;
      _accessToken = response.accessToken;
      _refreshToken = response.refreshToken;
      _serviceToken = response.serviceToken;

      // Sauvegarder les tokens
      if (_accessToken != null) {
        await _storageService.saveToken(_accessToken!);
      }
      if (_refreshToken != null) {
        await _storageService.saveRefreshToken(_refreshToken!);
      }

      // Extraire et configurer les permissions depuis le token JWT
      if (_accessToken != null) {
        final decodedToken = JwtDecoder.decode(_accessToken!);
        final permissions =
            List<String>.from(decodedToken['permissions'] ?? []);
        final role = decodedToken['role'] ?? '';

        _userPermissions = permissions;
        _permissionService.setUserPermissions(permissions, role);

        debugPrint('Login successful. Permissions set: $permissions');
        debugPrint('User role: $role');
      }

      // Sauvegarder les données utilisateur
      if (_user != null) {
        await _storageService.saveUserData(jsonEncode(_user!.toJson()));
      }

      // Configurer les tokens dans l'ApiService
      if (_accessToken != null && _refreshToken != null) {
        _apiService.setTokens(_accessToken!, _refreshToken!);
      }

      _setStatus(AuthStatus.authenticated);
      debugPrint('Login successful for user: ${_user?.email}');

      // Nettoyer les données temporaires
      _clearTempData();

      notifyListeners();
    } catch (e) {
      debugPrint('Error handling successful login: $e');
      _setError('Error processing login data');
    }
  }

  void updateUser(User updatedUser) {
    if (updatedUser.id == user?.id) {
      _user = updatedUser;
      notifyListeners();
    }
  }

  // Vérifier si l'utilisateur est connecté au démarrage de l'app
  Future<void> checkAuthStatus() async {
    try {
      final token = await _storageService.getToken();

      if (token != null && !JwtDecoder.isExpired(token)) {
        // Token valide, récupérer les données utilisateur
        final userDataString = await _storageService.getUserData();
        final refreshToken = await _storageService.getRefreshToken();

        if (userDataString != null) {
          final userData = jsonDecode(userDataString);
          _user = User.fromJson(userData);
          _accessToken = token;
          _refreshToken = refreshToken;

          // Restaurer les permissions depuis le token
          final decodedToken = JwtDecoder.decode(token);
          final permissions =
              List<String>.from(decodedToken['permissions'] ?? []);
          final role = decodedToken['role'] ?? '';

          _userPermissions = permissions;
          _permissionService.setUserPermissions(permissions, role);

          // Configurer les tokens dans l'ApiService
          if (_refreshToken != null) {
            _apiService.setTokens(_accessToken!, _refreshToken!);
          }

          _setStatus(AuthStatus.authenticated);
          debugPrint('User authenticated from stored token');
          debugPrint('Permissions restored: $permissions');
          return;
        }
      }

      // Token invalide ou expiré
      await _clearAuthData();
      _setStatus(AuthStatus.unauthenticated);
      debugPrint('No valid authentication found');
    } catch (e) {
      debugPrint('Error checking auth status: $e');
      await _clearAuthData();
      _setStatus(AuthStatus.unauthenticated);
    }
  }

  // Helpers privés
  void _setStatus(AuthStatus status) {
    _status = status;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _status = AuthStatus.error;
    notifyListeners();
    debugPrint('Auth error: $error');
  }

  void _clearError() {
    _errorMessage = null;
  }

  void _clearTempData() {
    _tempUserId = null;
    _tempUserEmail = null;
  }

  Future<void> _clearAuthData() async {
    _user = null;
    _accessToken = null;
    _refreshToken = null;
    _serviceToken = null;
    _userPermissions.clear();

    // Nettoyer le stockage
    await _storageService.clearAll();

    // Nettoyer les permissions
    _permissionService.clearPermissions();

    // Nettoyer l'API service
    _apiService.clearTokens();

    _clearTempData();
  }
}
