// lib/core/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:8080'; // Gateway URL
  static const Duration _timeout = Duration(seconds: 30);

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _accessToken;
  String? _refreshToken;

  // Setters pour les tokens
  void setTokens(String accessToken, String refreshToken) {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
  }

  void clearTokens() {
    _accessToken = null;
    _refreshToken = null;
  }

  // Headers de base
  Map<String, String> get _baseHeaders => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Headers avec autorisation
  Map<String, String> get _authHeaders => {
        ..._baseHeaders,
        if (_accessToken != null) 'Authorization': 'Bearer $_accessToken',
      };

  // GET request
  Future<http.Response> get(String endpoint, {bool requireAuth = false}) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      debugPrint('GET: $url');

      final response = await http
          .get(
            url,
            headers: requireAuth ? _authHeaders : _baseHeaders,
          )
          .timeout(_timeout);

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      return response;
    } catch (e) {
      debugPrint('GET Error: $e');
      rethrow;
    }
  }

  // POST request
  Future<http.Response> post(String endpoint, Map<String, dynamic> data,
      {bool requireAuth = false}) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      debugPrint('POST: $url');
      debugPrint('Data: ${jsonEncode(data)}');

      final response = await http
          .post(
            url,
            headers: requireAuth ? _authHeaders : _baseHeaders,
            body: jsonEncode(data),
          )
          .timeout(_timeout);

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      return response;
    } catch (e) {
      debugPrint('POST Error: $e');
      rethrow;
    }
  }

  // PUT request
  Future<http.Response> put(String endpoint, Map<String, dynamic> data,
      {bool requireAuth = true}) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      debugPrint('PUT: $url');
      debugPrint('Data: ${jsonEncode(data)}');

      final response = await http
          .put(
            url,
            headers: requireAuth ? _authHeaders : _baseHeaders,
            body: jsonEncode(data),
          )
          .timeout(_timeout);

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      return response;
    } catch (e) {
      debugPrint('PUT Error: $e');
      rethrow;
    }
  }

  // DELETE request
  Future<http.Response> delete(String endpoint,
      {bool requireAuth = true}) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    try {
      debugPrint('DELETE: $url');

      final response = await http
          .delete(
            url,
            headers: requireAuth ? _authHeaders : _baseHeaders,
          )
          .timeout(_timeout);

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      return response;
    } catch (e) {
      debugPrint('DELETE Error: $e');
      rethrow;
    }
  }
}
