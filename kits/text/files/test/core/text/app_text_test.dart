// Testes colados em test/core/text/: importam o kit por caminho relativo,
// sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/text/text.dart';
import '../../../lib/core/theme/colors.dart';

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  test('*trecho* vira negrito sem os asteriscos', () {
    final spans = AppText.boldSpans('Total de *3 itens* hoje', const TextStyle());
    expect(spans.map((s) => s.text), ['Total de ', '3 itens', ' hoje']);
    expect(spans[1].style?.fontWeight, AppFontWeight.bold);
    expect(spans[0].style, isNull);
  });

  test('asterisco sem par fica como texto', () {
    final spans = AppText.boldSpans('5 * 3', const TextStyle());
    expect(spans.map((s) => s.text).join(), '5 * 3');
  });

  testWidgets('papéis usam tamanho e cor do tema', (tester) async {
    await tester.pumpWidget(_app(const Column(children: [
      AppText.title('Título'),
      AppText.subtitle('Sub'),
      AppText.caption('Leg'),
    ])));

    TextStyle styleOf(String s) => tester.widget<Text>(find.text(s)).style!;
    expect(styleOf('Título').fontSize, AppFontSize.display);
    expect(styleOf('Título').fontWeight, AppFontWeight.bold);
    expect(styleOf('Título').color, ThemeCustom.light.text);
    expect(styleOf('Sub').color, ThemeCustom.light.hint);
    expect(styleOf('Leg').fontSize, AppFontSize.sm);
    expect(tester.widget<Text>(find.text('Título')).maxLines, 2);
  });

  testWidgets('ajustes da chamada vencem o papel', (tester) async {
    await tester.pumpWidget(_app(const AppText.body('x',
        color: Colors.pink, fontSize: 30, boldMarkup: false)));
    final style = tester.widget<Text>(find.text('x')).style!;
    expect(style.color, Colors.pink);
    expect(style.fontSize, 30);
  });

  testWidgets('com markup usa Text.rich', (tester) async {
    await tester.pumpWidget(_app(const AppText.body('a *b* c')));
    expect(find.text('a b c', findRichText: true), findsOneWidget);
  });
}
