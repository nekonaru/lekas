/// WCAG contrast math, pure. Used by the design token tests to prove that
/// foreground and background pairs stay readable in both themes.
library;

import 'dart:math' as math;

/// Relative luminance of an sRGB colour (WCAG 2.1, section 8).
double relativeLuminance(int r, int g, int b) {
  double channel(int value) {
    final c = value / 255;
    return c <= 0.03928 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b);
}

/// Contrast ratio between two colours, from 1.0 to 21.0.
double contrastRatio(int r1, int g1, int b1, int r2, int g2, int b2) {
  final a = relativeLuminance(r1, g1, b1);
  final b = relativeLuminance(r2, g2, b2);
  final lighter = a > b ? a : b;
  final darker = a > b ? b : a;
  return (lighter + 0.05) / (darker + 0.05);
}

/// AA threshold for normal body text.
const double kContrastBody = 4.5;

/// AA threshold for large text (18pt regular or 14pt bold).
const double kContrastLarge = 3.0;

bool meetsBodyContrast(
  int r1,
  int g1,
  int b1,
  int r2,
  int g2,
  int b2,
) =>
    contrastRatio(r1, g1, b1, r2, g2, b2) >= kContrastBody;
