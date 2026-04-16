import 'package:flutter/material.dart';

import '../models/customer_checkout.dart';
import '../services/customer_payment_service.dart';

class CustomerPaymentController extends ChangeNotifier {
  CustomerPaymentController({required CustomerPaymentService paymentService})
    : _paymentService = paymentService;

  final CustomerPaymentService _paymentService;

  CustomerCheckoutData? _checkoutData;
  PaymentMethodType _selectedMethod = PaymentMethodType.mobileWallet;
  bool _acceptedTerms = false;
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  CustomerCheckoutData? get checkoutData => _checkoutData;
  PaymentMethodType get selectedMethod => _selectedMethod;
  bool get acceptedTerms => _acceptedTerms;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> loadCheckout(CustomerCheckoutData checkoutData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _checkoutData = await _paymentService.fetchCheckout(
        checkoutData: checkoutData,
      );
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectMethod(PaymentMethodType method) {
    _selectedMethod = method;
    notifyListeners();
  }

  void setAcceptedTerms(bool value) {
    _acceptedTerms = value;
    notifyListeners();
  }

  Future<bool> submitPayment({required String? mobileNumber}) async {
    if (_checkoutData == null) {
      _errorMessage = 'Checkout details are missing.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _paymentService.submitPayment(
        checkoutData: _checkoutData!,
        method: _selectedMethod,
        mobileNumber: mobileNumber,
      );
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isSubmitting = false;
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
