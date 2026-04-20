import 'package:flutter/material.dart';

import '../models/customer_profile.dart';
import '../services/customer_profile_service.dart';

class CustomerProfileController extends ChangeNotifier {
  CustomerProfileController({required CustomerProfileService profileService})
    : _profileService = profileService;

  final CustomerProfileService _profileService;

  CustomerProfileData? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  CustomerProfileData? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _profileService.fetchProfile();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> updateProfile(CustomerProfileData updatedProfile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _profileService.updateProfile(updatedProfile);
      _profile = updatedProfile;
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _mapError(Object error) {
    if (error is StateError) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
