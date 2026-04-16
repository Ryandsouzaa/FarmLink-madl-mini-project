enum FarmerWalletTransactionType { paymentReceived, withdrawal, invoicePaid }

class FarmerWalletSummary {
  const FarmerWalletSummary({
    required this.totalEarnings,
    required this.pendingAmount,
  });

  final double totalEarnings;
  final double pendingAmount;

  FarmerWalletSummary copyWith({
    double? totalEarnings,
    double? pendingAmount,
  }) {
    return FarmerWalletSummary(
      totalEarnings: totalEarnings ?? this.totalEarnings,
      pendingAmount: pendingAmount ?? this.pendingAmount,
    );
  }
}

class FarmerWalletTransaction {
  const FarmerWalletTransaction({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.timeLabel,
  });

  final String id;
  final FarmerWalletTransactionType type;
  final String title;
  final String subtitle;
  final double amount;
  final String timeLabel;
}
