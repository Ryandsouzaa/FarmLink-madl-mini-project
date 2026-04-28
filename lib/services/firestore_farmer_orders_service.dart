import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/farmer_order.dart';
import '../models/customer_order.dart';
import 'farmer_orders_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreFarmerOrdersService implements FarmerOrdersService {
  FirestoreFarmerOrdersService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _ordersRef(String uid) {
    return _firestore
        .collection(FirestoreSchema.farmerOrders)
        .doc(uid)
        .collection(FirestoreSubcollections.orders);
  }

  CollectionReference<Map<String, dynamic>> _messagesRef(String uid) {
    return _firestore
        .collection(FirestoreSchema.farmerConversations)
        .doc(uid)
        .collection(FirestoreSubcollections.items);
  }

  @override
  Future<List<FarmerOrder>> fetchOrders() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await _ordersRef(
        uid,
      ).orderBy(FirestoreFields.createdAt, descending: true).get();
    } catch (_) {
      return <FarmerOrder>[];
    }

    return snapshot.docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> data = doc.data();
          return FarmerOrder(
            buyerName: FirestoreServiceUtils.asString(data['buyerName']) ?? '',
            orderCode:
                FirestoreServiceUtils.asString(data['orderCode']) ?? doc.id,
            quantityKg: FirestoreServiceUtils.asInt(data['quantityKg']) ?? 0,
            totalPrice: FirestoreServiceUtils.asDouble(data['totalPrice']) ?? 0,
            orderedOn: FirestoreServiceUtils.asString(data['orderedOn']) ?? '',
            status: FirestoreServiceUtils.enumByName(
              FarmerOrderStatus.values,
              data['status'],
              fallback: FarmerOrderStatus.pending,
            ),
            deliveredOn: FirestoreServiceUtils.asString(data['deliveredOn']),
            deliveryAddress: FirestoreServiceUtils.asString(
              data['deliveryAddress'],
            ),
            paymentMethod: FirestoreServiceUtils.asString(
              data['paymentMethod'],
            ),
            paymentRef: FirestoreServiceUtils.asString(data['paymentRef']),
            subtotalAmount: FirestoreServiceUtils.asDouble(
              data['subtotalAmount'],
            ),
            deliveryFee: FirestoreServiceUtils.asDouble(data['deliveryFee']),
            discount: FirestoreServiceUtils.asDouble(data['discount']),
            totalAmount: FirestoreServiceUtils.asDouble(data['totalAmount']),
            items: _parseOrderItems(data['items']),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<List<FarmerConversation>> fetchConversations() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await _messagesRef(uid).get();
    } catch (_) {
      return <FarmerConversation>[];
    }

    return snapshot.docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> data = doc.data();
          return FarmerConversation(
            name: FirestoreServiceUtils.asString(data['name']) ?? '',
            preview: FirestoreServiceUtils.asString(data['preview']) ?? '',
            time: FirestoreServiceUtils.asString(data['time']) ?? '',
            unreadCount: FirestoreServiceUtils.asInt(data['unreadCount']),
            avatarUrl: FirestoreServiceUtils.asString(data['avatarUrl']),
          );
        })
        .toList(growable: false);
  }

  @override
  Future<FarmerOrder> updateOrderStatus({
    required String orderCode,
    required FarmerOrderStatus status,
  }) async {
    final String uid = FirestoreServiceUtils.currentUid;

    final QuerySnapshot<Map<String, dynamic>> byCode = await _ordersRef(
      uid,
    ).where('orderCode', isEqualTo: orderCode).limit(1).get();

    DocumentReference<Map<String, dynamic>>? targetRef;
    Map<String, dynamic>? current;

    if (byCode.docs.isNotEmpty) {
      targetRef = byCode.docs.first.reference;
      current = byCode.docs.first.data();
    } else {
      final DocumentReference<Map<String, dynamic>> directRef = _ordersRef(
        uid,
      ).doc(orderCode);
      final DocumentSnapshot<Map<String, dynamic>> directSnapshot =
          await directRef.get();
      if (directSnapshot.exists && directSnapshot.data() != null) {
        targetRef = directRef;
        current = directSnapshot.data();
      }
    }

    if (targetRef == null || current == null) {
      throw StateError('Order not found');
    }

    await targetRef.set(<String, dynamic>{
      FirestoreFields.status: status.name,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final String customerUid =
        FirestoreServiceUtils.asString(current['customerUid']) ?? '';
    final String rawOrderCode =
        FirestoreServiceUtils.asString(current['orderCode']) ?? orderCode;
    // orderCode in current is like '#ORD_123...' and orderId is 'ord_123...'
    final String parsedOrderId = rawOrderCode.startsWith('#')
        ? rawOrderCode.substring(1).toLowerCase()
        : rawOrderCode;

    if (customerUid.isNotEmpty) {
      final String mappedCustomerStatus = _mapToCustomerStatus(status).name;
      final DocumentReference<Map<String, dynamic>> customerOrderRef =
          _firestore
              .collection(FirestoreSchema.customerOrders)
              .doc(customerUid)
              .collection(FirestoreSubcollections.orders)
              .doc(parsedOrderId);

      // we use merge: true so if multiple sub-orders exist,
      // the status of the latest updated farmer order dictates the customer order status.
      await customerOrderRef.set(<String, dynamic>{
        FirestoreFields.status: mappedCustomerStatus,
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      // Create a notification for the customer
      String notifTitle = '';
      String notifMessage = '';
      String notifType = '';
      if (status == FarmerOrderStatus.processing) {
        notifTitle = 'Order Accepted';
        notifMessage = 'Your order $rawOrderCode has been accepted and is now processing.';
        notifType = 'order_accepted';
      } else if (status == FarmerOrderStatus.rejected) {
        notifTitle = 'Order Rejected';
        notifMessage = 'Unfortunately, your order $rawOrderCode was rejected by the farmer.';
        notifType = 'order_rejected';
      }

      if (notifTitle.isNotEmpty) {
        final DocumentReference notificationRef = _firestore
            .collection('userNotifications')
            .doc(customerUid)
            .collection('items')
            .doc();

        await notificationRef.set({
          'title': notifTitle,
          'message': notifMessage,
          'type': notifType,
          'relatedId': rawOrderCode,
          'isRead': false,
          FirestoreFields.createdAt: FieldValue.serverTimestamp(),
        });
      }
    }

    return FarmerOrder(
      buyerName: FirestoreServiceUtils.asString(current['buyerName']) ?? '',
      orderCode:
          FirestoreServiceUtils.asString(current['orderCode']) ?? orderCode,
      quantityKg: FirestoreServiceUtils.asInt(current['quantityKg']) ?? 0,
      totalPrice: FirestoreServiceUtils.asDouble(current['totalPrice']) ?? 0,
      orderedOn: FirestoreServiceUtils.asString(current['orderedOn']) ?? '',
      status: status,
      deliveredOn: FirestoreServiceUtils.asString(current['deliveredOn']),
      deliveryAddress: FirestoreServiceUtils.asString(
        current['deliveryAddress'],
      ),
      paymentMethod: FirestoreServiceUtils.asString(current['paymentMethod']),
      paymentRef: FirestoreServiceUtils.asString(current['paymentRef']),
      subtotalAmount: FirestoreServiceUtils.asDouble(current['subtotalAmount']),
      deliveryFee: FirestoreServiceUtils.asDouble(current['deliveryFee']),
      discount: FirestoreServiceUtils.asDouble(current['discount']),
      totalAmount: FirestoreServiceUtils.asDouble(current['totalAmount']),
      items: _parseOrderItems(current['items']),
    );
  }

  List<FarmerOrderItemData> _parseOrderItems(dynamic raw) {
    if (raw is! List) {
      return const <FarmerOrderItemData>[];
    }

    return raw
        .map((dynamic item) {
          final Map<String, dynamic> map = item is Map<String, dynamic>
              ? item
              : <String, dynamic>{};
          return FarmerOrderItemData(
            name: FirestoreServiceUtils.asString(map['name']) ?? '',
            quantityText:
                FirestoreServiceUtils.asString(map['quantityText']) ?? '',
            amountText: FirestoreServiceUtils.asString(map['amountText']) ?? '',
            imageUrl: FirestoreServiceUtils.asString(map['imageUrl']) ?? '',
          );
        })
        .toList(growable: false);
  }

  CustomerOrderStatus _mapToCustomerStatus(FarmerOrderStatus status) {
    switch (status) {
      case FarmerOrderStatus.pending:
        return CustomerOrderStatus.pending;
      case FarmerOrderStatus.processing:
      case FarmerOrderStatus.shipped:
        return CustomerOrderStatus.shipping;
      case FarmerOrderStatus.rejected:
        return CustomerOrderStatus.cancelled;
    }
  }
}
