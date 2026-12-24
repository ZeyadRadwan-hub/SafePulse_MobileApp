import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

class ProblemDetailsException implements Exception {
  static const _connectionErrorMessage =
      'تعذر الاتصال بالخادم. تأكد من تشغيل الخادم واتصالك بالشبكة.';

  const ProblemDetailsException({
    required this.message,
    this.statusCode,
    this.title,
    this.errorCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final String? title;
  final String? errorCode;
  final Map<String, List<String>> fieldErrors;

  static bool _isConnectionFailure(DioExceptionType type) =>
      type == DioExceptionType.connectionError ||
      type == DioExceptionType.connectionTimeout ||
      type == DioExceptionType.sendTimeout ||
      type == DioExceptionType.receiveTimeout;

  static void logConnectionError(DioException error) {
    if (kDebugMode && _isConnectionFailure(error.type)) {
      debugPrint(
        'API ${error.requestOptions.method} ${error.requestOptions.path} '
        'failed with ${error.type.name}.',
      );
    }
  }

  factory ProblemDetailsException.fromDioException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

    logConnectionError(error);

    if (data is Map<String, dynamic>) {
      final title = data['title'] as String?;
      final detail = data['detail'] as String?;
      final errorCode = data['errorCode'] as String? ?? title;
      final rawErrors = data['errors'];
      final fieldErrors = <String, List<String>>{};

      if (rawErrors is Map) {
        for (final entry in rawErrors.entries) {
          final key = entry.key.toString();
          final val = entry.value;
          if (val is List) {
            fieldErrors[key] = val.map((e) => e.toString()).toList();
          }
        }
      }

      String resolvedMessage = detail ?? title ?? 'Request failed';
      if (fieldErrors.isNotEmpty) {
        final firstFieldMessages = fieldErrors.values.expand((e) => e).toList();
        if (firstFieldMessages.isNotEmpty) {
          resolvedMessage = firstFieldMessages.join('\n');
        }
      }

      return ProblemDetailsException(
        message: resolvedMessage,
        statusCode: statusCode,
        title: title,
        errorCode: errorCode,
        fieldErrors: fieldErrors,
      );
    }

    if (_isConnectionFailure(error.type)) {
      return const ProblemDetailsException(
        message: _connectionErrorMessage,
        errorCode: 'network_error',
      );
    }

    return ProblemDetailsException(
      message: error.message ?? 'Unexpected error occurred.',
      statusCode: statusCode,
      errorCode: 'unknown_error',
    );
  }

  @override
  String toString() => message;
}
