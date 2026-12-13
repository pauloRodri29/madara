import 'dart:math' as math;

import 'package:flutter/animation.dart';

import '../animation_speed.dart';
import '../app_config_animation.dart';
import '../app_curves.dart';
import '../rotation_direction.dart';

class RotationConfig extends AppConfigAnimation {
  const RotationConfig({
    super.speed,
    super.curve,
    super.delay,
    this.direction = RotationDirection.up,
    this.fullTurns = 0,
  });

  const RotationConfig.fullTurn({bool clockwise = true})
      : direction = RotationDirection.up,
        fullTurns = clockwise ? 1 : -1,
        super(
          speed: AnimationSpeed.emphasis,
          curve: AppCurves.standard,
        );

  factory RotationConfig.when(
    bool condition, {
    RotationDirection whenTrue = RotationDirection.up,
    RotationDirection whenFalse = RotationDirection.down,
    AnimationSpeed speed = AnimationSpeed.normal,
    Curve curve = AppCurves.standard,
  }) {
    return RotationConfig(
      direction: condition ? whenTrue : whenFalse,
      speed: speed,
      curve: curve,
    );
  }

  final RotationDirection direction;
  final int fullTurns;

  double get turns => direction.turns + fullTurns;

  double get radians => turns * 2 * math.pi;

  const RotationConfig.expandArrow(bool isExpanded)
      : direction = isExpanded ? RotationDirection.up : RotationDirection.down,
        fullTurns = 0,
        super();
}
