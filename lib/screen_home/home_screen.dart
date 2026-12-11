import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/blocs.dart';
import '../util/widget_space.dart';
import 'color_blindness/card.dart';
import 'contrast_ratio/card.dart';
import 'scheme/card.dart';

class const HomeScreen({
  required final VoidCallback toMultiColor,
  required final VoidCallback toSingleColor,
  required final VoidCallback toSettings,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ColorsCubit, ColorsState>(
      builder: (_, state) {
        if (state.rgbColors.isEmpty) {
          return const SizedBox.shrink();
        }

        final bool isiPad = MediaQuery.of(context).size.width > 600;

        return Scaffold(
          body: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: spaceColumn(16, [
                      Row(
                        children: <Widget>[
                          if (isiPad) const SizedBox(width: 24) else const SizedBox(width: 16),
                          // if (!isiPad) ...[
                          //   Expanded(
                          //     child: RaisedButton.icon(
                          //       label: Text("Modify"),
                          //       icon: Icon(Icons.tune_rounded, size: 16),
                          //       textColor:
                          //           Theme.of(context).colorScheme.onSurface,
                          //       color: Theme.of(context).colorScheme.surface,
                          //       onPressed: () {
                          //         Navigator.pushNamed(context, "/colordetails");
                          //       },
                          //       shape: RoundedRectangleBorder(
                          //         borderRadius: BorderRadius.circular(16),
                          //         side: BorderSide(
                          //           color: Theme.of(context)
                          //               .colorScheme
                          //               .onSurface
                          //               .withOpacity(0.3),
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          //   const SizedBox(width: 16),
                          // ],
                          // Expanded(
                          //   child: RaisedButton.icon(
                          //     label: Text("Preview"),
                          //     icon: Icon(Icons.dashboard_rounded, size: 16),
                          //     textColor: colorScheme.onSurface,
                          //     color: colorScheme.surface,
                          //     onPressed: () {
                          //       Navigator.pushNamed(context, "/componentspreview");
                          //     },
                          //     shape: RoundedRectangleBorder(
                          //       borderRadius: BorderRadius.circular(16),
                          //       side: BorderSide(
                          //         color: colorScheme.onSurface.withOpacity(0.30),
                          //       ),
                          //     ),
                          //   ),
                          // ),
                          if (isiPad) const SizedBox(width: 8) else const SizedBox(width: 16),
                        ],
                      ),
                      // PageHeader(
                      //   title: "Color Studio",
                      //   subtitle: "",
                      //   iconData: Icons.home_rounded,
                      //   isFeather: true,
                      // ),
                      // NewScreen(
                      //   rgbColors: state.rgbColors,
                      //   rgbColorsWithBlindness: state.rgbColorsWithBlindness,
                      //   hsluvColors: state.hsluvColors,
                      //   locked: state.locked,
                      // ),
                      ColorSchemeCard(
                        rgbColors: state.rgbColors,
                        rgbColorsWithBlindness: state.rgbColorsWithBlindness,
                        hsluvColors: state.hsluvColors,
                        locked: state.locked,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: spaceRow(16.0, [
                          MiddleButton("Compare", Icons.compare_arrows_rounded, toMultiColor),
                          MiddleButton("Single", Icons.tune_rounded, toSingleColor),
                          MiddleButton("Settings", Icons.settings_rounded, toSettings),
                        ]),
                      ),
                      ContrastRatioCard(state.rgbColorsWithBlindness),
                      // ColorBlindnessCardSimplified(
                      //   state.rgbColors,
                      //   state.locked,
                      // ),
                      ColorBlindnessCard(state.rgbColors, state.locked),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class const MiddleButton(final String title, final IconData iconData, final VoidCallback toPage, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: toPage,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.90),
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: Theme.of(context).colorScheme.primary, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium!
                  .copyWith(color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.90)),
            ),
          ],
        ),
      ),
    );
  }
}
