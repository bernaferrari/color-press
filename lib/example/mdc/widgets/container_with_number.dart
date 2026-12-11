import 'package:material_ui/material_ui.dart';

class const ContainerWithNumber(final String letter, final Color backgroundColor, final Color indexColor, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: indexColor,
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3)),
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Center(
        child: Text(
          letter,
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
            fontWeight: FontWeight.w500,
            color: backgroundColor,
            fontSize: (letter.length < 3) ? 24 : 20,
            // auto-scale if index has 3 digits.
          ),
        ),
      ),
    );
  }
}
