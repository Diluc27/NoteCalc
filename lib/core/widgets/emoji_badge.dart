import 'package:material_ui/material_ui.dart';

import '../theme/tokens/app_design_tokens.dart';

/// Fixed-size slot for a line's emoji.
///
/// The editor reserves 36 logical pixels for every line so text stays aligned
/// whether or not an emoji was matched. The badge can be drawn quietly
/// (transparent) or filled for previews and folder rows.
class EmojiBadge extends StatelessWidget {
  const EmojiBadge({
    super.key,
    this.emoji,
    this.size = 36,
    this.filled = false,
    this.background,
    this.semanticLabel,
  });

  final String? emoji;
  final double size;
  final bool filled;
  final Color? background;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final hasEmoji = emoji != null && emoji!.trim().isNotEmpty;

    final badge = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: filled
          ? BoxDecoration(
              color: background ?? t.surfaceSunken,
              borderRadius: BorderRadius.circular(size * 0.28),
            )
          : null,
      child: hasEmoji
          ? ExcludeSemantics(
              child: Text(
                emoji!,
                style: TextStyle(fontSize: size * 0.52),
              ),
            )
          : null,
    );

    if (!hasEmoji) return ExcludeSemantics(child: badge);
    return Semantics(label: semanticLabel ?? 'Emoji $emoji', child: badge);
  }
}
