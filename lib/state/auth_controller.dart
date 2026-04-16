import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/mock_auth_service.dart';

class AuthController extends ChangeNotifier {
  AuthController({AuthService? authService})
    : _authService = authService ?? MockAuthService() {
    _currentUser = _authService.currentUser;
  }

  static const String customerHomeRoute = '/home';
  static const String farmerHomeRoute = '/farmer-home';
  static const String loginHomeRoute = '/login-home';

  final AuthService _authService;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  OtpRequestResult? _lastOtpRequestResult;

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  OtpRequestResult? get lastOtpRequestResult => _lastOtpRequestResult;
  AppUserRole? get currentRole => _currentUser?.role;
  bool get isLoggedIn => _currentUser != null;

  String get currentHomeRoute {
    if (_currentUser == null) {
      return loginHomeRoute;
    }

    return _currentUser!.role == AppUserRole.farmer
        ? farmerHomeRoute
        : customerHomeRoute;
  }

  Future<void> restoreSession() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authService.restoreSession();
    } on AuthException catch (error) {
      _errorMessage = error.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authService.login(
        identifier: identifier,
        password: password,
      );
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<OtpRequestResult?> requestOtp({required String identifier}) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _lastOtpRequestResult = await _authService.requestOtp(
        identifier: identifier,
      );
      return _lastOtpRequestResult;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> loginWithOtp({
    required String identifier,
    required String otpValue,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authService.loginWithOtp(
        identifier: identifier,
        otpValue: otpValue,
      );
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(RegisterPayload payload) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authService.register(payload);
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authService.signInWithGoogle();
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithApple() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authService.signInWithApple();
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> continueAsGuest() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _currentUser = await _authService.continueAsGuest();
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordResetLink(String email) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _authService.sendPasswordResetLink(email);
      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void logout() {
    _authService.logout();
    _currentUser = null;
    _lastOtpRequestResult = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    _lastOtpRequestResult = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
