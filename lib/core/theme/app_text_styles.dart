import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pre-built [TextStyle] helpers for the three font roles in NoteCalc.
/// Import this wherever you need typed number display or heading overrides.
abstract final class AppTextStyles {
  /// IBM Plex Mono — tabular-nums for all money / number display.
  static TextStyle mono({
    required BuildContext context,
    double fontSize = 14.5,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) =>
      GoogleFonts.ibmPlexMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Space Grotesk — headings, note titles, labels.
  static TextStyle display({
    required BuildContext context,
    double fontSize = 17,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? letterSpacing,
  }) =>
      GoogleFonts.spaceGrotesk(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        letterSpacing: letterSpacing,
      );

  /// IBM Plex Sans — body text, descriptions, chips.
  static TextStyle body({
    required BuildContext context,
    double fontSize = 14.5,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? letterSpacing,
  }) =>
      GoogleFonts.ibmPlexSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? Theme.of(context).colorScheme.onSurface,
        letterSpacing: letterSpacing,
      );
}
