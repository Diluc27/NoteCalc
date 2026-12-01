import 'package:material_ui/material_ui.dart';

import '../theme/tokens/app_design_tokens.dart';

/// Consistent floating snack bar used for short confirmations.
abstract final class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    IconData icon = Icons.check_circle_outline_rounded,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final t = context.tokens;
    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: t.textPrimary,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(t.radius14),
          ),
          content: Row(
            children: [
              Icon(icon, size: 18, color: t.surface),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppTypeScale.body(
                    context: context,
                    fontSize: 13.5,
                    color: t.surface,
                  ),
                ),
              ),
            ],
          ),
          action: actionLabel == null
              ? null
              : SnackBarAction(
                  label: actionLabel,
                  textColor: t.accent,
                  onPressed: onAction ?? () {},
                ),
        ),
      );
  }
}
