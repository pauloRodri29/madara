import 'dart:convert';

import 'madara_exception.dart';

/// Idiomas do kit i18n quando `--langs` não é passada.
const defaultLangs = ['pt-BR', 'en-US'];

/// Chaves do esquema inicial dos JSONs.
const initialKeys = ['common.confirm', 'common.cancel', 'common.close'];

/// Um idioma: código, nome no próprio idioma, bandeira e os textos do esquema
/// inicial.
class LanguageInfo {
  const LanguageInfo({
    required this.languageCode,
    required this.countryCode,
    required this.label,
    required this.flag,
    required this.initial,
    this.known = true,
  });

  final String languageCode;
  final String countryCode;

  /// Nome no próprio idioma, como aparece na escolha.
  final String label;
  final String flag;

  /// Textos de [initialKeys], na mesma ordem.
  final List<String> initial;

  /// Está na tabela interna (nome e bandeira conferidos).
  final bool known;

  /// `pt-BR`: nome do arquivo de tradução.
  String get tag => '$languageCode-$countryCode';

  /// `ptBR`: valor do enum `AppLanguage`.
  String get identifier => '$languageCode$countryCode';

  /// Linha do enum `AppLanguage`.
  String get enumLine => "  $identifier('$languageCode', '$countryCode', "
      "'${_escape(label)}', '$flag')";

  /// JSON inicial (o esquema de [initialKeys]).
  Map<String, Object?> get initialJson {
    final json = <String, Object?>{};
    for (var i = 0; i < initialKeys.length; i++) {
      setPath(json, initialKeys[i], initial[i]);
    }
    return json;
  }

  /// Texto conhecido de [key] neste idioma (só as chaves iniciais).
  String? knownText(String key) {
    if (!known) return null;
    final i = initialKeys.indexOf(key);
    return i < 0 ? null : initial[i];
  }
}

const _english = ['Confirm', 'Cancel', 'Close'];

/// Tabela interna: nome e bandeira dos idiomas mais comuns.
const languageTable = <String, (String, String, List<String>)>{
  'pt-BR': ('Português (Brasil)', '🇧🇷', ['Confirmar', 'Cancelar', 'Fechar']),
  'pt-PT': (
    'Português (Portugal)',
    '🇵🇹',
    ['Confirmar', 'Cancelar', 'Fechar']
  ),
  'en-US': ('English (US)', '🇺🇸', _english),
  'en-GB': ('English (UK)', '🇬🇧', _english),
  'es-ES': ('Español (España)', '🇪🇸', ['Confirmar', 'Cancelar', 'Cerrar']),
  'es-MX': ('Español (México)', '🇲🇽', ['Confirmar', 'Cancelar', 'Cerrar']),
  'fr-FR': ('Français (France)', '🇫🇷', ['Confirmer', 'Annuler', 'Fermer']),
  'de-DE': (
    'Deutsch (Deutschland)',
    '🇩🇪',
    ['Bestätigen', 'Abbrechen', 'Schließen']
  ),
  'it-IT': ('Italiano (Italia)', '🇮🇹', ['Conferma', 'Annulla', 'Chiudi']),
  'ja-JP': ('日本語', '🇯🇵', ['確認', 'キャンセル', '閉じる']),
  'zh-CN': ('简体中文', '🇨🇳', ['确认', '取消', '关闭']),
  'ko-KR': ('한국어', '🇰🇷', ['확인', '취소', '닫기']),
};

/// Idioma de [raw] (`pt-BR`, `pt_br`…). Fora da tabela: nome = o código,
/// bandeira 🌐 e textos com `TODO:`.
LanguageInfo languageFor(String raw) {
  final m =
      RegExp(r'^([a-zA-Z]{2,3})[-_]([a-zA-Z]{2})$').firstMatch(raw.trim());
  if (m == null) {
    throw MadaraException(
      '✗ Idioma "$raw" inválido: use idioma-PAÍS, como pt-BR ou en-US.',
    );
  }
  final language = m[1]!.toLowerCase();
  final country = m[2]!.toUpperCase();
  final tag = '$language-$country';
  final row = languageTable[tag];
  if (row == null) {
    return LanguageInfo(
      languageCode: language,
      countryCode: country,
      label: tag,
      flag: '🌐',
      initial: [for (final t in _english) 'TODO: $t'],
      known: false,
    );
  }
  return LanguageInfo(
    languageCode: language,
    countryCode: country,
    label: row.$1,
    flag: row.$2,
    initial: row.$3,
  );
}

/// Idiomas de `--langs`: valida todos e recusa repetidos. O primeiro é o
/// padrão.
List<LanguageInfo> parseLangs(List<String> raw) {
  if (raw.isEmpty) {
    throw const MadaraException('✗ --langs vazia: informe ao menos um idioma.');
  }
  final langs = raw.map(languageFor).toList();
  final seen = <String>{};
  for (final l in langs) {
    if (!seen.add(l.tag)) {
      throw MadaraException('✗ --langs repete o idioma ${l.tag}.');
    }
  }
  return langs;
}

