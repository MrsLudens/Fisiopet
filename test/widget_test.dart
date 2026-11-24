import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fisiopet/data/app_store.dart';
import 'package:fisiopet/main.dart';

void main() {
  testWidgets('Navega da tela inicial até o login', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final preferences = await SharedPreferences.getInstance();
    final store = AppStore(preferences);

    await tester.pumpWidget(
      FisioPetApp(store: store),
    );

    expect(find.text('FisioPet'), findsOneWidget);
    expect(find.text('Começar'), findsOneWidget);

    await tester.tap(find.text('Começar'));
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo ao FisioPet!'), findsOneWidget);
    expect(find.text('Registrar'), findsOneWidget);

    await tester.ensureVisible(find.text('Entrar'));
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(TextFormField, 'E-mail'),
      findsOneWidget,
    );

    expect(
      find.widgetWithText(TextFormField, 'Senha'),
      findsOneWidget,
    );

    expect(find.text('Explorar demonstração'), findsOneWidget);
  });
}