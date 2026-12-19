import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safepulse_app/core/network/api_client.dart';
import 'package:safepulse_app/core/storage/token_store.dart';

class _InMemoryTokenStore implements TokenStore {
  _InMemoryTokenStore({this.accessToken, this.refreshToken});

  String? accessToken;
  String? refreshToken;

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }
}

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);
}

ResponseBody _jsonBody(Object data, int statusCode) => ResponseBody.fromString(
  jsonEncode(data),
  statusCode,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

void main() {
  test(
    'ApiClient executes single-flight refresh once for concurrent 401 calls',
    () async {
      final tokenStore = _InMemoryTokenStore(
        accessToken: 'expired-access',
        refreshToken: 'valid-refresh-1',
      );

      int refreshCallCount = 0;
      bool sessionExpiredCalled = false;

      final mainDio = Dio(BaseOptions(baseUrl: 'http://localhost:5080/api/v1'));
      final refreshDio = Dio(
        BaseOptions(baseUrl: 'http://localhost:5080/api/v1'),
      );

      mainDio.httpClientAdapter = _FakeHttpAdapter((options) async {
        final auth = options.headers['Authorization'];
        if (auth == 'Bearer fresh-access-2') {
          return _jsonBody({'ok': true, 'path': options.path}, 200);
        }
        return _jsonBody({'title': 'unauthorized'}, 401);
      });

      refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
        refreshCallCount += 1;
        await Future<void>.delayed(const Duration(milliseconds: 25));
        return _jsonBody({
          'accessToken': 'fresh-access-2',
          'expiresAtUtc': '2026-12-18T19:00:00Z',
          'refreshToken': 'rotated-refresh-2',
          'user': {
            'id': '1',
            'fullName': 'Test',
            'email': 'test@example.com',
            'preferredLanguage': 'ar',
            'onboardingCompleted': true,
            'motivationalStars': 0,
          },
        }, 200);
      });

      final client = ApiClient(
        baseUrl: 'http://localhost:5080/api/v1',
        tokenStore: tokenStore,
        dioOverride: mainDio,
        refreshDioOverride: refreshDio,
        onSessionExpired: () => sessionExpiredCalled = true,
      );

      final responses = await Future.wait([
        client.get<Map<String, dynamic>>('/profile'),
        client.get<Map<String, dynamic>>('/symptoms'),
        client.get<Map<String, dynamic>>('/doses/today'),
      ]);

      expect(refreshCallCount, 1);
      expect(sessionExpiredCalled, isFalse);
      expect(await tokenStore.getAccessToken(), 'fresh-access-2');
      expect(await tokenStore.getRefreshToken(), 'rotated-refresh-2');
      expect(responses.every((r) => r.statusCode == 200), isTrue);
    },
  );

  test(
    'ApiClient clears tokens and triggers sessionExpired when refresh fails',
    () async {
      final tokenStore = _InMemoryTokenStore(
        accessToken: 'expired-access',
        refreshToken: 'revoked-refresh',
      );
      bool sessionExpiredCalled = false;

      final mainDio = Dio(BaseOptions(baseUrl: 'http://localhost:5080/api/v1'));
      final refreshDio = Dio(
        BaseOptions(baseUrl: 'http://localhost:5080/api/v1'),
      );

      mainDio.httpClientAdapter = _FakeHttpAdapter(
        (_) async => _jsonBody({'title': 'unauthorized'}, 401),
      );
      refreshDio.httpClientAdapter = _FakeHttpAdapter(
        (_) async => _jsonBody({'title': 'invalid_refresh_token'}, 401),
      );

      final client = ApiClient(
        baseUrl: 'http://localhost:5080/api/v1',
        tokenStore: tokenStore,
        dioOverride: mainDio,
        refreshDioOverride: refreshDio,
        onSessionExpired: () => sessionExpiredCalled = true,
      );

      await expectLater(
        client.get<Map<String, dynamic>>('/profile'),
        throwsException,
      );
      expect(sessionExpiredCalled, isTrue);
      expect(await tokenStore.getAccessToken(), isNull);
      expect(await tokenStore.getRefreshToken(), isNull);
    },
  );
}
