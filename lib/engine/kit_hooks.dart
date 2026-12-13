import 'dart:io';

import 'package:path/path.dart' as p;

import 'feature.dart';
import 'i18n.dart';
import 'kit_generator.dart';
import 'madara_exception.dart';

/// Passo extra de geração de um kit (`generator:` no `kit.yaml`), para o que
/// não cabe em token: arquivos que dependem de uma opção do `create`.
abstract class KitHook {
  const KitHook();

  /// Confere as opções antes de qualquer escrita (erro = `MadaraException`).
  void check(CreateOptions o);

  /// Roda em `madara_kit/<kit>/` depois de copiar `files/` e a variante, e
  /// antes dos tokens. Devolve avisos (terminal e README do kit).
  List<String> apply(Directory dest, CreateOptions o);

  /// Ajusta o `doc.md` antes de virar o README do kit.
  String doc(String doc, CreateOptions o) => doc;
}

/// Geradores conhecidos, pelo nome usado no `kit.yaml` (o `feature` é usado
/// só pelo `madara create feature`).
const kitHooks = <String, KitHook>{
  'i18n': I18nKitHook(),
  'feature': FeatureKitHook(),
};

/// `madara create feature <nome>`: o modelo de `kits/arch/feature/` com o
/// nome trocado nos caminhos e no conteúdo.
class FeatureKitHook extends KitHook {
  const FeatureKitHook();

  FeatureName _name(CreateOptions o) {
    final raw = o.feature;
    if (raw == null) {
      throw const MadaraException(
          '✗ Informe o nome da feature: madara create feature <nome>');
    }
    return featureNameFrom(raw);
  }

  @override
  void check(CreateOptions o) => _name(o);

  @override
  List<String> apply(Directory dest, CreateOptions o) {
    final name = _name(o);
    final files = dest.listSync(recursive: true).whereType<File>().toList();
    final contents = {
      for (final f in files)
        name.apply(
                p.posix.joinAll(p.split(p.relative(f.path, from: dest.path)))):
            name.apply(f.readAsStringSync()),
    };
    for (final child in dest.listSync()) {
      child.deleteSync(recursive: true);
    }
    contents.forEach((rel, content) {
      final f = File(p.join(dest.path, p.joinAll(rel.split('/'))));
      f.parent.createSync(recursive: true);
      f.writeAsStringSync(content);
    });
    return const [];
  }

  @override
  String doc(String doc, CreateOptions o) => _name(o).apply(doc);
}

/// Kit i18n: um JSON por idioma de `--langs`, as linhas do `AppLanguage` e o
/// `AppTranslations` a partir do JSON do idioma padrão (o primeiro).
class I18nKitHook extends KitHook {
  const I18nKitHook();

  static const languageFile = 'lib/core/localization/app_language.dart';
  static const translationsFile = 'lib/core/localization/app_translations.dart';
  static const translationsDir = 'assets/translations';

  @override
  void check(CreateOptions o) => parseLangs(o.langs ?? defaultLangs);

  @override
  List<String> apply(Directory dest, CreateOptions o) {
    final langs = parseLangs(o.langs ?? defaultLangs);

    final language = File(p.join(dest.path, languageFile));
    language.writeAsStringSync(
        renderAppLanguage(language.readAsStringSync(), langs));

    final dir = Directory(p.join(dest.path, translationsDir));
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    for (final l in langs) {
      File(p.join(dir.path, '${l.tag}.json'))
          .writeAsStringSync(encodeJson(l.initialJson));
    }

    File(p.join(dest.path, translationsFile)).writeAsStringSync(
        renderTranslations(langs.first.initialJson, langs.first.tag).source);

    return [
      for (final l in langs.where((l) => !l.known))
        '${l.tag} não está na tabela do madara: ajuste o nome e a bandeira em '
            '$languageFile e os textos "TODO:" em $translationsDir/${l.tag}.json.',
    ];
  }
}