// ── AppLanguage ──────────────────────────────────────────────────────────────

final _enumBody = RegExp(r'(enum AppLanguage \{\n)([\s\S]*?;\n)');
final _fallback = RegExp(r'(static const AppLanguage fallback = )(\w+);');

/// Troca as linhas do enum `AppLanguage` em [source] por [langs] e aponta o
/// `fallback` para o primeiro.
String renderAppLanguage(String source, List<LanguageInfo> langs) {
  if (!_enumBody.hasMatch(source) || !_fallback.hasMatch(source)) {
    throw const MadaraException(
      '✗ app_language.dart do kit i18n sem o enum AppLanguage ou o fallback '
      '(erro de desenvolvimento do madara)',
    );
  }
  final lines = [for (final l in langs) l.enumLine].join(',\n');
  return source
      .replaceFirstMapped(_enumBody, (m) => '${m[1]}$lines;\n')
      .replaceFirstMapped(
          _fallback, (m) => '${m[1]}${langs.first.identifier};');
}

/// Tag (`pt-BR`) do `fallback` declarado num `app_language.dart`, ou `null`.
String? fallbackTag(String source) {
  final id = _fallback.firstMatch(source)?[2];
  if (id == null) return null;
  final entry = RegExp(
    '^\\s*$id\\(\\s*\'([a-zA-Z]+)\',\\s*\'([a-zA-Z]+)\'',
    multiLine: true,
  ).firstMatch(source);
  return entry == null ? null : '${entry[1]}-${entry[2]}';
}

// ── JSON ─────────────────────────────────────────────────────────────────────

const _pluralForms = {'zero', 'one', 'two', 'few', 'many', 'other'};

/// Um objeto só com formas de plural (e com `other`) é **uma** chave
/// traduzida com `.plural()`, não uma seção.
bool isPlural(Object? value) =>
    value is Map &&
    value.containsKey('other') &&
    value.keys.every(_pluralForms.contains) &&
    value.values.every((v) => v is String);

/// Chaves "folha" do JSON (`common.confirm`), com o valor de cada uma.
Map<String, Object?> flattenTranslations(Map<String, Object?> json) {
  final out = <String, Object?>{};
  void visit(Map<String, Object?> section, String prefix) {
    for (final e in section.entries) {
      final key = prefix.isEmpty ? e.key : '$prefix.${e.key}';
      final v = e.value;
      if (v is Map && !isPlural(v)) {
        visit(v.cast<String, Object?>(), key);
      } else {
        out[key] = v;
      }
    }
  }

  visit(json, '');
  return out;
}

void setPath(Map<String, Object?> json, String key, Object? value) {
  final parts = key.split('.');
  var node = json;
  for (final part in parts.take(parts.length - 1)) {
    node = (node[part] ??= <String, Object?>{}) as Map<String, Object?>;
  }
  node[parts.last] = value;
}

/// JSON com as mesmas chaves de [base] e valores `TODO: <valor>`; as chaves
/// iniciais que o [lang] conhece já vêm traduzidas.
Map<String, Object?> todoTranslations(
  Map<String, Object?> base,
  LanguageInfo lang,
) {
  Object? todo(String key, Object? v) {
    if (v is String) return lang.knownText(key) ?? 'TODO: $v';
    if (v is Map) {
      return {for (final e in v.entries) '${e.key}': todo(key, e.value)};
    }
    if (v is List) return [for (final i in v) todo(key, i)];
    return v;
  }

  final out = <String, Object?>{};
  flattenTranslations(base).forEach((k, v) => setPath(out, k, todo(k, v)));
  return out;
}

String encodeJson(Map<String, Object?> json) =>
    '${const JsonEncoder.withIndent('  ').convert(json)}\n';

Map<String, Object?> decodeJson(String source, String where) {
  try {
    final v = jsonDecode(source);
    if (v is Map<String, Object?>) return v;
  } on FormatException catch (e) {
    throw MadaraException('✗ $where não é um JSON válido: ${e.message}');
  }
  throw MadaraException('✗ $where: esperado um objeto JSON.');
}

// ── AppTranslations ──────────────────────────────────────────────────────────

const _reserved = {
  'abstract', 'as', 'assert', 'async', 'await', 'base', 'break', 'case', //
  'catch', 'class', 'const', 'continue', 'covariant', 'default', 'deferred',
  'do', 'dynamic', 'else', 'enum', 'export', 'extends', 'extension',
  'external', 'factory', 'false', 'final', 'finally', 'for', 'Function', 'get',
  'hide', 'if', 'implements', 'import', 'in', 'interface', 'is', 'late',
  'library', 'mixin', 'new', 'null', 'of', 'on', 'operator', 'part',
  'required', 'rethrow', 'return', 'sealed', 'set', 'show', 'static', 'super',
  'switch', 'sync', 'this', 'throw', 'true', 'try', 'type', 'typedef', 'var',
  'void', 'when', 'while', 'with', 'yield', 'keys',
};

