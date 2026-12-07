import 'package:dio/dio.dart';

class AppException implements Exception {
  final String code;
  final String message;
  final int? statusCode;
  final dynamic details;

  const AppException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details,
  });

  factory AppException.fromDio(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      final err = data['error'] as Map<String, dynamic>;
      return AppException(
        code: (err['code'] as String?) ?? 'api_error',
        message: (err['message'] as String?) ?? 'Request failed.',
        statusCode: status,
        details: err['details'],
      );
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const AppException(
        code: 'timeout',
        message: 'The server took too long to respond. Please try again.',
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return const AppException(
        code: 'network_error',
        message:
            'Unable to reach Bazaar servers. Check your internet connection.',
      );
    }
    return AppException(
      code: 'http_${status ?? 'unknown'}',
      message: e.message ?? 'Something went wrong. Please try again.',
      statusCode: status,
    );
  }

  @override
  String toString() => message;
}
