import 'package:material_ui/material_ui.dart';

class const SectionCard({super.key, final Widget? child, final Color? color}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.30), width: 1),
      ),
      color: color,
      child: child,
    );
  }
}
