import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mad_mini_project/models/app_user.dart';
import 'package:mad_mini_project/services/remote_auth_service.dart';
import 'package:mad_mini_project/state/auth_controller.dart';

Future<Map<String, dynamic>> _readJsonBody(HttpRequest request) async {
  final String rawBody = await utf8.decoder.bind(request).join();
  return jsonDecode(rawBody) as Map<String, dynamic>;
}

String _baseUrlFor(HttpServer server) {
  return 'http://${server.address.address}:${server.port}';
}

void main() {
  group('Auth API contract e2e', () {
    test(
      'login sends expected contract and maps response to controller',
      () async {
        final Completer<Map<String, dynamic>> requestBody =
            Completer<Map<String, dynamic>>();

        final HttpServer server = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );

        final StreamSubscription<HttpRequest> subscription = server.listen((
          HttpRequest request,
        ) async {
          expect(request.method, 'POST');
          expect(request.uri.path, '/auth/login');
          expect(request.headers.contentType?.mimeType, 'application/json');
          expect(
            request.headers.value(HttpHeaders.acceptHeader),
            'application/json',
          );

          final Map<String, dynamic> body = await _readJsonBody(request);
          if (!requestBody.isCompleted) {
            requestBody.complete(body);
          }

          request.response
            ..statusCode = HttpStatus.ok
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'data': <String, dynamic>{
                  'user': <String, dynamic>{
                    'id': 'c-101',
                    'fullName': 'Nimal Perera',
                    'email': 'nimal@farmlink.app',
                    'phone': '0711111111',
                    'location': 'Galle',
                    'role': 'consumer',
                  },
                },
              }),
            );
          await request.response.close();
        });

        final http.Client client = http.Client();
        final RemoteAuthService service = RemoteAuthService(
          baseUrl: _baseUrlFor(server),
          httpClient: client,
        );
        final AuthController controller = AuthController(authService: service);

        try {
          final bool success = await controller.login(
            identifier: ' nimal@farmlink.app ',
            password: 'Pass@123',
          );

          expect(success, isTrue);
          expect(controller.errorMessage, isNull);
          expect(controller.currentUser?.id, 'c-101');
          expect(controller.currentUser?.email, 'nimal@farmlink.app');
          expect(controller.currentUser?.role, AppUserRole.consumer);
          expect(controller.currentHomeRoute, AuthController.customerHomeRoute);
          expect(await requestBody.future, <String, dynamic>{
            'identifier': 'nimal@farmlink.app',
            'password': 'Pass@123',
          });
        } finally {
          client.close();
          await subscription.cancel();
          await server.close(force: true);
        }
      },
    );

    test(
      'register sends expected payload and supports backend name variants',
      () async {
        final Completer<Map<String, dynamic>> requestBody =
            Completer<Map<String, dynamic>>();

        final HttpServer server = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );

        final StreamSubscription<HttpRequest> subscription = server.listen((
          HttpRequest request,
        ) async {
          expect(request.method, 'POST');
          expect(request.uri.path, '/auth/register');

          final Map<String, dynamic> body = await _readJsonBody(request);
          if (!requestBody.isCompleted) {
            requestBody.complete(body);
          }

          request.response
            ..statusCode = HttpStatus.created
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'user': <String, dynamic>{
                  'id': 'f-202',
                  'name': 'Sahan Farmer',
                  'email': 'sahan@farm.lk',
                  'phone': '0771234567',
                  'location': 'Matara',
                  'role': 'farmer',
                  'farm_name': 'Sahan Greens',
                },
              }),
            );
          await request.response.close();
        });

        final http.Client client = http.Client();
        final RemoteAuthService service = RemoteAuthService(
          baseUrl: _baseUrlFor(server),
          httpClient: client,
        );
        final AuthController controller = AuthController(authService: service);

        try {
          final bool success = await controller.register(
            const RegisterPayload(
              fullName: 'Sahan Farmer',
              email: ' sahan@farm.lk ',
              phone: '0771234567',
              location: ' Matara ',
              password: 'Str0ngPass!',
              role: AppUserRole.farmer,
              farmName: ' Sahan Greens ',
            ),
          );

          expect(success, isTrue);
          expect(controller.currentUser?.id, 'f-202');
          expect(controller.currentUser?.fullName, 'Sahan Farmer');
          expect(controller.currentUser?.role, AppUserRole.farmer);
          expect(controller.currentUser?.farmName, 'Sahan Greens');
          expect(controller.currentHomeRoute, AuthController.farmerHomeRoute);
          expect(await requestBody.future, <String, dynamic>{
            'fullName': 'Sahan Farmer',
            'email': 'sahan@farm.lk',
            'phone': '0771234567',
            'location': 'Matara',
            'password': 'Str0ngPass!',
            'role': 'farmer',
            'farmName': 'Sahan Greens',
          });
        } finally {
          client.close();
          await subscription.cancel();
          await server.close(force: true);
        }
      },
    );

    test(
      'password reset failure maps backend error to controller state',
      () async {
        final Completer<Map<String, dynamic>> requestBody =
            Completer<Map<String, dynamic>>();

        final HttpServer server = await HttpServer.bind(
          InternetAddress.loopbackIPv4,
          0,
        );

        final StreamSubscription<HttpRequest> subscription = server.listen((
          HttpRequest request,
        ) async {
          expect(request.method, 'POST');
          expect(request.uri.path, '/auth/password-reset');

          final Map<String, dynamic> body = await _readJsonBody(request);
          if (!requestBody.isCompleted) {
            requestBody.complete(body);
          }

          request.response
            ..statusCode = HttpStatus.notFound
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode(<String, dynamic>{
                'errors': <String>['No account found for this email.'],
              }),
            );
          await request.response.close();
        });

        final http.Client client = http.Client();
        final RemoteAuthService service = RemoteAuthService(
          baseUrl: _baseUrlFor(server),
          httpClient: client,
        );
        final AuthController controller = AuthController(authService: service);

        try {
          final bool success = await controller.sendPasswordResetLink(
            ' missing@farm.lk ',
          );

          expect(success, isFalse);
          expect(controller.errorMessage, 'No account found for this email.');
          expect(await requestBody.future, <String, dynamic>{
            'email': 'missing@farm.lk',
          });
        } finally {
          client.close();
          await subscription.cancel();
          await server.close(force: true);
        }
      },
    );

    test(
      'connection failures map to auth exception message end-to-end',
      () async {
        final http.Client client = http.Client();
        final RemoteAuthService service = RemoteAuthService(
          baseUrl: 'http://127.0.0.1:1',
          httpClient: client,
        );
        final AuthController controller = AuthController(authService: service);

        try {
          final bool success = await controller.login(
            identifier: 'offline@farm.lk',
            password: 'Pass@123',
          );

          expect(success, isFalse);
          expect(
            controller.errorMessage,
            'Unable to reach the server. Check your internet connection.',
          );
        } finally {
          client.close();
        }
      },
    );
  });
}
