import 'package:material_ui/material_ui.dart';

import '../../blocs/blocs.dart';
import '../../util/constants.dart';
import 'widgets/contrast_widgets.dart';

class const ContrastCircleGroup({
  super.key,
  required final ContrastRatioState state,
  required final Map<ColorType, Color>? rgbColorsWithBlindness,
  required final bool isInCard,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sizeCondition = MediaQuery.of(context).size.width > 850 || !isInCard;

    return Flex(
      direction: sizeCondition ? Axis.horizontal : Axis.vertical,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (state.selectedColorType == ColorType.Primary || state.selectedColorType == ColorType.Secondary) ...[
          ContrastCircle(
            title: state.selectedColorType.name,
            subtitle: ColorType.Background.name,
            contrast: state.contrastValues[0],
            contrastingColor: rgbColorsWithBlindness![state.selectedColorType],
            circleColor: rgbColorsWithBlindness![ColorType.Background],
            sizeCondition: sizeCondition,
          ),
          ContrastCircle(
            title: state.selectedColorType.name,
            subtitle: ColorType.Surface.name,
            contrast: state.contrastValues[1],
            contrastingColor: rgbColorsWithBlindness![state.selectedColorType],
            circleColor: rgbColorsWithBlindness![ColorType.Surface],
            sizeCondition: sizeCondition,
          ),
        ] else if (state.selectedColorType == ColorType.Background || state.selectedColorType == ColorType.Surface) ...[
          ContrastCircle(
            title: state.selectedColorType.name,
            subtitle: ColorType.Primary.name,
            contrast: state.contrastValues[0],
            contrastingColor: rgbColorsWithBlindness![ColorType.Primary],
            circleColor: rgbColorsWithBlindness![state.selectedColorType],
            sizeCondition: sizeCondition,
          ),
          ContrastCircle(
            title: state.selectedColorType.name,
            subtitle: ColorType.Secondary.name,
            contrast: state.contrastValues[1],
            contrastingColor: rgbColorsWithBlindness![ColorType.Secondary],
            circleColor: rgbColorsWithBlindness![state.selectedColorType],
            sizeCondition: sizeCondition,
          ),
        ],
      ],
    );
  }
}
