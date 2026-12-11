import 'package:material_ui/material_ui.dart';

import '../../contrast_util.dart';
import '../../example/color_with_inter.dart';
import '../../example/hsinter.dart';
import '../../util/hsinter_tiny.dart';
import 'vertical_picker_main.dart';

class const HSVSelector({super.key, final Color? color, final bool? moreColors = false}) extends StatelessWidget {
  // initial color
  @override
  Widget build(BuildContext context) {
    // maximum number of items
    final int itemsOnScreen = ((MediaQuery.of(context).size.height - 56 * 4) / 56).ceil();

    final int toneSize = moreColors! ? itemsOnScreen * 2 : itemsOnScreen;
    final int hueSize = moreColors! ? 90 : 45;

    const HSInterType kind = HSInterType.HSV;
    final HSInterColor inter = HSInterColor.fromColor(color!, kind);

    return HSGenericScreen(
      color: inter,
      kind: kind,
      fetchHue: () => hsinterAlternatives(inter, hueSize).convertToColorWithInter(),
      fetchSat: () => hsinterTones(inter, toneSize, 0.0, 1.0).convertToColorWithInter(),
      fetchLight: () => hsinterLightness(inter, toneSize, 0.0, 1.0).convertToColorWithInter(),
      hueTitle: hueStr,
      satTitle: satStr,
      lightTitle: valueStr,
      toneSize: toneSize,
    );
  }
}
