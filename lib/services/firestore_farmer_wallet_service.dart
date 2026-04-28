import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/farmer_wallet.dart';
import 'farmer_wallet_service.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';

class FirestoreFarmerWalletService implements FarmerWalletService {
  FirestoreFarmerWalletService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _summaryRef(String uid) {
    return _firestore.collection(FirestoreSchema.farmerWallet).doc(uid);
  }

  CollectionReference<Map<String, dynamic>> _transactionsRef(String uid) {
    return _summaryRef(uid).collection(FirestoreSubcollections.transactions);
  }

  @override
  Future<FarmerWalletSummary> fetchSummary() async {
    final String uid = FirestoreServiceUtils.currentUid;
    
    double earnings = 0.0;
    double pending = 0.0;

    try {
      final QuerySnapshot<Map<String, dynamic>> ordersSnapshot = await _firestore
          .collection(FirestoreSchema.farmerOrders)
          .doc(uid)
          .collection(FirestoreSubcollections.orders)
          .get();

      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in ordersSnapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        final String statusStr = (FirestoreServiceUtils.asString(data['status']) ?? 'pending').toLowerCase();
        
        double amount = FirestoreServiceUtils.asDouble(data['totalPrice']) ?? 0;
        if (amount == 0) {
          final double subtotal = FirestoreServiceUtils.asDouble(data['subtotalAmount']) ?? 0;
          final double delivery = FirestoreServiceUtils.asDouble(data['deliveryFee']) ?? 0;
          final double discount = FirestoreServiceUtils.asDouble(data['discount']) ?? 0;
          amount = FirestoreServiceUtils.asDouble(data['totalAmount']) ?? (subtotal + delivery - discount);
        }

        if (statusStr == 'shipped' || statusStr == 'delivered') {
          earnings += amount;
        } else if (statusStr == 'pending' || statusStr == 'processing') {
          pending += amount;
        }
      }
    } catch (_) {}

    try {
      final QuerySnapshot<Map<String, dynamic>> txSnapshot = await _transactionsRef(uid).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in txSnapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        final String type = FirestoreServiceUtils.asString(data['type']) ?? '';
        final double amount = FirestoreServiceUtils.asDouble(data['amount']) ?? 0;
        if (type == FarmerWalletTransactionType.withdrawal.name) {
          earnings -= amount; // subtract from earnings
        }
      }
    } catch (_) {}

    return FarmerWalletSummary(
      totalEarnings: earnings > 0 ? earnings : 0,
      pendingAmount: pending > 0 ? pending : 0,
    );
  }

  @override
  Future<List<FarmerWalletTransaction>> fetchTransactions() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final List<FarmerWalletTransaction> transactions = <FarmerWalletTransaction>[];

    try {
      final QuerySnapshot<Map<String, dynamic>> txSnapshot = await _transactionsRef(uid).get();
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in txSnapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        transactions.add(FarmerWalletTransaction(
          id: FirestoreServiceUtils.asString(data['id']) ?? doc.id,
          type: FirestoreServiceUtils.enumByName(
            FarmerWalletTransactionType.values,
            data['type'],
            fallback: FarmerWalletTransactionType.withdrawal,
          ),
          title: FirestoreServiceUtils.asString(data['title']) ?? '',
          subtitle: FirestoreServiceUtils.asString(data['subtitle']) ?? '',
          amount: FirestoreServiceUtils.asDouble(data['amount']) ?? 0,
          timeLabel: FirestoreServiceUtils.asString(data['timeLabel']) ?? '',
        ));
      }
    } catch (_) {}

    try {
      final QuerySnapshot<Map<String, dynamic>> ordersSnapshot = await _firestore
          .collection(FirestoreSchema.farmerOrders)
          .doc(uid)
          .collection(FirestoreSubcollections.orders)
          .get();

      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc in ordersSnapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        final String statusStr = (FirestoreServiceUtils.asString(data['status']) ?? 'pending').toLowerCase();
        
        double amount = FirestoreServiceUtils.asDouble(data['totalPrice']) ?? 0;
        if (amount == 0) {
          final double subtotal = FirestoreServiceUtils.asDouble(data['subtotalAmount']) ?? 0;
          final double delivery = FirestoreServiceUtils.asDouble(data['deliveryFee']) ?? 0;
          final double discount = FirestoreServiceUtils.asDouble(data['discount']) ?? 0;
          amount = FirestoreServiceUtils.asDouble(data['totalAmount']) ?? (subtotal + delivery - discount);
        }
        
        final String orderCode = FirestoreServiceUtils.asString(data['orderCode']) ?? doc.id;
        final String orderedOn = FirestoreServiceUtils.asString(data['orderedOn']) ?? '';

        if (statusStr == 'shipped' || statusStr == 'delivered') {
          transactions.add(FarmerWalletTransaction(
            id: orderCode,
            type: FarmerWalletTransactionType.paymentReceived,
            title: 'Order $orderCode',
            subtitle: 'Payment received',
            amount: amount,
            timeLabel: orderedOn,
          ));
        }
      }
    } catch (_) {}

    return transactions;
  }

  @override
  Future<void> requestWithdrawal(double amount) async {
    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentReference<Map<String, dynamic>> transactionRef =
        _transactionsRef(
          uid,
        ).doc(DateTime.now().millisecondsSinceEpoch.toString());

    final FarmerWalletSummary summary = await fetchSummary();

    if (summary.totalEarnings < amount) {
      throw StateError('Insufficient cleared balance available for withdrawal.');
    }

    await transactionRef.set(<String, dynamic>{
      'id': transactionRef.id,
      'type': FarmerWalletTransactionType.withdrawal.name,
      'title': 'Withdrawal',
      'subtitle': 'To bank account',
      'amount': amount,
      'timeLabel': FirestoreServiceUtils.dateLabelFrom(DateTime.now()),
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> debugAddFunds(double amount) async {
    final String uid = FirestoreServiceUtils.currentUid;
    final String orderId = 'ORD-DEBUG-${DateTime.now().millisecondsSinceEpoch}';
    
    final DocumentReference<Map<String, dynamic>> orderRef = _firestore
        .collection(FirestoreSchema.farmerOrders)
        .doc(uid)
        .collection(FirestoreSubcollections.orders)
        .doc(orderId);

    await orderRef.set(<String, dynamic>{
      'orderCode': orderId,
      'buyerName': 'Test Customer',
      'totalPrice': amount,
      'status': 'shipped',
      'orderedOn': FirestoreServiceUtils.dateLabelFrom(DateTime.now()),
      FirestoreFields.createdAt: FieldValue.serverTimestamp(),
    });
  }
}
