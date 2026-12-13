// Testes colados em test/core/motion/: importam o kit por caminho relativo,
// sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import '../../../lib/core/motion/app_config_animation.dart';
import '../../../lib/core/motion/animation_speed.dart';
import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('soma o delay à duração para obter a duração total', () {
    const config = AppConfigAnimation(
      delay: Duration(milliseconds: 125),
    );

    expect(config.duration, const Duration(milliseconds: 250));
    expect(config.totalDuration, const Duration(milliseconds: 375));
  });

  test('copyWith mantém valores não alterados', () {
    const config = AppConfigAnimation(
      delay: Duration(milliseconds: 125),
    );

    final updatedConfig = config.copyWith(
      speed: AnimationSpeed.fast,
      curve: Curves.bounceIn,
    );

    expect(updatedConfig.speed, AnimationSpeed.fast);
    expect(updatedConfig.curve, Curves.bounceIn);
    expect(updatedConfig.delay, config.delay);
  });
}
