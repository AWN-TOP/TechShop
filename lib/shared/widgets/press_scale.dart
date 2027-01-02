import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Enveloppe son enfant d'une animation d'échelle au survol et au toucher.
class PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final double hoverScale;
  final bool haptics;

  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.hoverScale = 1.015,
    this.haptics = true,
  });

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _setHovered(bool value) {
    if (_hovered != value) setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          if (widget.haptics) HapticFeedback.selectionClick();
          _setPressed(true);
        },
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed
              ? widget.pressedScale
              : (_hovered ? widget.hoverScale : 1.0),
          duration: Duration(milliseconds: _pressed ? 90 : 160),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Ajoute un retour de survol et d'appui à un widget qui gère déjà son tap.
///
/// Contrairement à [PressScale], ce widget n'intercepte pas le geste : il
/// écoute seulement le pointeur pour ne jamais casser l'InkWell enfant.
class HoverLift extends StatefulWidget {
  final Widget child;
  final double hoverScale;
  final double pressedScale;

  const HoverLift({
    super.key,
    required this.child,
    this.hoverScale = 1.012,
    this.pressedScale = 0.988,
  });

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: _pressed
              ? widget.pressedScale
              : (_hovered ? widget.hoverScale : 1.0),
          duration: Duration(milliseconds: _pressed ? 90 : 170),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
