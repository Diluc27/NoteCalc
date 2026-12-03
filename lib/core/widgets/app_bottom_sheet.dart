import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/tokens/app_design_tokens.dart';

/// Bottom sheet shell with a grabber and optional title/subtitle.
abstract final class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    String? title,
    String? subtitle,
    bool isScrollControlled = true,
    bool useSafeArea = true,
  }) {
    final t = context.tokens;
    final reduceMotion = AppMotion.prefersReducedMotion(context);
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: useSafeArea,
      backgroundColor: t.surface,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      sheetAnimationStyle: AnimationStyle(
        duration: reduceMotion ? AppMotion.fast : AppMotion.base,
        reverseDuration: reduceMotion ? AppMotion.fast : AppMotion.base,
        curve: AppMotion.easeOutCubic,
        reverseCurve: AppMotion.easeOutCubic,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(t.radius28),
        ),
      ),
      builder: (ctx) {
        final content = Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 34,
                  height: 4,
                  decoration: BoxDecoration(
                    color: t.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
                  child: Text(
                    title,
                    style: AppTypeScale.title(context: ctx, fontSize: 16),
                  ),
                ),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 3, 20, 0),
                  child: Text(
                    subtitle,
                    style: AppTypeScale.body(
                      context: ctx,
                      fontSize: 12.5,
                      color: t.textSecondary,
                    ),
                  ),
                ),
              if (title != null || subtitle != null) const SizedBox(height: 8),
              Flexible(child: builder(ctx)),
              const SizedBox(height: 12),
            ],
          ),
        );

        // Sheets slide up from the platform route; the content itself also
        // scales and fades in on the shared curve so the entrance matches
        // dialogs and menus. Reduce-motion skips both.
        if (reduceMotion) return content;
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: AppMotion.base,
          curve: AppMotion.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.scale(
              scale: 0.97 + 0.03 * value,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
          child: content,
        );
      },
    );
  }
}
