/// Claymorphism's line, area, bar and pie charts, and its sparkline.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'display.dart' show ClayDisclosure;
import 'fonts.dart';
import 'lists.dart' show ClayGroove;
import 'shared/slices.dart';
import 'shared/sprites.dart' show clayAddShape;
import 'shared/volume.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/corners.dart';

/// A series of a chart: a name and its values.
typedef ClayChartSeries = RawChartSeries;

/// One point of a series: an x value and a y value, which is null where it is
/// missing.
typedef ClayChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
typedef ClayChartXAxis = RawChartXAxis;

/// A slice of a [ClayPieChart].
typedef ClayPieSlice = RawPieSlice;

/// The colours of a chart after the accent colour, in order.
const _pastels = [
  ClayTint.sky,
  ClayTint.mint,
  ClayTint.lilac,
  ClayTint.butter,
  ClayTint.rose,
  ClayTint.peach,
];

/// The colour of slice or bar number [i] in a chart: first the accent colour,
/// and then the pastel colours, in the same strength. One that is like another
/// is darker or lighter.
Color claySliceColor(ClayColors c, int i) => _apart(c, i, _sliceColor);

/// The colour of line number [i] in a chart: first the accent colour, and then
/// the pastel colours.
Color claySeriesColor(ClayColors c, int i) => _apart(c, i, _lineColor);

Color _apart(ClayColors c, int i, Color Function(ClayColors c, int i) of) =>
    RawPalette.seriesColor(
      [for (var k = 0; k <= _pastels.length; k++) of(c, k)],
      i,
      on: [c.clay],
      ratio: 3,
    );

Color _sliceColor(ClayColors c, int i) {
  if (c.brightness != Brightness.dark) return _dayColor(c, i);
  if (i == 0) return _nightAccent(c);
  final hsl = HSLColor.fromColor(c.tint(_pastels[(i - 1) % _pastels.length]));
  return hsl.withSaturation(0.5).withLightness(0.70).toColor();
}

Color _lineColor(ClayColors c, int i) {
  if (c.brightness != Brightness.dark) return _dayColor(c, i);
  if (i == 0) return _nightAccent(c);
  final pastel = HSLColor.fromColor(_sliceColor(c, i));
  return pastel.withSaturation(math.min(pastel.saturation, 0.42)).toColor();
}

// The accent in dark mode, as given.
Color _nightAccent(ClayColors c) => c.accent;

/// The colour of series number [i] in light mode: the accent colour, or a
/// pastel colour with the lightness and strength of the accent colour.
Color _dayColor(ClayColors c, int i) {
  if (i == 0) return c.accent;
  final accent = _okLch(c.accent);
  final hue = _okLch(c.tint(_pastels[(i - 1) % _pastels.length])).hue;
  return _oklch(accent.lightness, accent.chroma, hue);
}

double _toLinear(double v) =>
    v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

double _fromLinear(double v) => v <= 0.0031308
    ? 12.92 * v
    : 1.055 * math.pow(v, 1 / 2.4).toDouble() - 0.055;

double _cbrt(double v) =>
    v < 0 ? -math.pow(-v, 1 / 3).toDouble() : math.pow(v, 1 / 3).toDouble();

