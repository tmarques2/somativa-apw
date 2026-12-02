import 'package:material_ui/material_ui.dart';

import '../services/favorites_store.dart';
import '../services/movie_service.dart';
import '../widgets/movie_card.dart';

class MoviesScreen extends StatefulWidget {
  const MoviesScreen({
    required this.movies,
    required this.genres,
    required this.favorites,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.onOpenMovie,
    super.key,
  });

  final List<Movie> movies;
  final List<Genre> genres;
  final FavoritesStore favorites;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRetry;
  final ValueChanged<Movie> onOpenMovie;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  final _searchController = TextEditingController();
  String _searchTerm = '';
  int? _activeGenreId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Movie> get _filteredMovies {
    final normalizedSearch = _searchTerm.trim().toLowerCase();
    return widget.movies.where((movie) {
      final matchesSearch =
          normalizedSearch.isEmpty ||
          movie.title.toLowerCase().contains(normalizedSearch);
      final matchesGenre =
          _activeGenreId == null || movie.genreIds.contains(_activeGenreId);
      return matchesSearch && matchesGenre;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.movies.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.errorMessage != null && widget.movies.isEmpty) {
      return _CatalogError(
        message: widget.errorMessage!,
        onRetry: widget.onRetry,
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRetry,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columnCount = constraints.maxWidth >= 1000
              ? 5
              : constraints.maxWidth >= 720
              ? 4
              : constraints.maxWidth >= 480
              ? 3
              : 2;

          return CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              if (widget.errorMessage != null)
                SliverToBoxAdapter(
                  child: _CatalogInlineError(
                    message: widget.errorMessage!,
                    onRetry: widget.onRetry,
                  ),
                ),
              if (_filteredMovies.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyCatalog(
                    hasFilters:
                        _searchTerm.isNotEmpty || _activeGenreId != null,
                    onClear: () {
                      _searchController.clear();
                      setState(() {
                        _searchTerm = '';
                        _activeGenreId = null;
                      });
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final movie = _filteredMovies[index];
                      return MovieCard(
                        movie: movie,
                        favorites: widget.favorites,
                        onTap: () => widget.onOpenMovie(movie),
                      );
                    }, childCount: _filteredMovies.length),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columnCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 18,
                      childAspectRatio: 0.62,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DESCUBRA SUA PRÓXIMA HISTÓRIA',
            style: TextStyle(
              color: Color(0xFFFF555D),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Catálogo',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchTerm = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Buscar filmes',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchTerm.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Limpar busca',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchTerm = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _GenreChip(
                  label: 'Todos',
                  isSelected: _activeGenreId == null,
                  onSelected: () => setState(() => _activeGenreId = null),
                ),
                for (final genre in widget.genres)
                  _GenreChip(
                    label: genre.name,
                    isSelected: _activeGenreId == genre.id,
                    onSelected: () => setState(() => _activeGenreId = genre.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${_filteredMovies.length} ${_filteredMovies.length == 1 ? 'filme' : 'filmes'}',
            style: const TextStyle(color: Color(0xFFAAAAAF), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        selectedColor: const Color(0xFFE50914),
        backgroundColor: const Color(0xFF242429),
        labelStyle: TextStyle(
          color: Colors.white,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 12,
        ),
        side: BorderSide.none,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
    );
  }
}

class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => onRetry(),
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogInlineError extends StatelessWidget {
  const _CatalogInlineError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: MaterialBanner(
        content: Text(message),
        leading: const Icon(Icons.warning_amber_rounded),
        actions: [
          TextButton(
            onPressed: () => onRetry(),
            child: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({required this.hasFilters, required this.onClear});

  final bool hasFilters;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.local_movies_outlined,
              color: Color(0xFF77777D),
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              hasFilters
                  ? 'Nenhum filme encontrado.'
                  : 'O catálogo está vazio.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (hasFilters) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: onClear,
                child: const Text('Limpar filtros'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
