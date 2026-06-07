// Smoke test do app Sentinela: garante que os temas (claro/escuro) constroem
// e que um Scaffold basico renderiza sem erros.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sentinela/core/theme/app_theme.dart';

void main() {
  testWidgets('Temas claro/escuro constroem e renderizam um Scaffold',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const Scaffold(body: Center(child: Text('Sentinela'))),
      ),
    );

    expect(find.text('Sentinela'), findsOneWidget);
  });
}
