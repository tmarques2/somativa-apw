import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/main.dart';

void main() {
  testWidgets('shows the THAIFLIX login and validates empty fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MangeFlixApp());

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);

    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pumpAndSettle();

    expect(find.text('Informe seu usuário.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
  });
}
