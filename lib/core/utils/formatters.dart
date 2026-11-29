import 'package:material_ui/material_ui.dart';

/// Formats a double as "1,234.00" (comma-separated, 2 decimal places).
/// Spec: decimal separator is `.` only; no locale switching.
String formatAmount(double value) {
  final abs = value.abs();
  final parts = abs.toStringAsFixed(2).split('.');
  final intPart = parts[0];
  final decPart = parts[1];

  final buf = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
    buf.write(intPart[i]);
  }
  return '${value < 0 ? '-' : ''}${buf.toString()}.$decPart';
}

/// Human-readable relative timestamp ("2h ago", "Yesterday", "3d ago").
String timeAgo(DateTime dt) {
  final diff = DateTime.now().difference(dt);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  if (diff.inDays < 14) return '1w ago';
  return '${(diff.inDays / 7).floor()}w ago';
}

// ── Deterministic folder colors ──────────────────────────────────────────────
// Pastel swatches used on folder list rows (matches design file swatches).
const _swatchPalette = [
  Color(0xFFEFDCB8), // warm sand   — Coffee Log
  Color(0xFFC7DED0), // sage green  — Trips
  Color(0xFFD6E4C3), // light green — Groceries
  Color(0xFFCDD9ED), // sky blue
  Color(0xFFE8D5E8), // lavender
  Color(0xFFFFD5C8), // peach
];

// Deeper dot colors for the folder indicator on note cards.
const _dotPalette = [
  Color(0xFFC08A3E), // amber
  Color(0xFF3E7CC0), // blue
  Color(0xFF4E9163), // green
  Color(0xFF7B5EA7), // purple
  Color(0xFFB55E7A), // rose
  Color(0xFF5E8AB5), // steel blue
];

/// Soft pastel background color for a folder row/chip, derived from [folderId].
Color folderSwatchColor(int folderId) =>
    _swatchPalette[folderId.abs() % _swatchPalette.length];

/// Solid dot color for a folder's inline tag on note cards, derived from [folderId].
Color folderDotColor(int folderId) =>
    _dotPalette[folderId.abs() % _dotPalette.length];
