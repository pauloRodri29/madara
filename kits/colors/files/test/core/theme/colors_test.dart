// Testes colados em test/core/theme/: importam o kit por caminho relativo,
// sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/theme/colors.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('status têm contraste de pelo menos 4.5:1 com texto branco', () {
    for (final tone in [
      AppTone.info,
      AppTone.success,
      AppTone.confirmed,
      AppTone.warning,
      AppTone.danger,
      AppTone.critical,
    ]) {
      final color = tone.color(ThemeCustom.light);
      expect(
        _contrast(color, tone.onColor(ThemeCustom.light)),
        greaterThanOrEqualTo(4.5),
        reason: tone.name,
      );
    }
  });

  test('texto principal tem contraste com o fundo nos dois temas', () {
    for (final t in [ThemeCustom.light, ThemeCustom.dark]) {
      expect(_contrast(t.text, t.background), greaterThanOrEqualTo(7));
      expect(_contrast(t.hint, t.background), greaterThanOrEqualTo(4.5));
    }
  });

  test('raios derivam do padrão', () {
    expect(AppRadius.sm, closeTo(AppRadius.md * 2 / 3, 0.001));
    expect(AppRadius.lg, closeTo(AppRadius.md * 4 / 3, 0.001));
  });

  test('fundo suave é a cor com 15% de opacidade', () {
    final soft = AppTone.danger.soft(ThemeCustom.light);
    expect(soft.a, closeTo(0.15, 0.01));
  });

  test('lerp e copyWith', () {
    final mid = ThemeCustom.light.lerp(ThemeCustom.dark, 0.5);
    expect(mid.background, isNot(ThemeCustom.light.background));
    expect(ThemeCustom.light.copyWith(primary: Colors.pink).primary,
        Colors.pink);
  });

  testWidgets('of usa a extensão registrada ou cai no padrão pelo brilho',
      (tester) async {
    late ThemeCustom fromDark;
    late ThemeCustom registered;
    final custom = ThemeCustom.light.copyWith(primary: Colors.pink);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(brightness: Brightness.dark),
      home: Builder(builder: (context) {
        fromDark = ThemeCustom.of(context);
        return const SizedBox();
      }),
    ));
    expect(fromDark.background, ThemeCustom.dark.background);

    await tester.pumpWidget(Theme(
      data: ThemeData(extensions: [custom]),
      child: Builder(builder: (context) {
        registered = ThemeCustom.of(context);
        return const SizedBox();
      }),
    ));
    expect(registered.primary, Colors.pink);
  });
}
