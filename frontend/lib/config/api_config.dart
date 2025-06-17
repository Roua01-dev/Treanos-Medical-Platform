// lib/config/api_config.dart
class ApiConfig {
  // 🌐 URL du Gateway Express
  static const String baseUrl = 'http://localhost:8080';

  // 🔐 Endpoints d'authentification
  static const String authBaseUrl = '$baseUrl/api/auth';

  static const String loginEndpoint = '$authBaseUrl/login';
  static const String verify2FAEndpoint = '$authBaseUrl/2fa/verify';
  static const String send2FAEndpoint = '$authBaseUrl/2fa/send';
  static const String refreshTokenEndpoint = '$authBaseUrl/refresh-token';
  static const String logoutEndpoint = '$authBaseUrl/logout';
  static const String forgetPasswordEndpoint = '$authBaseUrl/forget-password';
  static const String changePasswordEndpoint = '$authBaseUrl/change-password';

  // ⏱️ Timeouts
  static const int connectionTimeout = 30000; // 30 secondes
  static const int receiveTimeout = 30000; // 30 secondes

  // 🔑 Headers par défaut
  static Map<String, String> get defaultHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // 🔒 Headers avec authentification
  static Map<String, String> getAuthHeaders(String token) => {
        ...defaultHeaders,
        'Authorization': 'Bearer $token',
      };
}
