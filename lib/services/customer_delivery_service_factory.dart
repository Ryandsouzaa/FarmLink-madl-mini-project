import 'backend_mode.dart';
import 'customer_delivery_service.dart';
import 'firestore_customer_delivery_service.dart';
import 'mock_customer_delivery_service.dart';

CustomerDeliveryService buildCustomerDeliveryService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreCustomerDeliveryService();
  }

  return MockCustomerDeliveryService();
}
