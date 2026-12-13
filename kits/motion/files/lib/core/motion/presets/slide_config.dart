import 'dart:ui';

import '../app_config_animation.dart';

class SlideConfig extends AppConfigAnimation {
  const SlideConfig({
    super.speed,
    super.curve,
    super.delay,
    this.offset = Offset.zero,
  });

  const SlideConfig.fromLeft({
    super.speed,
    super.curve,
    super.delay,
  }) : offset = const Offset(-1, 0);

  const SlideConfig.fromRight({
    super.speed,
    super.curve,
    super.delay,
  }) : offset = const Offset(1, 0);

  const SlideConfig.fromTop({
    super.speed,
    super.curve,
    super.delay,
  }) : offset = const Offset(0, -1);

  const SlideConfig.fromBottom({
    super.speed,
    super.curve,
    super.delay,
  }) : offset = const Offset(0, 1);

  final Offset offset;
}
