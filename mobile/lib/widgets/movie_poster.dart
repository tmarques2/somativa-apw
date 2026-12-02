import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MoviePoster extends StatelessWidget {
  const MoviePoster({
    required this.path,
    required this.title,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String path;
  final String title;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final trimmedPath = path.trim();
    if (trimmedPath.startsWith('https://') ||
        trimmedPath.startsWith('http://')) {
      return Image.network(
        trimmedPath,
        fit: fit,
        semanticLabel: 'Pôster de $title',
        errorBuilder: (_, _, _) => _fallback(),
      );
    }

    final filename = trimmedPath.split('/').last;
    if (filename.isEmpty) return _fallback();

    final assetPath = 'assets/images/$filename';
    if (filename.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        assetPath,
        fit: fit,
        semanticsLabel: 'Pôster de $title',
        placeholderBuilder: (_) => _fallback(),
      );
    }

    return Image.asset(
      assetPath,
      fit: fit,
      semanticLabel: 'Pôster de $title',
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFF202026)),
      child: const Center(
        child: Icon(Icons.movie_outlined, color: Color(0xFF77777D), size: 42),
      ),
    );
  }
}
