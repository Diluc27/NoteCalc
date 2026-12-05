import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/tokens/app_design_tokens.dart';

/// Swipe-left-to-delete surface with an animated deletion background.
///
/// The card follows the finger, revealing a soft destructive panel; past
/// [_threshold] the swipe commits (with a medium haptic) and the list removes
/// the row with its own exit animation. Releasing short of the threshold
/// springs the card back on [AppMotion.gentleSpring].
///
/// A custom gesture is used instead of `Dismissible` because the row is
/// removed by the data stream (and can be undone), not by the widget itself.
class SwipeToDelete extends StatefulWidget {
  const SwipeToDelete({
    super.key,
    required this.child,
    required this.onDelete,
    this.enabled = true,
    this.radius,
    this.semanticLabel = 'Delete',
  });

  final Widget child;
  final VoidCallback onDelete;
  final bool enabled;
  final double? radius;
  final String semanticLabel;

  @override
  State<SwipeToDelete> createState() => _SwipeToDeleteState();
}

class _SwipeToDeleteState extends State<SwipeToDelete> {
  static const double _threshold = 88;
  static const double _maxDrag = 124;

  double _drag = 0;
  bool _dragging = false;

  void _onStart(DragStartDetails details) {
    if (!widget.enabled) return;
    setState(() => _dragging = true);
  }

  void _onUpdate(DragUpdateDetails details) {
    if (!widget.enabled) return;
    setState(() {
      _drag = (_drag + details.delta.dx).clamp(-_maxDrag, 0);
    });
  }

  void _onEnd(DragEndDetails details) {
    if (!widget.enabled) return;
    final commit = _drag <= -_threshold;
    setState(() {
      _dragging = false;
      _drag = 0;
    });
    if (commit) {
      AppHaptics.medium(context);
      widget.onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final radius = widget.radius ?? t.radius20;
    final progress = (-_drag / _threshold).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: [
          // ── Animated deletion background ──────────────────────────────
          Positioned.fill(
            child: Opacity(
              // Fully hidden at rest so the card sits flush with its slot.
              opacity: progress,
              child: Semantics(
                label: widget.semanticLabel,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: t.negative.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 22),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            color: t.negative,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Delete',
                            style: AppTypeScale.label(
                              context: context,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: t.negative,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Draggable card ────────────────────────────────────────────
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragStart: _onStart,
            onHorizontalDragUpdate: _onUpdate,
            onHorizontalDragEnd: _onEnd,
            child: AnimatedContainer(
              duration: _dragging
                  ? Duration.zero
                  : AppMotion.resolve(context, AppMotion.fast),
              curve: _dragging
                  ? Curves.linear
                  : AppMotion.gentleSpring,
              transform: Matrix4.translationValues(_drag, 0, 0),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}
