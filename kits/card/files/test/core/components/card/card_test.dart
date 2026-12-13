// Testes colados em test/core/components/card/: importam o kit por caminho
// relativo, sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../lib/core/components/card/card.dart';
import '../../../../lib/core/theme/colors.dart';

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

BoxDecoration _decoration(WidgetTester tester) {
  final container = tester.widget<AnimatedContainer>(find
      .descendant(of: find.byType(AppCard), matching: find.byType(AnimatedContainer))
      .first);
  return container.decoration! as BoxDecoration;
}

void main() {
  test('estado a partir da interação', () {
    expect(AppCardState.from(selected: false), AppCardState.normal);
    expect(AppCardState.from(selected: true), AppCardState.selected);
    expect(AppCardState.from(selected: false, dragging: true),
        AppCardState.dragging);
    expect(AppCardState.from(selected: true, dragging: true),
        AppCardState.selectedDragging);
  });

  testWidgets('selecionado usa borda no tom e fundo suave', (tester) async {
    await tester.pumpWidget(_app(const AppCard(
      selected: true,
      tone: AppTone.warning,
      child: Text('x'),
    )));
    final d = _decoration(tester);
    final theme = ThemeCustom.light;
    expect((d.border! as Border).top.color, theme.warning);
    expect(d.color, AppCardColors.surface(theme, AppCardState.selected, tone: AppTone.warning));
  });

  testWidgets('normal usa superfície e borda do tema; onTap funciona',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(AppCard(onTap: () => taps++, child: const Text('x'))));
    final d = _decoration(tester);
    expect(d.color, ThemeCustom.light.surface);
    expect((d.border! as Border).top.color, ThemeCustom.light.border);
    await tester.tap(find.text('x'));
    expect(taps, 1);
  });

  testWidgets('expanded esconde o conteúdo inativo dos toques', (tester) async {
    var taps = 0;
    Widget build(bool active) => _app(AnimatedCard.expanded(
          isActive: active,
          visibleChild: const Text('título'),
          hiddenChild: TextButton(
              onPressed: () => taps++, child: const Text('oculto')),
        ));

    await tester.pumpWidget(build(false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('oculto'), warnIfMissed: false);
    expect(taps, 0);

    await tester.pumpWidget(build(true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('oculto'));
    expect(taps, 1);
  });

  testWidgets('size anima para a escala ativa', (tester) async {
    await tester.pumpWidget(_app(const AnimatedCard.size(
        isActive: true, activeScale: 1.5, child: Text('x'))));
    expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1.5);
  });
}
