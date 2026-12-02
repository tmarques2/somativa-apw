import 'package:flutter/foundation.dart';

import 'movie_service.dart';

class FavoritesStore extends ChangeNotifier {
  factory FavoritesStore({
    required MovieService service,
    required String accessToken,
    void Function()? onUnauthorized,
  }) {
    return FavoritesStore._(service, accessToken, onUnauthorized);
  }

  FavoritesStore._(this._service, this._accessToken, this._onUnauthorized);

  final MovieService _service;
  final String _accessToken;
  final void Function()? _onUnauthorized;
  Map<int, int> _favoriteRecordIds = {};
  final Set<int> _updatingMovieIds = {};
  int _revision = 0;
  bool _isDisposed = false;

  bool isLoading = false;
  String? errorMessage;

  Set<int> get movieIds => Set.unmodifiable(_favoriteRecordIds.keys);

  bool isFavorite(int movieId) => _favoriteRecordIds.containsKey(movieId);

  bool isUpdating(int movieId) => _updatingMovieIds.contains(movieId);

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  Future<void> load() async {
    if (isLoading || _isDisposed) return;
    final revision = _revision;
    isLoading = true;
    errorMessage = null;
    _notifyListeners();

    try {
      final records = await _service.fetchFavorites(_accessToken);
      if (revision != _revision) return;
      _favoriteRecordIds = {
        for (final record in records) record.movieId: record.id,
      };
    } on MovieServiceException catch (exception) {
      errorMessage = switch (exception.failure) {
        MovieServiceFailure.connection =>
          'Não foi possível carregar seus favoritos. Verifique a conexão.',
        MovieServiceFailure.unauthorized =>
          'Sua sessão expirou. Entre novamente para continuar.',
        MovieServiceFailure.invalidResponse =>
          'A API retornou dados inválidos para os favoritos.',
        MovieServiceFailure.requestRejected =>
          'A API não conseguiu carregar seus favoritos.',
      };
      if (exception.failure == MovieServiceFailure.unauthorized) {
        _onUnauthorized?.call();
      }
    } finally {
      isLoading = false;
      _notifyListeners();
    }
  }

  Future<void> toggle(int movieId) async {
    if (_updatingMovieIds.contains(movieId) || _isDisposed) return;

    _updatingMovieIds.add(movieId);
    errorMessage = null;
    _notifyListeners();

    try {
      final favoriteRecordId = _favoriteRecordIds[movieId];
      if (favoriteRecordId == null) {
        final record = await _service.addFavorite(_accessToken, movieId);
        _favoriteRecordIds = {..._favoriteRecordIds, record.movieId: record.id};
      } else {
        await _service.removeFavorite(_accessToken, favoriteRecordId);
        final records = Map<int, int>.of(_favoriteRecordIds)..remove(movieId);
        _favoriteRecordIds = records;
      }
      _revision++;
    } on MovieServiceException catch (exception) {
      if (exception.failure == MovieServiceFailure.unauthorized) {
        _onUnauthorized?.call();
      }
      rethrow;
    } finally {
      _updatingMovieIds.remove(movieId);
      _notifyListeners();
    }
  }
}
