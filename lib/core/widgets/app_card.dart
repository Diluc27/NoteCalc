import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/tokens/app_design_tokens.dart';
import 'pressable_scale.dart';

/// A tonal surface panel: hairline outline, generous radius, no heavy shadow.
///
/// Every card in the app goes through this widget so the light, dark and
/// pure-black themes stay visually consistent. Pressing scales the card to
/// 0.96 and fires a light selection haptic; both are gated by the motion and
/// haptics settings.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.onLongPress,
    this.color,
    this.radius,
    this.border = true,
    this.pressScale = true,
    this.haptics = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Overrides the default [AppDesignTokens.surface] fill.
  final Color? color;

  /// Overrides the default [AppDesignTokens.radius20] corners.
  final double? radius;

  /// Set false for flush inset groups that draw one outline around many rows.
  final bool border;

  /// Opt out for cards inside another pressable surface (drag handles etc.).
  final bool pressScale;

  /// Light haptic on tap / long-press. Defaults on for interactive cards.
  final bool haptics;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? t.radius20),
      side: border ? BorderSide(color: t.outline) : BorderSide.none,
    );

    final card = Material(
      color: color ?? t.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                if (haptics) AppHaptics.selection(context);
                onTap!();
              },
        onLongPress: onLongPress == null
            ? null
            : () {
                if (haptics) AppHaptics.medium(context);
                onLongPress!();
              },
        child: Padding(padding: padding, child: child),
      ),
    );

    if (!pressScale || (onTap == null && onLongPress == null)) return card;
    return PressableScale(child: card);
  }
}
