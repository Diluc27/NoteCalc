import 'package:material_ui/material_ui.dart';

/// All raw design token values, extracted 1-to-1 from the HTML design file.
/// Every value here has a named counterpart in the CSS :root / [data-theme] blocks.
abstract final class AppTokens {
  // ── Light palette ──────────────────────────────────────────────────────────
  static const lightBg = Color(0xFFF1F2EC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurface2 = Color(0xFFE8E9E1);
  static const lightText = Color(0xFF23241F);
  static const lightText2 = Color(0xFF5F6157);
  static const lightAccent = Color(0xFF2E5C51);
  static const lightAccent2 = Color(0xFFDCE8E2);
  static const lightAccentContrast = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFDEDFD5);
  static const lightDanger = Color(0xFFB3492F);
  static const lightDanger2 = Color(0xFFF3E1DA);

  // ── Dark palette ───────────────────────────────────────────────────────────
  static const darkBg = Color(0xFF1B1A16);
  static const darkSurface = Color(0xFF242320);
  static const darkSurface2 = Color(0xFF2C2B26);
  static const darkText = Color(0xFFECEAE1);
  static const darkText2 = Color(0xFFA7A497);
  static const darkAccent = Color(0xFF6FC2AA);
  static const darkAccent2 = Color(0xFF23332C);
  static const darkAccentContrast = Color(0xFF12211C);
  static const darkBorder = Color(0xFF3A3833);
  static const darkDanger = Color(0xFFE08767);
  static const darkDanger2 = Color(0xFF3A241D);

  // ── Pure black (OLED) dark palette ─────────────────────────────────────────
  // Used when the "Pure black dark mode" setting is on. Only the background and
  // neutral surfaces change; accents and text stay on the dark palette.
  static const blackBg = Color(0xFF000000);
  static const blackSurface = Color(0xFF0B0B0B);
  static const blackSurface2 = Color(0xFF151515);
  static const blackBorder = Color(0xFF1C1C1C);

  /// User-selectable folder colours. Kept in the token file so the folder
  /// editor never hard-codes a colour; the first entry is the default accent.
  static const folderPalette = <Color>[
    lightAccent,
    Color(0xFFC08A3E),
    Color(0xFF3E7CC0),
    Color(0xFF4E9163),
    Color(0xFF7B5EA7),
    Color(0xFFB55E7A),
  ];

  // ── Shape ──────────────────────────────────────────────────────────────────
  static const radiusCard = 18.0;
  static const radiusPanel = 16.0;
  static const radiusIconBtn = 10.0;
  static const radiusChip = 999.0;
  static const radiusFab = 18.0;
  static const radiusSheet = 22.0;

  // ── Spacing ────────────────────────────────────────────────────────────────
  static const paddingCard = EdgeInsets.symmetric(horizontal: 16, vertical: 14);
  static const paddingScreen = EdgeInsets.symmetric(horizontal: 18);
  static const gapSmall = 8.0;
  static const gapMedium = 12.0;
  static const gapLarge = 16.0;
}
