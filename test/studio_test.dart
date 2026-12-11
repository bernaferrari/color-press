import 'package:colorstudio/example/screens/export_colors.dart';
import 'package:colorstudio/main.dart';
import 'package:colorstudio/studio/artwork.dart';
import 'package:colorstudio/studio/palette.dart';
import 'package:colorstudio/studio/picker.dart';
import 'package:colorstudio/util/calculate_contrast.dart';
import 'package:colorstudio/util/shuffle_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('platform exports distinguish the secondary color from the primary', () {
    final formats = exportFormats(palette(editions.first));
    final xml = formats['Android · colors.xml']!;
    expect(xml, contains('name="colorPrimary">#304BEB'));
    expect(xml, contains('name="colorSecondary">#FF5935'));
    expect(formats['Swift'], contains('colorSecondary = UIColor(red: 255/255.0'));
    expect(formats['Objective-C'], contains('colorSecondary = [UIColor colorWithRed:255/255.0'));
  });
  test('hex input accepts shorthand and rejects invalid strings', () {
    expect(parseHex(' #abc '), const Color(0xffaabbcc));
    expect(parseHex('FF00AB'), const Color(0xffff00ab));
    expect(parseHex('0000'), isNull);
    expect(parseHex('xyz'), isNull);
  });
  test('contrast targets use unrounded ratios of exported colors', () {
    expect(calculateContrast(Colors.white, Colors.black), closeTo(21, 1e-8));
    expect(rating(4.4999), 'AA large');
    expect(rating(4.5), 'AA');
    expect(rating(7), 'AAA');
    expect(fitContrast(Colors.blue, const Color(0xff777777), 7), isNull);
    for (final edition in editions) {
      for (final bg in edition.map(Color.new)) {
        final result = fitContrast(Color(edition.first), bg, 4.5)!;
        expect(calculateContrast(parseHex(hex(result))!, bg), greaterThanOrEqualTo(4.5));
      }
    }
  });
  for (final width in [320, 390, 800, 1360]) {
    testWidgets('preview and palette fit $width pixels', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width.toDouble(), 850);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(BoxedApp(palette(editions.first)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Poster'));
      await tester.pumpAndSettle();
      expect(tester.widget<Artwork>(find.byType(Artwork)).scene, Scene.poster);
      await tester.tap(find.text('Secondary').first);
      await tester.pumpAndSettle();
      expect(tester.widget<Picker>(find.byType(Picker)).color, Color(editions.first[1]));
    });
  }
  testWidgets('drag commits once, undo restores it and hex editing updates the preview', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 920);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), onSave: changes.add));
    await tester.pumpAndSettle();
    await tester.timedDrag(
      find.bySemanticsLabel('Saturation and brightness'),
      const Offset(-70, 32),
      const Duration(milliseconds: 250),
    );
    await tester.pumpAndSettle();
    expect(changes, hasLength(1));
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(valuesOf(changes.last), editions.first);
    await tester.enterText(find.byType(TextField).first, '#ace');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(changes.last[roles.first], const Color(0xffaaccee));
    expect(tester.widget<Artwork>(find.byType(Artwork)).palette, changes.last);
  });

  test('light and dark shuffles keep text readable on paper', () {
    for (var i = 0; i < 50; i++) {
      final colors = getRandomPreference(i % 3);
      expect(calculateContrast(colors[roles[2]]!, colors[roles[3]]!), greaterThanOrEqualTo(4.5));
    }
  });
  testWidgets('apply a contrast correction and simulate vision without editing the export', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), onSave: changes.add));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Secondary').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Use #').first);
    await tester.pumpAndSettle();
    expect(calculateContrast(changes.single[roles.first]!, changes.single[roles[1]]!), greaterThanOrEqualTo(3));
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Protanopia'));
    await tester.pumpAndSettle();
    expect(changes, hasLength(1));
    expect(tester.widget<Artwork>(find.byType(Artwork)).palette, isNot(changes.single));
  });
}
