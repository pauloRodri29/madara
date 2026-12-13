import 'package:flutter/material.dart';

import '../../text/app_font_size.dart';
import '../../text/app_font_weight.dart';
import '../../text/app_text.dart';
import '../../theme/app_radius.dart';
import '../../theme/theme_custom.dart';
import '../button/app_button.dart';
import 'app_component_labels.dart';
import 'app_modal_frame.dart';
import 'app_modal_type.dart';

/// Como cada opção de um [AppChoiceGroup] é desenhada.
enum AppChoiceLook {
  /// Caixa neutra com texto em negrito; a selecionada ganha borda no tom.
  /// Motivos, filtros, categorias.
  chip,

  /// A selecionada ganha fundo suave e texto no tom. Aceita `leading` e
  /// `caption`. Idioma, tema, processo, local de estoque.
  card,
}

/// Grupo de opções com uma selecionada. Não guarda estado: quem usa passa
/// [selected] e recebe a troca em [onChanged].
///
/// ```dart
/// AppChoiceGroup<String>(
///   options: [for (final r in reasons) AppModalOption(label: r, value: r)],
///   selected: reason,
///   tone: AppTone.warning,
///   onChanged: (r) => setState(() => reason = r),
/// )
/// ```
///
/// Sem [columns] as opções quebram linha conforme o espaço (`Wrap`). Com
/// [columns] viram uma grade de células do mesmo tamanho ([itemHeight]).
class AppChoiceGroup<T> extends StatelessWidget {
  const AppChoiceGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.look = AppChoiceLook.chip,
    this.tone = AppTone.primary,
    this.columns,
    this.itemHeight,
  });

  final List<AppModalOption<T>> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final AppChoiceLook look;

  /// Cor da opção selecionada.
  final AppTone tone;

  /// Número de colunas da grade. `null` = quebra de linha livre.
  final int? columns;

  /// Altura de cada opção. Padrão: 55 no chip, conteúdo no card.
  final double? itemHeight;

  double get _gap => look == AppChoiceLook.chip ? 8 : 12;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final option in options)
        _ChoiceItem(
          option: option,
          isSelected: option.value == selected,
          look: look,
          tone: tone,
          height: itemHeight,
          centered: columns != null,
          onTap: () => onChanged(option.value),
        ),
    ];

    final cols = columns;
    if (cols == null) {
      return Wrap(spacing: _gap, runSpacing: _gap, children: items);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int start = 0; start < items.length; start += cols) ...[
          if (start > 0) SizedBox(height: _gap),
          Row(
            children: [
              for (int i = start; i < start + cols; i++) ...[
                if (i > start) SizedBox(width: _gap),
                Expanded(
                  child: i < items.length ? items[i] : const SizedBox(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _ChoiceItem<T> extends StatelessWidget {
  const _ChoiceItem({
    required this.option,
    required this.isSelected,
    required this.look,
    required this.tone,
    required this.height,
    required this.centered,
    required this.onTap,
  });

  final AppModalOption<T> option;
  final bool isSelected;
  final AppChoiceLook look;
  final AppTone tone;
  final double? height;
  final bool centered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeCustom.of(context);
    final color = tone.color(theme);
    final isChip = look == AppChoiceLook.chip;
    final radius = BorderRadius.circular(
      isChip ? AppRadius.md : AppRadius.sm,
    );

    final background =
        !isChip && isSelected ? theme.soft(color) : theme.surface;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: height ?? (isChip ? 55 : null),
          padding: isChip
              ? const EdgeInsets.symmetric(horizontal: 30, vertical: 15)
              : const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: radius,
            border: Border.all(
              color: isSelected ? color : theme.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: isChip ? _chipContent(theme) : _cardContent(theme, color),
        ),
      ),
    );
  }

  Widget _chipContent(ThemeCustom theme) {
    return AppText(
      option.label,
      fontSize: AppFontSize.md,
      color: theme.text,
      fontWeight: AppFontWeight.bold,
      textAlign: centered ? TextAlign.center : null,
    );
  }

  Widget _cardContent(ThemeCustom theme, Color color) {
    final labelColor = isSelected ? color : theme.hint;
    final weight = isSelected ? AppFontWeight.bold : AppFontWeight.regular;

    if (centered) {
      final label = AppText(
        option.label,
        fontSize: AppFontSize.xl,
        maxLines: 3,
        color: labelColor,
        fontWeight: weight,
        textAlign: TextAlign.center,
      );
      // Com altura fixa o texto encolhe para caber; sem ela (altura do
      // conteúdo) não há limite para um Flexible.
      return Column(
        mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (option.leading != null) ...[
            option.leading!,
            const SizedBox(height: 8),
          ],
          if (height == null) label else Flexible(child: label),
          if (option.caption != null) ...[
            const SizedBox(height: 8),
            AppText.caption(option.caption!),
          ],
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (option.leading != null) ...[
          IconTheme.merge(
            data: IconThemeData(color: labelColor, size: 20),
            child: option.leading!,
          ),
          const SizedBox(width: 8),
        ],
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(option.label, color: labelColor, fontWeight: weight),
            if (option.caption != null)
              AppText.caption(option.caption!),
          ],
        ),
      ],
    );
  }
}

/// Modal de escolha: título, opções e Confirmar, que só ativa com uma opção
/// selecionada. Ao confirmar chama [onConfirm] (se houver) e fecha devolvendo
/// o valor para quem abriu.
///
/// Use direto com [AppModal.choice], ou como corpo de um modal do app que
/// precisa carregar as opções antes (passe [options] vazio + [loading]).
///
/// Para modal embutido na tela (fora de rota, num `Stack`), use
/// [closeOnConfirm] `false` e [onCancel]: aí quem some com ele é o estado.
class AppChoiceModal<T> extends StatefulWidget {
  const AppChoiceModal({
    super.key,
    required this.title,
    this.subtitle,
    required this.options,
    this.initialValue,
    this.onConfirm,
    this.look = AppChoiceLook.chip,
    this.tone = AppTone.primary,
    this.columns,
    this.itemHeight,
    this.confirmLabel,
    this.cancelLabel,
    this.confirmStyle,
    this.showBackButton = true,
    this.showCancel = false,
    this.onCancel,
    this.closeOnConfirm = true,
    this.loading = false,
    this.emptyText,
    this.size = AppModalSize.dialog,
  });

  final String title;
  final String? subtitle;
  final List<AppModalOption<T>> options;
  final T? initialValue;
  final ValueChanged<T>? onConfirm;
  final AppChoiceLook look;
  final AppTone tone;
  final int? columns;
  final double? itemHeight;
  final String? confirmLabel;

  /// Texto do Cancelar (com [showCancel]). Padrão: [AppComponentLabels.cancel].
  final String? cancelLabel;

  /// Estilo do Confirmar ativo. Padrão: cheio no [tone].
  final AppButtonStyle? confirmStyle;
  final bool showBackButton;

  /// Mostra Cancelar ao lado do Confirmar.
  final bool showCancel;

  /// Ação do Cancelar. Sem ela, o Cancelar fecha o modal.
  final VoidCallback? onCancel;

  /// Fecha (`pop`) ao confirmar. `false` em modal embutido na tela.
  final bool closeOnConfirm;

  /// Opções ainda carregando: mostra um indicador no lugar delas.
  final bool loading;

  /// Texto quando não há opções (e não está carregando).
  final String? emptyText;
  final AppModalSize size;

  @override
  State<AppChoiceModal<T>> createState() => _AppChoiceModalState<T>();
}

class _AppChoiceModalState<T> extends State<AppChoiceModal<T>> {
  late T? _selected = widget.initialValue;

  @override
  void didUpdateWidget(covariant AppChoiceModal<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Valor inicial que chegou depois (opções carregadas de forma assíncrona).
    if (_selected == null && widget.initialValue != oldWidget.initialValue) {
      _selected = widget.initialValue;
    }
  }

  void _confirm() {
    final value = _selected as T;
    widget.onConfirm?.call(value);
    if (widget.closeOnConfirm) Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final canConfirm = _selected != null;
    final confirm = AppButton.text(
      style: canConfirm
          ? (widget.confirmStyle ?? AppButtonStyle.filled(widget.tone))
          : AppButtonStyle.disabled,
      label: widget.confirmLabel ?? AppComponentLabels.confirm,
      onTap: canConfirm ? _confirm : null,
    );

    return AppModalFrame(
      title: widget.title,
      subtitle: widget.subtitle,
      showBackButton: widget.showBackButton,
      size: widget.size,
      actionsAxis: widget.showCancel
          ? AppModalActionsAxis.horizontal
          : AppModalActionsAxis.vertical,
      actions: [
        if (widget.showCancel)
          AppButton.text(
            style: AppButtonStyle.outline,
            label: widget.cancelLabel ?? AppComponentLabels.cancel,
            onTap: widget.onCancel ?? () => Navigator.of(context).pop(),
          ),
        if (widget.options.isNotEmpty) confirm,
      ],
      child: _body(),
    );
  }

  Widget _body() {
    if (widget.loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (widget.options.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: AppText(
            widget.emptyText ?? AppComponentLabels.empty,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return AppChoiceGroup<T>(
      options: widget.options,
      selected: _selected,
      onChanged: (value) => setState(() => _selected = value),
      look: widget.look,
      tone: widget.tone,
      columns: widget.columns,
      itemHeight: widget.itemHeight,
    );
  }
}
