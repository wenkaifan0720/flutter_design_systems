import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawGradient, RawPalette;

import '../chrome_metrics.dart';
import '../theme.dart';

/// The colour of the line or the points of the series at [index], or with [pastel] of the slice of a pie. It is that of
/// the category there, darker or lighter where it is like one before it. For Frosted's own charts.
Color frostedSeriesInk(FrostedThemeData t, int index, {bool pastel = false}) =>
    RawPalette.seriesColor(
      [
        for (final hue in t.hues.categories)
          // The words' ink is nearly white in dark mode, in every hue.
          pastel || t.isDark ? hue.a : hue.foreground,
      ],
      index,
      on: [t.colorScheme.background],
      ratio: 3,
    );

/// The space at the end of a chart for the numbers of its grid. For Frosted's own charts.
enum FrostedChartGutter {
  /// For the trail charts and the goal chart.
  trail,

  /// For the spending, bar and step charts.
  bars;

  /// The width on a phone, or on a desktop when [wide].
  double of(bool wide) => switch (this) {
    trail =>
      wide
          ? FrostedChromeMetrics.chartLabelsEndWide
          : FrostedChromeMetrics.chartLabelsEnd,
    bars =>
      wide
          ? FrostedChromeMetrics.chartLabelsEndGapWide
          : FrostedChromeMetrics.chartLabelsEndGap,
  };
}

/// A smooth curve through [pts] that never goes above or below them between two points. For Frosted's own charts.
Path frostedMonotonePath(List<Offset> pts) {
  final n = pts.length;
  final path = Path();
  if (n == 0) return path;
  path.moveTo(pts.first.dx, pts.first.dy);
  if (n < 2) return path;
  final d = List<double>.generate(
    n - 1,
    (i) => (pts[i + 1].dy - pts[i].dy) / (pts[i + 1].dx - pts[i].dx),
  );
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
    final h = a * a + b * b;
    if (h > 9) {
      final t = 3 / math.sqrt(h);
      m[i] = t * a * d[i];
      m[i + 1] = t * b * d[i];
    }
  }
  for (var i = 0; i < n - 1; i++) {
    final dx = (pts[i + 1].dx - pts[i].dx) / 3;
    path.cubicTo(
      pts[i].dx + dx,
      pts[i].dy + m[i] * dx,
      pts[i + 1].dx - dx,
      pts[i + 1].dy - m[i + 1] * dx,
      pts[i + 1].dx,
      pts[i + 1].dy,
    );
  }
  return path;
}