/// The colour [color] as lightness, chroma and hue in OKLCH.
({double lightness, double chroma, double hue}) _okLch(Color color) {
  final r = _toLinear(color.r);
  final g = _toLinear(color.g);
  final b = _toLinear(color.b);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  final ok = (
    l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
  return (
    lightness: ok.l,
    chroma: math.sqrt(ok.a * ok.a + ok.b * ok.b),
    hue: math.atan2(ok.b, ok.a),
  );
}

/// The colour with [lightness], [chroma] and [hue] in OKLCH. Its chroma gets
/// smaller if a screen can't show it.
Color _oklch(double lightness, double chroma, double hue) {
  for (var k = chroma; ; k = math.max(0, k - 0.002)) {
    final a = k * math.cos(hue);
    final b = k * math.sin(hue);
    final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
    final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
    final s = math.pow(lightness - 0.0894841775 * a - 1.2914855480 * b, 3);
    final rgb = [
      4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
      -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
      -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
    ];
    if (k == 0 || rgb.every((v) => v >= -1e-4 && v <= 1 + 1e-4)) {
      int byte(double v) => (_fromLinear(v.clamp(0.0, 1.0)) * 255).round();
      return Color.fromARGB(255, byte(rgb[0]), byte(rgb[1]), byte(rgb[2]));
    }
  }
}

/// The colours of [count] series; the first one is the `backgroundColor` of the
/// style, if it has one. [pastel] uses the colours for bars and slices.
List<Color> _palette(
  ClayColors c,
  RawStyleOf layered,
  int count, {
  bool pastel = false,
}) => [
  for (var i = 0; i < count; i++)
    i == 0 && layered.backgroundColor != null
        ? layered.backgroundColor!
        : (pastel ? claySliceColor(c, i) : claySeriesColor(c, i)),
];

/// A smooth curve through [p] that never goes higher or lower than the values.
Path _smooth(List<Offset> p) {
  final path = Path()..moveTo(p.first.dx, p.first.dy);
  final n = p.length;
  if (n == 1) return path;
  if (n == 2) return path..lineTo(p[1].dx, p[1].dy);
  final d = [
    for (var i = 0; i < n - 1; i++)
      p[i + 1].dx == p[i].dx
          ? 0.0
          : (p[i + 1].dy - p[i].dy) / (p[i + 1].dx - p[i].dx),
  ];
  final m = List<double>.filled(n, 0);
  m[0] = d[0];
  m[n - 1] = d[n - 2];
  for (var i = 1; i < n - 1; i++) {
    m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
  }
  for (var i = 0; i < n - 1; i++) {
    if (d[i] == 0) {
      m[i] = 0;
      m[i + 1] = 0;
      continue;
    }
    final a = m[i] / d[i];
    final b = m[i + 1] / d[i];
    final s = a * a + b * b;
    if (s > 9) {
      final t = 3 / math.sqrt(s);
      m[i] = t * a * d[i];
      m[i + 1] = t * b * d[i];
    }
  }
  for (var i = 0; i < n - 1; i++) {
    final dx = (p[i + 1].dx - p[i].dx) / 3;
    path.cubicTo(
      p[i].dx + dx,
      p[i].dy + m[i] * dx,
      p[i + 1].dx - dx,
      p[i + 1].dy - m[i + 1] * dx,
      p[i + 1].dx,
      p[i + 1].dy,
    );
  }
  return path;
}

/// The lines of [s], one for each run without a missing value.
List<List<Offset>> _runs(RawChartDetails d, RawChartSeries s) {
  final runs = <List<Offset>>[];
  var run = <Offset>[];
  for (final p in s.points) {
    if (p.y == null) {
      if (run.isNotEmpty) runs.add(run);
      run = <Offset>[];
    } else {
      run.add(Offset(d.x.map(p.x), d.y.map(p.y!)));
    }
  }
  if (run.isNotEmpty) runs.add(run);
  return runs;
}

/// Draws a thick, rounded line along [path], with its shadow.
void _coil(
  Canvas canvas,
  ClayColors c,
  Path path,
  Color color,
  double width, {
  double depth = 1,
  List<BoxShadow>? shadows,
}) {
  final shade = c.shadeOf(color);
  final night = c.brightness == Brightness.dark;
  // Its shadow, or the style's in its place; its light and shade by the
  // style's depth.
  final casts = <(Offset, Color, double)>[
    if (shadows == null)
      (
        Offset(0, width * 0.7),
        shade.withValues(alpha: math.min(1.0, 0.32 * depth)),
        width * 0.7,
      )
    else
      for (final s in shadows) (s.offset, s.color, s.blurSigma),
  ];
  for (final (offset, colour, blur) in casts) {
    canvas.drawPath(
      path.shift(offset),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width + 1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = colour
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }
  canvas
    ..drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    )
    ..drawPath(
      path.shift(Offset(0, -width * 0.22)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.34
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Color.lerp(
          color,
          const Color(0xFFFFFFFF),
          0.55,
        )!.withValues(alpha: math.min(1.0, 0.6 * depth)),
    )
    ..drawPath(
      path.shift(Offset(0, width * 0.24)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 0.3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = shade.withValues(
          alpha: math.min(1.0, (night ? 0.5 : 0.32) * depth),
        ),
    );
}

/// Draws a small raised dot at [at], in the colour [ring].
void _ball(Canvas canvas, ClayColors c, Offset at, Color ring, double r) {
  paintSoftShadow(
    canvas,
    RRect.fromRectXY(Rect.fromCircle(center: at, radius: r + 1), r + 1, r + 1),
    color: c.shadeOf(ring).withValues(alpha: 0.4),
    sigma: r * 0.5,
    offset: Offset(0, r * 0.35),
  );
  canvas
    ..drawCircle(at, r, Paint()..color = ring)
    ..drawCircle(at, r * 0.55, Paint()..color = c.risen);
}

/// How much larger a mark gets with the keyboard focus than under the mouse.
const double _keysPuff = 1.3;

/// The picked point; when none is and the chart has the focus, the first one.
RawChartPointRef? _keysAt(RawChartDetails d) =>
    d.active ??
    (d.states.contains(WidgetState.focused) &&
            d.series.isNotEmpty &&
            d.series.first.points.isNotEmpty
        ? const RawChartPointRef(0, 0)
        : null);

TextPainter _label(String text, TextStyle style, TextDirection direction) =>
    TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      maxLines: 1,
    )..layout();

/// Paints the grid and the labels of both axes.
abstract class _AxesPainter extends CustomPainter {
  _AxesPainter({
    required this.details,
    required this.colors,
    required this.labelStyle,
    required this.direction,
  });

  final RawChartDetails details;
  final ClayColors colors;
  final TextStyle labelStyle;
  final TextDirection direction;

  void paintAxes(Canvas canvas) {
    final d = details;
    final c = colors;
    final plot = d.plotArea;
    final rtl = direction == TextDirection.rtl;
    final dark = c.shadeOf(c.clay).withValues(alpha: 0.16);
    // In dark mode the lit edge is a whisper: a bright line would read as a
    // rule.
    final lit = c.light.withValues(
      alpha: c.brightness == Brightness.dark ? 0.08 : 0.7,
    );
    // A value's name every step, or every second or third step where a line
    // of words is taller than that.
    final ticks = d.yTicks;
    final line = labelStyle.fontSize! * (labelStyle.height ?? 1.3);
    final every = ticks.length < 2
        ? 1
        : math.max(
            1,
            (line / math.max(1, (ticks[1].position - ticks[0].position).abs()))
                .ceil(),
          );
    for (final (i, tick) in ticks.indexed) {
      final y = tick.position.roundToDouble() + 0.5;
      canvas
        ..drawLine(
          Offset(plot.left, y),
          Offset(plot.right, y),
          Paint()
            ..color = dark
            ..strokeWidth = 1,
        )
        ..drawLine(
          Offset(plot.left, y + 1),
          Offset(plot.right, y + 1),
          Paint()
            ..color = lit
            ..strokeWidth = 1,
        );
      if (i % every != 0) continue;
      final words = _label(tick.label, labelStyle, direction);
      final x = rtl ? plot.right + 8 : plot.left - 8 - words.width;
      words
        ..paint(canvas, Offset(x, y - words.height / 2))
        ..dispose();
    }
    final xs = d.xTicks;
    // The x words: every tick's, or every second's, every third's..., the least
    // even step at which no two touch.
    final xWords = [
      for (final tick in xs) _label(tick.label, labelStyle, direction),
    ];
    final lefts = [
      for (final (i, tick) in xs.indexed)
        (tick.position - xWords[i].width / 2)
            .clamp(0.0, math.max(0.0, d.size.width - xWords[i].width))
            .toDouble(),
    ];
    final step = RawScaleTick.labelStep([
      for (final (i, left) in lefts.indexed) (left, left + xWords[i].width),
    ], gap: 8);
    for (final (i, words) in xWords.indexed) {
      if (i % step == 0) {
        words.paint(canvas, Offset(lefts[i], plot.bottom + 8));
      }
      words.dispose();
    }
  }

  @override
  bool shouldRepaint(_AxesPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.labelStyle != labelStyle ||
      old.direction != direction;
}

class _LinePainter extends _AxesPainter {
  _LinePainter({
    required super.details,
    required super.colors,
    required super.labelStyle,
    required super.direction,
    required this.palette,
    required this.filled,
    this.relief = 1,
    this.shadows,
  });

  final List<Color> palette;
  final bool filled;

  // The style's depth (the lines' and slabs' light and shade) and its
  // shadows in place of the lines'.
  final double relief;
  final List<BoxShadow>? shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    paintAxes(canvas);
    final plot = d.plotArea;
    final base = d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
    final a = _keysAt(d);
    if (a != null) {
      final x = d.positionOf(a).dx;
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        Paint()
          ..color = c.text.withValues(alpha: 0.14)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
    if (filled) {
      // Under each line a slab of its pastel clay laid on the floor, its
      // feet rounded: lit inside its top-leading edge, shaded inside its
      // bottom-trailing one. In dark mode the clay lifted toward the light and
      // barely warmed (the line's colour mixed into dark mode's clay turns to
      // brick). Every series' slab first, so every line lies over them.
      final night = c.brightness == Brightness.dark;
      for (final (i, s) in d.series.indexed) {
        final slab = night
            ? Color.lerp(c.risen, palette[i], 0.16)!
            : Color.lerp(palette[i], c.clay, 0.6)!;
        for (final run in _runs(d, s)) {
          if (run.length < 2) continue;
          final first = run.first;
          final last = run.last;
          final foot = math.max(
            0.0,
            [
              12.0,
              (base - first.dy).abs() / 2,
              (base - last.dy).abs() / 2,
              (last.dx - first.dx).abs() / 4,
            ].reduce(math.min),
          );
          final way = last.dx >= first.dx ? 1.0 : -1.0;
          final up = base >= first.dy ? 1.0 : -1.0;
          final area = _smooth(run)
            ..lineTo(last.dx, base - up * foot)
            ..quadraticBezierTo(last.dx, base, last.dx - way * foot, base)
            ..lineTo(first.dx + way * foot, base)
            ..quadraticBezierTo(first.dx, base, first.dx, base - up * foot)
            ..close();
          clayPaintVolume(
            canvas,
            area,
            colors: c,
            color: slab,
            side: 48,
            mirrored: direction == TextDirection.rtl,
            depth: relief,
          );
        }
      }
    }
    for (final (i, s) in d.series.indexed) {
      final color = palette[i];
      for (final run in _runs(d, s)) {
        if (run.length == 1) {
          _ball(canvas, c, run.first, color, 4);
        } else {
          _coil(
            canvas,
            c,
            _smooth(run),
            color,
            4,
            depth: relief,
            shadows: shadows,
          );
        }
      }
    }
    if (a != null) {
      for (final (i, s) in d.series.indexed) {
        if (a.index >= s.points.length || s.points[a.index].y == null) {
          continue;
        }
        final at = d.positionOf(RawChartPointRef(i, a.index));
        final keys = d.states.contains(WidgetState.focused);
        _ball(
          canvas,
          c,
          at,
          palette[i],
          i == a.series ? (keys ? 7 * _keysPuff : 7) : 5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      super.shouldRepaint(old) ||
      !listEquals(old.palette, palette) ||
      old.filled != filled ||
      old.relief != relief ||
      !listEquals(old.shadows, shadows);
}

/// The place of each bar in [d]: the bars of a category side by side, each at
/// most 56 wide.
List<({int series, int index, Rect rect})> _bars(
  RawChartDetails d,
  TextDirection direction,
) {
  final band = d.x as RawBandScale;
  final base = d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
  final n = math.max(1, d.series.length);
  final inner = n > 1 ? 4.0 : 0.0;
  final w = math.min(
    56.0,
    math.max(2.0, (band.bandwidth - inner * (n - 1)) / n),
  );
  final group = w * n + inner * (n - 1);
  final rtl = direction == TextDirection.rtl;
  final bars = <({int series, int index, Rect rect})>[];
  for (final (i, s) in d.series.indexed) {
    for (final (j, p) in s.points.indexed) {
      if (p.y == null) continue;
      final slot = rtl ? n - 1 - i : i;
      final left = band.map(p.x) - group / 2 + slot * (w + inner);
      final top = d.y.map(p.y!);
      bars.add((
        series: i,
        index: j,
        rect: Rect.fromLTRB(
          left,
          math.min(top, base),
          left + w,
          math.max(top, base),
        ),
      ));
    }
  }
  return bars;
}

/// Paints the background of a bar chart: the picked category, the grid and the
/// labels.
class _BarPainter extends _AxesPainter {
  _BarPainter({
    required super.details,
    required super.colors,
    required super.labelStyle,
    required super.direction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final band = d.x as RawBandScale;
    final plot = d.plotArea;
    final a = _keysAt(d);
    if (a != null) {
      // The picked band: a soft dent pressed into the ground, the bars
      // standing in it.
      final x = band.map(a.index.toDouble());
      final r = math.min(12.0, band.step.abs() / 2);
      final dent = Rect.fromLTRB(
        x - band.step.abs() / 2 + 2,
        plot.top,
        x + band.step.abs() / 2 - 2,
        plot.bottom,
      );
      final shape = Path();
      clayAddShape(shape, dent, r);
      clayPaintWell(
        canvas,
        shape,
        colors: c,
        side: dent.shortestSide,
        mirrored: direction == TextDirection.rtl,
      );
    }
    paintAxes(canvas);
  }
}

/// Places the value above the picked cell, or below when there is no room, and
/// away from the finger.
class _ReadoutLayout extends SingleChildLayoutDelegate {
  _ReadoutLayout(this.anchor, this.gap);

  final Offset anchor;
  final double gap;

  // As tall as its words: in a short chart it runs past the plot.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (anchor.dx - child.width / 2)
        .clamp(0.0, math.max(0.0, size.width - child.width))
        .toDouble();
    var y = anchor.dy - gap - child.height;
    if (y < 0) y = anchor.dy + gap;
    return Offset(
      x,
      y.clamp(0.0, math.max(0.0, size.height - child.height)).toDouble(),
    );
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) =>
      old.anchor != anchor || old.gap != gap;
}

/// Shows the picked values above the chart. A screen reader gets them from the
/// chart itself.
class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.rows});

  final String title;
  final List<(Color, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final ink = c.onColor(c.inverse);
    final text = theme.textTheme.caption.copyWith(color: ink);
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 220),
        child: ClaySurface(
          decoration: ClaySurfaceDecoration.raised(
            c,
            color: c.inverse,
            radius: theme.shapeScheme.corners.small + 3,
          ).copyWith(elevation: 0.8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpacing.medium,
              vertical: ClaySpacing.small,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.copyWith(
                    fontWeight: FontWeight.w600,
                    fontVariations: clayWeight(FontWeight.w600),
                  ),
                ),
                for (final (color, name, value) in rows)
                  Padding(
                    padding: const EdgeInsets.only(top: ClaySpacing.hairline),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: ShapeDecoration(
                            shape: const CircleBorder(),
                            color: color,
                          ),
                        ),
                        const SizedBox(width: ClaySpacing.small),
                        Flexible(
                          child: Text(
                            '$name  $value',
                            style: text.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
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

/// The names of the series below a chart, each with a dot in its colour.
class _Legend extends StatelessWidget {
  const _Legend({required this.entries});

  final List<(Color, String)> entries;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    return ExcludeSemantics(
      child: Wrap(
        spacing: ClaySpacing.regular,
        runSpacing: ClaySpacing.small,
        children: [
          for (final (color, name) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 12,
                  child: ClaySurface(
                    decoration: ClaySurfaceDecoration.raised(
                      c,
                      color: color,
                      radius: theme.shapeScheme.corners.extraSmall,
                    ).copyWith(elevation: 0.5),
                  ),
                ),
                const SizedBox(width: ClaySpacing.small),
                Flexible(child: Text(name, style: theme.textTheme.secondary)),
              ],
            ),
        ],
      ),
    );
  }
}

/// The x value at [index] as a text, as the axis shows it.
String _xWords(
  RawWidgetsLocalizations l,
  ClayChartXAxis axis,
  double x,
  List<String>? categories,
  String Function(double)? format,
) {
  if (format != null) return format(x);
  switch (axis) {
    case RawChartXAxis.band:
      final i = x.round();
      return categories != null && i >= 0 && i < categories.length
          ? categories[i]
          : l.formatDecimal(i + 1.0);
    case RawChartXAxis.time:
      return l.formatFullDate(DateTime.fromMillisecondsSinceEpoch(x.round()));
    case RawChartXAxis.linear:
      return l.formatDecimal(x);
  }
}

/// A chart with its values as a table below. A screen reader's "Show data
/// table" opens it, and with [toggle] so does a section below the chart.
class _WithTable extends StatefulWidget {
  const _WithTable({
    required this.chart,
    required this.table,
    required this.toggle,
    this.height = 0,
  });

  final Widget Function(VoidCallback showTable) chart;
  final Widget Function() table;
  final bool toggle;

  // The height of the plot, which gives way in a short box; 0 for a pie.
  final double height;

  @override
  State<_WithTable> createState() => _WithTableState();
}

class _WithTableState extends State<_WithTable> {
  var _open = false;

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(() => setState(() => _open = true))),
        if (widget.toggle || _open) ...[
          const SizedBox(height: ClaySpacing.medium),
          ClayDisclosure(
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            expanded: _open,
            onExpansionChanged: (open) => setState(() => _open = open),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: widget.table(),
            ),
          ),
        ],
      ],
    ),
  );
}

