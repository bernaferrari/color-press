import 'package:material_ui/material_ui.dart';

class const TitleBar({required final String title, required final List<Widget> children, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge!.copyWith(color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
        ...children,
      ],
    );
  }
}
