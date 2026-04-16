import 'backend_mode.dart';
import 'farmer_wallet_service.dart';
import 'firestore_farmer_wallet_service.dart';
import 'mock_farmer_wallet_service.dart';

FarmerWalletService buildFarmerWalletService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreFarmerWalletService();
  }

  return MockFarmerWalletService();
}
