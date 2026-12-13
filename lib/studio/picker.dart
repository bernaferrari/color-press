import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'palette.dart';
import 'picker_color.dart';

const mono = TextStyle(fontFamily: 'Mono', fontSize: 13, fontWeight: FontWeight.w500);
const muted = Color(0xff69696e);
const line = Color(0xffdfdfdf);

class const Picker(
  final PickerColor selection,
  final ValueChanged<PickerColor?> preview,
  final ValueChanged<PickerColor> commit, {
  super.key,
}) extends StatefulWidget {
  Color get color => selection.rgb;
  PickerSpace get space => selection.space;

  @override
  State<Picker> createState() => _PickerState();
}

class _PickerState() extends State<Picker> {
  late PickerColor point = widget.selection;
  static const _formatKey = 'picker.showRgb';
  late bool showRgb = PageStorage.maybeOf(context)?.readState(context, identifier: _formatKey) == true;
  PickerColor? start;
  PickerChannel? focused;
  PickerChannel? dragging;
  _InkGrid? _screen;
  Offset? dragOrigin;
  bool? verticalDrag;

  void cancelDrag() {
    if (start == null) return;
    setState(() {
      point = start!;
      start = null;
      dragging = null;
    });
    widget.preview(null);
  }

  Widget field() => LayoutBuilder(
    builder: (context, box) {
      final cached = _screen;
      if (cached == null || cached.space != point.space || cached.hue != point.hue || cached.size != box.biggest) {
        _screen = _InkGrid(point.space, point.hue, box.biggest);
      }
      final screen = _screen!;
      void move(Offset position, {bool finish = false}) {
        final area = screen.area;
        final level = 100 * (1 - (position.dy - area.top) / area.height);
        final fraction = ((position.dx - area.left) / area.width).clamp(0.0, 1.0);
        change(point.withLevel(level).withFraction(fraction), finish: finish);
      }

      return MouseRegion(
        cursor: SystemMouseCursors.precise,
        child: GestureDetector(
          key: const ValueKey('color-field'),
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapUp: (event) => move(event.localPosition, finish: true),
          onPanStart: (event) {
            start = point;
            dragging = null;
            move(event.localPosition);
          },
          onPanUpdate: (event) => move(event.localPosition),
          onPanEnd: (_) => change(point, finish: true),
          onPanCancel: cancelDrag,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: start != null && dragging == null ? 1.0 : 0.0),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            builder: (_, press, _) => CustomPaint(painter: _Field(screen, point, press), size: box.biggest),
          ),
        ),
      );
    },
  );

  @override
  void didUpdateWidget(Picker old) {
    super.didUpdateWidget(old);
    point = widget.selection;
  }

  void change(PickerColor next, {bool finish = false}) {
    setState(() => point = next);
    if (finish) {
      dragging = null;
      start = null;
      widget.commit(next);
    } else {
      widget.preview(next);
    }
  }

  Widget control(PickerChannel channel) {
    final dial = channel == PickerChannel.hue;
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
          if (!dial && !finish && dragOrigin != null && start != null) {
            final shift = position - dragOrigin!;
            if (shift == Offset.zero) return;
            verticalDrag ??= channel == PickerChannel.level && shift.dy.abs() > shift.dx.abs();
            final motion = verticalDrag! ? -shift.dy : shift.dx;
            final t = (channel.read(start!) + motion / 160).clamp(0.0, 1.0);
            change(channel.write(point, t));
            return;
          }
          final t = dial
              ? (delta.direction / (2 * math.pi) + .25) % 1
              : ((position.dx - _inset) / (box.maxWidth - 2 * _inset)).clamp(0.0, 1.0);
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
                  cursor: dial ? SystemMouseCursors.precise : SystemMouseCursors.resizeLeftRight,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (event) => move(event.localPosition, finish: true),
                    onPanStart: (event) {
                      verticalDrag = null;
                      dragOrigin = event.localPosition;
                      dragging = channel;
                      start = point;
                      move(event.localPosition);
                    },
                    onPanUpdate: (event) => move(event.localPosition),
                    onPanEnd: (_) => change(point, finish: true),
                    onPanCancel: cancelDrag,
                    child: dial
                        ? TweenAnimationBuilder<double>(
                            tween: Tween(end: dragging == channel ? 1.0 : 0.0),
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 130),
                            curve: Curves.easeOutCubic,
                            builder: (_, press, child) => CustomPaint(painter: _Dial(point, press), child: child),
                            child: Center(
                              child: ExcludeSemantics(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _HueReadout(point.hue, box.maxWidth * .143, inkOn(widget.color)),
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
                        : ExcludeSemantics(
                            child: Tooltip(
                              message: 'Drag to fine-tune ${channel.label(widget.space).toLowerCase()}',
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 2),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  spacing: 4,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          channel == PickerChannel.level
                                              ? Icons.swap_vert_rounded
                                              : Icons.swap_horiz_rounded,
                                          color: muted,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 3),
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              channel.label(widget.space),
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          channel.format(point, amount),
                                          style: mono.copyWith(fontSize: 12, color: muted),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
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
                  SizedBox.square(dimension: diameter, child: control(PickerChannel.hue)),
                  SizedBox(width: box.maxWidth * .06),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: field()),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 44,
                          child: Row(
                            children: [
                              Expanded(child: control(PickerChannel.strength)),
                              Container(width: 1, height: 24, color: line),
                              Expanded(child: control(PickerChannel.level)),
                            ],
                          ),
                        ),
                      ],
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
            PopupMenuButton<bool>(
              tooltip: 'Input format',
              initialValue: showRgb,
              position: PopupMenuPosition.under,
              onSelected: (value) {
                PageStorage.maybeOf(context)?.writeState(context, value, identifier: _formatKey);
                setState(() => showRgb = value);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: false, child: Text('Hex')),
                PopupMenuItem(value: true, child: Text('RGB')),
              ],
              child: SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Text(showRgb ? 'RGB' : 'Hex', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const Icon(Icons.expand_more_rounded, size: 17),
                  ],
                ),
              ),
            ),
            if (!showRgb) ...[
              Expanded(
                child: _Value('#', hex(widget.color), (v) {
                  final color = parseHex(v);
                  if (color == null) return false;
                  widget.commit(point.withRgb(color));
                  return true;
                }),
              ),
            ] else
              for (final (i, name) in ['R', 'G', 'B'].indexed)
                Expanded(
                  flex: 10,
                  child: _Value(name, '${argb >> (16 - i * 8) & 255}', (v) {
                    final channel = int.tryParse(v);
                    if (channel == null || channel < 0 || channel > 255) return false;
                    final shift = 16 - i * 8;
                    widget.commit(point.withRgb(Color((argb & ~(255 << shift)) | (channel << shift))));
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
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

enum PickerChannel() {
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
    hue => '${_degrees(360 * t)}°',
    strength => '${(100 * t).round()}%',
    level => '${(100 * t).toStringAsFixed(1)}${color.space == PickerSpace.hct ? '' : '%'}',
  };
}

int _degrees(double hue) => hue.round() % 360;

class const _HueReadout(final double hue, final double size, final Color ink) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: ink, fontSize: size, fontWeight: FontWeight.w800, letterSpacing: -1);
    // Only the digits determine the width. The unit hangs outside their right edge.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Text('${_degrees(hue)}', style: style),
        Positioned(
          top: size * .05,
          right: 0,
          child: FractionalTranslation(
            translation: const Offset(1.12, 0),
            child: Text('°', style: style.copyWith(fontSize: size * .72, letterSpacing: 0)),
          ),
        ),
      ],
    );
  }
}