/// A cell of a chart's table.
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = ClayTheme.of(context);
  final c = theme.colors;
  final t = theme.textTheme;
  final numeric = cell.column > 0;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpacing.small,
          vertical: ClaySpacing.small,
        ),
        child: Text(
          cell.text,
          textAlign: numeric ? TextAlign.end : TextAlign.start,
          style: cell.isHeader
              ? t.label.copyWith(color: c.textSecondary)
              : t.body.copyWith(
                  color: c.text,
                  fontFeatures: numeric
                      ? const [FontFeature.tabularFigures()]
                      : null,
                ),
        ),
      ),
      const ClayGroove(),
    ],
  );
}

/// A chart with two axes, the values of the picked point and the names of the
/// series.
class _Cartesian extends StatelessWidget {
  const _Cartesian({
    required this.series,
    required this.semanticLabel,
    required this.xAxis,
    required this.categories,
    required this.formatX,
    required this.formatY,
    required this.height,
    required this.palette,
    required this.labelColor,
    required this.paint,
    required this.layered,
    this.marks,
    this.yIncludesZero = true,
    this.semanticSummary,
    this.onActivePointChanged,
    this.showTableToggle = false,
    this.labelHeader,
  });

  final List<ClayChartSeries> series;
  final String semanticLabel;
  final ClayChartXAxis xAxis;
  final List<String>? categories;
  final String Function(double)? formatX;
  final String Function(double)? formatY;
  final double height;
  final List<Color> palette;
  final Color? labelColor;

