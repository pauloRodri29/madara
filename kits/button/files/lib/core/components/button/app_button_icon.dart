import 'package:flutter/widgets.dart';

/// Ícone de um `AppButton`.
///
/// Cor e tamanho vêm do estilo do botão (`foreground`/`iconColor` e
/// `iconSize`), para que o ícone acompanhe o estilo sem configuração extra.
///
/// ```dart
/// AppButtonIcon.material(Icons.search)
/// AppButtonIcon.builder((color, size) => SvgPicture.asset(
///   'assets/icons/filtro.svg', width: size, height: size,
///   colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
/// ))
/// ```
sealed class AppButtonIcon {
  const AppButtonIcon();

  /// Ícone do Material ou de qualquer fonte de ícones ([IconData]).
  const factory AppButtonIcon.material(IconData data) = _MaterialButtonIcon;

  /// Qualquer widget (SVG, imagem, Lottie), recebendo a cor e o tamanho do
  /// estilo do botão.
  const factory AppButtonIcon.builder(
    Widget Function(Color color, double size) builder,
  ) = _BuilderButtonIcon;

  Widget build({required Color color, required double size});
}

final class _MaterialButtonIcon extends AppButtonIcon {
  const _MaterialButtonIcon(this.data);

  final IconData data;

  @override
  Widget build({required Color color, required double size}) =>
      Icon(data, size: size, color: color);
}

final class _BuilderButtonIcon extends AppButtonIcon {
  const _BuilderButtonIcon(this.builder);

  final Widget Function(Color color, double size) builder;

  @override
  Widget build({required Color color, required double size}) =>
      SizedBox.square(dimension: size, child: builder(color, size));
}
