import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:infinite_listview/infinite_listview.dart';

import '../../example/color_with_inter.dart';
import '../../example/hsinter.dart';
import '../../util/constants.dart';
import 'picker_item.dart';

class const ExpandableColorBar({
  super.key,
  required final HSInterType kind,
  required final String title,
  required final int expanded,
  required final int sectionIndex,
  required final int listSize,
  required final List<ColorWithInter> colorsList,
  required final Function onTitlePressed,
  required final Function(Color) onColorPressed,
  final bool isInfinite = false,
}) extends StatelessWidget {
  Widget colorCompare(int index) {
    return ColorCompareWidgetDetails(
      kind: kind,
      color: colorsList[index],
      compactText: expanded == sectionIndex,
      category: title,
      onPressed: () => onColorPressed(colorsList[index].color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          child: _ExpandableTitle(
            title: title,
            index: sectionIndex,
            expanded: expanded,
            onTitlePressed: onTitlePressed as void Function()?,
          ),
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse}, scrollbars: false),
            child: Card(
              child: isInfinite
                  ? InfiniteListView.builder(
                      key: PageStorageKey<String>("$kind $sectionIndex"),
                      itemBuilder: (_, absoluteIndex) {
                        return colorCompare(absoluteIndex % listSize);
                      },
                    )
                  : MediaQuery.removePadding(
                      // this is necessary on iOS, else there will be a bottom padding.
                      removeBottom: true,
                      context: context,
                      child: ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        itemCount: listSize,
                        key: PageStorageKey<String>("$kind $sectionIndex"),
                        itemBuilder: (_, index) {
                          return colorCompare(index);
                        },
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Title that expands horizontally.
/// For example, "H" => "Hue", "S" => "Saturation" and so on...
class const _ExpandableTitle({
  final String? title,
  final int? expanded,
  final int? index,
  final VoidCallback? onTitlePressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(defaultRadius)),
      ),
      onPressed: onTitlePressed,
      child: Text(
        expanded == index ? title! : title![0],
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}
