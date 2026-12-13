import 'package:flutter/material.dart';

import '../../motion/app_motion.dart';
import '../button/app_button.dart';
import 'app_component_labels.dart';
import 'app_modal_choice.dart';
import 'app_modal_frame.dart';
import 'app_modal_popover.dart';
import 'app_modal_type.dart';

export 'app_component_labels.dart';
export 'app_modal_choice.dart';
export 'app_modal_frame.dart';
export 'app_modal_type.dart';

/// Ponto único para abrir modais (dialog, bottom sheet e popover) no app.
///
/// - `context` é opcional (menos no popover): sem ele usa o
///   [navigatorKey], que precisa estar no `MaterialApp`. Assim dá para abrir
///   modais de stores e serviços.
/// - Tudo devolve `Future`: o valor passado em [AppModal.close] (ou
///   `Navigator.pop(context, valor)`) volta para quem abriu.
/// - Tamanho via [AppModalSize]: mínimo/máximo de largura e altura e se cada
///   uma acompanha o conteúdo ou ocupa o máximo.
///
/// ```dart
/// // Conteúdo livre, no visual padrão
/// final r = await AppModal.dialog<String>(
///   title: 'Detalhes',
///   child: MeuWidget(),
///   size: AppModalSize(minWidth: 400, maxWidth: 700, maxHeight: 500),
///   actions: [AppButton.text(label: 'OK', onTap: () => AppModal.close('ok'))],
/// );
///
/// // Modal próprio (com estado), só muda como ele é aberto
/// final item = await AppModal.custom<Item>(const SelecionarItemModal());
///
/// // Prontos
/// if (await AppModal.confirm(title: 'Excluir?', danger: true)) { ... }
/// await AppModal.alert(title: 'Atenção', subtitle: '...');
/// final lang = await AppModal.select<String>(title: 'Idioma', options: [...]);
/// final motivo = await AppModal.choice<String>(title: 'Pausar', options: [...]);
/// ```
///
/// Tipos de comportamento (o visual é sempre o [AppModalFrame]):
/// - **Aviso** ([alert]): mostra e fecha.
/// - **Decisão** ([confirm]): sim/não, devolve `bool`.
/// - **Escolha** ([choice], [select]): escolhe um item; `choice` confirma
///   com botão (só ativo com seleção), `select` devolve no toque.
/// - **Livre** ([custom]): modal próprio com estado, desenhado dentro do
///   [AppModalFrame].
abstract final class AppModal {
  /// Navigator global para abrir modais sem `context`. Registre uma vez:
  ///
  /// ```dart
  /// MaterialApp(navigatorKey: AppModal.navigatorKey, ...)
  /// ```
  ///
  /// Se o app já tem uma chave própria, atribua-a aqui no início do app
  /// (`AppModal.navigatorKey = minhaChave;`).
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static BuildContext _context(BuildContext? context) {
    final ctx = context ?? navigatorKey.currentContext;
    if (ctx == null) {
      throw FlutterError(
        'AppModal sem context: passe `context:` ou registre '
        '`navigatorKey: AppModal.navigatorKey` no MaterialApp.',
      );
    }
    return ctx;
  }

  /// Fecha o modal do topo, devolvendo [result] para quem abriu.
  static void close<T extends Object?>([T? result, BuildContext? context]) {
    if (context != null) {
      Navigator.of(context).pop(result);
    } else {
      navigatorKey.currentState?.pop(result);
    }
  }

  static Future<T?> _open<T>({
    required WidgetBuilder builder,
    required AppModalType type,
    BuildContext? context,
    bool barrierDismissible = true,
  }) {
    final ctx = _context(context);
    switch (type) {
      case AppModalType.dialog:
        return showDialog<T>(
          context: ctx,
          barrierDismissible: barrierDismissible,
          animationStyle: AppMotion.modalStyle,
          builder: builder,
        );
      case AppModalType.sheet:
        return showModalBottomSheet<T>(
          context: ctx,
          isDismissible: barrierDismissible,
          enableDrag: barrierDismissible,
          isScrollControlled: true,
          useRootNavigator: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          sheetAnimationStyle: AppMotion.modalStyle,
          // Sem o limite de 640 do Material: quem manda é o AppModalSize.
          constraints: const BoxConstraints(),
          builder: builder,
        );
    }
  }

