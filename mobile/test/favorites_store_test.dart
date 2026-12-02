import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/services/favorites_store.dart';
import 'package:mobile/services/movie_service.dart';

void main() {
  test('loads genres and syncs favorite additions and removals', () async {
    final requests = <http.Request>[];
    final service = MovieService(
      client: MockClient((request) async {
        requests.add(request);
        expect(request.headers['Authorization'], 'Bearer test-token');

        if (request.url.path == '/api/generos/') {
          return http.Response(
            jsonEncode([
              {'id': 3, 'nome': 'Drama'},
            ]),
            200,
          );
        }
        if (request.url.path == '/api/favoritos/' && request.method == 'GET') {
          return http.Response(
            jsonEncode([
              {'id': 41, 'filme': 7},
            ]),
            200,
          );
        }
        if (request.url.path == '/api/favoritos/41/' &&
            request.method == 'DELETE') {
          return http.Response('', 204);
        }
        if (request.url.path == '/api/favoritos/' && request.method == 'POST') {
          expect(jsonDecode(request.body), {'filme': 7});
          return http.Response(jsonEncode({'id': 42, 'filme': 7}), 201);
        }
        return http.Response('Unexpected request', 500);
      }),
      baseUrl: 'https://example.test/api/',
    );
    final favorites = FavoritesStore(
      service: service,
      accessToken: 'test-token',
    );

    final genres = await service.fetchGenres('test-token');
    await favorites.load();
    expect(genres.single.name, 'Drama');
    expect(favorites.isFavorite(7), isTrue);

    await favorites.toggle(7);
    expect(favorites.isFavorite(7), isFalse);
    await favorites.toggle(7);
    expect(favorites.isFavorite(7), isTrue);
    expect(requests.map((request) => '${request.method} ${request.url.path}'), [
      'GET /api/generos/',
      'GET /api/favoritos/',
      'DELETE /api/favoritos/41/',
      'POST /api/favoritos/',
    ]);

    favorites.dispose();
    service.close();
  });

  test(
    'requests login again when the favorite request is unauthorized',
    () async {
      final service = MovieService(
        client: MockClient((_) async => http.Response('{}', 401)),
        baseUrl: 'https://example.test/api/',
      );
      var sessionExpired = false;
      final favorites = FavoritesStore(
        service: service,
        accessToken: 'expired-token',
        onUnauthorized: () => sessionExpired = true,
      );

      await favorites.load();

      expect(sessionExpired, isTrue);
      expect(favorites.errorMessage, contains('sessão expirou'));

      favorites.dispose();
      service.close();
    },
  );
}
