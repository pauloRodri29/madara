import 'package:flutter/material.dart';

import '../theme/theme_custom.dart';
import 'app_font_size.dart';
import 'app_font_weight.dart';

/// Papel de um texto: define tamanho, peso, cor e linhas padrão.
enum AppTextRole { title, subtitle, body, label, caption }

/// Texto do app, por papel.
///
/// ```dart
/// AppText.title('Pedidos')
/// AppText.subtitle('Escolha um para continuar')
/// AppText.body('Total de *3 itens* no carrinho')   // *...* sai em negrito
/// AppText.label('Nome', color: theme.primary)
/// AppText.caption('Atualizado agora')
/// ```
///
/// Trechos entre asteriscos (`*assim*`) saem em negrito, sem os asteriscos.
/// Desligue com `boldMarkup: false` para texto que pode conter `*`.
///
/// A cor padrão vem do tema ([ThemeCustom]): [ThemeCustom.text] ou
/// [ThemeCustom.hint] nos papéis apagados (subtitle, caption).
class AppText extends StatelessWidget {
  const AppText(
    this.text, {
    super.key,
    this.role = AppTextRole.body,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.textAlign,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontStyle,
    this.overflow = TextOverflow.ellipsis,
    this.boldMarkup = true,
  });

  /// Título de tela ou modal: 38, negrito, até 2 linhas.
  const AppText.title(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.textAlign,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontStyle,
    this.overflow = TextOverflow.ellipsis,
    this.boldMarkup = true,
  }) : role = AppTextRole.title;

  /// Apoio ao título: 14.5, cor apagada, até 5 linhas.
  const AppText.subtitle(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.textAlign,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontStyle,
    this.overflow = TextOverflow.ellipsis,
    this.boldMarkup = true,
  }) : role = AppTextRole.subtitle;

  /// Texto corrido: 16.
  const AppText.body(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.textAlign,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontStyle,
    this.overflow = TextOverflow.ellipsis,
    this.boldMarkup = true,
  }) : role = AppTextRole.body;

  /// Rótulo de campo, botão ou opção: 14.5, semi-negrito.
  const AppText.label(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.textAlign,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontStyle,
    this.overflow = TextOverflow.ellipsis,
    this.boldMarkup = true,
  }) : role = AppTextRole.label;

  /// Legenda: 12, cor apagada.
  const AppText.caption(
    this.text, {
    super.key,
    this.color,
    this.fontSize,
    this.fontWeight,
    this.maxLines,
    this.textAlign,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.fontStyle,
    this.overflow = TextOverflow.ellipsis,
    this.boldMarkup = true,
  }) : role = AppTextRole.caption;

  final String text;
  final AppTextRole role;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final int? maxLines;
  final TextAlign? textAlign;
  final double? height;
  final double? letterSpacing;
  final TextDecoration? decoration;
  final FontStyle? fontStyle;
  final TextOverflow overflow;

  /// `*trecho*` em negrito. `false` mostra os asteriscos como texto.
  final bool boldMarkup;

  /// Estilo final do papel no tema de [context], com os ajustes da chamada.
  TextStyle resolveStyle(BuildContext context) {
    final theme = ThemeCustom.of(context);
    final base = switch (role) {
      AppTextRole.title => TextStyle(
          fontSize: AppFontSize.display,
          fontWeight: AppFontWeight.bold,
          height: 1.1,
          color: theme.text,
        ),
      AppTextRole.subtitle => TextStyle(
          fontSize: AppFontSize.md,
          fontWeight: AppFontWeight.regular,
          color: theme.hint,
        ),
      AppTextRole.body => TextStyle(
          fontSize: AppFontSize.base,
          fontWeight: AppFontWeight.regular,
          color: theme.text,
        ),
      AppTextRole.label => TextStyle(
          fontSize: AppFontSize.md,
          fontWeight: AppFontWeight.semiBold,
          color: theme.text,
        ),
      AppTextRole.caption => TextStyle(
          fontSize: AppFontSize.sm,
          fontWeight: AppFontWeight.regular,
          color: theme.hint,
        ),
    };
    return base.copyWith(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      decorationColor: decoration == null ? null : (color ?? base.color),
      fontStyle: fontStyle,
    );
  }

  int? get _defaultMaxLines => switch (role) {
        AppTextRole.title => 2,
        AppTextRole.subtitle => 5,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final style = resolveStyle(context);
    final lines = maxLines ?? _defaultMaxLines;
    if (!boldMarkup || !text.contains('*')) {
      return Text(
        text,
        style: style,
        maxLines: lines,
        overflow: overflow,
        textAlign: textAlign,
      );
    }
    return Text.rich(
      TextSpan(children: boldSpans(text, style)),
      style: style,
      maxLines: lines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }

  /// Divide [text] em trechos, com `*negrito*` em [AppFontWeight.bold].
  /// Um `*` sem par fica como texto.
  static List<TextSpan> boldSpans(String text, TextStyle style) {
    final spans = <TextSpan>[];
    final bold = style.copyWith(fontWeight: AppFontWeight.bold);
    var last = 0;
    for (final m in RegExp(r'\*([^*]+)\*').allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(TextSpan(text: m.group(1), style: bold));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return spans;
  }
}
