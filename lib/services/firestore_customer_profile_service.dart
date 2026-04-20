import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/customer_profile.dart';
import 'customer_profile_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreCustomerProfileService implements CustomerProfileService {
  FirestoreCustomerProfileService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<CustomerProfileData> fetchProfile() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentSnapshot<Map<String, dynamic>> userDoc = await _firestore
        .collection(FirestoreSchema.users)
        .doc(uid)
        .get();
    final DocumentSnapshot<Map<String, dynamic>> profileDoc = await _firestore
        .collection(FirestoreSchema.customerProfiles)
        .doc(uid)
        .get();

    final Map<String, dynamic> userData = userDoc.data() ?? <String, dynamic>{};
    final Map<String, dynamic> profileData =
        profileDoc.data() ?? <String, dynamic>{};

    final List<CustomerProfileOrder> recentOrders = _recentOrdersFrom(
      profileData['recentOrders'],
    );
    final List<CustomerFavoriteShop> favoriteShops = _favoriteShopsFrom(
      profileData['favoriteShops'],
    );
    final List<CustomerReview> reviews = _reviewsFrom(profileData['reviews']);

    return CustomerProfileData(
      fullName:
          FirestoreServiceUtils.asString(userData['fullName']) ??
          FirestoreServiceUtils.asString(profileData['fullName']) ??
          '',
      badgeText: FirestoreServiceUtils.asString(profileData['badgeText']) ?? '',
      badges:
          (profileData['badges'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList(growable: false) ??
          const <String>[
            'Eco-Warrior',
            'Local Supporter',
          ], // Default badges injected
      phone:
          FirestoreServiceUtils.asString(userData['phone']) ??
          FirestoreServiceUtils.asString(profileData['phone']) ??
          '',
      email:
          FirestoreServiceUtils.asString(userData['email']) ??
          FirestoreServiceUtils.asString(profileData['email']) ??
          '',
      location:
          FirestoreServiceUtils.asString(userData['location']) ??
          FirestoreServiceUtils.asString(profileData['location']) ??
          '',
      avatarUrl: FirestoreServiceUtils.asString(profileData['avatarUrl']) ?? '',
      recentOrders: recentOrders,
      favoriteShops: favoriteShops,
      reviews: reviews,
    );
  }

  @override
  Future<void> updateProfile(CustomerProfileData profile) async {
    final String uid = FirestoreServiceUtils.currentUid;
    await _firestore.collection(FirestoreSchema.customerProfiles).doc(uid).set(
      <String, dynamic>{
        'fullName': profile.fullName,
        'phone': profile.phone,
        'email': profile.email,
        'location': profile.location,
        'avatarUrl': profile.avatarUrl,
        'badgeText': profile.badgeText,
      },
      SetOptions(merge: true),
    );
  }

  List<CustomerProfileOrder> _recentOrdersFrom(dynamic raw) {
    if (raw is! List) {
      return <CustomerProfileOrder>[];
    }

    return raw
        .map((dynamic item) {
          final Map<String, dynamic> map = item is Map<String, dynamic>
              ? item
              : <String, dynamic>{};
          return CustomerProfileOrder(
            id: FirestoreServiceUtils.asString(map['id']) ?? '',
            date: FirestoreServiceUtils.asString(map['date']) ?? '',
            title: FirestoreServiceUtils.asString(map['title']) ?? '',
            quantity: FirestoreServiceUtils.asString(map['quantity']) ?? '',
            status: FirestoreServiceUtils.enumByName(
              CustomerProfileOrderStatus.values,
              map['status'],
              fallback: CustomerProfileOrderStatus.pending,
            ),
            amount: FirestoreServiceUtils.asDouble(map['amount']) ?? 0,
          );
        })
        .toList(growable: false);
  }

  List<CustomerFavoriteShop> _favoriteShopsFrom(dynamic raw) {
    if (raw is! List) {
      return <CustomerFavoriteShop>[];
    }

    return raw
        .map((dynamic item) {
          final Map<String, dynamic> map = item is Map<String, dynamic>
              ? item
              : <String, dynamic>{};
          return CustomerFavoriteShop(
            name: FirestoreServiceUtils.asString(map['name']) ?? '',
            category: FirestoreServiceUtils.asString(map['category']) ?? '',
          );
        })
        .toList(growable: false);
  }

  List<CustomerReview> _reviewsFrom(dynamic raw) {
    if (raw is! List) {
      return <CustomerReview>[];
    }

    return raw
        .map((dynamic item) {
          final Map<String, dynamic> map = item is Map<String, dynamic>
              ? item
              : <String, dynamic>{};
          return CustomerReview(
            shop: FirestoreServiceUtils.asString(map['shop']) ?? '',
            review: FirestoreServiceUtils.asString(map['review']) ?? '',
            date: FirestoreServiceUtils.asString(map['date']) ?? '',
            rating: FirestoreServiceUtils.asDouble(map['rating']) ?? 0,
          );
        })
        .toList(growable: false);
  }
}
