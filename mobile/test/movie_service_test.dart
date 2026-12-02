import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/services/movie_service.dart';

void main() {
  test('requests the authenticated catalog and parses movie details', () async {
    final service = MovieService(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/filmes/');
        expect(request.headers['Authorization'], 'Bearer jwt-access-token');

        return http.Response(
          jsonEncode([
            {
              'id': 7,
              'titulo': 'Interestelar',
              'sinopse': 'Uma equipe parte em busca de um novo lar.',
              'ano_lancamento': 2014,
              'duracao_minutos': 169,
              'avaliacao': '8.7',
              'imagem': 'interstelar-poster.jpg',
              'genero': [1, 2],
            },
          ]),
          200,
        );
      }),
      baseUrl: 'http://example.test/api/',
    );

    final movies = await service.fetchMovies('jwt-access-token');

    expect(movies, hasLength(1));
    expect(movies.single.title, 'Interestelar');
    expect(movies.single.year, 2014);
    expect(movies.single.durationMinutes, 169);
    expect(movies.single.rating, 8.7);
    expect(movies.single.poster, 'interstelar-poster.jpg');
    expect(movies.single.genreIds, [1, 2]);
    service.close();
  });

  test('reports expired authentication and malformed catalog data', () async {
    final unauthorizedService = MovieService(
      client: MockClient((_) async => http.Response('{}', 401)),
      baseUrl: 'http://example.test/api/',
    );
    await expectLater(
      unauthorizedService.fetchMovies('expired'),
      throwsA(
        isA<MovieServiceException>().having(
          (exception) => exception.failure,
          'failure',
          MovieServiceFailure.unauthorized,
        ),
      ),
    );
    unauthorizedService.close();

    final malformedService = MovieService(
      client: MockClient((_) async => http.Response('not-json', 200)),
      baseUrl: 'http://example.test/api/',
    );
    await expectLater(
      malformedService.fetchMovies('valid-token'),
      throwsA(
        isA<MovieServiceException>().having(
          (exception) => exception.failure,
          'failure',
          MovieServiceFailure.invalidResponse,
        ),
      ),
    );
    malformedService.close();
  });
}
