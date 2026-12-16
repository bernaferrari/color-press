import 'package:color_press_core/tools.dart';
import 'package:material_ui/material_ui.dart';
export 'package:color_press_core/tools.dart' show Recipe, importRecipe;

Future<Recipe?> askForPalette(BuildContext context) {
  var source = '';
  String? error;
  return showDialog<Recipe>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        scrollable: true,
        title: const Text('Import palette'),
        content: SizedBox(
          width: 430,
          child: TextField(
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(hintText: 'Paste a palette link or JSON', errorText: error, errorMaxLines: 3),
            onChanged: (text) {
              source = text;
              if (error != null) update(() => error = null);
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              try {
                final recipe = importRecipe(source);
                Navigator.pop(ctx, recipe);
              } on FormatException catch (e) {
                update(() => error = e.message);
              }
            },
            child: const Text('Open palette'),
          ),
        ],
      ),
    ),
  );
}
