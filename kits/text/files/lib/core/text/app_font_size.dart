/// Escala de tamanhos de fonte do app.
///
/// Os papéis do [AppText] (`.title`, `.body`…) já escolhem o tamanho; use a
/// escala direto só quando nenhum papel serve.
abstract final class AppFontSize {
  /// 10: rótulos mínimos.
  static const double xs = 10;

  /// 12: legendas (`AppText.caption`).
  static const double sm = 12;

  /// 14.5: subtítulos e rótulos (`AppText.subtitle`, `.label`).
  static const double md = 14.5;

  /// 16: texto corrido (`AppText.body`).
  static const double base = 16;

  /// 18
  static const double lg = 18;

  /// 20
  static const double xl = 20;

  /// 25
  static const double xxl = 25;

  /// 32
  static const double xxxl = 32;

  /// 38: títulos de tela e de modal (`AppText.title`).
  static const double display = 38;
}
