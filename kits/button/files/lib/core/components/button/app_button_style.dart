import 'package:flutter/widgets.dart';

import '../../theme/app_tone.dart';

/// Como a cor do [AppTone] é pintada no botão.
enum AppButtonVariant {
  /// Fundo e borda no tom, conteúdo em contraste.
  filled,

  /// Sem fundo, borda e conteúdo no tom.
  outline,

  /// Fundo suave do tom, borda do tema, conteúdo no tom.
  soft,

  /// Sem fundo e sem borda, conteúdo no tom.
  ghost,

  /// Fundo e borda do tema, conteúdo em contraste (texto do tema).
  /// O tom é ignorado.
  secondary,

  /// Fundo e borda do tema, conteúdo apagado (ThemeCustom.hint). Visual de
  /// "indisponível". O tom é ignorado.
  muted,

  /// Fundo da tela, borda do tema, conteúdo apagado (ThemeCustom.hint). Ação que
  /// ainda não pode ser feita (ex.: confirmar sem seleção). O tom é ignorado.
  disabled,
}

/// Estilo de um [AppButton]: cores, borda, tamanhos e tipografia.
///
/// Todo campo é opcional: o que não for informado vem do padrão do tipo de
/// botão (`AppButton.text`, `.icon`…). As cores vêm de [variant] + [tone],
/// e qualquer cor explícita ([background], [foreground]…) tem prioridade.
///
/// ```dart
/// AppButtonStyle.primary
/// AppButtonStyle.soft(AppTone.danger)
/// AppButtonStyle.success.copyWith(height: 40, radius: 8)
/// ```
@immutable
class AppButtonStyle {
  const AppButtonStyle({
    this.variant,
    this.tone,
    this.background,
    this.foreground,
    this.iconColor,
    this.borderColor,
    this.borderWidth,
    this.radius,
    this.height,
    this.width,
    this.padding,
    this.margin,
    this.gap,
    this.iconSize,
    this.fontSize,
    this.fontWeight,
    this.decoration,
    this.alignment,
    this.expand,
    this.splash,
    this.selectedStyle,
  });

  /// Fundo e borda no [tone].
  const AppButtonStyle.filled(AppTone tone)
      : this(variant: AppButtonVariant.filled, tone: tone);

  /// Só a borda no [tone].
  const AppButtonStyle.outlined(AppTone tone)
      : this(variant: AppButtonVariant.outline, tone: tone);

  /// Fundo suave no [tone].
  const AppButtonStyle.soft(AppTone tone)
      : this(variant: AppButtonVariant.soft, tone: tone);

  /// Sem fundo e sem borda, conteúdo no [tone].
  const AppButtonStyle.subtle(AppTone tone)
      : this(variant: AppButtonVariant.ghost, tone: tone);

  // ── Estilos prontos ────────────────────────────────────────────────────

  /// Cor principal cheia.
  static const primary = AppButtonStyle.filled(AppTone.primary);

  /// Informação, cheio.
  static const info = AppButtonStyle.filled(AppTone.info);

  /// Sucesso / check, cheio.
  static const success = AppButtonStyle.filled(AppTone.success);

  /// Confirmado, cheio.
  static const confirmed = AppButtonStyle.filled(AppTone.confirmed);

  /// Atenção, cheio.
  static const warning = AppButtonStyle.filled(AppTone.warning);

  /// Ação destrutiva, cheio.
  static const danger = AppButtonStyle.filled(AppTone.danger);

  /// Crítico, cheio.
  static const critical = AppButtonStyle.filled(AppTone.critical);

  /// Só borda, na cor de contraste do tema.
  static const outline = AppButtonStyle.outlined(AppTone.contrast);

  /// Fundo e borda do tema, texto em contraste.
  static const secondary = AppButtonStyle(variant: AppButtonVariant.secondary);

  /// Fundo e borda do tema, texto apagado (visual de "indisponível").
  static const muted = AppButtonStyle(variant: AppButtonVariant.muted);

  /// Fundo da tela, texto apagado: ação ainda indisponível (ex.: confirmar
  /// antes de escolher uma opção).
  static const disabled = AppButtonStyle(variant: AppButtonVariant.disabled);

  /// Campo/filtro: apagado e, quando `selected`, azul suave.
  static const field = AppButtonStyle(
    variant: AppButtonVariant.muted,
    selectedStyle: AppButtonStyle.soft(AppTone.primary),
  );

  /// Sem fundo e sem borda, conteúdo em contraste.
  static const ghost = AppButtonStyle.subtle(AppTone.contrast);

  // ── Campos ─────────────────────────────────────────────────────────────

  final AppButtonVariant? variant;
  final AppTone? tone;

  final Color? background;

  /// Cor do texto e, se [iconColor] não for informado, do ícone.
  final Color? foreground;
  final Color? iconColor;
  final Color? borderColor;
  final double? borderWidth;
  final double? radius;

  final double? height;

  /// Use `double.infinity` para ocupar toda a largura disponível.
  final double? width;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  /// Espaço entre ícone e texto.
  final double? gap;
  final double? iconSize;

  final double? fontSize;

  /// Peso do texto (`AppFontWeight`).
  final FontWeight? fontWeight;
  final TextDecoration? decoration;

  /// Alinhamento do conteúdo na linha.
  final MainAxisAlignment? alignment;

  /// Se o conteúdo ocupa toda a largura disponível (`true`) ou só o
  /// necessário (`false`).
  final bool? expand;

  /// Efeito de toque (ripple). `false` desliga.
  final bool? splash;

  /// Aplicado por cima deste estilo quando o botão está `selected`.
  final AppButtonStyle? selectedStyle;

  AppButtonStyle copyWith({
    AppButtonVariant? variant,
    AppTone? tone,
    Color? background,
    Color? foreground,
    Color? iconColor,
    Color? borderColor,
    double? borderWidth,
    double? radius,
    double? height,
    double? width,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double? gap,
    double? iconSize,
    double? fontSize,
    FontWeight? fontWeight,
    TextDecoration? decoration,
    MainAxisAlignment? alignment,
    bool? expand,
    bool? splash,
    AppButtonStyle? selectedStyle,
  }) {
    return AppButtonStyle(
      variant: variant ?? this.variant,
      tone: tone ?? this.tone,
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      iconColor: iconColor ?? this.iconColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      height: height ?? this.height,
      width: width ?? this.width,
      padding: padding ?? this.padding,
      margin: margin ?? this.margin,
      gap: gap ?? this.gap,
      iconSize: iconSize ?? this.iconSize,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      decoration: decoration ?? this.decoration,
      alignment: alignment ?? this.alignment,
      expand: expand ?? this.expand,
      splash: splash ?? this.splash,
      selectedStyle: selectedStyle ?? this.selectedStyle,
    );
  }

  /// Devolve este estilo com os campos não nulos de [other] por cima.
  AppButtonStyle merge(AppButtonStyle? other) {
    if (other == null) return this;
    return copyWith(
      variant: other.variant,
      tone: other.tone,
      background: other.background,
      foreground: other.foreground,
      iconColor: other.iconColor,
      borderColor: other.borderColor,
      borderWidth: other.borderWidth,
      radius: other.radius,
      height: other.height,
      width: other.width,
      padding: other.padding,
      margin: other.margin,
      gap: other.gap,
      iconSize: other.iconSize,
      fontSize: other.fontSize,
      fontWeight: other.fontWeight,
      decoration: other.decoration,
      alignment: other.alignment,
      expand: other.expand,
      splash: other.splash,
      selectedStyle: other.selectedStyle,
    );
  }
}
