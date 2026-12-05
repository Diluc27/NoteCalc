import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'tokens/app_design_tokens.dart';
import 'notecalc_colors.dart';

/// Builds the full [ThemeData] for light and dark modes, wiring Material 3
/// ColorScheme, the Inter type scale, component overrides and the
/// [AppDesignTokens] / [NoteCalcColors] extensions — all from the design
/// tokens. Fonts are bundled assets (Inter), so there are no network font
/// requests.
abstract final class AppTheme {
  // ── Typography ─────────────────────────────────────────────────────────
  // Inter for every role; amounts use tabular figures via [AppTypeScale.amount].

  static TextTheme _buildTextTheme(Color onSurface) {
    return TextTheme(
      displayLarge: AppTypeScale.display(
        fontSize: 32, fontWeight: FontWeight.w700, color: onSurface),
      displayMedium: AppTypeScale.display(
        fontSize: 26, fontWeight: FontWeight.w700, color: onSurface),
      displaySmall: AppTypeScale.display(
        fontSize: 22, fontWeight: FontWeight.w600, color: onSurface),
      headlineLarge: AppTypeScale.display(
        fontSize: 20, fontWeight: FontWeight.w600, color: onSurface),
      headlineMedium: AppTypeScale.display(
        fontSize: 17, fontWeight: FontWeight.w600, color: onSurface),
      headlineSmall: AppTypeScale.display(
        fontSize: 15, fontWeight: FontWeight.w600, color: onSurface),
      titleLarge: AppTypeScale.title(
        fontSize: 15.5, fontWeight: FontWeight.w600, color: onSurface),
      titleMedium: AppTypeScale.title(
        fontSize: 14, fontWeight: FontWeight.w600, color: onSurface),
      titleSmall: AppTypeScale.title(
        fontSize: 13, fontWeight: FontWeight.w600, color: onSurface),
      bodyLarge: AppTypeScale.body(
        fontSize: 15, fontWeight: FontWeight.w400, color: onSurface),
      bodyMedium: AppTypeScale.body(
        fontSize: 14, fontWeight: FontWeight.w400, color: onSurface),
      bodySmall: AppTypeScale.body(
        fontSize: 12.5, fontWeight: FontWeight.w400, color: onSurface),
      labelLarge: AppTypeScale.label(
        fontSize: 13.5, fontWeight: FontWeight.w600, color: onSurface),
      labelMedium: AppTypeScale.label(
        fontSize: 13, fontWeight: FontWeight.w600, color: onSurface),
      labelSmall: AppTypeScale.label(
        fontSize: 12, fontWeight: FontWeight.w600, color: onSurface),
    );
  }

