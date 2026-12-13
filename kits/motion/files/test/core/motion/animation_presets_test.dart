// Testes colados em test/core/motion/: importam o kit por caminho relativo,
// sem depender do nome do pacote do app.
// ignore_for_file: avoid_relative_lib_imports

import '../../../lib/core/motion/presets/fade_config.dart';
import '../../../lib/core/motion/presets/scale_config.dart';
import '../../../lib/core/motion/presets/slide_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('presets scale e fade invertem os limites quando inativos', () {
    final scale = ScaleConfig.when(false);
    final fade = FadeConfig.when(false);

    expect(scale.from, 1.2);
    expect(scale.to, 1.0);
    expect(fade.from, 1.0);
    expect(fade.to, 0.0);
  });

  test('slide fromLeft usa offset negativo no eixo horizontal', () {
    const config = SlideConfig.fromLeft();

    expect(config.offset, const Offset(-1, 0));
  });
}
