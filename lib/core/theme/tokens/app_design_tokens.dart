import 'package:material_ui/material_ui.dart';

/// Semantic design tokens for NoteCalc.
///
/// One accent color, tonal surfaces instead of heavy shadows, a spacing
/// scale (4/8/12/16/24/32/48), radii (10/14/20/28) and a type scale where
/// [amount] uses tabular figures so digits line up in a column.
///
/// Light, dark and pure-black (OLED) variants are produced by the static
/// factory methods. Read tokens from a widget via `context.tokens`.
class AppDesignTokens extends ThemeExtension<AppDesignTokens> {
  // ── Color roles ────────────────────────────────────────────────────────
  /// Base card / sheet surface.
  final Color surface;
  /// Slightly lighter raised surface (elevated cards, FAB).
  final Color surfaceRaised;
  /// Slightly darker inset surface (input fields, list dividers).
  final Color surfaceSunken;
  /// Hairlines and subtle borders.
  final Color outline;
  /// Primary body and heading text.
  final Color textPrimary;
  /// Secondary captions, hints and metadata.
  final Color textSecondary;
  /// Single accent color (hero numbers, interactive state).
  final Color accent;
  /// Text and icons painted on top of [accent].
  final Color onAccent;
  /// Positive / credit amounts.
  final Color positive;
  /// Negative / debit amounts and destructive actions.
  final Color negative;
  /// Attention / warnings.
  final Color warning;

  // ── Spacing scale ──────────────────────────────────────────────────────
  final double space4;
  final double space8;
  final double space12;
  final double space16;
  final double space24;
  final double space32;
  final double space48;

  // ── Radii ──────────────────────────────────────────────────────────────
  final double radius10;
  final double radius14;
  final double radius20;
  final double radius28;

  const AppDesignTokens({
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.positive,
    required this.negative,
    required this.warning,
    required this.space4,
    required this.space8,
    required this.space12,
    required this.space16,
    required this.space24,
    required this.space32,
    required this.space48,
    required this.radius10,
    required this.radius14,
    required this.radius20,
    required this.radius28,
  });

  // ── Theme variants ─────────────────────────────────────────────────────
  static AppDesignTokens light() => const AppDesignTokens(
        surface: Color(0xFFFFFFFF),
        surfaceRaised: Color(0xFFF7F8F3),
        surfaceSunken: Color(0xFFF1F2EC),
        outline: Color(0xFFDEDFD5),
        textPrimary: Color(0xFF23241F),
        // 5.3:1 on surfaceSunken (WCAG AA for normal text).
        textSecondary: Color(0xFF5F6157),
        accent: Color(0xFF2E5C51),
        onAccent: Color(0xFFFFFFFF),
        positive: Color(0xFF2E5C51),
        negative: Color(0xFFB3492F),
        // 5.8:1 on white — warning text is also AA, not just large text.
        warning: Color(0xFF8A5A1E),
        space4: 4,
        space8: 8,
        space12: 12,
        space16: 16,
        space24: 24,
        space32: 32,
        space48: 48,
        radius10: 10,
        radius14: 14,
        radius20: 20,
        radius28: 28,
      );

  static AppDesignTokens dark() => const AppDesignTokens(
        surface: Color(0xFF242320),
        surfaceRaised: Color(0xFF2C2B26),
        surfaceSunken: Color(0xFF1B1A16),
        outline: Color(0xFF3A3833),
        textPrimary: Color(0xFFECEAE1),
        textSecondary: Color(0xFFA7A497),
        accent: Color(0xFF6FC2AA),
        onAccent: Color(0xFF12211C),
        positive: Color(0xFF6FC2AA),
        negative: Color(0xFFE08767),
        warning: Color(0xFFE8A85C),
        space4: 4,
        space8: 8,
        space12: 12,
        space16: 16,
        space24: 24,
        space32: 32,
        space48: 48,
        radius10: 10,
        radius14: 14,
        radius20: 20,
        radius28: 28,
      );

  /// OLED variant of [dark] with true-black surfaces and dimmer outlines so
  /// cards read as hairline-defined panels rather than grey blocks.
  static AppDesignTokens pureBlack() => const AppDesignTokens(
        surface: Color(0xFF000000),
        surfaceRaised: Color(0xFF0B0B0B),
        surfaceSunken: Color(0xFF000000),
        outline: Color(0xFF1C1C1C),
        textPrimary: Color(0xFFECEAE1),
        textSecondary: Color(0xFFA7A497),
        accent: Color(0xFF6FC2AA),
        onAccent: Color(0xFF12211C),
        positive: Color(0xFF6FC2AA),
        negative: Color(0xFFE08767),
        warning: Color(0xFFE8A85C),
        space4: 4,
        space8: 8,
        space12: 12,
        space16: 16,
        space24: 24,
        space32: 32,
        space48: 48,
        radius10: 10,
        radius14: 14,
        radius20: 20,
        radius28: 28,
      );

