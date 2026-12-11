import 'package:material_ui/material_ui.dart';

import '../util/constants.dart';
import '../util/calculate_contrast.dart';

typedef Palette = Map<ColorType, Color>;
const roles = [ColorType.Primary, ColorType.Secondary, ColorType.Background, ColorType.Surface];

const editions = [
  [0xFF304BEB, 0xFFFF5935, 0xFFFFF1CE, 0xFF191923],
  [0xFFB5EF52, 0xFFAA91FF, 0xFF242233, 0xFFF9F5EA],
  [0xFF90213F, 0xFFFC7451, 0xFFFAC6DC, 0xFF36122A],
  [0xFF00604B, 0xFFEDA724, 0xFFF5F0DB, 0xFF172C27],
  [0xFFFE5135, 0xFF99CFFF, 0xFF221F1F, 0xFFFFEFDB],
  [0xFF6744C0, 0xFFFB96B9, 0xFFE6DFFF, 0xFF211743],
];

Palette palette(List<int> colors) => {for (final (i, role) in roles.indexed) role: Color(colors[i])};
List<int> valuesOf(Palette colors) => [for (final role in roles) colors[role]!.toARGB32()];
String hex(Color c) => c.toARGB32().toRadixString(16).substring(2).toUpperCase();
Color? parseHex(String text) {
  final code = text.trim().replaceFirst(RegExp('^#'), '');
  if (!RegExp(r'^(?:[a-fA-F0-9]{3}|[a-fA-F0-9]{6})$').hasMatch(code)) return null;
  return Color(0xff000000 | int.parse(code.length == 3 ? code.split('').map((x) => x + x).join() : code, radix: 16));
}

Color inkOn(Color c) => c.computeLuminance() > .179 ? Colors.black : Colors.white;
String rating(double ratio) => switch (ratio) {
  >= 7 => 'AAA',
  >= 4.5 => 'AA',
  >= 3 => 'AA large',
  _ => 'Low',
};

// Check actual 8-bit colors on both sides of the current lightness.
Color? fitContrast(Color color, Color against, double target) {
  final hsl = HSLColor.fromColor(color);
  for (var i = 0; i <= 255; i++) {
    for (final direction in [-1, 1]) {
      final l = (hsl.lightness + direction * i / 255).clamp(0.0, 1.0);
      final candidate = Color(hsl.withLightness(l).toColor().toARGB32());
      if (calculateContrast(candidate, against) >= target) return candidate;
    }
  }
  return null;
}