/// Nome do acessor de [key]: `common.confirm` → `commonConfirm`.
String accessorName(String key) {
  final parts =
      key.split(RegExp(r'[^a-zA-Z0-9]+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'key';
  final b =
      StringBuffer(parts.first[0].toLowerCase() + parts.first.substring(1));
  for (final p in parts.skip(1)) {
    b.write(p[0].toUpperCase() + p.substring(1));
  }
  var name = b.toString();
  if (RegExp(r'^[0-9]').hasMatch(name)) name = 'k$name';
  if (_reserved.contains(name)) name = '${name}Text';
  return name;
}

final _namedArg = RegExp(r'\{([a-zA-Z_][a-zA-Z0-9_]*)\}');

List<String> _namedArgs(Iterable<String> texts, {Set<String> skip = const {}}) {
  final names = <String>{};
  for (final t in texts) {
    for (final m in _namedArg.allMatches(t)) {
      if (!skip.contains(m[1])) names.add(m[1]!);
    }
  }
  return names.toList()..sort();
}

String _docText(String s) =>
    s.replaceAll('\n', ' ').replaceAll('*/', '* /').trim();

/// Resultado de [renderTranslations].
class TranslationsRender {
  const TranslationsRender(this.source, this.skipped);

  final String source;

  /// Chaves sem acessor (listas, números…), para avisar no terminal.
  final List<String> skipped;
}

/// `app_translations.dart` com um acessor por chave do JSON [json] (o do
/// idioma padrão, [tag]).
TranslationsRender renderTranslations(Map<String, Object?> json, String tag) {
  final flat = flattenTranslations(json);
  final keys = flat.keys.toList()..sort();
  final names = <String, String>{};
  final skipped = <String>[];
  final members = StringBuffer();

  for (final key in keys) {
    final value = flat[key];
    final name = accessorName(key);
    final clash = names[name];
    if (clash != null) {
      throw MadaraException(
        '✗ As chaves "$clash" e "$key" geram o mesmo acessor ($name). '
        'Renomeie uma delas no JSON.',
      );
    }
    names[name] = key;
    final k = _dartString(key);

    if (value is String) {
      final args = _namedArgs([value]);
      members.writeln('  /// ${_docText(value)}');
      if (args.isEmpty) {
        members.writeln('  static String get $name => $k.tr();');
      } else {
        final params = args.map((a) => 'required String $a').join(', ');
        final map = args.map((a) => "'$a': $a").join(', ');
        members.writeln('  static String $name({$params}) =>');
        members.writeln('      $k.tr(namedArgs: {$map});');
      }
    } else if (isPlural(value)) {
      final forms = (value as Map).cast<String, String>();
      final args = _namedArgs(forms.values, skip: {'count'});
      members.writeln('  /// ${_docText(forms['other']!)} (plural)');
      if (args.isEmpty) {
        members.writeln('  static String $name(int count) =>');
        members.writeln("      $k.plural(count, name: 'count');");
      } else {
        final params = args.map((a) => 'required String $a').join(', ');
        final map = args.map((a) => "'$a': $a").join(', ');
        members.writeln('  static String $name(int count, {$params}) =>');
        members.writeln(
            "      $k.plural(count, name: 'count', namedArgs: {$map});");
      }
    } else {
      skipped.add(key);
      continue;
    }
    members.writeln();
  }

  final b = StringBuffer()
    ..writeln(
        '// Gerado pelo madara a partir de assets/translations/$tag.json.')
    ..writeln(
        '// Depois de mudar os JSONs, rode `madara i18n sync` e substitua')
    ..writeln('// este arquivo pelo gerado em madara_kit/i18n/.')
    ..writeln("import 'package:easy_localization/easy_localization.dart';")
    ..writeln()
    ..writeln('/// Acessores tipados das traduções:')
    ..writeln('/// `Text(AppTranslations.commonConfirm)`.')
    ..writeln('abstract final class AppTranslations {')
    ..writeln(
        '  /// Todas as chaves dos JSONs (o teste do kit confere cada idioma).')
    ..writeln('  static const List<String> keys = [');
  for (final key in keys) {
    b.writeln('    ${_dartString(key)},');
  }
  b
    ..writeln('  ];')
    ..writeln()
    ..write(members.toString().trimRight())
    ..writeln()
    ..writeln('}');
  return TranslationsRender(b.toString(), skipped);
}

String _dartString(String s) =>
    "'${s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$')}'";

String _escape(String s) => s.replaceAll(r'\', r'\\').replaceAll("'", r"\'");
