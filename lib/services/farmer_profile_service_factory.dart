import 'backend_mode.dart';
import 'farmer_profile_service.dart';
import 'firestore_farmer_profile_service.dart';
import 'mock_farmer_profile_service.dart';

FarmerProfileService buildFarmerProfileService({
  required String userName,
  required String farmName,
  required String location,
}) {
  if (shouldUseFirestoreBackend) {
    return FirestoreFarmerProfileService(
      fallbackUserName: userName,
      fallbackFarmName: farmName,
      fallbackLocation: location,
    );
  }

  return MockFarmerProfileService(
    userName: userName,
    farmName: farmName,
    location: location,
  );
}
