import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/farmer_profile.dart';
import 'farmer_profile_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreFarmerProfileService implements FarmerProfileService {
  FirestoreFarmerProfileService({
    required this.fallbackUserName,
    required this.fallbackFarmName,
    required this.fallbackLocation,
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  final String fallbackUserName;
  final String fallbackFarmName;
  final String fallbackLocation;

  @override
  Future<FarmerProfileData> fetchProfile() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentReference<Map<String, dynamic>> profileRef = _firestore
        .collection(FirestoreSchema.farmerProfiles)
        .doc(uid);

    DocumentSnapshot<Map<String, dynamic>>? userDoc;
    DocumentSnapshot<Map<String, dynamic>>? profileDoc;

    try {
      userDoc = await _firestore
          .collection(FirestoreSchema.users)
          .doc(uid)
          .get();
      profileDoc = await profileRef.get();
    } catch (_) {}

    final Map<String, dynamic> userData =
        userDoc?.data() ?? <String, dynamic>{};
    final Map<String, dynamic> profileData =
        profileDoc?.data() ?? <String, dynamic>{};

    final String fullName =
        FirestoreServiceUtils.asString(userData['fullName']) ??
        fallbackUserName;
    final String farmName =
        FirestoreServiceUtils.asString(userData['farmName']) ??
        FirestoreServiceUtils.asString(profileData['farmName']) ??
        fallbackFarmName;
    final String location =
        FirestoreServiceUtils.asString(userData['location']) ??
        fallbackLocation;
    final String avatarUrl =
        FirestoreServiceUtils.asString(profileData['avatarUrl']) ?? '';
    final String description =
        FirestoreServiceUtils.asString(profileData['description']) ?? '';

    final List<dynamic> rawBadges = profileData['badges'] is List
        ? profileData['badges'] as List<dynamic>
        : <dynamic>[];

    final List<String> badges = rawBadges.isEmpty
        ? const <String>[
            'Top Seller',
            '100% Organic Verified',
            '100 Orders Fulfilled',
          ]
        : rawBadges
              .map((dynamic item) => FirestoreServiceUtils.asString(item))
              .whereType<String>()
              .toList(growable: false);

    if (profileDoc == null || !profileDoc.exists) {
      try {
        await profileRef.set(<String, dynamic>{
          'farmName': farmName,
          'avatarUrl': avatarUrl,
          'description': description,
          'badges': badges,
          FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }

    return FarmerProfileData(
      fullName: fullName,
      farmName: farmName,
      location: location,
      avatarUrl: avatarUrl,
      description: description,
      badges: badges,
    );
  }
}
