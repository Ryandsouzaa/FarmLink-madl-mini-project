import '../models/farmer_wallet.dart';

abstract class FarmerWalletService {
  Future<FarmerWalletSummary> fetchSummary();

  Future<List<FarmerWalletTransaction>> fetchTransactions();

  Future<void> requestWithdrawal(double amount);

  Future<void> debugAddFunds(double amount);
}
