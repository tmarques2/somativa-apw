import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../services/favorites_store.dart';
import '../services/movie_service.dart';
import '../services/session_storage.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'movie_details_screen.dart';
import 'movies_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    required this.accessToken,
    required this.onLogout,
    super.key,
  });

  final String accessToken;
  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final MovieService _movieService;
  late final FavoritesStore _favorites;
  List<Movie> _movies = [];
  List<Genre> _genres = [];
  bool _isLoading = true;
  bool _isRequestRunning = false;
  bool _isEndingSession = false;
  String? _errorMessage;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _movieService = MovieService();
    _favorites = FavoritesStore(
      service: _movieService,
      accessToken: widget.accessToken,
      onUnauthorized: () => unawaited(_endSession()),
    );
    unawaited(_loadCatalog());
    unawaited(_favorites.load());
  }

  @override
  void dispose() {
    _favorites.dispose();
    _movieService.close();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    if (_isRequestRunning) return;
    _isRequestRunning = true;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      late List<Movie> movies;
      late List<Genre> genres;
      await Future.wait<void>([
        _movieService.fetchMovies(widget.accessToken).then<void>((value) {
          movies = value;
        }),
        _movieService.fetchGenres(widget.accessToken).then<void>((value) {
          genres = value;
        }),
      ]);
      if (!mounted) return;
      setState(() {
        _movies = movies;
        _genres = genres;
      });
    } on MovieServiceException catch (exception) {
      if (!mounted) return;
      if (exception.failure == MovieServiceFailure.unauthorized) {
        unawaited(_endSession());
      }
      setState(() {
        _errorMessage = switch (exception.failure) {
          MovieServiceFailure.connection =>
            'Não foi possível carregar o catálogo. Verifique a conexão.',
          MovieServiceFailure.unauthorized =>
            'Sua sessão expirou. Entre novamente para continuar.',
          MovieServiceFailure.invalidResponse =>
            'A API retornou dados inválidos para o catálogo.',
          MovieServiceFailure.requestRejected =>
            'A API não conseguiu carregar o catálogo.',
        };
      });
    } finally {
      _isRequestRunning = false;
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _endSession() async {
    if (_isEndingSession) return;
    _isEndingSession = true;

    try {
      await SessionStorage().clear();
    } on PlatformException {
      if (!mounted) return;
      _isEndingSession = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível encerrar a sessão com segurança.'),
        ),
      );
      return;
    }

    if (mounted) widget.onLogout();
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
    if (index == 1) unawaited(_loadCatalog());
    if (index == 2) unawaited(_favorites.load());
  }

  void _openMovie(Movie movie) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MovieDetailsScreen(
          movie: movie,
          genres: _genres,
          favorites: _favorites,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      HomeScreen(
        movies: _movies,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        favorites: _favorites,
        onRetry: _loadCatalog,
        onOpenCatalog: () => _selectTab(1),
        onOpenMovie: _openMovie,
      ),
      MoviesScreen(
        movies: _movies,
        genres: _genres,
        favorites: _favorites,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        onRetry: _loadCatalog,
        onOpenMovie: _openMovie,
      ),
      FavoritesScreen(
        movies: _movies,
        favorites: _favorites,
        onOpenCatalog: () => _selectTab(1),
        onOpenMovie: _openMovie,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Image.asset(
          'assets/images/logo.png',
          width: 142,
          height: 38,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
        ),
        actions: [
          IconButton(
            tooltip: 'Atualizar catálogo',
            onPressed: _isLoading ? null : _loadCatalog,
            icon: const Icon(Icons.refresh),
          ),
          PopupMenuButton<String>(
            tooltip: 'Conta',
            icon: const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFE50914),
              child: Icon(Icons.person, color: Colors.white, size: 19),
            ),
            onSelected: (value) {
              if (value == 'logout') unawaited(_endSession());
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 12),
                    Text('Sair da conta'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}
