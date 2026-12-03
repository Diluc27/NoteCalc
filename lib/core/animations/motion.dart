import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

/// The single source of timing truth for NoteCalc motion.
///
/// Every animation in the app uses one of the [fast], [base] or [slow]
/// durations and one of the shared curves, so transitions feel like one
/// system. All durations stay inside the 150–400 ms budget.
///
/// Reduce-motion is handled by [AppMotion.resolve]: when the OS
/// "remove animations" setting or the in-app override is on, durations
/// collapse to zero (instant) and callers that need a softer fallback fade
/// only — see [AppMotion.prefersReducedMotion].
abstract final class AppMotion {
  // ── Durations (150–400 ms) ─────────────────────────────────────────────
  /// Micro feedback: press states, chip selection, emoji pop.
  static const Duration fast = Duration(milliseconds: 150);

  /// Default transition: shared-axis, dialog entrance, reorder fade.
  static const Duration base = Duration(milliseconds: 250);

  /// Large surface changes: splash logo, full-screen pushes, swipe settle.
  static const Duration slow = Duration(milliseconds: 400);

  /// Delay between staggered list items (not an animation duration).
  static const Duration stagger = Duration(milliseconds: 48);

  // ── Curves ─────────────────────────────────────────────────────────────
  /// Decelerating curve for entrances that settle into place.
  static const Curve easeOutCubic = Curves.easeOutCubic;

  /// Material 3 emphasised curve for in-place transitions.
  static const Curve easeInOutCubicEmphasized =
      Curves.easeInOutCubicEmphasized;

  /// Gentle spring used when releasing a pressed surface. The small
  /// overshoot gives the tap a physical "bounce back" without wobble.
  static const Curve gentleSpring = Cubic(0.34, 1.28, 0.64, 1);

  /// Physical description matching [gentleSpring] for simulation-driven
  /// animations (drag-to-delete settle).
  static const SpringDescription springDescription = SpringDescription(
    mass: 1,
    stiffness: 320,
    damping: 22,
  );

  /// Returns [duration], or [Duration.zero] when reduced motion is requested.
  ///
  /// Use this for every animated value so the reduce-motion contract is
  /// enforced in one place instead of per widget.
  static Duration resolve(BuildContext context, Duration duration) =>
      prefersReducedMotion(context) ? Duration.zero : duration;

  /// True when the OS or the in-app setting asks for reduced motion.
  static bool prefersReducedMotion(BuildContext context) =>
      MotionSettings.of(context).reduceMotion;
}

/// Motion and haptics preferences for the current subtree.
@immutable
class MotionSettings {
  const MotionSettings({
    required this.reduceMotion,
    required this.hapticsEnabled,
  });

  /// Animations should be instant or fade-only.
  final bool reduceMotion;

  /// Haptic feedback may fire.
  final bool hapticsEnabled;

  /// Reads the nearest [MotionScope], falling back to the platform setting
  /// and to sensible production defaults when no scope is installed (for
  /// example in an isolated widget test).
  static MotionSettings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MotionScope>();
    final systemReduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return MotionSettings(
      reduceMotion: systemReduceMotion || (scope?.reduceMotion ?? false),
      hapticsEnabled: scope?.hapticsEnabled ?? true,
    );
  }
}

/// Publishes [MotionSettings] to the widget tree.
///
/// `NoteCalcApp` installs this once, combining the OS reduce-motion flag with
/// the in-app override and the haptics setting. Widgets read it through
/// [MotionSettings.of] so they never need their own Riverpod dependency.
class MotionScope extends InheritedWidget {
  const MotionScope({
    super.key,
    required this.reduceMotion,
    required this.hapticsEnabled,
    required super.child,
  });

  final bool reduceMotion;
  final bool hapticsEnabled;

  @override
  bool updateShouldNotify(MotionScope oldWidget) =>
      oldWidget.reduceMotion != reduceMotion ||
      oldWidget.hapticsEnabled != hapticsEnabled;
}

/// Light haptic vocabulary, gated by the haptics setting.
abstract final class AppHaptics {
  /// Crisp tick for selection, chips, tiles and key taps.
  static Future<void> selection(BuildContext context) async {
    if (!MotionSettings.of(context).hapticsEnabled) return;
    await HapticFeedback.selectionClick();
  }

  /// Firmer bump for destructive actions and long-press.
  static Future<void> medium(BuildContext context) async {
    if (!MotionSettings.of(context).hapticsEnabled) return;
    await HapticFeedback.mediumImpact();
  }
}

/// Convenience wrapper: a [Tween] that fades + slides a child in.
///
/// Used for list rows and search results so insertions all share the same
/// gentle entrance. [animation] runs 0→1 on insert and 1→0 on removal.
class FadeSlideTransition extends StatelessWidget {
  const FadeSlideTransition({
    super.key,
    required this.animation,
    required this.child,
    this.begin = const Offset(0, 0.08),
  });

  final Animation<double> animation;
  final Widget child;
  final Offset begin;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: AppMotion.easeOutCubic,
      reverseCurve: AppMotion.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