  // The chart's style: its sizes, its padding and its words' style.
  final RawStyleOf layered;
  final CustomPainter Function(
    RawChartDetails details,
    TextStyle labels,
    TextDirection direction,
  )
  paint;
  final List<Widget> Function(RawChartDetails details)? marks;
  final bool yIncludesZero;
  final String? semanticSummary;
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;
  final bool showTableToggle;
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _WithTable(
    height: layered.sizeOf(Size(double.infinity, height)).height,
    toggle: showTableToggle,
    table: () => RawChartTable(
      series: series,
      xAxis: xAxis,
      categories: categories,
      formatX: formatX,
      formatY: formatY,
      xHeader: labelHeader ?? '',
      semanticLabel: semanticLabel,
      cellBuilder: _tableCell,
    ),
    chart: (showTable) => _chart(context, showTable),
  );

  Widget _chart(BuildContext context, VoidCallback showTable) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final words = theme.textTheme.caption
        .copyWith(
          color: labelColor ?? c.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(layered.textStyle);
    // The axes' words at the reader's text size, and the room they take.
    final labels = words.copyWith(
      fontSize: MediaQuery.textScalerOf(context).scale(words.fontSize!),
    );
    final grown = math.max(
      0.0,
      (labels.fontSize! - words.fontSize!) * (words.height ?? 1.3),
    );
    final size = layered.sizeOf(Size(double.infinity, height));
    final room =
        (layered.padding(direction) ??
                const EdgeInsetsDirectional.fromSTEB(
                  ClaySpacing.huge,
                  ClaySpacing.medium,
                  ClaySpacing.medium,
                  ClaySpacing.extraLarge,
                ))
            .resolve(direction) +
        EdgeInsets.only(top: grown / 2, bottom: grown);
    final chart = SizedBox(
      width: size.width.isFinite ? size.width : null,
      height: size.height,
      child: RawChart(
        motion: RawMotion.spring(
          dampingRatio: 1,
          stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
        ),
        onShowTable: showTable,
        series: series,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        xAxis: xAxis,
        categories: categories,
        formatX: formatX,
        formatY: formatY,
        yIncludesZero: yIncludesZero,
        onActivePointChanged: onActivePointChanged,
        padding: room,
        // Values wider than the padding's room take what more they need.
        yLabelGutter: (ticks) => math.max(
          0,
          RawScaleTick.widestLabel(
                ticks,
                style: labels,
                textDirection: direction,
              ) +
              8 -
              (direction == TextDirection.rtl ? room.right : room.left),
        ),
        builder: (context, d) {
          final a = _keysAt(d);
          final at = a == null ? null : d.positionOf(a);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(size: d.size, painter: paint(d, labels, direction)),
              ...?marks?.call(d),
              if (a != null && at != null)
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _ReadoutLayout(
                      at,
                      d.activeBy == PointerDeviceKind.touch ? 40 : 14,
                    ),
                    child: _Readout(
                      title: _xWords(
                        l,
                        xAxis,
                        d.series[a.series].points[a.index].x,
                        categories,
                        formatX,
                      ),
                      rows: [
                        for (final (i, s) in d.series.indexed)
                          if (a.index < s.points.length &&
                              s.points[a.index].y != null)
                            (
                              palette[i],
                              s.label,
                              formatY?.call(s.points[a.index].y!) ??
                                  l.formatDecimal(s.points[a.index].y!),
                            ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    if (series.length < 2) return chart;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: chart),
        const SizedBox(height: ClaySpacing.medium),
        _Legend(
          entries: [for (final (i, s) in series.indexed) (palette[i], s.label)],
        ),
      ],
    );
  }
}

/// A line chart. The pointer, a finger or the arrow keys pick a point and show
/// the values there. If there are several series, their names are below the
/// chart.
///
/// ```dart
/// ClayLineChart(semanticLabel: 'Glasses a day', series: const [ClayChartSeries(label: 'Glasses', points: [ClayChartPoint(0, 5), ClayChartPoint(1, 7), ClayChartPoint(2, 6)])])
/// ```
class ClayLineChart extends StatelessWidget {
  /// A line chart of [series].
  const ClayLineChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.xAxis = RawChartXAxis.linear,
    this.categories,
    this.formatX,
    this.formatY,
    this.yIncludesZero = false,
    this.height = 220,
    this.semanticSummary,
    this.onActivePointChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The series, drawn on the same scale.
  final List<ClayChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// What the x values are.
  final ClayChartXAxis xAxis;

  /// The names of the categories, for [ClayChartXAxis.band].
  final List<String>? categories;

  /// Writes an x value; null writes a number or a date in the user's language.
  final String Function(double value)? formatX;

  /// Writes a value; null writes the number in the user's language.
  final String Function(double value)? formatY;

  /// Whether the y scale starts at zero.
  final bool yIncludesZero;

  /// The height of the chart without its labels.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// The style; it overrides [ClayThemeData.lineChartStyle]. `backgroundColor`
  /// is the colour of the first series, and `foregroundColor` that of the
  /// labels.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => _line(
    context,
    filled: false,
    themeStyle: ClayTheme.of(context).lineChartStyle,
  );

  Widget _line(
    BuildContext context, {
    required bool filled,
    required ClayStyle? themeStyle,
  }) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, themeStyle], const {});
    final palette = _palette(c, layered, series.length);
    return _Cartesian(
      layered: layered,
      series: series,
      semanticLabel: semanticLabel,
      semanticSummary: semanticSummary,
      xAxis: xAxis,
      categories: categories,
      formatX: formatX,
      formatY: formatY,
      height: height,
      palette: palette,
      labelColor: layered.foregroundColor,
      yIncludesZero: yIncludesZero,
      onActivePointChanged: onActivePointChanged,
      showTableToggle: showTableToggle,
      labelHeader: labelHeader,
      paint: (d, labels, direction) => _LinePainter(
        details: d,
        colors: c,
        labelStyle: labels,
        direction: direction,
        palette: palette,
        filled: filled,
        relief: layered.depth ?? 1,
        shadows: layered.shadows,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(EnumProperty<ClayChartXAxis>('xAxis', xAxis));
  }
}

/// An area chart: a line chart with the area below each line filled. The y
/// scale starts at zero.
///
/// ```dart
/// ClayAreaChart(semanticLabel: 'Minutes read', series: const [ClayChartSeries(label: 'Minutes', points: [ClayChartPoint(0, 12), ClayChartPoint(1, 20), ClayChartPoint(2, 15)])])
/// ```
class ClayAreaChart extends ClayLineChart {
  /// An area chart of [series].
  const ClayAreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.xAxis,
    super.categories,
    super.formatX,
    super.formatY,
    super.height,
    super.semanticSummary,
    super.onActivePointChanged,
    super.style,
    super.showTableToggle,
    super.labelHeader,
  }) : super(yIncludesZero: true);

  @override
  Widget build(BuildContext context) => _line(
    context,
    filled: true,
    themeStyle: ClayTheme.of(context).areaChartStyle,
  );
}

