import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/tokens/app_design_tokens.dart';

/// Confirmation / information dialog with NoteCalc's tonal surface styling.
///
/// Dialogs enter with a short scale + fade on the shared motion curves and
/// fall back to fade-only under reduce-motion.
abstract final class AppDialog {
  /// Standard two-action confirmation. Resolves to true when confirmed.
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String cancelLabel = 'Cancel',
    String confirmLabel = 'Confirm',
    bool destructive = false,
  }) async {
    final t = context.tokens;
    final result = await show<bool>(
      context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radius20),
          side: BorderSide(color: t.outline),
        ),
        title: Text(title),
        content: Text(
          message,
          style: AppTypeScale.body(
            context: ctx,
            fontSize: 13.5,
            color: t.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: destructive
                ? TextButton.styleFrom(foregroundColor: t.negative)
                : null,
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Shows a fully custom dialog body with the same shell styling.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    final t = context.tokens;
    final reduceMotion = AppMotion.prefersReducedMotion(context);

    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: reduceMotion ? AppMotion.fast : AppMotion.base,
      pageBuilder: (ctx, animation, secondaryAnimation) => Dialog(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radius20),
          side: BorderSide(color: t.outline),
        ),
        child: builder(ctx),
      ),
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        if (reduceMotion) {
          return FadeTransition(opacity: curved, child: child);
        }
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
