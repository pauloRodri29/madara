import 'package:flutter/painting.dart';

/// Raios de borda do app, derivados de um único valor base ([md]).
///
/// Mude só o [md] (ou gere com a flag `--radius`): os outros acompanham na
/// mesma proporção.
abstract final class AppRadius {
  /// Raio padrão: botões de texto, cards, popovers. Flag `--radius`.
  static const double md = 15;

  /// Raio pequeno (2/3 do padrão): botões de ícone, chips, campos.
  static const double sm = md * 2 / 3;

  /// Raio grande (4/3 do padrão): dialogs e bottom sheets.
  static const double lg = md * 4 / 3;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
}
