import '../config/app_environment.dart';
import 'backend_mode.dart';
import 'firestore_inventory_service.dart';
import 'inventory_service.dart';
import 'mock_inventory_service.dart';
import 'remote_inventory_service.dart';

InventoryService buildInventoryService() {
  if (shouldUseFirestoreBackend) {
    return FirestoreInventoryService();
  }

  if (!AppEnvironment.useMockBackend) {
    return RemoteInventoryService(baseUrl: AppEnvironment.apiBaseUrl);
  }

  return MockInventoryService();
}
