import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'config/app_environment.dart';
import 'screens/cart_screen.dart';
import 'screens/consumer_home_screen.dart';
import 'screens/farmer_add_product_screen.dart';
import 'screens/farmer_home_screen.dart';
import 'screens/farmer_analytics_screen.dart';
import 'screens/farmer_support_screen.dart';
import 'screens/login_home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/payment_screen.dart';
import 'screens/register_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'services/firebase_auth_service.dart';
import 'services/mock_auth_service.dart';
import 'services/remote_auth_service.dart';
import 'services/unavailable_auth_service.dart';
import 'services/notification_service_factory.dart';
import 'state/auth_controller.dart';
import 'state/notification_controller.dart';
import 'theme/app_theme.dart';
import 'services/backend_mode.dart';
import 'services/firestore_seeder.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppEnvironment.loadEnvFile();

  final String? firebaseInitError = await _initializeFirebaseIfRequired();

  if (firebaseInitError == null && shouldUseFirestoreBackend) {
    try {
      await FirestoreSeeder.checkAndSeedData();
    } catch (e) {
      debugPrint('Error seeding firestore: $e');
    }
  }

  runApp(FarmLinkApp(firebaseInitError: firebaseInitError));
}

Future<String?> _initializeFirebaseIfRequired() async {
  if (AppEnvironment.useFirebaseAuth) {
    try {
      await Firebase.initializeApp();
      return null;
    } on FirebaseException catch (error) {
      final String message = (error.message ?? '').trim();
      final String detail = message.isEmpty
          ? 'Platform config files are missing or invalid.'
          : message;
      return 'Firebase initialization failed (${error.code}). $detail';
    } catch (error) {
      return 'Firebase initialization failed. ${error.toString().trim()}';
    }
  }

  return null;
}

class FarmLinkApp extends StatelessWidget {
  const FarmLinkApp({super.key, this.authService, this.firebaseInitError});

  final AuthService? authService;
  final String? firebaseInitError;

  AuthService _buildAuthService() {
    if (AppEnvironment.useFirebaseAuth) {
      if (firebaseInitError != null) {
        return UnavailableAuthService(
          reason:
              '$firebaseInitError Add android/app/google-services.json and ios/Runner/GoogleService-Info.plist before running AUTH_PROVIDER=firebase.',
        );
      }

      return FirebaseAuthService(
        actionCodeSettings: ActionCodeSettings(
          url: AppEnvironment.firebaseEmailLinkUrl,
          handleCodeInApp: true,
          androidPackageName: AppEnvironment.androidPackageName,
          androidInstallApp: true,
          iOSBundleId: AppEnvironment.iosBundleId,
        ),
        defaultPhoneCountryCode: AppEnvironment.defaultPhoneCountryCode,
      );
    }

    if (AppEnvironment.useRemoteAuth) {
      return RemoteAuthService(baseUrl: AppEnvironment.apiBaseUrl);
    }

    return MockAuthService();
  }

  @override
  Widget build(BuildContext context) {
    final AuthService resolvedAuthService = authService ?? _buildAuthService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>(
          create: (_) => AuthController(authService: resolvedAuthService),
        ),
        ChangeNotifierProvider<NotificationController>(
          create: (_) => NotificationController(
            notificationService: buildNotificationService(),
          )..loadNotifications(),
        ),
      ],
      child: MaterialApp(
        title: 'FarmLink',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          textTheme: GoogleFonts.poppinsTextTheme(),
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: Colors.transparent,
          useMaterial3: true,
        ),
        initialRoute: SplashScreen.routeName,
        routes: <String, WidgetBuilder>{
          SplashScreen.routeName: (_) => const SplashScreen(),
          LoginHomeScreen.routeName: (_) => const LoginHomeScreen(),
          LoginScreen.routeName: (_) => const LoginScreen(),
          RegisterScreen.routeName: (_) => const RegisterScreen(),
          ResetPasswordScreen.routeName: (_) => const ResetPasswordScreen(),
          ConsumerHomeScreen.routeName: (_) => const ConsumerHomeScreen(),
          FarmerHomeScreen.routeName: (_) => const FarmerHomeScreen(),
          FarmerSupportScreen.routeName: (_) => const FarmerSupportScreen(),
          FarmerAnalyticsScreen.routeName: (_) => const FarmerAnalyticsScreen(),
          FarmerAddProductScreen.routeName: (_) =>
              const FarmerAddProductScreen(),
          CartScreen.routeName: (_) => const CartScreen(),
          PaymentScreen.routeName: (_) => const PaymentScreen(),
          NotificationsScreen.routeName: (_) => const NotificationsScreen(),
        },
      ),
    );
  }
}
