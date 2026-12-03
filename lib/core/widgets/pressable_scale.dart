import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';

/// Scales its child down slightly while pressed, then springs back.
///
/// Two modes:
/// * With [onTap] / [onLongPress] it owns the gesture and fires haptics.
/// * Without them it listens to raw pointers and stays out of the gesture
///   arena, so an inner `InkWell`, `IconButton` or `FloatingActionButton`
///   keeps its ripple, semantics and keyboard activation.
///
/// The scale is skipped when reduce-motion is requested.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
    this.duration = AppMotion.fast,
    this.behavior = HitTestBehavior.opaque,
    this.haptics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Scale applied while pressed. 0.96 is the app-wide default.
  final double scale;
  final Duration duration;
  final HitTestBehavior behavior;

  /// Fire [AppHaptics.selection] / [AppHaptics.medium] with the gesture.
  final bool haptics;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;
  Offset? _downPosition;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handleTap() {
    if (widget.haptics) AppHaptics.selection(context);
    widget.onTap?.call();
  }

  void _handleLongPress() {
    if (widget.haptics) AppHaptics.medium(context);
    widget.onLongPress?.call();
  }

  // Raw-pointer mode (child owns the gesture). A drag beyond [_slop] means the
  // user is scrolling, not pressing, so the scale is released.
  static const double _slop = 12;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    final duration = reduceMotion ? Duration.zero : widget.duration;
    final ownsGesture =
        widget.onTap != null || widget.onLongPress != null;

    final scaled = AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: duration,
      curve: _pressed ? AppMotion.easeOutCubic : AppMotion.gentleSpring,
      child: widget.child,
    );

    if (ownsGesture) {
      return GestureDetector(
        behavior: widget.behavior,
        onTap: widget.onTap == null ? null : _handleTap,
        onLongPress: widget.onLongPress == null ? null : _handleLongPress,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: scaled,
      );
    }

    return Listener(
      behavior: widget.behavior,
      onPointerDown: (event) {
        _downPosition = event.position;
        _setPressed(true);
      },
      onPointerMove: (event) {
        final start = _downPosition;
        if (start != null && (event.position - start).distance > _slop) {
          _setPressed(false);
        }
      },
      onPointerUp: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      onPointerCancel: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      child: scaled,
    );
  }
}
