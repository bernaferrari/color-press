import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../example/screens/single_color_blindness.dart';

class const ColorBlindnessItemSimplified({
  super.key,
  required final int value,
  required final int groupValue,
  required final String title,
  required final String subtitle,
  required final Color backgroundColor,
  required final Color primaryColor,
  required final List<ColorWithBlind> colorWithBlindList,
  required final ValueChanged<int> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: value == groupValue ? primaryColor : null,
        padding: const EdgeInsets.all(24),
      ),
      onPressed: () => onChanged(value),
      child: SizedBox(
        width: 12 + 12.0 * colorWithBlindList.length,
        child: Stack(
          children: <Widget>[
            const SizedBox(height: 24),
            for (int i = colorWithBlindList.length - 1; i >= 0; i--)
              Positioned.fill(
                left: 12.0 * i,
                right: null,
                top: 0,
                bottom: 0,
                child: Transform.rotate(
                  angle: math.pi / 4,
                  child: Container(
                    width: 24,
                    decoration: BoxDecoration(
                      color: colorWithBlindList[i].color,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        width: 1,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.20),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
