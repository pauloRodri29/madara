import 'package:flutter/material.dart';

import 'app_tone.dart';
import 'theme_custom.dart';

export 'app_theme_mode.dart';
export 'theme_store.dart';

/// Monta o `ThemeData` do app a partir das cores do kit colors.
///
/// ```dart
/// MaterialApp(
///   theme: AppTheme.light(fontFamily: font),
///   darkTheme: AppTheme.dark(fontFamily: font),
///   themeMode: themeStore.themeMode,
/// )
/// ```
abstract final class AppTheme {
  static ThemeData light({String? fontFamily, ThemeCustom? custom}) =>
      build(Brightness.light, fontFamily: fontFamily, custom: custom);

  static ThemeData dark({String? fontFamily, ThemeCustom? custom}) =>
      build(Brightness.dark, fontFamily: fontFamily, custom: custom);

  /// [custom] troca as cores do tema (padrão: [ThemeCustom.light] ou
  /// [ThemeCustom.dark] pelo [brightness]).
  static ThemeData build(
    Brightness brightness, {
    String? fontFamily,
    ThemeCustom? custom,
  }) {
    final c = custom ??
        (brightness == Brightness.dark ? ThemeCustom.dark : ThemeCustom.light);
    final scheme = ColorScheme.fromSeed(
      seedColor: c.primary,
      brightness: brightness,
    ).copyWith(
      primary: c.primary,
      onPrimary: AppTone.primary.onColor(c),
      surface: c.background,
      onSurface: c.text,
      onSurfaceVariant: c.hint,
      outline: c.border,
      outlineVariant: c.border,
      error: c.danger,
      onError: AppTone.danger.onColor(c),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.border,
      hintColor: c.hint,
      extensions: [c],
    );
  }
}
