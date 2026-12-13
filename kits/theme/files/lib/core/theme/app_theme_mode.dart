import 'package:flutter/material.dart';

/// Tema escolhido pelo usuário. Salvo pelo `name` nas preferências.
enum AppThemeMode {
  light(ThemeMode.light),
  dark(ThemeMode.dark),
  system(ThemeMode.system);

  const AppThemeMode(this.themeMode);

  /// Para o `MaterialApp(themeMode: ...)`.
  final ThemeMode themeMode;

  /// Padrão quando não há nada salvo: segue o sistema.
  static const AppThemeMode fallback = system;

  /// O tema de [name], ou [fallback] se o nome não existe.
  static AppThemeMode fromName(String? name) {
    for (final m in values) {
      if (m.name == name) return m;
    }
    return fallback;
  }

  /// Se o app fica escuro com este modo, dado o brilho do sistema.
  bool isDark(Brightness platformBrightness) => switch (this) {
        light => false,
        dark => true,
        system => platformBrightness == Brightness.dark,
      };
}