/// A straight line from each of [pts] to the next. For Frosted's own charts.
Path frostedPolyline(List<Offset> pts) {
  final path = Path();
  if (pts.isEmpty) return path;
  path.moveTo(pts.first.dx, pts.first.dy);
  for (final p in pts.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  return path;
}

/// A [path] as a dashed line, with the lengths of the dashes and the gaps in turn in [pattern]. For Frosted's own
/// charts.
Path frostedDashes(Path path, List<double> pattern) {
  assert(pattern.isNotEmpty && pattern.every((p) => p > 0), 'dashes');
  final out = Path();
  for (final metric in path.computeMetrics()) {
    var at = 0.0;
    var i = 0;
    while (at < metric.length) {
      final len = pattern[i % pattern.length];
      if (i.isEven) {
        out.addPath(
          metric.extractPath(at, math.min(at + len, metric.length)),
          Offset.zero,
        );
      }
      at += len;
      i++;
    }
  }
  return out;
}

/// Draws the lines of a grid at [ys]. For Frosted's own charts.
void frostedPaintGrid(Canvas canvas, List<double> ys, double width, Color ink) {
  final paint = Paint()
    ..color = ink
    ..strokeWidth = 1
    ..style = PaintingStyle.stroke;
  for (final y in ys) {
    canvas.drawLine(Offset(0, y), Offset(width, y), paint);
  }
}

/// Draws the dot at the end of a line, with a pale circle round it when [halo]. For Frosted's own charts.
void frostedPaintEndDot(
  Canvas canvas,
  Offset at,
  FrostedChartColors inks, {
  Color? color,
  bool halo = true,
}) {
  final dot = color ?? inks.endDot;
  if (halo) {
    canvas.drawCircle(at, 10, Paint()..color = dot.withValues(alpha: 0.14));
  }
  canvas.drawCircle(at, 4.5, Paint()..color = inks.endRing);
  canvas.drawCircle(
    at,
    4.5,
    Paint()
      ..color = dot
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5,
  );
}

/// The colours of a line from [from] to [to]. For Frosted's own charts.
ui.Shader frostedSpectrum(Offset from, Offset to, List<Color> line) =>
    RawGradient.linear(
      from,
      to,
      line,
      line.length == 3 ? const <double>[0, 0.55, 1] : null,
    );

/// The paint of a line. For Frosted's own charts.
Paint frostedLinePaint(ui.Shader shader) => Paint()
  ..shader = shader
  ..style = PaintingStyle.stroke
  ..strokeWidth = 2.5
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// The paint of a dashed line. For Frosted's own charts.
Paint frostedRulePaint(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// The paint of the area below a line, from [top] to [foot]. For Frosted's own charts.
Paint frostedAreaPaint(
  double top,
  double foot,
  FrostedChartColors inks, {
  Color? to,
}) => Paint()
  ..shader = RawGradient.linear(Offset(0, top), Offset(0, foot), [
    inks.areaFrom,
    to ?? inks.areaTo,
  ]);

/// The paint of a bar in [hue], from [top] to [foot]. For Frosted's own charts.
Paint frostedBarPaint(
  FrostedHue hue,
  double top,
  double foot, {
  double opacity = 1,
}) => Paint()
  ..shader = RawGradient.linear(Offset(0, top), Offset(0, foot), [
    hue.b.withValues(alpha: hue.b.a * opacity),
    hue.a.withValues(alpha: hue.a.a * opacity),
  ]);

/// The grid for [vals], at round steps, with about [lines] lines. With [zero] it begins at zero, whose line isn't
/// drawn. For Frosted's own charts.
({double lo, double hi, List<double> grid, double step}) frostedValueRange(
  List<num> vals, {
  int lines = 4,
  bool zero = false,
}) {
  var hiV = double.negativeInfinity;
  var loV = double.infinity;
  for (final v in vals) {
    hiV = math.max(hiV, v.toDouble());
    loV = math.min(loV, v.toDouble());
  }
  if (vals.isEmpty) {
    hiV = 1;
    loV = 0;
  }
  if (zero) loV = 0;
  double? best;
  var step = 1.0;
  var hi = 0.0;
  var g0 = 0.0;
  for (var e = -1; e <= 5; e++) {
    for (final m in const <double>[1, 2, 2.5, 5]) {
      final st = m * math.pow(10, e).toDouble();
      final top = (hiV / st - 1e-9).ceil() * st;
      final floor = zero ? 0.0 : (loV / st + 1e-9).floor() * st;
      final n = ((top - floor) / st).round();
      if (n < 2 || n > lines + 1) continue;
      final score = ((top - hiV) + (loV - floor)) / (top - floor);
      if (best == null || score < best - 1e-9) {
        best = score;
        step = st;
        hi = top;
        g0 = floor;
      }
    }
  }
  if (best == null) {
    // Nothing spans two lines (every value the same): a step of the
    // value's own order, two lines up from its floor.
    final size = math.max(hiV.abs(), 1.0);
    step = math.pow(10, (math.log(size) / math.ln10).floor()).toDouble();
    g0 = zero ? 0 : (loV / step).floor() * step;
    hi = g0 + 2 * step;
  }
  final count = ((hi - g0) / step).round();
  final grid = <double>[for (var i = 0; i <= count; i++) g0 + i * step];
  if (hi - hiV < step * 0.08) hi += step * 0.5;
  if (zero) {
    return (
      lo: 0,
      hi: hi,
      grid: [
        for (final g in grid)
          if (g > 0) g,
      ],
      step: step,
    );
  }
  return (lo: g0 - (grid.last - g0) * 0.2, hi: hi, grid: grid, step: step);
}

/// A number of the grid in short, as "$7.5k" or "$50k". For Frosted's own charts.
String frostedDollarsShort(double g) {
  String plain(double v) {
    final r = v.roundToDouble();
    if ((v - r).abs() < 1e-9) return r.toInt().toString();
    var s = v.toStringAsFixed(2);
    while (s.endsWith('0')) {
      s = s.substring(0, s.length - 1);
    }
    return s;
  }

  return g >= 1000 ? '\$${plain(g / 1000)}k' : '\$${plain(g)}';
}

/// The middle of column [i] of [n]. For Frosted's own charts.
double frostedSlot(int i, int n, double width) => (i + 0.5) / n * width;

/// Where a label of a chart is, from its point. For Frosted's own charts.
enum FrostedLabelAnchor {
  /// Before the point, level with it, for a number of the grid.
  gridEnd,

  /// Above the line from the point, for its name.
  ruleStart,

  /// With its top left corner at the point.
  at,

  /// To the right of the point and above it.
  noteUp,

  /// To the right of the point and below it.
  noteDown,

  /// To the right of the point and level with it, for the name of a step.
  noteStep,

  /// Before the point and above it, for the end of a forecast.
  endUp,

  /// Before the point and below it, clear of the dashed line.
  endDown,

  /// Above the point and in the middle, for the value of a bar.
  barValue,

  /// Above the point and before it, for the value of the last bar.
  barValueEnd,

  /// In the middle, for an axis.
  centre,

  /// From the point on, for the first label of an axis.
  start,

  /// Up to the point, for the last label of an axis.
  end,
}

/// A label at a point of a chart, in the [Stack] of the chart. For Frosted's own charts.
class FrostedChartLabel extends StatelessWidget {
  /// A label with a [span].
  const FrostedChartLabel({
    required this.span,
    required this.at,
    required this.anchor,
    required this.style,
    this.slope = 0,
    this.fixed = false,
    super.key,
  });

  /// The text.
  final InlineSpan span;

  /// The point.
  final Offset at;

  /// Where the label is from the point.
  final FrostedLabelAnchor anchor;

  /// The text style.
  final TextStyle style;

  /// How steep the line is there, so that the label stays clear of it.
  final double slope;

  /// Whether the label keeps its size with large text, as in an axis with a fixed height.
  final bool fixed;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: CustomSingleChildLayout(
      delegate: _AnchorLayout(at, anchor, slope),
      // Placed by the plot's left-to-right geometry, and a figure's sign
      // stays before it ("+$73.42", not "$73.42+" in a right-to-left page).
      child: Text.rich(
        span,
        maxLines: 1,
        softWrap: false,
        style: style,
        textDirection: TextDirection.ltr,
        textScaler: fixed ? TextScaler.noScaling : null,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<InlineSpan>('span', span))
      ..add(DiagnosticsProperty<Offset>('at', at))
      ..add(DiagnosticsProperty<FrostedLabelAnchor>('anchor', anchor))
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(DoubleProperty('slope', slope))
      ..add(DiagnosticsProperty<bool>('fixed', fixed));
  }
}

class _AnchorLayout extends SingleChildLayoutDelegate {
  const _AnchorLayout(this.at, this.anchor, this.slope);

  final Offset at;
  final FrostedLabelAnchor anchor;
  final double slope;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final w = child.width;
    final h = child.height;
    const inset = FrostedChromeMetrics.chartNoteInset;
    const gap = FrostedChromeMetrics.chartNoteGap;
    const endGap = FrostedChromeMetrics.chartNoteEndGap;
    const value = FrostedChromeMetrics.chartBarValueGap;
    return switch (anchor) {
      FrostedLabelAnchor.gridEnd => Offset(at.dx - w, at.dy - h / 2),
      FrostedLabelAnchor.ruleStart => Offset(at.dx, at.dy - h - 4),
      FrostedLabelAnchor.at => at,
      FrostedLabelAnchor.noteUp => Offset(at.dx + inset, at.dy - h - gap),
      FrostedLabelAnchor.noteDown => Offset(at.dx + inset, at.dy + gap),
      FrostedLabelAnchor.noteStep => Offset(
        at.dx + FrostedChromeMetrics.chartNoteStepInset,
        at.dy - h / 2,
      ),
      FrostedLabelAnchor.endUp => Offset(at.dx - w, at.dy - h - endGap),
      FrostedLabelAnchor.endDown => Offset(
        at.dx - w,
        at.dy + endGap + math.max(0, slope * w),
      ),
      FrostedLabelAnchor.barValue => Offset(at.dx - w / 2, at.dy - h - value),
      FrostedLabelAnchor.barValueEnd => Offset(at.dx - w, at.dy - h - value),
      FrostedLabelAnchor.centre => Offset(at.dx - w / 2, at.dy),
      FrostedLabelAnchor.start => at,
      FrostedLabelAnchor.end => Offset(at.dx - w, at.dy),
    };
  }

  @override
  bool shouldRelayout(_AnchorLayout old) =>
      old.at != at || old.anchor != anchor || old.slope != slope;
}

/// A label of the axis with the days. For Frosted's own charts.
@immutable
class FrostedAxisLabel {
  /// A label at [x].
  const FrostedAxisLabel(
    this.x,
    this.label, {
    this.current = false,
    this.anchor = FrostedLabelAnchor.centre,
  });

  /// Its place, from 0 to 1.
  final double x;

  /// The text.
  final String label;

  /// Whether it is the current one, which is darker.
  final bool current;

  /// How it is aligned to its place.
  final FrostedLabelAnchor anchor;
}

/// Adds space between a chart and its axis, as on a page with a gap between them. For Frosted's own charts.
class FrostedChartAxisSpace extends InheritedWidget {
  /// Adds [extra] to the axis in its child.
  const FrostedChartAxisSpace({
    required this.extra,
    required super.child,
    super.key,
  });

  /// The space.
  final double extra;

  /// The space from the nearest one; 0 without one.
  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FrostedChartAxisSpace>()
          ?.extra ??
      0;

  @override
  bool updateShouldNotify(FrostedChartAxisSpace oldWidget) =>
      oldWidget.extra != extra;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('extra', extra));
  }
}

