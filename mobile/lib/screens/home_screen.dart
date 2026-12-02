import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/favorites_store.dart';
import '../services/movie_service.dart';
import '../widgets/favorite_action_button.dart';
import '../widgets/movie_poster.dart';

const _bannerByPoster = {
  'poster-batman.jpg': 'banner-batman.jpg',
  'poster_malevola.jpg': 'banner_malevola.jpg',
  'poster_matrix.svg': 'matrix.jpg',
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.movies,
    required this.isLoading,
    required this.errorMessage,
    required this.favorites,
    required this.onRetry,
    required this.onOpenCatalog,
    required this.onOpenMovie,
    super.key,
  });

  final List<Movie> movies;
  final bool isLoading;
  final String? errorMessage;
  final FavoritesStore favorites;
  final Future<void> Function() onRetry;
  final VoidCallback onOpenCatalog;
  final ValueChanged<Movie> onOpenMovie;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageController = PageController();
  Timer? _autoplayTimer;
  int _activeIndex = 0;

  List<Movie> get _bannerMovies {
    final moviesWithBanners = widget.movies
        .where((movie) => _bannerByPoster.containsKey(_filename(movie.poster)))
        .toList();
    return moviesWithBanners.length > 1
        ? moviesWithBanners
        : widget.movies.take(3).toList();
  }

  @override
  void initState() {
    super.initState();
    _startAutoplay();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.movies.length != widget.movies.length) {
      _activeIndex = 0;
      if (_pageController.hasClients) _pageController.jumpToPage(0);
      _startAutoplay();
    }
  }

  @override
  void dispose() {
    _autoplayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoplay() {
    _autoplayTimer?.cancel();
    if (_bannerMovies.length < 2) return;
    _autoplayTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_pageController.hasClients) return;
      final nextIndex = (_activeIndex + 1) % _bannerMovies.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading && widget.movies.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.errorMessage != null && widget.movies.isEmpty) {
      return _LoadError(message: widget.errorMessage!, onRetry: widget.onRetry);
    }
    if (widget.movies.isEmpty) {
      return const Center(child: Text('Nenhum filme encontrado.'));
    }

    final bannerMovies = _bannerMovies;
    final bannerHeight = (MediaQuery.sizeOf(context).height * 0.52)
        .clamp(360.0, 480.0)
        .toDouble();

    return RefreshIndicator(
      onRefresh: widget.onRetry,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
        children: [
          SizedBox(
            height: bannerHeight,
            child: _MovieCarousel(
              movies: bannerMovies,
              pageController: _pageController,
              activeIndex: _activeIndex,
              favorites: widget.favorites,
              onPageChanged: (index) => setState(() => _activeIndex = index),
              onSelectPage: _goToPage,
              onOpenMovie: widget.onOpenMovie,
              onOpenCatalog: widget.onOpenCatalog,
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Em destaque',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenCatalog,
                  child: const Text('Ver catálogo'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 245,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.movies.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, index) {
                final movie = widget.movies[index];
                return _FeaturedPoster(
                  movie: movie,
                  favorites: widget.favorites,
                  onTap: () => widget.onOpenMovie(movie),
                );
              },
            ),
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: 20),
            _InlineError(
              message: widget.errorMessage!,
              onRetry: widget.onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

class _MovieCarousel extends StatelessWidget {
  const _MovieCarousel({
    required this.movies,
    required this.pageController,
    required this.activeIndex,
    required this.favorites,
    required this.onPageChanged,
    required this.onSelectPage,
    required this.onOpenMovie,
    required this.onOpenCatalog,
  });

  final List<Movie> movies;
  final PageController pageController;
  final int activeIndex;
  final FavoritesStore favorites;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onSelectPage;
  final ValueChanged<Movie> onOpenMovie;
  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: pageController,
            itemCount: movies.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return _MovieBannerSlide(
                movie: movie,
                favorites: favorites,
                bannerPath:
                    _bannerByPoster[_filename(movie.poster)] ?? movie.poster,
                onOpenMovie: onOpenMovie,
                onOpenCatalog: onOpenCatalog,
              );
            },
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 6,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _CarouselArrow(
                  icon: Icons.chevron_left,
                  label: 'Banner anterior',
                  onPressed: () {
                    final previous =
                        (activeIndex - 1 + movies.length) % movies.length;
                    onSelectPage(previous);
                  },
                ),
                for (var index = 0; index < movies.length; index++)
                  Semantics(
                    button: true,
                    label: 'Ir para banner ${index + 1}',
                    selected: activeIndex == index,
                    child: GestureDetector(
                      onTap: () => onSelectPage(index),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 8,
                        ),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: activeIndex == index ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: activeIndex == index
                                ? const Color(0xFFE50914)
                                : Colors.white54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                _CarouselArrow(
                  icon: Icons.chevron_right,
                  label: 'Próximo banner',
                  onPressed: () =>
                      onSelectPage((activeIndex + 1) % movies.length),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieBannerSlide extends StatelessWidget {
  const _MovieBannerSlide({
    required this.movie,
    required this.favorites,
    required this.bannerPath,
    required this.onOpenMovie,
    required this.onOpenCatalog,
  });

  final Movie movie;
  final FavoritesStore favorites;
  final String bannerPath;
  final ValueChanged<Movie> onOpenMovie;
  final VoidCallback onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MoviePoster(path: bannerPath, title: movie.title),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, 0.36, 1],
              colors: [Color(0x3308080B), Color(0x4408080B), Color(0xF208080B)],
            ),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: FavoriteActionButton(
            movie: movie,
            favorites: favorites,
            compact: true,
          ),
        ),
        Positioned(
          left: 22,
          right: 22,
          bottom: 48,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SUA PRÓXIMA SESSÃO',
                style: TextStyle(
                  color: Color(0xFFFF555D),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                movie.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                movie.synopsis,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFFD0D0D3),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${movie.year}'),
                  Text('${movie.durationMinutes} min'),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFC857),
                        size: 18,
                      ),
                      const SizedBox(width: 3),
                      Text(movie.rating.toStringAsFixed(1)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 9,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () => onOpenMovie(movie),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Ver detalhes'),
                  ),
                  OutlinedButton(
                    onPressed: onOpenCatalog,
                    child: const Text('Explorar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CarouselArrow extends StatelessWidget {
  const _CarouselArrow({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.black45,
          minimumSize: const Size(38, 42),
        ),
        icon: Icon(icon, size: 28),
      ),
    );
  }
}

class _FeaturedPoster extends StatelessWidget {
  const _FeaturedPoster({
    required this.movie,
    required this.favorites,
    required this.onTap,
  });

  final Movie movie;
  final FavoritesStore favorites;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 138,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Material(
              color: const Color(0xFF202026),
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MoviePoster(path: movie.poster, title: movie.title),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: FavoriteActionButton(
                        movie: movie,
                        favorites: favorites,
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            movie.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            '${movie.year} · ★ ${movie.rating.toStringAsFixed(1)}',
            style: const TextStyle(color: Color(0xFFAAAAAF), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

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

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Colors.orangeAccent),
          ),
        ),
        TextButton(
          onPressed: () => onRetry(),
          child: const Text('Tentar novamente'),
        ),
      ],
    );
  }
}

String _filename(String path) => path.trim().split('/').last;
