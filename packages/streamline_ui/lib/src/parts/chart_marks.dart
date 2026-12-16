import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../material/touch.dart';
import '../theme/colors.dart';
import 'common.dart';

// What every chart is made of: its inks and glass, its window, its slots,
// and the tag and legend that read it.

/// How a series is drawn.
enum ChartMark {
  /// A pen trace with printed markers.
  line,

  /// A trace over a printed halftone.
  area,

  /// Bars of glass in slots.
  bar,

  /// Printed markers alone.
  scatter,
}

double _ratio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

// [c] made deeper or paler, in its own hue, until it stands at 3.2:1 on
// [ground].
Color _standing(Color c, Color ground) {
  var h = HSLColor.fromColor(c);
  final step = ground.computeLuminance() > 0.18 ? -0.02 : 0.02;
  while (_ratio(h.toColor(), ground) < 3.2) {
    final next = h.lightness + step;
    if (next <= 0 || next >= 1) break;
    h = h
        .withLightness(next)
        .withSaturation(math.min(1, h.saturation + (step < 0 ? 0.012 : 0)));
  }
  return h.toColor();
}

/// The colour of series [index] in [colors]: teal, then brass, then hues
/// turned from the teal.
///
/// The accent is not a series colour: it lights the picked point and a
/// chart's highlighted bar.
///
/// {@category Charts}
Color streamlineSeriesColor(StreamlineColors colors, int index) {
  final teal = colors.teal;
  if (index % 5 == 0) return teal;
  if (index % 5 == 1) return Color.lerp(colors.neutral, colors.cream, 0.5)!;
  // Clear of the accent's reds and oranges.
  const turns = [62.0, 135.0, -70.0];
  final h = HSLColor.fromColor(teal);
  return h
      .withHue((h.hue + turns[index % 5 - 2]) % 360)
      .withSaturation(math.min(1, h.saturation + 0.1))
      .toColor();
}

/// Series [index] as a chart prints it on the surface at [context]: a
/// card's enamel, else the page.
///
/// A mark elsewhere that stands for the same thing as a chart's series,
/// such as a project's square in a list, takes this colour and reads as the
/// chart's. The accent is never one of them.
///
/// {@category Charts}
Color streamlineSeriesInk(BuildContext context, int index) {
  final m = Metal.of(context);
  return seriesInk(
    m,
    index,
    ground: Seated.of(context) ? m.enamel : m.colors.page,
  );
}

// [c] made deeper or paler, in its own hue, until it stands at [ratio] to 1
// on [ground].
Color _toned(Color c, Color ground, double ratio) {
  final h = HSLColor.fromColor(c);
  final from = HSLColor.fromColor(ground).lightness;
  final to = ground.computeLuminance() > 0.18 ? 0.0 : 1.0;
  var near = 0.0, far = 1.0;
  for (var i = 0; i < 12; i++) {
    final t = (near + far) / 2;
    final tried = h.withLightness(from + (to - from) * t).toColor();
    if (_ratio(tried, ground) < ratio) {
      near = t;
    } else {
      far = t;
    }
  }
  return h.withLightness(from + (to - from) * far).toColor();
}

// Neighbouring series stand a step apart in depth, not only in hue: without
// colour they are still two.
Color _series(Metal m, int i, Color ground) => _toned(
  streamlineSeriesColor(m.colors, i),
  ground,
  (m.night
      ? const [5.0, 10.0, 3.4, 7.0, 12.0]
      : const [5.4, 3.1, 7.6, 4.1, 6.4])[i % 5],
);

/// Series [i] printed in ink: on the dial, or on [ground].
Color seriesInk(Metal m, int i, {Color? ground}) =>
    _series(m, i, ground ?? m.colors.dial);

/// Series [i] as the glass of a bar in its slot.
Color seriesGlass(Metal m, int i) => _series(m, i, slotGround(m));

