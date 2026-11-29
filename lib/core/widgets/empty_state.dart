import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';
import '../theme/notecalc_colors.dart';

/// Shown when a list has no items.
/// [icon] should be a simple SVG/icon widget — defaults to a document outline.
/// [title], [body], and optional [action] button are customizable.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final Widget? icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final nc = context.nc;
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon ??
                Icon(
                  Icons.notes_rounded,
                  size: 80,
                  color: cs.primary.withValues(alpha: 0.5),
                ),
            const SizedBox(height: 14),
            Text(
              title,
              style: AppTextStyles.display(
                context: context,
                fontSize: 16.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: AppTextStyles.body(
                context: context,
                fontSize: 13,
                color: nc.text2,
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
            ),
            if (action != null) ...[
              const SizedBox(height: 18),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
