import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';

import '../preferences/app_preferences.dart';
import 'app_theme_mode.dart';

part 'theme_store.g.dart';

/// Tema escolhido, salvo nas preferências. Gerência de estado: MobX; escute
/// com `Observer`. Gere o `.g.dart` com `dart run build_runner build -d`.
class ThemeStore = ThemeStoreBase with _$ThemeStore;

abstract class ThemeStoreBase with Store {
  ThemeStoreBase(this._prefs)
      : mode = AppThemeMode.fromName(_prefs.get(AppPrefKeys.themeMode));

  final AppPreferences _prefs;

  @observable
  AppThemeMode mode;

  /// Para o `MaterialApp(themeMode: ...)`.
  @computed
  ThemeMode get themeMode => mode.themeMode;

  @action
  Future<void> change(AppThemeMode mode) async {
    if (mode == this.mode) return;
    this.mode = mode;
    await _prefs.set(AppPrefKeys.themeMode, mode.name);
  }
}
