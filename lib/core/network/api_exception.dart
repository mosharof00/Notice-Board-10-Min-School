import 'package:dio/dio.dart';

/// What kind of failure an [ApiException] represents.
///
/// Callers branch on this type, never on [ApiException.message], which is a
/// developer-facing description meant for logs only.
enum ApiErrorType { connection, timeout, badResponse, cancelled, unknown }

class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.type = ApiErrorType.unknown,
    this.statusCode,
    this.path,
  });

  factory ApiException.fromDio(DioException e) {
    final path = e.requestOptions.uri.toString();

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(
          'Request timed out',
          type: ApiErrorType.timeout,
          path: path,
        );
      case DioExceptionType.badResponse:
        return ApiException(
          _messageFrom(e.response?.data),
          type: ApiErrorType.badResponse,
          statusCode: e.response?.statusCode,
          path: path,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          'No internet connection',
          type: ApiErrorType.connection,
          path: path,
        );
      case DioExceptionType.cancel:
        return ApiException(
          'Request was cancelled',
          type: ApiErrorType.cancelled,
          path: path,
        );
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException(e.message ?? 'Something went wrong', path: path);
    }
  }

  /// Developer-facing description. Never show this to users.
  final String message;
  final ApiErrorType type;
  final int? statusCode;
  final String? path;

  /// Prefers the first field-level validation message over the generic one.
  static String _messageFrom(Object? data) {
    if (data is String && data.isNotEmpty) return data;
    if (data is! Map) return 'Server error';

    final details = data['details'];
    if (details is List && details.isNotEmpty) {
      final first = details.first;
      if (first is Map && first['message'] is String) {
        return first['message'] as String;
      }
    }
    return data['message']?.toString() ?? 'Server error';
  }

  @override
  String toString() =>
      'ApiException(type: ${type.name}, status: $statusCode, '
      'path: $path, message: $message)';
}
