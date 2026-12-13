// Teste do app inteiro (kit arch, gerência: nenhuma). Substitui o
// widget_test.dart do `flutter create`.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/app.dart';
import '../lib/core/di/injection.dart';

Future<void> _signIn(WidgetTester tester, String password) async {
  await tester.enterText(find.byKey(const Key('auth.email')), 'ana@x.com');
  await tester.enterText(find.byKey(const Key('auth.password')), password);
  await tester.tap(find.byKey(const Key('auth.submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('entra, vê os itens e sai', (tester) async {
    await tester.pumpWidget(App(dependencies: AppDependencies()));
    await tester.pumpAndSettle();

    await _signIn(tester, '1234');
    expect(find.text('Primeiro item'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home.signOut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth.submit')), findsOneWidget);
  });

  testWidgets('senha recusada mostra o erro e fica no login', (tester) async {
    await tester.pumpWidget(App(dependencies: AppDependencies()));
    await tester.pumpAndSettle();

    await _signIn(tester, '12');
    expect(find.byKey(const Key('auth.error')), findsOneWidget);
    expect(find.text('Primeiro item'), findsNothing);
  });
}
