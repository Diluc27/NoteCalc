import 'package:material_ui/material_ui.dart';

import '../format/amount_formatter.dart' show NumberGrouping, formatMoney;
import '../theme/tokens/app_design_tokens.dart';
import '../utils/formatters.dart' as legacy;

/// Tabular-figure amount text. Numbers are the hero of every NoteCalc screen,
/// so all money/number display goes through this widget.
class AmountText extends StatelessWidget {
  const AmountText(
    this.value, {
    super.key,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w600,
    this.color,
    this.textAlign,
    this.currencySymbol,
    this.numberGrouping,
    this.semanticLabel,
    this.maxLines,
    this.overflow,
  }) : _text = null;

  /// Pre-formatted amount for cases where the call site already formatted it.
  const AmountText.text(
    String text, {
    super.key,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w600,
    this.color,
    this.textAlign,
    this.semanticLabel,
    this.maxLines,
    this.overflow,
  })  : value = null,
        currencySymbol = null,
        numberGrouping = null,
        _text = text;

  final double? value;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;
  final TextAlign? textAlign;

  /// When provided, the amount is formatted with the configured currency and
  /// grouping instead of the plain preview format.
  final String? currencySymbol;
  final NumberGrouping? numberGrouping;

  final String? semanticLabel;

  /// Optional line clamp, used by tight rows such as the editor's total bar.
  final int? maxLines;
  final TextOverflow? overflow;

  final String? _text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = AppTypeScale.amount(
      context: context,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? tokens.textPrimary,
    );
    final display = _text ?? _format(value ?? 0);

    return Text(
      display,
      style: style,
      textAlign: textAlign,
      semanticsLabel: semanticLabel ?? 'Amount $display',
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  String _format(double amount) {
    if (currencySymbol != null || numberGrouping != null) {
      return formatMoney(
        amount,
        currencySymbol: currencySymbol,
        numberGrouping: numberGrouping,
      );
    }
    return legacy.formatAmount(amount);
  }
}
