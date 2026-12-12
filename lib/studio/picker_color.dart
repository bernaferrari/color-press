import 'dart:math' as math;
import 'dart:ui';

import 'package:hsluv/hsluv.dart';
import 'package:material_color_utilities/hct/hct.dart';

import 'oklch_color.dart';

enum PickerSpace(final String label, final String description) {
  oklch('OKLCH', 'Oklab lightness and chroma'),
  hct('HCT', 'Material hue, chroma and tone'),
  hsluv('HSLuv', 'Saturation relative to the gamut');

  String get strengthLabel => this == hsluv ? 'Saturation' : 'Chroma';
  String get levelLabel => this == hct ? 'Tone' : 'Lightness';

  double limit(double hue, double level) {
    if (level <= 0 || level >= 100) return 0;
    return switch (this) {
      oklch => OklchColor.maxChromaForLH(level, hue),
      hct => Hct.from(hue, 150, level).chroma,
      hsluv => Hsluv.maxChromaForLH(level, hue),
    };
  }

  // Keep the ring legible even when the edited color is black or white.
  Color ringColor(double hue) => switch (this) {
    oklch => OklchColor(hue: hue, lightness: 68, chroma: .32).toColor(),
    hct => Color(Hct.from(hue, 150, 62).toInt()),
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
      case .hsluv:
        final c = HSLuvColor.fromRawColor(color);
        return coordinates(c.hue, c.saturation, c.lightness);
    }
  }

  late final double maxChroma = space.limit(hue, level);
  late final double maximum = space == PickerSpace.hsluv ? 100 : maxChroma;
  double get strength => math.min(requested, maximum);
  double get fraction => maximum == 0 ? 0 : strength / maximum;
  PickerColor withHue(double degrees) => PickerColor(space, degrees % 360, requested, level);
  PickerColor withLevel(double value) => PickerColor(space, hue, requested, value.clamp(0.0, 100.0));
  PickerColor withFraction(double value) => PickerColor(space, hue, maximum * value.clamp(0.0, 1.0), level);

  late final Color rgb = source ?? _render();
  Color _render() {
    if (level <= 0) return const Color(0xff000000);
    if (level >= 100) return const Color(0xffffffff);
    final argb = switch (space) {
      .oklch => OklchColor(hue: hue, chroma: requested, lightness: level).toColor().toARGB32(),
      .hct => Hct.from(hue, requested, level).toInt(),
      .hsluv => HSLuvColor.fromHSL(hue, requested, level).toColor().toARGB32(),
    };
    return Color(argb);
  }

  String formatStrength(double fraction) => switch (space) {
    .oklch => (maximum * fraction).toStringAsFixed(3),
    .hct => (maximum * fraction).toStringAsFixed(1),
    .hsluv => '${(fraction * 100).round()}%',
  };
}
