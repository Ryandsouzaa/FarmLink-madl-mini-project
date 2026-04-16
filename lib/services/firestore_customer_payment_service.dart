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

    final DocumentReference paymentRef = _firestore.collection(FirestoreSchema.customerPayments).doc();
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

    // Try creating an isolated order in farmer collection for the first line item mapping
    if (checkoutData.lines.isNotEmpty && checkoutData.lines.first.sellerId != null && checkoutData.lines.first.sellerId!.isNotEmpty) {
      final String sellerUid = checkoutData.lines.first.sellerId!;
      final DocumentReference farmerOrderRef = _firestore
          .collection(FirestoreSchema.farmerOrders)
          .doc(sellerUid)
          .collection(FirestoreSubcollections.orders)
          .doc(orderId);
          
      batch.set(farmerOrderRef, <String, dynamic>{
         'buyerName': resolvedCustomerName,
         'orderCode': '#${orderId.toUpperCase()}',
         'quantityKg': checkoutData.lines.first.quantity,
         'totalPrice': checkoutData.lines.first.quantity * checkoutData.lines.first.unitPrice,
         'orderedOn': FirestoreServiceUtils.dateLabelFrom(now),
         'status': 'pending',
         'deliveryAddress': resolvedLocation,
         'paymentMethod': method.name,
      });
      
      final DocumentReference farmerWalletRef = _firestore
          .collection(FirestoreSchema.farmerWallet)
          .doc(sellerUid);
      batch.set(farmerWalletRef, {
        'pendingAmount': FieldValue.increment(checkoutData.lines.first.quantity * checkoutData.lines.first.unitPrice),
      }, SetOptions(merge: true));
    }

    await batch.commit();

    await _clearCart(uid);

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
    for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in itemSnapshot.docs) {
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
