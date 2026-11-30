/// Dart script to generate the NoteCalc app icon PNG.
/// Run with: dart run scripts/generate_icon.dart
///
/// Produces:  assets/icon/icon.png  (1024×1024)
///            assets/icon/icon_fg.png (1024×1024, transparent bg for adaptive)
library;

import 'dart:io';
import 'package:image/image.dart';

void main() {
  const size = 1024;

  // ── Accent color #2E5C51 ──────────────────────────────────────────────────
  final bg = ColorRgba8(0x2E, 0x5C, 0x51, 0xFF);
  final fg = ColorRgba8(0xFF, 0xFF, 0xFF, 0xFF);
  final transparent = ColorRgba8(0x00, 0x00, 0x00, 0x00);

  // ── Full icon (flat, for iOS / legacy Android) ────────────────────────────
  final full = Image(width: size, height: size, numChannels: 4);
  fill(full, color: bg);
  _drawN(full, fg);
  _saveToFile(full, 'assets/icon/icon.png');

  // ── Foreground icon (transparent background, for Android adaptive) ────────
  final fgImg = Image(width: size, height: size, numChannels: 4);
  fill(fgImg, color: transparent);
  _drawN(fgImg, fg);
  _saveToFile(fgImg, 'assets/icon/icon_fg.png');

  stdout.writeln('Icons written to assets/icon/');
}

/// Draws a bold geometric "N" centred on [img] using [color].
void _drawN(Image img, Color color) {
  const s = 1024;
  // Bar dimensions
  const barW = 108; // vertical bar width
  const barH = 480; // vertical bar height
  const lx = 230; // left bar x
  const rx = 686; // right bar x (lx + barW + gap + barW ≈ symmetric)
  const ty = 272; // top y
  const by = ty + barH; // bottom y

  // Left vertical bar
  fillRect(img, x1: lx, y1: ty, x2: lx + barW, y2: by, color: color);

  // Right vertical bar
  fillRect(img, x1: rx, y1: ty, x2: rx + barW, y2: by, color: color);

  // Diagonal — rasterise as a series of scanlines (trapezoid shape)
  // Top-right of left bar  →  bottom-left of right bar
  const diagTop = ty;
  const diagBottom = by;
  final totalHeight = diagBottom - diagTop;

  for (int y = diagTop; y <= diagBottom; y++) {
    final t = (y - diagTop) / totalHeight;
    // x at this scanline: lerp from (lx + barW) at top to (rx) at bottom
    final xLeft = (lx + barW + t * (rx - lx - barW)).round();
    // Right edge of diagonal stroke (constant width = barW)
    final xRight = xLeft + barW;
    for (int x = xLeft; x <= xRight && x < s; x++) {
      img.setPixel(x, y, color);
    }
  }
}

void _saveToFile(Image img, String path) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(encodePng(img));
  stdout.writeln('  Wrote $path');
}
