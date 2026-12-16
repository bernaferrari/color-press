import 'package:material_color_utilities/material_color_utilities.dart';

import 'tools.dart';

const slug = 'color-press';
const minColors = 4, maxColors = 4, sizeLabel = 'four';
const comparison = 'six Material styles';
const styles = ['tonalSpot', 'vibrant', 'expressive', 'fidelity', 'neutral', 'monochrome'];
const formats = ['hex', 'css', 'flutter', 'android', 'styles', 'swift', 'objc'];
const generation = {
  'variant': {'type': 'string', 'enum': styles},
  'brightness': {
    'type': 'string',
    'enum': ['light', 'dark'],
  },
};
const names = ['Primary', 'Secondary', 'Background', 'Surface'];
List<int> materialColors(int seed, String variant, bool dark) {
  final hct = Hct.fromInt(seed);
  final DynamicScheme s = switch (variant) {
    'tonalSpot' => SchemeTonalSpot(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'vibrant' => SchemeVibrant(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'expressive' => SchemeExpressive(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'fidelity' => SchemeFidelity(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'neutral' => SchemeNeutral(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'monochrome' => SchemeMonochrome(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'rainbow' => SchemeRainbow(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'fruitSalad' => SchemeFruitSalad(sourceColorHct: hct, isDark: dark, contrastLevel: 0),
    'content' => SchemeContent(sourceColorHct: hct, isDark: dark, contrastLevel: 0),

    _ => throw FormatException('Unknown variant $variant'),
  };
  return [s.primary, s.secondary, s.surface, s.onSurface];
}

List<int> generate(int seed, Json data) {
  final variant = data['variant'] ?? 'tonalSpot', mode = data['brightness'] ?? 'light';
  if (!styles.contains(variant) || !['light', 'dark'].contains(mode)) {
    throw const FormatException('Invalid variant or brightness');
  }
  return materialColors(seed, variant as String, mode == 'dark');
}

Json details(Recipe recipe) => {
  'roles': {for (final (i, n) in names.indexed) n: hexColor(recipe.colors[i])},
};
List<Json> comparePalettes(Recipe recipe, Json data) => [
  for (final style in styles)
    {
      'variant': style,
      ...describe(
        Recipe(
          materialColors(
            data.containsKey('seed') ? parseHexColor(data['seed']) : recipe.colors.first,
            style,
            data['brightness'] == 'dark',
          ),
        ),
      ),
    },
];

String hex(int color) => hexColor(color).substring(1);

Map<String, String> platformFormats(List<int> colors) {
  final tokens = {
    for (final (i, role) in names.indexed) role: colors[i],
    for (final (i, role) in names.indexed) 'On$role': luminance(colors[i]) > .179 ? 0xff000000 : 0xffffffff,
  };
  String lines(String Function(String name, int color) format) =>
      tokens.entries.map((e) => format(e.key, e.value)).join('\n');
  int channel(int c, int shift) => (c >> shift) & 255;
  return {
    'Android · colors.xml':
        '<resources>\n${lines((n, c) => '  <color name="color$n">#${hex(c)}</color>')}\n</resources>',
    'Android · styles.xml': lines(
      (n, c) => '<item name="${n == 'Background' ? 'android:colorBackground' : 'color$n'}">@color/color$n</item>',
    ),
    'Swift': lines(
      (n, c) =>
          'let color$n = UIColor(red: ${channel(c, 16)}/255.0, green: ${channel(c, 8)}/255.0, blue: ${channel(c, 0)}/255.0, alpha: 1)',
    ),
    'Objective-C': lines(
      (n, c) =>
          'UIColor *color$n = [UIColor colorWithRed:${channel(c, 16)}/255.0 green:${channel(c, 8)}/255.0 blue:${channel(c, 0)}/255.0 alpha:1];',
    ),
  };
}

String exportPalette(Recipe recipe, String format) {
  final colors = recipe.colors;
  return switch (format) {
    'hex' => colors.map(hexColor).join(', '),
    'css' =>
      ':root {\n${[for (final (i, n) in names.indexed) '  --${n.toLowerCase()}: ${hexColor(colors[i])};'].join('\n')}\n}',
    'flutter' => [
      for (final (i, n) in names.indexed) 'const ${n.toLowerCase()} = Color(0xFF${hex(colors[i])});',
    ].join('\n'),
    'android' => platformFormats(colors)['Android · colors.xml']!,
    'styles' => platformFormats(colors)['Android · styles.xml']!,
    'swift' => platformFormats(colors)['Swift']!,
    'objc' => platformFormats(colors)['Objective-C']!,
    _ => throw FormatException('Unknown format $format'),
  };
}
