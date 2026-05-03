import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

class AppConfig {
  static const String _apiBaseUrlFromEnv = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    final envUrl = _apiBaseUrlFromEnv.trim();
    if (envUrl.isNotEmpty) {
      return envUrl;
    }

    // Fallbacks for local development only:
    // - Android emulator reaches host machine via 10.0.2.2
    // - Other platforms keep localhost
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8085';
    }
    return 'http://localhost:8085';
  }


  static const String productImageFilesPath = '/api/files';
}
