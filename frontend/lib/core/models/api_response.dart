// lib/core/models/api_response.dart
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? error;
  final int? statusCode;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.error,
    this.statusCode,
  });

  factory ApiResponse.success(T data, {String? message, int? statusCode}) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.error(String error, {int? statusCode}) {
    return ApiResponse<T>(
      success: false,
      error: error,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>)? fromJsonT,
  ) {
    try {
      if (json.containsKey('error')) {
        return ApiResponse.error(json['error'] as String);
      }

      return ApiResponse<T>(
        success: true,
        data: fromJsonT != null && json['data'] != null 
            ? fromJsonT(json['data'] as Map<String, dynamic>)
            : json['data'] as T?,
        message: json['message'] as String?,
      );
    } catch (e) {
      return ApiResponse.error('Failed to parse response: $e');
    }
  }

  @override
  String toString() {
    return 'ApiResponse{success: $success, data: $data, message: $message, error: $error, statusCode: $statusCode}';
  }
}