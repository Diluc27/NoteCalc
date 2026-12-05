import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/core/theme/tokens/app_design_tokens.dart';

double _luminance(Color c) {
  double lin(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  final r = lin(c.r);
  final g = lin(c.g);
  final b = lin(c.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrast(Color a, Color b) {
  final l1 = _luminance(a);
  final l2 = _luminance(b);
  final bright = l1 > l2 ? l1 : l2;
  final dark = l1 > l2 ? l2 : l1;
  return (bright + 0.05) / (dark + 0.05);
}

void main() {
  group('theme contrast (WCAG AA normal text >= 4.5)', () {
    void check(String name, AppDesignTokens t) {
      expect(_contrast(t.textPrimary, t.surface),
          greaterThanOrEqualTo(4.5), reason: '$name textPrimary/surface');
      expect(_contrast(t.textPrimary, t.surfaceRaised),
          greaterThanOrEqualTo(4.5), reason: '$name textPrimary/surfaceRaised');
      expect(_contrast(t.textSecondary, t.surface),
          greaterThanOrEqualTo(4.5), reason: '$name textSecondary/surface');
      expect(_contrast(t.textSecondary, t.surfaceSunken),
          greaterThanOrEqualTo(4.5), reason: '$name textSecondary/surfaceSunken');
      expect(_contrast(t.accent, t.surface),
          greaterThanOrEqualTo(3.0), reason: '$name accent/surface (UI component)');
      expect(_contrast(t.onAccent, t.accent),
          greaterThanOrEqualTo(4.5), reason: '$name onAccent/accent');
    }

    test('light', () => check('light', AppDesignTokens.light()));
    test('dark', () => check('dark', AppDesignTokens.dark()));
    test('pure black', () => check('pureBlack', AppDesignTokens.pureBlack()));
  });
}
