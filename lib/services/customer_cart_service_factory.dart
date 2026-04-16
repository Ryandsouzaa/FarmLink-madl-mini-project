import 'backend_mode.dart';
import 'customer_cart_service.dart';
import 'firestore_customer_cart_service.dart';
import 'mock_customer_cart_service.dart';

CustomerCartService buildCustomerCartService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreCustomerCartService();
  }

  return MockCustomerCartService();
}
