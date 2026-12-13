import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../preferences/app_preferences.dart';
import 'app_theme_mode.dart';

/// Tema escolhido, salvo nas preferências. Gerência de estado: GetX; escute
/// com `Obx`.
class ThemeStore extends GetxController {
  ThemeStore(this._prefs)
      : _mode = AppThemeMode.fromName(_prefs.get(AppPrefKeys.themeMode)).obs;

  final AppPreferences _prefs;
  final Rx<AppThemeMode> _mode;

  AppThemeMode get mode => _mode.value;

  /// Para o `MaterialApp(themeMode: ...)`.
  ThemeMode get themeMode => mode.themeMode;

  Future<void> change(AppThemeMode mode) async {
    if (mode == _mode.value) return;
    _mode.value = mode;
    await _prefs.set(AppPrefKeys.themeMode, mode.name);
  }
}
