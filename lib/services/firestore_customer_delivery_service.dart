import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/customer_delivery.dart';
import 'customer_delivery_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreCustomerDeliveryService implements CustomerDeliveryService {
  FirestoreCustomerDeliveryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _docRef(String uid) {
    return _firestore.collection(FirestoreSchema.customerDelivery).doc(uid);
  }

  @override
  Future<CustomerDeliveryTracking> fetchTracking() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentReference<Map<String, dynamic>> docRef = _docRef(uid);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await docRef.get();

    if (!snapshot.exists || snapshot.data() == null) {
      return const CustomerDeliveryTracking(
        orderCode: '',
        statusLabel: '',
        estimatedDeliveryLabel: '',
        selectedOption: DeliveryOption.deliveryService,
        timeline: <DeliveryTrackingEvent>[],
      );
    }

    return _fromMap(snapshot.data()!);
  }

  @override
  Stream<CustomerDeliveryTracking> watchTracking() {
    final String uid = FirestoreServiceUtils.currentUid;
    return _docRef(uid).snapshots().map((
      DocumentSnapshot<Map<String, dynamic>> snapshot,
    ) {
      if (!snapshot.exists || snapshot.data() == null) {
        return const CustomerDeliveryTracking(
          orderCode: '',
          statusLabel: '',
          estimatedDeliveryLabel: '',
          selectedOption: DeliveryOption.deliveryService,
          timeline: <DeliveryTrackingEvent>[],
        );
      }

      return _fromMap(snapshot.data()!);
    });
  }

  @override
  Future<CustomerDeliveryTracking> setDeliveryOption(
    DeliveryOption option,
  ) async {
    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentReference<Map<String, dynamic>> docRef = _docRef(uid);

    await docRef.set(<String, dynamic>{
      FirestoreFields.selectedOption: option.name,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return fetchTracking();
  }

  CustomerDeliveryTracking _fromMap(Map<String, dynamic> map) {
    final List<DeliveryTrackingEvent> timeline =
        (map[FirestoreFields.timeline] is List
                ? map[FirestoreFields.timeline] as List<dynamic>
                : <dynamic>[])
            .map((dynamic item) {
              final Map<String, dynamic> event = item is Map<String, dynamic>
                  ? item
                  : <String, dynamic>{};
              return DeliveryTrackingEvent(
                title: FirestoreServiceUtils.asString(event['title']) ?? '',
                subtitle:
                    FirestoreServiceUtils.asString(event['subtitle']) ?? '',
                state: FirestoreServiceUtils.enumByName(
                  DeliveryEventState.values,
                  event['state'],
                  fallback: DeliveryEventState.pending,
                ),
              );
            })
            .toList(growable: false);

    return CustomerDeliveryTracking(
      orderCode: FirestoreServiceUtils.asString(map['orderCode']) ?? '',
      statusLabel: FirestoreServiceUtils.asString(map['statusLabel']) ?? '',
      estimatedDeliveryLabel:
          FirestoreServiceUtils.asString(map['estimatedDeliveryLabel']) ?? '',
      selectedOption: FirestoreServiceUtils.enumByName(
        DeliveryOption.values,
        map[FirestoreFields.selectedOption],
        fallback: DeliveryOption.deliveryService,
      ),
      timeline: timeline,
      destinationAddress: FirestoreServiceUtils.asString(
        map['destinationAddress'],
      ),
      trackingLat: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.trackingLat],
      ),
      trackingLng: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.trackingLng],
      ),
      destinationLat: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.destinationLat],
      ),
      destinationLng: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.destinationLng],
      ),
      lastUpdatedEpochMs: map[FirestoreFields.updatedAt] is Timestamp
          ? (map[FirestoreFields.updatedAt] as Timestamp).millisecondsSinceEpoch
          : FirestoreServiceUtils.asInt(map['lastUpdatedEpochMs']),
    );
  }
}
