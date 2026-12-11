import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class const SliderWithSelector({
  required final List<Widget> sliders,
  required final Color color,
  required final Color thumbColor,
  required final BuildContext context,
  super.key,
}) extends StatefulWidget {
  // this is necessary to save the selected position.
  // Flutter will discard the Dialog's context when Dialog closes.
  @override
  _SliderWithSelectorState createState() => _SliderWithSelectorState();
}

class _SliderWithSelectorState() extends State<SliderWithSelector> {
  late int currentSegment =
      PageStorage.of(widget.context).readState(widget.context, identifier: const ValueKey("Selectable Sliders")) ?? 1;

  final Map<int, Widget> children = const <int, Widget>{0: Text("RGB"), 1: Text("HSLuv"), 2: Text("HSV")};

  void onValueChanged(int? newValue) {
    setState(() {
      currentSegment = newValue!;
      PageStorage.of(widget.context)
          .writeState(widget.context, currentSegment, identifier: const ValueKey("Selectable Sliders"));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        CupertinoSlidingSegmentedControl<int>(
          children: children,
          backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.20),
          thumbColor: widget.thumbColor,
          onValueChanged: onValueChanged,
          groupValue: currentSegment,
        ),
        Padding(
          // this is the right padding, so text don't get glued to the border.
          padding: const EdgeInsets.only(top: 8),
          child: widget.sliders[currentSegment],
        ),
      ],
    );
  }
}
