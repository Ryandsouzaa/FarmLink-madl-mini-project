import 'backend_mode.dart';
import 'customer_catalog_service.dart';
import 'firestore_customer_catalog_service.dart';
import 'mock_customer_catalog_service.dart';

CustomerCatalogService buildCustomerCatalogService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreCustomerCatalogService();
  }

  return MockCustomerCatalogService();
}
