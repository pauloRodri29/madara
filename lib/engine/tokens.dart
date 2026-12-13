import 'dart:io';

import 'package:path/path.dart' as p;

import 'kit.dart';
import 'madara_exception.dart';

/// Flags de token aceitas pelo `create`.
const tokenFlags = [
  'primary',
  'info',
  'success',
  'confirmed',
  'warning',
  'danger',
  'critical',
  'font',
  'radius',
];

/// Converte o valor da flag para o texto que entra no arquivo.
String formatTokenValue(TokenSpec spec, String raw) {
  switch (spec.format) {
    case TokenFormat.color:
      final hex = raw.trim().replaceFirst('#', '');
      if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) {
        throw MadaraException(
          '✗ --${spec.flag} "$raw" inválido: use "#RRGGBB".',
        );
      }
      return '0xFF${hex.toUpperCase()}';
    case TokenFormat.number:
      final n = num.tryParse(raw.trim());
      if (n == null || n < 0) {
        throw MadaraException(
            '✗ --${spec.flag} "$raw" inválido: use um número.');
      }
      return n is int || n == n.roundToDouble() ? '${n.toInt()}' : '$n';
    case TokenFormat.string:
      // O valor entra dentro de uma string Dart ('...').
      final value = raw.trim();
      if (value.isEmpty || RegExp(r'''['"\\$\n\r]''').hasMatch(value)) {
        throw MadaraException(
          '✗ --${spec.flag} "$raw" inválido: use um nome sem aspas, \\ ou \$ '
          '(ex.: --${spec.flag} Inter).',
        );
      }
      return value;
  }
}

/// Quantas vezes [placeholder] aparece em [content].
int countOccurrences(String content, String placeholder) {
  if (placeholder.isEmpty) return 0;
  var count = 0;
  var i = content.indexOf(placeholder);
  while (i >= 0) {
    count++;
    i = content.indexOf(placeholder, i + placeholder.length);
  }
  return count;
}

/// Confere que todo token de [kit] aponta para um arquivo existente em
/// `files/` e que o placeholder aparece **exatamente uma vez**. Devolve os
/// problemas (vazio = ok).
List<String> validateKitTokens(Kit kit) {
  final problems = <String>[];
  for (final spec in kit.tokens.values) {
    final file = File(p.join(kit.filesDir.path, spec.file));
    if (!file.existsSync()) {
      problems.add('${kit.name}: token ${spec.flag} aponta para ${spec.file}, '
          'que não existe');
      continue;
    }
    final n = countOccurrences(file.readAsStringSync(), spec.placeholder);
    if (n != 1) {
      problems.add('${kit.name}: token ${spec.flag} tem o placeholder '
          '"${spec.placeholder}" $n vez(es) em ${spec.file} (esperado 1)');
    }
  }
  return problems;
}

/// Aplica [spec] em [content]; erro se o placeholder não aparece uma vez.
String applyToken(String content, TokenSpec spec, String value, String kit) {
  final n = countOccurrences(content, spec.placeholder);
  if (n != 1) {
    throw MadaraException(
      '✗ Kit $kit: token ${spec.flag} tem o placeholder "${spec.placeholder}" '
      '$n vez(es) em ${spec.file} (esperado 1; erro de desenvolvimento do madara)',
    );
  }
  return content.replaceFirst(spec.placeholder, value);
}
