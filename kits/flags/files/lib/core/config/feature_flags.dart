import 'package:flutter/foundation.dart';

/// Funcionalidades em teste: ficam no código, mas só ligam quando pedidas.
///
/// ## Ligar em dev
/// Passe os nomes (o `name` do enum) separados por vírgula:
/// ```
/// flutter run --dart-define=FEATURES=novoCheckout
/// flutter run --dart-define=FEATURES=novoCheckout,outraFeature
/// flutter run --dart-define=FEATURES=all   // liga todas
/// ```
/// Build sem o define (ex.: release do pipeline) = tudo que não está
/// `released` fica desligado.
///
/// ## Nova feature
/// 1. Adicione um valor aqui com `released: false`.
/// 2. No ponto do código: `if (FeatureFlags.isEnabled(AppFeature.x)) ...`.
///
/// ## Aprovada
/// Troque para `released: true` (liga para todos). Quando estiver estável,
/// remova o valor e os `if` que o usam.
enum AppFeature {
  /// Exemplo. Troque pelas features do seu app.
  example(released: false);

  const AppFeature({required this.released});

  /// Aprovada: ligada para todos, independente do `FEATURES`.
  final bool released;
}

abstract final class FeatureFlags {
  static const _define = String.fromEnvironment('FEATURES');

  static Set<String> _requested = parse(_define);

  /// Nomes pedidos em [value] (`"a, b"` → `{a, b}`).
  static Set<String> parse(String value) =>
      value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toSet();

  /// Nomes pedidos no `--dart-define=FEATURES` (ou por [debugSet]).
  static Set<String> get requested => _requested;

  static bool isEnabled(AppFeature feature) =>
      feature.released ||
      _requested.contains('all') ||
      _requested.contains(feature.name);

  /// Nomes pedidos que não existem no enum (erro de digitação no define).
  static Set<String> get unknown {
    final known = {for (final f in AppFeature.values) f.name, 'all'};
    return _requested.difference(known);
  }

  /// Imprime o estado de cada feature. Chame uma vez na abertura, em dev.
  static void logStatus() {
    for (final f in AppFeature.values) {
      debugPrint(
          'FeatureFlags ${f.name}: ${isEnabled(f) ? 'LIGADA' : 'desligada'}');
    }
    if (unknown.isNotEmpty) {
      debugPrint('FeatureFlags: nomes desconhecidos (ignorados): $unknown');
    }
  }

  /// Só para testes: troca os nomes pedidos (`null` volta ao define).
  @visibleForTesting
  static void debugSet(Set<String>? names) =>
      _requested = names ?? parse(_define);
}
