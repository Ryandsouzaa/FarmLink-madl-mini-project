import '../models/customer_cart.dart';

abstract class CustomerCartService {
  Future<List<CustomerCartItem>> fetchItems();

  Future<DeliveryMethod> fetchDeliveryMethod();

  Future<List<CustomerCartItem>> updateItemQuantity({
    required String itemId,
    required int quantity,
  });

  Future<List<CustomerCartItem>> removeItem(String itemId);

  Future<List<CustomerCartItem>> clearCart();

  Future<DeliveryMethod> setDeliveryMethod(DeliveryMethod method);
}
