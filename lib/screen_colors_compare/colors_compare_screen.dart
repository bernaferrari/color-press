import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hsluv/hsluvcolor.dart';

import '../blocs/blocs.dart';
import '../blocs/multiple_contrast_compare/rgb_hsluv_tuple.dart';
import '../contrast_util.dart';
import '../example/mdc/components.dart';
import '../example/widgets/loading_indicator.dart';
import '../example/widgets/update_color_dialog.dart';
import '../screen_home/scheme/same_as.dart';
import '../util/color_util.dart';
import '../util/constants.dart';
import '../util/selected.dart';
import '../util/shuffle_color.dart';
import '../util/widget_space.dart';
import 'multi_row_color_picker.dart';
import 'single_row_contrast_color_picker.dart';

class const ColorsCompareScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MultipleContrastCompareCubit, MultipleColorCompareState>(
      builder: (_, state) {
        if (state.colorsCompared.isEmpty) {
          return const Scaffold(body: LoadingIndicator());
        }

        final selectedColor = state.colorsCompared[state.selectedKey]!;

        ColorScheme colorScheme;
        if (selectedColor.rgbColor.computeLuminance() > kLumContrast) {
          colorScheme = ColorScheme.light(primary: selectedColor.rgbColor, surface: selectedColor.rgbColor);
        } else {
          colorScheme = ColorScheme.dark(primary: selectedColor.rgbColor, surface: selectedColor.rgbColor);
        }

        return Theme(
          data: ThemeData.from(
            colorScheme: colorScheme,
            textTheme: TextTheme(bodySmall: GoogleFonts.b612Mono(), labelLarge: GoogleFonts.b612Mono()),
          ).copyWith(cardTheme: Theme.of(context).cardTheme),
          child: Scaffold(
            backgroundColor: selectedColor.rgbColor,
            appBar: AppBar(
              title: const Text("Colors Compare"),
              actions: <Widget>[
                IconButton(
                  tooltip: "Undo",
                  icon: const Icon(Icons.undo),
                  onPressed: () => context.read<ColorsCubit>().undo(),
                ),
                // IconButton(
                //   tooltip: "Reorder",
                //   icon: Icon(Icons.list_rounded),
                //   onPressed: () => showReorderDialog(builderContext, list),
                // )
              ],
              elevation: 0,
            ),
            body: ListView.builder(
              key: const PageStorageKey("ContrastCompareKey"),
              itemCount: state.colorsCompared.length,
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              itemBuilder: (_, index) {
                final currentKey = state.colorsCompared.keys.toList()[index];

                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Material(
                    color: state.colorsCompared[currentKey]!.rgbColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    clipBehavior: Clip.antiAlias,
                    child: AnimatedSwitcher(
                      duration: currentKey == state.selectedKey
                          ? const Duration(milliseconds: 1250)
                          : const Duration(milliseconds: 750),
                      switchInCurve: currentKey == state.selectedKey
                          ? Curves.fastOutSlowIn
                          : Curves.fastLinearToSlowEaseIn,
                      transitionBuilder: (child, animation) {
                        return SizeTransition(
                          sizeFactor: animation,
                          child: FadeTransition(opacity: animation, child: child),
                        );

                        // return SizeTransition(
                        //   child: ScaleTransition(child: child, scale: animation),
                        //   sizeFactor: animation,
                        // );
                      },
                      child: (currentKey == state.selectedKey)
                          ? ExpandedPicker(
                              colorsMap: state.colorsCompared,
                              selectedKey: state.selectedKey,
                              currentKey: currentKey,
                            )
                          : CompactPicker(
                              colorsCompared: state.colorsCompared,
                              locked: state.locked,
                              selectedKey: state.selectedKey,
                              currentKey: currentKey,
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> showReorderDialog(BuildContext context, List<ColorCompareContrast> list) async {
    // final dynamic result = await showDialog<dynamic>(
    //     context: context,
    //     builder: (BuildContext ctx) {
    //       return AlertDialog(
    //         title: const Text("Drag to reorder"),
    //         contentPadding: const EdgeInsets.only(top: 16),
    //         shape: RoundedRectangleBorder(
    //           borderRadius: BorderRadius.circular(16),
    //         ),
    //         content: Card(
    //           clipBehavior: Clip.antiAlias,
    //           margin: EdgeInsets.zero,
    //           color: compositeColors(
    //             Theme.of(context).colorScheme.background,
    //             Theme.of(context).colorScheme.primary,
    //             0.20,
    //           ),
    //           child: ReorderList(list),
    //         ),
    //       );
    //     });

    // if (result != null && result is List<Color>) {
    //   BlocProvider.of<MdcSelectedBloc>(context)
    //       .add(MDCUpdateAllEvent(colors: result, ignoreLock: true));
    // }
  }
}

class const _ComparisonPart(final Color otherColor, final double contrast) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Icon checkIcon = Icon(Icons.check_circle_rounded, color: otherColor);

    final Icon removeIcon = Icon(Icons.cancel_rounded, color: otherColor);

    final TextStyle style = TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: otherColor);

    final List<Map<String, Object>> parameters = [
      {"title": "Optimal", "letters": "AAA", "contrast": 7.0, "fontSize": 14.0},
      {"title": "Small", "letters": "AA", "contrast": 4.5, "fontSize": 14.0},
      {"title": "Large", "letters": "AA Large", "contrast": 3.0, "fontSize": 18.0},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: spaceRow(48.0, <Widget>[
        for (Map<String, dynamic> param in parameters)
          Row(
            children: <Widget>[
              if (contrast > param["contrast"]) checkIcon else removeIcon,
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    param["title"],
                    style: TextStyle(
                      fontSize: param["fontSize"],
                      color: otherColor,
                      fontWeight: param["fontSize"] == 18.0 ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                  Text(param["letters"], style: style),
                ],
              ),
            ],
          ),
      ]),
    );
  }
}

class const CompactPicker({
  required final Map<ColorType, ColorCompareContrast> colorsCompared,
  required final Map<ColorType, bool> locked,
  required final ColorType selectedKey,
  required final ColorType currentKey,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      switchInCurve: Curves.easeInOut,
      transitionBuilder: (child, animation) {
        return SizeTransition(sizeFactor: animation, child: child);
      },
      child: (locked[colorsCompared[currentKey]!.name] == true)
          ? SameAs(
              selected: colorsCompared[currentKey]!.name,
              color: colorsCompared[currentKey]!.rgbColor,
              lightness: colorsCompared[currentKey]!.hsluvColor.lightness,
              children: <Widget>[
                _ComparisonPart(colorsCompared[selectedKey]!.rgbColor, colorsCompared[currentKey]!.contrast),
                const SizedBox(height: 16),
              ],
            )
          : Container(
              padding: const EdgeInsets.only(top: 12, bottom: 16),
              color: colorsCompared[currentKey]!.rgbColor,
              child: Column(
                children: <Widget>[
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        color: colorsCompared[selectedKey]!.rgbColor,
                        fontWeight: FontWeight.w200,
                        fontSize: 18,
                      ),
                      children: [
                        TextSpan(text: "${selectedKey.name} x "),
                        TextSpan(
                          text: currentKey.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _TopSection(
                    rgbColor: colorsCompared[currentKey]!.rgbColor,
                    hsluvColor: colorsCompared[currentKey]!.hsluvColor,
                    colorFromSelected: colorsCompared[selectedKey]!.rgbColor,
                    contrast: colorsCompared[currentKey]!.contrast,
                    isSelected: currentKey == selectedKey,
                    currentKey: currentKey,
                  ),
                  SingleRowContrastColorPicker(
                    colorsRange: colorsCompared[currentKey]!.colorsRange,
                    currentKey: currentKey,
                  ),
                  const SizedBox(height: 16),
                  _ComparisonPart(colorsCompared[selectedKey]!.rgbColor, colorsCompared[currentKey]!.contrast),
                ],
              ),
            ),
    );
  }
}

class const ExpandedPicker({
  required final Map<ColorType, ColorCompareContrast> colorsMap,
  required final ColorType selectedKey,
  required final ColorType currentKey,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              currentKey.name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 16),
            _TopSection(
              rgbColor: colorsMap[currentKey]!.rgbColor,
              hsluvColor: colorsMap[currentKey]!.hsluvColor,
              colorFromSelected: colorsMap[selectedKey]!.rgbColor,
              contrast: colorsMap[selectedKey]!.contrast,
              isSelected: selectedKey == currentKey,
              currentKey: currentKey,
            ),
          ],
        ),
        const SizedBox(height: 8),
        MultiRowColorPicker(
          selected: selectedKey,
          moreColors: false,
          colorsTuple: RgbHSLuvTuple(colorsMap[selectedKey]!.rgbColor, colorsMap[selectedKey]!.hsluvColor),
        ),
      ],
    );
  }
}

