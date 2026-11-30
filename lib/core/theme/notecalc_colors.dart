import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// A [ThemeExtension] that carries the extra NoteCalc-specific semantic colors
/// (surface-2, border, accent-2, danger-2, text-2) that Material's ColorScheme
/// doesn't have built-in slots for.
@immutable
class NoteCalcColors extends ThemeExtension<NoteCalcColors> {
  const NoteCalcColors({
    required this.bg,
    required this.surface2,
    required this.text2,
    required this.accent2,
    required this.accentContrast,
    required this.border,
    required this.danger,
    required this.danger2,
  });

  final Color bg;
  final Color surface2;
  final Color text2;
  final Color accent2;
  final Color accentContrast;
  final Color border;
  final Color danger;
  final Color danger2;

  static const light = NoteCalcColors(
    bg: AppTokens.lightBg,
    surface2: AppTokens.lightSurface2,
    text2: AppTokens.lightText2,
    accent2: AppTokens.lightAccent2,
    accentContrast: AppTokens.lightAccentContrast,
    border: AppTokens.lightBorder,
    danger: AppTokens.lightDanger,
    danger2: AppTokens.lightDanger2,
  );

  static const dark = NoteCalcColors(
    bg: AppTokens.darkBg,
    surface2: AppTokens.darkSurface2,
    text2: AppTokens.darkText2,
    accent2: AppTokens.darkAccent2,
    accentContrast: AppTokens.darkAccentContrast,
    border: AppTokens.darkBorder,
    danger: AppTokens.darkDanger,
    danger2: AppTokens.darkDanger2,
  );

  /// OLED variant of [dark] with a true-black background.
  static const darkPureBlack = NoteCalcColors(
    bg: AppTokens.blackBg,
    surface2: AppTokens.blackSurface2,
    text2: AppTokens.darkText2,
    accent2: AppTokens.darkAccent2,
    accentContrast: AppTokens.darkAccentContrast,
    border: AppTokens.blackBorder,
    danger: AppTokens.darkDanger,
    danger2: AppTokens.darkDanger2,
  );

  @override
  NoteCalcColors copyWith({
    Color? bg,
    Color? surface2,
    Color? text2,
    Color? accent2,
    Color? accentContrast,
    Color? border,
    Color? danger,
    Color? danger2,
  }) =>
      NoteCalcColors(
        bg: bg ?? this.bg,
        surface2: surface2 ?? this.surface2,
        text2: text2 ?? this.text2,
        accent2: accent2 ?? this.accent2,
        accentContrast: accentContrast ?? this.accentContrast,
        border: border ?? this.border,
        danger: danger ?? this.danger,
        danger2: danger2 ?? this.danger2,
      );

  @override
  NoteCalcColors lerp(NoteCalcColors? other, double t) {
    if (other == null) return this;
    return NoteCalcColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      text2: Color.lerp(text2, other.text2, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      accentContrast: Color.lerp(accentContrast, other.accentContrast, t)!,
      border: Color.lerp(border, other.border, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      danger2: Color.lerp(danger2, other.danger2, t)!,
    );
  }
}

/// Convenience extension so widgets can write `context.nc` instead of
/// `Theme.of(context).extension<NoteCalcColors>()!`.
extension NoteCalcColorsX on BuildContext {
  NoteCalcColors get nc => Theme.of(this).extension<NoteCalcColors>()!;
}
