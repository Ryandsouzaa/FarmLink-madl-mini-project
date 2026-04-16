import 'package:flutter/material.dart';

import '../models/customer_catalog.dart';
import '../services/customer_catalog_service.dart';

class CustomerCatalogController extends ChangeNotifier {
  CustomerCatalogController({required CustomerCatalogService catalogService})
    : _catalogService = catalogService;

  final CustomerCatalogService _catalogService;

  List<CustomerCatalogCategory> _categories = <CustomerCatalogCategory>[];
  List<CustomerProduct> _products = <CustomerProduct>[];
  CustomerCatalogCategory _selectedCategory = CustomerCatalogCategory.allItems;
  final Set<String> _addingProductIds = <String>{};

  bool _isLoading = false;
  String? _errorMessage;

  List<CustomerCatalogCategory> get categories =>
      List<CustomerCatalogCategory>.unmodifiable(_categories);
  List<CustomerProduct> get products =>
      List<CustomerProduct>.unmodifiable(_products);
  CustomerCatalogCategory get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<CustomerProduct> get filteredProducts {
    if (_selectedCategory == CustomerCatalogCategory.allItems) {
      return products;
    }

    return _products
        .where((CustomerProduct item) => item.category == _selectedCategory)
        .toList(growable: false);
  }

  bool isAddingToCart(String productId) {
    return _addingProductIds.contains(productId);
  }

  Future<void> loadCatalog() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _categories = await _catalogService.fetchCategories();
      _products = await _catalogService.fetchProducts();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(CustomerCatalogCategory category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<bool> addToCart(CustomerProduct product) async {
    _errorMessage = null;
    _addingProductIds.add(product.id);
    notifyListeners();

    try {
      await _catalogService.addToCart(product.id);
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _addingProductIds.remove(product.id);
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _mapError(Object error) {
    if (error is StateError) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
