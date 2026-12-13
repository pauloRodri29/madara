import 'madara_exception.dart';

/// Nome do modelo de feature em `kits/arch/feature/` (duas palavras, para
/// que cada forma seja diferente das outras).
const templateFeature = FeatureName(['sample', 'item']);

const _reserved = {
  'abstract', 'as', 'assert', 'async', 'await', 'base', 'break', 'case', //
  'catch', 'class', 'const', 'continue', 'covariant', 'default', 'deferred',
  'do', 'dynamic', 'else', 'enum', 'export', 'extends', 'extension',
  'external', 'factory', 'false', 'final', 'finally', 'for', 'function',
  'get', 'hide', 'if', 'implements', 'import', 'in', 'interface', 'is',
  'late', 'library', 'mixin', 'new', 'null', 'of', 'on', 'operator', 'part',
  'required', 'rethrow', 'return', 'sealed', 'set', 'show', 'static',
  'super', 'switch', 'sync', 'this', 'throw', 'true', 'try', 'type',
  'typedef', 'var', 'void', 'when', 'while', 'with', 'yield',
  // pastas e nomes que já existem no layout do madara
  'core', 'features', 'feature',
};

/// O nome de uma feature nas formas usadas no código.
class FeatureName {
  const FeatureName(this.words);

  /// Palavras em minúsculas (`[order, item]`).
  final List<String> words;

  /// `order_item`: pastas, arquivos e imports.
  String get snake => words.join('_');

  /// `order-item`: caminho da rota.
  String get kebab => words.join('-');

  /// `orderItem`: variáveis.
  String get camel => words.first + words.skip(1).map(_cap).join();

  /// `OrderItem`: classes.
  String get pascal => words.map(_cap).join();

  /// `Order item`: título da tela.
  String get label => [_cap(words.first), ...words.skip(1)].join(' ');

  /// Troca o nome do modelo ([templateFeature]) por este em [text].
  String apply(String text) {
    const t = templateFeature;
    return text
        .replaceAll(t.label, label)
        .replaceAll(t.pascal, pascal)
        .replaceAll(t.camel, camel)
        .replaceAll(t.snake, snake)
        .replaceAll(t.kebab, kebab);
  }

  static String _cap(String w) => w[0].toUpperCase() + w.substring(1);
}

/// Lê o nome de `madara create feature <nome>` em qualquer forma comum
/// (`order_item`, `orderItem`, `OrderItem`, `order-item`).
FeatureName featureNameFrom(String raw) {
  final trimmed = raw.trim();
  if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9_-]*$').hasMatch(trimmed)) {
    throw MadaraException(
      '✗ Nome de feature "$raw" inválido: use letras, números e _ '
      '(ex.: pedidos, order_item).',
    );
  }
  final words = trimmed
      .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => '_${m[1]}')
      .toLowerCase()
      .split(RegExp(r'[_-]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  final name = FeatureName(words);
  if (_reserved.contains(name.snake) || _reserved.contains(name.camel)) {
    throw MadaraException(
      '✗ "$raw" não pode ser nome de feature (palavra reservada do Dart ou '
      'pasta do madara).',
    );
  }
  return name;
}
