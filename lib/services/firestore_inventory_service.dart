import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/farmer_listing.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';
import 'inventory_service.dart';

class FirestoreInventoryService implements InventoryService {
  FirestoreInventoryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreSchema.farmerListings);

  @override
  Future<List<FarmerListing>> fetchListings() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      // Note: Dropping orderBy to prevent breaking due to missing index
      snapshot = await _collection
          .where(FirestoreFields.ownerUid, isEqualTo: uid)
          .get();
    } catch (_) {
      return <FarmerListing>[];
    }

    return snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
      final Map<String, dynamic> data = doc.data();
      return _listingFromMap(<String, dynamic>{'id': doc.id, ...data});
    }).toList(); // growable must be true so we can insert into it
  }

  @override
  Future<List<FarmerListing>> fetchGlobalMarketListings() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      // Note: Ordering might require a composite index if combined with where.
      // Dropping orderBy here to ensure it works without manual index creation.
      snapshot = await _collection
          .where('isAvailable', isEqualTo: true)
          .limit(15)
          .get();
    } catch (_) {
      return <FarmerListing>[];
    }

    return snapshot.docs.map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
      final Map<String, dynamic> data = doc.data();
      return _listingFromMap(<String, dynamic>{'id': doc.id, ...data});
    }).toList(growable: false);
  }

  @override
  Future<FarmerListing> createListing(FarmerListing listing) async {
    final String uid = FirestoreServiceUtils.currentUid;
    final String id = listing.id.trim().isEmpty
        ? DateTime.now().microsecondsSinceEpoch.toString()
        : listing.id;

    await _collection.doc(id).set(<String, dynamic>{
      ..._listingToMap(listing.copyWith(id: id)),
      FirestoreFields.ownerUid: uid,
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });

    return listing.copyWith(id: id);
  }

  @override
  Future<FarmerListing> updateListing(FarmerListing listing) async {
    final DocumentReference<Map<String, dynamic>> docRef = _collection.doc(
      listing.id,
    );

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await docRef.get();
    if (!snapshot.exists) {
      throw StateError('Listing not found');
    }

    await docRef.set(<String, dynamic>{
      ..._listingToMap(listing),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return listing;
  }

  @override
  Future<FarmerListing> setAvailability({
    required String id,
    required bool isAvailable,
  }) async {
    final DocumentReference<Map<String, dynamic>> docRef = _collection.doc(id);

    final DocumentSnapshot<Map<String, dynamic>> snapshot = await docRef.get();
    if (!snapshot.exists || snapshot.data() == null) {
      throw StateError('Listing not found');
    }

    await docRef.set(<String, dynamic>{
      'isAvailable': isAvailable,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return _listingFromMap(<String, dynamic>{
      'id': id,
      ...snapshot.data()!,
      'isAvailable': isAvailable,
    });
  }

  @override
  Future<void> deleteListing(String id) async {
    await _collection.doc(id).delete();
  }

  Map<String, dynamic> _listingToMap(FarmerListing listing) {
    return <String, dynamic>{
      'cropName': listing.cropName,
      'category': listing.category.name,
      'description': listing.description,
      'location': listing.location,
      'quantityKg': listing.quantityKg,
      'pricePerKg': listing.pricePerKg,
      'imageUrl': listing.imageUrl,
      'isAvailable': listing.isAvailable,
    };
  }

  FarmerListing _listingFromMap(Map<String, dynamic> map) {
    final String id = FirestoreServiceUtils.asString(map['id']) ?? '';

    final String cropName =
        FirestoreServiceUtils.asString(map['cropName']) ?? '';

    final FarmerListingCategory category = FirestoreServiceUtils.enumByName(
      FarmerListingCategory.values,
      map['category'],
      fallback: inferCategoryFromName(cropName),
    );

    return FarmerListing(
      id: id,
      cropName: cropName,
      category: category,
      description: FirestoreServiceUtils.asString(map['description']) ?? '',
      location: FirestoreServiceUtils.asString(map['location']) ?? '',
      quantityKg: FirestoreServiceUtils.asInt(map['quantityKg']) ?? 0,
      pricePerKg: FirestoreServiceUtils.asDouble(map['pricePerKg']) ?? 0,
      imageUrl: FirestoreServiceUtils.asString(map['imageUrl']) ?? '',
      isAvailable: FirestoreServiceUtils.asBool(map['isAvailable']) ?? false,
    );
  }
}