void _paintSample(Canvas canvas, Path path, Color color) {
  canvas.drawPath(path, Paint()..color = color);
  if (color.computeLuminance() > .7) {
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black12
        ..style = PaintingStyle.stroke,
    );
  }
}

class _Dial(final PickerColor color, final double press) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    canvas.translate(center.dx, center.dy);
    final ring = color.space.ring;
    final angle = color.hue * math.pi / 180;
    final stroke = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * .045;
    canvas.save();
    for (final (i, shade) in ring.indexed) {
      // Shorten only the inner ends of ticks near the tip, including across 0°.
      final delta = 2 * math.pi * i / ring.length - angle;
      final proximity = math.exp(46 * (math.cos(delta) - 1));
      final inner = .70 + (.25 + press * .034) * proximity;
      final outer = i % 7 == 0 ? 1.0 : .96;
      canvas.drawLine(Offset(0, -r * inner), Offset(0, -r * math.max(inner, outer)), stroke..color = shade);
      canvas.rotate(2 * math.pi / ring.length);
    }
    canvas.restore();

    // Draw the pointer and swatch as one outline. Both shoulders meet the
    // circle tangentially so there is no seam, even on a white swatch.
    canvas.rotate(angle);
    final tip = r * (.88 + .035 * press) - 1.75;
    final radius = r * .61;
    final x = radius * math.sin(.6);
    final y = -radius * math.cos(.6);
    final swatch = Path()
      ..moveTo(-x, y)
      ..cubicTo(-x + .21 * r, y - .21 * r * math.tan(.6), -.165 * r, -tip, 0, -tip)
      ..cubicTo(.165 * r, -tip, x - .21 * r, y - .21 * r * math.tan(.6), x, y)
      ..arcToPoint(Offset(-x, y), radius: Radius.circular(radius), largeArc: true)
      ..close();
    _paintSample(canvas, swatch, color.rgb);
    canvas.drawCircle(Offset(0, -tip + .105 * r), r * .044, Paint()..color = inkOn(color.rgb));
  }

  @override
  bool shouldRepaint(_Dial old) => color != old.color || press != old.press;
}