/// A bar chart, with the bars of all series side by side in each category. The
/// pointer, a finger or the arrow keys pick a category and show its values.
///
/// ```dart
/// ClayBarChart(semanticLabel: 'Habits kept this week', categories: const ['Mon', 'Tue', 'Wed'], series: const [ClayChartSeries(label: 'Kept', points: [ClayChartPoint(0, 4), ClayChartPoint(1, 5), ClayChartPoint(2, 3)])])
/// ```
class ClayBarChart extends StatelessWidget {
  /// A bar chart of [series] with the names in [categories].
  const ClayBarChart({
    super.key,
    required this.series,
    required this.categories,
    required this.semanticLabel,
    this.formatY,
    this.height = 220,
    this.semanticSummary,
    this.onActivePointChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The series. The x value of a point is the index of its category.
  final List<ClayChartSeries> series;

  /// The names of the categories, in order.
  final List<String> categories;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value; null writes the number in the user's language.
  final String Function(double value)? formatY;

  /// The height of the chart without its labels.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked bar, or with null when none is picked any more.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// The style; it overrides [ClayThemeData.barChartStyle]. `backgroundColor`
  /// is the colour of the first series, and `foregroundColor` that of the
  /// labels.
  ///
  /// Doesn't use `iconSize`.
  final ClayStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.barChartStyle], const {});
    final palette = _palette(c, layered, series.length, pastel: true);
    return _Cartesian(
      layered: layered,
      series: series,
      semanticLabel: semanticLabel,
      semanticSummary: semanticSummary,
      xAxis: RawChartXAxis.band,
      categories: categories,
      formatX: null,
      formatY: formatY,
      height: height,
      palette: palette,
      labelColor: layered.foregroundColor,
      onActivePointChanged: onActivePointChanged,
      showTableToggle: showTableToggle,
      labelHeader: labelHeader,
      paint: (d, labels, direction) => _BarPainter(
        details: d,
        colors: c,
        labelStyle: labels,
        direction: direction,
      ),
      // Each bar a raised pill of clay, lit and shaded as every Clay part
      // is; the picked category's bars rise a little.
      marks: (d) => [
        for (final bar in _bars(d, Directionality.of(context)))
          if (bar.rect.height >= 0.5)
            Positioned.fromRect(
              // The bar the keys are on puffs: fuller by 2 each side and 3
              // taller, its foot on the floor, as it rises.
              rect:
                  d.states.contains(WidgetState.focused) &&
                      _keysAt(d)?.index == bar.index
                  ? Rect.fromLTRB(
                      bar.rect.left - 2,
                      bar.rect.top - 3,
                      bar.rect.right + 2,
                      bar.rect.bottom,
                    )
                  : bar.rect,
              child: IgnorePointer(
                // Each bar in the style's outline, line, depth and shadows.
                child: AnimatedClaySurface(
                  decoration: clayStyledDecoration(
                    ClaySurfaceDecoration.raised(
                      c,
                      color: palette[bar.series],
                      radius: math.min(
                        12,
                        math.min(bar.rect.width, bar.rect.height) / 2,
                      ),
                    ).copyWith(elevation: 0.7),
                    theme,
                    layered,
                    RawCorner.medium,
                  ).copyWith(lift: _keysAt(d)?.index == bar.index ? 1 : 0),
                ),
              ),
            ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('categories', categories.length));
  }
}

/// How far the picked slice moves out of the ring.
const double _donutPush = 5;

/// Draws the slices round the hole. The picked one moves out a little.
class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.details,
    required this.colors,
    required this.palette,
    required this.lift,
    required this.mirrored,
    this.relief = 1,
    this.shadows,
    this.side,
  });

  // The style's depth, its shadows in place of the pieces' and its line
  // round each piece.
  final double relief;
  final List<BoxShadow>? shadows;
  final BorderSide? side;

  final RawPieChartDetails details;
  final ClayColors colors;
  final List<Color> palette;

  /// How far each slice is out, from 0 to 1.
  final List<double> lift;
  final bool mirrored;

  /// The outer radius of the ring. It leaves space for a slice to move out, and
  /// for the shadow.
  static double outerOf(RawPieChartDetails d) => math.max(0, d.radius - 8);

  /// The inner radius of the ring.
  static double innerOf(RawPieChartDetails d) => d.holeRadius > 0
      ? math.min(d.holeRadius, outerOf(d) - 1)
      : math.min(6, outerOf(d) / 8);

  /// The radius of the recessed surface in the hole; null if the hole is too
  /// small.
  static double? wellOf(RawPieChartDetails d) {
    if (d.holeRadius <= 0) return null;
    final r = innerOf(d) - 7;
    return r >= 8 ? r : null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final outer = outerOf(d);
    final inner = innerOf(d);
    final band = outer - inner;
    if (band <= 0) return;
    final well = wellOf(d);
    if (well != null) {
      clayPaintWell(
        canvas,
        Path()..addOval(Rect.fromCircle(center: d.centre, radius: well)),
        colors: c,
        side: well * 2,
        mirrored: mirrored,
      );
    }
    final shapes = claySliceShapes(
      [for (final s in d.slices) s.value],
      outer: outer,
      inner: inner,
      mirrored: mirrored,
    );
    final pieces = <(Path, Color, double)>[];
    for (final (i, shape) in shapes.indexed) {
      if (shape == null) continue;
      final up = i < lift.length ? lift[i] : 0.0;
      final at =
          d.centre +
          Offset(math.cos(shape.mid), math.sin(shape.mid)) * _donutPush * up;
      final path = shape.path(at, outer, inner);
      pieces.add((path, palette[i % palette.length], up));
    }
    // Every shadow first, so none lies over a neighbouring piece.
    for (final (path, color, up) in pieces) {
      clayPaintDrop(
        canvas,
        path,
        colors: c,
        color: color,
        side: band,
        lift: up,
        depth: relief,
        shadows: shadows,
      );
    }
    final line = side;
    for (final (path, color, _) in pieces) {
      clayPaintVolume(
        canvas,
        path,
        colors: c,
        color: color,
        side: band,
        mirrored: mirrored,
        depth: relief,
      );
      if (line != null && line.style != BorderStyle.none && line.width > 0) {
        canvas.drawPath(path, line.toPaint());
      }
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.mirrored != mirrored ||
      old.relief != relief ||
      old.side != side ||
      !listEquals(old.shadows, shadows) ||
      !listEquals(old.palette, palette) ||
      !listEquals(old.lift, lift);
}

/// Draws the ring and moves the picked slice out and back.
class _Donut extends StatefulWidget {
  const _Donut({
    required this.details,
    required this.colors,
    required this.palette,
    required this.layered,
  });

  final RawPieChartDetails details;
  final ClayColors colors;
  final List<Color> palette;

  // The chart's style: the pieces' depth, shadows and line.
  final RawStyleOf layered;

  @override
  State<_Donut> createState() => _DonutState();
}

class _DonutState extends State<_Donut> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, value: 1)
    ..addListener(() => setState(() {}));
  late int? _active = _picked(widget.details);

  // The piece the keys are on lifts as a picked one does, and higher: the
  // pick, or before their first arrow the first piece.
  static int? _picked(RawPieChartDetails d) =>
      d.active ?? (d.states.contains(WidgetState.focused) ? 0 : null);
  List<double> _from = const [];

  double _lift(int i) {
    final keys = widget.details.states.contains(WidgetState.focused);
    final to = i == _active ? (keys ? _keysPuff : 1.0) : 0.0;
    if (_t.value >= 1) return to;
    final from = i < _from.length ? _from[i] : 0.0;
    return from + (to - from) * _t.value;
  }

  @override
  void didUpdateWidget(_Donut old) {
    super.didUpdateWidget(old);
    final a = _picked(widget.details);
    if (a == _active) return;
    _from = [for (var i = 0; i < widget.details.slices.length; i++) _lift(i)];
    _active = a;
    _t.value = 0;
    final policy = RawMotionPolicy.of(context);
    unawaited(
      _t.springTo(
        1,
        policy.reduceMotion
            ? policy.effects(
                dampingRatio: 1,
                stiffness: ClayTheme.of(context).motion.liftSpring.stiffness,
              )
            : policy.spatial(
                dampingRatio: ClayTheme.of(context)
                    .motion
                    .liftSpring
                    .dampingRatio,
                stiffness: ClayTheme.of(context).motion.liftSpring.stiffness,
              ),
      ),
    );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: widget.details.size,
    painter: _DonutPainter(
      details: widget.details,
      colors: widget.colors,
      palette: widget.palette,
      lift: [for (var i = 0; i < widget.details.slices.length; i++) _lift(i)],
      mirrored: Directionality.of(context) == TextDirection.rtl,
      relief: widget.layered.depth ?? 1,
      shadows: widget.layered.shadows,
      side: widget.layered.side,
    ),
  );
}

