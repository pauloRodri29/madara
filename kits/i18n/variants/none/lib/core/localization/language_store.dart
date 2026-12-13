import 'package:flutter/widgets.dart';

import '../preferences/app_preferences.dart';
import 'app_language.dart';

/// Idioma escolhido, salvo nas preferências. Gerência de estado: nenhuma
/// (`ChangeNotifier`); escute com `ListenableBuilder`.
///
/// O store só guarda a escolha; quem troca o texto na tela é o
/// `EasyLocalization`: depois de [change], chame `context.setLocale(...)`.
class LanguageStore extends ChangeNotifier {
  LanguageStore(this._prefs)
      : _language = AppLanguage.fromTag(_prefs.get(AppPrefKeys.language)) ??
            AppLanguage.fallback;

  final AppPreferences _prefs;
  AppLanguage _language;

  AppLanguage get language => _language;

  /// Para o `EasyLocalization(startLocale: ...)`.
  Locale get locale => _language.locale;

  Future<void> change(AppLanguage language) async {
    if (language == _language) return;
    _language = language;
    notifyListeners();
    await _prefs.set(AppPrefKeys.language, language.tag);
  }
}
