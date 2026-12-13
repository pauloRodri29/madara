import '../app_config_animation.dart';

class ScaleConfig extends AppConfigAnimation {
  const ScaleConfig({
    super.speed,
    super.curve,
    super.delay,
    this.from = 1.0,
    this.to = 1.2,
  });

  factory ScaleConfig.when(bool condition) {
    return condition
        ? const ScaleConfig()
        : const ScaleConfig(from: 1.2, to: 1.0);
  }

  final double from;
  final double to;
}
