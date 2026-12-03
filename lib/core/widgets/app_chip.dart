import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/tokens/app_design_tokens.dart';
import 'pressable_scale.dart';

/// A pill-shaped filter chip. Selected chips use the single accent color;
/// unselected chips are quiet tonal surfaces.
///
/// Selection animates (fill, outline and label colour) over [AppMotion.fast]
/// and the chip scales under the finger so filtering feels immediate.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.leading,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    final duration = reduceMotion ? Duration.zero : AppMotion.fast;
    final foreground = selected ? t.onAccent : t.textSecondary;
    final style = AppTypeScale.label(
      context: context,
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
      color: foreground,
      letterSpacing: 0,
    );

    Widget chip = AnimatedContainer(
      duration: duration,
      curve: AppMotion.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? t.accent : t.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: selected ? t.accent : t.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 6),
          ],
          AnimatedDefaultTextStyle(
            duration: duration,
            curve: AppMotion.easeOutCubic,
            style: style,
            child: Text(label),
          ),
        ],
      ),
    );

    if (onTap != null) {
      chip = PressableScale(
        onTap: onTap,
        haptics: true,
        child: chip,
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      child: chip,
    );
  }
}
