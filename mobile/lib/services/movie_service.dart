import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.year,
    required this.durationMinutes,
    required this.rating,
    required this.poster,
    required this.genreIds,
  });

  final int id;
  final String title;
  final String synopsis;
  final int year;
  final int durationMinutes;
  final double rating;
  final String poster;
  final List<int> genreIds;

  factory Movie.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['titulo'];
    final synopsis = json['sinopse'];
    final year = json['ano_lancamento'];
    final duration = json['duracao_minutos'];
    final rawRating = json['avaliacao'];
    final rawGenreIds = json['genero'];
    final rating = rawRating is num
        ? rawRating
        : rawRating is String
        ? num.tryParse(rawRating)
        : null;
    final poster = json['imagem'];
    final genreIds = <int>[];

    if (rawGenreIds != null) {
      if (rawGenreIds is! List || rawGenreIds.any((id) => id is! int)) {
        throw const FormatException('Gêneros inválidos para um filme.');
      }
      genreIds.addAll(rawGenreIds.cast<int>());
    }

    if (id is! int ||
        title is! String ||
        synopsis is! String ||
        year is! int ||
        duration is! int ||
        rating == null ||
        poster is! String) {
      throw const FormatException('Dados incompletos para um filme.');
    }

    return Movie(
      id: id,
      title: title,
      synopsis: synopsis,
      year: year,
      durationMinutes: duration,
      rating: rating.toDouble(),
      poster: poster,
      genreIds: genreIds,
    );
  }
}

class Genre {
  const Genre({required this.id, required this.name});

  final int id;
  final String name;

  factory Genre.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['nome'];
    if (id is! int || name is! String) {
      throw const FormatException('Dados incompletos para um gênero.');
    }
    return Genre(id: id, name: name);
  }
}

class FavoriteRecord {
  const FavoriteRecord({required this.id, required this.movieId});

  final int id;
  final int movieId;

  factory FavoriteRecord.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final movieId = json['filme'];
    if (id is! int || movieId is! int) {
      throw const FormatException('Dados incompletos para um favorito.');
    }
    return FavoriteRecord(id: id, movieId: movieId);
  }
}

enum MovieServiceFailure {
  connection,
  unauthorized,
  invalidResponse,
  requestRejected,
}

class MovieServiceException implements Exception {
  const MovieServiceException(this.failure);

  final MovieServiceFailure failure;
}

class MovieService {
  MovieService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = _normalizeBaseUrl(baseUrl ?? _defaultBaseUrl);

  final http.Client _client;
  final String _baseUrl;

  static String get _defaultBaseUrl {
    const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredBaseUrl.isNotEmpty) return configuredBaseUrl;

    return 'https://backend-somativa-apw-production.up.railway.app/api/';
  }

  static String _normalizeBaseUrl(String baseUrl) {
    return baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
  }

  Future<List<Movie>> fetchMovies(String accessToken) async {
    final response = await _send(
      () => _client.get(
        Uri.parse('${_baseUrl}filmes/'),
        headers: _authorizationHeaders(accessToken),
      ),
    );
    _validateResponse(response);
    return _decodeList(response.body, Movie.fromJson);
  }

  Future<List<Genre>> fetchGenres(String accessToken) async {
    final response = await _send(
      () => _client.get(
        Uri.parse('${_baseUrl}generos/'),
        headers: _authorizationHeaders(accessToken),
      ),
    );
    _validateResponse(response);
    return _decodeList(response.body, Genre.fromJson);
  }

  Future<List<FavoriteRecord>> fetchFavorites(String accessToken) async {
    final response = await _send(
      () => _client.get(
        Uri.parse('${_baseUrl}favoritos/'),
        headers: _authorizationHeaders(accessToken),
      ),
    );
    _validateResponse(response);
    return _decodeList(response.body, FavoriteRecord.fromJson);
  }

  Future<FavoriteRecord> addFavorite(String accessToken, int movieId) async {
    final response = await _send(
      () => _client.post(
        Uri.parse('${_baseUrl}favoritos/'),
        headers: _authorizationHeaders(accessToken),
        body: jsonEncode({'filme': movieId}),
      ),
    );
    _validateResponse(response);
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Favorito inválido.');
      }
      return FavoriteRecord.fromJson(decoded);
    } on FormatException {
      throw const MovieServiceException(MovieServiceFailure.invalidResponse);
    }
  }

  Future<void> removeFavorite(String accessToken, int favoriteId) async {
    final response = await _send(
      () => _client.delete(
        Uri.parse('${_baseUrl}favoritos/$favoriteId/'),
        headers: _authorizationHeaders(accessToken),
      ),
    );
    _validateResponse(response);
  }

  Map<String, String> _authorizationHeaders(String accessToken) => {
    'Authorization': 'Bearer $accessToken',
    'Content-Type': 'application/json',
  };

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const MovieServiceException(MovieServiceFailure.connection);
    } on SocketException {
      throw const MovieServiceException(MovieServiceFailure.connection);
    } on http.ClientException {
      throw const MovieServiceException(MovieServiceFailure.connection);
    }
  }

  void _validateResponse(http.Response response) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const MovieServiceException(MovieServiceFailure.unauthorized);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const MovieServiceException(MovieServiceFailure.requestRejected);
    }
  }

  List<T> _decodeList<T>(String body, T Function(Map<String, dynamic>) parse) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! List) {
        throw const FormatException('A API não retornou uma lista.');
      }
      return decoded.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Item inválido na resposta da API.');
        }
        return parse(item);
      }).toList();
    } on FormatException {
      throw const MovieServiceException(MovieServiceFailure.invalidResponse);
    } on TypeError {
      throw const MovieServiceException(MovieServiceFailure.invalidResponse);
    }
  }

  void close() {
    _client.close();
  }
}
