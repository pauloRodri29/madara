import 'package:flutter/animation.dart';

import 'animation_speed.dart';
import 'app_curves.dart';

class AppConfigAnimation {
  const AppConfigAnimation({
    this.speed = AnimationSpeed.normal,
    this.curve = AppCurves.standard,
    this.delay = Duration.zero,
  });

  final AnimationSpeed speed;
  final Curve curve;
  final Duration delay;

  Duration get duration => speed.duration;

  Duration get totalDuration => delay + duration;

  AppConfigAnimation copyWith({
    AnimationSpeed? speed,
    Curve? curve,
    Duration? delay,
  }) {
    return AppConfigAnimation(
      speed: speed ?? this.speed,
      curve: curve ?? this.curve,
      delay: delay ?? this.delay,
    );
  }
}
