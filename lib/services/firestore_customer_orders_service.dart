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
            dateLabel: FirestoreServiceUtils.asString(data['dateLabel']) ?? '',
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
            rating: data['rating'] as int?,
            reviewText: FirestoreServiceUtils.asString(data['reviewText']),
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

  @override
  Future<void> submitRating({
    required String orderId,
    required int rating,
    required String reviewText,
  }) async {
    final String uid = FirestoreServiceUtils.currentUid;
    
    // 1. Update customer's order
    final QuerySnapshot<Map<String, dynamic>> byField = await _ordersRef(uid)
        .where('orderId', isEqualTo: orderId)
        .limit(1)
        .get();

    DocumentReference<Map<String, dynamic>> targetRef;
    if (byField.docs.isNotEmpty) {
      targetRef = byField.docs.first.reference;
    } else {
      targetRef = _ordersRef(uid).doc(orderId);
    }

    await targetRef.set({
      'rating': rating,
      'reviewText': reviewText,
      'ratedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // 2. Propagate to farmer's order using a collectionGroup query
    // In our schema, farmer orders have 'orderCode' equal to '#$orderId' or '#ORD_$timestamp'
    // But earlier we saw farmer orders are saved with doc ID = orderId
    // So we can do a collectionGroup query on 'orders' where Document ID == orderId or orderCode == '#$orderId'
    // Since document ID querying across collectionGroup requires FieldPath.documentId(), we can just search by 'orderCode' == '#${orderId.toUpperCase()}'
    
    final QuerySnapshot<Map<String, dynamic>> farmerOrders = await _firestore
        .collectionGroup(FirestoreSubcollections.orders)
        .where('orderCode', isEqualTo: '#${orderId.toUpperCase()}')
        .limit(1) // Assuming 1-to-1 for simplicity, though could be multiple if multi-farmer
        .get();

    if (farmerOrders.docs.isNotEmpty) {
      // It's possible there are multiple sellers in one order, so we update all matching order sub-documents
      final WriteBatch batch = _firestore.batch();
      for (final doc in farmerOrders.docs) {
        // Only update if it belongs to farmerOrders, not customerOrders
        // We can check if the doc path contains 'farmerOrders'
        if (doc.reference.path.contains(FirestoreSchema.farmerOrders)) {
          batch.set(doc.reference, {
            'rating': rating,
            'reviewText': reviewText,
            'ratedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }
      }
      await batch.commit();
    }
  }
}
