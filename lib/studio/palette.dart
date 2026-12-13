import 'package:material_ui/material_ui.dart';

import '../util/constants.dart';
import '../util/calculate_contrast.dart';
import 'picker_color.dart';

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

// Search toward both endpoints. Keep a passing 8-bit swatch at each step
// so rounding a borderline suggestion cannot put the export below target.
Color? fitContrast(Color color, Color against, double target, {PickerSpace space = PickerSpace.hct}) {
  if (calculateContrast(color, against) >= target) return color;
  final origin = PickerColor.fromColor(space, color);
  PickerColor? best;
  for (final end in [0.0, 100.0]) {
    var pass = origin.withAbsoluteChromaAtLevel(end);
    if (calculateContrast(pass.rgb, against) < target) continue;
    var fail = origin.level;
    for (var i = 0; i < 14; i++) {
      final mid = origin.withAbsoluteChromaAtLevel((fail + pass.level) / 2);
      if (calculateContrast(mid.rgb, against) >= target) {
        pass = mid;
      } else {
        fail = mid.level;
      }
    }
    if (best == null || (pass.level - origin.level).abs() < (best.level - origin.level).abs()) best = pass;
  }
  // Full HSV value can still be dark. Continue toward white at full value.
  if (best == null && space == PickerSpace.hsv) {
    final bright = origin.withLevel(100);
    var pass = bright.withFraction(0);
    if (calculateContrast(pass.rgb, against) < target) return null;
    var fail = bright.fraction;
    for (var i = 0; i < 14; i++) {
      final mid = bright.withFraction((pass.fraction + fail) / 2);
      if (calculateContrast(mid.rgb, against) >= target) {
        pass = mid;
      } else {
        fail = mid.fraction;
      }
    }
    return pass.rgb;
  }
  return best?.rgb;
}