/// The first series' glass at [steps] strengths, the faintest first: each
/// as far from the one before it in lightness, so they stay apart without
/// their colour.
List<Color> glassSteps(Metal m, int steps) {
  final ground = slotGround(m).computeLuminance();
  // Luminance to lightness as an eye judges it, and back.
  double light(double y) => math.pow(y, 1 / 3) * 116 - 16;
  double lum(double l) => math.pow((l + 16) / 116, 3).toDouble();
  // Where a glass stands at [ratio] to 1 on an empty slot.
  double at(double ratio) => light(
    m.night ? ratio * (ground + 0.05) - 0.05 : (ground + 0.05) / ratio - 0.05,
  );
  final least = at(m.night ? 2.5 : 2.2), most = at(m.night ? 11.5 : 11);
  return [
    for (var i = 0; i < steps; i++)
      if (lum(least + (most - least) * (steps < 2 ? 1 : i / (steps - 1)))
          case final y)
        _toned(
          streamlineSeriesColor(m.colors, 0),
          slotGround(m),
          (math.max(y, ground) + 0.05) / (math.min(y, ground) + 0.05),
        ),
  ];
}

/// A slot's floor: the card's own enamel in a little shade.
Color slotGround(Metal m) => m.night
    ? Color.lerp(m.colors.dial, m.colors.slot, 0.45)!
    : darken(m.colors.dial, 0.05);

/// The glass of the highlighted bar.
Color hotGlass(Metal m) =>
    _standing(m.night ? m.colors.litAccent : m.accent, slotGround(m));

/// The glass of a reading past its limit.
Color alarmGlass(Metal m) => _standing(m.colors.error, slotGround(m));

