import 'package:material_ui/material_ui.dart';

import '../util/calculate_contrast.dart';
import '../util/constants.dart';
import 'palette.dart';
import 'picker.dart';
import 'picker_color.dart';

class const ContrastRows(
  final Palette colors,
  final ColorType selected,
  final ValueChanged<Color> apply, {
  required final PickerSpace space,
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
    final tone = switch (ratio) {
      >= 4.5 => const Color(0xff126244),
      >= 3 => const Color(0xff855315),
      _ => const Color(0xffa03027),
    };
    return InkWell(
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          title: Text(
            '${selected.name} on ${role.name}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
          ),
          content: SizedBox(
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
                  child: Text(
                    'Aa  ${ratio.toStringAsFixed(2)}:1',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: fg),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Adjust ${selected.name.toLowerCase()} ${space.levelLabel.toLowerCase()} in ${space.label} to meet a WCAG contrast target.',
                ),
                for (final (name, target) in [('AA large', 3.0), ('AA', 4.5), ('AAA', 7.0)])
                  _target(context, name, target, fg, bg, ratio),
              ],
            ),
          ),
          scrollable: true,
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
        ),
      ),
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

  Widget _target(BuildContext context, String name, double target, Color fg, Color bg, double ratio) {
    final suggestion = fitContrast(fg, bg, target, space: space);
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('$name  $target:1', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
          if (ratio >= target)
            const Text('Pass')
          else if (suggestion == null)
            const Text('Unavailable')
          else
            TextButton.icon(
              onPressed: () {
                Navigator.pop(context);
                apply(suggestion);
              },
              icon: Icon(Icons.circle, color: suggestion),
              label: Text('Use #${hex(suggestion)}', style: mono),
            ),
        ],
      ),
    );
  }
}
