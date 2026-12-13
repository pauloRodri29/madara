import 'package:flutter/animation.dart';

/// Curvas de animação do app, nomeadas pela **intenção**.
///
/// São só estas. Se nenhuma serve, o caso provavelmente é um preset novo em
/// `AppMotion`, não uma curva nova solta no código.
abstract final class AppCurves {
  /// Padrão: acelera e desacelera (expandir, trocar estado, girar).
  static const Curve standard = Curves.easeInOut;

  /// Algo entrando ou indo até um ponto: sai rápido e assenta devagar
  /// (aparecer, scroll até o item).
  static const Curve enter = Curves.easeOut;

  /// Algo saindo: começa devagar e acelera.
  static const Curve exit = Curves.easeIn;

  /// Destaque: passa um pouco do ponto e volta.
  static const Curve emphasis = Curves.easeOutBack;

  /// Velocidade constante (hover simples, progresso, giro contínuo).
  static const Curve linear = Curves.linear;
}
