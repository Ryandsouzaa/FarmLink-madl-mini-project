import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/app_user.dart';
import 'auth_service.dart';
import 'firestore_schema.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    required ActionCodeSettings actionCodeSettings,
    required String defaultPhoneCountryCode,
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  }) : _actionCodeSettings = actionCodeSettings,
       _defaultPhoneCountryCode = defaultPhoneCountryCode,
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;
  final ActionCodeSettings _actionCodeSettings;
  final String _defaultPhoneCountryCode;

  final Map<String, String> _phoneVerificationByIdentifier = <String, String>{};

  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser?> restoreSession() async {
    final User? user = _firebaseAuth.currentUser;
    if (user == null) {
      _currentUser = null;
      return null;
    }

    _currentUser = await _loadOrCreateProfile(user);
    return _currentUser;
  }

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final String normalizedIdentifier = identifier.trim();
      final String email = normalizedIdentifier.contains('@')
          ? normalizedIdentifier.toLowerCase()
          : await _emailForPhoneIdentifier(normalizedIdentifier);

      final UserCredential credential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      final User? user = credential.user;
      if (user == null) {
        throw AuthException('Unable to complete login. Please try again.');
      }

      final AppUser appUser = await _loadOrCreateProfile(user);
      _currentUser = appUser;
      return appUser;
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } on FirebaseException catch (error) {
      throw _mapFirebaseServiceException(error);
    }
  }

  @override
  Future<OtpRequestResult> requestOtp({required String identifier}) async {
    final String normalizedIdentifier = identifier.trim();
    if (normalizedIdentifier.isEmpty) {
      throw AuthException('Please enter email or phone.');
    }

    if (normalizedIdentifier.contains('@')) {
      try {
        await _firebaseAuth.sendSignInLinkToEmail(
          email: normalizedIdentifier.toLowerCase(),
          actionCodeSettings: _actionCodeSettings,
        );
        return const OtpRequestResult(
          message:
              'Sign-in link sent to email. Paste the full link below to continue.',
          inputType: OtpInputType.emailLink,
        );
      } on FirebaseAuthException catch (error) {
        throw _mapFirebaseAuthException(error);
      }
    }

    final String e164Phone = _toE164Phone(normalizedIdentifier);
    final String phoneLookupKey = _normalizePhoneDigits(normalizedIdentifier);
    final Completer<OtpRequestResult> completer = Completer<OtpRequestResult>();

    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: e164Phone,
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          final UserCredential signedIn = await _firebaseAuth
              .signInWithCredential(credential);
          final User? user = signedIn.user;
          if (user != null) {
            _currentUser = await _loadOrCreateProfile(user);
          }

          if (!completer.isCompleted) {
            completer.complete(
              const OtpRequestResult(
                message: 'Phone verified automatically.',
                inputType: OtpInputType.none,
              ),
            );
          }
        } on FirebaseAuthException catch (error) {
          if (!completer.isCompleted) {
            completer.completeError(_mapFirebaseAuthException(error));
          }
        }
      },
      verificationFailed: (FirebaseAuthException error) {
        if (!completer.isCompleted) {
          completer.completeError(_mapFirebaseAuthException(error));
        }
      },
      codeSent: (String verificationId, int? _) {
        _phoneVerificationByIdentifier[phoneLookupKey] = verificationId;
        if (!completer.isCompleted) {
          completer.complete(
            const OtpRequestResult(
              message: 'OTP sent to phone. Enter the 6-digit code.',
              inputType: OtpInputType.code,
            ),
          );
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _phoneVerificationByIdentifier[phoneLookupKey] = verificationId;
      },
    );

    return completer.future;
  }

  @override
  Future<AppUser> loginWithOtp({
    required String identifier,
    required String otpValue,
  }) async {
    final String normalizedIdentifier = identifier.trim();
    final String normalizedOtp = otpValue.trim();

    if (normalizedIdentifier.contains('@')) {
      try {
        if (!_firebaseAuth.isSignInWithEmailLink(normalizedOtp)) {
          throw AuthException(
            'Please paste a valid sign-in link from your email.',
          );
        }

        final UserCredential credential = await _firebaseAuth
            .signInWithEmailLink(
              email: normalizedIdentifier.toLowerCase(),
              emailLink: normalizedOtp,
            );

        final User? user = credential.user;
        if (user == null) {
          throw AuthException('Unable to sign in with email link.');
        }

        final AppUser appUser = await _loadOrCreateProfile(user);
        _currentUser = appUser;
        return appUser;
      } on FirebaseAuthException catch (error) {
        throw _mapFirebaseAuthException(error);
      }
    }

    final String phoneLookupKey = _normalizePhoneDigits(normalizedIdentifier);
    final String? verificationId =
        _phoneVerificationByIdentifier[phoneLookupKey];
    if (verificationId == null) {
      throw AuthException('Please request OTP again.');
    }

    try {
      final PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: normalizedOtp,
      );

      final UserCredential signedIn = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final User? user = signedIn.user;
      if (user == null) {
        throw AuthException('Unable to sign in with OTP.');
      }

      final AppUser appUser = await _loadOrCreateProfile(user);
      _phoneVerificationByIdentifier.remove(phoneLookupKey);
      _currentUser = appUser;
      return appUser;
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    }
  }

  @override
  Future<AppUser> register(RegisterPayload payload) async {
    final String normalizedEmail = payload.email.trim().toLowerCase();

    try {
      final UserCredential credential = await _firebaseAuth
          .createUserWithEmailAndPassword(
            email: normalizedEmail,
            password: payload.password,
          );

      final User? user = credential.user;
      if (user == null) {
        throw AuthException('Unable to create account. Please try again.');
      }

      final AppUser appUser = AppUser(
        id: user.uid,
        fullName: payload.fullName.trim(),
        email: normalizedEmail,
        phone: payload.phone.trim(),
        location: payload.location.trim(),
        role: payload.role,
        farmName: payload.role == AppUserRole.farmer
            ? payload.farmName?.trim()
            : null,
      );

      await _upsertUserProfile(
        appUser,
        provider: 'password',
        includeCreatedAt: true,
      );

      _currentUser = appUser;
      return appUser;
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } on FirebaseException catch (error) {
      throw _mapFirebaseServiceException(error);
    }
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) {
        throw AuthException('Google sign in was cancelled.');
      }

      final GoogleSignInAuthentication auth = await account.authentication;
      if (auth.idToken == null || auth.accessToken == null) {
        throw AuthException('Unable to complete Google sign in.');
      }

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
        accessToken: auth.accessToken,
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);
      final User? user = userCredential.user;
      if (user == null) {
        throw AuthException('Unable to complete Google sign in.');
      }

      final AppUser appUser = await _loadOrCreateProfile(
        user,
        displayNameFallback: account.displayName,
        emailFallback: account.email,
      );
      _currentUser = appUser;
      return appUser;
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } on FirebaseException catch (error) {
      throw _mapFirebaseServiceException(error);
    } catch (error) {
      final String raw = error.toString().toLowerCase();
      if (raw.contains('developer_error') ||
          raw.contains('apiexception: 10') ||
          raw.contains('unknown calling package')) {
        throw AuthException(
          'Google sign in is misconfigured. Verify Android package name, '
          'SHA-1/SHA-256 fingerprints in Firebase, then re-download '
          'google-services.json.',
        );
      }
      throw AuthException('Google sign in failed. Please try again.');
    }
  }

  @override
  Future<AppUser> signInWithApple() async {
    final bool available = await SignInWithApple.isAvailable();
    if (!available) {
      throw AuthException('Apple sign in is not available on this device.');
    }

    try {
      final String rawNonce = _generateNonce();
      final String hashedNonce = _sha256(rawNonce);

      final AuthorizationCredentialAppleID appleIdCredential =
          await SignInWithApple.getAppleIDCredential(
            scopes: <AppleIDAuthorizationScopes>[
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
            nonce: hashedNonce,
          );

      if (appleIdCredential.identityToken == null) {
        throw AuthException('Apple sign in failed: missing identity token.');
      }

      final OAuthCredential credential = OAuthProvider('apple.com').credential(
        idToken: appleIdCredential.identityToken,
        rawNonce: rawNonce,
      );

      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(credential);
      final User? user = userCredential.user;
      if (user == null) {
        throw AuthException('Unable to complete Apple sign in.');
      }

      final AppUser appUser = await _loadOrCreateProfile(
        user,
        displayNameFallback: _nameFromAppleCredential(appleIdCredential),
      );
      _currentUser = appUser;
      return appUser;
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    } on SignInWithAppleAuthorizationException catch (error) {
      throw AuthException(error.message);
    } on SignInWithAppleNotSupportedException {
      throw AuthException('Apple sign in is not available on this device.');
    }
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

    _currentUser = guestUser;
    return guestUser;
  }

  @override
  Future<void> sendPasswordResetLink(String email) async {
    try {
      final String normalizedIdentifier = email.trim();
      final String resolvedEmail = normalizedIdentifier.contains('@')
          ? normalizedIdentifier.toLowerCase()
          : await _emailForPhoneIdentifier(normalizedIdentifier);

      await _firebaseAuth.sendPasswordResetEmail(email: resolvedEmail);
    } on FirebaseAuthException catch (error) {
      throw _mapFirebaseAuthException(error);
    }
  }

  @override
  void logout() {
    _currentUser = null;
    _phoneVerificationByIdentifier.clear();
    unawaited(_googleSignIn.signOut());
    unawaited(_firebaseAuth.signOut());
  }

  Future<String> _emailForPhoneIdentifier(String phone) async {
    final String normalizedPhone = _normalizePhoneDigits(phone);
    if (normalizedPhone.isEmpty) {
      throw AuthException('Please enter a valid phone number.');
    }

    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection(FirestoreSchema.users)
          .where('phoneNormalized', isEqualTo: normalizedPhone)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        throw AuthException('No account found for this phone number.');
      }

      final String? email = _asString(snapshot.docs.first.data()['email']);
      if (email == null) {
        throw AuthException('Phone account is missing an email address.');
      }

      return email.toLowerCase();
    } on FirebaseException catch (error) {
      throw _mapFirebaseServiceException(error);
    }
  }

  AuthException _mapFirebaseServiceException(FirebaseException error) {
    final String message = (error.message ?? '').trim();
    final String lower = message.toLowerCase();

    if (lower.contains('cloud firestore api has not been used') ||
        lower.contains('firestore.googleapis.com') ||
        (error.code == 'permission-denied' && lower.contains('firestore'))) {
      return AuthException(
        'Cloud Firestore is not enabled for this Firebase project. Enable '
        'Firestore API and create a Firestore database, then try again.',
      );
    }

    if (lower.contains('service is currently unavailable') ||
        lower.contains('transient condition')) {
      return AuthException(
        'The authentication service is temporarily unavailable. Please try '
        'again in a few moments.',
      );
    }

    return AuthException(
      message.isEmpty ? 'Service temporarily unavailable.' : message,
    );
  }

  Future<AppUser> _loadOrCreateProfile(
    User user, {
    String? displayNameFallback,
    String? emailFallback,
  }) async {
    final DocumentReference<Map<String, dynamic>> docRef = _firestore
        .collection(FirestoreSchema.users)
        .doc(user.uid);

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await docRef.get();
    if (snapshot.exists && snapshot.data() != null) {
      final AppUser appUser = _appUserFromMap(
        snapshot.data()!,
        uidFallback: user.uid,
        emailFallback: user.email ?? emailFallback,
      );

      await _upsertUserProfile(appUser, provider: _providerNameFor(user));
      return appUser;
    }

    final String fullName =
        _asString(displayNameFallback) ??
        _asString(user.displayName) ??
        'FarmLink User';
    final String phone = _asString(user.phoneNumber) ?? '0000000000';
    final String email =
        _asString(user.email) ??
        _asString(emailFallback) ??
        _syntheticEmail(user.uid);

    final AppUser appUser = AppUser(
      id: user.uid,
      fullName: fullName,
      email: email.toLowerCase(),
      phone: phone,
      location: 'Unknown',
      role: AppUserRole.consumer,
    );

    await _upsertUserProfile(
      appUser,
      provider: _providerNameFor(user),
      includeCreatedAt: true,
    );
    return appUser;
  }

  Future<void> _upsertUserProfile(
    AppUser user, {
    required String provider,
    bool includeCreatedAt = false,
  }) async {
    final Map<String, dynamic> data = <String, dynamic>{
      'uid': user.id,
      'fullName': user.fullName,
      'email': user.email.toLowerCase(),
      'phone': user.phone,
      'phoneNormalized': _normalizePhoneDigits(user.phone),
      'location': user.location,
      'role': user.role.name,
      'farmName': user.farmName,
      'provider': provider,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (includeCreatedAt) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }

    await _firestore
        .collection(FirestoreSchema.users)
        .doc(user.id)
        .set(data, SetOptions(merge: true));
  }

  AppUser _appUserFromMap(
    Map<String, dynamic> data, {
    required String uidFallback,
    String? emailFallback,
  }) {
    final String roleRaw = _asString(data['role']) ?? 'consumer';
    final AppUserRole role = roleRaw.toLowerCase().contains('farmer')
        ? AppUserRole.farmer
        : AppUserRole.consumer;

    final String email =
        _asString(data['email']) ??
        _asString(emailFallback) ??
        _syntheticEmail(uidFallback);

    return AppUser(
      id: _asString(data['uid']) ?? uidFallback,
      fullName: _asString(data['fullName']) ?? 'FarmLink User',
      email: email.toLowerCase(),
      phone: _asString(data['phone']) ?? '0000000000',
      location: _asString(data['location']) ?? 'Unknown',
      role: role,
      farmName: _asString(data['farmName']),
    );
  }

  AuthException _mapFirebaseAuthException(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return AuthException('Please enter a valid email address.');
      case 'user-not-found':
        return AuthException('No account found. Please register first.');
      case 'wrong-password':
      case 'invalid-credential':
        return AuthException('Invalid credentials. Please try again.');
      case 'email-already-in-use':
        return AuthException('An account with this email already exists.');
      case 'weak-password':
        return AuthException(
          'Password is too weak. Please use at least 8 characters.',
        );
      case 'network-request-failed':
        return AuthException(
          'Unable to reach the server. Check your internet connection.',
        );
      case 'invalid-verification-code':
        return AuthException('Invalid OTP. Please try again.');
      case 'session-expired':
        return AuthException('OTP expired. Please request a new code.');
      case 'too-many-requests':
        return AuthException('Too many attempts. Please try again later.');
      default:
        return AuthException(error.message ?? 'Authentication failed.');
    }
  }

  String _nameFromAppleCredential(AuthorizationCredentialAppleID credential) {
    final String given = credential.givenName?.trim() ?? '';
    final String family = credential.familyName?.trim() ?? '';
    final String fullName = '$given $family'.trim();
    return fullName.isEmpty ? 'Apple User' : fullName;
  }

  String _providerNameFor(User user) {
    if (user.providerData.isEmpty) {
      return 'password';
    }
    return user.providerData.first.providerId;
  }

  String _toE164Phone(String phoneInput) {
    final String normalized = _normalizePhoneDigits(phoneInput);
    if (normalized.isEmpty) {
      throw AuthException('Please enter a valid phone number.');
    }
    return '+$normalized';
  }

  String _normalizePhoneDigits(String value) {
    String digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00')) {
      digits = digits.substring(2);
    }

    if (digits.startsWith('0')) {
      final String country = _defaultPhoneCountryCode.replaceAll('+', '');
      digits = '$country${digits.substring(1)}';
    }

    return digits;
  }

  String _syntheticEmail(String uid) => '$uid@phone.farmlink.local';

  String _generateNonce([int length = 32]) {
    const String charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final Random random = Random.secure();

    return List<String>.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256(String input) {
    final List<int> bytes = utf8.encode(input);
    final Digest digest = sha256.convert(bytes);
    return digest.toString();
  }

  String? _asString(dynamic value) {
    if (value == null) {
      return null;
    }

    final String normalized = value.toString().trim();
    return normalized.isEmpty ? null : normalized;
  }
}
