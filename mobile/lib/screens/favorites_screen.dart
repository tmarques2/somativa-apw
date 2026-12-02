import 'package:material_ui/material_ui.dart';

import '../services/favorites_store.dart';
import '../services/movie_service.dart';
import '../widgets/movie_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    required this.movies,
    required this.favorites,
    required this.onOpenCatalog,
    required this.onOpenMovie,
    super.key,
  });

  final List<Movie> movies;
  final FavoritesStore favorites;
  final VoidCallback onOpenCatalog;
  final ValueChanged<Movie> onOpenMovie;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: favorites,
      builder: (context, _) {
        final favoriteMovies = movies
            .where((movie) => favorites.isFavorite(movie.id))
            .toList();

        if (favorites.isLoading && favorites.movieIds.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (favorites.errorMessage != null && favoriteMovies.isEmpty) {
          return _FavoritesError(
            message: favorites.errorMessage!,
            onRetry: favorites.load,
          );
        }

        if (favoriteMovies.isEmpty) {
          return _EmptyFavorites(onOpenCatalog: onOpenCatalog);
        }

        return RefreshIndicator(
          onRefresh: favorites.load,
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
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MINHA COLEÇÃO',
                            style: TextStyle(
                              color: Color(0xFFFF555D),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Seus favoritos',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${favoriteMovies.length} ${favoriteMovies.length == 1 ? 'filme salvo' : 'filmes salvos'}',
                            style: const TextStyle(
                              color: Color(0xFFAAAAAF),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (favorites.errorMessage != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: MaterialBanner(
                          content: Text(favorites.errorMessage!),
                          leading: const Icon(Icons.warning_amber_rounded),
                          actions: [
                            TextButton(
                              onPressed: favorites.load,
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final movie = favoriteMovies[index];
                        return MovieCard(
                          movie: movie,
                          favorites: favorites,
                          onTap: () => onOpenMovie(movie),
                        );
                      }, childCount: favoriteMovies.length),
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
      },
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites({required this.onOpenCatalog});

  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border,
              color: Color(0xFFE50914),
              size: 52,
            ),
            const SizedBox(height: 16),
            const Text(
              'Sua lista ainda está vazia',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Toque no coração de um pôster para guardar aqui os filmes que você quer assistir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFAAAAAF), height: 1.5),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onOpenCatalog,
              child: const Text('Explorar catálogo'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesError extends StatelessWidget {
  const _FavoritesError({required this.message, required this.onRetry});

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
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
