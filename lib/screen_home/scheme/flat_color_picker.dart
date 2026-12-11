import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hsluv/hsluvcolor.dart';

import '../../blocs/blocs.dart';
import '../../contrast_util.dart';
import '../../util/constants.dart';
import '../../util/when.dart';

class const FlatColorPicker({super.key, final String? kind, final ColorType? selected, final List<HSLuvColor>? colors})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (int i = 0; i < colors!.length; i++)
            Expanded(
              child: SizedBox(
                height: 48,
                child: _SelectorItem(
                  color: colors![i].toColor(),
                  hsLuvColor: colors![i],
                  category: kind,
                  onPressed: () {
                    context.read<ColorsCubit>().updateColor(hsLuvColor: colors![i], selected: selected);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class const _SelectorItem({
  final Color? color,
  final VoidCallback? onPressed,
  final String? category = "",
  final HSLuvColor? hsLuvColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Color textColor = (hsLuvColor!.lightness < kLightnessThreshold)
        ? Colors.white.withValues(alpha: 0.87)
        : Colors.black87;

    final String writtenValue = when<String>({
      () => category == hueStr: () => hsLuvColor!.hue.round().toString(),
      () => category == satStr: () => hsLuvColor!.saturation.toStringAsFixed(0),
      () => category == lightStr || category == valueStr: () => hsLuvColor!.lightness.toStringAsFixed(0),
    });

    final cornerText = Text(
      writtenValue,
      style: Theme.of(context).textTheme.bodySmall!.copyWith(color: textColor, fontWeight: FontWeight.w700),
    );

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: color,
        padding: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(),
      ),
      onPressed: onPressed,
      child: cornerText,
    );
  }
}
