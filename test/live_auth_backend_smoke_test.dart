import 'package:flutter_test/flutter_test.dart';
import 'package:mad_mini_project/services/remote_auth_service.dart';

const bool _enableLiveAuthSmoke = bool.fromEnvironment(
  'LIVE_AUTH_SMOKE',
  defaultValue: false,
);
const String _liveAuthBaseUrl = String.fromEnvironment(
  'LIVE_AUTH_BASE_URL',
  defaultValue: '',
);
const String _liveLoginIdentifier = String.fromEnvironment(
  'LIVE_LOGIN_IDENTIFIER',
  defaultValue: '',
);
const String _liveLoginPassword = String.fromEnvironment(
  'LIVE_LOGIN_PASSWORD',
  defaultValue: '',
);

void main() {
  final bool configured =
      _enableLiveAuthSmoke &&
      _liveAuthBaseUrl.isNotEmpty &&
      _liveLoginIdentifier.isNotEmpty &&
      _liveLoginPassword.isNotEmpty;

  final Object skipReason = configured
      ? false
      : 'Set LIVE_AUTH_SMOKE=true and provide LIVE_AUTH_BASE_URL, '
            'LIVE_LOGIN_IDENTIFIER, and LIVE_LOGIN_PASSWORD via --dart-define.';

  group('Live auth backend smoke', () {
    test('login endpoint returns valid user payload', () async {
      final RemoteAuthService service = RemoteAuthService(
        baseUrl: _liveAuthBaseUrl,
      );

      final user = await service.login(
        identifier: _liveLoginIdentifier,
        password: _liveLoginPassword,
      );

      expect(user.id.trim().isNotEmpty, isTrue);
      expect(user.fullName.trim().isNotEmpty, isTrue);
      expect(user.email.trim().isNotEmpty, isTrue);
    }, skip: skipReason);
  });
}
