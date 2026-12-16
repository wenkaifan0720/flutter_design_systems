// The renderer's programs, built before any touch. Internal.
//
// On the web each program a draw needs compiles on the first frame that
// draws it: a few milliseconds each on a phone, which land under the first
// touch of a key (its press, its travel, the light behind it) if nothing
// drew them before. After the first frame the host draws every painter
// once, in the states a touch, a pointer or a key brings, into an image
// off screen that nobody sees. (Drawn on the screen under a cover, the
// same draws built nothing a touch then needed: measured 12-15.)
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'metal.dart';
import 'paint.dart';
import 'part.dart';
import 'touch.dart';

/// The box [warmDraws] draws in, at the origin, before [scale].
const Size warmBox = Size(150, 80);

/// Draws every painter of [m] in the states a touch, a pointer or a key
/// brings (pressed, held, latched, lit, focused, under a mouse's
/// reflection), seated and not, still and moved by a fraction of a pixel,
/// with the renderer's plain draws, faded and dimmed layers, soft shadows
/// and rounded clips, inside [warmBox] at [scale].
void warmDraws(Canvas c, Metal m, {double scale = 1}) {
  final touch = Touch(const _NoTicks())
    ..hover = 1
    ..pos = const Offset(40, 20);
  final states = [
    const PV(press: 1, on: 1),
    const PV(focus: 1, on: 0.5),
    PV(press: 0.4, touch: touch),
  ];
  c
    ..save()
    ..scale(scale);
  for (final shift in const [Offset.zero, Offset(0.5, 1.6)]) {
    c
      ..save()
      ..translate(shift.dx, shift.dy);
    for (final v in states) {
      _painters(c, m, v);
    }
    for (final seated in const [false, true]) {
      _surfaces(c, m, seated);
    }
    c.restore();
  }
  _layers(c, m);
  _plain(c, m.colors.page);
  c.restore();
  touch.dispose();
}

/// Draws [warmDraws] into an image off screen, at 1 and at
/// [devicePixelRatio], with a few busy paths (a path the renderer fills
/// through the stencil), and reads the image back so that it is drawn.
Future<void> warmOffScreen(Metal m, double devicePixelRatio) async {
  try {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    warmDraws(canvas, m);
    _busyPaths(canvas, m.colors.page, 1);
    if (devicePixelRatio != 1) {
      warmDraws(canvas, m, scale: devicePixelRatio);
      canvas
        ..save()
        ..scale(devicePixelRatio);
      _busyPaths(canvas, m.colors.page, devicePixelRatio);
      canvas.restore();
    }
    final picture = recorder.endRecording();
    // Larger than every draw: the renderer turns an opaque draw over a
    // whole target into a clear and drops what came before it.
    final side = (warmBox.longestSide * math.max(1, devicePixelRatio) + 80)
        .ceil();
    final image = picture.toImageSync(side, side);
    // An image is drawn only when something reads it.
    await image.toByteData();
    image.dispose();
    picture.dispose();
  } catch (_) {
    // A backend that refuses the off-screen draw builds the programs on the
    // first real frame that needs them instead.
  }
}

/// The painters that take a part's state.
void _painters(Canvas c, Metal m, PV v) {
  final colors = m.colors;
  final key = stadium(const Rect.fromLTWH(0, 0, 120, 46));
  for (final base in [colors.accent, colors.neutral, colors.stop]) {
    m.catalin(c, m.frame(c, key, 3.6, false, focus: v.focus), base, v);
  }
  // Seated and latched: a field's keys, a chip, a held key.
  m.catalin(
    c,
    m.frame(c, key, 2.6, true, focus: v.focus),
    colors.neutral,
    v,
    latch: v.on,
  );
  m
    ..chromeKey(c, key, v)
    ..flush(c, key, v, latch: v.on, lamp: 1)
    ..latch(c, const Size(44, 44), v, 1)
    ..latch(c, const Size(44, 44), v, 0.5, lit: 0, mixed: 1)
    ..rocker(c, const Size(80, 48), v, 1, false)
    ..rocker(c, const Size(80, 48), v, -1, true)
    ..knurled(c, const Offset(24, 24), 13.5, v)
    ..window(c, rr(const Rect.fromLTWH(0, 0, 120, 48), 12), v, false)
    ..window(
      c,
      rr(const Rect.fromLTWH(0, 0, 120, 48), 12),
      v,
      true,
      error: true,
      rtl: true,
    )
    ..pianoKey(c, const Rect.fromLTWH(6, 5, 64, 50), v, 1, first: true)
    ..pianoKey(c, const Rect.fromLTWH(70, 5, 64, 50), v, 0, last: true)
    ..label(c, 'Aa', const Offset(40, 22), m.pianoLegend(v.on))
    ..label(c, 'Aa', const Offset(40, 22), m.engraved());
}

