import 'package:flutter/material.dart';

import '../models/farmer_support.dart';
import '../services/farmer_support_service.dart';

class FarmerSupportController extends ChangeNotifier {
  FarmerSupportController({required FarmerSupportService supportService})
    : _supportService = supportService;

  final FarmerSupportService _supportService;

  FarmerSupportData? _supportData;
  bool _isLoading = false;
  String? _errorMessage;
  final Set<String> _actionKeysInFlight = <String>{};

  FarmerSupportData? get supportData => _supportData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isActionInFlight(String key) {
    return _actionKeysInFlight.contains(key);
  }

  Future<void> loadSupportData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _supportData = await _supportService.fetchSupportData();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> runHelpOption(FarmerHelpOptionType type) async {
    final String key = 'help:${type.name}';
    _actionKeysInFlight.add(key);
    _errorMessage = null;
    notifyListeners();

    try {
      return await _supportService.triggerHelpOption(type);
    } catch (error) {
      _errorMessage = _mapError(error);
      return null;
    } finally {
      _actionKeysInFlight.remove(key);
      notifyListeners();
    }
  }

  Future<String?> runQuickAction(FarmerQuickActionType type) async {
    final String key = 'quick:${type.name}';
    _actionKeysInFlight.add(key);
    _errorMessage = null;
    notifyListeners();

    try {
      return await _supportService.triggerQuickAction(type);
    } catch (error) {
      _errorMessage = _mapError(error);
      return null;
    } finally {
      _actionKeysInFlight.remove(key);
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
