import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fisiopet/data/app_store.dart';
import 'package:fisiopet/main.dart';

void main() {
  testWidgets(
    'Navega da abertura até o formulário de login',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      final preferences =
          await SharedPreferences.getInstance();

      final store = AppStore(preferences);
      addTearDown(store.dispose);

      await tester.pumpWidget(
        FisioPetApp(store: store),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.bySemanticsLabel('Começar'),
      );

      await tester.pumpAndSettle();

      expect(find.text('Criar Conta'), findsOneWidget);

      await tester.ensureVisible(find.text('Login'));
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(
        find.widgetWithText(TextFormField, 'E-mail'),
        findsOneWidget,
      );

      expect(
        find.widgetWithText(TextFormField, 'Senha'),
        findsOneWidget,
      );

      expect(
        find.text('Explorar demonstração'),
        findsOneWidget,
      );
    },
  );
}