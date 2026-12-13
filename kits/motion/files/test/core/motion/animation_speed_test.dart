// Testes colados em test/core/motion/: importam o kit por caminho relativo,
// sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import '../../../lib/core/motion/app_motion.dart';
import '../../../lib/core/motion/animation_speed.dart';
import '../../../lib/core/motion/rotation_direction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('define durações para cada velocidade', () {
    expect(AnimationSpeed.fast.duration, const Duration(milliseconds: 150));
    expect(AnimationSpeed.normal.duration, const Duration(milliseconds: 250));
    expect(AnimationSpeed.slow.duration, const Duration(milliseconds: 400));
    expect(
      AnimationSpeed.emphasis.duration,
      const Duration(milliseconds: 600),
    );
  });

  test('a escala global multiplica todas as durações', () {
    addTearDown(() => AppMotion.scale = 1);

    AppMotion.scale = 2;
    expect(AnimationSpeed.normal.duration, const Duration(milliseconds: 500));
    expect(AppMotion.expand.duration, const Duration(milliseconds: 500));
    expect(AnimationSpeed.normal.base, const Duration(milliseconds: 250));
  });

  test('a escala nunca chega a zero', () {
    addTearDown(() => AppMotion.scale = 1);

    AppMotion.scale = 0;
    expect(AnimationSpeed.fast.duration, greaterThan(Duration.zero));
  });

  test('retorna a direção oposta', () {
    expect(
      RotationDirection.values.map((direction) => direction.opposite),
      [
        RotationDirection.down,
        RotationDirection.left,
        RotationDirection.up,
        RotationDirection.right,
      ],
    );
  });
}
