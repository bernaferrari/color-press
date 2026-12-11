import 'package:material_ui/material_ui.dart';

import '../example/widgets/update_color_dialog.dart';
import '../util/color_util.dart';
import '../util/constants.dart';
import '../util/selected.dart';

class const ColorSearchButton({required final Color color, final ColorType? selected, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final Color onSurface = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);

    return SizedBox(
      height: 36,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.search_rounded, size: 16),
        style: OutlinedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          side: BorderSide(color: onSurface),
          foregroundColor: onSurface,
          // highlightedBorderColor: onSurface,
        ),

        label: Text(color.toHexStr()),
        // textColor: onSurface,
        onPressed: () {
          showSlidersDialog(context, color, selected);
        },
        onLongPress: () {
          copyToClipboard(context, color.toHexStr());
        },
      ),
    );
  }
}
