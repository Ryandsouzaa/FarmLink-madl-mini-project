import '../models/notification_model.dart';

abstract class NotificationService {
  Future<List<UserNotification>> fetchNotifications();
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Stream<int> unreadCountStream();
}
