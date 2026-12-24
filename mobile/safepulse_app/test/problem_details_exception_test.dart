import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safepulse_app/core/network/problem_details_exception.dart';

void main() {
  test('connection failures keep the friendly Arabic message', () {
    final exception = ProblemDetailsException.fromDioException(
      DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        type: DioExceptionType.connectionError,
      ),
    );

    expect(
      exception.message,
      'تعذر الاتصال بالخادم. تأكد من تشغيل الخادم واتصالك بالشبكة.',
    );
    expect(exception.errorCode, 'network_error');
  });

  test('send timeouts are reported as connection failures', () {
    final exception = ProblemDetailsException.fromDioException(
      DioException(
        requestOptions: RequestOptions(path: '/auth/register'),
        type: DioExceptionType.sendTimeout,
      ),
    );

    expect(exception.errorCode, 'network_error');
  });
}
