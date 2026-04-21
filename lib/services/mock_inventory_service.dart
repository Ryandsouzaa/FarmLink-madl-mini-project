import '../models/farmer_listing.dart';
import 'inventory_service.dart';

class MockInventoryService implements InventoryService {
  final List<FarmerListing> _listings = <FarmerListing>[];

  @override
  Future<List<FarmerListing>> fetchListings() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return List<FarmerListing>.unmodifiable(_listings);
  }

  @override
  Future<List<FarmerListing>> fetchGlobalMarketListings() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _listings.where((listing) => listing.isAvailable).take(10).toList(growable: false);
  }

  @override
  Future<FarmerListing> createListing(FarmerListing listing) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _listings.insert(0, listing);
    return listing;
  }

  @override
  Future<FarmerListing> updateListing(FarmerListing listing) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final int index = _listings.indexWhere(
      (FarmerListing item) => item.id == listing.id,
    );
    if (index == -1) {
      throw StateError('Listing not found');
    }

    _listings[index] = listing;
    return listing;
  }

  @override
  Future<FarmerListing> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final int index = _listings.indexWhere(
      (FarmerListing item) => item.id == id,
    );
    if (index == -1) {
      throw StateError('Listing not found');
    }

    final FarmerListing updated = _listings[index].copyWith(
      isAvailable: isAvailable,
    );
    _listings[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteListing(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final int index = _listings.indexWhere(
      (FarmerListing item) => item.id == id,
    );
    if (index == -1) {
      throw StateError('Listing not found');
    }

    _listings.removeAt(index);
  }
}