class const _TopSection({
  required final Color rgbColor,
  required final HSLuvColor hsluvColor,
  required final Color colorFromSelected,
  required final double contrast,
  required final bool isSelected,
  required final ColorType currentKey,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: spaceRow(16, <Widget>[
        if (!isSelected) _ContrastWithLetters(contrast: contrast, colorFromSelected: colorFromSelected),
        _TopSectionButtons(
          rgbColor: rgbColor,
          hsluvColor: hsluvColor,
          colorFromSelected: colorFromSelected,
          currentType: currentKey,
          isSelected: isSelected,
        ),
      ]),
    );
  }
}

class const _ContrastWithLetters({required final Color colorFromSelected, required final double contrast})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: colorFromSelected);

    return Column(
      children: <Widget>[
        RichText(
          text: TextSpan(
            style: style,
            children: [
              TextSpan(
                text: contrast.toStringAsPrecision(3),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              TextSpan(text: ":1", style: style.copyWith(fontSize: 14)),
            ],
          ),
        ),
        Text(getContrastLetters(contrast), style: style.copyWith(fontSize: 12)),
      ],
    );
  }
}

class const _TopSectionButtons({
  required final Color rgbColor,
  required final HSLuvColor hsluvColor,
  required final Color colorFromSelected,
  required final bool isSelected,
  required final ColorType currentType,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final contrastColor = isSelected ? Theme.of(context).colorScheme.onSurface : contrastingHSLuvColor(hsluvColor);

    final outlinedButtonSideColor = isSelected ? Theme.of(context).colorScheme.onSurface : colorFromSelected;

    return Row(
      children: spaceRow(16, <Widget>[
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: contrastColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(defaultRadius)),
            side: BorderSide(color: outlinedButtonSideColor),
          ),
          icon: const Icon(Icons.search_rounded, size: 16),
          label: Text(rgbColor.toHexStr()),
          onPressed: () {
            showSlidersDialog(context, rgbColor, currentType);
          },
          onLongPress: () {
            copyToClipboard(context, rgbColor.toHexStr());
          },
        ),
        SizedBox(
          width: 36,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: contrastColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(defaultRadius)),
              side: BorderSide(color: outlinedButtonSideColor),
              padding: EdgeInsets.zero,
            ),
            child: Icon(Icons.shuffle_rounded, size: 16, color: contrastColor),
            onPressed: () {
              context.read<ColorsCubit>().updateColor(rgbColor: getShuffleColor(), selected: currentType);
            },
          ),
        ),
        if (!isSelected)
          SizedBox(
            width: 36,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: contrastColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(defaultRadius)),
                padding: EdgeInsets.zero,
                side: BorderSide(color: outlinedButtonSideColor),
                elevation: 0,
              ),
              child: const Icon(Icons.compare_arrows_rounded, size: 16),
              onPressed: () {
                context.read<MultipleContrastCompareCubit>().updateSelectedKey(currentType);
              },
            ),
          ),
      ]),
    );
  }
}
