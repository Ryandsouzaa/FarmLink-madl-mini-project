enum PaymentMethodType { mobileWallet, bankTransfer, cashOnDelivery }

class CustomerCheckoutLine {
  const CustomerCheckoutLine({
    required this.itemName,
    required this.quantity,
    required this.unitPrice,
    required this.unitLabel,
    this.sellerId,
  });

  final String itemName;
  final int quantity;
  final double unitPrice;
  final String unitLabel;
  final String? sellerId;

  double get amount => quantity * unitPrice;
}

class CustomerCheckoutData {
  const CustomerCheckoutData({
    required this.customerName,
    required this.customerLocation,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
  });

  final String customerName;
  final String customerLocation;
  final List<CustomerCheckoutLine> lines;
  final double subtotal;
  final double deliveryFee;
  final double total;

  CustomerCheckoutData copyWith({
    String? customerName,
    String? customerLocation,
    List<CustomerCheckoutLine>? lines,
    double? subtotal,
    double? deliveryFee,
    double? total,
  }) {
    return CustomerCheckoutData(
      customerName: customerName ?? this.customerName,
      customerLocation: customerLocation ?? this.customerLocation,
      lines: lines ?? this.lines,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
    );
  }
}
