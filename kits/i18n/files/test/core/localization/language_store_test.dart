// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/localization/app_language.dart';
import '../../../lib/core/preferences/app_preferences.dart';

void main() {
  test('começa no salvo, ou no padrão', () {
    expect(
        LanguageStore(AppPreferences.memory()).language, AppLanguage.fallback);
    final last = AppLanguage.values.last;
    final prefs = AppPreferences.memory({AppPrefKeys.language.name: last.tag});
    expect(LanguageStore(prefs).language, last);
    expect(LanguageStore(prefs).locale, last.locale);
  });

  test('idioma salvo que saiu do catálogo cai no padrão', () {
    final prefs = AppPreferences.memory({AppPrefKeys.language.name: 'xx-XX'});
    expect(LanguageStore(prefs).language, AppLanguage.fallback);
  });

  test('change troca e salva', () async {
    final prefs = AppPreferences.memory();
    final store = LanguageStore(prefs);
    final last = AppLanguage.values.last;
    await store.change(last);
    expect(store.language, last);
    expect(prefs.get(AppPrefKeys.language), last.tag);
    expect(LanguageStore(prefs).language, last);
  });
}
