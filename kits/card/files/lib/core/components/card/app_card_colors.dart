import 'package:flutter/painting.dart';

import '../../theme/app_tone.dart';
import '../../theme/theme_custom.dart';

/// Estado visual de um card selecionável.
enum AppCardState {
  /// Padrão.
  normal,

  /// Escolhido: fundo suave e borda no tom.
  selected,

  /// Indisponível ou secundário: fundo apagado.
  muted,

  /// Sendo arrastado.
  dragging,

  /// Escolhido e sendo arrastado.
  selectedDragging;

  /// Estado a partir da interação.
  static AppCardState from({required bool selected, bool dragging = false}) {
    if (selected && dragging) return AppCardState.selectedDragging;
    if (dragging) return AppCardState.dragging;
    if (selected) return AppCardState.selected;
    return AppCardState.normal;
  }
}

/// Cores de fundo e borda de um card por estado, para cards próprios que
/// querem o mesmo visual do `AppCard`.
abstract final class AppCardColors {
  static Color surface(
    ThemeCustom theme,
    AppCardState state, {
    AppTone tone = AppTone.primary,
  }) {
    final color = tone.color(theme);
    return switch (state) {
      AppCardState.normal => theme.surface,
      AppCardState.muted => theme.background,
      AppCardState.selected => color.withValues(alpha: 0.15),
      AppCardState.dragging => color.withValues(alpha: 0.22),
      AppCardState.selectedDragging => color.withValues(alpha: 0.30),
    };
  }

  static Color border(
    ThemeCustom theme,
    AppCardState state, {
    AppTone tone = AppTone.primary,
  }) {
    return switch (state) {
      AppCardState.normal || AppCardState.muted => theme.border,
      _ => tone.color(theme),
    };
  }

  /// Borda mais grossa nos estados ativos.
  static double borderWidth(AppCardState state) =>
      state == AppCardState.normal || state == AppCardState.muted ? 1 : 2;
}
