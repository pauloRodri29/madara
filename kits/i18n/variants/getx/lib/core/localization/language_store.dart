import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../preferences/app_preferences.dart';
import 'app_language.dart';

/// Idioma escolhido, salvo nas preferências. Gerência de estado: GetX;
/// escute com `Obx`.
///
/// O store só guarda a escolha; quem troca o texto na tela é o
/// `EasyLocalization`: depois de [change], chame `context.setLocale(...)`.
class LanguageStore extends GetxController {
  LanguageStore(this._prefs)
      : _language = (AppLanguage.fromTag(_prefs.get(AppPrefKeys.language)) ??
                AppLanguage.fallback)
            .obs;

  final AppPreferences _prefs;
  final Rx<AppLanguage> _language;

  AppLanguage get language => _language.value;

  /// Para o `EasyLocalization(startLocale: ...)`.
  Locale get locale => language.locale;

  Future<void> change(AppLanguage language) async {
    if (language == _language.value) return;
    _language.value = language;
    await _prefs.set(AppPrefKeys.language, language.tag);
  }
}
