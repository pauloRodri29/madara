import 'package:flutter/animation.dart';

import 'animation_speed.dart';
import 'app_config_animation.dart';
import 'app_curves.dart';

export 'app_curves.dart';

/// Ponto central das animações do app.
///
/// Três camadas:
/// 1. **Tokens**: [AnimationSpeed] (duração) e [AppCurves] (curva).
/// 2. **Presets por intenção** (abaixo): o que se usa no dia a dia.
/// 3. **Override raro**: `AppMotion.expand.copyWith(speed: ...)`.
///
/// ```dart
/// AnimatedContainer(
///   duration: AppMotion.expand.duration,
///   curve: AppMotion.expand.curve,
/// )
/// ```
///
/// Para mudar a sensação do app inteiro, ajuste [scale].
abstract final class AppMotion {
  static double _scale = 1;

  /// Multiplicador global de todas as durações. `1` = normal, `0.5` = tudo
  /// duas vezes mais rápido, `1.5` = mais lento.
  ///
  /// Não chega a zero: animações em loop (`repeat`) não aceitam duração zero.
  static double get scale => _scale;
  static set scale(double value) => _scale = value.clamp(0.1, 3.0);

  /// Hover, foco, troca de cor: resposta imediata.
  static const feedback = AppConfigAnimation(
    speed: AnimationSpeed.fast,
    curve: AppCurves.standard,
  );

  /// Abrir/fechar seção, girar seta, trocar entre dois estados.
  static const expand = AppConfigAnimation(
    speed: AnimationSpeed.normal,
    curve: AppCurves.standard,
  );

  /// Algo aparecendo (fade, slide, zoom de entrada).
  static const enter = AppConfigAnimation(
    speed: AnimationSpeed.normal,
    curve: AppCurves.enter,
  );

  /// Algo saindo.
  static const exit = AppConfigAnimation(
    speed: AnimationSpeed.fast,
    curve: AppCurves.exit,
  );

  /// Scroll programático e troca de página.
  static const scroll = AppConfigAnimation(
    speed: AnimationSpeed.slow,
    curve: AppCurves.enter,
  );

  /// Chamar atenção: giro completo, entrada de tela, destaque.
  static const emphasis = AppConfigAnimation(
    speed: AnimationSpeed.emphasis,
    curve: AppCurves.emphasis,
  );

  /// Abertura de modal (dialog e sheet).
  static const modal = AppConfigAnimation(
    speed: AnimationSpeed.normal,
    curve: AppCurves.enter,
  );

  /// Balão (popover): leve e rápido.
  static const popover = AppConfigAnimation(
    speed: AnimationSpeed.fast,
    curve: AppCurves.enter,
  );

  /// Fechamento de modal.
  static const modalExit = AppConfigAnimation(
    speed: AnimationSpeed.fast,
    curve: AppCurves.exit,
  );

  /// [AnimationStyle] para rotas do Flutter (`showDialog`,
  /// `showModalBottomSheet`).
  static AnimationStyle get modalStyle => AnimationStyle(
        duration: modal.duration,
        curve: modal.curve,
        reverseDuration: modalExit.duration,
        reverseCurve: modalExit.curve,
      );
}
