import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/customer_checkout.dart';
import '../models/customer_delivery.dart';
import '../models/customer_order.dart';
import 'customer_payment_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreCustomerPaymentService implements CustomerPaymentService {
  FirestoreCustomerPaymentService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<CustomerCheckoutData> fetchCheckout({
    required CustomerCheckoutData checkoutData,
  }) async {
    if (checkoutData.lines.isEmpty) {
      throw StateError('Cart is empty. Add items before payment.');
    }

    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentSnapshot<Map<String, dynamic>> userDoc = await _firestore
        .collection(FirestoreSchema.users)
        .doc(uid)
        .get();
    final Map<String, dynamic> userData = userDoc.data() ?? <String, dynamic>{};

    return checkoutData.copyWith(
      customerName:
          FirestoreServiceUtils.asString(userData['fullName']) ??
          checkoutData.customerName,
      customerLocation:
          FirestoreServiceUtils.asString(userData['location']) ??
          checkoutData.customerLocation,
    );
  }

  @override
  Future<void> submitPayment({
    required CustomerCheckoutData checkoutData,
    required PaymentMethodType method,
    required String? mobileNumber,
  }) async {
    if (method != PaymentMethodType.cashOnDelivery &&
        (mobileNumber ?? '').trim().isEmpty) {
      throw StateError('Mobile number is required for this payment method.');
    }

    if (checkoutData.total <= 0) {
      throw StateError('Nothing to pay. Cart total must be greater than zero.');
    }

    final String uid = FirestoreServiceUtils.currentUid;
    final DateTime now = DateTime.now();
    final String orderId = 'ord_${now.millisecondsSinceEpoch}';

    final DocumentSnapshot<Map<String, dynamic>> userDoc = await _firestore
        .collection(FirestoreSchema.users)
        .doc(uid)
        .get();
    final Map<String, dynamic> userData = userDoc.data() ?? <String, dynamic>{};
    final String resolvedCustomerName =
        FirestoreServiceUtils.asString(userData['fullName']) ??
        checkoutData.customerName;
    final String resolvedLocation =
        FirestoreServiceUtils.asString(userData['location']) ??
        checkoutData.customerLocation;

    final WriteBatch batch = _firestore.batch();

    final DocumentReference paymentRef = _firestore
        .collection(FirestoreSchema.customerPayments)
        .doc();
    batch.set(paymentRef, <String, dynamic>{
      FirestoreFields.uid: uid,
      'method': method.name,
      'mobileNumber': FirestoreServiceUtils.asString(mobileNumber),
      'checkoutData': _checkoutToMap(
        checkoutData,
        customerName: resolvedCustomerName,
        customerLocation: resolvedLocation,
      ),
      'status': 'paid',
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
    });

    final DocumentReference customerOrderRef = _firestore
        .collection(FirestoreSchema.customerOrders)
        .doc(uid)
        .collection(FirestoreSubcollections.orders)
        .doc(orderId);

    batch.set(customerOrderRef, <String, dynamic>{
      FirestoreFields.orderId: orderId,
      FirestoreFields.orderCode: '#${orderId.toUpperCase()}',
      'dateLabel': FirestoreServiceUtils.dateLabelFrom(now),
      FirestoreFields.status: CustomerOrderStatus.pending.name,
      'isRecent': true,
      'itemName': checkoutData.lines.isNotEmpty
          ? checkoutData.lines.first.itemName
          : null,
      'quantityText': checkoutData.lines.isNotEmpty
          ? '${checkoutData.lines.first.quantity} ${checkoutData.lines.first.unitLabel}'
          : null,
      'location': resolvedLocation,
      'deliveryAddress': resolvedLocation,
      'deliveredOn': '',
      'paymentMethod': method.name,
      'paymentRef': 'pay_${now.millisecondsSinceEpoch}',
      'deliveryFee': checkoutData.deliveryFee,
      'discount': 0,
      'subtotalAmount': checkoutData.subtotal,
      'totalAmount': checkoutData.total,
      'items': checkoutData.lines
          .map(
            (CustomerCheckoutLine line) => <String, dynamic>{
              'name': line.itemName,
              'quantityText': '${line.quantity} ${line.unitLabel}',
              'amountText':
                  'RS ${(line.quantity * line.unitPrice).toStringAsFixed(2)}',
              'imageUrl': '',
            },
          )
          .toList(growable: false),
      'itemsText': checkoutData.lines.length > 1
          ? '${checkoutData.lines.length} Items'
          : null,
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });

    final DocumentReference deliveryRef = _firestore
        .collection(FirestoreSchema.customerDelivery)
        .doc(uid);

    batch.set(deliveryRef, <String, dynamic>{
      FirestoreFields.orderCode: '#${orderId.toUpperCase()}',
      'statusLabel': 'Payment Confirmed',
      'estimatedDeliveryLabel': 'Awaiting assignment',
      FirestoreFields.selectedOption: 'deliveryService',
      'destinationAddress': resolvedLocation,
      FirestoreFields.timeline: <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'Payment confirmed',
          'subtitle': FirestoreServiceUtils.dateLabelFrom(now),
          'state': DeliveryEventState.done.name,
        },
        <String, dynamic>{
          'title': 'Preparing shipment',
          'subtitle': '',
          'state': DeliveryEventState.active.name,
        },
        <String, dynamic>{
          'title': 'Out for delivery',
          'subtitle': '',
          'state': DeliveryEventState.pending.name,
        },
      ],
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Fan-out orders and wallet updates to each farmer involved in the checkout
    final Map<String, List<CustomerCheckoutLine>> linesBySeller = {};
    for (final CustomerCheckoutLine line in checkoutData.lines) {
      if (line.sellerId != null && line.sellerId!.isNotEmpty) {
        linesBySeller.putIfAbsent(line.sellerId!, () => []).add(line);
      } else {
        // Warning: Product missing sellerId or ownerUid; defaulting to common unknown seller
        // This fixes items disappearing if a product didn't correctly save an ownerUid
        print('WARNING: Item ${line.itemName} missing sellerId! Adding to default pool.');
        linesBySeller.putIfAbsent('global_farmerPool', () => []).add(line);
      }
    }

    for (final MapEntry<String, List<CustomerCheckoutLine>> entry
        in linesBySeller.entries) {
      final String sellerUid = entry.key;
      final List<CustomerCheckoutLine> sellerLines = entry.value;

      double sellerTotal = 0.0;
      int sellerQuantity = 0;
      for (final CustomerCheckoutLine l in sellerLines) {
        sellerTotal += l.quantity * l.unitPrice;
        sellerQuantity += l.quantity.round();
      }

      final DocumentReference farmerOrderRef = _firestore
          .collection(FirestoreSchema.farmerOrders)
          .doc(sellerUid)
          .collection(FirestoreSubcollections.orders)
          .doc(orderId);

      batch.set(farmerOrderRef, <String, dynamic>{
        'buyerName': resolvedCustomerName,
        'customerUid': uid,
        'orderCode': '#${orderId.toUpperCase()}',
        'quantityKg': sellerQuantity,
        'totalPrice': sellerTotal,
        'orderedOn': FirestoreServiceUtils.dateLabelFrom(now),
        'status': 'pending',
        'paymentStatus': method == PaymentMethodType.cashOnDelivery
            ? 'pending'
            : 'paid',
        'deliveryAddress': resolvedLocation,
        'paymentMethod': method.name,
        'subtotalAmount': sellerTotal,
        'deliveryFee': checkoutData
            .deliveryFee, // or 0? They don't collect delivery fee maybe?
        'discount': 0,
        'totalAmount': sellerTotal + checkoutData.deliveryFee,
        'items': sellerLines
            .map(
              (CustomerCheckoutLine line) => <String, dynamic>{
                'name': line.itemName,
                'quantityText': '${line.quantity} ${line.unitLabel}',
                'amountText': '${line.quantity * line.unitPrice}',
                'imageUrl': '',
              },
            )
            .toList(growable: false),
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      });

      final DocumentReference farmerWalletRef = _firestore
          .collection(FirestoreSchema.farmerWallet)
          .doc(sellerUid);

      batch.set(farmerWalletRef, {
        'pendingClearance': FieldValue.increment(sellerTotal),
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final DocumentReference notificationRef = _firestore
          .collection('userNotifications')
          .doc(sellerUid)
          .collection('items')
          .doc();

      batch.set(notificationRef, {
        'title': 'New Order Received',
        'message': 'You have received a new order (${sellerQuantity}kg) from $resolvedCustomerName.',
        'type': 'order_placed',
        'relatedId': '#${orderId.toUpperCase()}',
        'isRead': false,
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();

    await _clearCart(uid);
  }

  Future<void> _clearCart(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> itemSnapshot = await _firestore
        .collection(FirestoreSchema.carts)
        .doc(uid)
        .collection(FirestoreSubcollections.items)
        .get();

    if (itemSnapshot.docs.isEmpty) {
      return;
    }

    final WriteBatch batch = _firestore.batch();
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
        in itemSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Map<String, dynamic> _checkoutToMap(
    CustomerCheckoutData data, {
    required String customerName,
    required String customerLocation,
  }) {
    return <String, dynamic>{
      'customerName': customerName,
      'customerLocation': customerLocation,
      'subtotal': data.subtotal,
      'deliveryFee': data.deliveryFee,
      'total': data.total,
      'lines': data.lines
          .map(
            (CustomerCheckoutLine line) => <String, dynamic>{
              'itemName': line.itemName,
              'quantity': line.quantity,
              'unitPrice': line.unitPrice,
              'unitLabel': line.unitLabel,
            },
          )
          .toList(growable: false),
    };
  }
}
