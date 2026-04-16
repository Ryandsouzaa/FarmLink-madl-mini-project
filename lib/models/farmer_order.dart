enum FarmerOrderStatus { pending, processing, shipped, rejected }

class FarmerOrderItemData {
  const FarmerOrderItemData({
    required this.name,
    required this.quantityText,
    required this.amountText,
    required this.imageUrl,
  });

  final String name;
  final String quantityText;
  final String amountText;
  final String imageUrl;
}

class FarmerOrder {
  const FarmerOrder({
    required this.buyerName,
    required this.orderCode,
    required this.quantityKg,
    required this.totalPrice,
    required this.orderedOn,
    required this.status,
    this.deliveredOn,
    this.deliveryAddress,
    this.paymentMethod,
    this.paymentRef,
    this.subtotalAmount,
    this.deliveryFee,
    this.discount,
    this.totalAmount,
    this.items = const <FarmerOrderItemData>[],
  });

  final String buyerName;
  final String orderCode;
  final int quantityKg;
  final double totalPrice;
  final String orderedOn;
  final FarmerOrderStatus status;
  final String? deliveredOn;
  final String? deliveryAddress;
  final String? paymentMethod;
  final String? paymentRef;
  final double? subtotalAmount;
  final double? deliveryFee;
  final double? discount;
  final double? totalAmount;
  final List<FarmerOrderItemData> items;

  FarmerOrder copyWith({
    String? buyerName,
    String? orderCode,
    int? quantityKg,
    double? totalPrice,
    String? orderedOn,
    FarmerOrderStatus? status,
    String? deliveredOn,
    String? deliveryAddress,
    String? paymentMethod,
    String? paymentRef,
    double? subtotalAmount,
    double? deliveryFee,
    double? discount,
    double? totalAmount,
    List<FarmerOrderItemData>? items,
  }) {
    return FarmerOrder(
      buyerName: buyerName ?? this.buyerName,
      orderCode: orderCode ?? this.orderCode,
      quantityKg: quantityKg ?? this.quantityKg,
      totalPrice: totalPrice ?? this.totalPrice,
      orderedOn: orderedOn ?? this.orderedOn,
      status: status ?? this.status,
      deliveredOn: deliveredOn ?? this.deliveredOn,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentRef: paymentRef ?? this.paymentRef,
      subtotalAmount: subtotalAmount ?? this.subtotalAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discount: discount ?? this.discount,
      totalAmount: totalAmount ?? this.totalAmount,
      items: items ?? this.items,
    );
  }
}

class FarmerConversation {
  const FarmerConversation({
    required this.name,
    required this.preview,
    required this.time,
    this.unreadCount,
    this.avatarUrl,
  });

  final String name;
  final String preview;
  final String time;
  final int? unreadCount;
  final String? avatarUrl;
}
