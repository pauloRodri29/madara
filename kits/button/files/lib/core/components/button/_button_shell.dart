part of 'app_button.dart';

/// Estilo final, sem nulos, pronto para desenhar.
class _ResolvedStyle {
  const _ResolvedStyle({
    required this.background,
    required this.foreground,
    required this.iconColor,
    required this.borderColor,
    required this.borderWidth,
    required this.radius,
    required this.height,
    required this.width,
    required this.padding,
    required this.margin,
    required this.gap,
    required this.iconSize,
    required this.fontSize,
    required this.fontWeight,
    required this.decoration,
    required this.alignment,
    required this.expand,
    required this.splash,
  });

  /// Ordem de prioridade (o de baixo vence):
  /// 1. padrão do tipo;
  /// 2. cores da variante/tom da chamada (se a chamada definir variante/tom);
  /// 3. cores e medidas explícitas da chamada;
  /// 4. `selectedStyle`, quando `selected`.
  factory _ResolvedStyle.resolve({
    required AppButtonStyle defaults,
    required AppButtonStyle? style,
    required bool selected,
    required ThemeCustom theme,
  }) {
    final selectedStyle =
        selected ? (style?.selectedStyle ?? defaults.selectedStyle) : null;
    final custom = (style ?? const AppButtonStyle()).merge(selectedStyle);
    final merged = defaults.merge(custom);

    final palette = _palette(
      merged.variant ?? AppButtonVariant.filled,
      merged.tone ?? AppTone.primary,
      theme,
    );
    // As cores explícitas do padrão do tipo só valem se a chamada não
    // trocou a variante/tom.
    final base = custom.variant == null && custom.tone == null
        ? defaults
        : const AppButtonStyle();

    final foreground =
        custom.foreground ?? base.foreground ?? palette.foreground;

    return _ResolvedStyle(
      background: custom.background ?? base.background ?? palette.background,
      foreground: foreground,
      iconColor: custom.iconColor ?? base.iconColor ?? foreground,
      borderColor:
          custom.borderColor ?? base.borderColor ?? palette.borderColor,
      borderWidth: merged.borderWidth ?? 1,
      radius: merged.radius ?? AppRadius.md,
      height: merged.height,
      width: merged.width,
      padding: merged.padding ?? EdgeInsets.zero,
      margin: merged.margin,
      gap: merged.gap ?? 10,
      iconSize: merged.iconSize ?? 24,
      fontSize: merged.fontSize ?? AppFontSize.base,
      fontWeight: merged.fontWeight ?? AppFontWeight.regular,
      decoration: merged.decoration,
      alignment: merged.alignment ?? MainAxisAlignment.center,
      expand: merged.expand ?? false,
      splash: merged.splash ?? true,
    );
  }

  final Color? background;
  final Color foreground;
  final Color iconColor;
  final Color? borderColor;
  final double borderWidth;
  final double radius;
  final double? height;
  final double? width;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double gap;
  final double iconSize;
  final double fontSize;
  final FontWeight fontWeight;
  final TextDecoration? decoration;
  final MainAxisAlignment alignment;
  final bool expand;
  final bool splash;
}

typedef _Palette = ({Color? background, Color? borderColor, Color foreground});

_Palette _palette(AppButtonVariant variant, AppTone tone, ThemeCustom theme) {
  final color = tone.color(theme);
  return switch (variant) {
    AppButtonVariant.filled => (
        background: color,
        borderColor: color,
        foreground: tone.onColor(theme),
      ),
    AppButtonVariant.outline => (
        background: null,
        borderColor: color,
        foreground: color,
      ),
    AppButtonVariant.soft => (
        background: tone.soft(theme),
        borderColor: theme.border,
        foreground: color,
      ),
    AppButtonVariant.ghost => (
        background: null,
        borderColor: null,
        foreground: color,
      ),
    AppButtonVariant.secondary => (
        background: theme.surface,
        borderColor: theme.border,
        foreground: theme.text,
      ),
    AppButtonVariant.muted => (
        background: theme.surface,
        borderColor: theme.border,
        foreground: theme.hint,
      ),
    AppButtonVariant.disabled => (
        background: theme.background,
        borderColor: theme.border,
        foreground: theme.hint,
      ),
  };
}

/// Caixa comum a todos os tipos: decoração, toque, loading e tooltip.
class _ButtonShell extends StatelessWidget {
  const _ButtonShell({
    required this.style,
    required this.onTap,
    required this.loading,
    required this.tooltip,
    required this.child,
  });

  final _ResolvedStyle style;
  final VoidCallback? onTap;
  final bool loading;
  final String? tooltip;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(style.radius);
    final noSplash = style.splash ? null : Colors.transparent;

    Widget box = Container(
      height: style.height,
      width: style.width,
      margin: style.margin,
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: radius,
        border: style.borderColor == null
            ? null
            : Border.all(color: style.borderColor!, width: style.borderWidth),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: loading ? null : onTap,
          borderRadius: radius,
          splashColor: noSplash,
          highlightColor: noSplash,
          hoverColor: noSplash,
          focusColor: noSplash,
          child: Padding(
            padding: style.padding,
            child: loading
                ? Center(
                    child: CircularProgressIndicator(color: style.foreground),
                  )
                : child,
          ),
        ),
      ),
    );

    if (tooltip != null) box = Tooltip(message: tooltip, child: box);
    return box;
  }
}