  @override
  AppDesignTokens copyWith({
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? outline,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? onAccent,
    Color? positive,
    Color? negative,
    Color? warning,
    double? space4,
    double? space8,
    double? space12,
    double? space16,
    double? space24,
    double? space32,
    double? space48,
    double? radius10,
    double? radius14,
    double? radius20,
    double? radius28,
  }) =>
      AppDesignTokens(
        surface: surface ?? this.surface,
        surfaceRaised: surfaceRaised ?? this.surfaceRaised,
        surfaceSunken: surfaceSunken ?? this.surfaceSunken,
        outline: outline ?? this.outline,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        accent: accent ?? this.accent,
        onAccent: onAccent ?? this.onAccent,
        positive: positive ?? this.positive,
        negative: negative ?? this.negative,
        warning: warning ?? this.warning,
        space4: space4 ?? this.space4,
        space8: space8 ?? this.space8,
        space12: space12 ?? this.space12,
        space16: space16 ?? this.space16,
        space24: space24 ?? this.space24,
        space32: space32 ?? this.space32,
        space48: space48 ?? this.space48,
        radius10: radius10 ?? this.radius10,
        radius14: radius14 ?? this.radius14,
        radius20: radius20 ?? this.radius20,
        radius28: radius28 ?? this.radius28,
      );

  @override
  AppDesignTokens lerp(AppDesignTokens? other, double t) {
    if (other == null) return this;
    if (t <= 0) return this;
    if (t >= 1) return other;
    return AppDesignTokens(
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceSunken: Color.lerp(surfaceSunken, other.surfaceSunken, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      space4: _lerpDouble(space4, other.space4, t),
      space8: _lerpDouble(space8, other.space8, t),
      space12: _lerpDouble(space12, other.space12, t),
      space16: _lerpDouble(space16, other.space16, t),
      space24: _lerpDouble(space24, other.space24, t),
      space32: _lerpDouble(space32, other.space32, t),
      space48: _lerpDouble(space48, other.space48, t),
      radius10: _lerpDouble(radius10, other.radius10, t),
      radius14: _lerpDouble(radius14, other.radius14, t),
      radius20: _lerpDouble(radius20, other.radius20, t),
      radius28: _lerpDouble(radius28, other.radius28, t),
    );
  }

  static double _lerpDouble(double a, double b, double t) =>
      a + (b - a) * t;
}

/// Extension so widgets can write `context.tokens` instead of
/// `Theme.of(context).extension<AppDesignTokens>()!`.
extension AppDesignTokensX on BuildContext {
  AppDesignTokens get tokens =>
      Theme.of(this).extension<AppDesignTokens>()!;
}

/// Bundled Inter type scale. Inter is shipped as an asset (pubspec
/// `fonts:` section) so the app loads fully offline — no Google Fonts
/// network requests.
abstract final class AppTypeScale {
  static const _family = 'Inter';

  /// Optional so theme construction can build the text theme without a
  /// [BuildContext]; when omitted the style inherits its color.
  static Color? _color(BuildContext? context, Color? color) =>
      color ?? (context == null ? null : Theme.of(context).colorScheme.onSurface);

  /// Respects Android's bold-text accessibility setting by bumping the
  /// requested weight when a context is available.
  static FontWeight _weight(BuildContext? context, FontWeight weight) {
    if (context == null) return weight;
    if (MediaQuery.maybeBoldTextOf(context) != true) return weight;
    final current = FontWeight.values.indexOf(weight);
    final base = current < 0 ? 3 : current; // default to w400
    final bumped = (base + 2).clamp(0, FontWeight.values.length - 1);
    return FontWeight.values[bumped];
  }

  static TextStyle display({
    BuildContext? context,
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double letterSpacing = -0.02,
    double? height,
  }) =>
      TextStyle(
        fontFamily: _family,
        fontSize: fontSize,
        fontWeight: _weight(context, fontWeight),
        color: _color(context, color),
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle title({
    BuildContext? context,
    double fontSize = 17,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double letterSpacing = -0.01,
    double? height,
  }) =>
      TextStyle(
        fontFamily: _family,
        fontSize: fontSize,
        fontWeight: _weight(context, fontWeight),
        color: _color(context, color),
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle body({
    BuildContext? context,
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double letterSpacing = -0.01,
    double? height,
  }) =>
      TextStyle(
        fontFamily: _family,
        fontSize: fontSize,
        fontWeight: _weight(context, fontWeight),
        color: _color(context, color),
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle label({
    BuildContext? context,
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double letterSpacing = 0.04,
    double? height,
  }) =>
      TextStyle(
        fontFamily: _family,
        fontSize: fontSize,
        fontWeight: _weight(context, fontWeight),
        color: _color(context, color),
        letterSpacing: letterSpacing,
        height: height,
      );

  /// Tabular figures so digits line up in a column.
  static TextStyle amount({
    BuildContext? context,
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
    double? height,
  }) =>
      TextStyle(
        fontFamily: _family,
        fontSize: fontSize,
        fontWeight: _weight(context, fontWeight),
        color: _color(context, color),
        fontFeatures: const [FontFeature.tabularFigures()],
        letterSpacing: -0.02,
        height: height,
      );
}
