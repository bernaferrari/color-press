import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/color_blindness_cubit.dart';
import '../../util/constants.dart';
import '../title_bar.dart';
import 'list_simplified.dart';

class const ColorBlindnessCardSimplified(
  final Map<ColorType, Color> rgbColors,
  final Map<ColorType, bool> locked, {
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TitleBar(
            title: "Color Blindness",
            children: <Widget>[
              IconButton(
                tooltip: "Previous",
                icon: Icon(Icons.chevron_left, color: Theme.of(context).colorScheme.primary),
                onPressed: () {
                  context.read<ColorBlindnessCubit>().decrement();
                },
              ),
              IconButton(
                tooltip: "Next",
                icon: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.primary),
                onPressed: () {
                  context.read<ColorBlindnessCubit>().increment();
                },
              ),
            ],
          ),
          Container(
            height: 1,
            margin: const EdgeInsets.only(top: 1),
            width: double.infinity,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.20),
          ),
          ColorBlindnessListSimplified(contrastedList: rgbColors, locked: locked),
        ],
      ),
    );
  }
}
