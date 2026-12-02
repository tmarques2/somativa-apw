import 'package:material_ui/material_ui.dart';

import '../services/favorites_store.dart';
import '../services/movie_service.dart';
import 'favorite_action_button.dart';
import 'movie_poster.dart';

class MovieCard extends StatelessWidget {
  const MovieCard({
    required this.movie,
    required this.favorites,
    required this.onTap,
    super.key,
  });

  final Movie movie;
  final FavoritesStore favorites;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF17171C),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MoviePoster(path: movie.poster, title: movie.title),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.35, 0.65, 1],
                  colors: [
                    Color(0x0008080B),
                    Color(0xAA08080B),
                    Color(0xF208080B),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: FavoriteActionButton(
                movie: movie,
                favorites: favorites,
                compact: true,
              ),
            ),
            Positioned(
              left: 12,
              right: 10,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Text(
                        '${movie.year}',
                        style: const TextStyle(
                          color: Color(0xFFDDDDDF),
                          fontSize: 11,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.star_rounded,
                        color: Color(0xFFFFC857),
                        size: 15,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        movie.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
