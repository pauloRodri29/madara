part of 'app_button.dart';

/// Padrão de cada tipo: forma (variante/tom) e medidas.
/// O estilo passado na chamada é aplicado por cima.
AppButtonStyle _defaultsFor(_AppButtonType type, ThemeCustom theme) {
  switch (type) {
    case _AppButtonType.text:
      return AppButtonStyle(
        variant: AppButtonVariant.filled,
        tone: AppTone.primary,
        height: AppButtonSize.lg.height,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        radius: AppRadius.md,
        borderWidth: 0.5,
        fontSize: AppFontSize.base,
        fontWeight: AppFontWeight.bold,
        alignment: MainAxisAlignment.center,
        expand: true,
      );
    case _AppButtonType.icon:
      return AppButtonStyle(
        variant: AppButtonVariant.soft,
        tone: AppTone.primary,
        height: AppButtonSize.md.height,
        width: AppButtonSize.md.height,
        radius: AppRadius.sm,
        borderWidth: 1,
        iconSize: 26,
      );
    case _AppButtonType.iconText:
      return AppButtonStyle(
        variant: AppButtonVariant.muted,
        height: AppButtonSize.md.height,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        radius: AppRadius.sm,
        borderWidth: 1,
        iconSize: 18,
        gap: 10,
        fontSize: AppFontSize.md,
        fontWeight: AppFontWeight.regular,
        alignment: MainAxisAlignment.start,
        expand: true,
      );
    case _AppButtonType.tile:
      return AppButtonStyle(
        variant: AppButtonVariant.muted,
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 38, vertical: 16),
        radius: AppRadius.md,
        borderWidth: 1,
        iconSize: 30,
        gap: 10,
        fontSize: AppFontSize.md,
        fontWeight: AppFontWeight.regular,
      );
    case _AppButtonType.field:
      return AppButtonStyle(
        variant: AppButtonVariant.muted,
        height: AppButtonSize.xl.height,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        radius: AppRadius.md,
        borderWidth: 1,
        fontSize: AppFontSize.lg,
        fontWeight: AppFontWeight.bold,
      );
    case _AppButtonType.back:
      return AppButtonStyle(
        variant: AppButtonVariant.outline,
        tone: AppTone.contrast,
        borderColor: theme.border,
        height: AppButtonSize.md.height,
        width: AppButtonSize.md.height,
        padding: const EdgeInsets.all(10),
        radius: AppRadius.md,
        borderWidth: 2,
        iconSize: 26,
      );
  }
}
