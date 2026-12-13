// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/localization/app_language.dart';

/// Formas de plural do easy_localization. Um objeto só com elas (e com
/// `other`) é UMA chave traduzida com `.plural()`, não uma seção.
const _pluralForms = {'zero', 'one', 'two', 'few', 'many', 'other'};

bool _isPlural(Map<String, dynamic> value) =>
    value.containsKey('other') &&
    value.keys.every(_pluralForms.contains) &&
    value.values.every((v) => v is String);

/// Esquema do JSON: chave → tipo (as formas de plural fazem parte dele).
Map<String, String> _schema(Map<String, dynamic> json) {
  final out = <String, String>{};
  void visit(Map<String, dynamic> section, String prefix) {
    for (final e in section.entries) {
      final key = prefix.isEmpty ? e.key : '$prefix.${e.key}';
      final v = e.value;
      if (v is Map<String, dynamic> && _isPlural(v)) {
        out[key] = 'plural(${(v.keys.toList()..sort()).join(',')})';
      } else if (v is Map<String, dynamic>) {
        visit(v, key);
      } else {
        out[key] = v is List ? 'list' : v.runtimeType.toString();
      }
    }
  }

  visit(json, '');
  return out;
}

Map<String, dynamic> _read(AppLanguage l) {
  final file = File('${AppLanguage.translationsPath}/${l.tag}.json');
  expect(file.existsSync(), isTrue,
      reason: '${l.tag}: falta ${file.path} (idioma no AppLanguage sem json)');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  test('todo idioma do AppLanguage tem json com o mesmo esquema', () {
    final reference = _schema(_read(AppLanguage.fallback));
    for (final l in AppLanguage.values) {
      expect(_schema(_read(l)), equals(reference), reason: l.tag);
    }
  });

  test('AppTranslations.keys é o esquema do idioma padrão', () {
    final reference = _schema(_read(AppLanguage.fallback));
    expect(AppTranslations.keys.toSet(), equals(reference.keys.toSet()));
    expect(AppTranslations.keys.length, AppTranslations.keys.toSet().length);
  });

  test('tags e locales do catálogo', () {
    expect(AppLanguage.fromTag(AppLanguage.fallback.tag), AppLanguage.fallback);
    expect(AppLanguage.fromTag('xx-XX'), isNull);
    expect(AppLanguage.locales.length, AppLanguage.values.length);
    for (final l in AppLanguage.values) {
      expect(AppLanguage.fromLocale(l.locale), l);
    }
  });
}
