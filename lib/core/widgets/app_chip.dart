import 'package:material_ui/material_ui.dart';

import '../theme/tokens/app_design_tokens.dart';

/// A pill-shaped filter chip. Selected chips use the single accent color;
/// unselected chips are quiet tonal surfaces.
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
    final foreground = selected ? t.onAccent : t.textSecondary;
    final style = AppTypeScale.label(
      context: context,
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
      color: foreground,
      letterSpacing: 0,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      child: Material(
        color: selected ? t.accent : t.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? t.accent : t.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 6),
                ],
                Text(label, style: style),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
