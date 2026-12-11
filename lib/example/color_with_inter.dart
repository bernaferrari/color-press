import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../util/color_util.dart';
import 'hsinter.dart';

extension ListConversion<T> on List<Color> {
  List<ColorWithInter> convertToInter(HSInterType kind) =>
      map((c) => ColorWithInter(c, HSInterColor.fromColor(c, kind))).toList();
}

extension ListConversionInter<T> on List<HSInterColor> {
  List<ColorWithInter> convertToColorWithInter() => map((c) => ColorWithInter(c.toColor(), c)).toList();
}

class ColorWithInter(final Color color, final HSInterColor inter) {
  this : lum = color.computeLuminance(), colorHex = color.toHexStr();

  final String colorHex;
  final double lum;
}
