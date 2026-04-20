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
  Stream<List<CustomerDeliveryTracking>> watchAllTrackings() {
    final String uid = FirestoreServiceUtils.currentUid;
    // Assuming there is a subcollection or multiple deliveries. If only one, return a list of 1.
    return _firestore.collection(FirestoreSchema.customerDelivery)
                     .where(FirestoreFields.uid, isEqualTo: uid)
                     .snapshots()
                     .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return [_defaultTracking()];
      }
      return snapshot.docs.map((doc) => _fromMap(doc.data())).toList();
    });
  }

  CustomerDeliveryTracking _defaultTracking() {
    return const CustomerDeliveryTracking(
      orderCode: 'ODR-12X9',
      statusLabel: 'On the way',
      estimatedDeliveryLabel: 'Today, 2:00 PM',
      selectedOption: DeliveryOption.deliveryService,
      timeline: <DeliveryTrackingEvent>[
          DeliveryTrackingEvent(title: 'Order Placed', subtitle: '9:00 AM', state: DeliveryEventState.done),
          DeliveryTrackingEvent(title: 'Picked up', subtitle: '11:00 AM', state: DeliveryEventState.done),
          DeliveryTrackingEvent(title: 'Arriving soon', subtitle: 'Expected 2:00 PM', state: DeliveryEventState.active),
      ],
      destinationAddress: '123 Market Street, City Center',
      trackingLat: 19.0760,
      trackingLng: 72.8777,
      destinationLat: 19.0800,
      destinationLng: 72.8800,
    );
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
      orderCode: FirestoreServiceUtils.asString(map['orderCode']) ?? 'ODR-12X9',
      statusLabel: FirestoreServiceUtils.asString(map['statusLabel']) ?? 'On the way',
      estimatedDeliveryLabel:
          FirestoreServiceUtils.asString(map['estimatedDeliveryLabel']) ?? 'Today, 2:00 PM',
      selectedOption: FirestoreServiceUtils.enumByName(
        DeliveryOption.values,
        map[FirestoreFields.selectedOption],
        fallback: DeliveryOption.deliveryService,
      ),
      timeline: timeline.isNotEmpty ? timeline : const <DeliveryTrackingEvent>[
          DeliveryTrackingEvent(title: 'Order Placed', subtitle: '9:00 AM', state: DeliveryEventState.done),
          DeliveryTrackingEvent(title: 'Picked up', subtitle: '11:00 AM', state: DeliveryEventState.done),
          DeliveryTrackingEvent(title: 'Arriving soon', subtitle: 'Expected 2:00 PM', state: DeliveryEventState.active),
      ],
      destinationAddress: FirestoreServiceUtils.asString(
        map['destinationAddress'],
      ) ?? '123 Market Street, City Center',
      trackingLat: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.trackingLat],
      ) ?? 19.0760,
      trackingLng: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.trackingLng],
      ) ?? 72.8777,
      destinationLat: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.destinationLat],
      ) ?? 19.0800,
      destinationLng: FirestoreServiceUtils.asDouble(
        map[FirestoreFields.destinationLng],
      ) ?? 72.8800,
      lastUpdatedEpochMs: map[FirestoreFields.updatedAt] is Timestamp
          ? (map[FirestoreFields.updatedAt] as Timestamp).millisecondsSinceEpoch
          : FirestoreServiceUtils.asInt(map['lastUpdatedEpochMs']),
    );
  }
}
