import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'palette.dart';

enum Scene(final String title, final IconData icon) {
  record('Vinyl', Icons.album_outlined),
  poster('Poster', Icons.crop_portrait_rounded),
  player('Player', Icons.phone_iphone_rounded),
  shop('Shop', Icons.shopping_bag_outlined),
}

const releases = [
  (title: 'Orbit', artist: 'Mira Vale'),
  (title: 'Tides', artist: 'Nova Praia'),
  (title: 'Bloom', artist: 'Luna Park'),
  (title: 'Grid', artist: 'Analog Club'),
  (title: 'Echo', artist: 'Aster'),
];

class const Artwork(final Palette palette, final Scene scene, {final int release = 0, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    image: scene != Scene.shop,
    label: '${releases[release].title} · ${scene.title} preview in the current palette',
    child: FittedBox(
      fit: BoxFit.contain,
      child: scene == Scene.shop
          ? _Shop(palette, release)
          : CustomPaint(
              size: switch (scene) {
                .record || .shop => const Size(805, 560),
                .poster => const Size(460, 620),
                .player => const Size(320, 630),
              },
              painter: _Print(valuesOf(palette).map(Color.new).toList(), scene, release),
            ),
    ),
  );
}

class _Print(final List<Color> colors, final Scene scene, final int release) extends CustomPainter {
  ({String title, String artist}) get track => releases[release];
  Color get blue => colors[0];
  Color get sun => colors[1];
  Color get paper => colors[2];
  Color get ink => colors[3];
  late Canvas c;
  Paint fill(Color color) => Paint()..color = color;
  void label(
    String text,
    double x,
    double y,
    double size,
    Color color, {
    bool mono = false,
    double? spacing,
    FontWeight weight = FontWeight.w800,
  }) {
    (TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: mono ? 'Mono' : 'Jakarta',
          color: color,
          fontSize: size,
          height: 1,
          fontWeight: weight,
          letterSpacing: spacing ?? (mono ? 0 : -size * .055),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout()).paint(c, Offset(x, y));
  }

