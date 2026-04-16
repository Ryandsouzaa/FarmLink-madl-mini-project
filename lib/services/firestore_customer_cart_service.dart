import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/customer_cart.dart';
import 'customer_cart_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreCustomerCartService implements CustomerCartService {
  FirestoreCustomerCartService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _cartRef(String uid) {
    return _firestore.collection(FirestoreSchema.carts).doc(uid);
  }

  CollectionReference<Map<String, dynamic>> _itemsRef(String uid) {
    return _cartRef(uid).collection(FirestoreSubcollections.items);
  }

  @override
  Future<List<CustomerCartItem>> fetchItems() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _itemsRef(
      uid,
    ).get();

    return snapshot.docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> data = doc.data();
          return CustomerCartItem(
            id: FirestoreServiceUtils.asString(data['id']) ?? doc.id,
            name: FirestoreServiceUtils.asString(data['name']) ?? '',
            seller: FirestoreServiceUtils.asString(data['seller']) ?? '',
            location: FirestoreServiceUtils.asString(data['location']) ?? '',
            imageUrl: FirestoreServiceUtils.asString(data['imageUrl']) ?? '',
            unitPrice: FirestoreServiceUtils.asDouble(data['unitPrice']) ?? 0,
            quantity: FirestoreServiceUtils.asInt(data['quantity']) ?? 1,
            unitLabel: FirestoreServiceUtils.asString(data['unitLabel']) ?? '',
          );
        })
        .toList(growable: false);
  }

  @override
  Future<DeliveryMethod> fetchDeliveryMethod() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _cartRef(
      uid,
    ).get();

    return FirestoreServiceUtils.enumByName(
      DeliveryMethod.values,
      snapshot.data()?[FirestoreFields.deliveryMethod],
      fallback: DeliveryMethod.homeDelivery,
    );
  }

  @override
  Future<List<CustomerCartItem>> updateItemQuantity({
    required String itemId,
    required int quantity,
  }) async {
    if (quantity < 1) {
      throw StateError('Quantity must be at least 1.');
    }

    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentReference<Map<String, dynamic>> itemRef = _itemsRef(
      uid,
    ).doc(itemId);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await itemRef.get();

    if (!snapshot.exists) {
      throw StateError('Cart item not found.');
    }

    await itemRef.set(<String, dynamic>{
      'quantity': quantity,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return fetchItems();
  }

  @override
  Future<List<CustomerCartItem>> removeItem(String itemId) async {
    final String uid = FirestoreServiceUtils.currentUid;
    await _itemsRef(uid).doc(itemId).delete();
    return fetchItems();
  }

  @override
  Future<List<CustomerCartItem>> clearCart() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _itemsRef(
      uid,
    ).get();
    if (snapshot.docs.isEmpty) {
      return <CustomerCartItem>[];
    }

    final WriteBatch batch = _firestore.batch();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
        in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    return <CustomerCartItem>[];
  }

  @override
  Future<DeliveryMethod> setDeliveryMethod(DeliveryMethod method) async {
    final String uid = FirestoreServiceUtils.currentUid;
    await _cartRef(uid).set(<String, dynamic>{
      FirestoreFields.deliveryMethod: method.name,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return method;
  }
}
