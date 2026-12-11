import 'package:material_ui/material_ui.dart';

class const OutlinedIconButton({
  final Widget? child,
  final Color? borderColor,
  final VoidCallback? onPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          shape: const CircleBorder(),
          side: BorderSide(color: borderColor ?? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
          padding: EdgeInsets.zero,
        ),
        onPressed: onPressed,
        child: child!,
      ),
    );
  }
}
