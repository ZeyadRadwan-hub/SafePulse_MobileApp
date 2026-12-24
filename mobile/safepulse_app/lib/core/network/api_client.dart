// ignore_for_file: prefer_initializing_formals
import 'dart:async';
import 'dart:ui';

import 'package:dio/dio.dart';

import '../storage/token_store.dart';
import 'problem_details_exception.dart';

class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStore tokenStore,
    VoidCallback? onSessionExpired,
    Dio? dioOverride,
    Dio? refreshDioOverride,
  }) : _tokenStore = tokenStore,
       _onSessionExpired = onSessionExpired,
       _dio =
           dioOverride ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 25),
               headers: const {'Accept': 'application/json'},
             ),
           ),
       _refreshDio =
           refreshDioOverride ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 25),
               headers: const {'Accept': 'application/json'},
             ),
           ) {
    _dio.interceptors.add(
      _AuthRefreshInterceptor(
        dio: _dio,
        refreshDio: _refreshDio,
        tokenStore: _tokenStore,
        onSessionExpired: _onSessionExpired,
      ),
    );
  }

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStore _tokenStore;
  final VoidCallback? _onSessionExpired;

  Dio get dio => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw ProblemDetailsException.fromDioException(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw ProblemDetailsException.fromDioException(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw ProblemDetailsException.fromDioException(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw ProblemDetailsException.fromDioException(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw ProblemDetailsException.fromDioException(e);
    }
  }
}

class _AuthRefreshInterceptor extends Interceptor {
  _AuthRefreshInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.tokenStore,
    this.onSessionExpired,
  });

  final Dio dio;
  final Dio refreshDio;
  final TokenStore tokenStore;
  final VoidCallback? onSessionExpired;

  Completer<String?>? _refreshCompleter;

  static bool _isPublicAuthEndpoint(String path) {
    final normalized = path.toLowerCase();
    return normalized.endsWith('/auth/login') ||
        normalized.endsWith('/auth/register') ||
        normalized.endsWith('/auth/refresh');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthEndpoint(options.path)) {
      final token = await tokenStore.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;

    if (statusCode != 401 ||
        _isPublicAuthEndpoint(requestOptions.path) ||
        requestOptions.extra['_retried'] == true) {
      handler.next(err);
      return;
    }

    final sentToken = requestOptions.headers['Authorization'] as String?;
    final currentStoredToken = await tokenStore.getAccessToken();
    String? newAccessToken;

    if (currentStoredToken != null &&
        currentStoredToken.isNotEmpty &&
        sentToken != 'Bearer $currentStoredToken') {
      newAccessToken = currentStoredToken;
    } else {
      newAccessToken = await _singleFlightRefresh();
    }

    if (newAccessToken == null || newAccessToken.isEmpty) {
      await tokenStore.clearTokens();
      onSessionExpired?.call();
      handler.next(err);
      return;
    }

    final retryOptions = requestOptions.copyWith(
      headers: {
        ...requestOptions.headers,
        'Authorization': 'Bearer $newAccessToken',
      },
      extra: {...requestOptions.extra, '_retried': true},
    );

    try {
      final response = await dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryErr) {
      handler.next(retryErr);
    }
  }

  Future<String?> _singleFlightRefresh() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await tokenStore.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        completer.complete(null);
        return null;
      }

      final resp = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken, 'deviceInfo': 'Flutter Mobile'},
      );

      final data = resp.data;
      final newAccess = data?['accessToken'] as String?;
      final newRefresh = data?['refreshToken'] as String?;

      if (newAccess != null && newRefresh != null) {
        await tokenStore.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );
        completer.complete(newAccess);
        return newAccess;
      }

      completer.complete(null);
      return null;
    } catch (error) {
      if (error is DioException) {
        ProblemDetailsException.logConnectionError(error);
      }
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }
}
