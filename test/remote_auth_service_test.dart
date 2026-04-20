import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mad_mini_project/models/app_user.dart';
import 'package:mad_mini_project/services/auth_service.dart';
import 'package:mad_mini_project/services/remote_auth_service.dart';

void main() {
  group('RemoteAuthService', () {
    test('login parses user from user payload', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.url.path, '/auth/login');
        return http.Response(
          '{"user":{"id":"u1","fullName":"Amara","email":"a@x.com","phone":"0771234567","location":"Colombo","role":"consumer"}}',
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteAuthService service = RemoteAuthService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      final AppUser user = await service.login(
        identifier: 'a@x.com',
        password: 'pass123',
      );

      expect(user.id, 'u1');
      expect(user.fullName, 'Amara');
      expect(user.email, 'a@x.com');
      expect(user.role, AppUserRole.consumer);
    });

    test('register parses user from data.user payload', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.url.path, '/auth/register');
        return http.Response(
          '{"data":{"user":{"id":"u2","fullName":"Test Farmer","email":"k@x.com","phone":"0711234567","location":"Kandy","role":"farmer","farmName":"Green Farm"}}}',
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteAuthService service = RemoteAuthService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      final AppUser user = await service.register(
        const RegisterPayload(
          fullName: 'Test Farmer',
          email: 'k@x.com',
          phone: '0711234567',
          location: 'Kandy',
          password: 'pass123',
          role: AppUserRole.farmer,
          farmName: 'Green Farm',
        ),
      );

      expect(user.id, 'u2');
      expect(user.role, AppUserRole.farmer);
      expect(user.farmName, 'Green Farm');
    });

    test('reset password throws auth exception on non-2xx', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.url.path, '/auth/password-reset');
        return http.Response(
          '{"message":"Email not found"}',
          404,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteAuthService service = RemoteAuthService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      expect(
        () => service.sendPasswordResetLink('missing@x.com'),
        throwsA(isA<AuthException>()),
      );
    });

    test('login maps connection errors to auth exception', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        throw http.ClientException('No internet');
      });

      final RemoteAuthService service = RemoteAuthService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      expect(
        () => service.login(identifier: 'a@x.com', password: 'pass123'),
        throwsA(isA<AuthException>()),
      );
    });

    test(
      'requestOtp returns message and mode from endpoint response',
      () async {
        final MockClient mockClient = MockClient((http.Request request) async {
          expect(request.url.path, '/auth/otp/request');
          return http.Response(
            '{"message":"Email link sent","mode":"email_link"}',
            200,
            headers: <String, String>{'content-type': 'application/json'},
          );
        });

        final RemoteAuthService service = RemoteAuthService(
          baseUrl: 'https://api.example.com',
          httpClient: mockClient,
        );

        final OtpRequestResult result = await service.requestOtp(
          identifier: 'a@x.com',
        );

        expect(result.message, 'Email link sent');
        expect(result.inputType, OtpInputType.emailLink);
      },
    );

    test('loginWithOtp posts verify payload and maps user response', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.url.path, '/auth/otp/verify');
        final Map<String, dynamic> body =
            jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['identifier'], 'a@x.com');
        expect(body['otp'], '123456');

        return http.Response(
          '{"user":{"id":"u3","fullName":"OTP User","email":"a@x.com","phone":"0710000000","location":"Colombo","role":"consumer"}}',
          200,
          headers: <String, String>{'content-type': 'application/json'},
        );
      });

      final RemoteAuthService service = RemoteAuthService(
        baseUrl: 'https://api.example.com',
        httpClient: mockClient,
      );

      final AppUser user = await service.loginWithOtp(
        identifier: 'a@x.com',
        otpValue: '123456',
      );

      expect(user.id, 'u3');
      expect(user.fullName, 'OTP User');
      expect(user.role, AppUserRole.consumer);
    });

    test('social login methods throw explicit provider guidance', () async {
      final RemoteAuthService service = RemoteAuthService(
        baseUrl: 'https://api.example.com',
      );

      expect(() => service.signInWithGoogle(), throwsA(isA<AuthException>()));
      expect(() => service.signInWithApple(), throwsA(isA<AuthException>()));
    });
  });
}
