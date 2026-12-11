import 'package:material_ui/material_ui.dart';

import '../util/constants.dart';
import 'palette.dart';
import 'picker.dart';

Palette materialPalette(Color seed, DynamicSchemeVariant style, Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness, dynamicSchemeVariant: style);
  // The artwork uses Background as paper and Surface as ink.
  return {
    ColorType.Primary: scheme.primary,
    ColorType.Secondary: scheme.secondary,
    ColorType.Background: scheme.surface,
    ColorType.Surface: scheme.onSurface,
  };
}

const _styles = {
  'Tonal spot': DynamicSchemeVariant.tonalSpot,
  'Vibrant': DynamicSchemeVariant.vibrant,
  'Expressive': DynamicSchemeVariant.expressive,
  'Fidelity': DynamicSchemeVariant.fidelity,
  'Neutral': DynamicSchemeVariant.neutral,
  'Monochrome': DynamicSchemeVariant.monochrome,
};
const _names = ['Cobalt', 'After hours', 'Guava', 'Botanical', 'Poolside', 'Lilac'];

class const Templates(
  final Color seed,
  final ColorType role,
  final ValueChanged<Palette?> preview,
  final Palette Function() generate, {
  super.key,
}) extends StatefulWidget {
  @override
  State<Templates> createState() => _TemplatesState();
}

class _TemplatesState() extends State<Templates> {
  bool material = true;
  Brightness brightness = Brightness.light;
  String? selected;
  Palette? choice;
  late final curated = {for (final (i, colors) in editions.indexed) _names[i]: palette(colors)};
  late final generated = {
    for (final mode in Brightness.values)
      mode: {for (final style in _styles.entries) style.key: materialPalette(widget.seed, style.value, mode)},
  };
  Map<String, Palette> get options => material ? generated[brightness]! : curated;

  void choose(String? name, Palette? colors) {
    setState(() {
      selected = name;
      choice = colors;
    });
    widget.preview(colors);
  }

  Widget option(String name, Palette colors) {
    final active = selected == name;
    return Semantics(
      selected: active,
      child: InkWell(
        onTap: () => choose(name, colors),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          decoration: BoxDecoration(
            color: active ? const Color(0xffecece9) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    for (final role in roles)
                      Expanded(
                        child: ColoredBox(color: colors[role]!, child: const SizedBox.expand()),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        name,
                        style: TextStyle(fontWeight: active ? FontWeight.w800 : FontWeight.w600, fontSize: 12),
                      ),
                    ),
                  ),
                  if (active) const Icon(Icons.check_rounded, size: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xfffdfcf9),
      elevation: 12,
      shadowColor: Colors.black38,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: line),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: true, label: Text('Material 3')),
                      ButtonSegment(value: false, label: Text('Curated')),
                    ],
                    selected: {material},
                    onSelectionChanged: (set) {
                      material = set.first;
                      choose(null, null);
                    },
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: const Color(0xff242427),
                      selectedForegroundColor: Colors.white,
                      side: const BorderSide(color: line),
                      padding: EdgeInsets.zero,
                      textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const CloseButton(),
              ],
            ),
            SizedBox(
              height: 48,
              child: Row(
                children: [
                  if (material) ...[
                    Icon(Icons.circle, color: widget.seed, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'From ${widget.role.name} · #${hex(widget.seed)}',
                          style: const TextStyle(fontSize: 12, color: muted),
                        ),
                      ),
                    ),
                    for (final b in [Brightness.light, Brightness.dark])
                      IconButton(
                        tooltip: b == Brightness.light ? 'Light theme' : 'Dark theme',
                        isSelected: brightness == b,
                        style: IconButton.styleFrom(backgroundColor: brightness == b ? const Color(0xffeae9e4) : null),
                        onPressed: () {
                          brightness = b;
                          choose(selected, options[selected]);
                        },
                        icon: Icon(
                          b == Brightness.light ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                          size: 18,
                        ),
                      ),
                  ] else
                    const Expanded(
                      child: Text('Studio collection', style: TextStyle(color: muted, fontSize: 13)),
                    ),
                ],
              ),
            ),
            for (var i = 0; i < options.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  spacing: 10,
                  children: [
                    for (final item in options.entries.skip(i).take(2)) Expanded(child: option(item.key, item.value)),
                  ],
                ),
              ),
            const Divider(color: line, height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: TextButton(
                    onPressed: () => choose(null, widget.generate()),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [Icon(Icons.shuffle_rounded, size: 17), Text('Shuffle')],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10)),
                    onPressed: choice == null ? null : () => Navigator.pop(context, choice),
                    child: const FittedBox(fit: BoxFit.scaleDown, child: Text('Apply palette')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<Palette?> browseTemplates(BuildContext anchor, Templates panel) {
  final box = anchor.findRenderObject()! as RenderBox;
  final origin = box.localToGlobal(Offset(0, box.size.height));
  return showGeneralDialog<Palette>(
    context: anchor,
    barrierDismissible: true,
    barrierLabel: 'Dismiss templates',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 130),
    pageBuilder: (context, _, _) => SafeArea(
      child: LayoutBuilder(
        builder: (context, size) {
          final narrow = size.maxWidth < 800;
          return Stack(
            children: [
              Positioned(
                left: narrow ? 8 : (origin.dx + box.size.width - 370).clamp(12.0, size.maxWidth - 382),
                right: narrow ? 8 : null,
                width: narrow ? null : 370,
                top: narrow ? null : origin.dy + 4,
                bottom: narrow ? 8 : null,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: narrow
                        ? size.maxHeight * .62
                        : (size.maxHeight - origin.dy - 16).clamp(100.0, size.maxHeight),
                  ),
                  child: panel,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}
