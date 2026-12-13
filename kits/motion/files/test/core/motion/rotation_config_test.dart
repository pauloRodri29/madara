// Testes colados em test/core/motion/: importam o kit por caminho relativo,
// sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import 'dart:math' as math;

import '../../../lib/core/motion/presets/rotation_config.dart';
import '../../../lib/core/motion/rotation_direction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('usa os turns da direção left', () {
    const config = RotationConfig(direction: RotationDirection.left);

    expect(config.turns, 0.75);
  });

  test('fullTurn anti-horário produz turns negativos', () {
    const config = RotationConfig.fullTurn(clockwise: false);

    expect(config.turns, -1);
  });

  test('converte turns para radianos', () {
    const config = RotationConfig(direction: RotationDirection.left);

    expect(config.radians, closeTo(0.75 * 2 * math.pi, 0.000001));
  });

  test('expandArrow aberto usa a direção up', () {
    const config = RotationConfig.expandArrow(true);

    expect(config.direction, RotationDirection.up);
  });
}
