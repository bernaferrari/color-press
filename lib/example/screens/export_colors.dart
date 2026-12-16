import 'package:color_press_core/engine.dart' show platformFormats;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/colors_cubit.dart';
import '../../studio/palette.dart';
import '../../studio/picker.dart';

Map<String, String> exportFormats(Palette colors) => platformFormats(valuesOf(colors));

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
