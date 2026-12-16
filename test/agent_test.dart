import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:color_press_core/tools.dart';
import 'package:color_press_core/engine.dart';
import 'package:color_press/main.dart';
import 'package:color_press/studio/palette.dart';
import 'package:color_press/studio/artwork.dart';

void main() {
  test('Material paper and ink agree with Flutter for every style', () {
    for (final style in styles) {
      for (final mode in Brightness.values) {
        final scheme = ColorScheme.fromSeed(
          seedColor: const Color(0xffe8a317),
          brightness: mode,
          dynamicSchemeVariant: DynamicSchemeVariant.values.byName(style),
        );
        final recipe = resolve({'seed': 'E8A317', 'variant': style, 'brightness': mode.name});
        expect(
          recipe.colors,
          [scheme.primary, scheme.secondary, scheme.surface, scheme.onSurface].map((c) => c.toARGB32()),
        );
      }
    }
  });
  testWidgets('preview is undoable and does not immediately save', (tester) async {
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), preview: palette(editions.last), onSave: changes.add));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(tester.widget<Artwork>(find.byType(Artwork)).palette, palette(editions.last));
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(changes.single, palette(editions.first));
  });
  test('palette links, generated JSON and exports round-trip in order', () {
    final result = Operation.generate.run({'seed': 'E8A317'});
    final recipe = importRecipe(jsonEncode(result));
    expect(importRecipe(result['url'] as String).toJson(), recipe.toJson());
    for (final format in formats) {
      expect(Operation.export.run({...recipe.toJson(), 'format': format})['content'], isNotEmpty);
    }
  });
  test('pair checks use actual swatches and reject malformed inputs', () {
    final data = {
      'colors': ['FFFFFF', '000000', 'FFFFFF', 'fefefe'],
    };
    final pairs = Operation.audit.run(data)['pairs'] as List<Json>;
    expect(pairs, hasLength(6));
    expect(pairs.first['ratio'], closeTo(21, 1e-9));
    expect(pairs[1]['normalTextAA'], false);
    for (final input in <Json>[
      {},
      {
        'colors': ['xyz'],
      },
      {'seed': '000000', 'invalid': 1},
      {...data, 'seed': '000000'},
    ]) {
      expect(() => resolve(input), throwsFormatException);
    }
  });
}
