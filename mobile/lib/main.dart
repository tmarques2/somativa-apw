import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentRed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
