import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    final configuredBaseUrl = _envBaseUrl.trim();
    if (configuredBaseUrl.isNotEmpty) {
      if (kReleaseMode &&
          !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android) {
        final uri = Uri.tryParse(configuredBaseUrl);
        if (uri == null ||
            uri.scheme.toLowerCase() != 'https' ||
            uri.host.isEmpty) {
          throw StateError(
            'Android release builds require API_BASE_URL to be an HTTPS URL.',
          );
        }
      }
      return configuredBaseUrl;
    }

    if (kReleaseMode &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      throw StateError(
        'Set API_BASE_URL to the deployed HTTPS API before building an Android release.',
      );
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5080/api/v1';
    }
    return 'http://localhost:5080/api/v1';
  }
}