/// A pie chart with a hole in the middle. The hole shows the total, or the
/// slice that is picked with the pointer, a finger or the arrow keys. The
/// names, values and shares of all slices are below it.
///
/// ```dart
/// ClayPieChart(semanticLabel: 'Time by habit', slices: const [ClayPieSlice(label: 'Walk', value: 40), ClayPieSlice(label: 'Read', value: 25)])
/// ```
class ClayPieChart extends StatelessWidget {
  /// A pie chart of [slices].
  const ClayPieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.formatValue,
    this.centerLabel,
    this.centerCaption,
    this.size = 200,
    this.holeRadius = 0.58,
    this.semanticSummary,
    this.onActiveSliceChanged,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The slices, clockwise from the top.
  final List<ClayPieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value; null writes the number in the user's language.
  final String Function(double value)? formatValue;

  /// The text in the hole while no slice is picked, such as the total; null
  /// shows none.
  final String? centerLabel;

  /// A smaller text under [centerLabel].
  final String? centerCaption;

  /// The width and height.
  final double size;

  /// The size of the hole, from 0 for none to 1.
  final double holeRadius;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the index of the slice that is picked, or with null when none
  /// is.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// The style; it overrides [ClayThemeData.pieChartStyle]. `backgroundColor`
  /// is the colour of the first slice.
  ///
  /// Doesn't use `foregroundColor`, `padding` and `iconSize`.
  final ClayStyle? style;

