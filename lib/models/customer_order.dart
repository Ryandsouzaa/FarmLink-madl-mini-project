enum CustomerOrderStatus { shipping, delivered, pending, cancelled }

extension CustomerOrderStatusX on CustomerOrderStatus {
  String get label {
    switch (this) {
      case CustomerOrderStatus.shipping:
        return 'Shipping';
      case CustomerOrderStatus.delivered:
        return 'Delivered';
      case CustomerOrderStatus.pending:
        return 'Pending';
      case CustomerOrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

enum CustomerOrdersFilter { allOrders, recent, delivered, pending }

extension CustomerOrdersFilterX on CustomerOrdersFilter {
  String get label {
    switch (this) {
      case CustomerOrdersFilter.allOrders:
        return 'All Orders';
      case CustomerOrdersFilter.recent:
        return 'Recent';
      case CustomerOrdersFilter.delivered:
        return 'Delivered';
      case CustomerOrdersFilter.pending:
        return 'Pending';
    }
  }
}

class CustomerOrder {
  const CustomerOrder({
    required this.orderId,
    required this.dateLabel,
    required this.totalAmount,
    required this.status,
    required this.isRecent,
    this.itemName,
    this.quantityText,
    this.location,
    this.imageUrl,
    this.itemsText,
    this.rating,
    this.reviewText,
  });

  final String orderId;
  final String dateLabel;
  final double totalAmount;
  final CustomerOrderStatus status;
  final bool isRecent;
  final String? itemName;
  final String? quantityText;
  final String? location;
  final String? imageUrl;
  final String? itemsText;
  final int? rating;
  final String? reviewText;

  CustomerOrder copyWith({
    String? orderId,
    String? dateLabel,
    double? totalAmount,
    CustomerOrderStatus? status,
    bool? isRecent,
    String? itemName,
    String? quantityText,
    String? location,
    String? imageUrl,
    String? itemsText,
    int? rating,
    String? reviewText,
  }) {
    return CustomerOrder(
      orderId: orderId ?? this.orderId,
      dateLabel: dateLabel ?? this.dateLabel,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      isRecent: isRecent ?? this.isRecent,
      itemName: itemName ?? this.itemName,
      quantityText: quantityText ?? this.quantityText,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      itemsText: itemsText ?? this.itemsText,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
    );
  }
}
