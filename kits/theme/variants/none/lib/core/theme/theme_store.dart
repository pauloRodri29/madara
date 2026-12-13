import 'package:flutter/material.dart';

import '../preferences/app_preferences.dart';
import 'app_theme_mode.dart';

/// Tema escolhido, salvo nas preferências. Gerência de estado: nenhuma
/// (`ChangeNotifier`); escute com `ListenableBuilder`.
class ThemeStore extends ChangeNotifier {
  ThemeStore(this._prefs)
      : _mode = AppThemeMode.fromName(_prefs.get(AppPrefKeys.themeMode));

  final AppPreferences _prefs;
  AppThemeMode _mode;

  AppThemeMode get mode => _mode;

  /// Para o `MaterialApp(themeMode: ...)`.
  ThemeMode get themeMode => _mode.themeMode;

  Future<void> change(AppThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _prefs.set(AppPrefKeys.themeMode, mode.name);
  }
}
