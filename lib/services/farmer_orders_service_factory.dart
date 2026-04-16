import 'backend_mode.dart';
import 'farmer_orders_service.dart';
import 'firestore_farmer_orders_service.dart';
import 'mock_farmer_orders_service.dart';

FarmerOrdersService buildFarmerOrdersService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreFarmerOrdersService();
  }

  return MockFarmerOrdersService();
}
