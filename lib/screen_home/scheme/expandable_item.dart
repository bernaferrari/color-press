import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hsluv/hsluvcolor.dart';

import '../../util/constants.dart';
import 'compacted_item.dart';
import 'expanded_item.dart';
import 'same_as.dart';
import 'widgets/expanded_section.dart';

class const SchemeExpandableItem(
  final Map<ColorType, Color> rgbColors,
  final Map<ColorType, Color> colorWithBlindness,
  final Map<ColorType, HSLuvColor> hsluvColors,
  final Map<ColorType, bool> locked, {
  super.key,
}) extends StatefulWidget {
  @override
  State<SchemeExpandableItem> createState() => _SchemeExpandableItemState();
}

class _SchemeExpandableItemState() extends State<SchemeExpandableItem> {
  late int index =
      PageStorage.of(context).readState(context, identifier: const ValueKey<String>("SchemeExpandableItem")) ?? -1;

  void onValueChanged(int newValue) {
    setState(() {
      index = newValue;
      PageStorage.of(context).writeState(context, index, identifier: const ValueKey<String>("SchemeExpandableItem"));
    });
  }

  @override
  Widget build(BuildContext context) {
    final rgbColorsList = widget.rgbColors.values.toList();
    final keysList = widget.rgbColors.keys.toList();

    return Column(
      children: <Widget>[
        for (int i = 0; i < widget.rgbColors.length; i++) ...[
          SchemeCompactedItem(
            rgbColor: rgbColorsList[i],
            currentType: keysList[i],
            expanded: index == i,
            locked: widget.locked[keysList[i]] ?? false,
            onPressed: () {
              onValueChanged(index == i ? -1 : i);
            },
          ),
          _ExpandedAnimated(
            expanded: index == i,
            rgbColor: rgbColorsList[i],
            hsluvColor: widget.hsluvColors[keysList[i]]!,
            rgbColorWithBlindness: widget.colorWithBlindness[keysList[i]]!,
            isLocked: widget.locked[keysList[i]],
            selected: keysList[i],
          ),
        ],
      ],
    );
  }
}

class const _ExpandedAnimated({
  required final bool expanded,
  required final Color rgbColor,
  required final HSLuvColor hsluvColor,
  required final Color rgbColorWithBlindness,
  required final ColorType selected,
  final bool? isLocked,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = hsluvColor.lightness < kLightnessThreshold
        ? ColorScheme.dark(primary: rgbColor)
        : ColorScheme.light(primary: rgbColor);

    return ExpandedSection(
      expand: expanded,
      child: Theme(
        data:
            ThemeData.from(
              colorScheme: scheme,
              textTheme: TextTheme(
                labelLarge: GoogleFonts.lato(),
                bodyMedium: GoogleFonts.lato(fontWeight: FontWeight.w400, fontSize: 14),
              ),
            ).copyWith(
              buttonTheme: ButtonThemeData(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: scheme.onSurface.withValues(alpha: 0.70)),
                ),
              ),
            ),
        child: Container(
          color: rgbColorWithBlindness,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeInOut,
            transitionBuilder: (child, animation) {
              return SizeTransition(sizeFactor: animation, child: child);
            },
            child: (isLocked ?? false)
                ? SameAs(selected: selected, color: rgbColor, lightness: hsluvColor.lightness)
                : SchemeExpandedItem(
                    rgbColor: rgbColor,
                    hsLuvColor: hsluvColor,
                    rgbColorWithBlindness: rgbColorWithBlindness,
                    selected: selected,
                  ),
          ),
        ),
      ),
    );
  }
}
