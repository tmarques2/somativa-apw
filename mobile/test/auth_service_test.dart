import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/services/auth_service.dart';

void main() {
  test('posts credentials and returns the JWT access token', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/api/token/');
      expect(
        jsonDecode(request.body),
        {'username': 'cinefilo', 'password': 'senha-segura'},
      );

      return http.Response(
        jsonEncode({'access': 'jwt-access-token', 'refresh': 'jwt-refresh-token'}),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final service = AuthService(
      client: client,
      baseUrl: 'http://example.test/api',
    );

    expect(
      await service.login(username: 'cinefilo', password: 'senha-segura'),
      'jwt-access-token',
    );

    service.close();
  });

  test('reports rejected credentials from the API', () async {
    final service = AuthService(
      client: MockClient(
        (_) async => http.Response('{"detail":"No active account"}', 401),
      ),
      baseUrl: 'http://example.test/api/',
    );

    expect(
      () => service.login(username: 'cinefilo', password: 'incorreta'),
      throwsA(
        isA<AuthException>().having(
          (exception) => exception.failure,
          'failure',
          AuthFailure.invalidCredentials,
        ),
      ),
    );

    service.close();
  });
}
