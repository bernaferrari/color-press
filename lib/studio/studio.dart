import 'package:color_press_core/engine.dart' show exportPalette;

import '../palette_link.dart';

import 'package:hive/hive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../blocs/blocs.dart';
import '../util/constants.dart';
import '../util/shuffle_color.dart';
import 'contrast.dart';
import 'palette.dart';
import 'picker.dart';
import 'picker_color.dart';
import 'stage.dart';
import 'templates.dart';

const heading = TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -.65);

class const Studio({super.key}) extends StatefulWidget {
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState() extends State<Studio> {
  ColorType selected = roles.first;
  late PickerSpace space = _loadSpace();

  PickerSpace _loadSpace() {
    final saved = Hive.isBoxOpen('settings') ? Hive.box<dynamic>('settings').get('pickerSpace') : null;
    return PickerSpace.values.firstWhere((mode) => mode.name == saved, orElse: () => PickerSpace.hct);
  }

  Widget spaceMenu() => PopupMenuButton<PickerSpace>(
    tooltip: 'Color space',
    color: const Color(0xfffdfcf9),
    surfaceTintColor: Colors.transparent,
    shadowColor: Colors.black38,
    elevation: 10,
    offset: const Offset(-48, 0),
    initialValue: space,
    position: PopupMenuPosition.under,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: line),
    ),
    onSelected: (mode) {
      setState(() => space = mode);
      if (Hive.isBoxOpen('settings')) Hive.box<dynamic>('settings').put('pickerSpace', mode.name);
    },
    itemBuilder: (_) => [
      for (final mode in PickerSpace.values)
        PopupMenuItem(
          value: mode,
          height: 66,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(mode.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(mode.description, style: const TextStyle(fontSize: 12, color: muted)),
                  ],
                ),
              ),
              if (mode == space) const Icon(Icons.check_rounded, size: 18),
            ],
          ),
        ),
    ],
    child: SizedBox(
      height: 44,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: const Color(0xffeeede9), borderRadius: BorderRadius.circular(16)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              Text(space.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
            ],
          ),
        ),
      ),
    ),
  );
  PickerColor? draft;
  final selections = <ColorType, PickerColor>{};

  PickerColor selectionFor(Color color) {
    final saved = draft ?? selections[selected];
    if (saved != null && saved.space == space && saved.rgb.toARGB32() == color.toARGB32()) return saved;
    return PickerColor.fromColor(space, color);
  }

  Palette? templatePreview;
  ColorsCubit get cubit => context.read<ColorsCubit>();
  Palette get colors => draft == null ? cubit.state.rgbColors : cubit.previewColor(selected, draft!.rgb);
  void commit(PickerColor point) {
    final color = point.rgb;
    setState(() {
      selections[selected] = point;
      draft = null;
    });
    if (color != cubit.state.rgbColors[selected]) cubit.updateColor(selected: selected, rgbColor: color);
  }

  Palette generate() => getRandomPreference(
    Hive.isBoxOpen('settings') ? Hive.box<dynamic>('settings').get('shuffle', defaultValue: 2) : 2,
  );
  void shuffle() => cubit.updateAllColors(colors: generate());
  Future<void> templates(BuildContext anchor) async {
    final result = await browseTemplates(
      anchor,
      Templates(colors[selected]!, selected, (value) {
        if (mounted) setState(() => templatePreview = value);
      }, generate),
    );
    if (!mounted) return;
    setState(() => templatePreview = null);
    if (result != null) cubit.updateAllColors(ignoreLock: true, colors: result);
  }

  void copy(String data, String what) async {
    await Clipboard.setData(ClipboardData(text: data));
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(duration: const Duration(seconds: 1), content: Text('$what copied')));
    }
  }

  void export() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            const Text('Export palette', style: heading),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  for (final color in colors.values)
                    Expanded(
                      child: Container(
                        height: 72,
                        color: color,
                        alignment: Alignment.center,
                        child: Text('#${hex(color)}', style: mono.copyWith(color: inkOn(color), fontSize: 11)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final (title, data) in [
              ('Copy link', Recipe(valuesOf(colors)).url.toString()),
              ('HEX values', exportPalette(Recipe(valuesOf(colors)), 'hex')),
              ('CSS variables', exportPalette(Recipe(valuesOf(colors)), 'css')),
              ('Flutter colors', exportPalette(Recipe(valuesOf(colors)), 'flutter')),
            ])
              ListTile(
                title: Text(title),
                trailing: const Icon(Icons.copy_rounded, size: 18),
                onTap: () {
                  Navigator.pop(ctx);
                  copy(data, title);
                },
              ),
            ListTile(
              title: const Text('Import palette'),
              trailing: const Icon(Icons.file_open_outlined),
              onTap: () async {
                Navigator.pop(ctx);
                final recipe = await askForPalette(context);
                if (recipe != null && mounted) {
                  setState(() {
                    draft = null;
                    selections.clear();
                  });
                  cubit.updateAllColors(ignoreLock: true, colors: palette(recipe.colors));
                }
              },
            ),
            ListTile(
              title: const Text('More formats'),
              subtitle: const Text('Android, Swift, Objective-C'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, '/colorExport');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget header(bool compact) => SizedBox(
    height: compact ? 62 : 76,
    child: Row(
      children: [
        SizedBox(
          width: 34,
          height: 34,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (final (i, color) in [
                const Color(0xff304beb),
                const Color(0xffff5935),
                const Color(0xffffbf32),
              ].indexed)
                Transform.translate(
                  offset: Offset((i - 1) * 8, 0),
                  child: Transform.rotate(
                    angle: .32,
                    child: Container(
                      width: 10,
                      height: 27,
                      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text('Color Press', style: heading.copyWith(fontSize: compact ? 18 : 23, letterSpacing: -1)),
          ),
        ),
        IconButton(tooltip: 'Undo', onPressed: cubit.canUndo ? cubit.undo : null, icon: const Icon(Icons.undo_rounded)),
        IconButton(tooltip: 'Redo', onPressed: cubit.canRedo ? cubit.redo : null, icon: const Icon(Icons.redo_rounded)),
        if (!compact) ...[
          const SizedBox(width: 14),
          FilledButton.icon(
            onPressed: export,
            icon: const Icon(Icons.ios_share_rounded, size: 17),
            label: const Text('Export'),
          ),
        ] else
          IconButton(tooltip: 'Export', onPressed: export, icon: const Icon(Icons.ios_share_rounded)),
        PopupMenuButton<String>(
          tooltip: 'More tools',
          onSelected: (path) {
            if (path == 'github') {
              launchUrl(Uri.parse('https://github.com/bernaferrari/color-press'), mode: LaunchMode.externalApplication);
              return;
            }
            if (path == '/singleColor') cubit.updateSelected(selected);
            Navigator.pushNamed(context, path);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: '/singleColor', child: Text('Color library & templates')),
            PopupMenuItem(value: '/multiColor', child: Text('Advanced comparison')),
            PopupMenuItem(value: '/settings', child: Text('Settings & about')),
            PopupMenuItem(value: 'github', child: Text('View on GitHub ↗')),
          ],
        ),
      ],
    ),
  );
  Widget swatch(ColorType role) {
    final color = (templatePreview ?? colors)[role]!;
    final active = role == selected;
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() {
            selected = role;
            draft = null;
          }),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  border: Border.all(color: active ? const Color(0xff242427) : Colors.transparent, width: 2),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Container(
                  height: MediaQuery.sizeOf(context).height < 800 ? 56 : 72,
                  decoration: BoxDecoration(
                    color: color,
                    border: Border.all(color: Colors.black12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: active ? Icon(Icons.check_rounded, size: 22, color: inkOn(color)) : null,
                ),
              ),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(role.name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 3),
              FittedBox(
                child: Text('#${hex(color)}', style: mono.copyWith(fontSize: 11, color: muted)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget editor() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('Palette', style: heading),
            ),
          ),
          Builder(
            builder: (anchor) => TextButton.icon(
              onPressed: () => templates(anchor),
              icon: const Icon(Icons.palette_outlined, size: 18),
              label: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [Text('Templates'), SizedBox(width: 4), Icon(Icons.keyboard_arrow_down_rounded, size: 16)],
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(spacing: 4, children: [for (final role in roles) swatch(role)]),
      const SizedBox(height: 18),
      const Divider(height: 1, color: line),
      const SizedBox(height: 9),
      Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(selected.name, style: heading),
            ),
          ),
          spaceMenu(),
          if (selected != ColorType.Primary)
            IconButton(
              tooltip: cubit.state.locked[selected] == true
                  ? 'Unlink color'
                  : switch (selected) {
                      ColorType.Background => 'Tint dark background with primary',
                      ColorType.Secondary => 'Follow primary hue + 90°',
                      _ => 'Follow background + 5 lightness',
                    },
              icon: Icon(cubit.state.locked[selected] == true ? Icons.link : Icons.link_off),
              onPressed: () =>
                  cubit.updateLock(selectedLock: selected, shouldLock: cubit.state.locked[selected] != true),
            ),
          IconButton(
            tooltip: 'Copy hex',
            onPressed: () => copy('#${hex(colors[selected]!)}', 'Color'),
            icon: const Icon(Icons.copy_rounded, size: 17),
          ),
          PopupMenuButton<ColorType>(
            tooltip: 'Swap colors',
            icon: const Icon(Icons.swap_horiz_rounded),
            onSelected: (other) => cubit.updateAllColors(
              ignoreLock: true,
              colors: {...colors, selected: colors[other]!, other: colors[selected]!},
            ),
            itemBuilder: (_) => [
              for (final other in roles)
                if (other != selected) PopupMenuItem(value: other, child: Text('Swap with ${other.name}')),
            ],
          ),
        ],
      ),
      const SizedBox(height: 6),
      Picker(selectionFor(colors[selected]!), (c) => setState(() => draft = c), commit, key: ValueKey(selected)),
      const SizedBox(height: 20),
      const Divider(height: 1, color: line),
      const SizedBox(height: 16),
      Row(
        children: [
          const Text('Contrast', style: heading),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '${selected.name} as text',
                style: const TextStyle(fontSize: 13, color: muted, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ContrastRows(
        templatePreview ?? colors,
        selected,
        commit,
        point: selectionFor((templatePreview ?? colors)[selected]!),
      ),
      const SizedBox(height: 14),
    ],
  );
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 800;
    return BlocBuilder<ColorsCubit, ColorsState>(
      builder: (context, state) {
        final stage = Stage(templatePreview ?? colors);
        return CallbackShortcuts(
          bindings: {
            for (final meta in [true, false]) ...{
              SingleActivator(LogicalKeyboardKey.keyZ, meta: meta, control: !meta): cubit.undo,
              SingleActivator(LogicalKeyboardKey.keyZ, meta: meta, control: !meta, shift: true): cubit.redo,
            },
            const SingleActivator(LogicalKeyboardKey.space): shuffle,
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1760),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 26),
                      child: Column(
                        children: [
                          header(compact),
                          Expanded(
                            child: compact
                                ? ListView(
                                    children: [
                                      SizedBox(height: (width * .84).clamp(266, 410), child: stage),
                                      const SizedBox(height: 12),
                                      editor(),
                                    ],
                                  )
                                : Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(
                                        width: (width * .32).clamp(355, 450),
                                        child: SingleChildScrollView(
                                          padding: const EdgeInsets.symmetric(horizontal: 6),
                                          child: editor(),
                                        ),
                                      ),
                                      const SizedBox(width: 26),
                                      Expanded(
                                        child: Padding(padding: const EdgeInsets.only(bottom: 22), child: stage),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
