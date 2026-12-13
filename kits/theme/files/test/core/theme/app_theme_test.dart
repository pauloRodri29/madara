// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../lib/core/preferences/app_preferences.dart';
import '../../../lib/core/theme/app_theme.dart';
import '../../../lib/core/theme/theme_custom.dart';

void main() {
  group('AppTheme', () {
    test('claro e escuro levam o ThemeCustom do brilho', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();
      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.extension<ThemeCustom>(), ThemeCustom.light);
      expect(dark.extension<ThemeCustom>(), ThemeCustom.dark);
      expect(light.scaffoldBackgroundColor, ThemeCustom.light.background);
      expect(light.colorScheme.primary, ThemeCustom.light.primary);
    });

    test('fontFamily e custom chegam ao ThemeData', () {
      final custom = ThemeCustom.light.copyWith(primary: Colors.purple);
      final theme = AppTheme.light(fontFamily: 'Inter', custom: custom);
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Inter');
      expect(theme.colorScheme.primary, Colors.purple);
    });
  });

  group('AppThemeMode', () {
    test('fromName com nome desconhecido cai no padrão', () {
      expect(AppThemeMode.fromName('dark'), AppThemeMode.dark);
      expect(AppThemeMode.fromName('roxo'), AppThemeMode.fallback);
      expect(AppThemeMode.fromName(null), AppThemeMode.fallback);
    });

    test('isDark segue o sistema só no modo system', () {
      expect(AppThemeMode.system.isDark(Brightness.dark), isTrue);
      expect(AppThemeMode.light.isDark(Brightness.dark), isFalse);
      expect(AppThemeMode.dark.isDark(Brightness.light), isTrue);
    });
  });

  group('ThemeStore', () {
    test('começa no salvo, ou no padrão', () {
      expect(ThemeStore(AppPreferences.memory()).mode, AppThemeMode.fallback);
      final prefs = AppPreferences.memory({AppPrefKeys.themeMode.name: 'dark'});
      expect(ThemeStore(prefs).mode, AppThemeMode.dark);
      expect(ThemeStore(prefs).themeMode, ThemeMode.dark);
    });

    test('change troca e salva', () async {
      final prefs = AppPreferences.memory();
      final store = ThemeStore(prefs);
      await store.change(AppThemeMode.light);
      expect(store.mode, AppThemeMode.light);
      expect(store.themeMode, ThemeMode.light);
      expect(prefs.get(AppPrefKeys.themeMode), 'light');
      expect(ThemeStore(prefs).mode, AppThemeMode.light);
    });
  });
}
