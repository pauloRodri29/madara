import '../app_config_animation.dart';

class FadeConfig extends AppConfigAnimation {
  const FadeConfig({
    super.speed,
    super.curve,
    super.delay,
    this.from = 0,
    this.to = 1,
  });

  factory FadeConfig.when(bool condition) {
    return condition ? const FadeConfig() : const FadeConfig(from: 1, to: 0);
  }

  final double from;
  final double to;
}
