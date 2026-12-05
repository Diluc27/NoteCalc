import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'motion.dart';

/// Shared route-transition builders.
///
/// All durations come from [AppMotion] and every builder falls back to a
/// fade-only transition when reduce-motion is requested, so page changes never
/// slide or scale for users who asked for calmer motion.

/// Horizontal shared-axis transition for forward/back navigation
/// (notes list → editor, list → settings/folders).
CustomTransitionPage<T> sharedAxisPage<T>({
  required LocalKey pageKey,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: pageKey,
    child: child,
    transitionDuration: AppMotion.slow,
    reverseTransitionDuration: _reverseDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.prefersReducedMotion(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return SharedAxisTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        transitionType: SharedAxisTransitionType.horizontal,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        child: child,
      );
    },
  );
}

/// Vertical shared-axis transition for routes that feel "up from below"
/// (search, modal-style screens).
CustomTransitionPage<T> sharedAxisVerticalPage<T>({
  required LocalKey pageKey,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: pageKey,
    child: child,
    transitionDuration: AppMotion.base,
    reverseTransitionDuration: _reverseDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.prefersReducedMotion(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return SharedAxisTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        transitionType: SharedAxisTransitionType.vertical,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        child: child,
      );
    },
  );
}

/// Fade-through transition (splash → home, first-frame hand-off).
CustomTransitionPage<T> fadeThroughPage<T>({
  required LocalKey pageKey,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: pageKey,
    child: child,
    transitionDuration: AppMotion.slow,
    reverseTransitionDuration: _reverseDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AppMotion.prefersReducedMotion(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return FadeThroughTransition(
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        child: child,
      );
    },
  );
}

const Duration _reverseDuration = Duration(milliseconds: 320);

/// Wraps [child] in a staggered fade + slide-up animation.
///
/// The delay is based on [index] so rows cascade in, capped at index 7 so the
/// bottom of a long list never waits. Reduce-motion shows the row instantly.
class StaggeredListItem extends StatefulWidget {
  const StaggeredListItem({
    super.key,
    required this.index,
    required this.child,
    this.slideIn = true,
  });

  final int index;
  final Widget child;

  /// Set false for a pure fade (used when the list already animates height).
  final bool slideIn;

  @override
  State<StaggeredListItem> createState() => _StaggeredListItemState();
}

class _StaggeredListItemState extends State<StaggeredListItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: AppMotion.slow);
    _opacity = CurvedAnimation(parent: _ctrl, curve: AppMotion.easeOutCubic);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.slideIn ? 0.08 : 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: AppMotion.easeOutCubic));

    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    if (!mounted || _started) return;
    _started = true;
    if (AppMotion.prefersReducedMotion(context)) {
      _ctrl.value = 1;
      return;
    }
    final delay = AppMotion.stagger * widget.index.clamp(0, 7);
    Future.delayed(delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
