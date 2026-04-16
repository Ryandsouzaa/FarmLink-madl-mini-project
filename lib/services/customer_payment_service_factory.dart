import 'backend_mode.dart';
import 'customer_payment_service.dart';
import 'firestore_customer_payment_service.dart';
import 'mock_customer_payment_service.dart';

CustomerPaymentService buildCustomerPaymentService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreCustomerPaymentService();
  }

  return MockCustomerPaymentService();
}