  /// Whether a section below the chart shows its values as a table. A screen
  /// reader can always open the table.
  final bool showTableToggle;

  /// The heading of the first column of the table, such as "Month"; null shows
  /// none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.pieChartStyle], const {});
    final palette = _palette(c, layered, slices.length, pastel: true);
    final total = slices.fold<double>(0, (a, s) => a + s.value);
    String value(double v) => formatValue?.call(v) ?? l.formatDecimal(v);
    String share(double v) => total <= 0 ? '' : l.formatPercent(v / total);
    final side = layered.squareOf(size);
    return _WithTable(
      toggle: showTableToggle,
      table: () => RawChartTable.slices(
        slices: slices,
        formatValue: formatValue,
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
      chart: (showTable) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox.square(
              dimension: side,
              child: RawPieChart(
                motion: RawMotion.spring(
                  dampingRatio: 1,
                  stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
                ),
                slices: slices,
                semanticLabel: semanticLabel,
                semanticSummary: semanticSummary,
                formatValue: formatValue,
                holeRadius: holeRadius,
                onActiveSliceChanged: onActiveSliceChanged,
                onShowTable: showTable,
                builder: (context, d) {
                  // The keys' place before their first arrow is the first
                  // slice.
                  final a =
                      d.active ??
                      (d.states.contains(WidgetState.focused) &&
                              slices.isNotEmpty
                          ? 0
                          : null);
                  final big = a == null ? centerLabel : share(slices[a].value);
                  final small = a == null ? centerCaption : slices[a].label;
                  final well = _DonutPainter.wellOf(d);
                  final bigStyle = theme.textTheme.headline
                      .copyWith(
                        color: c.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(layered.textStyle);
                  final smallStyle = theme.textTheme.caption;
                  return Stack(
                    children: [
                      _Donut(
                        details: d,
                        colors: c,
                        palette: palette,
                        layered: layered,
                      ),
                      if (holeRadius > 0.3 &&
                          well != null &&
                          (big != null || small != null))
                        Positioned.fromRect(
                          rect: _inCircle(
                            context,
                            [(big, bigStyle), (small, smallStyle)],
                            center: d.centre,
                            radius: well * 0.9,
                          ),
                          child: ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (big != null) Text(big, style: bigStyle),
                                  if (small != null)
                                    Text(small, style: smallStyle),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: ClaySpacing.medium),
          _Legend(
            entries: [
              for (final (i, s) in slices.indexed)
                (
                  palette[i],
                  '${s.label}  ${value(s.value)} · ${share(s.value)}',
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty(
          'showTableToggle',
          value: showTableToggle,
          ifTrue: 'table toggle',
        ),
      )
      ..add(StringProperty('labelHeader', labelHeader, defaultValue: null));
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('slices', slices.length));
  }
}

// The box, of the shape [lines] make set one under another, that stands in
// the circle of [radius] at [center] corner to corner: the hole's words
// shrink into it rather than reach the ring at a large text size.
Rect _inCircle(
  BuildContext context,
  List<(String?, TextStyle)> lines, {
  required Offset center,
  required double radius,
}) {
  final painter = TextPainter(
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  );
  final base = DefaultTextStyle.of(context).style;
  var width = 0.0, height = 0.0;
  for (final (text, style) in lines) {
    if (text == null) continue;
    painter
      ..text = TextSpan(text: text, style: base.merge(style))
      ..layout();
    width = math.max(width, painter.width);
    height += painter.height;
  }
  painter.dispose();
  final diagonal = math.sqrt(width * width + height * height);
  if (diagonal <= 0) return Rect.fromCircle(center: center, radius: radius);
  return Rect.fromCenter(
    center: center,
    width: 2 * radius * width / diagonal,
    height: 2 * radius * height / diagonal,
  );
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.details,
    required this.colors,
    required this.color,
  });

  final RawChartDetails details;
  final ClayColors colors;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    if (d.series.isEmpty) return;
    for (final run in _runs(d, d.series.first)) {
      if (run.length > 1) {
        _coil(canvas, c, _smooth(run), color, 2.5);
      }
    }
    final points = d.series.first.points;
    final a = _keysAt(d);
    final i = a?.index ?? points.lastIndexWhere((p) => p.y != null);
    if (i >= 0 && points[i].y != null) {
      final at = d.positionOf(RawChartPointRef(0, i));
      _ball(
        canvas,
        c,
        at,
        color,
        a == null
            ? 3.5
            : d.states.contains(WidgetState.focused)
            ? 5 * _keysPuff
            : 5,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.details != details || old.colors != colors || old.color != color;
}

/// A small line without labels, to show a trend beside a text or a number. A
/// dot marks the last value, or the picked one.
///
/// ```dart
/// const ClaySparkline(semanticLabel: 'Water this week', values: [5, 7, 6, 8, 7, 8, 6])
/// ```
class ClaySparkline extends StatelessWidget {
  /// A sparkline of [values].
  const ClaySparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width,
    this.height = 40,
    this.formatValue,
    this.style,
    this.interaction = RawChartInteraction.tapAndDrag,
  });

  /// The values, in order.
  final List<double> values;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width; null fills the width.
  final double? width;

  /// The height.
  final double height;

  /// Writes a value for a screen reader; null reads the number in the user's
  /// language.
  final String Function(double value)? formatValue;

  /// The style; it overrides [ClayThemeData.sparklineStyle]. `backgroundColor`
  /// is the colour of the line.
  ///
  /// Doesn't use `foregroundColor`, `textStyle`, `depth`, `iconSize` and
  /// `shadows`.
  final ClayStyle? style;

  /// What a press does. On a card that can be pressed, use
  /// [RawChartInteraction.hoverOnly], so that the card gets the press.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sparklineStyle], const {});
    final color = layered.backgroundColor ?? c.accent;
    final size = layered.sizeOf(Size(width ?? double.infinity, height));
    return SizedBox(
      width: size.width.isFinite ? size.width : null,
      height: size.height,
      child: RawChart(
        motion: RawMotion.spring(
          dampingRatio: 1,
          stiffness: ClayTheme.of(context).motion.panelSpring.stiffness,
        ),
        semanticLabel: semanticLabel,
        interaction: interaction,
        series: [
          RawChartSeries(
            label: semanticLabel,
            points: [
              for (final (i, v) in values.indexed)
                RawChartPoint(i.toDouble(), v),
            ],
          ),
        ],
        yIncludesZero: false,
        formatY: formatValue,
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(ClaySpacing.tight),
        builder: (context, d) => CustomPaint(
          size: d.size,
          painter: _SparkPainter(details: d, colors: c, color: color),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('values', values.length));
  }
}
