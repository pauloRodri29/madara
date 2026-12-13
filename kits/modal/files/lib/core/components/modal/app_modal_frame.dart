import 'package:flutter/material.dart';

import '../../text/app_text.dart';
import '../../theme/app_radius.dart';
import '../../theme/theme_custom.dart';
import '../button/app_button.dart';
import 'app_component_labels.dart';
import 'app_modal_type.dart';

/// Visual padrão dos modais do app: voltar, título, subtítulo, conteúdo e
/// botões. Usado pelo `AppModal`; pode ser usado direto dentro de um modal
/// próprio (com estado) para manter o mesmo visual.
class AppModalFrame extends StatelessWidget {
  final AppModalType type;
  final String? title;
  final String? subtitle;
  final Widget? child;
  final List<Widget> actions;
  final AppModalActionsAxis actionsAxis;
  final bool showBackButton;

  /// Ação do voltar. Sem ela, o voltar fecha o modal.
  final VoidCallback? onBack;

  /// Rola o conteúdo quando não cabe. `false` para conteúdo que já
  /// controla a própria altura (listas, grids com altura fixa).
  final bool scrollable;

  /// Mínimos, máximos e ajuste (conteúdo ou máximo) de largura e altura.
  final AppModalSize size;
  final EdgeInsets padding;

  const AppModalFrame({
    super.key,
    this.type = AppModalType.dialog,
    this.title,
    this.subtitle,
    this.child,
    this.actions = const [],
    this.actionsAxis = AppModalActionsAxis.vertical,
    this.showBackButton = false,
    this.onBack,
    this.scrollable = true,
    this.size = AppModalSize.dialog,
    this.padding = const EdgeInsets.all(32),
  });

  @override
  Widget build(BuildContext context) {
    final theme = ThemeCustom.of(context);
    final content =
        scrollable ? SingleChildScrollView(child: _content()) : _content();

    if (type == AppModalType.sheet) {
      const radius = BorderRadius.vertical(top: Radius.circular(AppRadius.lg));
      final sheetSize = size.maxHeight == null
          ? size.copyWith(maxHeight: MediaQuery.sizeOf(context).height * 0.9)
          : size;
      final box = Container(
        decoration: BoxDecoration(
          color: theme.background,
          borderRadius: radius,
          border: Border.all(color: theme.border),
        ),
        padding: padding.copyWith(
          bottom: padding.bottom + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(top: false, child: content),
      );
      // O bottom sheet força a largura toda: o Align solta para o size valer.
      return Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: sheetSize.apply(box),
      );
    }

    return Dialog(
      backgroundColor: theme.background,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      // Sem o mínimo de 280 do Material: quem manda é o size.
      constraints: const BoxConstraints(),
      child: size.apply(
        Container(
          decoration: BoxDecoration(
            color: theme.background,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: theme.border),
          ),
          padding: padding,
          child: content,
        ),
      ),
    );
  }

  Widget _content() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBackButton) ...[
          AppButton.back(onTap: onBack, tooltip: AppComponentLabels.back),
          const SizedBox(height: 32),
        ],
        if (title != null) AppText.title(title!),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          AppText.subtitle(subtitle!),
        ],
        if (child != null) ...[
          if (title != null || subtitle != null) const SizedBox(height: 28),
          child!,
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 36),
          _actions(),
        ],
      ],
    );
  }

  Widget _actions() {
    if (actionsAxis == AppModalActionsAxis.horizontal) {
      return Row(
        children: [
          for (int i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: actions[i]),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          actions[i],
        ],
      ],
    );
  }
}
