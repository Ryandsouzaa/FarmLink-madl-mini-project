import 'package:flutter/material.dart';

import '../models/farmer_wallet.dart';
import '../services/farmer_wallet_service.dart';

class FarmerWalletController extends ChangeNotifier {
  FarmerWalletController({required FarmerWalletService walletService})
    : _walletService = walletService;

  final FarmerWalletService _walletService;

  FarmerWalletSummary? _summary;
  List<FarmerWalletTransaction> _transactions = <FarmerWalletTransaction>[];
  bool _isLoading = false;
  bool _isWithdrawing = false;
  String? _errorMessage;

  FarmerWalletSummary? get summary => _summary;
  List<FarmerWalletTransaction> get transactions =>
      List<FarmerWalletTransaction>.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  bool get isWithdrawing => _isWithdrawing;
  String? get errorMessage => _errorMessage;

  Future<void> loadWallet() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final FarmerWalletSummary summary = await _walletService.fetchSummary();
      final List<FarmerWalletTransaction> transactions = await _walletService
          .fetchTransactions();
      _summary = summary;
      _transactions = transactions;
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> requestWithdrawal(double amount) async {
    _isWithdrawing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _walletService.requestWithdrawal(amount);
      final FarmerWalletSummary summary = await _walletService.fetchSummary();
      final List<FarmerWalletTransaction> transactions = await _walletService
          .fetchTransactions();
      _summary = summary;
      _transactions = transactions;
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isWithdrawing = false;
      notifyListeners();
    }
  }

  Future<void> debugAddFunds(double amount) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _walletService.debugAddFunds(amount);
      await loadWallet();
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
