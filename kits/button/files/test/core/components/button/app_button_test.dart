// Testes colados em test/core/components/button/: importam o kit por caminho
// relativo, sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../lib/core/components/button/button.dart';
import '../../../../lib/core/theme/colors.dart';

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

BoxDecoration _decorationOf(WidgetTester tester) {
  final container = tester.widget<Container>(find
      .descendant(of: find.byType(AppButton), matching: find.byType(Container))
      .first);
  return container.decoration! as BoxDecoration;
}

void main() {
  test('merge aplica só os campos não nulos', () {
    final style = AppButtonStyle.primary.merge(const AppButtonStyle(height: 40));
    expect(style.height, 40);
    expect(style.tone, AppTone.primary);
    expect(style.variant, AppButtonVariant.filled);
  });

  testWidgets('text chama onTap e pinta no tom', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(AppButton.text(
      label: 'Salvar',
      style: AppButtonStyle.danger,
      onTap: () => taps++,
    )));
    await tester.tap(find.text('Salvar'));
    expect(taps, 1);
    expect(_decorationOf(tester).color, ThemeCustom.light.danger);
  });

  testWidgets('loading mostra indicador e bloqueia o toque', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(AppButton.text(
      label: 'Salvar',
      loading: true,
      onTap: () => taps++,
    )));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Salvar'), findsNothing);
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });

  testWidgets('selected aplica o selectedStyle', (tester) async {
    await tester.pumpWidget(_app(const AppButton.iconText(
      label: 'Filtro',
      icon: AppButtonIcon.material(Icons.filter_list),
      style: AppButtonStyle.field,
      selected: true,
    )));
    expect(_decorationOf(tester).color, AppTone.primary.soft(ThemeCustom.light));
  });

  testWidgets('icon aceita builder com cor e tamanho do estilo', (tester) async {
    Color? gotColor;
    double? gotSize;
    await tester.pumpWidget(_app(AppButton.icon(
      icon: AppButtonIcon.builder((color, size) {
        gotColor = color;
        gotSize = size;
        return const Placeholder();
      }),
      style: const AppButtonStyle.soft(AppTone.danger).copyWith(iconSize: 20),
    )));
    expect(gotColor, ThemeCustom.light.danger);
    expect(gotSize, 20);
  });

  testWidgets('field mostra rótulo e valor', (tester) async {
    await tester.pumpWidget(_app(const SizedBox(
      width: 400,
      child: AppButton.field(label: 'Idioma', value: 'Português'),
    )));
    expect(find.text('Idioma'), findsOneWidget);
    expect(find.text('Português'), findsOneWidget);
  });

  testWidgets('back sem onTap fecha a rota atual', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => const Scaffold(body: AppButton.back()),
            )),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(AppButton), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(AppButton), findsNothing);
  });
}
