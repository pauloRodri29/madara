// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/font/app_font.dart';
import '../../../lib/core/preferences/app_preferences.dart';

void main() {
  test('fromName com nome desconhecido cai no padrão', () {
    expect(AppFont.fromName('system'), AppFont.system);
    expect(AppFont.fromName(''), AppFont.fallback);
    expect(AppFont.fromName('comic'), AppFont.fallback);
  });

  test('brand usa a família do app; system, a da plataforma', () {
    expect(AppFont.brand.family, appFontFamily);
    expect(AppFont.system.family, isNull);
    expect(AppFont.system.label, 'Sistema');
  });

  test('FontStore começa no salvo, ou no padrão', () {
    expect(FontStore(AppPreferences.memory()).font, AppFont.fallback);
    final prefs = AppPreferences.memory({AppPrefKeys.font.name: 'system'});
    expect(FontStore(prefs).font, AppFont.system);
    expect(FontStore(prefs).family, isNull);
  });

  test('FontStore.change troca e salva', () async {
    final prefs = AppPreferences.memory();
    final store = FontStore(prefs);
    await store.change(AppFont.system);
    expect(store.font, AppFont.system);
    expect(prefs.get(AppPrefKeys.font), 'system');
    expect(FontStore(prefs).font, AppFont.system);
  });
}
