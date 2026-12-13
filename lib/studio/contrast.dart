import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../util/calculate_contrast.dart';
import '../util/constants.dart';
import 'palette.dart';
import 'picker.dart';
import 'picker_color.dart';

class const ContrastRows(
  final Palette colors,
  final ColorType selected,
  final ValueChanged<PickerColor> apply, {
  required final PickerColor point,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final role in roles)
        if (role != selected) _row(context, role),
    ],
  );
  Widget _row(BuildContext context, ColorType role) {
    final fg = colors[selected]!, bg = colors[role]!;
    final ratio = calculateContrast(fg, bg);
    final tone = _ratingColor(ratio);
    return InkWell(
      onTap: () async {
        final choice = await showDialog<PickerColor>(
          context: context,
          builder: (_) => _ContrastDialog(selected, role, point, bg),
        );
        if (choice != null && context.mounted) apply(choice);
      },
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(color: Colors.black12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Aa',
                style: TextStyle(color: fg, fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(role.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              ),
            ),
            Text('${ratio.toStringAsFixed(2)}:1', style: mono),
            const SizedBox(width: 12),
            Container(
              width: 76,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: tone.withValues(alpha: .09), borderRadius: BorderRadius.circular(20)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    Icon(ratio >= 3 ? Icons.check_rounded : Icons.remove_rounded, size: 14, color: tone),
                    Text(
                      rating(ratio),
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: tone),
                    ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: muted, size: 18),
          ],
        ),
      ),
    );
  }
}

class const _ContrastDialog(final ColorType selected, final ColorType role, final PickerColor initial, final Color bg)
    extends StatefulWidget {
  @override
  State<_ContrastDialog> createState() => _ContrastDialogState();
}

Color _ratingColor(double ratio) => switch (ratio) {
  >= 4.5 => const Color(0xff126244),
  >= 3 => const Color(0xff855315),
  _ => const Color(0xffa03027),
};

class _ContrastDialogState() extends State<_ContrastDialog> {
  PickerColor get original => widget.initial;
  late PickerColor point = original;
  late final maxRatio = math.max(
    calculateContrast(Colors.white, widget.bg),
    calculateContrast(Colors.black, widget.bg),
  );

  @override
  Widget build(BuildContext context) {
    final color = point.rgb;
    final ratio = calculateContrast(color, widget.bg);
    final changed = point.hue != original.hue || point.fraction != original.fraction || point.level != original.level;
    return Dialog(
      backgroundColor: const Color(0xfffdfcf9),
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SizedBox(
        width: 396,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.selected.name} on ${widget.role.name}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -.4),
                    ),
                  ),
                  const CloseButton(),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 80,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: widget.bg,
                        border: Border.all(color: Colors.black12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Aa',
                        style: TextStyle(color: color, fontSize: 42, fontWeight: FontWeight.w800, letterSpacing: -2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${ratio.toStringAsFixed(2)}:1',
                            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -1),
                          ),
                        ),
                        Text(
                          ratio < 3 ? 'Low contrast' : 'Passes ${rating(ratio)}',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _ratingColor(ratio)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                spacing: 6,
                children: [
                  for (final (label, target) in [('AA large', 3.0), ('AA', 4.5), ('AAA', 7.0)])
                    Expanded(child: targetButton(label, target, ratio)),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(height: 1, color: line),
              const SizedBox(height: 14),
              Text(
                '${point.space.label} · Taller bars mean higher contrast',
                style: const TextStyle(fontSize: 12, color: muted),
              ),
              const SizedBox(height: 12),
              for (final channel in PickerChannel.values) strip(channel),
              const SizedBox(height: 6),
              Row(
                children: [
                  TextButton(
                    onPressed: point == original ? null : () => setState(() => point = original),
                    child: const Text('Reset'),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xff212124),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: changed ? () => Navigator.pop(context, point) : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: Colors.white54),
                              ),
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text('Apply #${hex(color)}', style: mono.copyWith(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget targetButton(String label, double target, double ratio) {
    final passed = ratio >= target;
    final unavailable = target > maxRatio;
    void adjust() {
      final fix = fitContrast(point.rgb, widget.bg, target, space: point.space);
      if (fix != null) setState(() => point = point.withRgb(fix));
    }

    final ink = passed
        ? const Color(0xff126244)
        : unavailable
        ? muted
        : const Color(0xff212124);
    final number = target == 4.5 ? '4.5' : target.toStringAsFixed(0);
    return Tooltip(
      message: passed
          ? 'Already passes'
          : unavailable
          ? 'Unavailable on this background'
          : 'Adjust to meet $label',
      child: Material(
        color: passed
            ? const Color(0xffe6f2eb)
            : unavailable
            ? Colors.transparent
            : const Color(0xffefeeea),
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: unavailable || passed ? null : adjust,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 3),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 3,
                  children: [
                    Icon(
                      passed
                          ? Icons.check_rounded
                          : unavailable
                          ? Icons.block_rounded
                          : Icons.auto_fix_high_rounded,
                      size: 13,
                      color: ink,
                    ),
                    Text('$number:1', style: mono.copyWith(fontSize: 11, color: ink)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget strip(PickerChannel channel) {
    final t = channel.read(point);
    final label = channel.label(point.space);
    return Column(
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const Spacer(),
            Text(channel.format(point, t), style: mono.copyWith(fontSize: 12)),
          ],
        ),
        Semantics(
          label: label,
          child: CustomPaint(
            painter: _Bars(point, widget.bg, channel),
            child: SizedBox(
              height: 48,
              child: SliderTheme(
                data: SliderTheme.of(context)
                    .copyWith(trackHeight: 0, thumbShape: SliderComponentShape.noThumb, overlayColor: Colors.black12),
                child: Slider(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  value: t,
                  semanticFormatterCallback: (x) => channel.format(point, x),
                  onChanged: (x) => setState(() => point = channel.write(point, x)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Bars(final PickerColor point, final Color background, final PickerChannel channel) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - 20;
    final count = (width / 8).round();
    final ink = Paint();
    final center = size.height / 2;
    final x = 10 + width * channel.read(point);
    for (var i = 0; i <= count; i++) {
      final t = i / count;
      final sample = channel.write(point, t).rgb;
      final ratio = calculateContrast(sample, background);
      final height = 10 + 26 * math.log(ratio) / math.log(21);
      final rect = Rect.fromCenter(center: Offset(10 + width * t, center), width: width / count - 2, height: height);
      final bar = RRect.fromRectAndRadius(rect, const Radius.circular(4));
      canvas.drawRRect(bar, ink..color = sample);
      if (sample.computeLuminance() > .75) {
        canvas.drawRRect(
          bar,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = Colors.black12,
        );
      }
    }
    final knob = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, center), width: 16, height: 40),
      const Radius.circular(8),
    );
    canvas.drawRRect(knob.inflate(2), ink..color = Colors.white);
    canvas.drawRRect(knob, ink..color = const Color(0xff202024));
    canvas.drawRRect(knob.deflate(2), ink..color = Colors.white);
    canvas.drawRRect(knob.deflate(4), ink..color = point.rgb);
  }

  @override
  bool shouldRepaint(_Bars old) => old.point != point || old.background != background || old.channel != channel;
}
