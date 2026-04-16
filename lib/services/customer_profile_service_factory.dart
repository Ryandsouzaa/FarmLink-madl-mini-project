import 'backend_mode.dart';
import 'customer_profile_service.dart';
import 'firestore_customer_profile_service.dart';
import 'mock_customer_profile_service.dart';

CustomerProfileService buildCustomerProfileService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreCustomerProfileService();
  }

  return MockCustomerProfileService();
}
