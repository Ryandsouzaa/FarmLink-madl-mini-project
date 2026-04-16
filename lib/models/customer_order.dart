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
}
