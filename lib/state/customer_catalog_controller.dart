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
  final Set<String> _wishlistedIds = <String>{};

  String _searchQuery = '';

  bool _isLoading = false;
  String? _errorMessage;

  List<CustomerCatalogCategory> get categories =>
      List<CustomerCatalogCategory>.unmodifiable(_categories);
  List<CustomerProduct> get products =>
      List<CustomerProduct>.unmodifiable(_products);
  CustomerCatalogCategory get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<CustomerProduct> get filteredProducts {
    List<CustomerProduct> filtered = _products;

    if (_selectedCategory != CustomerCatalogCategory.allItems) {
      filtered = filtered
          .where((CustomerProduct item) => item.category == _selectedCategory)
          .toList(growable: false);
    }

    if (_searchQuery.isNotEmpty) {
      final String query = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (CustomerProduct item) => item.name.toLowerCase().contains(query),
          )
          .toList(growable: false);
    }

    return filtered;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistedIds.contains(productId);

  void toggleWishlist(String productId) {
    if (_wishlistedIds.contains(productId)) {
      _wishlistedIds.remove(productId);
    } else {
      _wishlistedIds.add(productId);
    }
    notifyListeners();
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
