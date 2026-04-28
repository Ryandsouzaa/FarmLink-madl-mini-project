import '../models/customer_order.dart';
import 'customer_orders_service.dart';

class MockCustomerOrdersService implements CustomerOrdersService {
  final List<CustomerOrder> _orders = <CustomerOrder>[];

  @override
  Future<List<CustomerOrder>> fetchOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<CustomerOrder>.unmodifiable(_orders);
  }

  @override
  Future<void> reorder(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final bool exists = _orders.any(
      (CustomerOrder order) => order.orderId == orderId,
    );
    if (!exists) {
      throw StateError('Order not found.');
    }
  }

  @override
  Future<void> submitRating({
    required String orderId,
    required int rating,
    required String reviewText,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final int index = _orders.indexWhere(
      (CustomerOrder order) => order.orderId == orderId,
    );
    if (index == -1) {
      throw StateError('Order not found.');
    }

    _orders[index] = _orders[index].copyWith(
      rating: rating,
      reviewText: reviewText,
    );
  }
}
