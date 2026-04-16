import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/customer_order.dart';
import 'customer_orders_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreCustomerOrdersService implements CustomerOrdersService {
  FirestoreCustomerOrdersService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _ordersRef(String uid) {
    return _firestore
      .collection(FirestoreSchema.customerOrders)
        .doc(uid)
      .collection(FirestoreSubcollections.orders);
  }

  @override
  Future<List<CustomerOrder>> fetchOrders() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _ordersRef(
      uid,
    ).orderBy(FirestoreFields.createdAt, descending: true).get();

    return snapshot.docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> data = doc.data();
          return CustomerOrder(
            orderId: FirestoreServiceUtils.asString(data['orderId']) ?? doc.id,
            dateLabel:
              FirestoreServiceUtils.asString(data['dateLabel']) ?? '',
            totalAmount:
                FirestoreServiceUtils.asDouble(data['totalAmount']) ?? 0,
            status: FirestoreServiceUtils.enumByName(
              CustomerOrderStatus.values,
              data['status'],
              fallback: CustomerOrderStatus.pending,
            ),
            isRecent: FirestoreServiceUtils.asBool(data['isRecent']) ?? false,
            itemName: FirestoreServiceUtils.asString(data['itemName']),
            quantityText: FirestoreServiceUtils.asString(data['quantityText']),
            location: FirestoreServiceUtils.asString(data['location']),
            imageUrl: FirestoreServiceUtils.asString(data['imageUrl']),
            itemsText: FirestoreServiceUtils.asString(data['itemsText']),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<void> reorder(String orderId) async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> byField = await _ordersRef(
      uid,
    ).where('orderId', isEqualTo: orderId).limit(1).get();

    if (byField.docs.isNotEmpty) {
      await byField.docs.first.reference.set(<String, dynamic>{
        'reorderRequestedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return;
    }

    final DocumentReference<Map<String, dynamic>> directRef = _ordersRef(
      uid,
    ).doc(orderId);
    final DocumentSnapshot<Map<String, dynamic>> directSnapshot =
        await directRef.get();
    if (!directSnapshot.exists) {
      throw StateError('Order not found.');
    }

    await directRef.set(<String, dynamic>{
      'reorderRequestedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
