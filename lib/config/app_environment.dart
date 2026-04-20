import 'package:flutter/services.dart';

class AppEnvironment {
  const AppEnvironment._();

  static final Map<String, String> _envValues = <String, String>{};

  static Future<void> loadEnvFile() async {
    try {
      final String rawEnv = await rootBundle.loadString('.env');
      final List<String> lines = rawEnv.split('\n');
      for (final String line in lines) {
        final String trimmed = line.trim();
        if (trimmed.isEmpty ||
            trimmed.startsWith('#') ||
            !trimmed.contains('=')) {
          continue;
        }
        final int separatorIndex = trimmed.indexOf('=');
        final String key = trimmed.substring(0, separatorIndex).trim();
        final String value = trimmed.substring(separatorIndex + 1).trim();
        if (key.isNotEmpty) {
          _envValues[key] = value;
        }
      }
    } catch (_) {
      // Keep defaults when .env is missing or unreadable.
    }
  }

  static const String authProvider = String.fromEnvironment(
    'AUTH_PROVIDER',
    defaultValue: 'firebase',
  );

  static const String appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.example.com',
  );

  static const bool useMockBackend = bool.fromEnvironment(
    'USE_MOCK_BACKEND',
    defaultValue: false,
  );

  static const String firebaseEmailLinkUrl = String.fromEnvironment(
    'FIREBASE_EMAIL_LINK_URL',
    defaultValue: 'https://farmlink-auth.page.link/login',
  );

  static const String androidPackageName = String.fromEnvironment(
    'ANDROID_PACKAGE_NAME',
    defaultValue: 'com.example.mad_mini_project',
  );

  static const String iosBundleId = String.fromEnvironment(
    'IOS_BUNDLE_ID',
    defaultValue: 'com.example.madMiniProject',
  );

  static String get geminiApiKey {
    const String defineValue = String.fromEnvironment(
      'GEMINI_API_KEY',
      defaultValue: '',
    );
    if (defineValue.isNotEmpty) {
      return defineValue;
    }
    return _envValues['GEMINI_API_KEY'] ?? '';
  }

  static const String defaultPhoneCountryCode = String.fromEnvironment(
    'DEFAULT_PHONE_COUNTRY_CODE',
    defaultValue: '+94',
  );

  static bool get useFirebaseAuth => authProvider.toLowerCase() == 'firebase';

  static bool get useRemoteAuth {
    final String provider = authProvider.toLowerCase();
    if (provider == 'remote') {
      return true;
    }
    if (provider == 'firebase' || provider == 'mock') {
      return false;
    }
    return !useMockBackend;
  }
}