  // ── Shared shape ───────────────────────────────────────────────────────
  static const _cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)), // tokens.radius20
  );

  // ── Light theme ────────────────────────────────────────────────────────
  static ThemeData get light {
    final tokens = AppDesignTokens.light();
    final cs = ColorScheme.light(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      primaryContainer: tokens.surfaceRaised,
      onPrimaryContainer: tokens.accent,
      secondary: tokens.accent,
      onSecondary: tokens.onAccent,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.surfaceRaised,
      error: tokens.negative,
      onError: Colors.white,
      outline: tokens.outline,
    );
    return _buildTheme(cs, NoteCalcColors.light, Brightness.light, tokens);
  }

  // ── Dark theme ─────────────────────────────────────────────────────────
  static ThemeData get dark {
    final tokens = AppDesignTokens.dark();
    final cs = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      primaryContainer: tokens.surfaceRaised,
      onPrimaryContainer: tokens.accent,
      secondary: tokens.accent,
      onSecondary: tokens.onAccent,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.surfaceRaised,
      error: tokens.negative,
      onError: tokens.onAccent,
      outline: tokens.outline,
    );
    return _buildTheme(cs, NoteCalcColors.dark, Brightness.dark, tokens);
  }

  // ── Pure black dark theme (OLED) ───────────────────────────────────────
  static ThemeData get darkPureBlack {
    final tokens = AppDesignTokens.pureBlack();
    final cs = ColorScheme.dark(
      primary: tokens.accent,
      onPrimary: tokens.onAccent,
      primaryContainer: tokens.surfaceRaised,
      onPrimaryContainer: tokens.accent,
      secondary: tokens.accent,
      onSecondary: tokens.onAccent,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.surfaceRaised,
      error: tokens.negative,
      onError: tokens.onAccent,
      outline: tokens.outline,
    );
    return _buildTheme(
      cs,
      NoteCalcColors.darkPureBlack,
      Brightness.dark,
      tokens,
      background: tokens.surfaceSunken, // true black
    );
  }

  // ── Shared builder ─────────────────────────────────────────────────────
  static ThemeData _buildTheme(
    ColorScheme cs,
    NoteCalcColors ncColors,
    Brightness brightness,
    AppDesignTokens tokens, {
    Color? background,
  }) {
    final isLight = brightness == Brightness.light;
    final bgColor = background ?? tokens.surfaceSunken;
    final textTheme = _buildTextTheme(cs.onSurface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: bgColor,
      textTheme: textTheme,
      extensions: [
        ncColors,
        tokens, // semantic design tokens available via context.tokens
      ],

      // ── AppBar ─────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: bgColor,
        foregroundColor: cs.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: isLight
            ? SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarIconBrightness: Brightness.dark,
              )
            : SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: Colors.transparent,
                systemNavigationBarIconBrightness: Brightness.light,
              ),
        titleTextStyle: AppTypeScale.title(
          fontSize: 17, fontWeight: FontWeight.w600, color: cs.onSurface),
        iconTheme: IconThemeData(color: cs.onSurface),
      ),

      // ── Card ───────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: _cardShape,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),

      // ── FloatingActionButton ──────────────────────────────────────────
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
      ),

      // ── Chip ───────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: cs.surface,
        selectedColor: cs.primary,
        side: BorderSide(color: ncColors.border),
        shape: const StadiumBorder(),
        labelStyle: AppTypeScale.label(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: cs.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      ),

      // ── InputDecoration ────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        hintStyle: TextStyle(color: ncColors.text2),
      ),

      // ── BottomSheet ────────────────────────────────────────────────────
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(22),
          ),
        ),
        elevation: 0,
      ),

      // ── ListTile ──────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        minVerticalPadding: 14,
        tileColor: cs.surface,
      ),

      // ── Divider ────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: ncColors.border,
        thickness: 1,
        space: 0,
      ),

      // ── Text selection / caret ─────────────────────────────────────────
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: cs.primary,
        selectionColor: cs.primary.withValues(alpha: 0.22),
        selectionHandleColor: cs.primary,
      ),

      // ── Snack bar ──────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: cs.onSurface,
        contentTextStyle: AppTypeScale.body(
          fontSize: 13.5,
          color: cs.surface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        elevation: 0,
      ),

      // ── Dialog ─────────────────────────────────────────────────────────
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: ncColors.border),
        ),
      ),

      // ── Popup menu ─────────────────────────────────────────────────────
      popupMenuTheme: PopupMenuThemeData(
        color: cs.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: ncColors.border),
        ),
      ),

      // ── Page transitions ───────────────────────────────────────────────
      // GoRouter routes supply their own shared-axis transitions; this theme
      // covers imperative pushes (licence page, system routes) and opts into
      // Android's predictive back gesture where the platform supports it.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
        },
      ),

      // ── Progress indicator ─────────────────────────────────────────────
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: cs.primary,
        linearTrackColor: ncColors.surface2,
      ),

      // ── SegmentedButton ────────────────────────────────────────────────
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
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ),
      ),

      // ── TextButton / ElevatedButton ────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
          ),
          textStyle: AppTypeScale.label(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: cs.onPrimary,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(13)),
          ),
          textStyle: AppTypeScale.label(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: cs.primary,
          ),
        ),
      ),

      // ── Switch ─────────────────────────────────────────────────────────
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
