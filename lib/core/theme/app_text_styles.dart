import 'package:material_ui/material_ui.dart';

import 'tokens/app_design_tokens.dart';

/// Pre-built [TextStyle] helpers for NoteCalc's Inter type scale.
///
/// Fonts are bundled assets (Inter), so there are no Google Fonts network
/// requests. Amounts use [AppTypeScale.amount] for tabular figures.
abstract final class AppTextStyles {
  /// Inter — headings, note titles, labels.
  static TextStyle display({
    required BuildContext context,
    double fontSize = 17,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double letterSpacing = -0.01,
  }) =>
      AppTypeScale.display(
        context: context,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );

  /// Inter — body text, descriptions, chips.
  static TextStyle body({
    required BuildContext context,
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double letterSpacing = -0.01,
  }) =>
      AppTypeScale.body(
        context: context,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );

  /// Inter — tabular figures for all money / number display.
  static TextStyle mono({
    required BuildContext context,
    double fontSize = 14.5,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) =>
      AppTypeScale.amount(
        context: context,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );
}
