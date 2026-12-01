import 'package:material_ui/material_ui.dart';

import '../theme/tokens/app_design_tokens.dart';

/// Small uppercase section label with an optional trailing action.
///
/// Used above grouped inset lists and note sections. It never draws a divider
/// of its own; spacing comes from the surrounding layout.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.label,
    this.trailing,
    this.padding = const EdgeInsets.only(left: 4, bottom: 8),
  });

  final String label;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label.toUpperCase(),
              style: AppTypeScale.label(
                context: context,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: t.textSecondary,
                letterSpacing: 0.9,
              ),
            ),
          ),
          if (trailing != null) ?trailing,
        ],
      ),
    );
  }
}
