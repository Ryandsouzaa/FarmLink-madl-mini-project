import 'dart:async';

import 'package:flutter/material.dart';

import '../models/customer_delivery.dart';
import '../services/customer_delivery_service.dart';

class CustomerDeliveryController extends ChangeNotifier {
  CustomerDeliveryController({required CustomerDeliveryService deliveryService})
    : _deliveryService = deliveryService;

  final CustomerDeliveryService _deliveryService;
  StreamSubscription<CustomerDeliveryTracking>? _trackingSubscription;

  CustomerDeliveryTracking? _tracking;
  bool _isLoading = false;
  bool _isUpdatingOption = false;
  String? _errorMessage;

  CustomerDeliveryTracking? get tracking => _tracking;
  bool get isLoading => _isLoading;
  bool get isUpdatingOption => _isUpdatingOption;
  String? get errorMessage => _errorMessage;

  Future<void> loadTracking() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tracking = await _deliveryService.fetchTracking();
      await _trackingSubscription?.cancel();
      _trackingSubscription = _deliveryService.watchTracking().listen(
        (CustomerDeliveryTracking tracking) {
          _tracking = tracking;
          notifyListeners();
        },
        onError: (Object error) {
          _errorMessage = _mapError(error);
          notifyListeners();
        },
      );
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> setDeliveryOption(DeliveryOption option) async {
    _isUpdatingOption = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tracking = await _deliveryService.setDeliveryOption(option);
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isUpdatingOption = false;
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

  @override
  void dispose() {
    _trackingSubscription?.cancel();
    super.dispose();
  }
}
