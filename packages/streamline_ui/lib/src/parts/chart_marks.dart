import 'dart:math' as math;
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

import '../material/arc_glow.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/touch.dart';
import '../theme/colors.dart';
import 'common.dart';

// What every chart is made of: its inks and glass, its window, its slots,
// and the tag and legend that read it.

/// How a series is drawn.
enum ChartMark {
  /// A line with a marker at each point.
  line,

  /// A line over an area of dots.
  area,

  /// Bars.
  bar,

  /// Markers only.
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

/// The colour of series [index] in [colors]: teal, then a yellow, then other
/// hues.
///
/// The accent is never one of them: it shows the picked point and the
/// highlighted bar.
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

/// The colour of series [index] in a chart at [context], made light or dark
/// enough for the surface there.
///
/// Use it for a mark elsewhere that stands for the same thing, as a project's
/// square in a list.
///
/// {@category Charts}
Color streamlineSeriesInk(BuildContext context, int index) {
  final m = Metal.of(context);
  return seriesInk(
    m,
    index,
    ground: streamlineOnEnamel(context) ? m.enamel : m.colors.page,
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
Color _series(Metal m, int i, Color ground) {
  final depths = m.night
      ? const [5.0, 10.0, 3.4, 7.0, 12.0]
      : const [5.4, 3.1, 7.6, 4.1, 6.4];
  return RawPalette.seriesColor(
    [
      for (final (k, depth) in depths.indexed)
        _toned(streamlineSeriesColor(m.colors, k), ground, depth),
    ],
    i,
    on: [ground],
    ratio: 3,
  );
}

/// The colour of series [i] on a chart's surface, or on [ground].
Color seriesInk(Metal m, int i, {Color? ground}) =>
    _series(m, i, ground ?? m.colors.dial);

/// The colour of the bars of series [i].
Color seriesGlass(Metal m, int i) => _series(m, i, slotGround(m));

/// The colour of the first series in [steps] strengths, the faintest first.
/// They differ evenly in lightness, so they can be told apart without their
/// colour.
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

/// The colour of an empty slot: the chart's surface, a little darker.
Color slotGround(Metal m) => m.night
    ? Color.lerp(m.colors.dial, m.colors.slot, 0.45)!
    : darken(m.colors.dial, 0.05);

/// The colour of the highlighted bar.
Color hotGlass(Metal m) =>
    _standing(m.night ? m.colors.litAccent : m.accent, slotGround(m));

/// The colour of a value past its limit.
Color alarmGlass(Metal m) => _standing(m.colors.error, slotGround(m));

/// The style of the numbers and names in a chart.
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

/// The outline of a marker. Each series has its own shape, so that it can be
/// told without its colour.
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

/// Draws a marker on a line, with a little space round it.
void printMarker(Canvas c, Metal m, int series, Offset at, {double r = 3.6}) {
  c
    ..drawPath(_marker(series, at, r + 2), fill(m.colors.dial))
    ..drawPath(_marker(series, at, r), fill(seriesInk(m, series)));
}

/// Draws a marker of the picked point, lit and in a chrome ring.
void litMarker(Canvas c, Metal m, int series, Offset at) {
  const r = 5.0;
  final ink = seriesInk(m, series);
  if (m.effects.lampGlow > 0) {
    softShape(
      c,
      ('marker', series % 4),
      Rect.fromCircle(center: at, radius: r + 4),
      (box) => _marker(series, box.center, box.width / 2),
      sigma: 4,
      color: withA(ink, 0.6 * m.effects.lampGlow),
    );
  }
  final rim = _marker(series, at, r + 1.8);
  c
    ..drawPath(rim, m.chromePaint(rim.getBounds()).paint)
    ..drawPath(
      _marker(series, at, r),
      radial(
        at - const Offset(1.2, 1.6),
        r * 1.7,
        [const Color(0xFFFFF3D6), ink, darken(ink, 0.08)],
        const [0, 0.62, 1],
      ).paint,
    );
}

/// Draws the box of a chart. The focus light stands along its bottom, clear of
/// the values.
void chartWindow(Canvas c, Metal m, RRect r, PV v, bool seated) {
  final face = m.window(
    c,
    r,
    PV(press: v.press, on: v.on, enabled: v.enabled, touch: v.touch),
    seated,
  );
  _footLight(c, m, face, v.focus);
}

/// Draws the round box of a chart in a chrome edge [w] wide. Its focus light is
/// as in [chartWindow].
void chartDial(Canvas c, Metal m, Rect r, double w, PV v, bool seated) {
  // Little of the foot shows under the ring, so the bezel is lit too.
  final face = m.frame(c, stadium(r), w, seated, focus: v.focus);
  c.rrect(face, Ink(m.colors.dial));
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
  // the rest: in light mode the lamp's deep core, in dark mode the accent.
  final light = m.night ? m.accent : m.focusLamp;
  final bright = m.night ? 0.55 : 0.8;
  final lamp = Rect.fromLTRB(
    face.left,
    math.max(face.top, face.bottom - 48),
    face.right,
    face.bottom,
  );
  c.rect(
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
    within: face,
  );
}

/// Draws a line through [points].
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

/// Fills [area] with rows of dots, large at [reach] from the [foot] and small
/// near it. [phase] moves them, so that those of two series don't fall on each
/// other.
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

/// Draws the faint slot of a bar.
void glassSlot(Canvas c, Metal m, RRect r) {
  c
    ..rrect(
      r.shift(const Offset(0, 1)),
      Ink(m.night ? const Color(0x0FFFFFFF) : const Color(0x80FFFFFF)),
    )
    ..rrect(r, Ink(slotGround(m)));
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

/// Draws a bar of coloured glass in its slot. [lit] is how brightly it shines.
///
/// Each [series] has its own pattern. The bar ends square at the zero line, and
/// [hangs] below it for a negative value.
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
    c.blurred(
      Outline.round(r.inflate(1.5)),
      5,
      withA(color, 0.8 * lit * m.effects.lampGlow),
    );
  }
  final heart = _heart(color, lit);
  final edge = darken(color, 0.1 * (1 - lit));
  c.rrect(
    r,
    hgrad(at, [edge, color, heart, color, edge], const [0, 0.22, 0.5, 0.78, 1]),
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
  ..disc(o, r, Ink(withA(darken(glass, 0.24), 0.9)));

/// Draws a slot along [ring], [width] wide, from [start] round by [sweep].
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

/// Draws a [glassBar] along [ring], [width] wide, from [start] round by
/// [sweep]. [glow] is how much light falls beside it.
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
    arcGlow(
      c,
      ring,
      width + 2,
      withA(color, glow * m.effects.lampGlow),
      start: start,
      sweep: sweep,
      sigma: 4,
      isRound: cap != StrokeCap.butt,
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
    ).paint..strokeWidth = width,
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

/// Draws the lines across [glass] along [ring]. Only those in the first [shown]
/// of the [sweep] are drawn.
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

/// The mark of a series in a legend or a tag.
class SeriesSample extends StatelessWidget {
  /// The mark of series [series].
  const SeriesSample(this.mark, this.series, {super.key});

  /// How the series is drawn.
  final ChartMark mark;

  /// The index of the series.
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
    return StreamlinePaint(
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

  /// The size at the normal text size.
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

/// The tag with the values of a picked point.
class ChartTag extends StatelessWidget {
  /// A tag with [rows] under [title].
  const ChartTag({
    super.key,
    required this.title,
    required this.rows,
    this.active,
  });

  /// What was picked, as a day or a category.
  final String title;

  /// The mark, name and value of each series. Without a name the value stands
  /// beside its mark.
  final List<(Widget, String?, String)> rows;

  /// The index of the picked value's row, which is bolder.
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
          child: StreamlinePaint(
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
  void paint(Canvas c, Size s) =>
      m.panel(c, rr(Offset.zero & s, m.corner(11)), 2.4);

  @override
  bool shouldRepaint(_TagPainter old) => old.m != m;
}

/// The names of the series, under the chart.
class ChartLegend extends StatelessWidget {
  /// The names of the series drawn as [mark].
  const ChartLegend(this.mark, this.labels, {super.key});

  /// How the series are drawn.
  final ChartMark mark;

  /// The names, in order.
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
