/// Textos fixos dos componentes (botões padrão dos modais, estados vazios).
///
/// Os padrões estão em português. Para outro idioma, ou para ligar às
/// traduções do app, troque no início do app e sempre que o idioma mudar:
///
/// ```dart
/// AppComponentLabels.confirm = 'Confirm';
/// AppComponentLabels.cancel = 'Cancel';
/// ```
///
/// Cada chamada também aceita o texto por parâmetro (`confirmLabel`,
/// `cancelLabel`…), que vence o padrão.
abstract final class AppComponentLabels {
  static String confirm = 'Confirmar';
  static String cancel = 'Cancelar';
  static String ok = 'OK';
  static String back = 'Voltar';
  static String empty = 'Nenhuma opção disponível';

  /// Volta tudo para os padrões em português.
  static void reset() {
    confirm = 'Confirmar';
    cancel = 'Cancelar';
    ok = 'OK';
    back = 'Voltar';
    empty = 'Nenhuma opção disponível';
  }
}
