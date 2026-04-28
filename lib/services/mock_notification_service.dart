import 'dart:async';

import '../models/notification_model.dart';
import 'notification_service.dart';

class MockNotificationService implements NotificationService {
  final List<UserNotification> _notifications = [
    UserNotification(
      id: 'mock_1',
      title: 'New Order Received',
      message: 'You have a new order for Organic Potatoes (#ORD-299)',
      type: 'order_placed',
      relatedId: 'ORD-299',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      timeLabel: '1h ago',
    ),
    UserNotification(
      id: 'mock_2',
      title: 'Order Accepted',
      message: 'Your order #ORD-1002 has been accepted by the farmer.',
      type: 'order_accepted',
      relatedId: 'ORD-1002',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      timeLabel: 'Yesterday',
    ),
  ];

  final StreamController<int> _unreadCountController = StreamController<int>.broadcast();

  MockNotificationService() {
    _updateStream();
  }

  void _updateStream() {
    final unreadCount = _notifications.where((n) => !n.isRead).length;
    _unreadCountController.add(unreadCount);
  }

  @override
  Future<List<UserNotification>> fetchNotifications() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.from(_notifications);
  }

  @override
  Future<void> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      _updateStream();
    }
  }

  @override
  Future<void> markAllAsRead() async {
    await Future.delayed(const Duration(milliseconds: 200));
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    _updateStream();
  }

  @override
  Stream<int> unreadCountStream() {
    return _unreadCountController.stream;
  }
}
