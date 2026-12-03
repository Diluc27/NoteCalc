import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/tokens/app_design_tokens.dart';
import 'pressable_scale.dart';

/// A single grouped-list row: leading icon in a soft tile, title, optional
/// subtitle and trailing widget, with a chevron for navigable rows.
///
/// When the platform text scale is large (roughly above 150%), a trailing
/// widget is moved below the title instead of squeezing it, so labels never
/// overflow.
class AppListTile extends StatelessWidget {
  const AppListTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
    this.showChevron = false,
    this.iconColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  final bool showChevron;
  final Color? iconColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final muted = !enabled;
    final interactive = enabled && onTap != null;

    // 14.5 * 1.4 ≈ 20; past that a side-by-side trailing widget starts to
    // crowd the title, so it moves onto its own line.
    final stackTrailing = trailing != null &&
        MediaQuery.textScalerOf(context).scale(14.5) > 20;

    final row = InkWell(
      onTap: interactive
          ? () {
              AppHaptics.selection(context);
              onTap!();
            }
          : null,
      child: Padding(
        padding: padding,
        child: stackTrailing
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ..._leading(context, t, muted),
                      Expanded(child: _labels(context, t, muted)),
                      ..._chevron(t),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: icon == null ? 0 : 46,
                      top: 8,
                    ),
                    child: trailing!,
                  ),
                ],
              )
            : Row(
                children: [
                  ..._leading(context, t, muted),
                  Expanded(child: _labels(context, t, muted)),
                  if (trailing != null) ...[
                    SizedBox(width: t.space8),
                    trailing!,
                  ],
                  ..._chevron(t),
                ],
              ),
      ),
    );

    if (!interactive) return row;
    return PressableScale(child: row);
  }

  List<Widget> _leading(
      BuildContext context, AppDesignTokens t, bool muted) {
    if (icon == null) return const [];
    return [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: t.surfaceSunken,
          borderRadius: BorderRadius.circular(t.radius10),
        ),
        child: Icon(
          icon,
          size: 18,
          color: muted ? t.textSecondary : (iconColor ?? t.accent),
        ),
      ),
      const SizedBox(width: 12),
    ];
  }

  Widget _labels(BuildContext context, AppDesignTokens t, bool muted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypeScale.body(
            context: context,
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: muted ? t.textSecondary : t.textPrimary,
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              subtitle!,
              style: AppTypeScale.body(
                context: context,
                fontSize: 12.5,
                color: t.textSecondary,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _chevron(AppDesignTokens t) {
    if (!showChevron) return const [];
    return [
      const SizedBox(width: 4),
      Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: t.textSecondary,
      ),
    ];
  }
}
