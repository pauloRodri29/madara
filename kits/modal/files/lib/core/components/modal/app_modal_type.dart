import 'package:flutter/widgets.dart';

/// Onde o conteúdo aparece.
enum AppModalType {
  /// Centro da tela, fundo escurecido.
  dialog,

  /// Sobe da parte de baixo da tela.
  sheet,
}

/// Direção dos botões de [AppModalFrame.actions].
enum AppModalActionsAxis {
  /// Um embaixo do outro, largura total.
  vertical,

  /// Lado a lado, dividindo a largura.
  horizontal,
}

/// Como uma dimensão (largura ou altura) se ajusta.
enum AppModalFit {
  /// Do tamanho do conteúdo, respeitando o mínimo e o máximo.
  content,

  /// Ocupa o máximo: o `max` informado ou, sem ele, todo o espaço disponível.
  fill,
}

/// Tamanho de um modal: mínimos, máximos e se cada dimensão acompanha o
/// conteúdo ou ocupa o máximo.
///
/// ```dart
/// AppModalSize(minWidth: 300, maxWidth: 500)                    // largura do conteúdo, entre 300 e 500
/// AppModalSize(maxWidth: 800, widthFit: AppModalFit.fill)       // sempre 800 (ou a tela, se menor)
/// AppModalSize(widthFit: AppModalFit.fill, heightFit: AppModalFit.fill) // tela toda (menos margens)
/// AppModalSize(minHeight: 200, maxHeight: 400)                  // altura do conteúdo, entre 200 e 400
/// ```
///
/// Com [AppModalFit.content] na largura o conteúdo é medido
/// (`IntrinsicWidth`): `ListView`, `GridView` e `LayoutBuilder` não podem ser
/// medidos, então para eles use [AppModalFit.fill] ou um `maxWidth` com fill.
@immutable
class AppModalSize {
  final double? minWidth;
  final double? maxWidth;
  final double? minHeight;
  final double? maxHeight;
  final AppModalFit widthFit;
  final AppModalFit heightFit;

  const AppModalSize({
    this.minWidth,
    this.maxWidth,
    this.minHeight,
    this.maxHeight,
    this.widthFit = AppModalFit.content,
    this.heightFit = AppModalFit.content,
  });

  /// Padrão do dialog e do sheet: largura 600 fixa, altura do conteúdo.
  static const dialog = AppModalSize(maxWidth: 600, widthFit: AppModalFit.fill);

  /// Padrão do popover: tudo do tamanho do conteúdo, largura até 360.
  static const popover = AppModalSize(maxWidth: 360);

  AppModalSize copyWith({
    double? minWidth,
    double? maxWidth,
    double? minHeight,
    double? maxHeight,
    AppModalFit? widthFit,
    AppModalFit? heightFit,
  }) {
    return AppModalSize(
      minWidth: minWidth ?? this.minWidth,
      maxWidth: maxWidth ?? this.maxWidth,
      minHeight: minHeight ?? this.minHeight,
      maxHeight: maxHeight ?? this.maxHeight,
      widthFit: widthFit ?? this.widthFit,
      heightFit: heightFit ?? this.heightFit,
    );
  }

  /// Aplica o tamanho em [child] (a caixa já decorada do modal).
  /// O pai precisa passar restrições soltas (não justas).
  Widget apply(Widget child) {
    Widget result = child;
    if (widthFit == AppModalFit.content) {
      result = IntrinsicWidth(child: result);
    }
    result = SizedBox(
      width: widthFit == AppModalFit.fill ? double.infinity : null,
      height: heightFit == AppModalFit.fill ? double.infinity : null,
      child: result,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth ?? 0,
        maxWidth: maxWidth ?? double.infinity,
        minHeight: minHeight ?? 0,
        maxHeight: maxHeight ?? double.infinity,
      ),
      child: result,
    );
  }
}

/// Opção de [AppModal.select], [AppModal.choice] e [AppChoiceGroup].
class AppModalOption<T> {
  final String label;
  final T value;

  /// Texto pequeno de apoio (ex.: setor, código). Só no visual card.
  final String? caption;

  /// Ícone/emoji antes do texto. Só no visual card.
  final Widget? leading;

  const AppModalOption({
    required this.label,
    required this.value,
    this.caption,
    this.leading,
  });
}
