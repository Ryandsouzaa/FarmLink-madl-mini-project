import 'package:firebase_core/firebase_core.dart';

import '../config/app_environment.dart';

bool get shouldUseFirestoreBackend {
  return AppEnvironment.useFirebaseAuth &&
      !AppEnvironment.useMockBackend &&
      Firebase.apps.isNotEmpty;
}
