import 'package:flutter/widgets.dart';
import 'package:mobx/mobx.dart';

import '../preferences/app_preferences.dart';
import 'app_language.dart';

part 'language_store.g.dart';

/// Idioma escolhido, salvo nas preferências. Gerência de estado: MobX;
/// escute com `Observer`. Gere o `.g.dart` com
/// `dart run build_runner build -d`.
///
/// O store só guarda a escolha; quem troca o texto na tela é o
/// `EasyLocalization`: depois de [change], chame `context.setLocale(...)`.
class LanguageStore = LanguageStoreBase with _$LanguageStore;

abstract class LanguageStoreBase with Store {
  LanguageStoreBase(this._prefs)
      : language = AppLanguage.fromTag(_prefs.get(AppPrefKeys.language)) ??
            AppLanguage.fallback;

  final AppPreferences _prefs;

  @observable
  AppLanguage language;

  /// Para o `EasyLocalization(startLocale: ...)`.
  @computed
  Locale get locale => language.locale;

  @action
  Future<void> change(AppLanguage language) async {
    if (language == this.language) return;
    this.language = language;
    await _prefs.set(AppPrefKeys.language, language.tag);
  }
}
