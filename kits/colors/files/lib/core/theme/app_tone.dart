import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'theme_custom.dart';

/// O "quê" da cor de um componente, independente da forma.
///
/// Um botão, um card ou um chip recebem um tom; a variante (cheio, contorno,
/// suave…) decide como a cor é pintada.
enum AppTone {
  /// Ação principal.
  primary,

  /// Informação neutra.
  info,

  /// Sucesso, concluído.
  success,

  /// Confirmado, aprovado.
  confirmed,

  /// Atenção, pausa.
  warning,

  /// Erro, ação destrutiva.
  danger,

  /// Crítico, bloqueante.
  critical,

  /// Cinza do tema (texto apagado).
  neutral,

  /// Contraste do tema: escuro no claro, claro no escuro.
  contrast;

  /// Cor do tom no tema.
  Color color(ThemeCustom theme) => switch (this) {
        AppTone.primary => theme.primary,
        AppTone.info => theme.info,
        AppTone.success => theme.success,
        AppTone.confirmed => theme.confirmed,
        AppTone.warning => theme.warning,
        AppTone.danger => theme.danger,
        AppTone.critical => theme.critical,
        AppTone.neutral => theme.hint,
        AppTone.contrast => theme.text,
      };

  /// Cor do conteúdo (texto, ícone) quando o tom é o fundo.
  ///
  /// Para a cor principal, que pode ser qualquer uma (`--primary`), escolhe
  /// branco ou preto pelo brilho; os status já garantem contraste com branco.
  Color onColor(ThemeCustom theme) => switch (this) {
        AppTone.contrast => theme.inverseText,
        AppTone.primary =>
          ThemeData.estimateBrightnessForColor(theme.primary) == Brightness.dark
              ? AppColors.white
              : AppColors.black,
        _ => AppColors.white,
      };

  /// Fundo suave do tom (15%).
  Color soft(ThemeCustom theme) => theme.soft(color(theme));
}
