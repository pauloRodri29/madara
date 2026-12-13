import 'package:flutter/widgets.dart';

export 'app_translations.dart';
export 'language_store.dart';

/// Catálogo dos idiomas do app.
///
/// Adicionar um idioma = 1 linha aqui + o arquivo
/// `assets/translations/<tag>.json` (`madara i18n add-lang <tag>` gera os
/// dois). O teste `app_translations_test` lê este enum, então idioma sem
/// json quebra o teste.
enum AppLanguage {
  ptBR('pt', 'BR', 'Português (Brasil)', '🇧🇷'),
  enUS('en', 'US', 'English (US)', '🇺🇸');

  const AppLanguage(this.languageCode, this.countryCode, this.label, this.flag);

  final String languageCode;
  final String countryCode;

  /// Nome no próprio idioma, como aparece na escolha.
  final String label;
  final String flag;

  /// Idioma inicial e de reserva quando falta tradução.
  static const AppLanguage fallback = ptBR;

  /// Pasta dos JSONs, para o `EasyLocalization(path: ...)`.
  static const String translationsPath = 'assets/translations';

  Locale get locale => Locale(languageCode, countryCode);

  /// Nome do arquivo de tradução, sem extensão (`pt-BR`).
  String get tag => '$languageCode-$countryCode';

  /// Todos os locales, para o `supportedLocales` do `EasyLocalization`.
  static List<Locale> get locales => [for (final l in values) l.locale];

  /// Idioma do [locale], ou `null` se ele não está no catálogo.
  static AppLanguage? fromLocale(Locale? locale) {
    if (locale == null) return null;
    for (final l in values) {
      if (l.languageCode == locale.languageCode &&
          l.countryCode == locale.countryCode) {
        return l;
      }
    }
    return null;
  }

  /// Idioma de [tag] (`pt-BR`), ou `null` se não está no catálogo.
  static AppLanguage? fromTag(String? tag) {
    for (final l in values) {
      if (l.tag == tag) return l;
    }
    return null;
  }
}
