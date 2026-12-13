import 'package:flutter/material.dart';

import '../../motion/app_motion.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_tone.dart';
import '../../theme/theme_custom.dart';
import 'app_card_colors.dart';

/// Card do app: superfície com borda, raio e estados de seleção.
///
/// ```dart
/// AppCard(child: Text('Pedido #12'))
/// AppCard(
///   selected: item == escolhido,
///   onTap: () => setState(() => escolhido = item),
///   child: Text(item.nome),
/// )
/// AppCard(state: AppCardState.muted, child: Text('Indisponível'))
/// AppCard(tone: AppTone.warning, selected: true, child: Text('Pendente'))
/// ```
///
/// A troca de estado é animada com `AppMotion.feedback`. Cores sob medida:
/// [color] e [borderColor] vencem o estado.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.state,
    this.tone = AppTone.primary,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.width,
    this.height,
    this.radius,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Atalho para [AppCardState.selected]. Ignorado se [state] vier.
  final bool selected;

  /// Estado visual explícito.
  final AppCardState? state;

  /// Cor dos estados ativos (selecionado, arrastando).
  final AppTone tone;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;

  /// Raio da borda. Padrão: [AppRadius.md].
  final double? radius;
  final Color? color;
  final Color? borderColor;

  AppCardState get _state => state ?? AppCardState.from(selected: selected);

  @override
  Widget build(BuildContext context) {
    final theme = ThemeCustom.of(context);
    final s = _state;
    final r = BorderRadius.circular(radius ?? AppRadius.md);
    final motion = AppMotion.feedback;

    return AnimatedContainer(
      duration: motion.duration,
      curve: motion.curve,
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        color: color ?? AppCardColors.surface(theme, s, tone: tone),
        borderRadius: r,
        border: Border.all(
          color: borderColor ?? AppCardColors.border(theme, s, tone: tone),
          width: AppCardColors.borderWidth(s),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: r,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
