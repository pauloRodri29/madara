import 'package:flutter/material.dart';

import '../../motion/app_config_animation.dart';
import '../../motion/app_motion.dart';
import '../../theme/theme_custom.dart';

/// Como o [AnimatedCard] reage a `isActive`.
enum AnimatedCardType {
  /// Mostra [AnimatedCard.hiddenChild] abaixo de [AnimatedCard.visibleChild].
  expanded,

  /// Troca a cor de fundo.
  color,

  /// Aumenta ou diminui a escala.
  size,
}

/// Card que anima entre ativo e inativo: expandir, trocar cor ou escala.
///
/// ```dart
/// AnimatedCard.expanded(
///   isActive: aberto,
///   visibleChild: Text('Detalhes'),
///   hiddenChild: Text('Conteúdo extra'),
/// )
/// AnimatedCard.color(isActive: emFoco, child: Text('Item'))
/// AnimatedCard.size(isActive: hover, child: Icon(Icons.star))
/// ```
///
/// Duração e curva vêm de [config] (padrão: `AppMotion.expand`).
class AnimatedCard extends StatelessWidget {
  const AnimatedCard.expanded({
    super.key,
    required this.isActive,
    required Widget this.visibleChild,
    required Widget this.hiddenChild,
    this.config = AppMotion.expand,
  })  : type = AnimatedCardType.expanded,
        child = null,
        activeColor = null,
        inactiveColor = null,
        activeScale = 1,
        inactiveScale = 1;

  const AnimatedCard.color({
    super.key,
    required this.isActive,
    required Widget this.child,
    this.activeColor,
    this.inactiveColor,
    this.config = AppMotion.expand,
  })  : type = AnimatedCardType.color,
        visibleChild = null,
        hiddenChild = null,
        activeScale = 1,
        inactiveScale = 1;

  const AnimatedCard.size({
    super.key,
    required this.isActive,
    required Widget this.child,
    this.activeScale = 1.2,
    this.inactiveScale = 1,
    this.config = AppMotion.expand,
  })  : type = AnimatedCardType.size,
        visibleChild = null,
        hiddenChild = null,
        activeColor = null,
        inactiveColor = null;

  final AnimatedCardType type;
  final bool isActive;
  final AppConfigAnimation config;
  final Widget? child;
  final Widget? visibleChild;
  final Widget? hiddenChild;

  /// Padrão: superfície do tema.
  final Color? activeColor;

  /// Padrão: fundo do tema.
  final Color? inactiveColor;
  final double activeScale;
  final double inactiveScale;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      AnimatedCardType.expanded => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            visibleChild!,
            ClipRect(
              child: AnimatedAlign(
                alignment: Alignment.topLeft,
                heightFactor: isActive ? 1 : 0,
                duration: config.duration,
                curve: config.curve,
                child: IgnorePointer(
                  ignoring: !isActive,
                  child: ExcludeSemantics(
                    excluding: !isActive,
                    child: hiddenChild!,
                  ),
                ),
              ),
            ),
          ],
        ),
      AnimatedCardType.color => AnimatedContainer(
          duration: config.duration,
          curve: config.curve,
          color: isActive
              ? activeColor ?? ThemeCustom.of(context).surface
              : inactiveColor ?? ThemeCustom.of(context).background,
          child: child,
        ),
      AnimatedCardType.size => AnimatedScale(
          duration: config.duration,
          curve: config.curve,
          scale: isActive ? activeScale : inactiveScale,
          child: child,
        ),
    };
  }
}
