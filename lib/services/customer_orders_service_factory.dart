import 'backend_mode.dart';
import 'customer_orders_service.dart';
import 'firestore_customer_orders_service.dart';
import 'mock_customer_orders_service.dart';

CustomerOrdersService buildCustomerOrdersService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreCustomerOrdersService();
  }

  return MockCustomerOrdersService();
}
