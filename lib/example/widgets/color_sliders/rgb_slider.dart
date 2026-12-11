import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'single_slider.dart';

class const RGBSlider({super.key, required final Color color, required final Function(int, int, int) onChanged})
    extends StatefulWidget {
  @override
  _RGBSliderState createState() => _RGBSliderState();
}

extension on int {
  String convertToHexString() => toRadixString(16).padLeft(2, '0');
}

class _RGBSliderState() extends State<RGBSlider> {
  int valueRed = 0;
  int valueBlue = 0;
  int valueGreen = 0;

  late List<Color> colorRed;
  late List<Color> colorGreen;
  late List<Color> colorBlue;

  void updateColorLists() {
    final vg = valueGreen.convertToHexString();
    final vr = valueRed.convertToHexString();
    final vb = valueBlue.convertToHexString();

    colorRed = [Color(int.parse("0xFF00$vg$vb")), Color(int.parse("0xFFFF$vg$vb"))];
    colorGreen = [Color(int.parse("0xFF${vr}00$vb")), Color(int.parse("0xFF${vr}FF$vb"))];
    colorBlue = [Color(int.parse("0xFF$vr${vg}00")), Color(int.parse("0xFF$vr${vg}FF"))];
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    valueRed = (color.r * 255).round();
    valueGreen = (color.g * 255).round();
    valueBlue = (color.b * 255).round();

    updateColorLists();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SingleSlider(
          "Red",
          valueRed / 255,
          "$valueRed",
          colorRed,
          scale: 255,
          onChanged: (value) {
            setState(() {
              valueRed = (value * 255).round();
              updateColorLists();
              widget.onChanged(valueRed, valueGreen, valueBlue);
            });
          },
        ),
        SingleSlider(
          "Green",
          valueGreen / 255,
          "$valueGreen",
          colorGreen,
          scale: 255,
          onChanged: (value) {
            setState(() {
              valueGreen = (value * 255).round();
              updateColorLists();
              widget.onChanged(valueRed, valueGreen, valueBlue);
            });
          },
        ),
        SingleSlider(
          "Blue",
          valueBlue / 255,
          "$valueBlue",
          colorBlue,
          scale: 255,
          onChanged: (value) {
            setState(() {
              valueBlue = (value * 255).round();
              updateColorLists();
              widget.onChanged(valueRed, valueGreen, valueBlue);
            });
          },
        ),
      ],
    );
  }
}
