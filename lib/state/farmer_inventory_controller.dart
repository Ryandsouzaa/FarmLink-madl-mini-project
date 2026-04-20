import 'package:flutter/material.dart';

import '../models/farmer_listing.dart';
import '../services/inventory_service.dart';

class FarmerInventoryController extends ChangeNotifier {
  FarmerInventoryController({required InventoryService inventoryService})
    : _inventoryService = inventoryService;

  final InventoryService _inventoryService;

  List<FarmerListing> _allListings = <FarmerListing>[];
  FarmerListingCategory? _selectedCategory;
  bool _isLoading = false;
  String? _errorMessage;

  List<FarmerListing> get allListings =>
      List<FarmerListing>.unmodifiable(_allListings);
  FarmerListingCategory? get selectedCategory => _selectedCategory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<FarmerListing> get filteredListings {
    if (_selectedCategory == null) {
      return allListings;
    }

    return _allListings
        .where((FarmerListing item) => item.category == _selectedCategory)
        .toList(growable: false);
  }

  Future<void> loadListings() async {
    _setLoading(true);
    _errorMessage = null;

    try {
      _allListings = await _inventoryService.fetchListings();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _setLoading(false);
    }
  }

  void setCategory(FarmerListingCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<bool> addListing(FarmerListing listing) async {
    _errorMessage = null;

    try {
      final FarmerListing created = await _inventoryService.createListing(
        listing,
      );
      _allListings.insert(0, created);
      _selectedCategory = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateListing(FarmerListing listing) async {
    _errorMessage = null;

    try {
      final FarmerListing updated = await _inventoryService.updateListing(
        listing,
      );
      final int index = _allListings.indexWhere(
        (FarmerListing item) => item.id == listing.id,
      );
      if (index == -1) {
        _errorMessage = 'Listing not found';
        notifyListeners();
        return false;
      }

      _allListings[index] = updated;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> setAvailability(FarmerListing listing, bool value) async {
    _errorMessage = null;

    try {
      final FarmerListing updated = await _inventoryService.setAvailability(
        id: listing.id,
        isAvailable: value,
      );

      final int index = _allListings.indexWhere(
        (FarmerListing item) => item.id == listing.id,
      );
      if (index == -1) {
        _errorMessage = 'Listing not found';
        notifyListeners();
        return false;
      }

      _allListings[index] = updated;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteListing(FarmerListing listing) async {
    _errorMessage = null;

    try {
      await _inventoryService.deleteListing(listing.id);
      _allListings.removeWhere((FarmerListing item) => item.id == listing.id);
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapError(Object error) {
    if (error is StateError) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
