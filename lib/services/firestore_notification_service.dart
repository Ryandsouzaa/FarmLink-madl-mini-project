import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/notification_model.dart';
import 'firestore_schema.dart';
import 'firestore_service_utils.dart';
import 'notification_service.dart';

class FirestoreNotificationService implements NotificationService {
  FirestoreNotificationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _notificationsRef() {
    final String uid = FirestoreServiceUtils.currentUid;
    return _firestore
        .collection('userNotifications')
        .doc(uid)
        .collection('items');
  }

  @override
  Future<List<UserNotification>> fetchNotifications() async {
    final String uid = FirestoreServiceUtils.currentUid;
    if (uid == 'guest-user') return [];

    final QuerySnapshot<Map<String, dynamic>> snapshot = await _notificationsRef()
        .orderBy(FirestoreFields.createdAt, descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return UserNotification(
        id: doc.id,
        title: FirestoreServiceUtils.asString(data['title']) ?? '',
        message: FirestoreServiceUtils.asString(data['message']) ?? '',
        type: FirestoreServiceUtils.asString(data['type']) ?? '',
        relatedId: FirestoreServiceUtils.asString(data['relatedId']) ?? '',
        isRead: data['isRead'] == true,
        createdAt: (data[FirestoreFields.createdAt] as Timestamp?)?.toDate() ?? DateTime.now(),
        timeLabel: FirestoreServiceUtils.dateLabelFrom(
          (data[FirestoreFields.createdAt] as Timestamp?)?.toDate() ?? DateTime.now(),
        ),
      );
    }).toList();
  }

  @override
  Future<void> markAsRead(String id) async {
    final String uid = FirestoreServiceUtils.currentUid;
    if (uid == 'guest-user') return;
    
    await _notificationsRef().doc(id).update({
      'isRead': true,
    });
  }

  @override
  Future<void> markAllAsRead() async {
    final String uid = FirestoreServiceUtils.currentUid;
    if (uid == 'guest-user') return;

    final QuerySnapshot<Map<String, dynamic>> unread = await _notificationsRef()
        .where('isRead', isEqualTo: false)
        .get();

    if (unread.docs.isEmpty) return;

    final WriteBatch batch = _firestore.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  @override
  Stream<int> unreadCountStream() {
    final String uid = FirestoreServiceUtils.currentUid;
    if (uid == 'guest-user') return Stream.value(0);

    return _notificationsRef()
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
