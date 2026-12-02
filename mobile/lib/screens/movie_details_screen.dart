import 'package:material_ui/material_ui.dart';

import '../services/favorites_store.dart';
import '../services/movie_service.dart';
import '../widgets/favorite_action_button.dart';
import '../widgets/movie_poster.dart';

class MovieDetailsScreen extends StatelessWidget {
  const MovieDetailsScreen({
    required this.movie,
    required this.genres,
    required this.favorites,
    super.key,
  });

  final Movie movie;
  final List<Genre> genres;
  final FavoritesStore favorites;

  @override
  Widget build(BuildContext context) {
    final movieGenres = genres
        .where((genre) => movie.genreIds.contains(genre.id))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF08080B),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 390,
            backgroundColor: const Color(0xFF08080B),
            foregroundColor: Colors.white,
            title: const Text('Detalhes do filme'),
            flexibleSpace: FlexibleSpaceBar(
              background: _MovieHero(movie: movie, favorites: favorites),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: movieGenres.isEmpty
                        ? [const _GenrePill(label: 'Gênero não informado')]
                        : movieGenres
                              .map((genre) => _GenrePill(label: genre.name))
                              .toList(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: _MovieFact(
                          icon: Icons.calendar_month_outlined,
                          label: 'Ano',
                          value: '${movie.year}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MovieFact(
                          icon: Icons.schedule_rounded,
                          label: 'Duração',
                          value: '${movie.durationMinutes} min',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MovieFact(
                          icon: Icons.star_rounded,
                          label: 'Avaliação',
                          value: movie.rating.toStringAsFixed(1),
                          iconColor: const Color(0xFFFFC857),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Sinopse',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.synopsis.isEmpty
                        ? 'Sinopse não disponível.'
                        : movie.synopsis,
                    style: const TextStyle(
                      color: Color(0xFFD0D0D3),
                      height: 1.65,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Voltar ao catálogo'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MovieHero extends StatelessWidget {
  const _MovieHero({required this.movie, required this.favorites});

  final Movie movie;
  final FavoritesStore favorites;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        MoviePoster(path: movie.poster, title: movie.title),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x9908080B), Color(0x2208080B), Color(0xFF08080B)],
              stops: [0, 0.38, 1],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 68,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FILME',
                style: TextStyle(
                  color: Color(0xFFFF555D),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                movie.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 30,
                  height: 1.06,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 14,
          bottom: 28,
          child: FavoriteActionButton(movie: movie, favorites: favorites),
        ),
      ],
    );
  }
}

class _GenrePill extends StatelessWidget {
  const _GenrePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24),
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFFE0E0E2), fontSize: 12),
        ),
      ),
    );
  }
}

class _MovieFact extends StatelessWidget {
  const _MovieFact({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor = const Color(0xFFFF555D),
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 86),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF141418),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 7),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFFAAAAAF), fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
