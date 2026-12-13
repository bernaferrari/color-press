import 'dart:ui';

import 'package:flutter/painting.dart' show HSVColor, HSLColor;
import 'package:hsluv/hsluv.dart';
import 'package:material_color_utilities/hct/hct.dart';

import 'oklch_color.dart';

enum PickerSpace(final String label, final String description) {
  oklch('OKLCH', 'Oklab lightness and chroma'),
  hct('HCT', 'Material hue, chroma and tone'),
  hsluv('HSLuv', 'Saturation relative to the gamut'),
  hsv('HSV', 'Hue, saturation and value'),
  hsl('HSL', 'Hue, saturation and lightness');

  String get strengthLabel => usesSaturation ? 'Saturation' : 'Chroma';
  bool get usesSaturation => this == hsluv || this == hsv || this == hsl;
  String get levelLabel => switch (this) {
    hct => 'Tone',
    hsv => 'Value',
    _ => 'Lightness',
  };

  double limit(double hue, double level) {
    if (!usesSaturation && (level <= 0 || level >= 100)) return 0;
    return switch (this) {
      oklch => OklchColor.maxChromaForLH(level, hue),
      hct => Hct.from(hue, 150, level).chroma,
      hsluv || hsv || hsl => 100,
    };
  }

  // Keep the ring legible even when the edited color is black or white.
  Color ringColor(double hue) => switch (this) {
    oklch => OklchColor(hue: hue, lightness: 68, chroma: .32).toColor(),
    hct => Color(Hct.from(hue, 150, 62).toInt()),
    hsv || hsl => HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
    hsluv => HSLuvColor.fromHSL(hue, 100, 62).toColor(),
  };

  static final _rings = <PickerSpace, List<Color>>{};
  List<Color> get ring => _rings.putIfAbsent(this, () => List.generate(84, (i) => ringColor(i * 360 / 84)));
}

/// Coordinates are independent of the quantized swatch. A drag can pass through
/// black or white and recover the requested hue and chroma on the other side.
class PickerColor(
  final PickerSpace space,
  final double hue,
  final double requested,
  final double level, {
  final Color? source,
  final double? _fraction,
}) {
  factory fromColor(PickerSpace space, Color color) {
    final neutral = color.r == color.g && color.g == color.b;
    PickerColor coordinates(double hue, double amount, double level) =>
        PickerColor(space, neutral ? 0 : hue, neutral ? 0 : amount, level.clamp(0.0, 100.0), source: color);
    switch (space) {
      case .oklch:
        final c = OklchColor.fromColor(color);
        return coordinates(c.hue, c.chroma, c.lightness);
      case .hct:
        final c = Hct.fromInt(color.toARGB32());
        return coordinates(c.hue, c.chroma, c.tone);
      case .hsv:
        final c = HSVColor.fromColor(color);
        return coordinates(c.hue, c.saturation * 100, c.value * 100);
      case .hsl:
        final c = HSLColor.fromColor(color);
        return coordinates(c.hue, c.saturation * 100, c.lightness * 100);
      case .hsluv:
        final c = HSLuvColor.fromRawColor(color);
        return coordinates(c.hue, c.saturation, c.lightness);
    }
  }

  late final double maximum = space.limit(hue, level);
  // Keep the horizontal coordinate even when the entire row is black or white.
  late final double fraction = _fraction ?? (maximum == 0 ? 0.0 : (requested / maximum).clamp(0.0, 1.0));

  PickerColor withHue(double degrees) => PickerColor(space, degrees % 360, 0, level).withFraction(fraction);
  PickerColor withLevel(double value) => PickerColor(space, hue, 0, value.clamp(0.0, 100.0)).withFraction(fraction);
  PickerColor withFraction(double value) {
    final x = value.clamp(0.0, 1.0);
    return PickerColor(space, hue, maximum * x, level, fraction: x);
  }

  // RGB endpoints have no recoverable hue or chroma. HSV white is different:
  // it requires zero saturation, even at full value.
  PickerColor withRgb(Color color) => switch (color.toARGB32()) {
    0xff000000 => withLevel(0),
    0xffffffff when space != PickerSpace.hsv => withLevel(100),
    _ => PickerColor.fromColor(space, color),
  };

  // Contrast suggestions vary lightness while retaining the original chroma.
  PickerColor withAbsoluteChromaAtLevel(double value) => PickerColor(space, hue, requested, value);

  late final Color rgb = source ?? _render();
  Color _render() {
    if (level <= 0) return const Color(0xff000000);
    if (level >= 100 && space != PickerSpace.hsv) return const Color(0xffffffff);
    final argb = switch (space) {
      .oklch => OklchColor(hue: hue, chroma: requested, lightness: level).toColor().toARGB32(),
      .hct => Hct.from(hue, requested, level).toInt(),
      .hsv => HSVColor.fromAHSV(1, hue, requested / 100, level / 100).toColor().toARGB32(),
      .hsl => HSLColor.fromAHSL(1, hue, requested / 100, level / 100).toColor().toARGB32(),
      .hsluv => HSLuvColor.fromHSL(hue, requested, level).toColor().toARGB32(),
    };
    return Color(argb);
  }
}
