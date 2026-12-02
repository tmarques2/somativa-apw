import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/screens/login_screen.dart';
import 'package:mobile/screens/home_screen.dart';
import 'package:mobile/screens/movies_screen.dart';
import 'package:mobile/screens/registration_screen.dart';
import 'package:mobile/services/favorites_store.dart';
import 'package:mobile/services/movie_service.dart';

void _ignoreAccessToken(String _) {}

void main() {
  testWidgets('shows the THAIFLIX login and validates empty fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(onAuthenticated: _ignoreAccessToken)),
    );

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pumpAndSettle();

    expect(find.text('Informe seu usuário.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
  });

  testWidgets('registration screen validates required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegistrationScreen()));

    await tester.tap(find.byKey(const Key('registration-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Informe seu usuário.'), findsOneWidget);
    expect(find.text('Informe seu email.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
  });

  testWidgets('catalog searches and filters movies by genre', (
    WidgetTester tester,
  ) async {
    final service = MovieService(
      client: MockClient((_) async => http.Response('[]', 200)),
      baseUrl: 'https://example.test/api/',
    );
    final favorites = FavoritesStore(
      service: service,
      accessToken: 'test-token',
    );
    final movies = [
      const Movie(
        id: 1,
        title: 'Interestelar',
        synopsis: 'Uma equipe parte em busca de um novo lar.',
        year: 2014,
        durationMinutes: 169,
        rating: 8.7,
        poster: 'interstelar-poster.jpg',
        genreIds: [1],
      ),
      const Movie(
        id: 2,
        title: 'Duna',
        synopsis: 'Um jovem herdeiro enfrenta intrigas políticas.',
        year: 2021,
        durationMinutes: 155,
        rating: 8,
        poster: 'poster-duna.jpg',
        genreIds: [2],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MoviesScreen(
            movies: movies,
            genres: const [
              Genre(id: 1, name: 'Drama'),
              Genre(id: 2, name: 'Ficção científica'),
            ],
            favorites: favorites,
            isLoading: false,
            errorMessage: null,
            onRetry: () async {},
            onOpenMovie: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Interestelar'), findsOneWidget);
    expect(find.text('Duna'), findsOneWidget);
    await tester.tap(find.text('Drama'));
    await tester.pumpAndSettle();

    expect(find.text('Interestelar'), findsOneWidget);
    expect(find.text('Duna'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Interestelar');
    await tester.pumpAndSettle();
    expect(find.text('Interestelar'), findsNWidgets(2));

    favorites.dispose();
    service.close();
  });

  testWidgets('home displays the movie banner carousel controls', (
    WidgetTester tester,
  ) async {
    final service = MovieService(
      client: MockClient((_) async => http.Response('[]', 200)),
      baseUrl: 'https://example.test/api/',
    );
    final favorites = FavoritesStore(
      service: service,
      accessToken: 'test-token',
    );
    const movies = [
      Movie(
        id: 1,
        title: 'Batman: O Cavaleiro das Trevas',
        synopsis: 'Um vigilante protege Gotham.',
        year: 2008,
        durationMinutes: 152,
        rating: 9,
        poster: 'poster-batman.jpg',
        genreIds: [1],
      ),
      Movie(
        id: 2,
        title: 'Malévola',
        synopsis: 'Uma guardiã protege um reino mágico.',
        year: 2014,
        durationMinutes: 97,
        rating: 6.9,
        poster: 'poster_malevola.jpg',
        genreIds: [2],
      ),
      Movie(
        id: 3,
        title: 'The Matrix',
        synopsis: 'A realidade esconde uma simulação.',
        year: 1999,
        durationMinutes: 136,
        rating: 8.7,
        poster: 'poster_matrix.svg',
        genreIds: [3],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeScreen(
            movies: movies,
            isLoading: false,
            errorMessage: null,
            favorites: favorites,
            onRetry: () async {},
            onOpenCatalog: () {},
            onOpenMovie: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(PageView), findsOneWidget);
    expect(find.byTooltip('Banner anterior'), findsOneWidget);
    expect(find.byTooltip('Próximo banner'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    favorites.dispose();
    service.close();
  });
}
