import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../blocs/blocs.dart';
import '../../shared_widgets/outlined_icon_button.dart';
import '../../util/constants.dart';
import '../screens/single_color_blindness.dart';
import 'util/color_blind_from_index.dart';

class const ColorBlindnessBar({final VoidCallback? onPressed, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ColorsCubit, ColorsState>(
      builder: (_, state) {
        final ColorWithBlind? blindPrimary = getColorBlindFromIndex(
          state.rgbColors[ColorType.Primary]!,
          state.blindnessSelected,
        );

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: SizedBox(
              height: 56,
              child: Row(
                children: <Widget>[
                  const SizedBox(width: 8),
                  OutlinedIconButton(
                    onPressed: onPressed,
                    child: Transform.rotate(angle: 0.5 * math.pi, child: const Icon(Icons.tune_rounded, size: 16)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          blindPrimary?.name ?? "Color Blindness",
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.openSans(
                            textStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          blindPrimary?.affects ?? "None selected",
                          style: GoogleFonts.openSans(textStyle: Theme.of(context).textTheme.bodySmall),
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  Text("${state.blindnessSelected}/8", style: GoogleFonts.b612Mono()),
                  const SizedBox(width: 8),
                  Material(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.20)),
                    ),
                    color: state.rgbColorsWithBlindness[ColorType.Background],
                    clipBehavior: Clip.antiAlias,
                    child: Row(
                      children: <Widget>[
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: const RoundedRectangleBorder(),
                            ),
                            child: const Icon(Icons.chevron_left_rounded),
                            onPressed: () {
                              context.read<ColorBlindnessCubit>().decrement();
                            },
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 48,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.20),
                        ),
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: const RoundedRectangleBorder(),
                            ),
                            child: const Icon(Icons.chevron_right_rounded),
                            onPressed: () {
                              context.read<ColorBlindnessCubit>().increment();
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
