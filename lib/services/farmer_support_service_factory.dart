import 'backend_mode.dart';
import 'farmer_support_service.dart';
import 'firestore_farmer_support_service.dart';
import 'mock_farmer_support_service.dart';

FarmerSupportService buildFarmerSupportService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreFarmerSupportService();
  }

  return MockFarmerSupportService();
}
