/// Alturas padrão dos botões.
///
/// Use em `AppButtonStyle.copyWith(height: AppButtonSize.sm.height)`.
enum AppButtonSize {
  /// 40
  sm(40),

  /// 50: botões de ícone, filtros, busca, voltar.
  md(50),

  /// 55: botão de texto (confirmar/cancelar).
  lg(55),

  /// 68: linhas de formulário e ícones expandidos.
  xl(68);

  const AppButtonSize(this.height);

  final double height;
}
