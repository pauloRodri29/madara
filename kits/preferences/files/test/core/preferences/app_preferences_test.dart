// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/preferences/app_preferences.dart';

void main() {
  const count = PrefKey<int>('count', 0);
  const enabled = PrefKey<bool>('enabled', false);
  const tags = PrefKey<List<String>>('tags', []);

  test('sem valor salvo, devolve o padrão', () {
    final prefs = AppPreferences.memory();
    expect(prefs.get(count), 0);
    expect(prefs.get(AppPrefKeys.themeMode), 'system');
    expect(prefs.has(count), isFalse);
  });

  test('set grava e get lê com o tipo da chave', () async {
    final prefs = AppPreferences.memory();
    await prefs.set(count, 3);
    await prefs.set(enabled, true);
    await prefs.set(tags, ['a', 'b']);
    expect(prefs.get(count), 3);
    expect(prefs.get(enabled), isTrue);
    expect(prefs.get(tags), ['a', 'b']);
    expect(prefs.has(count), isTrue);
  });

  test('valor salvo com outro tipo cai no padrão', () {
    final prefs = AppPreferences.memory({'count': 'três'});
    expect(prefs.get(count), 0);
  });

  test('lista salva sem tipo (como o Hive devolve) vira List<String>', () {
    final prefs = AppPreferences.memory({
      'tags': <Object>['a', 'b'],
    });
    expect(prefs.get(tags), ['a', 'b']);
  });

  test('remove e clear voltam ao padrão', () async {
    final prefs = AppPreferences.memory({'count': 5, 'enabled': true});
    await prefs.remove(count);
    expect(prefs.get(count), 0);
    expect(prefs.get(enabled), isTrue);
    await prefs.clear();
    expect(prefs.get(enabled), isFalse);
  });

  test('AppPrefKeys não repete nomes', () {
    final names = AppPrefKeys.all.map((k) => k.name).toList();
    expect(names.toSet().length, names.length);
  });
}
