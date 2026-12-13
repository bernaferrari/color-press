import 'package:material_ui/material_ui.dart';

import '../example/mdc/util/color_blind_from_index.dart';
import 'palette.dart';
import 'artwork.dart';

class const Stage(final Palette colors, {super.key}) extends StatefulWidget {
  @override
  State<Stage> createState() => _StageState();
}

class _StageState() extends State<Stage> {
  Scene scene = Scene.record;
  int vision = 0;
  int release = 0;
  void advance(int direction) => setState(() => release = (release + direction) % releases.length);
  String name(int i) => getColorBlindFromIndex(widget.colors.values.first, i)?.name ?? 'Normal vision';
  @override
  Widget build(BuildContext context) {
    final displayed = widget.colors.map(
      (key, value) => MapEntry(key, getColorBlindFromIndex(value, vision)?.color ?? value),
    );
    final compact = MediaQuery.sizeOf(context).width < 800;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: const Color(0xffebecea),
        child: CustomPaint(
          painter: const _Dots(),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 18, vertical: compact ? 2 : 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: PopupMenuButton<int>(
                            tooltip: 'Simulate color vision',
                            initialValue: vision,
                            onSelected: (i) => setState(() => vision = i),
                            itemBuilder: (_) => [
                              for (var i = 0; i <= 8; i++) PopupMenuItem(value: i, child: Text(name(i))),
                            ],
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                spacing: 7,
                                children: [
                                  const Icon(Icons.visibility_outlined, size: 18),
                                  Text(
                                    vision == 0 ? 'Preview' : name(vision),
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Previous design',
                      onPressed: () => advance(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    SizedBox(
                      width: compact ? 40 : 92,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          compact
                              ? '${release + 1} / ${releases.length}'
                              : '${releases[release].title}  ·  ${release + 1}/${releases.length}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next design',
                      onPressed: () => advance(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                    if (!compact) const Spacer(),
                    IconButton(
                      tooltip: 'Full screen',
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (context) => Dialog.fullscreen(
                          backgroundColor: const Color(0xffebecea),
                          child: SafeArea(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.all(48),
                                    child: Artwork(displayed, scene, release: release),
                                  ),
                                ),
                                const Positioned(right: 12, top: 12, child: CloseButton()),
                              ],
                            ),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.open_in_full_rounded, size: 18),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 22 : 44, vertical: compact ? 8 : 26),
                  child: SizedBox.expand(
                    child: AnimatedSwitcher(
                      key: ValueKey(release),
                      duration: const Duration(milliseconds: 220),
                      child: SizedBox.expand(
                        key: ValueKey(scene),
                        child: Artwork(displayed, scene, release: release),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: compact ? 6 : 14, bottom: compact ? 10 : 24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Material(
                    color: const Color(0xddffffff),
                    borderRadius: BorderRadius.circular(32),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final item in Scene.values)
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                minimumSize: Size(compact ? 74 : 108, 42),
                                padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 16),
                                backgroundColor: item == scene ? const Color(0xff222225) : Colors.transparent,
                                foregroundColor: item == scene ? Colors.white : Colors.black87,
                              ),
                              onPressed: () => setState(() => scene = item),
                              icon: compact ? null : Icon(item.icon, size: 17),
                              label: Text(
                                item.title,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _Dots() extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x20222222);
    for (double x = 10; x < size.width; x += 20) {
      for (double y = 10; y < size.height; y += 20) {
        canvas.drawCircle(Offset(x, y), .85, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dots oldDelegate) => false;
}
