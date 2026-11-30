import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';
import 'notecalc_colors.dart';

/// Builds the full [ThemeData] for light and dark modes, wiring Material 3
/// ColorScheme, typography (Space Grotesk / IBM Plex Sans / IBM Plex Mono),
/// component overrides, and the [NoteCalcColors] extension — all from the
/// tokens in [AppTokens].
abstract final class AppTheme {
  // ── Typography ─────────────────────────────────────────────────────────────
  // Space Grotesk → display / title roles
  // IBM Plex Sans → body / label roles
  // IBM Plex Mono → number display (applied per-widget via AppTextStyles)

  static TextTheme _buildTextTheme(Color onSurface) {
    // GoogleFonts returns a flutter/material TextTheme; map it onto the
    // material_ui TextTheme (same field set) so the rest of the app uses the
    // migrated package.
    final base = GoogleFonts.ibmPlexSansTextTheme().apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );
    return TextTheme(
      displayLarge: base.displayLarge,
      displayMedium: base.displayMedium,
      displaySmall: base.displaySmall,
      headlineLarge: base.headlineLarge,
      headlineMedium: base.headlineMedium,
      headlineSmall: base.headlineSmall,
      titleLarge: base.titleLarge,
      titleMedium: base.titleMedium,
      titleSmall: base.titleSmall,
      bodyLarge: base.bodyLarge,
      bodyMedium: base.bodyMedium,
      bodySmall: base.bodySmall,
      labelLarge: base.labelLarge,
      labelMedium: base.labelMedium,
      labelSmall: base.labelSmall,
    ).copyWith(
      // Titles -> Space Grotesk
      displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 32, fontWeight: FontWeight.w700, color: onSurface),
      displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 26, fontWeight: FontWeight.w700, color: onSurface),
      displaySmall: GoogleFonts.spaceGrotesk(
          fontSize: 22, fontWeight: FontWeight.w600, color: onSurface),
      headlineLarge: GoogleFonts.spaceGrotesk(
          fontSize: 20, fontWeight: FontWeight.w600, color: onSurface),
      headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 17, fontWeight: FontWeight.w600, color: onSurface),
      headlineSmall: GoogleFonts.spaceGrotesk(
          fontSize: 15, fontWeight: FontWeight.w600, color: onSurface),
      titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 15.5, fontWeight: FontWeight.w600, color: onSurface),
      titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 14, fontWeight: FontWeight.w600, color: onSurface),
      titleSmall: GoogleFonts.spaceGrotesk(
          fontSize: 13, fontWeight: FontWeight.w600, color: onSurface),
    );
  }

  // ── Shared shape ───────────────────────────────────────────────────────────
  static const _cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppTokens.radiusCard)),
  );

  // ── Light theme ────────────────────────────────────────────────────────────
  static ThemeData get light {
    final cs = ColorScheme.light(
      primary: AppTokens.lightAccent,
      onPrimary: AppTokens.lightAccentContrast,
      primaryContainer: AppTokens.lightAccent2,
      onPrimaryContainer: AppTokens.lightAccent,
      secondary: AppTokens.lightAccent,
      onSecondary: AppTokens.lightAccentContrast,
      surface: AppTokens.lightSurface,
      onSurface: AppTokens.lightText,
      // Use bg as the "scaffold" background
      surfaceContainerHighest: AppTokens.lightSurface2,
      error: AppTokens.lightDanger,
      onError: Colors.white,
      outline: AppTokens.lightBorder,
    );
    return _buildTheme(cs, NoteCalcColors.light, Brightness.light);
  }

  // ── Dark theme ─────────────────────────────────────────────────────────────
  static ThemeData get dark {
    final cs = ColorScheme.dark(
      primary: AppTokens.darkAccent,
      onPrimary: AppTokens.darkAccentContrast,
      primaryContainer: AppTokens.darkAccent2,
      onPrimaryContainer: AppTokens.darkAccent,
      secondary: AppTokens.darkAccent,
      onSecondary: AppTokens.darkAccentContrast,
      surface: AppTokens.darkSurface,
      onSurface: AppTokens.darkText,
      surfaceContainerHighest: AppTokens.darkSurface2,
      error: AppTokens.darkDanger,
      onError: AppTokens.darkAccentContrast,
      outline: AppTokens.darkBorder,
    );
    return _buildTheme(cs, NoteCalcColors.dark, Brightness.dark);
  }

  // ── Pure black dark theme (OLED) ───────────────────────────────────────────
  /// Dark theme with a true-black background, used when the user enables the
  /// "Pure black dark mode" setting.
  static ThemeData get darkPureBlack {
    final cs = ColorScheme.dark(
      primary: AppTokens.darkAccent,
      onPrimary: AppTokens.darkAccentContrast,
      primaryContainer: AppTokens.darkAccent2,
      onPrimaryContainer: AppTokens.darkAccent,
      secondary: AppTokens.darkAccent,
      onSecondary: AppTokens.darkAccentContrast,
      surface: AppTokens.blackSurface,
      onSurface: AppTokens.darkText,
      surfaceContainerHighest: AppTokens.blackSurface2,
      error: AppTokens.darkDanger,
      onError: AppTokens.darkAccentContrast,
      outline: AppTokens.blackBorder,
    );
    return _buildTheme(
      cs,
      NoteCalcColors.darkPureBlack,
      Brightness.dark,
      background: AppTokens.blackBg,
    );
  }

  // ── Shared builder ─────────────────────────────────────────────────────────
  static ThemeData _buildTheme(
    ColorScheme cs,
    NoteCalcColors ncColors,
    Brightness brightness, {
    Color? background,
  }) {
    final isLight = brightness == Brightness.light;
    final bgColor =
        background ?? (isLight ? AppTokens.lightBg : AppTokens.darkBg);
    final textTheme = _buildTextTheme(cs.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: bgColor,
      textTheme: textTheme,
      extensions: [ncColors],

      // ── AppBar ────────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        foregroundColor: cs.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
        iconTheme: IconThemeData(color: cs.onSurface),
      ),

      // ── Card ──────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: _cardShape,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),

      // ── FloatingActionButton ─────────────────────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.all(Radius.circular(AppTokens.radiusFab)),
        ),
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
      ),

      // ── Chip ──────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: cs.surface,
        selectedColor: cs.primary,
        side: BorderSide(color: ncColors.border),
        shape: const StadiumBorder(),
        labelStyle: GoogleFonts.ibmPlexSans(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      ),

      // ── InputDecoration ───────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        hintStyle: TextStyle(color: ncColors.text2),
      ),

      // ── BottomSheet ───────────────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusSheet),
          ),
        ),
        elevation: 0,
      ),

      // ── ListTile ─────────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
        minVerticalPadding: 13,
        tileColor: cs.surface,
      ),

      // ── Divider ───────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: ncColors.border,
        thickness: 1,
        space: 0,
      ),

      // ── SegmentedButton ───────────────────────────────────────────────────
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return cs.surface;
            return ncColors.surface2;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return cs.onSurface;
            return ncColors.text2;
          }),
          side: WidgetStateProperty.all(BorderSide.none),
          shape: WidgetStateProperty.all(
            const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(9)),
            ),
          ),
        ),
      ),

      // ── TextButton / ElevatedButton ───────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
              fontSize: 13.5, fontWeight: FontWeight.w600),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
              fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ),

      // ── Switch ────────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return cs.primary;
          return ncColors.surface2;
        }),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
