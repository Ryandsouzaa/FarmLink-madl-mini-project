import '../models/app_user.dart';
import 'auth_service.dart';

class MockAuthService implements AuthService {
  final List<_CredentialRecord> _records = <_CredentialRecord>[
    _CredentialRecord(
      user: const AppUser(
        id: 'seed-customer-1',
        fullName: 'Test Customer',
        email: 'customer@farmlink.app',
        phone: '0771234567',
        location: 'Colombo District, Western Province',
        role: AppUserRole.consumer,
      ),
      password: 'farmlink123',
    ),
    _CredentialRecord(
      user: const AppUser(
        id: 'seed-farmer-1',
        fullName: 'Test Farmer',
        email: 'farmer@farmlink.app',
        phone: '0719876543',
        location: 'Kurunegala, North Western Province',
        role: AppUserRole.farmer,
        farmName: 'Silva Organic Farm',
      ),
      password: 'farmlink123',
    ),
  ];

  AppUser? _currentUser;
  final Map<String, String> _pendingOtps = <String, String>{};

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser?> restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return _currentUser;
  }

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final String normalizedIdentifier = identifier.trim().toLowerCase();
    final String digits = identifier.replaceAll(RegExp(r'\D'), '');

    _CredentialRecord? record;
    for (final _CredentialRecord candidate in _records) {
      final bool matchedEmail =
          candidate.user.email.trim().toLowerCase() == normalizedIdentifier;
      final bool matchedPhone =
          candidate.user.phone.replaceAll(RegExp(r'\D'), '') == digits;
      if (matchedEmail || matchedPhone) {
        record = candidate;
        break;
      }
    }

    if (record == null) {
      throw AuthException('Account not found. Please register first.');
    }

    if (record.password != password.trim()) {
      throw AuthException('Invalid credentials. Please try again.');
    }

    _currentUser = record.user;
    return record.user;
  }

  @override
  Future<OtpRequestResult> requestOtp({required String identifier}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final _CredentialRecord record = _findRecord(identifier);
    final String normalizedIdentifier = _normalizeIdentifier(identifier);
    _pendingOtps[normalizedIdentifier] = '123456';

    final bool looksLikeEmail = normalizedIdentifier.contains('@');
    return OtpRequestResult(
      message: looksLikeEmail
          ? 'Demo OTP sent to ${record.user.email}. Use 123456.'
          : 'Demo OTP sent to ${record.user.phone}. Use 123456.',
      inputType: OtpInputType.code,
    );
  }

  @override
  Future<AppUser> loginWithOtp({
    required String identifier,
    required String otpValue,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final _CredentialRecord record = _findRecord(identifier);
    final String normalizedIdentifier = _normalizeIdentifier(identifier);
    final String? expectedOtp = _pendingOtps[normalizedIdentifier];

    if (expectedOtp == null) {
      throw AuthException('Please request an OTP first.');
    }
    if (otpValue.trim() != expectedOtp) {
      throw AuthException('Invalid OTP. Please try again.');
    }

    _pendingOtps.remove(normalizedIdentifier);
    _currentUser = record.user;
    return record.user;
  }

  @override
  Future<AppUser> register(RegisterPayload payload) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final String normalizedEmail = payload.email.trim().toLowerCase();
    final String normalizedPhone = payload.phone.replaceAll(RegExp(r'\D'), '');

    final bool emailExists = _records.any((final _CredentialRecord record) {
      return record.user.email.trim().toLowerCase() == normalizedEmail;
    });

    if (emailExists) {
      throw AuthException('An account with this email already exists.');
    }

    final bool phoneExists = _records.any((final _CredentialRecord record) {
      return record.user.phone.replaceAll(RegExp(r'\D'), '') == normalizedPhone;
    });

    if (phoneExists) {
      throw AuthException('An account with this phone already exists.');
    }

    final AppUser user = AppUser(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      fullName: payload.fullName.trim(),
      email: normalizedEmail,
      phone: payload.phone.trim(),
      location: payload.location.trim(),
      role: payload.role,
      farmName: payload.role == AppUserRole.farmer
          ? payload.farmName?.trim()
          : null,
    );

    _records.add(_CredentialRecord(user: user, password: payload.password));
    _currentUser = user;
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final AppUser user = _records
        .firstWhere(
          (_CredentialRecord record) =>
              record.user.email.toLowerCase() == 'google@farmlink.app',
          orElse: () {
            const AppUser newUser = AppUser(
              id: 'google-user',
              fullName: 'Google User',
              email: 'google@farmlink.app',
              phone: '0700000000',
              location: 'Unknown',
              role: AppUserRole.consumer,
            );
            final _CredentialRecord record = _CredentialRecord(
              user: newUser,
              password: '',
            );
            _records.add(record);
            return record;
          },
        )
        .user;

    _currentUser = user;
    return user;
  }

  @override
  Future<AppUser> signInWithApple() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final AppUser user = _records
        .firstWhere(
          (_CredentialRecord record) =>
              record.user.email.toLowerCase() == 'apple@farmlink.app',
          orElse: () {
            const AppUser newUser = AppUser(
              id: 'apple-user',
              fullName: 'Apple User',
              email: 'apple@farmlink.app',
              phone: '0700000001',
              location: 'Unknown',
              role: AppUserRole.consumer,
            );
            final _CredentialRecord record = _CredentialRecord(
              user: newUser,
              password: '',
            );
            _records.add(record);
            return record;
          },
        )
        .user;

    _currentUser = user;
    return user;
  }

  @override
  Future<AppUser> continueAsGuest() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    const AppUser guestUser = AppUser(
      id: 'guest-user',
      fullName: 'Guest Shopper',
      email: 'guest@farmlink.app',
      phone: '0000000000',
      location: 'Unknown',
      role: AppUserRole.consumer,
      isGuest: true,
    );

    _currentUser = guestUser;
    return guestUser;
  }

  @override
  Future<void> sendPasswordResetLink(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));

    final String normalizedEmail = email.trim().toLowerCase();
    final bool exists = _records.any(
      (final _CredentialRecord record) =>
          record.user.email.trim().toLowerCase() == normalizedEmail,
    );

    if (!exists) {
      throw AuthException('No account found for this email.');
    }
  }

  @override
  void logout() {
    _currentUser = null;
  }

  _CredentialRecord _findRecord(String identifier) {
    final String normalizedIdentifier = identifier.trim().toLowerCase();
    final String digits = identifier.replaceAll(RegExp(r'\D'), '');

    for (final _CredentialRecord candidate in _records) {
      final bool matchedEmail =
          candidate.user.email.trim().toLowerCase() == normalizedIdentifier;
      final bool matchedPhone =
          candidate.user.phone.replaceAll(RegExp(r'\D'), '') == digits;
      if (matchedEmail || matchedPhone) {
        return candidate;
      }
    }

    throw AuthException('Account not found. Please register first.');
  }

  String _normalizeIdentifier(String identifier) {
    final String trimmed = identifier.trim();
    if (trimmed.contains('@')) {
      return trimmed.toLowerCase();
    }
    return trimmed.replaceAll(RegExp(r'\D'), '');
  }
}

class _CredentialRecord {
  _CredentialRecord({required this.user, required this.password});

  final AppUser user;
  final String password;
}
