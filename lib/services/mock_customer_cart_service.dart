import '../models/customer_cart.dart';
import 'customer_cart_service.dart';

class MockCustomerCartService implements CustomerCartService {
  final List<CustomerCartItem> _items = <CustomerCartItem>[];

  DeliveryMethod _deliveryMethod = DeliveryMethod.homeDelivery;

  @override
  Future<List<CustomerCartItem>> fetchItems() async {
    await Future<void>.delayed(const Duration(milliseconds: 230));
    return List<CustomerCartItem>.unmodifiable(_items);
  }

  @override
  Future<DeliveryMethod> fetchDeliveryMethod() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return _deliveryMethod;
  }

  @override
  Future<List<CustomerCartItem>> updateItemQuantity({
    required String itemId,
    required int quantity,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));

    final int index = _items.indexWhere(
      (CustomerCartItem item) => item.id == itemId,
    );
    if (index == -1) {
      throw StateError('Cart item not found.');
    }
    if (quantity < 1) {
      throw StateError('Quantity must be at least 1.');
    }

    _items[index] = _items[index].copyWith(quantity: quantity);
    return List<CustomerCartItem>.unmodifiable(_items);
  }

  @override
  Future<List<CustomerCartItem>> removeItem(String itemId) async {
    await Future<void>.delayed(const Duration(milliseconds: 160));

    _items.removeWhere((CustomerCartItem item) => item.id == itemId);
    return List<CustomerCartItem>.unmodifiable(_items);
  }

  @override
  Future<List<CustomerCartItem>> clearCart() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));

    _items.clear();
    return List<CustomerCartItem>.unmodifiable(_items);
  }

  @override
  Future<DeliveryMethod> setDeliveryMethod(DeliveryMethod method) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));

    _deliveryMethod = method;
    return _deliveryMethod;
  }
}
