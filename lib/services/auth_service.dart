import '../models/app_user.dart';

enum OtpInputType { code, emailLink, none }

class OtpRequestResult {
  const OtpRequestResult({required this.message, required this.inputType});

  final String message;
  final OtpInputType inputType;

  bool get requiresInput => inputType != OtpInputType.none;
}

class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class AuthService {
  AppUser? get currentUser;

  Future<AppUser?> restoreSession() async => currentUser;

  Future<AppUser> login({required String identifier, required String password});

  Future<OtpRequestResult> requestOtp({required String identifier}) async {
    throw AuthException('OTP login is not supported by this auth provider.');
  }

  Future<AppUser> loginWithOtp({
    required String identifier,
    required String otpValue,
  }) async {
    throw AuthException('OTP login is not supported by this auth provider.');
  }

  Future<AppUser> register(RegisterPayload payload);

  Future<AppUser> signInWithGoogle() async {
    throw AuthException(
      'Google sign in is not supported by this auth provider.',
    );
  }

  Future<AppUser> signInWithApple() async {
    throw AuthException(
      'Apple sign in is not supported by this auth provider.',
    );
  }

  Future<AppUser> continueAsGuest();

  Future<void> sendPasswordResetLink(String email);

  void logout();
}
