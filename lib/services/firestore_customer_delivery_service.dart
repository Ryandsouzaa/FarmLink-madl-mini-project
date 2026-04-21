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
    final snapshot = await _firestore
        .collection(FirestoreSchema.customerOrders)
        .doc(uid)
        .collection(FirestoreSubcollections.orders)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return _defaultTracking();
    }
    
    final doc = snapshot.docs.first;
    final data = doc.data();
    final orderId = FirestoreServiceUtils.asString(data['orderId']) ?? doc.id;
    final location = FirestoreServiceUtils.asString(data['location']) ?? data['address'] ?? '123 Market Street, City Center';
    final statusLabel = FirestoreServiceUtils.asString(data['status']) ?? 'On the way';
    final displayStatus = statusLabel == 'pending' ? 'Pending' : (statusLabel == 'delivered' ? 'Completed' : 'On the way');
    
    List<DeliveryTrackingEvent> dynamicTimeline = [];
    if (statusLabel == 'pending') {
      dynamicTimeline = const [
        DeliveryTrackingEvent(title: 'Order Placed', subtitle: 'Processing', state: DeliveryEventState.active),
        DeliveryTrackingEvent(title: 'Dispatched', subtitle: 'Pending', state: DeliveryEventState.pending),
        DeliveryTrackingEvent(title: 'Delivered', subtitle: 'Pending', state: DeliveryEventState.pending),
      ];
    } else if (statusLabel == 'delivered') {
      dynamicTimeline = const [
        DeliveryTrackingEvent(title: 'Order Placed', subtitle: 'Done', state: DeliveryEventState.done),
        DeliveryTrackingEvent(title: 'Dispatched', subtitle: 'Done', state: DeliveryEventState.done),
        DeliveryTrackingEvent(title: 'Delivered', subtitle: 'Done', state: DeliveryEventState.done),
      ];
    } else {
      dynamicTimeline = const [
        DeliveryTrackingEvent(title: 'Order Placed', subtitle: 'Done', state: DeliveryEventState.done),
        DeliveryTrackingEvent(title: 'Dispatched', subtitle: 'On the way', state: DeliveryEventState.active),
        DeliveryTrackingEvent(title: 'Delivered', subtitle: 'Pending', state: DeliveryEventState.pending),
      ];
    }

    return CustomerDeliveryTracking(
      orderCode: orderId.length > 8 ? orderId.substring(0, 8).toUpperCase() : orderId,
      statusLabel: displayStatus,
      estimatedDeliveryLabel: FirestoreServiceUtils.asString(data['dateLabel']) ?? 'Today, 2:00 PM',
      selectedOption: DeliveryOption.deliveryService,
      timeline: dynamicTimeline,
      destinationAddress: location,
      trackingLat: 19.0760,
      trackingLng: 72.8777,
      destinationLat: 19.0800,
      destinationLng: 72.8800,
    );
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
    
    // Listen to actual orders from the Firestore orders table
    return _firestore
        .collection(FirestoreSchema.customerOrders)
        .doc(uid)
        .collection(FirestoreSubcollections.orders)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return [_defaultTracking()];
      }
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final orderId = FirestoreServiceUtils.asString(data['orderId']) ?? doc.id;
        final location = FirestoreServiceUtils.asString(data['location']) ?? data['address'] ?? '123 Market Street, City Center';
        final statusLabel = FirestoreServiceUtils.asString(data['status']) ?? 'On the way';
        final displayStatus = statusLabel == 'pending' ? 'Pending' : (statusLabel == 'delivered' ? 'Completed' : 'On the way');
        
        List<DeliveryTrackingEvent> dynamicTimeline = [];
        if (statusLabel == 'pending') {
          dynamicTimeline = const [
            DeliveryTrackingEvent(title: 'Order Placed', subtitle: 'Processing', state: DeliveryEventState.active),
            DeliveryTrackingEvent(title: 'Dispatched', subtitle: 'Pending', state: DeliveryEventState.pending),
            DeliveryTrackingEvent(title: 'Delivered', subtitle: 'Pending', state: DeliveryEventState.pending),
          ];
        } else if (statusLabel == 'delivered') {
          dynamicTimeline = const [
            DeliveryTrackingEvent(title: 'Order Placed', subtitle: 'Done', state: DeliveryEventState.done),
            DeliveryTrackingEvent(title: 'Dispatched', subtitle: 'Done', state: DeliveryEventState.done),
            DeliveryTrackingEvent(title: 'Delivered', subtitle: 'Done', state: DeliveryEventState.done),
          ];
        } else {
          dynamicTimeline = const [
            DeliveryTrackingEvent(title: 'Order Placed', subtitle: 'Done', state: DeliveryEventState.done),
            DeliveryTrackingEvent(title: 'Dispatched', subtitle: 'On the way', state: DeliveryEventState.active),
            DeliveryTrackingEvent(title: 'Delivered', subtitle: 'Pending', state: DeliveryEventState.pending),
          ];
        }

        return CustomerDeliveryTracking(
          orderCode: orderId.length > 8 ? orderId.substring(0, 8).toUpperCase() : orderId,
          statusLabel: displayStatus,
          estimatedDeliveryLabel: FirestoreServiceUtils.asString(data['dateLabel']) ?? 'Today, 2:00 PM',
          selectedOption: DeliveryOption.deliveryService,
          timeline: dynamicTimeline,
          destinationAddress: location,
          trackingLat: 19.0760, // Placeholder mapping or real if exists in order
          trackingLng: 72.8777,
          destinationLat: 19.0800,
          destinationLng: 72.8800,
        );
      }).toList();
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
