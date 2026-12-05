import 'package:material_ui/material_ui.dart';

import '../theme/tokens/app_design_tokens.dart';
import 'amount_text.dart';

/// Compact capsule that carries a note's running total.
///
/// [emphasis] uses the accent fill for the hero total; the quiet variant is
/// used inside dense cards where the number is supporting information.
class TotalPill extends StatelessWidget {
  const TotalPill.text(
    this.text, {
    super.key,
    this.emphasis = true,
    this.semanticLabel,
  })  : value = null,
        fontSize = 13;

  const TotalPill(
    this.value, {
    super.key,
    this.emphasis = true,
    this.fontSize = 13,
    this.semanticLabel,
  }) : text = null;

  final double? value;
  final String? text;
  final bool emphasis;
  final double fontSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final foreground = emphasis ? t.accent : t.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: emphasis ? t.accent.withValues(alpha: 0.10) : t.surfaceSunken,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: emphasis ? t.accent.withValues(alpha: 0.28) : t.outline,
        ),
      ),
      child: text != null
          ? AmountText.text(
              text!,
              fontSize: fontSize,
              color: foreground,
              semanticLabel: semanticLabel,
            )
          : AmountText(
              value!,
              fontSize: fontSize,
              color: foreground,
              semanticLabel: semanticLabel,
            ),
    );
  }
}
