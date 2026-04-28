import '../models/customer_order.dart';

abstract class CustomerOrdersService {
  Future<List<CustomerOrder>> fetchOrders();

  Future<void> reorder(String orderId);

  Future<void> submitRating({
    required String orderId,
    required int rating,
    required String reviewText,
  });
}