  void panel(Rect rect, Color color, [double radius = 0]) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    c.drawShadow(path, const Color(0x60000000), 16, false);
    c.drawPath(path, fill(color));
    c.clipPath(path, doAntiAlias: true);
  }

  void star(Offset center, double radius, Color color) {
    c.save();
    c.translate(center.dx, center.dy);
    for (var i = 0; i < 12; i++) {
      c.drawRect(Rect.fromLTWH(-radius, -radius * .079, radius * 2, radius * .158), fill(color));
      c.rotate(math.pi / 12);
    }
    c.restore();
  }

  void vinyl() {
    const center = Offset(535, 280);
    final disc = Rect.fromCircle(center: center, radius: 267);
    c.drawShadow(Path()..addOval(disc), const Color(0x88000000), 10, false);
    const dark = Color(0xff101012);
    const sheen = Color(0xff46464a);
    c.drawCircle(center, 267, fill(dark));
    c.drawCircle(
      center,
      263,
      Paint()
        ..shader = const SweepGradient(
          colors: [dark, sheen, dark, dark, sheen, dark, dark, sheen, dark, dark, sheen, dark, dark],
          stops: [0, .07, .15, .22, .35, .43, .5, .57, .65, .72, .85, .93, 1],
        ).createShader(disc),
    );
    for (double r = 98; r < 265; r += 2.15) {
      c.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r % 39 < 3 ? 2.5 : .85
          ..color = const Color(0x85000000),
      );
    }
    c.drawCircle(center, 91, fill(sun));
    c.drawCircle(
      center,
      81,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke,
    );
    star(center, 48, ink);
    c.drawCircle(center, 7, fill(paper));
  }

  void illustration(double extent) {
    c.save();
    c.scale(extent / 400);
    c.clipRect(const Rect.fromLTWH(0, 0, 400, 400));
    switch (release) {
      case 1:
        c.drawColor(blue, BlendMode.srcOver);
        c.drawCircle(const Offset(215, 147), 111, fill(sun));
        for (var i = 0; i < 18; i++) {
          final y = 160 + i * 15.0;
          final wave = Path()
            ..moveTo(-10, y)
            ..cubicTo(124, y - 148, 247, y + 126, 410, y - 42);
          c.drawPath(
            wave,
            Paint()
              ..color = i.isEven ? paper : ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 9,
          );
        }
      case 2:
        c.drawColor(sun, BlendMode.srcOver);
        c.translate(200, 200);
        for (var i = 0; i < 24; i++) {
          c.rotate(math.pi / 12);
          c.drawOval(const Rect.fromLTWH(-24, -216, 48, 213), fill(i.isEven ? blue : paper));
        }
        c.drawCircle(Offset.zero, 72, fill(ink));
        star(Offset.zero, 50, sun);
      case 3:
        c.drawColor(paper, BlendMode.srcOver);
        final blocks = [ink, blue, sun];
        for (var i = 0; i < 16; i++) {
          c.save();
          c.translate(50 + (i % 4) * 100, 50 + (i ~/ 4) * 100);
          c.rotate((i + i ~/ 4) * math.pi / 2);
          c.drawRect(const Rect.fromLTWH(-50, -50, 100, 100), fill(blocks[i % 3]));
          c.drawArc(const Rect.fromLTWH(-150, -150, 200, 200), 0, math.pi / 2, true, fill(blocks[(i + 1) % 3]));
          c.drawCircle(Offset.zero, 17, fill(paper));
          c.restore();
        }
      case 4:
        c.drawColor(ink, BlendMode.srcOver);
        c.translate(200, 200);
        for (var i = 0; i < 28; i++) {
          c.rotate(.115);
          final r = 244 - i * 8.0;
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: 2 * r, height: 2 * r),
              const Radius.circular(34),
            ),
            Paint()
              ..color = i % 3 == 0
                  ? sun
                  : i % 3 == 1
                  ? paper
                  : blue
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6,
          );
        }
    }
    c.restore();
  }

  void alternateSleeve() {
    if (release.isOdd) {
      illustration(560);
      c.drawRect(const Rect.fromLTWH(22, 22, 516, 102), fill(paper));
      label(track.title, 32, 27, 85, ink, spacing: -3);
      label(track.artist.toUpperCase(), 358, 46, 16, ink, mono: true);
      label('SIDE A  /  33 RPM', 358, 83, 15, ink, mono: true);
    } else {
      c.drawColor(ink, BlendMode.srcOver);
      c.save();
      c.translate(28, 28);
      illustration(504);
      c.restore();
      c.drawRect(const Rect.fromLTWH(0, 443, 560, 117), fill(ink));
      label(track.title, 22, 450, 87, paper, spacing: -4);
      label(track.artist.toUpperCase(), 374, 487, 17, paper, mono: true);
    }
  }

  void sleeve() {
    panel(const Rect.fromLTWH(0, 0, 560, 560), paper, 2);
    if (release != 0) {
      alternateSleeve();
      return;
    }
    label('Orbit', 21, 11, 132, ink, spacing: -5);
    star(const Offset(503, 57), 32, ink);
    label('STEREO', 467, 103, 15, ink, mono: true, spacing: 2);
    c.drawLine(const Offset(28, 149), const Offset(532, 149), fill(ink)..strokeWidth = 2);
    label('MIRA VALE', 28, 160, 17, ink, mono: true, spacing: 1.5);
    label('LP — 001', 442, 160, 17, ink, mono: true, spacing: 1);
    c.drawCircle(const Offset(381, 339), 143, fill(sun));
    c.save();
    c.translate(240, 421);
    c.rotate(-.58);
    for (var i = 0; i < 10; i++) {
      final t = i / 10;
      c.drawOval(
        Rect.fromCenter(center: Offset(t * 65, t * 2), width: 700 - 540 * t, height: 303 - 259 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10 - i * .35
          ..color = blue,
      );
    }
    c.restore();
    c.drawRect(
      const Rect.fromLTWH(0, 0, 12, 560),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x35000000), Color(0x15ffffff), Color(0x10000000), Colors.transparent],
          stops: [0, .25, .54, 1],
        ).createShader(const Rect.fromLTWH(0, 0, 12, 560)),
    );
  }

  void poster() {
    panel(const Rect.fromLTWH(0, 0, 460, 620), ink);
    if (release != 0) {
      label(track.title, 20, 7, 126, paper, spacing: -5);
      label('LIVE IN CONCERT', 26, 147, 16, paper, mono: true, spacing: 1);
      label('19:30', 375, 147, 16, paper, mono: true);
      c.save();
      c.translate(26, 182);
      illustration(408);
      c.restore();
      c.drawRect(const Rect.fromLTWH(26, 510, 408, 80), fill(paper));
      label(track.artist, 38, 525, 41, ink);
      label('SEP 0$release', 331, 541, 18, ink, mono: true);
      return;
    }
    label('Forma', 18, 12, 128, paper, spacing: -5);
    label('DESIGN IN MOTION', 27, 157, 15, paper, mono: true, spacing: 1);
    label('12—14 JUN', 341, 157, 15, paper, mono: true);
    c.drawCircle(const Offset(230, 368), 166, fill(blue));
    c.save();
    c.translate(230, 368);
    for (var i = 0; i < 32; i++) {
      c.rotate(math.pi / 16);
      c.drawOval(const Rect.fromLTWH(5, -14, 198, 28), fill(sun));
    }
    c.restore();
    c.drawCircle(const Offset(230, 368), 76, fill(paper));
    star(const Offset(230, 368), 53, ink);
    label('São Paulo', 25, 558, 39, paper);
    label('VOL. 08', 346, 576, 19, paper, mono: true);
  }

  void player() {
    panel(const Rect.fromLTWH(0, 0, 320, 630), ink, 42);
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(108, 14, 104, 25), const Radius.circular(14)),
      fill(Colors.black),
    );
    label('9:41', 30, 19, 13, paper);
    label('•••  ▰', 250, 17, 14, paper);
    label('NOW PLAYING', 105, 66, 12, paper, mono: true, spacing: 2);
    c.save();
    c.translate(24, 110);
    c.scale(272 / 560);
    sleeve();
    c.restore();
    label(track.title, 25, 404, 31, paper);
    label(track.artist, 26, 443, 17, paper, weight: FontWeight.w500);
    star(const Offset(270, 432), 21, sun);
    c.drawLine(const Offset(26, 488), const Offset(294, 488), fill(paper)..strokeWidth = 3);
    c.drawLine(const Offset(26, 488), const Offset(139, 488), fill(sun)..strokeWidth = 4);
    c.drawCircle(const Offset(139, 488), 6, fill(sun));
    label('1:42', 26, 500, 12, paper, mono: true);
    label('4:06', 264, 500, 12, paper, mono: true);
    c.drawCircle(const Offset(160, 552), 32, fill(blue));
    for (final x in [150.0, 164.0]) {
      c.drawRect(Rect.fromLTWH(x, 540, 6, 24), fill(paper));
    }
    for (final sign in [-1, 1]) {
      c.save();
      c.translate(160 + 80.0 * sign, 552);
      c.scale(sign.toDouble(), 1);
      c.drawPath(
        Path()
          ..moveTo(-9, -10)
          ..lineTo(6, 0)
          ..lineTo(-9, 10)
          ..close(),
        fill(paper),
      );
      c.drawRect(const Rect.fromLTWH(6, -10, 3, 20), fill(paper));
      c.restore();
    }
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(108, 610, 104, 4), const Radius.circular(2)), fill(paper));
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    c.save();
    switch (scene) {
      case .shop:
      case .record:
        vinyl();
        sleeve();
      case .poster:
        poster();
      case .player:
        player();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Print old) => release != old.release || scene != old.scene || !listEquals(colors, old.colors);
}

