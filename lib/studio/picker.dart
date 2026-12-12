import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'palette.dart';
import 'picker_color.dart';

const mono = TextStyle(fontFamily: 'Mono', fontSize: 13, fontWeight: FontWeight.w500);
const muted = Color(0xff69696e);
const line = Color(0xffdfdfdf);

class const Picker(
  final Color color,
  final ValueChanged<Color?> preview,
  final ValueChanged<Color> commit, {
  required final PickerSpace space,
  super.key,
}) extends StatefulWidget {
  @override
  State<Picker> createState() => _PickerState();
}

class _PickerState() extends State<Picker> {
  late PickerColor point = PickerColor.fromColor(widget.space, widget.color);
  PickerColor? start;
  _Channel? focused;

  @override
  void didUpdateWidget(Picker old) {
    super.didUpdateWidget(old);
    if (old.space != widget.space || widget.color.toARGB32() != point.rgb.toARGB32()) {
      point = PickerColor.fromColor(widget.space, widget.color);
    }
  }

  void change(PickerColor next, {bool finish = false}) {
    setState(() => point = next);
    final color = next.rgb;
    if (finish) {
      start = null;
      widget.commit(color);
    } else {
      widget.preview(color);
    }
  }

  Widget control(_Channel channel) {
    final dial = channel == _Channel.hue;
    final amount = channel.read(point);
    final step = dial ? 1 / 360 : 0.01;
    double adjusted(int direction) {
      final raw = amount + direction * step;
      return dial ? raw % 1 : raw.clamp(0.0, 1.0);
    }

    void nudge(int direction) => change(channel.write(point, adjusted(direction)), finish: true);

    return LayoutBuilder(
      builder: (context, box) {
        void move(Offset position, {bool finish = false}) {
          final delta = position - box.biggest.center(Offset.zero);
          if (dial && delta.distance < box.maxWidth * .12) return;
          final t = dial
              ? (delta.direction / (2 * math.pi) + .25) % 1
              : ((position.dx - 6) / (box.maxWidth - 12)).clamp(0.0, 1.0);
          change(channel.write(point, t), finish: finish);
        }

        return Semantics(
          label: channel.label(widget.space),
          value: channel.format(point, amount),
          increasedValue: channel.format(point, adjusted(1)),
          decreasedValue: channel.format(point, adjusted(-1)),
          slider: true,
          onIncrease: () => nudge(1),
          onDecrease: () => nudge(-1),
          child: CallbackShortcuts(
            bindings: {
              for (final key in [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowUp])
                SingleActivator(key): () => nudge(1),
              for (final key in [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowDown])
                SingleActivator(key): () => nudge(-1),
            },
            child: Focus(
              onFocusChange: (yes) => setState(() => focused = yes ? channel : null),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(dial ? 100 : 10),
                  border: focused == channel ? Border.all() : null,
                ),
                child: MouseRegion(
                  cursor: SystemMouseCursors.precise,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (event) => move(event.localPosition, finish: true),
                    onPanStart: (event) {
                      start = point;
                      move(event.localPosition);
                    },
                    onPanUpdate: (event) => move(event.localPosition),
                    onPanEnd: (_) => change(point, finish: true),
                    onPanCancel: () {
                      if (start == null) return;
                      setState(() {
                        point = start!;
                        start = null;
                      });
                      widget.preview(null);
                    },
                    child: dial
                        ? CustomPaint(
                            painter: _Dial(point),
                            child: Center(
                              child: ExcludeSemantics(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      channel.format(point, amount),
                                      style: TextStyle(
                                        color: inkOn(widget.color),
                                        fontSize: box.maxWidth * .143,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -1,
                                      ),
                                    ),
                                    Text(
                                      'HUE',
                                      style: mono.copyWith(
                                        color: inkOn(widget.color),
                                        fontSize: box.maxWidth * .06,
                                        letterSpacing: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : Column(
                            children: [
                              ExcludeSemantics(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Tooltip(
                                          message: channel == _Channel.level
                                              ? 'Taller bars mean more chroma fits in sRGB at this hue.'
                                              : 'From gray to the most colorful sRGB shade at this hue and ${widget.space.levelLabel.toLowerCase()}.',
                                          child: Text(
                                            channel.label(widget.space),
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      channel.format(point, amount),
                                      style: mono.copyWith(fontSize: 12, color: muted),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Expanded(
                                child: SizedBox.expand(child: CustomPaint(painter: _Wave(channel, point))),
                              ),
                            ],
                          ),
                  ),
                ),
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
        LayoutBuilder(
          builder: (context, box) {
            final diameter = math.min(
              box.maxWidth * .47,
              (MediaQuery.sizeOf(context).height * .24).clamp(150.0, 212.0),
            );
            return SizedBox(
              height: diameter,
              child: Row(
                children: [
                  SizedBox.square(dimension: diameter, child: control(_Channel.hue)),
                  SizedBox(width: box.maxWidth * .06),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        spacing: 16,
                        children: [
                          Expanded(child: control(_Channel.strength)),
                          Expanded(child: control(_Channel.level)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 14),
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

enum _Channel() {
  hue,
  strength,
  level;

  String label(PickerSpace space) => switch (this) {
    hue => 'Hue',
    strength => space.strengthLabel,
    level => space.levelLabel,
  };
  double read(PickerColor color) => switch (this) {
    hue => color.hue / 360,
    strength => color.fraction,
    level => color.level / 100,
  };
  PickerColor write(PickerColor color, double t) => switch (this) {
    hue => color.withHue(t * 360),
    strength => color.withFraction(t),
    level => color.withLevel(t * 100),
  };
  String format(PickerColor color, double t) => switch (this) {
    hue => '${(360 * t).round() % 360}°',
    strength => color.formatStrength(t),
    level => '${(100 * t).toStringAsFixed(1)}${color.space == PickerSpace.hct ? '' : '%'}',
  };
}

class _Dial(final PickerColor color) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    canvas.translate(center.dx, center.dy);
    final stroke = Paint()..strokeCap = StrokeCap.round;
    final count = color.space.ring.length;
    canvas.save();
    for (var i = 0; i < count; i++) {
      stroke
        ..color = color.space.ring[i]
        ..strokeWidth = r * .045;
      canvas.drawLine(Offset(0, -r * .70), Offset(0, -r * (i % 7 == 0 ? 1 : .96)), stroke);
      canvas.rotate(2 * math.pi / count);
    }
    canvas.restore();
    canvas.drawCircle(Offset.zero, r * .61, Paint()..color = color.rgb);
    canvas.drawCircle(
      Offset.zero,
      r * .61,
      Paint()
        ..color = Colors.black12
        ..style = PaintingStyle.stroke,
    );
    canvas.rotate(color.hue * math.pi / 180);
    final marker = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, -r * .831), width: r * .158, height: r * .41),
      Radius.circular(r * .08),
    );
    canvas.drawShadow(Path()..addRRect(marker), Colors.black54, 3, true);
    canvas.drawRRect(marker, Paint()..color = color.space.ringColor(color.hue));
    canvas.drawRRect(
      marker,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Colors.white,
    );
    canvas.drawRRect(
      marker.inflate(1.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.black45,
    );
  }

  @override
  bool shouldRepaint(_Dial old) => color != old.color;
}

class _Wave(final _Channel channel, final PickerColor color) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final value = channel.read(color);
    final width = size.width - 12;
    final count = (width / 7).round();
    final half = size.height / 2;
    final samples = [for (var i = 0; i <= count; i++) channel.write(color, i / count)];
    final peak = channel == _Channel.level ? samples.map((p) => p.maxChroma).reduce(math.max) : 1.0;
    for (final (i, sample) in samples.indexed) {
      final t = i / count;
      // The level envelope is the gamut boundary at this hue. The upper
      // control runs from neutral to the current slice of that envelope.
      final ratio = channel == _Channel.level ? sample.maxChroma / peak : t;
      final height = (.16 + .73 * ratio) * size.height;
      final bar = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(6 + width * t, half), width: width / count - 1.6, height: height),
        const Radius.circular(5),
      );
      final shade = sample.rgb;
      canvas.drawRRect(bar, Paint()..color = shade);
      if (shade.computeLuminance() > .7) {
        canvas.drawRRect(
          bar,
          Paint()
            ..color = Colors.black12
            ..style = PaintingStyle.stroke,
        );
      }
    }
    final needle = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(6 + width * value, half), width: 12, height: size.height - 2),
      const Radius.circular(8),
    );
    canvas.drawShadow(Path()..addRRect(needle), Colors.black45, 2, true);
    canvas.drawRRect(needle, Paint()..color = color.rgb);
    canvas.drawRRect(
      needle,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
    canvas.drawRRect(
      needle.inflate(1.25),
      Paint()
        ..color = Colors.black54
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Wave old) => color != old.color || channel != old.channel;
}
