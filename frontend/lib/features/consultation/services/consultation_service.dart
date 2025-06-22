// lib/features/consultation/services/consultation_service.dart
import 'dart:convert';
import 'dart:developer' as developer;
import '../../../core/services/api_service.dart';
import '../../../config/api_config.dart';
import '../models/consultation.dart';

class ConsultationService {
  final ApiService _apiService = ApiService();

  // Get all consultations
  Future<List<Consultation>> getAllConsultations() async {
    try {
      final response =
          await _apiService.get('/api/consultations/', requireAuth: true);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Consultation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load consultations: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('Error fetching consultations: $e',
          name: 'ConsultationService');
      throw Exception('Error fetching consultations: $e');
    }
  }

  // Get consultations by patient ID
  Future<List<Consultation>> getConsultationsByPatientId(
      String patientId) async {
    try {
      final response = await _apiService.get(
        '/api/consultations/patient/$patientId', // 👈 URL CORRIGÉE
        requireAuth: true,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Consultation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load consultations: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('Error fetching consultations by patient: $e',
          name: 'ConsultationService');
      throw Exception('Error fetching consultations: $e');
    }
  }

  // Create consultation
  Future<Consultation> createConsultation(Consultation consultation) async {
    try {
      // 👈 LOG POUR DEBUG
      final jsonData = consultation.toJson();
      developer.log('Creating consultation with data: $jsonData',
          name: 'ConsultationService');

      final response = await _apiService.post(
        '/api/consultations/', // 👈 URL AVEC SLASH FINAL
        jsonData,
        requireAuth: true, // 👈 AUTHENTIFICATION REQUISE
      );

      developer.log('Response status: ${response.statusCode}',
          name: 'ConsultationService');
      developer.log('Response body: ${response.body}',
          name: 'ConsultationService');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Consultation.fromJson(data);
      } else {
        final errorBody = response.body;
        developer.log('Failed to create consultation: $errorBody',
            name: 'ConsultationService');
        throw Exception(
            'Failed to create consultation: ${response.statusCode} - $errorBody');
      }
    } catch (e) {
      developer.log('Error creating consultation: $e',
          name: 'ConsultationService');
      throw Exception('Error creating consultation: $e');
    }
  }

  // Get consultation by ID
  Future<Consultation> getConsultationById(String id) async {
    try {
      final response = await _apiService.get(
        '/api/consultations/$id',
        requireAuth: true,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Consultation.fromJson(data);
      } else {
        throw Exception('Failed to load consultation: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('Error fetching consultation by ID: $e',
          name: 'ConsultationService');
      throw Exception('Error fetching consultation: $e');
    }
  }

  // Update consultation
  Future<Consultation> updateConsultation(
      String id, Consultation consultation) async {
    try {
      final response = await _apiService.put(
        '/api/consultations/$id',
        consultation.toJson(),
        requireAuth: true,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Consultation.fromJson(data);
      } else {
        throw Exception(
            'Failed to update consultation: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('Error updating consultation: $e',
          name: 'ConsultationService');
      throw Exception('Error updating consultation: $e');
    }
  }

  // Delete consultation
  Future<bool> deleteConsultation(String id) async {
    try {
      final response = await _apiService.delete(
        '/api/consultations/$id',
        requireAuth: true,
      );
      return response.statusCode == 200;
    } catch (e) {
      developer.log('Error deleting consultation: $e',
          name: 'ConsultationService');
      throw Exception('Error deleting consultation: $e');
    }
  }

  // Search consultations
  Future<List<Consultation>> searchConsultations(String query) async {
    try {
      final response = await _apiService.get(
        '/api/consultations/search?q=$query',
        requireAuth: true,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Consultation.fromJson(json)).toList();
      } else {
        throw Exception(
            'Failed to search consultations: ${response.statusCode}');
      }
    } catch (e) {
      developer.log('Error searching consultations: $e',
          name: 'ConsultationService');
      throw Exception('Error searching consultations: $e');
    }
  }
}
