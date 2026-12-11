import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'palette.dart';

enum Scene(final String title, final IconData icon) {
  record('Vinyl', Icons.album_outlined),
  poster('Poster', Icons.crop_portrait_rounded),
  player('Player', Icons.phone_iphone_rounded),
}

class const Artwork(final Palette palette, final Scene scene, {super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: '${scene.title} preview in the current palette',
    child: FittedBox(
      fit: BoxFit.contain,
      child: CustomPaint(
        size: switch (scene) {
          .record => const Size(805, 560),
          .poster => const Size(460, 620),
          .player => const Size(320, 630),
        },
        painter: _Print(valuesOf(palette).map(Color.new).toList(), scene),
      ),
    ),
  );
}

class _Print(final List<Color> colors, final Scene scene) extends CustomPainter {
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

  void sleeve() {
    panel(const Rect.fromLTWH(0, 0, 560, 560), paper, 2);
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
    label('Orbit', 25, 404, 31, paper);
    label('Mira Vale', 26, 443, 17, paper, weight: FontWeight.w500);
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
  bool shouldRepaint(_Print old) => scene != old.scene || !listEquals(colors, old.colors);
}
