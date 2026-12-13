import 'package:flutter/painting.dart';

/// Paleta do app: a **única** fonte de cores.
///
/// Os widgets não usam esta classe direto: leem as cores do tema atual com
/// `ThemeCustom.of(context)`, que monta o claro e o escuro a partir daqui.
///
/// As cores de status são as mesmas nos dois temas, com texto sempre branco
/// por cima (contraste de 5:1 ou mais). O fundo suave de cada uma é a própria
/// cor com 15% de opacidade (`ThemeCustom.soft`).
abstract final class AppColors {
  // ── Marca ────────────────────────────────────────────────────────────────

  /// Cor principal: botões primários, seleção, links. Flag `--primary`.
  static const primary = Color(0xFF02A2FF);

  // ── Status ───────────────────────────────────────────────────────────────

  /// Informação neutra. Flag `--info`.
  static const info = Color(0xFF0B6BCB);

  /// Sucesso, concluído. Flag `--success`.
  static const success = Color(0xFF1E7B4F);

  /// Confirmado, aprovado. Flag `--confirmed`.
  static const confirmed = Color(0xFF0F6B5C);

  /// Atenção, pausa, pendência. Flag `--warning`.
  static const warning = Color(0xFFB45309);

  /// Erro, ação destrutiva. Flag `--danger`.
  static const danger = Color(0xFFC0392B);

  /// Crítico, bloqueante. Flag `--critical`.
  static const critical = Color(0xFF8E1B1B);

  // ── Neutros: tema claro ──────────────────────────────────────────────────

  static const lightBackground = Color(0xFFFAFDFD);
  static const lightSurface = Color(0xFFEFEFEF);
  static const lightBorder = Color(0xFFE1E1E1);
  static const lightHint = Color(0xFF6E6E70);
  static const lightText = Color(0xFF11080E);

  // ── Neutros: tema escuro ─────────────────────────────────────────────────

  static const darkBackground = Color(0xFF0E0A0D);
  static const darkSurface = Color(0xFF1A1620);
  static const darkBorder = Color(0xFF2C2933);
  static const darkHint = Color(0xFF9A9A9E);
  static const darkText = Color(0xFFFDFDFD);

  // ── Base ─────────────────────────────────────────────────────────────────

  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Color(0x00000000);
}
