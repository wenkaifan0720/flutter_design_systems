import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';

/// Makes the gradients in the studio's own pictures. A design with gradients of its own says so.
LinearGradient Function({
  AlignmentGeometry begin,
  AlignmentGeometry end,
  required List<Color> colors,
  List<double>? stops,
})
studioGradient = RawLinearGradient.new;

/// Noor's three plates, painted here: the study brings no pictures.
List<RawViewerImage> platesIn(StintWords w) => _painted[w.language] ??= [
  for (final (i, name) in plateNames.indexed)
    RawViewerImage.builder(
      (context) =>
          CustomPaint(painter: _Plate(i), child: const SizedBox.expand()),
      size: const Size(1600, 1200),
      title: w.text(name),
      caption: [
        w.text(team.firstWhere((p) => p.id == 'noor').name),
        w.inkAndWash,
      ].join(w.listSeparator),
    ),
];

/// Which of Noor's plates [file] is; null for another file.
int? plateOf(ProjectFile file) {
  final at = plateNames.indexOf(file.name);
  return at < 0 ? null : at;
}

final _painted = <StintLanguage, List<RawViewerImage>>{};

class _Plate extends CustomPainter {
  const _Plate(this.n);
  final int n;

  static const _skies = [
    [Color(0xFFF7E3D2), Color(0xFFF3C9B4), Color(0xFFB9C9CF)],
    [Color(0xFFE4EEF0), Color(0xFFCFE0DD), Color(0xFFA9C4BE)],
    [Color(0xFFE9E6F2), Color(0xFFCFD3E6), Color(0xFFA3B2CC)],
  ];
  static const _hills = [
    [Color(0xFFC9A79A), Color(0xFF8E7F86), Color(0xFF4E5A66)],
    [Color(0xFF9DB9AC), Color(0xFF6C9384), Color(0xFF3A6156)],
    [Color(0xFFA9B2CF), Color(0xFF7A87AD), Color(0xFF46527A)],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    final sky = _skies[n], hills = _hills[n];
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = studioGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: sky,
          stops: const [0, .45, 1],
        ).createShader(Offset.zero & size),
    );
    // The sun, low over the water.
    if (n != 1) {
      final c = Offset(w * (n == 0 ? .68 : .24), h * .34);
      canvas
        ..drawCircle(c, h * .16, Paint()..color = const Color(0x40FFFFFF))
        ..drawCircle(c, h * .085, Paint()..color = const Color(0xE6FFF8EE));
    }
    // Three ridges, paler the farther.
    for (final (i, (top, sway)) in const [
      (.44, .09),
      (.52, -.07),
      (.585, .05),
    ].indexed) {
      final p = Path()
        ..moveTo(0, h * top)
        ..cubicTo(
          w * .25,
          h * (top - sway),
          w * .42,
          h * (top + sway * .8),
          w * .62,
          h * (top - sway * .35),
        )
        ..cubicTo(
          w * .78,
          h * (top - sway),
          w * .9,
          h * (top + sway * .3),
          w,
          h * (top - sway * .2),
        )
        ..lineTo(w, h * .66)
        ..lineTo(0, h * .66)
        ..close();
      canvas.drawPath(
        p,
        Paint()..color = hills[i].withValues(alpha: .55 + i * .2),
      );
    }
    // Water, with the sky in it.
    final water = Rect.fromLTRB(0, h * .635, w, h);
    canvas.drawRect(
      water,
      Paint()
        ..shader = studioGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(sky[1], hills[1], .35)!,
            Color.lerp(sky[2], hills[2], .45)!,
          ],
        ).createShader(water),
    );
    final rnd = math.Random(7 + n);
    for (var i = 0; i < 26; i++) {
      final y = h * (.655 + rnd.nextDouble() * .33);
      final x = w * rnd.nextDouble(), l = w * (.04 + rnd.nextDouble() * .16);
      canvas.drawLine(
        Offset(x, y),
        Offset(x + l, y),
        Paint()
          ..color = const Color(0xFFFFFFFF)
              .withValues(alpha: .1 + rnd.nextDouble() * .22)
          ..strokeWidth = h * .0042
          ..strokeCap = StrokeCap.round,
      );
    }
    switch (n) {
      case 0:
        _reeds(canvas, size, rnd, 0, .42, 30, 1);
        _reeds(canvas, size, rnd, .78, 1.04, 14, .8);
      case 1:
        _bridge(canvas, size);
        _reeds(canvas, size, rnd, -.02, .2, 16, .8);
        _reeds(canvas, size, rnd, .84, 1.04, 14, .7);
      case _:
        _heron(canvas, size);
        _reeds(canvas, size, rnd, .8, 1.05, 20, 1);
    }
    canvas.restore();
  }

  void _reeds(
    Canvas canvas,
    Size size,
    math.Random rnd,
    double from,
    double to,
    int count,
    double tall,
  ) {
    final w = size.width, h = size.height;
    for (var i = 0; i < count; i++) {
      final x = w * (from + (to - from) * rnd.nextDouble());
      final top = h * (1.02 - (.34 + rnd.nextDouble() * .3) * tall);
      final lean = w * (rnd.nextDouble() - .35) * .06;
      final ink = Color.lerp(
        _hills[n][2],
        const Color(0xFF20261F),
        .35 + rnd.nextDouble() * .4,
      )!;
      final stem = Path()
        ..moveTo(x, h * 1.02)
        ..quadraticBezierTo(x + lean * .2, (h + top) / 2, x + lean, top);
      canvas.drawPath(
        stem,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * .0055
          ..strokeCap = StrokeCap.round,
      );
      if (rnd.nextDouble() > .45) {
        canvas
          ..save()
          ..translate(x + lean, top)
          ..rotate(lean / w * 4)
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(0, h * .012),
                width: h * .017,
                height: h * .075,
              ),
              Radius.circular(h * .01),
            ),
            Paint()..color = Color.lerp(ink, const Color(0xFF7A4B33), .55)!,
          )
          ..restore();
      }
    }
  }

  void _bridge(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    const wood = Color(0xFF4A4038);
    final beam = Paint()
      ..color = wood
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * .022
      ..strokeCap = StrokeCap.butt;
    final rail = Paint()
      ..color = wood
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * .0085;
    double deck(double x) => h * (.6 - .075 * math.sin(math.pi * x));
    final arc = Path()..moveTo(0, deck(0));
    final top = Path()..moveTo(0, deck(0) - h * .1);
    for (var i = 1; i <= 40; i++) {
      final x = i / 40;
      arc.lineTo(w * x, deck(x));
      top.lineTo(w * x, deck(x) - h * .1);
    }
    canvas
      ..drawPath(arc, beam)
      ..drawPath(top, rail);
    for (var i = 0; i <= 14; i++) {
      final x = i / 14;
      canvas.drawLine(
        Offset(w * x, deck(x)),
        Offset(w * x, deck(x) - h * .108),
        rail,
      );
    }
    for (final x in const [.24, .76]) {
      canvas
        ..drawLine(
          Offset(w * x, deck(x)),
          Offset(w * x, h * .74),
          beam..strokeWidth = h * .017,
        )
        ..drawLine(
          Offset(w * x, h * .74),
          Offset(w * x, h * .86),
          Paint()
            ..color = wood.withValues(alpha: .22)
            ..strokeWidth = h * .017,
        );
    }
  }

  void _heron(Canvas canvas, Size size) {
    final h = size.height, c = Offset(size.width * .52, h * .56);
    Offset at(double x, double y) => c + Offset(x * h, y * h);
    const slate = Color(0xFF51607C), dark = Color(0xFF2B3347);
    final leg = Paint()
      ..color = dark
      ..strokeWidth = h * .0085
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(at(.012, .06), at(.02, .26), leg)
      ..drawLine(at(-.03, .06), at(-.045, .26), leg);
    final body = Path()
      ..moveTo(at(-.17, .09).dx, at(-.17, .09).dy)
      ..cubicTo(
        at(-.1, -.05).dx,
        at(-.1, -.05).dy,
        at(.03, -.08).dx,
        at(.03, -.08).dy,
        at(.075, -.02).dx,
        at(.075, -.02).dy,
      )
      ..cubicTo(
        at(.09, .05).dx,
        at(.09, .05).dy,
        at(-.02, .1).dx,
        at(-.02, .1).dy,
        at(-.17, .09).dx,
        at(-.17, .09).dy,
      )
      ..close();
    canvas.drawPath(body, Paint()..color = slate);
    final neck = Path()
      ..moveTo(at(.055, -.02).dx, at(.055, -.02).dy)
      ..cubicTo(
        at(.13, -.09).dx,
        at(.13, -.09).dy,
        at(.02, -.15).dx,
        at(.02, -.15).dy,
        at(.075, -.245).dx,
        at(.075, -.245).dy,
      );
    canvas
      ..drawPath(
        neck,
        Paint()
          ..color = const Color(0xFFD9DDE8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * .03
          ..strokeCap = StrokeCap.round,
      )
      ..drawOval(
        Rect.fromCenter(
          center: at(.085, -.255),
          width: h * .06,
          height: h * .036,
        ),
        Paint()..color = const Color(0xFFE6E9F1),
      )
      ..drawPath(
        Path()
          ..moveTo(at(.105, -.265).dx, at(.105, -.265).dy)
          ..lineTo(at(.215, -.245).dx, at(.215, -.245).dy)
          ..lineTo(at(.105, -.243).dx, at(.105, -.243).dy)
          ..close(),
        Paint()..color = const Color(0xFFD9A24A),
      )
      ..drawLine(
        at(.09, -.268),
        at(.0, -.24),
        Paint()
          ..color = dark
          ..strokeWidth = h * .008
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(at(.096, -.259), h * .0045, Paint()..color = dark);
  }

  @override
  bool shouldRepaint(_Plate old) => old.n != n;
}
