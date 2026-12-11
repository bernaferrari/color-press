import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/colors_cubit.dart';
import '../../studio/palette.dart';
import '../../studio/picker.dart';

Map<String, String> exportFormats(Palette colors) {
  final tokens = {
    for (final role in roles) role.name: colors[role]!,
    for (final role in roles) 'On${role.name}': inkOn(colors[role]!),
  };
  String lines(String Function(String name, Color color) format) =>
      tokens.entries.map((e) => format(e.key, e.value)).join('\n');
  int channel(double value) => (value * 255).round();
  return {
    'Android · colors.xml':
        '<resources>\n${lines((n, c) => '  <color name="color$n">#${hex(c)}</color>')}\n</resources>',
    'Android · styles.xml': lines(
      (n, c) => '<item name="${n == 'Background' ? 'android:colorBackground' : 'color$n'}">@color/color$n</item>',
    ),
    'Swift': lines(
      (n, c) =>
          'let color$n = UIColor(red: ${channel(c.r)}/255.0, green: ${channel(c.g)}/255.0, blue: ${channel(c.b)}/255.0, alpha: 1)',
    ),
    'Objective-C': lines(
      (n, c) =>
          'UIColor *color$n = [UIColor colorWithRed:${channel(c.r)}/255.0 green:${channel(c.g)}/255.0 blue:${channel(c.b)}/255.0 alpha:1];',
    ),
  };
}

class const ExportColorsScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.watch<ColorsCubit>().state.rgbColors;
    return Scaffold(
      appBar: AppBar(title: const Text('Platform colors')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final entry in exportFormats(colors).entries) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                    ),
                    IconButton(
                      tooltip: 'Copy ${entry.key}',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: entry.value));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..clearSnackBars()
                            ..showSnackBar(SnackBar(content: Text('${entry.key} copied')));
                        }
                      },
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: const Color(0xffefefec)),
                  child: SelectableText(entry.value, style: mono),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
