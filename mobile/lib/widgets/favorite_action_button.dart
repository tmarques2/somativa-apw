import 'package:material_ui/material_ui.dart';

import '../services/favorites_store.dart';
import '../services/movie_service.dart';

class FavoriteActionButton extends StatelessWidget {
  const FavoriteActionButton({
    required this.movie,
    required this.favorites,
    this.compact = false,
    super.key,
  });

  final Movie movie;
  final FavoritesStore favorites;
  final bool compact;

  Future<void> _toggle(BuildContext context) async {
    try {
      await favorites.toggle(movie.id);
    } on MovieServiceException catch (exception) {
      if (!context.mounted) return;
      final message = switch (exception.failure) {
        MovieServiceFailure.connection =>
          'Não foi possível atualizar o favorito. Verifique a conexão.',
        MovieServiceFailure.unauthorized =>
          'Sua sessão expirou. Entre novamente para continuar.',
        MovieServiceFailure.invalidResponse =>
          'A API retornou uma resposta inválida.',
        MovieServiceFailure.requestRejected =>
          'Não foi possível atualizar este favorito.',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFF3B1518),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: favorites,
      builder: (context, _) {
        final isFavorite = favorites.isFavorite(movie.id);
        final isUpdating = favorites.isUpdating(movie.id);
        final iconButton = IconButton(
          tooltip: isFavorite
              ? 'Remover ${movie.title} dos favoritos'
              : 'Adicionar ${movie.title} aos favoritos',
          onPressed: isUpdating ? null : () => _toggle(context),
          style: IconButton.styleFrom(
            foregroundColor: isFavorite
                ? const Color(0xFFFF4D67)
                : Colors.white,
            backgroundColor: const Color(0xCC08080B),
            minimumSize: Size(compact ? 42 : 48, compact ? 42 : 48),
          ),
          icon: isUpdating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
        );

        return iconButton;
      },
    );
  }
}
