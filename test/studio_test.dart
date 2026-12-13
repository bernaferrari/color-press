import 'package:color_press/example/screens/export_colors.dart';
import 'package:color_press/main.dart';
import 'package:color_press/studio/artwork.dart';
import 'package:color_press/studio/contrast.dart';
import 'package:color_press/studio/palette.dart';
import 'package:color_press/studio/picker.dart';
import 'package:color_press/studio/picker_color.dart';
import 'package:color_press/studio/oklch_color.dart';
import 'package:color_press/studio/templates.dart';
import 'package:color_press/util/calculate_contrast.dart';
import 'package:color_press/util/shuffle_color.dart';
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
        for (final space in PickerSpace.values) {
          final result = fitContrast(Color(edition.first), bg, 4.5, space: space)!;
          expect(calculateContrast(parseHex(hex(result))!, bg), greaterThanOrEqualTo(4.5));
        }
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
    await tester.timedDrag(find.bySemanticsLabel('Chroma'), const Offset(-70, 32), const Duration(milliseconds: 250));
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
  testWidgets('OKLCH chroma survives black and white across the mixer and swatches', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 920);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BoxedApp(palette(editions.first)));
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Color space'));
    await tap(find.text('OKLCH'));
    final chroma = find.bySemanticsLabel('Chroma');
    await tap(chroma);
    final hue = tester.getSemantics(find.bySemanticsLabel('Hue')).value;
    for (final white in [true, false]) {
      await tap(find.text('Secondary').last);
      final lightness = tester.getRect(find.byType(Slider).last);
      await tester.dragFrom(lightness.center, Offset(white ? 250 : -250, 0));
      await tester.pumpAndSettle();
      await tap(find.text(white ? 'Apply #FFFFFF' : 'Apply #000000'));
      expect(tester.getSemantics(chroma).value, '50%');
      await tap(find.text('Secondary').first);
      await tap(find.text('Primary').first);
      expect(tester.getSemantics(chroma).value, '50%');
      expect(tester.getSemantics(find.bySemanticsLabel('Hue')).value, hue);
      await tap(find.text('Secondary').last);
      expect(tester.widget<Slider>(find.byType(Slider).at(1)).value, closeTo(.5, .001));
      await tap(find.byType(CloseButton));
      await tap(find.bySemanticsLabel('Lightness'));
      expect(tester.getSemantics(chroma).value, '50%');
    }
  });

  testWidgets('contrast strips preview edits, reset and cancel at phone width', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 800);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), onSave: changes.add));
    await tester.pumpAndSettle();
    final row = find.text('Secondary').last;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNWidgets(3));
    for (var i = 0; i < 3; i++) {
      final slider = find.byType(Slider).at(i);
      await tester.drag(slider, const Offset(-70, 0));
      await tester.pumpAndSettle();
      expect(find.text('Apply #304BEB'), findsNothing);
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(find.text('Apply #304BEB'), findsOneWidget);
    }
    await tester.tap(find.byType(Slider).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(find.byType(Slider), findsNothing);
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
    final fix = fitContrast(Color(editions.first.first), Color(editions.first[1]), 3)!;
    await tester.tap(find.text('AA large').first);
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    await tester.tap(find.text('Apply #${hex(fix)}'));
    await tester.pumpAndSettle();
    expect(calculateContrast(changes.single[roles.first]!, changes.single[roles[1]]!), greaterThanOrEqualTo(3));
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Protanopia'));
    await tester.pumpAndSettle();
    expect(changes, hasLength(1));
    expect(tester.widget<Artwork>(find.byType(Artwork)).palette, isNot(changes.single));
  });

  for (final width in [320, 1280]) {
    testWidgets('templates preview, cancel and commit as one edit at $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width.toDouble(), 880);
      addTearDown(tester.view.reset);
      final changes = <Palette>[];
      final original = palette(editions.first);
      await tester.pumpWidget(BoxedApp(original, onSave: changes.add));
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Templates'));
      await tap(find.text('Vibrant'));
      await tap(find.byTooltip('Dark theme'));
      expect(changes, isEmpty);
      final expected = materialPalette(original[roles.first]!, DynamicSchemeVariant.vibrant, Brightness.dark);
      expect(tester.widget<Artwork>(find.byType(Artwork)).palette, expected);
      if (width >= 800) expect(tester.widget<ContrastRows>(find.byType(ContrastRows)).colors, expected);
      await tap(find.byType(CloseButton));
      expect(tester.widget<Artwork>(find.byType(Artwork)).palette, original);
      await tap(find.text('Templates'));
      await tap(find.text('Curated'));
      await tap(find.text('Guava'));
      await tap(find.text('Apply palette'));
      expect(changes.single, palette(editions[2]));
      await tap(find.byTooltip('Undo'));
      expect(changes.last, original);
    });
  }

  testWidgets('a release follows scene changes and shop actions leave colors alone', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1360, 880);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), onSave: changes.add));
    await tester.pumpAndSettle();
    for (final direction in ['Previous', 'Next', 'Previous']) {
      await tester.tap(find.byTooltip('$direction design'));
      await tester.pump();
      expect(find.byType(Artwork), findsOneWidget);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Echo'), findsOneWidget);
    await tester.tap(find.text('CD'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Add to bag'));
    await tester.pumpAndSettle();
    expect(find.text('Bag (1)'), findsOneWidget);
    expect(changes, isEmpty);
  });

  testWidgets('the hue dial keeps a chosen hue while chroma is zero', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1300, 860);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(
      BoxedApp({...palette(editions.first), roles.first: const Color(0xff777777)}, onSave: changes.add),
    );
    await tester.pumpAndSettle();
    final dial = tester.getRect(find.bySemanticsLabel('Hue'));
    for (final (position, degrees) in [
      (dial.topCenter + const Offset(0, 12), '0'),
      (dial.bottomCenter - const Offset(0, 12), '180'),
      (dial.centerRight - const Offset(12, 0), '90'),
    ]) {
      await tester.tapAt(position);
      await tester.pumpAndSettle();
      final digits = tester.getRect(find.text(degrees));
      expect(digits.center.dx, closeTo(dial.center.dx, .01));
      expect(tester.getTopLeft(find.text('°')).dx, greaterThan(digits.right));
      expect(tester.getSemantics(find.bySemanticsLabel('Hue')).value, '$degrees°');
    }
    expect(changes, isEmpty);
    await tester.tap(find.bySemanticsLabel('Chroma'));
    await tester.pumpAndSettle();
    final color = PickerColor.fromColor(PickerSpace.hct, changes.single[roles.first]!);
    expect(color.hue, closeTo(90, 1));
    expect(color.fraction, closeTo(.5, .02));
  });

  testWidgets('Chroma keeps the original hue from neutral to the gamut edge', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 850);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), onSave: changes.add));
    await tester.pumpAndSettle();
    final track = tester.getRect(find.bySemanticsLabel('Chroma'));
    final start = PickerColor.fromColor(PickerSpace.hct, Color(editions.first.first));
    for (final (position, fraction) in [
      (track.centerLeft + const Offset(1, 0), 0.0),
      (track.center, .5),
      (track.centerRight - const Offset(1, 0), 1.0),
    ]) {
      await tester.tapAt(position);
      await tester.pumpAndSettle();
      expect(hex(changes.last[roles.first]!), hex(start.withFraction(fraction).rgb));
    }
  });

  testWidgets('both ends of the tone track stay reachable on a narrow screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 850);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), onSave: changes.add));
    await tester.pumpAndSettle();
    final chroma = find.bySemanticsLabel('Chroma');
    await tester.tap(chroma);
    await tester.pumpAndSettle();
    final track = tester.getRect(find.bySemanticsLabel('Tone'));
    await tester.tapAt(track.centerLeft + const Offset(1, 0));
    await tester.pumpAndSettle();
    expect(hex(changes.last[roles.first]!), '000000');
    await tester.tapAt(track.centerRight - const Offset(1, 0));
    await tester.pumpAndSettle();
    expect(hex(changes.last[roles.first]!), 'FFFFFF');
    expect(tester.getSemantics(chroma).value, '50%');
    final dial = tester.getRect(find.bySemanticsLabel('Hue'));
    await tester.tapAt(dial.centerRight - const Offset(12, 0));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(chroma).value, '50%');
    await tester.tapAt(track.center);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(chroma).value, '50%');
    expect(hex(changes.last[roles.first]!), hex(PickerColor(PickerSpace.hct, 90, 0, 50).withFraction(.5).rgb));
  });

  for (final space in PickerSpace.values) {
    testWidgets('the ${space.label} field edits both axes continuously and commits once', (tester) async {
      final previews = <Color?>[];
      final commits = <Color>[];
      final initial = Color(editions.first.first);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: Center(
              child: SizedBox(
                width: 360,
                child: Picker(
                  PickerColor.fromColor(space, initial),
                  (p) => previews.add(p?.rgb),
                  (p) => commits.add(p.rgb),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byKey(const ValueKey('color-field')));
      final gesture = await tester.startGesture(field.bottomLeft + const Offset(1, -1));
      await gesture.moveTo(field.center);
      await tester.pump();
      await gesture.moveTo(field.centerRight - const Offset(1, 0));
      await tester.pump();
      final expected = PickerColor.fromColor(space, initial).withLevel(50).withFraction(1).rgb;
      expect(hex(previews.last!), hex(expected));
      expect(commits, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(commits.map(hex), [hex(expected)]);
    });
  }

  test('OKLCH red and sRGB boundary colors round trip', () {
    final red = OklchColor.fromColor(const Color(0xffff0000));
    expect(red.lightness, closeTo(62.796, .001));
    expect(red.chroma, closeTo(.25768, .0001));
    expect(red.hue, closeTo(29.234, .001));
    for (final argb in [
      0xff000000,
      0xffffffff,
      0xffff0000,
      0xff00ff00,
      0xff0000ff,
      0xff00ffff,
      0xffffff00,
      0xffff00ff,
      ...editions.expand((e) => e),
    ]) {
      expect(OklchColor.fromColor(Color(argb)).toColor().toARGB32(), argb);
    }
  });

  for (final space in PickerSpace.values) {
    test('${space.label} preserves relative chroma across hues and levels', () {
      final base = PickerColor.fromColor(space, const Color(0xff304beb)).withFraction(.63);
      final turned = base.withHue(115);
      expect(turned.fraction, .63);
      expect(turned.level, base.level);
      expect(turned.requested, closeTo(turned.maximum * .63, 1e-9));
      for (final end in [0.0, 100.0]) {
        final endpoint = turned.withLevel(end);
        expect(endpoint.fraction, .63);
        expect(endpoint.withHue(240).withLevel(55).fraction, .63);
        expect(endpoint.withFraction(.8).withLevel(55).fraction, .8);
      }
    });

    test('${space.label} handles the gamut endpoints without losing hue', () {
      final base = PickerColor.fromColor(space, const Color(0xff304beb));
      expect(base.withLevel(0).rgb.toARGB32(), 0xff000000);
      if (space == PickerSpace.hsv) {
        expect(base.withLevel(100).rgb.toARGB32(), isNot(0xffffffff));
        expect(base.withLevel(100).withFraction(0).rgb.toARGB32(), 0xffffffff);
      } else {
        expect(base.withLevel(100).rgb.toARGB32(), 0xffffffff);
      }
      expect(base.withLevel(0).withLevel(base.level).rgb.toARGB32(), base.rgb.toARGB32());
      expect(base.withLevel(100).withHue(170).withLevel(55).hue, 170);
      for (final l in [10.0, 35.0, 75.0, 95.0]) {
        final sample = base.withLevel(l).withFraction(1);
        expect(sample.fraction, 1);
        expect(sample.maximum, greaterThan(0));
        expect(sample.rgb.toARGB32() >> 24, 255);
      }
    });
  }

  testWidgets('RGB input follows the swatch without changing the HCT picker', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 880);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    await tester.pumpWidget(BoxedApp(palette(editions.first), onSave: changes.add));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Input format'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RGB'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Secondary').first);
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(find.byType(TextField), findsNWidgets(3));
    expect(tester.widget<Picker>(find.byType(Picker)).space, PickerSpace.hct);
    await tester.enterText(find.byType(TextField).first, '128');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(hex(changes.single[roles[1]]!), '805935');
  });

  testWidgets('changing color space never edits the palette and follows swatch selection', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 880);
    addTearDown(tester.view.reset);
    final changes = <Palette>[];
    final initial = palette(editions.first);
    await tester.pumpWidget(BoxedApp(initial, onSave: changes.add));
    await tester.pumpAndSettle();
    expect(find.text('HCT'), findsOneWidget);
    for (final mode in [PickerSpace.oklch, PickerSpace.hsluv, PickerSpace.hsv, PickerSpace.hsl, PickerSpace.hct]) {
      await tester.tap(find.byTooltip('Color space'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(mode.label));
      await tester.pumpAndSettle();
      expect(find.text(mode.levelLabel), findsOneWidget);
      expect(find.text(mode.strengthLabel), findsOneWidget);
      expect(tester.widget<Artwork>(find.byType(Artwork)).palette, initial);
      await tester.tap(find.text('Secondary').first);
      await tester.pumpAndSettle();
      expect(tester.widget<Picker>(find.byType(Picker)).space, mode);
    }
    expect(changes, isEmpty);
  });
}
