import 'package:flutter/material.dart';

import '../../text/app_font_size.dart';
import '../../text/app_font_weight.dart';
import '../../text/app_text.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_tone.dart';
import '../../theme/theme_custom.dart';
import 'app_button_icon.dart';
import 'app_button_size.dart';
import 'app_button_style.dart';

export '../../theme/app_tone.dart';
export 'app_button_icon.dart';
export 'app_button_size.dart';
export 'app_button_style.dart';

part '_button_defaults.dart';
part '_button_shell.dart';

/// Lado do ícone em [AppButton.iconText].
enum AppIconPosition { leading, trailing }

enum _AppButtonType { text, icon, iconText, tile, field, back }

/// Botão único do app.
///
/// O **tipo** (construtor) define o conteúdo; o **estilo** ([AppButtonStyle])
/// define cores, borda e tamanhos; o **comportamento** é só [onTap].
///
/// ```dart
/// AppButton.text(label: 'Salvar', onTap: save)
/// AppButton.text(label: 'Cancelar', style: AppButtonStyle.outline, onTap: close)
/// AppButton.icon(
///   icon: const AppButtonIcon.material(Icons.delete),
///   style: const AppButtonStyle.soft(AppTone.danger),
///   onTap: remove,
/// )
/// AppButton.iconText(
///   label: 'Filtro',
///   icon: const AppButtonIcon.material(Icons.expand_more),
///   iconPosition: AppIconPosition.trailing,
///   style: AppButtonStyle.field,
///   selected: isFilterActive,
///   onTap: openFilter,
/// )
/// ```
///
/// Estados: `onTap == null` desativa o toque; [loading] troca o conteúdo por
/// um indicador e bloqueia o toque; [selected] aplica o
/// `style.selectedStyle` por cima do estilo.
class AppButton extends StatelessWidget {
  /// Texto centralizado. Padrão: [AppButtonStyle.primary], altura 55.
  const AppButton.text({
    super.key,
    required String this.label,
    this.onTap,
    this.style,
    this.loading = false,
    this.selected = false,
    this.tooltip,
  })  : _type = _AppButtonType.text,
        icon = null,
        value = null,
        iconPosition = AppIconPosition.leading;

  /// Só ícone, centralizado. Padrão: suave na cor principal, 50x50.
  const AppButton.icon({
    super.key,
    required AppButtonIcon this.icon,
    this.onTap,
    this.style,
    this.loading = false,
    this.selected = false,
    this.tooltip,
  })  : _type = _AppButtonType.icon,
        label = null,
        value = null,
        iconPosition = AppIconPosition.leading;

  /// Ícone + texto na mesma linha. Padrão: [AppButtonStyle.muted], altura 50.
  const AppButton.iconText({
    super.key,
    required String this.label,
    required AppButtonIcon this.icon,
    this.iconPosition = AppIconPosition.leading,
    this.onTap,
    this.style,
    this.loading = false,
    this.selected = false,
    this.tooltip,
  })  : _type = _AppButtonType.iconText,
        value = null;

  /// Caixa com ícone e o texto embaixo, fora da caixa.
  const AppButton.tile({
    super.key,
    required String this.label,
    required AppButtonIcon this.icon,
    this.onTap,
    this.style,
    this.selected = false,
    this.tooltip,
  })  : _type = _AppButtonType.tile,
        value = null,
        loading = false,
        iconPosition = AppIconPosition.leading;

  /// Linha de formulário: [label] à esquerda, [value] à direita.
  const AppButton.field({
    super.key,
    required String this.label,
    required String this.value,
    this.onTap,
    this.style,
    this.selected = false,
    this.tooltip,
  })  : _type = _AppButtonType.field,
        icon = null,
        loading = false,
        iconPosition = AppIconPosition.leading;

  /// Voltar: seta alinhada no início da linha. Sem [onTap], fecha a
  /// tela ou o modal atual (`Navigator.maybePop`).
  const AppButton.back({
    super.key,
    this.onTap,
    this.style,
    this.tooltip,
    AppButtonIcon this.icon = const AppButtonIcon.material(Icons.arrow_back),
  })  : _type = _AppButtonType.back,
        label = null,
        value = null,
        loading = false,
        selected = false,
        iconPosition = AppIconPosition.leading;

  final _AppButtonType _type;
  final String? label;
  final String? value;
  final AppButtonIcon? icon;
  final AppIconPosition iconPosition;
  final VoidCallback? onTap;
  final AppButtonStyle? style;
  final bool loading;
  final bool selected;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeCustom.of(context);
    final s = _ResolvedStyle.resolve(
      defaults: _defaultsFor(_type, theme),
      style: style,
      selected: selected,
      theme: theme,
    );
    final tap = _type == _AppButtonType.back
        ? (onTap ?? () => Navigator.maybePop(context))
        : onTap;

    final button = _ButtonShell(
      style: s,
      onTap: tap,
      loading: loading,
      tooltip: tooltip,
      child: _content(s, theme),
    );

    return switch (_type) {
      _AppButtonType.back => Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          child: button,
        ),
      _AppButtonType.tile => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button,
            SizedBox(height: s.gap),
            GestureDetector(
              onTap: tap,
              behavior: HitTestBehavior.opaque,
              child: _text(label!, s),
            ),
          ],
        ),
      _ => button,
    };
  }

  Widget _content(_ResolvedStyle s, ThemeCustom theme) {
    switch (_type) {
      case _AppButtonType.text:
        return Row(
          mainAxisSize: s.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: s.alignment,
          children: [Flexible(child: _text(label!, s))],
        );
      case _AppButtonType.icon:
      case _AppButtonType.tile:
      case _AppButtonType.back:
        return Center(child: _icon(s));
      case _AppButtonType.iconText:
        final children = [
          _icon(s),
          SizedBox(width: s.gap),
          Flexible(child: _text(label!, s)),
        ];
        return Row(
          mainAxisSize: s.expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: s.alignment,
          children: iconPosition == AppIconPosition.leading
              ? children
              : children.reversed.toList(),
        );
      case _AppButtonType.field:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: AppText(
                label!,
                fontSize: s.fontSize,
                color: theme.text,
                fontWeight: s.fontWeight,
                boldMarkup: false,
              ),
            ),
            const SizedBox(width: 12),
            AppText(
              value!,
              fontSize: AppFontSize.base,
              color: s.foreground,
              boldMarkup: false,
            ),
          ],
        );
    }
  }

  Widget _icon(_ResolvedStyle s) =>
      icon!.build(color: s.iconColor, size: s.iconSize);

  Widget _text(String text, _ResolvedStyle s) => AppText(
        text,
        fontSize: s.fontSize,
        fontWeight: s.fontWeight,
        color: s.foreground,
        decoration: s.decoration,
        boldMarkup: false,
      );
}
