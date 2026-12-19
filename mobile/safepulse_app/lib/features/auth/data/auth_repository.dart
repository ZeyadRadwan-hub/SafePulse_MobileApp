// ignore_for_file: prefer_initializing_formals
import 'package:dio/dio.dart';

import '../../../core/models/auth_and_core_dtos.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/token_store.dart';

class AuthRepository {
  AuthRepository({required ApiClient apiClient, required TokenStore tokenStore})
    : _apiClient = apiClient,
      _tokenStore = tokenStore;

  final ApiClient _apiClient;
  final TokenStore _tokenStore;

  Future<AuthResponseDto> register({
    required String fullName,
    required String email,
    required String password,
    required int age,
    required String preferredLanguage,
    required List<String> chronicConditionCodes,
  }) async {
    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'password': password,
        'age': age,
        'preferredLanguage': preferredLanguage,
        'chronicConditionCodes': chronicConditionCodes,
        'deviceInfo': 'Flutter Mobile',
      },
    );
    final dto = AuthResponseDto.fromJson(resp.data!);
    await _tokenStore.saveTokens(
      accessToken: dto.accessToken,
      refreshToken: dto.refreshToken,
    );
    return dto;
  }

  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'email': email.trim(),
        'password': password,
        'deviceInfo': 'Flutter Mobile',
      },
    );
    final dto = AuthResponseDto.fromJson(resp.data!);
    await _tokenStore.saveTokens(
      accessToken: dto.accessToken,
      refreshToken: dto.refreshToken,
    );
    return dto;
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStore.getRefreshToken();
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _apiClient.post<void>(
          '/auth/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } catch (_) {
      // Clear local tokens regardless of network outcome on logout.
    } finally {
      await _tokenStore.clearTokens();
    }
  }

  Future<ProfileDto> getProfile() async {
    final resp = await _apiClient.get<Map<String, dynamic>>('/profile');
    return ProfileDto.fromJson(resp.data!);
  }

  Future<List<ChronicConditionDto>> getChronicConditionCatalog() async {
    final resp = await _apiClient.get<List<dynamic>>(
      '/profile/chronic-conditions/catalog',
    );
    return (resp.data ?? const [])
        .map((e) => ChronicConditionDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProfileDto> updateLanguage(String languageCode) async {
    final resp = await _apiClient.put<Map<String, dynamic>>(
      '/profile/language',
      data: {'preferredLanguage': languageCode},
    );
    return ProfileDto.fromJson(resp.data!);
  }

  Future<void> completeOnboarding() async {
    await _apiClient.post<Map<String, dynamic>>('/profile/onboarding/complete');
  }

  Future<LabReportDetailDto> uploadLabReport({
    required List<int> bytes,
    required String fileName,
    String? labName,
    String? title,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
      if (labName != null && labName.isNotEmpty) 'labName': labName,
      if (title != null && title.isNotEmpty) 'title': title,
    });

    final resp = await _apiClient.post<Map<String, dynamic>>(
      '/labs/upload',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    return LabReportDetailDto.fromJson(resp.data!);
  }
}