/// The figures and names printed on a chart's card.
TextStyle chartLabels(BuildContext context, Metal m) {
  final small = m.theme.textTheme.small;
  return small.copyWith(
    color: m.colors.inkSoft,
    fontSize: MediaQuery.textScalerOf(context).scale(12.5),
    height: 1.2,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// One line of [words], laid out.
TextPainter setWords(String words, TextStyle style, TextDirection direction) =>
    TextPainter(
      text: TextSpan(text: words, style: style),
      textDirection: direction,
      maxLines: 1,
    )..layout();

// ---- marks

/// A printed marker: each series its own shape, so a trace is told by more
/// than its colour.
Path _marker(int series, Offset at, double r) {
  switch (series % 4) {
    case 0:
      return Path()..addOval(Rect.fromCircle(center: at, radius: r));
    case 1:
      return Path()..addRect(Rect.fromCircle(center: at, radius: r * 0.88));
    case 2:
      return Path()..addPolygon([
        at + Offset(0, -r * 1.3),
        at + Offset(r * 1.3, 0),
        at + Offset(0, r * 1.3),
        at + Offset(-r * 1.3, 0),
      ], true);
    default:
      return Path()..addPolygon([
        at + Offset(0, -r * 1.2),
        at + Offset(r * 1.2, r * 0.95),
        at + Offset(-r * 1.2, r * 0.95),
      ], true);
  }
}

/// A marker on a trace, in a margin of the card that keeps it clear of the
/// line.
void printMarker(Canvas c, Metal m, int series, Offset at, {double r = 3.6}) {
  c
    ..drawPath(_marker(series, at, r + 2), fill(m.colors.dial))
    ..drawPath(_marker(series, at, r), fill(seriesInk(m, series)));
}

/// The same marker with the lamp behind it on, in a chrome rim.
void litMarker(Canvas c, Metal m, int series, Offset at) {
  const r = 5.0;
  final ink = seriesInk(m, series);
  if (m.effects.lampGlow > 0) {
    c.drawPath(
      _marker(series, at, r + 4),
      Paint()
        ..color = withA(ink, 0.6 * m.effects.lampGlow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }
  final rim = _marker(series, at, r + 1.8);
  c
    ..drawPath(rim, m.chromePaint(rim.getBounds()))
    ..drawPath(
      _marker(series, at, r),
      radial(
        at - const Offset(1.2, 1.6),
        r * 1.7,
        [const Color(0xFFFFF3D6), ink, darken(ink, 0.08)],
        const [0, 0.62, 1],
      ),
    );
}

/// The chart's window. Keyboard focus lights the lamp along its foot: the
/// light stays off the marks, so their colours still read.
void chartWindow(Canvas c, Metal m, RRect r, PV v, bool seated) {
  final face = m.window(
    c,
    r,
    PV(press: v.press, on: v.on, enabled: v.enabled, touch: v.touch),
    seated,
  );
  _footLight(c, m, face, v.focus);
}

/// A chart's round dial in a bezel [w] wide, behind glass: lit along its
/// foot as a [chartWindow] is.
void chartDial(Canvas c, Metal m, Rect r, double w, PV v, bool seated) {
  // Little of the foot shows under the ring, so the bezel is lit too.
  final face = m.frame(c, stadium(r), w, seated, focus: v.focus);
  c.drawRRect(face, fill(m.colors.dial));
  innerShadowAll(
    c,
    face,
    3,
    Color.fromRGBO(0, 0, 0, m.night ? 0.7 : 0.3),
    dy: 1.6,
  );
  m.streak(c, face, v, glass: true);
  _footLight(c, m, face, v.focus);
}

void _footLight(Canvas c, Metal m, RRect face, double focus) {
  if (focus <= 0) return;
  // At full strength only under the printed names, which stay readable over
  // the rest: by day the lamp's deep core, by night the accent.
  final light = m.night ? m.accent : m.focusLamp;
  final bright = m.night ? 0.55 : 0.8;
  final lamp = Rect.fromLTRB(
    face.left,
    math.max(face.top, face.bottom - 48),
    face.right,
    face.bottom,
  );
  c
    ..save()
    ..clipRRect(face)
    ..drawRect(
      lamp,
      vgrad(
        lamp,
        [
          withA(light, 0),
          withA(light, 0.22 * bright * focus),
          withA(light, bright * focus),
          withA(m.night ? light : m.focusCore, (m.night ? 0.85 : 0.95) * focus),
        ],
        const [0, 0.6, 0.88, 1],
      ),
    )
    ..restore();
}

/// The pen's trace through [points].
void trace(Canvas c, List<Offset> points, Color ink, {double width = 2.2}) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (final o in points.skip(1)) {
    path.lineTo(o.dx, o.dy);
  }
  c.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = ink,
  );
}

/// A printer's halftone inside [area]: rows of dots on a screen turned half
/// a right angle, large where they stand [reach] from the [foot] and small
/// at it. [phase] moves one ink's screen off another's.
void halftone(
  Canvas c,
  Path area, {
  required double foot,
  required double reach,
  required Color ink,
  double phase = 0,
}) {
  const pitch = 5.0;
  final box = area.getBounds();
  if (box.isEmpty) return;
  final dots = Paint()
    ..color = ink
    ..strokeCap = StrokeCap.round;
  c
    ..save()
    ..clipPath(area);
  final first = (box.top / (pitch / 2)).floor();
  for (var row = first; row * pitch / 2 <= box.bottom + 2; row++) {
    final y = row * pitch / 2;
    final depth = ((y - foot).abs() / reach).clamp(0.0, 1.0);
    final start =
        (box.left / pitch).floor() * pitch + (row.isOdd ? pitch / 2 : 0);
    c.drawPoints(PointMode.points, [
      for (var x = start + phase; x <= box.right + 2; x += pitch) Offset(x, y),
    ], dots..strokeWidth = 1.0 + 1.5 * depth);
  }
  c.restore();
}

/// A slot cut in the card for a bar's glass: faint, so the bars are what is
/// seen.
void glassSlot(Canvas c, Metal m, RRect r) {
  c
    ..drawRRect(
      r.shift(const Offset(0, 1)),
      fill(m.night ? const Color(0x0FFFFFFF) : const Color(0x80FFFFFF)),
    )
    ..drawRRect(r, fill(slotGround(m)));
  innerShadowAll(
    c,
    r,
    1.4,
    Color.fromRGBO(0, 0, 0, m.night ? 0.3 : 0.14),
    dy: 1,
  );
}

// The middle of a round glass, where it catches the light, or the lamp
// behind it shows ([lit] 1).
Color _heart(Color glass, double lit) =>
    Color.lerp(lighten(glass, 0.3), const Color(0xFFFFF3D6), 0.85 * lit)!;

// How series [i]'s glass is cast, so it is told by more than its colour:
// plain, reeded across, reeded along, beaded, or cut in squares.
({bool across, List<double> along, bool beads}) _casting(int i) =>
    switch (i % 5) {
      1 => (across: true, along: const [], beads: false),
      2 => (across: false, along: const [0.3, 0.7], beads: false),
      3 => (across: false, along: const [], beads: true),
      4 => (across: true, along: const [0.5], beads: false),
      _ => (across: false, along: const [], beads: false),
    };

// A cut in [glass], and the light on its lip.
(Paint, Paint) _castings(Color glass) => (
  Paint()
    ..strokeWidth = 1.2
    ..color = withA(darken(glass, 0.22), 0.75),
  Paint()
    ..strokeWidth = 1
    ..color = const Color(0x52FFFFFF),
);

/// A bar of coloured glass in its slot, round in section: its middle catches
/// the light. [lit] 1, the lamp behind it is on: the heart turns hot and the
/// light spills over the slot.
///
/// Each [series] has its own casting. The bar stands square on its zero line,
/// under it when it [hangs].
void glassBar(
  Canvas c,
  Metal m,
  Rect at,
  Color color, {
  int series = 0,
  double lit = 0,
  bool hangs = false,
}) {
  final end = Radius.circular(math.min(4, at.width * 0.3));
  const square = Radius.circular(0.5);
  final r = RRect.fromRectAndCorners(
    at,
    topLeft: hangs ? square : end,
    topRight: hangs ? square : end,
    bottomLeft: hangs ? end : square,
    bottomRight: hangs ? end : square,
  );
  if (lit > 0 && m.effects.lampGlow > 0) {
    c.drawRRect(
      r.inflate(1.5),
      Paint()
        ..color = withA(color, 0.8 * lit * m.effects.lampGlow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }
  final heart = _heart(color, lit);
  final edge = darken(color, 0.1 * (1 - lit));
  c.drawRRect(
    r,
    Paint()
      ..shader = LinearGradient(
        colors: [edge, color, heart, color, edge],
        stops: const [0, 0.22, 0.5, 0.78, 1],
      ).createShader(at),
  );
  if (series % 5 == 0) return;
  final cast = _casting(series);
  final (cut, lip) = _castings(color);
  c
    ..save()
    ..clipRRect(r);
  if (cast.across) {
    final pitch = (at.width * 0.42).clamp(3.5, 6.0);
    for (var d = pitch; d < at.height - 1; d += pitch) {
      final y = hangs ? at.top + d : at.bottom - d;
      c
        ..drawLine(Offset(at.left, y), Offset(at.right, y), cut)
        ..drawLine(Offset(at.left, y + 1), Offset(at.right, y + 1), lip);
    }
  }
  for (final k in cast.along) {
    final x = at.left + at.width * k;
    c
      ..drawLine(Offset(x, at.top), Offset(x, at.bottom), cut)
      ..drawLine(Offset(x + 1, at.top), Offset(x + 1, at.bottom), lip);
  }
  if (cast.beads) {
    final bead = _beadIn(at.width);
    for (var d = bead * 2.4; d < at.height; d += bead * 4) {
      _bead(
        c,
        Offset(at.center.dx, hangs ? at.top + d : at.bottom - d),
        bead,
        color,
      );
    }
  }
  c.restore();
}

double _beadIn(double width) => (width * 0.17).clamp(1.2, 2.6);

// A bead pressed into [glass]: dark, its foot catching the light.
void _bead(Canvas c, Offset o, double r, Color glass) => c
  ..drawCircle(
    o + const Offset(0, 0.8),
    r,
    Paint()..color = const Color(0x66FFFFFF),
  )
  ..drawCircle(o, r, fill(withA(darken(glass, 0.24), 0.9)));

/// A slot cut along [ring], [width] wide, for glass: from [start] round by
/// [sweep].
void arcSlot(
  Canvas c,
  Metal m,
  Rect ring,
  double width, {
  double start = 0,
  double sweep = 2 * math.pi,
}) {
  final ground = slotGround(m);
  void cut(Color color, double width, double dy) => c.drawArc(
    ring.shift(Offset(0, dy)),
    start,
    sweep,
    false,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color,
  );
  cut(m.night ? const Color(0x24FFFFFF) : const Color(0x99FFFFFF), width, 1);
  cut(darken(ground, m.night ? 0.4 : 0.2), width, 0);
  cut(ground, width - 1.6, 0.7);
}

/// A [glassBar] bent along [ring], [width] wide, from [start] round by
/// [sweep]: the same castings, and the same light behind it. [glow] is how
/// much of it spills over the slot.
void glassArc(
  Canvas c,
  Metal m,
  Rect ring,
  double width,
  Color color, {
  required double start,
  required double sweep,
  int series = 0,
  double lit = 0,
  double glow = 0,
  StrokeCap cap = StrokeCap.butt,
}) {
  final middle = ring.width / 2;
  void arc(Paint paint, [double radius = 0]) => c.drawArc(
    ring.inflate(radius),
    start,
    sweep,
    false,
    paint
      ..style = PaintingStyle.stroke
      ..strokeCap = cap,
  );
  if (glow > 0 && m.effects.lampGlow > 0) {
    arc(
      Paint()
        ..strokeWidth = width + 2
        ..color = withA(color, glow * m.effects.lampGlow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }
  final outer = middle + width / 2;
  double at(double across) => (middle + width * (across - 0.5)) / outer;
  final edge = darken(color, 0.1 * (1 - lit));
  arc(
    radial(
      ring.center,
      outer,
      [edge, color, _heart(color, lit), color, edge],
      [at(0), at(0.22), at(0.5), at(0.78), 1],
    )..strokeWidth = width,
  );
  final cast = _casting(series);
  if (cast.across) arcReeds(c, ring, width, color, start: start, sweep: sweep);
  final (cut, lip) = _castings(color);
  for (final k in cast.along) {
    arc(cut, width * (k - 0.5));
    arc(lip, width * (k - 0.5) + 1);
  }
  if (cast.beads) {
    final bead = _beadIn(width);
    final beads = math.max(1, (sweep.abs() * middle / (bead * 4)).floor());
    for (var i = 0; i < beads; i++) {
      final a = start + sweep * (i + 0.5) / beads;
      _bead(
        c,
        ring.center + Offset(math.cos(a), math.sin(a)) * middle,
        bead,
        color,
      );
    }
  }
}

/// Cuts across [glass] along [ring], as many as its middle has room for; only
/// those in the first [shown] of the [sweep] are drawn.
void arcReeds(
  Canvas c,
  Rect ring,
  double width,
  Color glass, {
  required double start,
  required double sweep,
  double shown = 1,
}) {
  final middle = ring.width / 2;
  final (cut, lip) = _castings(glass);
  final cuts = (sweep.abs() * middle / 6).floor();
  for (var i = 1; i < cuts && i / cuts < shown; i++) {
    final a = start + sweep * i / cuts;
    for (final (paint, by) in [(cut, 0.0), (lip, 1 / middle)]) {
      final out = Offset(math.cos(a + by), math.sin(a + by));
      c.drawLine(
        ring.center + out * (middle - width / 2),
        ring.center + out * (middle + width / 2),
        paint,
      );
    }
  }
}

// ---- words

/// A series' mark in a legend or a readout.
class SeriesSample extends StatelessWidget {
  /// The mark of series number [series].
  const SeriesSample(this.mark, this.series, {super.key});

  /// How the series is drawn.
  final ChartMark mark;

  /// Which series it is, from 0.
  final int series;

  @override
  Widget build(BuildContext context) {
    final size = switch (mark) {
      ChartMark.line => const Size(22, 12),
      ChartMark.area => const Size(22, 16),
      ChartMark.scatter => const Size(12, 12),
      ChartMark.bar => const Size(10, 14),
    };
    // It grows with the words beside it.
    final grown = MediaQuery.textScalerOf(context).scale(14) / 14;
    return CustomPaint(
      size: size * grown,
      painter: _SamplePainter(Metal.of(context), mark, series, size),
    );
  }
}

class _SamplePainter extends CustomPainter {
  _SamplePainter(this.m, this.mark, this.series, this.size);

  final Metal m;
  final ChartMark mark;
  final int series;

  /// Its size before it grows.
  final Size size;

  @override
  void paint(Canvas c, Size grown) {
    final s = size;
    c.scale(grown.width / s.width);
    switch (mark) {
      case ChartMark.scatter:
        c.drawPath(
          _marker(series, s.center(Offset.zero), 4),
          fill(_standing(seriesInk(m, series), m.enamel)),
        );
      case ChartMark.line || ChartMark.area:
        final filled = mark == ChartMark.area;
        final y = filled ? 4.0 : s.height / 2;
        final ink = _standing(seriesInk(m, series), m.enamel);
        if (filled) {
          halftone(
            c,
            Path()..addRect(Rect.fromLTRB(1, y, s.width - 1, s.height)),
            foot: s.height,
            reach: s.height * 1.4,
            ink: ink,
          );
        }
        c
          ..drawLine(
            Offset(1, y),
            Offset(s.width - 1, y),
            Paint()
              ..strokeWidth = 2.2
              ..strokeCap = StrokeCap.round
              ..color = ink,
          )
          ..drawPath(_marker(series, Offset(s.width / 2, y), 3.6), fill(ink));
      case ChartMark.bar:
        final r = rr(Offset.zero & s, 3);
        glassSlot(c, m, r);
        glassBar(
          c,
          m,
          r.outerRect.deflate(1.6),
          seriesGlass(m, series),
          series: series,
        );
    }
  }

  @override
  bool shouldRepaint(_SamplePainter old) =>
      old.m != m || old.mark != mark || old.series != series;
}

/// A picked value's words on a small enamel tag in a chrome rim.
class ChartTag extends StatelessWidget {
  /// A tag reading [rows] under [title].
  const ChartTag({
    super.key,
    required this.title,
    required this.rows,
    this.active,
  });

  /// What was picked: a day, a category.
  final String title;

  /// Each value's mark, name and figure; with no name, the figure stands by
  /// its mark.
  final List<(Widget, String?, String)> rows;

  /// The row of the value picked, set bolder than the others.
  final int? active;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final text = m.theme.textTheme.small.copyWith(color: m.colors.ink);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.textScalerOf(context).scale(16) * 16,
          ),
          child: CustomPaint(
            painter: _TagPainter(m),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(13, 8, 13, 9),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: text.copyWith(fontWeight: FontWeight.w600),
                    ),
                    for (final (i, (sample, label, value)) in rows.indexed)
                      Row(
                        children: [
                          sample,
                          const Gap(7),
                          if (label != null) ...[
                            Expanded(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: i == active && rows.length > 1
                                    ? text.copyWith(fontWeight: FontWeight.w600)
                                    : text.copyWith(color: m.colors.inkSoft),
                              ),
                            ),
                            const Gap(14),
                          ],
                          Text(
                            value,
                            style: text.copyWith(
                              fontWeight: FontWeight.w500,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPainter extends CustomPainter {
  _TagPainter(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, 11), 2.4);

  @override
  bool shouldRepaint(_TagPainter old) => old.m != m;
}

/// What each series is, under the card.
class ChartLegend extends StatelessWidget {
  /// The names of the series drawn as [mark].
  const ChartLegend(this.mark, this.labels, {super.key});

  /// How the series are drawn.
  final ChartMark mark;

  /// Their names, in order.
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final small = Metal.of(context).theme.textTheme.small;
    return ExcludeSemantics(
      child: Wrap(
        spacing: 18,
        runSpacing: 6,
        children: [
          for (final (i, label) in labels.indexed)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SeriesSample(mark, i),
                const Gap(7),
                Flexible(child: Text(label, style: small)),
              ],
            ),
        ],
      ),
    );
  }
}
