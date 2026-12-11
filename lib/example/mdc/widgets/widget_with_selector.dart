import 'package:material_ui/material_ui.dart';

class const WidgetWithSelector({required final Widget child, required final Widget? selector, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (selector == null) {
      return wrapInCard(child: child);
    }

    return Column(
      children: <Widget>[
        Expanded(child: wrapInCard(child: child)),
        selector!,
      ],
    );
  }
}

Widget wrapInCard({required Widget child}) {
  return ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 850),
    child: Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}
