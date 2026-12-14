import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application-wide configuration values and environment helpers.
class AppConfig {
  AppConfig._();

  static const String appName = 'RoomKH';
  static const String tokenStorageKey = 'roomkh_access_token';
  static const String userStorageKey = 'roomkh_user_json';
  static const Duration requestTimeout = Duration(seconds: 20);

  /// Base URL for the RoomKH Spring Boot API.
  ///
  /// Reads `API_BASE_URL` from `.env` and falls back to platform-appropriate
  /// local development defaults.
  static String get apiBaseUrl {
    final envUrl = dotenv.env['API_BASE_URL']?.trim();
    if (envUrl != null && envUrl.isNotEmpty) {
      return envUrl.endsWith('/')
          ? envUrl.substring(0, envUrl.length - 1)
          : envUrl;
    }
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return 'http://localhost:8080';
    }
    return 'http://10.0.2.2:8080';
    return 'http://10.0.2.2:8080';
  }
}
