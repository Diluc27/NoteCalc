import 'package:material_ui/material_ui.dart';

import '../theme/tokens/app_design_tokens.dart';

/// A tonal surface panel: hairline outline, generous radius, no heavy shadow.
///
/// Every card in the app goes through this widget so the light, dark and
/// pure-black themes stay visually consistent.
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

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius ?? t.radius20),
      side: border ? BorderSide(color: t.outline) : BorderSide.none,
    );

    return Material(
      color: color ?? t.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
