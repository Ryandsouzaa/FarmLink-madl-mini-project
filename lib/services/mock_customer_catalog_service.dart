import '../models/customer_catalog.dart';
import 'customer_catalog_service.dart';

class MockCustomerCatalogService implements CustomerCatalogService {
  static const List<CustomerProduct> _products = <CustomerProduct>[];

  @override
  Future<List<CustomerCatalogCategory>> fetchCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return List<CustomerCatalogCategory>.unmodifiable(
      CustomerCatalogCategory.values,
    );
  }

  @override
  Future<List<CustomerProduct>> fetchProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return List<CustomerProduct>.unmodifiable(_products);
  }

  @override
  Future<void> addToCart(String productId) async {
    await Future<void>.delayed(const Duration(milliseconds: 140));

    final bool exists = _products.any(
      (CustomerProduct item) => item.id == productId,
    );
    if (!exists) {
      throw StateError('Product not found.');
    }
  }
}
