import 'backend_mode.dart';
import 'firestore_notification_service.dart';
import 'mock_notification_service.dart';
import 'notification_service.dart';

NotificationService buildNotificationService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreNotificationService();
  }
  return MockNotificationService();
}
