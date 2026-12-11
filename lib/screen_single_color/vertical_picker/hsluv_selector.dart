import 'package:colorstudio/example/color_with_inter.dart';
import 'package:colorstudio/example/hsinter.dart';
import 'package:colorstudio/util/hsinter_tiny.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hsluv/hsluvcolor.dart';

import '../../contrast_util.dart';
import 'vertical_picker_main.dart';

class const HSLuvSelector({final HSLuvColor? color, final bool? moreColors = false, super.key})
    extends StatelessWidget {
  // initial color
  @override
  Widget build(BuildContext context) {
    const HSInterType kind = HSInterType.HSLuv;

    // maximum number of items
    final int itemsOnScreen = ((MediaQuery.of(context).size.height - 56 * 4) / 56).ceil();

    final int toneSize = moreColors! ? itemsOnScreen * 2 : itemsOnScreen;
    final int hueSize = moreColors! ? 90 : 45;

    final inter = HSInterColor.fromHSLuv(color!);

    return HSGenericScreen(
      color: inter,
      kind: kind,
      fetchHue: () => hsinterAlternatives(inter, hueSize).convertToColorWithInter(),
      fetchSat: () => hsinterTones(inter, toneSize, 0, 100).convertToColorWithInter(),
      fetchLight: () => hsinterLightness(inter, toneSize, 0, 100).convertToColorWithInter(),
      hueTitle: hueStr,
      satTitle: satStr,
      lightTitle: lightStr,
      toneSize: toneSize,
    );
  }
}
