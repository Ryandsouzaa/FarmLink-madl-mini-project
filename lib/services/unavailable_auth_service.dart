import '../models/app_user.dart';
import 'auth_service.dart';

class UnavailableAuthService implements AuthService {
  UnavailableAuthService({required String reason})
    : _reason = reason.trim().isEmpty
          ? 'No additional details were provided.'
          : reason.trim();

  final String _reason;

  static const String _baseMessage =
      'Firebase auth provider is selected, but initialization failed.';

  String get _errorMessage => '$_baseMessage $_reason';

  @override
  AppUser? get currentUser => null;

  @override
  Future<AppUser?> restoreSession() async => null;

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    throw AuthException(_errorMessage);
  }

  @override
  Future<OtpRequestResult> requestOtp({required String identifier}) async {
    throw AuthException(_errorMessage);
  }

  @override
  Future<AppUser> loginWithOtp({
    required String identifier,
    required String otpValue,
  }) async {
    throw AuthException(_errorMessage);
  }

  @override
  Future<AppUser> register(RegisterPayload payload) async {
    throw AuthException(_errorMessage);
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    throw AuthException(_errorMessage);
  }

  @override
  Future<AppUser> signInWithApple() async {
    throw AuthException(_errorMessage);
  }

  @override
  Future<AppUser> continueAsGuest() async {
    const AppUser guestUser = AppUser(
      id: 'guest-user',
      fullName: 'Guest Shopper',
      email: 'guest@farmlink.app',
      phone: '0000000000',
      location: 'Unknown',
      role: AppUserRole.consumer,
      isGuest: true,
    );

    return guestUser;
  }

  @override
  Future<void> sendPasswordResetLink(String email) async {
    throw AuthException(_errorMessage);
  }

  @override
  void logout() {}
}