/// The painters of surfaces, seated in the enamel or in a bezel.
void _surfaces(Canvas c, Metal m, bool seated) {
  final colors = m.colors;
  final key = stadium(const Rect.fromLTWH(0, 0, 120, 46));
  final track = stadium(const Rect.fromLTWH(4, 12, 112, 12));
  m
    ..slot(c, track, seated, lit: 1, litTo: 60)
    ..slot(c, track, seated, lit: 0.4, litTo: 60, fromEnd: true)
    ..instrument(c, rr(const Rect.fromLTWH(0, 0, 140, 56), 14), seated)
    ..pianoBank(c, const Rect.fromLTWH(0, 0, 140, 60), seated)
    ..lampCells(
      c,
      const Rect.fromLTWH(0, 0, 120, 12),
      seated,
      (i, n) => i < n / 2 ? 1 : 0.3,
    )
    ..lampCells(
      c,
      const Rect.fromLTWH(0, 0, 120, 12),
      seated,
      (i, n) => i.isEven ? 1 : 0,
      rtl: true,
    )
    ..gap(c, key, seated ? 1 : 0)
    ..footLamp(c, key, 1)
    ..rimLamp(c, key, key.deflate(3), 1)
    ..pilot(c, const Offset(12, 12), 4, colors.accent)
    ..pilot(c, const Offset(12, 12), 4, colors.teal, lit: 0)
    ..jewel(c, const Offset(12, 12), 7.5, 1)
    ..jewel(c, const Offset(12, 12), 4.6, 0, color: colors.error, dash: 1)
    ..panel(c, rr(const Rect.fromLTWH(0, 0, 140, 64), 14), 3.4)
    ..rod(c, const Rect.fromLTWH(0, 0, 140, 6))
    ..groove(c, const Offset(0, 10), 120)
    ..speedLines(c, const Rect.fromLTWH(0, 4, 140, 0))
    ..spun(c, const Offset(24, 24), 10)
    ..crest(c, 70)
    ..glint(c, key, strength: 0.5);
  softShadow(
    c,
    key,
    blur: seated ? 12 : 6,
    dy: 4,
    color: const Color(0x33000000),
  );
  innerShadowTop(c, key, 4, const Color(0x40000000));
  innerShadowAll(c, key, 2.4, const Color(0x99000000), dy: 1.4);
}

/// A part faded (a dialog, a toast, a page leaving), a part dimmed for
/// taking no input, and words and fills under a rounded clip.
void _layers(Canvas c, Metal m) {
  final key = stadium(const Rect.fromLTWH(0, 0, 120, 46));
  final bounds = key.outerRect.inflate(8);
  final fade = Paint()..color = const Color(0x80000000);
  final dim = Paint()..colorFilter = ColorFilter.matrix(unlit(0.84));
  for (final layer in [fade, dim]) {
    c.saveLayer(bounds, layer);
    m
      ..catalin(c, m.frame(c, key, 3.6, false), m.colors.accent, PV.rest)
      ..label(c, 'Aa', const Offset(40, 22), m.engraved());
    c.restore();
  }
  c
    ..save()
    ..clipRRect(rr(const Rect.fromLTWH(0, 0, 120, 60), 14));
  m.flush(c, key, PV.rest, latch: 1);
  m.label(c, 'Aa', const Offset(40, 22), m.theme.textTheme.body);
  c.restore();
}

/// The renderer's plain programs beside the material: whole-pixel and
/// fractional fills, filled and stroked circles and ovals, a small path
/// filled and stroked (an icon), opaque and translucent, at one and two
/// times, and a fill under a rounded clip.
void _plain(Canvas c, Color color) {
  final fill = Paint()..color = color;
  final stroke = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final icon = Path()
    ..moveTo(2, 8)
    ..lineTo(6, 12)
    ..cubicTo(8, 4, 12, 4, 14, 2)
    ..addOval(const Rect.fromLTWH(3, 3, 7, 7));
  for (final scale in const [1.0, 2.0]) {
    c
      ..save()
      ..scale(scale);
    for (final alpha in const [0x80, 0xFF]) {
      fill.color = color.withAlpha(alpha);
      stroke.color = fill.color;
      // A rect between a filled circle and its stroke: the renderer merges
      // the two into one draw when they come back to back.
      c
        ..drawRect(const Rect.fromLTWH(0, 0, 4, 4), fill)
        ..drawRect(const Rect.fromLTWH(0.5, 0.5, 4, 4), fill)
        ..drawCircle(const Offset(4.3, 4.3), 3, fill)
        ..drawRect(const Rect.fromLTWH(0, 0, 8, 8), fill)
        ..drawCircle(const Offset(4.3, 4.3), 3, stroke)
        ..drawOval(const Rect.fromLTWH(0.5, 1.5, 7, 4), fill)
        ..drawRect(const Rect.fromLTWH(0, 0, 8, 8), fill)
        ..drawOval(const Rect.fromLTWH(0.5, 1.5, 7, 4), stroke);
    }
    c
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 8, 8),
          const Radius.circular(3),
        ),
      )
      ..drawRect(const Rect.fromLTWH(0, 0, 8, 8), fill)
      ..drawRect(const Rect.fromLTWH(0.5, 0.5, 7, 7), fill)
      ..restore()
      ..restore();
  }
  c
    ..drawPath(icon, fill)
    ..drawPath(
      icon,
      Paint()
        ..color = color.withAlpha(0x80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
}

/// Three large paths of their own, which fill a frame's path atlas past
/// the point where the renderer switches to its other pair of programs, as
/// a page full of icons does on a touch that draws them anew.
void _busyPaths(Canvas c, Color ground, double devicePixelRatio) {
  final fill = Paint()..color = ground;
  final side = 200 / devicePixelRatio;
  for (var k = 0; k < 3; k++) {
    final path = Path()..fillType = PathFillType.evenOdd;
    const n = 24;
    for (var i = 0; i <= n; i++) {
      final a = 2 * math.pi * i / n + k;
      final r = side / 2 * (i.isEven ? 1 : 0.7);
      final p = Offset(side / 2 + r * math.cos(a), side / 2 + r * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.quadraticBezierTo(side / 2, side / 2, p.dx, p.dy);
      }
    }
    c.drawPath(path..close(), fill);
  }
}

/// A ticker source for the warm-up's still pointer: it never ticks.
class _NoTicks implements TickerProvider {
  const _NoTicks();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}
