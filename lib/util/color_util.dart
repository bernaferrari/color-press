import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

Color compositeColors(Color foreground, Color background, double overlay) {
  assert(overlay <= 1.0);
  final colorForeground = foreground.withValues(alpha: overlay);
  return Color.alphaBlend(colorForeground, background);
}

Color blendColorWithBackground(Color color, [Color background = const Color(0xff121212)]) {
  return Color.alphaBlend(color.withValues(alpha: 0.08), background);
}

extension ColorHex<E> on Color {
  String toHexStr() => "#${toARGB32().toRadixString(16).substring(2)}";

  String toStr() => toARGB32().toRadixString(16).substring(2);
}

double interval(double value, double min, double max) {
  return math.min(math.max(value, min), max);
}