const _inset = 11.0;

Rect _fieldBounds(Size size) => (Offset.zero & size).deflate(_inset);

// Sampling depends on hue and geometry only. Keep the same ink samples
// while the selection moves, especially when converting through HCT.
class _InkGrid(final PickerSpace space, final double hue, final Size size) {
  late final Rect area = _fieldBounds(size);
  late final int columns = math.max(1, (area.width / 10).round());
  late final int rows = math.max(1, (area.height / 10).round());

  late final List<(Offset, double, Color)> dots = _sample();

  List<(Offset, double, Color)> _sample() {
    final dx = area.width / columns;
    final dy = area.height / rows;
    final radius = math.min(dx, dy) / 2;
    final result = <(Offset, double, Color)>[];
    for (var j = 0; j <= rows; j++) {
      final row = PickerColor(space, hue, 0, 100 * (1 - j / rows));
      for (var i = 0; i <= columns; i++) {
        final fraction = i / columns;
        result.add((
          Offset(area.left + i * dx, area.top + j * dy),
          radius * (.47 + .42 * fraction),
          row.withFraction(fraction).rgb,
        ));
      }
    }
    return result;
  }
}

class _Field(final _InkGrid screen, final PickerColor color, final double press) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final area = screen.area;
    final position = Offset(area.left + area.width * color.fraction, area.bottom - area.height * color.level / 100);
    final ink = Paint();
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black12;
    final thumbRadius = 11.0 + press * 2;
    final spread = 690 + press * 160;
    for (final (center, radius, shade) in screen.dots) {
      final delta = center - position;
      final distance = delta.distance;
      // Shrink dots as they move aside so they never cross the thumb.
      final r = radius * Curves.easeOut.transform(((distance - 2) / 13).clamp(0.0, 1.0));
      if (r < .25) continue;
      final lift = thumbRadius * math.exp(-delta.distanceSquared / spread);
      final offset = center + delta * (lift / distance);
      canvas.drawCircle(offset, r, ink..color = shade);
      if (shade.computeLuminance() > .7) canvas.drawCircle(offset, r, edge);
    }
    final sample = color.rgb;
    canvas.drawCircle(position, thumbRadius, ink..color = sample);
    if (sample.computeLuminance() > .53) {
      canvas.drawCircle(position, thumbRadius - .5, edge..color = const Color(0x38000000));
    }
  }

  @override
  bool shouldRepaint(_Field old) => old.screen != screen || old.color != color || old.press != press;
}
