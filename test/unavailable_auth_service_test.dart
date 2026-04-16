import 'package:flutter_test/flutter_test.dart';
import 'package:mad_mini_project/models/app_user.dart';
import 'package:mad_mini_project/services/auth_service.dart';
import 'package:mad_mini_project/services/unavailable_auth_service.dart';

void main() {
  group('UnavailableAuthService', () {
    final UnavailableAuthService service = UnavailableAuthService(
      reason: 'google-services.json is missing.',
    );

    test('continueAsGuest remains available', () async {
      final AppUser user = await service.continueAsGuest();

      expect(user.isGuest, isTrue);
      expect(user.role, AppUserRole.consumer);
    });

    test('login returns actionable configuration error', () async {
      expect(
        () => service.login(identifier: 'user@farm.lk', password: 'Pass@123'),
        throwsA(
          isA<AuthException>().having(
            (AuthException error) => error.message,
            'message',
            allOf(<Matcher>[
              contains('initialization failed'),
              contains('google-services.json is missing.'),
            ]),
          ),
        ),
      );
    });
  });
}
