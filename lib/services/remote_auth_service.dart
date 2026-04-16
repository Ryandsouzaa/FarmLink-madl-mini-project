import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';
import 'auth_service.dart';

class RemoteAuthService implements AuthService {
  RemoteAuthService({required this.baseUrl, http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _httpClient;

  @override
  AppUser? get currentUser => _currentUser;

  AppUser? _currentUser;

  @override
  Future<AppUser?> restoreSession() async => _currentUser;

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    final Map<String, dynamic> payload = await _postJson(
      '/auth/login',
      <String, dynamic>{'identifier': identifier.trim(), 'password': password},
    );

    final AppUser user = _userFromResponse(
      payload,
      fallbackIdentifier: identifier,
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<OtpRequestResult> requestOtp({required String identifier}) async {
    final Map<String, dynamic> payload = await _postJson(
      '/auth/otp/request',
      <String, dynamic>{'identifier': identifier.trim()},
    );

    final String message =
        _asString(payload['message']) ?? 'OTP sent successfully.';
    final String mode = _asString(payload['mode'])?.toLowerCase() ?? 'code';
    final OtpInputType inputType = switch (mode) {
      'email_link' => OtpInputType.emailLink,
      'none' => OtpInputType.none,
      _ => OtpInputType.code,
    };

    return OtpRequestResult(message: message, inputType: inputType);
  }

  @override
  Future<AppUser> loginWithOtp({
    required String identifier,
    required String otpValue,
  }) async {
    final Map<String, dynamic> payload = await _postJson(
      '/auth/otp/verify',
      <String, dynamic>{
        'identifier': identifier.trim(),
        'otp': otpValue.trim(),
      },
    );

    final AppUser user = _userFromResponse(
      payload,
      fallbackIdentifier: identifier,
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<AppUser> register(RegisterPayload payload) async {
    final Map<String, dynamic> response =
        await _postJson('/auth/register', <String, dynamic>{
          'fullName': payload.fullName.trim(),
          'email': payload.email.trim(),
          'phone': payload.phone.trim(),
          'location': payload.location.trim(),
          'password': payload.password,
          'role': payload.role.name,
          if (payload.farmName != null && payload.farmName!.trim().isNotEmpty)
            'farmName': payload.farmName!.trim(),
        });

    final AppUser user = _userFromResponse(
      response,
      fallbackIdentifier: payload.email,
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    throw AuthException(
      'Google sign in is not available on the remote auth service. Use Firebase auth mode.',
    );
  }

  @override
  Future<AppUser> signInWithApple() async {
    throw AuthException(
      'Apple sign in is not available on the remote auth service. Use Firebase auth mode.',
    );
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
    await _postJson('/auth/password-reset', <String, dynamic>{
      'email': email.trim(),
    });
  }

  @override
  void logout() {
    _currentUser = null;
  }

  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final Uri uri = _buildUri(path);
    late http.Response response;

    try {
      response = await _httpClient.post(
        uri,
        headers: const <String, String>{
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );
    } catch (_) {
      throw AuthException(
        'Unable to reach the server. Check your internet connection.',
      );
    }

    final Map<String, dynamic> payload = _decodePayload(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(
        _errorMessageFrom(payload) ??
            'Request failed with status ${response.statusCode}.',
      );
    }

    return payload;
  }

  Uri _buildUri(String path) {
    final String normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final String normalizedPath = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Map<String, dynamic> _decodePayload(String rawBody) {
    if (rawBody.trim().isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final dynamic decoded = jsonDecode(rawBody);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return <String, dynamic>{'data': decoded};
    } catch (_) {
      return <String, dynamic>{'raw': rawBody};
    }
  }

  AppUser _userFromResponse(
    Map<String, dynamic> payload, {
    required String fallbackIdentifier,
  }) {
    final Map<String, dynamic> userData = _extractUserData(payload);

    final String email =
        _asString(userData['email']) ?? fallbackIdentifier.trim().toLowerCase();
    final String phone = _asString(userData['phone']) ?? '0000000000';
    final String fullName =
        _asString(userData['fullName']) ??
        _asString(userData['name']) ??
        'User';
    final String location = _asString(userData['location']) ?? 'Unknown';
    final AppUserRole role = _roleFrom(userData['role']);
    final String? farmName =
        _asString(userData['farmName']) ?? _asString(userData['farm_name']);
    final String id =
        _asString(userData['id']) ??
        _asString(userData['userId']) ??
        DateTime.now().microsecondsSinceEpoch.toString();

    return AppUser(
      id: id,
      fullName: fullName,
      email: email,
      phone: phone,
      location: location,
      role: role,
      farmName: role == AppUserRole.farmer ? farmName : null,
    );
  }

  Map<String, dynamic> _extractUserData(Map<String, dynamic> payload) {
    final dynamic user = payload['user'];
    if (user is Map<String, dynamic>) {
      return user;
    }

    final dynamic data = payload['data'];
    if (data is Map<String, dynamic>) {
      final dynamic nestedUser = data['user'];
      if (nestedUser is Map<String, dynamic>) {
        return nestedUser;
      }

      if (data.containsKey('email') || data.containsKey('fullName')) {
        return data;
      }
    }

    if (payload.containsKey('email') || payload.containsKey('fullName')) {
      return payload;
    }

    throw AuthException('Unexpected user payload from server.');
  }

  String? _errorMessageFrom(Map<String, dynamic> payload) {
    final String? message = _asString(payload['message']);
    if (message != null) {
      return message;
    }

    final String? error = _asString(payload['error']);
    if (error != null) {
      return error;
    }

    final dynamic errors = payload['errors'];
    if (errors is List && errors.isNotEmpty) {
      final String? first = _asString(errors.first);
      if (first != null) {
        return first;
      }
    }

    return null;
  }

  AppUserRole _roleFrom(dynamic role) {
    final String normalized = _asString(role)?.toLowerCase() ?? '';
    if (normalized.contains('farmer')) {
      return AppUserRole.farmer;
    }
    return AppUserRole.consumer;
  }

  String? _asString(dynamic value) {
    if (value == null) {
      return null;
    }

    final String stringValue = value.toString().trim();
    return stringValue.isEmpty ? null : stringValue;
  }
}
