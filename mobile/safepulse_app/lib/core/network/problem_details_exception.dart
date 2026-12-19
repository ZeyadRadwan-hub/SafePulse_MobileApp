import 'package:dio/dio.dart';

class ProblemDetailsException implements Exception {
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

  factory ProblemDetailsException.fromDioException(DioException error) {
    final response = error.response;
    final statusCode = response?.statusCode;
    final data = response?.data;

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

    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ProblemDetailsException(
        message: 'تعذر الاتصال بالخادم. تأكد من تشغيل الخادم واتصالك بالشبكة.',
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
