// lib/features/auth/services/user_role_assignment_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:frontend/core/models/api_response.dart';
import 'package:frontend/core/services/api_service.dart';

class UserRoleAssignmentService {
  final ApiService _apiService = ApiService();

  // Assign role to user
  Future<ApiResponse<void>> assignRoleToUser({
    required String userId,
    required String roleId,
  }) async {
    try {
      final response = await _apiService.post(
        '/api/auth/assign-role',
        {
          'userId': userId,
          'roleId': roleId,
        },
        requireAuth: true,
      );

      if (response.statusCode == 200) {
        return ApiResponse<void>(
          success: true,
          message: 'Role assigned successfully',
        );
      } else {
        final error = jsonDecode(response.body);
        return ApiResponse<void>(
          success: false,
          error: error['error'] ?? 'Failed to assign role',
        );
      }
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        error: 'Network error: $e',
      );
    }
  }

  // Bulk assign users to role
  Future<ApiResponse<void>> bulkAssignUsersToRole({
    required List<String> userIds,
    required String roleId,
  }) async {
    try {
      final futures = userIds.map((userId) => assignRoleToUser(
            userId: userId,
            roleId: roleId,
          ));

      final results = await Future.wait(futures);

      final failedAssignments =
          results.where((result) => !result.success).toList();

      if (failedAssignments.isEmpty) {
        return ApiResponse<void>(
          success: true,
          message: 'All users assigned successfully',
        );
      } else {
        return ApiResponse<void>(
          success: false,
          error: 'Failed to assign ${failedAssignments.length} users',
        );
      }
    } catch (e) {
      return ApiResponse<void>(
        success: false,
        error: 'Network error: $e',
      );
    }
  }
}
