import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'palette.dart';

const mono = TextStyle(fontFamily: 'Mono', fontSize: 13, fontWeight: FontWeight.w500);
const muted = Color(0xff69696e);
const line = Color(0xffdfdfdf);

class const Picker(final Color color, final ValueChanged<Color?> preview, final ValueChanged<Color> commit, {super.key})
    extends StatefulWidget {
  @override
  State<Picker> createState() => _PickerState();
}

class _PickerState() extends State<Picker> {
  late HSVColor hsv = HSVColor.fromColor(widget.color);
  @override
  void didUpdateWidget(Picker old) {
    super.didUpdateWidget(old);
    if (widget.color.toARGB32() != hsv.toColor().toARGB32()) hsv = HSVColor.fromColor(widget.color);
  }

  void change(HSVColor value) {
    setState(() => hsv = value);
    widget.preview(Color(value.toColor().toARGB32()));
  }

  Widget plane(bool hue) {
    final radius = BorderRadius.circular(hue ? 20 : 13);
    return LayoutBuilder(
      builder: (context, box) {
        void move(Offset point) {
          final x = (point.dx / box.maxWidth).clamp(0.0, 1.0);
          final y = (point.dy / box.maxHeight).clamp(0.0, 1.0);
          change(hue ? hsv.withHue(x * 360) : hsv.withSaturation(x).withValue(1 - y));
        }

        final color = hsv.withValue(1).withSaturation(1).toColor();
        return Semantics(
          label: hue ? 'Hue' : 'Saturation and brightness',
          child: MouseRegion(
            cursor: SystemMouseCursors.precise,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                move(d.localPosition);
                widget.commit(Color(hsv.toColor().toARGB32()));
              },
              onPanStart: (d) => move(d.localPosition),
              onPanUpdate: (d) => move(d.localPosition),
              onPanEnd: (_) => widget.commit(Color(hsv.toColor().toARGB32())),
              onPanCancel: () => widget.preview(null),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    height: hue ? 16 : box.maxHeight,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        colors: hue
                            ? [for (var i = 0; i <= 6; i++) HSVColor.fromAHSV(1, i * 60, 1, 1).toColor()]
                            : [Colors.white, color],
                      ),
                    ),
                    foregroundDecoration: hue
                        ? null
                        : BoxDecoration(
                            borderRadius: radius,
                            border: Border.all(color: Colors.black12),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black],
                            ),
                          ),
                  ),
                  Positioned(
                    left: (hue ? hsv.hue / 360 : hsv.saturation) * box.maxWidth - 10,
                    top: (hue ? 0.5 : 1 - hsv.value) * box.maxHeight - 10,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hue ? color : hsv.toColor(),
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: const [BoxShadow(blurRadius: 3, spreadRadius: 1, color: Colors.black38)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final argb = widget.color.toARGB32();
    return Column(
      children: [
        SizedBox(height: (MediaQuery.sizeOf(context).height * .35 - 136).clamp(118, 205), child: plane(false)),
        SizedBox(height: 46, child: plane(true)),
        Row(
          spacing: 7,
          children: [
            Expanded(
              flex: 17,
              child: _Value('#', hex(widget.color), (v) {
                final color = parseHex(v);
                if (color == null) return false;
                widget.commit(color);
                return true;
              }),
            ),
            for (final (i, name) in ['R', 'G', 'B'].indexed)
              Expanded(
                flex: 10,
                child: _Value(name, '${argb >> (16 - i * 8) & 255}', (v) {
                  final channel = int.tryParse(v);
                  if (channel == null || channel < 0 || channel > 255) return false;
                  final shift = 16 - i * 8;
                  widget.commit(Color((argb & ~(255 << shift)) | (channel << shift)));
                  return true;
                }),
              ),
          ],
        ),
      ],
    );
  }
}

class const _Value(final String name, final String value, final bool Function(String) submit) extends StatefulWidget {
  @override
  State<_Value> createState() => _ValueState();
}

class _ValueState() extends State<_Value> {
  late final controller = TextEditingController(text: widget.value);
  final focus = FocusNode();
  @override
  void initState() {
    super.initState();
    focus.addListener(() {
      if (focus.hasFocus) {
        controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
      } else if (controller.text != widget.value) {
        if (!widget.submit(controller.text)) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(widget.name == '#' ? 'Enter 3 or 6 hex digits.' : 'Enter a number from 0 to 255.'),
              ),
            );
        }
        controller.text = widget.value;
      }
    });
  }

  @override
  void didUpdateWidget(_Value old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value || !focus.hasFocus) controller.text = widget.value;
  }

  @override
  void dispose() {
    focus.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isHex = widget.name == '#';
    return TextField(
      controller: controller,
      focusNode: focus,
      style: mono.copyWith(fontSize: MediaQuery.sizeOf(context).width < 375 ? 11 : 13),
      onSubmitted: (_) => focus.unfocus(),
      onTapOutside: (_) => focus.unfocus(),
      keyboardType: isHex ? TextInputType.text : TextInputType.number,
      inputFormatters: isHex ? [] : [FilteringTextInputFormatter.digitsOnly],
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        isDense: true,
        prefixText: '${widget.name} ',
        prefixStyle: mono.copyWith(color: muted),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 9),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
