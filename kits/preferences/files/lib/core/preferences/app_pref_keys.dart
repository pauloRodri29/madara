import 'pref_key.dart';

/// Registro central das chaves de preferência do app.
///
/// Regra: nenhum nome de chave como string solta no código; sempre
/// `AppPrefKeys.<chave>`. Chave que deixou de ser usada continua aqui
/// (comentada como legado) para o nome não ser reaproveitado.
abstract final class AppPrefKeys {
  /// Tema escolhido (`AppThemeMode.name`), kit theme.
  static const themeMode = PrefKey<String>('theme_mode', 'system');

  /// Fonte escolhida (`AppFont.name`), kit font.
  static const font = PrefKey<String>('font', '');

  /// Idioma escolhido (`AppLanguage.tag`, ex.: `pt-BR`), kit i18n. Vazio =
  /// o idioma padrão do app.
  static const language = PrefKey<String>('language', '');

  /// Todas, para conferir nomes repetidos (teste do kit).
  static const List<PrefKey<Object>> all = [themeMode, font, language];
}
