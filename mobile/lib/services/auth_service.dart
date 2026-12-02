import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

enum AuthFailure {
  invalidCredentials,
  registrationRejected,
  connection,
  invalidResponse,
}

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;
}

class AuthService {
  AuthService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = _normalizeBaseUrl(baseUrl ?? _defaultBaseUrl);

  final http.Client _client;
  final String _baseUrl;

  static String get _defaultBaseUrl {
    const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredBaseUrl.isNotEmpty) {
      return configuredBaseUrl;
    }

    return 'https://backend-somativa-apw-production.up.railway.app/api/';
  }

  static String _normalizeBaseUrl(String baseUrl) {
    return baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
  }

  Future<String> login({
    required String username,
    required String password,
  }) async {
    late final http.Response response;

    try {
      response = await _client
          .post(
            Uri.parse('${_baseUrl}token/'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(AuthFailure.connection);
    } on SocketException {
      throw const AuthException(AuthFailure.connection);
    } on http.ClientException {
      throw const AuthException(AuthFailure.connection);
    }

    if (response.statusCode == 401) {
      throw const AuthException(AuthFailure.invalidCredentials);
    }

    if (response.statusCode != 200) {
      throw const AuthException(AuthFailure.connection);
    }

    late final Object? decodedResponse;
    try {
      decodedResponse = jsonDecode(response.body);
    } on FormatException {
      throw const AuthException(AuthFailure.invalidResponse);
    }

    if (decodedResponse is! Map<String, dynamic>) {
      throw const AuthException(AuthFailure.invalidResponse);
    }

    final accessToken = decodedResponse['access'];
    if (accessToken is! String || accessToken.isEmpty) {
      throw const AuthException(AuthFailure.invalidResponse);
    }

    return accessToken;
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    late final http.Response response;

    try {
      response = await _client
          .post(
            Uri.parse('${_baseUrl}usuarios/cadastro/'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException(AuthFailure.connection);
    } on SocketException {
      throw const AuthException(AuthFailure.connection);
    } on http.ClientException {
      throw const AuthException(AuthFailure.connection);
    }

    if (response.statusCode == 400 || response.statusCode == 409) {
      throw const AuthException(AuthFailure.registrationRejected);
    }
    if (response.statusCode != 201) {
      throw const AuthException(AuthFailure.connection);
    }
  }

  void close() {
    _client.close();
  }
}
