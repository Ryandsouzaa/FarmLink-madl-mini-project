import '../models/customer_catalog.dart';

abstract class CustomerCatalogService {
  Future<List<CustomerCatalogCategory>> fetchCategories();

  Future<List<CustomerProduct>> fetchProducts();

  Future<void> addToCart(String productId);
}
