import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/blocs.dart';
import '../../util/constants.dart';
import '../../util/selected.dart';

class const TextFormColored({
  final TextEditingController? controller,
  required final double radius,
  required final ValueChanged<String> onSubmitted,
  final bool autofocus = true,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.only(topLeft: Radius.circular(radius), topRight: Radius.circular(radius));

    return TextFormField(
      autofocus: autofocus,
      controller: controller,
      onFieldSubmitted: onSubmitted,
      onChanged: (str) {
        BlocProvider.of<SliderColorBloc>(context)
            .add(MoveColor(Color(int.parse("0xFF${str.padRight(6, "F")}")), false));
      },
      inputFormatters: [LengthLimitingTextInputFormatter(6)],
      decoration: InputDecoration(
        enabledBorder: UnderlineInputBorder(
          borderSide: const BorderSide(color: Colors.white38, width: 2),
          borderRadius: borderRadius,
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: const BorderSide(color: Colors.black26, width: 2),
          borderRadius: borderRadius,
        ),
        filled: true,
        fillColor: (Theme.of(context).colorScheme.primary.computeLuminance() > kLumContrast)
            ? Colors.black12
            : Colors.white24,
        prefix: const Padding(padding: EdgeInsets.only(right: 8.0), child: Icon(Icons.tag_rounded, size: 16)),
        suffixIcon: SizedBox(
          width: 48,
          height: 36,
          child: IconButton(
            onPressed: () {
              copyToClipboard(context, controller!.text);
            },
            tooltip: "Copy to clipboard",
            icon: Icon(Icons.content_copy_rounded, color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
      ),
      style: Theme.of(context).textTheme.titleLarge!.copyWith(color: Theme.of(context).colorScheme.onSurface),
    );
  }
}
