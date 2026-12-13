import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Cores do tema atual, por papel. Registre no `ThemeData`:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(extensions: const [ThemeCustom.light]),
///   darkTheme: ThemeData(brightness: Brightness.dark, extensions: const [ThemeCustom.dark]),
/// )
/// ```
///
/// e leia nos widgets com [ThemeCustom.of]. Sem o registro, [of] usa
/// [light] ou [dark] conforme o brilho do tema, então os componentes
/// funcionam mesmo antes de configurar.
@immutable
class ThemeCustom extends ThemeExtension<ThemeCustom> {
  const ThemeCustom({
    required this.background,
    required this.surface,
    required this.border,
    required this.text,
    required this.hint,
    required this.inverseText,
    required this.primary,
    required this.info,
    required this.success,
    required this.confirmed,
    required this.warning,
    required this.danger,
    required this.critical,
  });

  /// Fundo da tela.
  final Color background;

  /// Superfície de componentes (campos, cards, botões secundários).
  final Color surface;

  /// Bordas e divisórias.
  final Color border;

  /// Texto e ícones principais.
  final Color text;

  /// Texto apagado: subtítulos, placeholders, itens indisponíveis.
  final Color hint;

  /// Texto sobre [text] (ex.: conteúdo de um botão com fundo em contraste).
  final Color inverseText;

  final Color primary;
  final Color info;
  final Color success;
  final Color confirmed;
  final Color warning;
  final Color danger;
  final Color critical;

  static const light = ThemeCustom(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    border: AppColors.lightBorder,
    text: AppColors.lightText,
    hint: AppColors.lightHint,
    inverseText: AppColors.darkText,
    primary: AppColors.primary,
    info: AppColors.info,
    success: AppColors.success,
    confirmed: AppColors.confirmed,
    warning: AppColors.warning,
    danger: AppColors.danger,
    critical: AppColors.critical,
  );

  static const dark = ThemeCustom(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    border: AppColors.darkBorder,
    text: AppColors.darkText,
    hint: AppColors.darkHint,
    inverseText: AppColors.lightText,
    primary: AppColors.primary,
    info: AppColors.info,
    success: AppColors.success,
    confirmed: AppColors.confirmed,
    warning: AppColors.warning,
    danger: AppColors.danger,
    critical: AppColors.critical,
  );

  /// Cores do tema de [context]. Sem a extensão registrada, usa [light] ou
  /// [dark] conforme o brilho do tema.
  static ThemeCustom of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<ThemeCustom>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  /// Fundo suave de uma cor (15% de opacidade): fundo de alerta, seleção.
  Color soft(Color color) => color.withValues(alpha: 0.15);

  @override
  ThemeCustom copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? text,
    Color? hint,
    Color? inverseText,
    Color? primary,
    Color? info,
    Color? success,
    Color? confirmed,
    Color? warning,
    Color? danger,
    Color? critical,
  }) {
    return ThemeCustom(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      text: text ?? this.text,
      hint: hint ?? this.hint,
      inverseText: inverseText ?? this.inverseText,
      primary: primary ?? this.primary,
      info: info ?? this.info,
      success: success ?? this.success,
      confirmed: confirmed ?? this.confirmed,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      critical: critical ?? this.critical,
    );
  }

  @override
  ThemeCustom lerp(covariant ThemeExtension<ThemeCustom>? other, double t) {
    if (other is! ThemeCustom) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return ThemeCustom(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      border: l(border, other.border),
      text: l(text, other.text),
      hint: l(hint, other.hint),
      inverseText: l(inverseText, other.inverseText),
      primary: l(primary, other.primary),
      info: l(info, other.info),
      success: l(success, other.success),
      confirmed: l(confirmed, other.confirmed),
      warning: l(warning, other.warning),
      danger: l(danger, other.danger),
      critical: l(critical, other.critical),
    );
  }
}