class const _Shop(final Palette palette, final int release) extends StatefulWidget {
  @override
  State<_Shop> createState() => _ShopState();
}

class _ShopState() extends State<_Shop> {
  int format = 0;
  bool added = false;
  @override
  Widget build(BuildContext context) {
    final track = releases[widget.release];
    final [accent, highlight, paper, ink] = [for (final role in roles) widget.palette[role]!];
    final title = TextStyle(fontFamily: 'Jakarta', fontWeight: FontWeight.w800, color: ink, letterSpacing: -1);
    return SizedBox(
      width: 820,
      height: 506,
      child: Material(
        elevation: 14,
        shadowColor: Colors.black38,
        color: paper,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
          child: DefaultTextStyle(
            style: title.copyWith(fontSize: 18, letterSpacing: 0, fontWeight: FontWeight.w500),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.album_rounded, color: accent, size: 36),
                    const SizedBox(width: 9),
                    Text('Side B Records', style: title.copyWith(fontSize: 26)),
                    const Spacer(),
                    Icon(Icons.shopping_bag_outlined, color: ink),
                    const SizedBox(width: 8),
                    Text('Bag (${added ? 1 : 0})'),
                  ],
                ),
                const SizedBox(height: 20),
                Divider(color: ink.withValues(alpha: .2), height: 1),
                Expanded(
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 350,
                        child: CustomPaint(painter: _Cover([accent, highlight, paper, ink], widget.release)),
                      ),
                      const SizedBox(width: 44),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(color: highlight, borderRadius: BorderRadius.circular(24)),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                              child: Text(
                                'Limited edition',
                                style: title.copyWith(color: inkOn(highlight), fontSize: 14, letterSpacing: 0),
                              ),
                            ),
                            Text(track.title, style: title.copyWith(fontSize: 58, letterSpacing: -3)),
                            Text(track.artist, style: title.copyWith(fontSize: 23, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 24),
                            Text(
                              format == 0 ? '180 g vinyl · 12 tracks' : 'Compact disc · 12 tracks',
                              style: TextStyle(color: ink.withValues(alpha: .78), fontSize: 17),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              spacing: 10,
                              children: [
                                for (final (i, name) in ['Vinyl', 'CD'].indexed)
                                  OutlinedButton(
                                    onPressed: () => setState(() {
                                      format = i;
                                      added = false;
                                    }),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: ink,
                                      backgroundColor: i == format ? ink.withValues(alpha: .09) : null,
                                      side: BorderSide(
                                        color: ink.withValues(alpha: i == format ? 1 : .25),
                                        width: i == format ? 2 : 1,
                                      ),
                                    ),
                                    child: Text(name, style: const TextStyle(fontSize: 17)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 22),
                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: FilledButton.icon(
                                onPressed: () => setState(() => added = !added),
                                style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: inkOn(accent)),
                                icon: Icon(added ? Icons.check : Icons.add_shopping_cart_rounded),
                                label: Text(
                                  added ? 'In bag · Remove' : 'Add to bag · \$${format == 0 ? 32 : 14}',
                                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Cover(List<Color> colors, int release) extends _Print {
  this : super(colors, Scene.record, release);
  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    c.save();
    c.scale(size.width / 560);
    sleeve();
    c.restore();
  }
}
