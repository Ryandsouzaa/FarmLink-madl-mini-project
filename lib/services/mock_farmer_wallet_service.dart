import '../models/farmer_wallet.dart';
import 'farmer_wallet_service.dart';

class MockFarmerWalletService implements FarmerWalletService {
  FarmerWalletSummary _summary = const FarmerWalletSummary(
    totalEarnings: 12340,
    pendingAmount: 46000,
  );

  final List<FarmerWalletTransaction> _transactions = <FarmerWalletTransaction>[
    const FarmerWalletTransaction(
      id: 'txn-1',
      type: FarmerWalletTransactionType.paymentReceived,
      title: 'Payment Received',
      subtitle: 'From John Smith',
      amount: 350,
      timeLabel: 'Today, 2:30 PM',
    ),
    const FarmerWalletTransaction(
      id: 'txn-2',
      type: FarmerWalletTransactionType.withdrawal,
      title: 'Withdrawal',
      subtitle: 'To Bank Account',
      amount: 1200,
      timeLabel: 'Yesterday',
    ),
    const FarmerWalletTransaction(
      id: 'txn-3',
      type: FarmerWalletTransactionType.invoicePaid,
      title: 'Invoice Paid',
      subtitle: 'INV-2025-034',
      amount: 890,
      timeLabel: 'Mar 15, 2025',
    ),
  ];

  @override
  Future<FarmerWalletSummary> fetchSummary() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _summary;
  }

  @override
  Future<List<FarmerWalletTransaction>> fetchTransactions() async {
    await Future<void>.delayed(const Duration(milliseconds: 240));
    return List<FarmerWalletTransaction>.unmodifiable(_transactions);
  }

  @override
  Future<void> requestWithdrawal() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    if (_summary.pendingAmount <= 0) {
      throw StateError('No pending balance available for withdrawal.');
    }

    const double withdrawalAmount = 1200;
    _summary = _summary.copyWith(
      pendingAmount: (_summary.pendingAmount - withdrawalAmount).clamp(
        0,
        double.infinity,
      ),
    );

    _transactions.insert(
      0,
      FarmerWalletTransaction(
        id: 'txn-${DateTime.now().millisecondsSinceEpoch}',
        type: FarmerWalletTransactionType.withdrawal,
        title: 'Withdrawal',
        subtitle: 'To Bank Account',
        amount: withdrawalAmount,
        timeLabel: 'Now',
      ),
    );
  }
}