/// The days below a chart. For Frosted's own charts.
class FrostedDaysAxis extends StatelessWidget {
  /// An axis with [labels].
  const FrostedDaysAxis({
    required this.labels,
    required this.endInset,
    super.key,
  });

  /// The labels, in order.
  final List<FrostedAxisLabel> labels;

  /// The space at the end, below the numbers of the grid.
  final double endInset;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    // .x-days span { font: 500 12px/1; color: var(--ink-3) }
    final style = t.textTheme.labelSmall.c(t.colorScheme.textTertiary);
    final now = t.textTheme.labelSmall.semibold.c(t.colorScheme.textPrimary);
    // Left to right in any language: the plot it names is painted so, and
    // a mirrored axis would put each day under another day's figure.
    return frostedChartAxisDirection(
      Padding(
        padding: EdgeInsetsDirectional.only(
          top:
              FrostedChromeMetrics.chartLabelsGap +
              FrostedChartAxisSpace.of(context),
          end: endInset,
        ),
        child: SizedBox(
          height: FrostedChromeMetrics.chartLabels,
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              clipBehavior: Clip.none,
              children: [
                for (final w in labels)
                  FrostedChartLabel(
                    span: TextSpan(text: w.label),
                    at: Offset(w.x * box.maxWidth, 0),
                    anchor: w.anchor,
                    style: w.current ? now : style,
                    fixed: true,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<FrostedAxisLabel>('labels', labels))
      ..add(DoubleProperty('endInset', endInset));
  }
}

/// An [axis] from left to right in every language, as the chart above it. For Frosted's own charts.
Widget frostedChartAxisDirection(Widget axis) =>
    Directionality(textDirection: TextDirection.ltr, child: axis);

/// The months below a chart: their first letters on a phone, or their numbers in a language that has numbers, and their
/// short names on a desktop. For Frosted's own charts.
class FrostedMonthsAxis extends StatelessWidget {
  /// An axis with [months].
  const FrostedMonthsAxis({
    required this.months,
    required this.endInset,
    this.current,
    super.key,
  });

  /// The names of the months, in order.
  final List<String> months;

  /// The space at the end, below the numbers of the grid.
  final double endInset;

  /// The index of the current month; null is the last.
  final int? current;

  static final _number = RegExp(r'^\p{Nd}+', unicode: true);

  // Cut to one character, 10月, 11月 and 12月 all read 1.
  static String _initial(String name) =>
      _number.stringMatch(name) ?? name.characters.first;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final wide = FrostedBreakpoints.isWide(context);
    final style = t.textTheme.labelSmall.c(t.colorScheme.textTertiary);
    final now = t.textTheme.labelSmall.semibold.c(t.colorScheme.textPrimary);
    final lit = current ?? months.length - 1;
    // Left to right, as the plot above it is painted.
    return frostedChartAxisDirection(
      Padding(
        padding: EdgeInsetsDirectional.only(
          top:
              FrostedChromeMetrics.chartLabelsGap +
              FrostedChartAxisSpace.of(context),
          end: endInset,
        ),
        child: Row(
          children: [
            for (final (i, m) in months.indexed)
              Expanded(
                child: Text(
                  wide || m.isEmpty ? m : _initial(m),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: i == lit ? now : style,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('months', months))
      ..add(DoubleProperty('endInset', endInset))
      ..add(DiagnosticsProperty<int>('current', current));
  }
}
