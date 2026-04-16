class AppEnvironment {
  const AppEnvironment._();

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
