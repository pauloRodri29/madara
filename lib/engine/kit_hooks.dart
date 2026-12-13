import 'dart:io';

import 'package:path/path.dart' as p;

import 'i18n.dart';
import 'kit_generator.dart';

/// Passo extra de geração de um kit (`generator:` no `kit.yaml`), para o que
/// não cabe em token: arquivos que dependem de uma opção do `create`.
abstract interface class KitHook {
  /// Confere as opções antes de qualquer escrita (erro = `MadaraException`).
  void check(CreateOptions o);

  /// Roda em `madara_kit/<kit>/` depois de copiar `files/` e a variante, e
  /// antes dos tokens. Devolve avisos (terminal e README do kit).
  List<String> apply(Directory dest, CreateOptions o);
}

/// Geradores conhecidos, pelo nome usado no `kit.yaml`.
const kitHooks = <String, KitHook>{'i18n': I18nKitHook()};

/// Kit i18n: um JSON por idioma de `--langs`, as linhas do `AppLanguage` e o
/// `AppTranslations` a partir do JSON do idioma padrão (o primeiro).
class I18nKitHook implements KitHook {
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
