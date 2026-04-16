import 'package:flutter/material.dart';

import '../models/farmer_profile.dart';
import '../services/farmer_profile_service.dart';

class FarmerProfileController extends ChangeNotifier {
  FarmerProfileController({required FarmerProfileService profileService})
    : _profileService = profileService;

  final FarmerProfileService _profileService;

  FarmerProfileData? _profile;
  bool _isLoading = true;
  String? _errorMessage;

  FarmerProfileData? get profile => _profile;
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

  String _mapError(Object error) {
    if (error is StateError) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
