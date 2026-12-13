// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/config/feature_flags.dart';

void main() {
  tearDown(() => FeatureFlags.debugSet(null));

  test('sem FEATURES, só as liberadas ligam', () {
    FeatureFlags.debugSet({});
    for (final f in AppFeature.values) {
      expect(FeatureFlags.isEnabled(f), f.released, reason: f.name);
    }
  });

  test('nome pedido liga a feature', () {
    FeatureFlags.debugSet({AppFeature.example.name});
    expect(FeatureFlags.isEnabled(AppFeature.example), isTrue);
  });

  test('all liga todas', () {
    FeatureFlags.debugSet({'all'});
    expect(AppFeature.values.every(FeatureFlags.isEnabled), isTrue);
  });

  test('parse separa por vírgula e ignora espaços e vazios', () {
    expect(FeatureFlags.parse(' a, b ,,c '), {'a', 'b', 'c'});
    expect(FeatureFlags.parse(''), isEmpty);
  });

  test('unknown aponta nomes que não estão no enum', () {
    FeatureFlags.debugSet({'example', 'exmple', 'all'});
    expect(FeatureFlags.unknown, {'exmple'});
  });
}