  /// Abre um widget pronto (os modais específicos do app) sem mexer no
  /// visual nem no tamanho dele. No [AppModalType.sheet] o widget desenha o
  /// próprio fundo.
  static Future<T?> custom<T>(
    Widget child, {
    BuildContext? context,
    AppModalType type = AppModalType.dialog,
    bool barrierDismissible = true,
  }) {
    return _open<T>(
      context: context,
      type: type,
      barrierDismissible: barrierDismissible,
      builder: (ctx) {
        if (type == AppModalType.dialog) return child;
        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: child,
          ),
        );
      },
    );
  }

  /// Abre o conteúdo dentro do visual padrão ([AppModalFrame]).
  static Future<T?> show<T>({
    BuildContext? context,
    AppModalType type = AppModalType.dialog,
    String? title,
    String? subtitle,
    Widget? child,
    List<Widget> actions = const [],
    AppModalActionsAxis actionsAxis = AppModalActionsAxis.vertical,
    bool showBackButton = false,
    bool barrierDismissible = true,
    AppModalSize size = AppModalSize.dialog,
  }) {
    return _open<T>(
      context: context,
      type: type,
      barrierDismissible: barrierDismissible,
      builder: (_) => AppModalFrame(
        type: type,
        title: title,
        subtitle: subtitle,
        actions: actions,
        actionsAxis: actionsAxis,
        showBackButton: showBackButton,
        size: size,
        child: child,
      ),
    );
  }

  /// Atalho de [show] no centro da tela.
  static Future<T?> dialog<T>({
    BuildContext? context,
    String? title,
    String? subtitle,
    Widget? child,
    List<Widget> actions = const [],
    AppModalActionsAxis actionsAxis = AppModalActionsAxis.vertical,
    bool showBackButton = false,
    bool barrierDismissible = true,
    AppModalSize size = AppModalSize.dialog,
  }) =>
      show<T>(
        context: context,
        type: AppModalType.dialog,
        title: title,
        subtitle: subtitle,
        actions: actions,
        actionsAxis: actionsAxis,
        showBackButton: showBackButton,
        barrierDismissible: barrierDismissible,
        size: size,
        child: child,
      );

  /// Atalho de [show] subindo de baixo.
  static Future<T?> sheet<T>({
    BuildContext? context,
    String? title,
    String? subtitle,
    Widget? child,
    List<Widget> actions = const [],
    AppModalActionsAxis actionsAxis = AppModalActionsAxis.vertical,
    bool showBackButton = false,
    bool barrierDismissible = true,
    AppModalSize size = AppModalSize.dialog,
  }) =>
      show<T>(
        context: context,
        type: AppModalType.sheet,
        title: title,
        subtitle: subtitle,
        actions: actions,
        actionsAxis: actionsAxis,
        showBackButton: showBackButton,
        barrierDismissible: barrierDismissible,
        size: size,
        child: child,
      );

  /// Confirmação com Cancelar / Confirmar lado a lado.
  /// Devolve `true` ao confirmar e `false` ao cancelar ou fechar.
  static Future<bool> confirm({
    BuildContext? context,
    AppModalType type = AppModalType.dialog,
    required String title,
    String? subtitle,
    Widget? child,
    String? confirmLabel,
    String? cancelLabel,
    bool danger = false,
    bool showBackButton = true,
    bool barrierDismissible = true,
    AppModalSize size = AppModalSize.dialog,
  }) async {
    final result = await _open<bool>(
      context: context,
      type: type,
      barrierDismissible: barrierDismissible,
      builder: (ctx) {
        return AppModalFrame(
          type: type,
          title: title,
          subtitle: subtitle,
          showBackButton: showBackButton,
          size: size,
          actionsAxis: AppModalActionsAxis.horizontal,
          actions: [
            AppButton.text(
              style: AppButtonStyle.outline,
              label: cancelLabel ?? AppComponentLabels.cancel,
              onTap: () => Navigator.of(ctx).pop(false),
            ),
            AppButton.text(
              style: danger ? AppButtonStyle.danger : AppButtonStyle.primary,
              label: confirmLabel ?? AppComponentLabels.confirm,
              onTap: () => Navigator.of(ctx).pop(true),
            ),
          ],
          child: child,
        );
      },
    );
    return result ?? false;
  }

  /// Aviso com um único botão.
  static Future<void> alert({
    BuildContext? context,
    AppModalType type = AppModalType.dialog,
    required String title,
    String? subtitle,
    Widget? child,
    String? buttonLabel,
    bool barrierDismissible = true,
    AppModalSize size = AppModalSize.dialog,
  }) {
    return _open<void>(
      context: context,
      type: type,
      barrierDismissible: barrierDismissible,
      builder: (ctx) {
        return AppModalFrame(
          type: type,
          title: title,
          subtitle: subtitle,
          size: size,
          actions: [
            AppButton.text(
              style: AppButtonStyle.primary,
              label: buttonLabel ?? AppComponentLabels.ok,
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
          child: child,
        );
      },
    );
  }

  /// Balão colado no widget de [context] (embaixo; em cima se não couber).
  ///
  /// Fecha com clique fora, com [close] e, se [closeOnHoverExit], quando o
  /// mouse fica fora do balão e do botão por [hoverExitDelay].
  ///
  /// Tamanho padrão: do conteúdo, largura até 360 ([AppModalSize.popover]).
  ///
  /// [context] precisa ser o do próprio botão: se o `onTap` estiver no
  /// `build` de um widget maior, envolva o botão num `Builder`.
  /// ```dart
  /// Builder(builder: (ctx) => AppButton.icon(
  ///   icon: ..., onTap: () => AppModal.popover(context: ctx, child: Menu()),
  /// ))
  /// ```
  static Future<T?> popover<T>({
    required BuildContext context,
    required Widget child,
    double offset = 8,
    AppModalSize size = AppModalSize.popover,
    EdgeInsets padding = const EdgeInsets.all(16),
    bool closeOnHoverExit = true,
    Duration hoverExitDelay = const Duration(seconds: 1),
  }) {
    return showAppPopover<T>(
      anchorContext: context,
      offset: offset,
      size: size,
      padding: padding,
      closeOnHoverExit: closeOnHoverExit,
      hoverExitDelay: hoverExitDelay,
      child: child,
    );
  }

  /// Escolha com Confirmar: o botão só ativa com uma opção selecionada.
  /// Devolve o `value` escolhido (ou `null` se fechar).
  ///
  /// [look]: `chip` (motivos, filtros) ou `card` (idioma, processo).
  /// [columns]: grade de N colunas; sem ele as opções quebram linha.
  static Future<T?> choice<T>({
    BuildContext? context,
    required String title,
    String? subtitle,
    required List<AppModalOption<T>> options,
    T? initialValue,
    AppChoiceLook look = AppChoiceLook.chip,
    AppTone tone = AppTone.primary,
    int? columns,
    String? confirmLabel,
    AppButtonStyle? confirmStyle,
    bool showBackButton = true,
    bool barrierDismissible = true,
    AppModalSize size = AppModalSize.dialog,
  }) {
    return _open<T>(
      context: context,
      type: AppModalType.dialog,
      barrierDismissible: barrierDismissible,
      builder: (_) => AppChoiceModal<T>(
        title: title,
        subtitle: subtitle,
        options: options,
        initialValue: initialValue,
        look: look,
        tone: tone,
        columns: columns,
        confirmLabel: confirmLabel,
        confirmStyle: confirmStyle,
        showBackButton: showBackButton,
        size: size,
      ),
    );
  }

  /// Lista de opções; devolve o `value` da opção tocada (ou `null` se fechar).
  static Future<T?> select<T>({
    BuildContext? context,
    AppModalType type = AppModalType.dialog,
    required String title,
    String? subtitle,
    required List<AppModalOption<T>> options,
    bool showBackButton = true,
    bool barrierDismissible = true,
    AppModalSize size = AppModalSize.dialog,
  }) {
    return _open<T>(
      context: context,
      type: type,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => AppModalFrame(
        type: type,
        title: title,
        subtitle: subtitle,
        showBackButton: showBackButton,
        size: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < options.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              AppButton.text(
                style: AppButtonStyle.outline,
                label: options[i].label,
                onTap: () => Navigator.of(ctx).pop(options[i].value),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
