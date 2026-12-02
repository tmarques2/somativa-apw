import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens/main_shell.dart';
import 'screens/login_screen.dart';
import 'services/session_storage.dart';

void main() {
  runApp(const MangeFlixApp());
}

class MangeFlixApp extends StatelessWidget {
  const MangeFlixApp({super.key});

  @override
  Widget build(BuildContext context) {
    const accentRed = Color(0xFFE50914);

    return MaterialApp(
      title: 'THAIFLIX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF08080B),
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: accentRed,
              brightness: Brightness.dark,
            ).copyWith(
              surface: const Color(0xFF111115),
              primary: accentRed,
              secondary: const Color(0xFFFF555D),
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF08080B),
          foregroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white.withValues(alpha: 0.06),
          labelStyle: const TextStyle(color: Color(0xFFD0D0D3)),
          hintStyle: const TextStyle(color: Color(0xFF77777D)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white24),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white24),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: accentRed, width: 1.4),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: accentRed,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF111115),
          indicatorColor: accentRed.withValues(alpha: 0.18),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? Colors.white
                  : const Color(0xFFAAAAAF),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _accessToken;
  String? _restoreError;
  bool _isRestoring = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    setState(() {
      _isRestoring = true;
      _restoreError = null;
    });

    try {
      _accessToken = await SessionStorage().readAccessToken();
    } on PlatformException {
      _restoreError = 'Não foi possível recuperar sua sessão com segurança.';
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  void _onAuthenticated(String accessToken) {
    setState(() => _accessToken = accessToken);
  }

  void _onLogout() {
    setState(() => _accessToken = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_isRestoring) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_restoreError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_restoreError!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _restoreSession,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final accessToken = _accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      return LoginScreen(onAuthenticated: _onAuthenticated);
    }
    return MainShell(accessToken: accessToken, onLogout: _onLogout);
  }
}
