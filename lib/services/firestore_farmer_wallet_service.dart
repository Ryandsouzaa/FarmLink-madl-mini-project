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
    final DocumentReference<Map<String, dynamic>> docRef = _summaryRef(uid);
    DocumentSnapshot<Map<String, dynamic>>? snapshot;
    try {
      snapshot = await docRef.get();
    } catch (_) {
      // Fallback
    }

    if (snapshot == null || !snapshot.exists || snapshot.data() == null) {
      const FarmerWalletSummary initial = FarmerWalletSummary(
        totalEarnings: 0,
        pendingAmount: 0,
      );
      try {
        await docRef.set(<String, dynamic>{
          'totalEarnings': initial.totalEarnings,
          'pendingAmount': initial.pendingAmount,
          FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
      return initial;
    }

    return FarmerWalletSummary(
      totalEarnings:
          FirestoreServiceUtils.asDouble(snapshot.data()?['totalEarnings']) ??
          0,
      pendingAmount:
          FirestoreServiceUtils.asDouble(snapshot.data()?['pendingAmount']) ??
          0,
    );
  }

  @override
  Future<List<FarmerWalletTransaction>> fetchTransactions() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await _transactionsRef(uid).get();
    } catch (_) {
      return <FarmerWalletTransaction>[];
    }

    return snapshot.docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> data = doc.data();
          return FarmerWalletTransaction(
            id: FirestoreServiceUtils.asString(data['id']) ?? doc.id,
            type: FirestoreServiceUtils.enumByName(
              FarmerWalletTransactionType.values,
              data['type'],
              fallback: FarmerWalletTransactionType.paymentReceived,
            ),
            title: FirestoreServiceUtils.asString(data['title']) ?? '',
            subtitle: FirestoreServiceUtils.asString(data['subtitle']) ?? '',
            amount: FirestoreServiceUtils.asDouble(data['amount']) ?? 0,
            timeLabel: FirestoreServiceUtils.asString(data['timeLabel']) ?? '',
          );
        })
        .toList(growable: false);
  }

  @override
  Future<void> requestWithdrawal() async {
    final String uid = FirestoreServiceUtils.currentUid;
    final DocumentReference<Map<String, dynamic>> summaryRef = _summaryRef(uid);
    final DocumentReference<Map<String, dynamic>> transactionRef =
        _transactionsRef(
          uid,
        ).doc(DateTime.now().millisecondsSinceEpoch.toString());

    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> summarySnapshot =
          await transaction.get(summaryRef);

      final double currentPending = summarySnapshot.exists
          ? FirestoreServiceUtils.asDouble(
                  summarySnapshot.data()?['pendingAmount'],
                ) ??
                0
          : 0;

      if (currentPending <= 0) {
        throw StateError('No pending balance available for withdrawal.');
      }

      final double withdrawalAmount = currentPending;
      final double updatedPending = (currentPending - withdrawalAmount)
          .clamp(0, double.infinity)
          .toDouble();

      transaction.set(summaryRef, <String, dynamic>{
        'pendingAmount': updatedPending,
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      transaction.set(transactionRef, <String, dynamic>{
        'id': transactionRef.id,
        'type': FarmerWalletTransactionType.withdrawal.name,
        'title': 'withdrawal',
        'subtitle': '',
        'amount': withdrawalAmount,
        'timeLabel': FirestoreServiceUtils.dateLabelFrom(DateTime.now()),
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      });
    });
  }
}
