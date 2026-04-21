import '../models/farmer_listing.dart';

abstract class InventoryService {
  Future<List<FarmerListing>> fetchListings();

  Future<List<FarmerListing>> fetchGlobalMarketListings();

  Future<FarmerListing> createListing(FarmerListing listing);

  Future<FarmerListing> updateListing(FarmerListing listing);

  Future<FarmerListing> setAvailability({
    required String id,
    required bool isAvailable,
  });

  Future<void> deleteListing(String id);
}
