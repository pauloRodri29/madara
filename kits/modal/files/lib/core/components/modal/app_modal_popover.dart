import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../motion/app_motion.dart';
import '../../theme/app_radius.dart';
import '../../theme/theme_custom.dart';
import 'app_modal_type.dart';

/// Abre um balão colado no widget de [anchorContext]. Use via
/// `AppModal.popover`.
Future<T?> showAppPopover<T>({
  required BuildContext anchorContext,
  required Widget child,
  double offset = 8,
  AppModalSize size = AppModalSize.popover,
  EdgeInsets padding = const EdgeInsets.all(16),
  bool closeOnHoverExit = true,
  Duration hoverExitDelay = const Duration(seconds: 1),
}) {
  final navigator = Navigator.of(anchorContext, rootNavigator: true);
  final anchorBox = anchorContext.findRenderObject() as RenderBox;
  final navigatorBox = navigator.context.findRenderObject() as RenderBox;
  final topLeft = anchorBox.localToGlobal(Offset.zero, ancestor: navigatorBox);
  final anchorRect = topLeft & anchorBox.size;

  return navigator.push<T>(
    _AppPopoverRoute<T>(
      anchorRect: anchorRect,
      offset: offset,
      size: size,
      padding: padding,
      closeOnHoverExit: closeOnHoverExit,
      hoverExitDelay: hoverExitDelay,
      child: child,
    ),
  );
}

class _AppPopoverRoute<T> extends PopupRoute<T> {
  final Rect anchorRect;
  final double offset;
  final AppModalSize size;
  final EdgeInsets padding;
  final bool closeOnHoverExit;
  final Duration hoverExitDelay;
  final Widget child;

  _AppPopoverRoute({
    required this.anchorRect,
    required this.offset,
    required this.size,
    required this.padding,
    required this.closeOnHoverExit,
    required this.hoverExitDelay,
    required this.child,
  });

  // O fundo (clique fora / mouse fora) é desenhado em _AppPopoverBody.
  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => AppMotion.popover.duration;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) {
    return _AppPopoverBody(route: this);
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final curved = CurvedAnimation(parent: animation, curve: AppMotion.popover.curve);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
        child: child,
      ),
    );
  }
}

class _AppPopoverBody extends StatefulWidget {
  final _AppPopoverRoute route;

  const _AppPopoverBody({required this.route});

  @override
  State<_AppPopoverBody> createState() => _AppPopoverBodyState();
}

class _AppPopoverBodyState extends State<_AppPopoverBody> {
  Timer? _hoverTimer;

  _AppPopoverRoute get route => widget.route;

  void _close() {
    _hoverTimer?.cancel();
    if (route.isCurrent) Navigator.of(context).pop();
  }

  // Mouse na área de fora: fecha depois do atraso, a não ser que volte.
  void _onEnterOutside() {
    if (!route.closeOnHoverExit) return;
    _hoverTimer?.cancel();
    _hoverTimer = Timer(route.hoverExitDelay, _close);
  }

  void _onExitOutside() => _hoverTimer?.cancel();

  @override
  void dispose() {
    _hoverTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeCustom.of(context);
    final anchor = route.anchorRect;

    return Stack(
      children: [
        // Fora do balão: clique fecha; mouse aqui inicia o fechamento.
        Positioned.fill(
          child: MouseRegion(
            onEnter: (_) => _onEnterOutside(),
            onExit: (_) => _onExitOutside(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _close,
            ),
          ),
        ),
        // Área do botão de origem: conta como "dentro" para o mouse.
        Positioned.fromRect(
          rect: anchor,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _close,
          ),
        ),
        CustomSingleChildLayout(
          delegate: _PopoverLayout(anchor: anchor, offset: route.offset),
          child: route.size.apply(
            Material(
              color: theme.background,
              elevation: 8,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mdAll,
                side: BorderSide(color: theme.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: route.padding,
                child: SingleChildScrollView(child: route.child),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Embaixo do botão; se não couber, em cima. Nunca sai da tela.
class _PopoverLayout extends SingleChildLayoutDelegate {
  final Rect anchor;
  final double offset;
  static const double _margin = 8;

  _PopoverLayout({required this.anchor, required this.offset});

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final maxHeight = max(
      anchor.top - offset - _margin,
      constraints.maxHeight - anchor.bottom - offset - _margin,
    );
    return BoxConstraints(
      maxWidth: constraints.maxWidth - _margin * 2,
      maxHeight: max(0, maxHeight),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final spaceBelow = size.height - anchor.bottom - offset - _margin;
    final fitsBelow = childSize.height <= spaceBelow;
    final spaceAbove = anchor.top - offset - _margin;

    final y = (fitsBelow || spaceBelow >= spaceAbove)
        ? anchor.bottom + offset
        : anchor.top - offset - childSize.height;

    final x = anchor.left
        .clamp(_margin, max(_margin, size.width - childSize.width - _margin))
        .toDouble();

    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      old.anchor != anchor || old.offset != offset;
}
