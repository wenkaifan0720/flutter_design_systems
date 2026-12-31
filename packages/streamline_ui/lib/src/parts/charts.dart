import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_marks.dart';
import 'common.dart';

export 'chart_marks.dart' show streamlineSeriesColor, streamlineSeriesInk;

/// One series of a chart: a label and its points.
///
/// {@category Charts}
typedef StreamlineChartSeries = RawChartSeries;

/// One point of a series: an x value and a y value, which is null where it is
/// missing.
///
/// {@category Charts}
typedef StreamlineChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
///
/// {@category Charts}
typedef StreamlineChartXAxis = RawChartXAxis;

/// A picked point: the index of its series and its own.
///
/// {@category Charts}
typedef StreamlineChartPointRef = RawChartPointRef;

/// How values are written: a prefix, a suffix and the number of decimals, in
/// the user's language.
///
/// {@category Charts}
typedef StreamlineChartValueFormat = RawChartValueFormat;

String _xWords(
  RawWidgetsLocalizations l,
  RawChartXAxis axis,
  double x,
  List<String>? categories,
  String Function(double)? format,
) {
  if (format != null) return format(x);
  final i = x.round();
  return switch (axis) {
    RawChartXAxis.band =>
      categories != null && i >= 0 && i < categories.length
          ? categories[i]
          : l.formatDecimal(i + 1.0),
    RawChartXAxis.time => l.formatFullDate(
      DateTime.fromMillisecondsSinceEpoch(i),
    ),
    RawChartXAxis.linear =>
      categories != null
          ? ((x - i).abs() < 1e-6 && i >= 0 && i < categories.length
                ? categories[i]
                : '')
          : l.formatDecimal(x),
  };
}

// From the plot's foot to the names under it: clear of the lowest figure
// beside it, which stands half a [line] below the foot.
double _namesGap(double line) => math.max(8, line / 2 + 2);

/// Draws the chrome cap at the end of a highlighted bar.
void _cap(Canvas c, Metal m, Rect bar, bool hangs) {
  final h = math.min(6.0, bar.height);
  final at = Rect.fromLTWH(
    bar.left - 1.5,
    hangs ? bar.bottom - h : bar.top,
    bar.width + 3,
    h,
  );
  final r = rr(at, math.min(3, h / 2));
  c
    ..blurred(
      Outline.round(r.shift(const Offset(0, 1.2))),
      1.2,
      const Color(0x66000000),
    )
    ..rrect(
      r,
      // In dark mode chrome shows navy: the cap is the trim's brass.
      m.night
          ? vgrad(at, [
              m.spec,
              lighten(m.neutral, 0.12),
              darken(m.neutral, 0.22),
            ])
          : m.chromePaint(at),
    )
    ..rrect(r.deflate(0.4), Ink(const Color(0x80101418)), stroke: 0.8);
}

/// Where the bars stand: side by side for each category, in the order of the
/// series.
class _Bars {
  _Bars(this.d)
    : n = math.max(1, d.series.length),
      rtl = d.textDirection == TextDirection.rtl {
    final band = (d.x as RawBandScale).bandwidth;
    gap = n > 1 ? math.min(4, band * 0.06) : 0;
    width = math.min(30, math.max(3, (band - gap * (n - 1)) / n));
    base = d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
  }

  final RawChartDetails d;
  final int n;
  final bool rtl;
  late final double gap;
  late final double width;
  late final double base;

  double get _inset => width >= 12 ? 2.5 : 0.5;

  double _left(int series, double x) {
    final group = width * n + gap * (n - 1);
    final place = rtl ? n - 1 - series : series;
    return d.x.map(x) - group / 2 + place * (width + gap);
  }

  /// The slot of [series] at [x], as high as the plot, or down to the zero
  /// line.
  RRect slot(int series, double x) {
    final round = Radius.circular(math.min(6, width * 0.32));
    final foot = d.y.min < 0 ? round : Radius.zero;
    return RRect.fromRectAndCorners(
      Rect.fromLTRB(
        _left(series, x),
        d.plotArea.top,
        _left(series, x) + width,
        d.y.min < 0 ? d.plotArea.bottom : base,
      ),
      topLeft: round,
      topRight: round,
      bottomLeft: foot,
      bottomRight: foot,
    );
  }

  /// The bars of the category at [index]. A zero has none.
  Iterable<(int, Rect, double)> at(int index) sync* {
    for (final (i, s) in d.series.indexed) {
      if (index >= s.points.length) continue;
      final p = s.points[index];
      if (p.y case final y? when y != 0) yield (i, glass(i, p.x, y), y);
    }
  }

  /// The bar of [series] at [x] up to [y], at least 3 high, so that the least
  /// value can be told from none.
  Rect glass(int series, double x, double y) {
    final left = _left(series, x) + _inset;
    final right = left + width - 2 * _inset;
    final to = d.y.map(y);
    if (y < 0) {
      final foot = math.min(to, d.plotArea.bottom - _inset);
      return Rect.fromLTRB(left, base, right, math.max(foot, base + 3));
    }
    // On the zero line, not over it.
    final floor = base - 0.7;
    final top = math.max(to, d.plotArea.top + _inset);
    return Rect.fromLTRB(left, math.min(top, floor - 3), right, floor);
  }
}

/// The scale, the numbers and the values of a chart. It is painted again only
/// when they change, not when a pointer moves over them.
class _Card extends CustomPainter {
  _Card({
    required this.m,
    required this.d,
    required this.mark,
    required this.labels,
    required this.highlighted,
  });

  final Metal m;
  final RawChartDetails d;
  final ChartMark mark;
  final TextStyle labels;
  final int? highlighted;

  @override
  void paint(Canvas c, Size s) {
    switch (mark) {
      case ChartMark.line || ChartMark.area:
        _scale(c);
        if (d.y.min <= 0 && d.y.max >= 0) _zero(c);
        _traces(c);
      case ChartMark.scatter:
        _scale(c);
        if (d.y.min <= 0 && d.y.max >= 0) _zero(c);
        _dots(c);
      case ChartMark.bar:
        _slots(c);
        // The rules run on over the empty slots, behind the glass.
        _scale(c);
        _bars(c);
        _zero(c);
    }
  }

  void _zero(Canvas c) {
    final y = d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
    c.drawLine(
      Offset(d.plotArea.left, y),
      Offset(d.plotArea.right, y),
      Paint()
        ..strokeWidth = 1.4
        ..color = m.colors.inkSoft,
    );
  }

  void _scale(Canvas c) {
    final plot = d.plotArea;
    final direction = d.textDirection;
    final rtl = direction == TextDirection.rtl;
    final rule = Paint()
      ..strokeWidth = 1
      ..color = withA(m.colors.inkSoft, m.night ? 0.3 : 0.28);
    final values = d.yTicks;
    final figures = [
      for (final t in values) setWords(t.label, labels, direction),
    ];
    // Figures closer than a line apart name every other rule, or every
    // third; the rules all stay.
    var every = 1;
    if (values.length > 1) {
      final apart = (values[1].position - values[0].position).abs();
      if (apart > 0) {
        every = math.max(1, ((figures.first.height + 2) / apart).ceil());
      }
    }
    for (final (i, t) in values.indexed) {
      c.drawLine(
        Offset(plot.left, t.position),
        Offset(plot.right, t.position),
        rule,
      );
      final p = figures[i];
      if (i % every == 0) {
        p.paint(
          c,
          Offset(
            rtl ? plot.right + 9 : plot.left - 9 - p.width,
            t.position - p.height / 2,
          ),
        );
      }
      p.dispose();
    }
    // The highlighted category's name is set bold.
    final bold = labels.copyWith(
      color: m.colors.ink,
      fontWeight: FontWeight.w700,
    );
    final names = [
      for (final t in d.xTicks)
        setWords(
          t.label,
          mark == ChartMark.bar && t.value.round() == highlighted
              ? bold
              : labels,
          direction,
        ),
    ];
    bool clear(int step) {
      for (var i = _first(step); i + step < names.length; i += step) {
        final j = i + step;
        final apart = (d.xTicks[j].position - d.xTicks[i].position).abs();
        if (apart - (names[i].width + names[j].width) / 2 < 8) return false;
      }
      return true;
    }

    var step = 1;
    while (step < names.length && !clear(step)) {
      step++;
    }
    for (final (i, p) in names.indexed) {
      final x = d.xTicks[i].position;
      // Centred by the name's own advance: a painter's width is rounded up
      // to the pixel, and would set every name up to half a pixel early.
      final advance = p.computeLineMetrics().firstOrNull?.width ?? p.width;
      final left = x - advance / 2;
      if (i % step == _first(step) &&
          left >= 4 &&
          left + p.width <= d.size.width - 4) {
        if (mark != ChartMark.bar) {
          c.drawLine(
            Offset(x, plot.bottom),
            Offset(x, plot.bottom + 4),
            Paint()
              ..strokeWidth = 1
              ..color = m.colors.inkSoft,
          );
        }
        p.paint(c, Offset(left, plot.bottom + _namesGap(p.height)));
      }
      p.dispose();
    }
  }

  // Where names thinned to every [step]th begin: the highlighted one stays.
  int _first(int step) {
    if (mark != ChartMark.bar || highlighted == null) return 0;
    final at = d.xTicks.indexWhere((t) => t.value.round() == highlighted);
    return at < 0 ? 0 : at % step;
  }

  // Each series' points in unbroken runs: a missing value ends one.
  List<List<Offset>> _runs(RawChartSeries s) {
    final runs = <List<Offset>>[[]];
    for (final p in s.points) {
      final y = p.y;
      if (y == null) {
        if (runs.last.isNotEmpty) runs.add([]);
      } else {
        runs.last.add(Offset(d.x.map(p.x), d.y.map(y)));
      }
    }
    return [
      for (final run in runs)
        if (run.isNotEmpty) run,
    ];
  }

  void _traces(Canvas c) {
    final most = d.series.fold(0, (n, s) => math.max(n, s.points.length));
    final dotted = most < 2 || d.plotArea.width / (most - 1) >= 22;
    final runs = [for (final s in d.series) _runs(s)];
    if (mark == ChartMark.area) {
      final foot = d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
      for (final (i, series) in runs.indexed) {
        for (final run in series.where((r) => r.length > 1)) {
          halftone(
            c,
            Path()..addPolygon([
              Offset(run.first.dx, foot),
              ...run,
              Offset(run.last.dx, foot),
            ], true),
            foot: foot,
            reach: d.plotArea.height,
            ink: seriesInk(m, i),
            phase: i * 1.7,
          );
        }
      }
    }
    for (final (i, series) in runs.indexed) {
      for (final run in series) {
        trace(c, run, seriesInk(m, i));
        if (dotted || run.length == 1) {
          for (final o in run) {
            printMarker(c, m, i, o);
          }
        }
      }
    }
  }

  void _dots(Canvas c) {
    for (final (i, s) in d.series.indexed) {
      for (final p in s.points) {
        if (p.y case final y?) {
          printMarker(c, m, i, Offset(d.x.map(p.x), d.y.map(y)), r: 4.2);
        }
      }
    }
  }

  void _slots(Canvas c) {
    final bars = _Bars(d);
    for (final (i, s) in d.series.indexed) {
      for (final p in s.points) {
        glassSlot(c, m, bars.slot(i, p.x));
      }
    }
  }

  void _bars(Canvas c) {
    final bars = _Bars(d);
    final hot = hotGlass(m);
    for (final (i, s) in d.series.indexed) {
      final glass = seriesGlass(m, i);
      for (final p in s.points) {
        final y = p.y;
        if (y == null || y == 0) continue;
        final on = p.x.round() == highlighted;
        final at = bars.glass(i, p.x, y);
        glassBar(c, m, at, on && i == 0 ? hot : glass, series: i, hangs: y < 0);
        if (on) _cap(c, m, at, y < 0);
      }
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Card old) =>
      old.m != m ||
      old.d.size != d.size ||
      old.d.plotArea != d.plotArea ||
      old.d.textDirection != d.textDirection ||
      !listEquals(old.d.series, d.series) ||
      !listEquals(old.d.xTicks, d.xTicks) ||
      !listEquals(old.d.yTicks, d.yTicks) ||
      old.labels != labels ||
      old.mark != mark ||
      old.highlighted != highlighted;
}

/// What shows the picked point: the bars of its category light up, or a needle
/// stands at it and its markers light up.
class _Pick extends CustomPainter {
  _Pick(this.m, this.d, this.mark, this.highlighted);

  final Metal m;
  final RawChartDetails d;
  final ChartMark mark;
  final int? highlighted;

  @override
  void paint(Canvas c, Size s) {
    final a = d.active;
    if (a == null || a.series >= d.series.length) return;
    final points = d.series[a.series].points;
    if (a.index >= points.length) return;
    final x = points[a.index].x;
    switch (mark) {
      case ChartMark.bar:
        for (final (i, glass, y) in _Bars(d).at(a.index)) {
          glassBar(
            c,
            m,
            glass,
            i == 0 && x.round() == highlighted
                ? hotGlass(m)
                : seriesGlass(m, i),
            series: i,
            lit: 1,
            hangs: y < 0,
          );
          if (x.round() == highlighted) _cap(c, m, glass, y < 0);
        }
      case ChartMark.scatter:
        if (points[a.index].y case final y?) {
          litMarker(c, m, a.series, Offset(d.x.map(x), d.y.map(y)));
        }
      case ChartMark.line || ChartMark.area:
        _needle(c, d.x.map(x));
        for (final (i, s) in d.series.indexed) {
          if (a.index >= s.points.length) continue;
          final y = s.points[a.index].y;
          if (y == null) continue;
          litMarker(c, m, i, Offset(d.x.map(s.points[a.index].x), d.y.map(y)));
        }
    }
  }

  void _needle(Canvas c, double x) {
    final plot = d.plotArea;
    final rod = Rect.fromLTRB(x - 1, plot.top - 6, x + 1, plot.bottom);
    m.needle(c, rod, const Offset(1.6, 1.6));
    final hub = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(x, plot.top - 7), width: 10, height: 6),
      const Radius.circular(3),
    );
    c
      ..rrect(hub, m.chromePaint(hub.outerRect))
      ..rrect(hub, Ink(const Color(0x73101418)), stroke: 0.8);
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Pick old) =>
      old.m != m ||
      old.d != d ||
      old.mark != mark ||
      old.highlighted != highlighted;
}

/// Puts the tag of a picked point where it hides the fewest values, and never
/// over the needle or the picked bars.
class _TagLayout extends SingleChildLayoutDelegate {
  _TagLayout(this.d, this.mark, this.gap);

  final RawChartDetails d;
  final ChartMark mark;
  final double gap;

  static const double _edge = 8;

  // Where the values are, and how much hiding each would cost.
  List<(Offset, double)> _values() {
    final active = d.active!.index;
    final out = <(Offset, double)>[];
    if (mark == ChartMark.bar) {
      final bars = _Bars(d);
      final most = d.series.fold(0, (n, s) => math.max(n, s.points.length));
      for (var i = 0; i < most; i++) {
        for (final (_, r, _) in bars.at(i)) {
          final weight = i == active ? 40.0 : 4.0;
          out
            ..add((r.topLeft, weight))
            ..add((r.topRight, weight))
            ..add((r.center, weight / 8));
        }
      }
      return out;
    }
    for (final s in d.series) {
      final step = math.max(1, s.points.length ~/ 120);
      Offset? last;
      for (var i = 0; i < s.points.length; i += step) {
        final p = s.points[i];
        final y = p.y;
        if (y == null) {
          last = null;
          continue;
        }
        final at = Offset(d.x.map(p.x), d.y.map(y));
        out.add((at, (i - active).abs() <= step ? 8 : 4));
        if (last != null && mark != ChartMark.scatter) {
          out
            ..add((Offset.lerp(last, at, 1 / 3)!, 1))
            ..add((Offset.lerp(last, at, 2 / 3)!, 1));
        }
        last = at;
      }
    }
    return out;
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: math.max(0, constraints.maxWidth - 2 * _edge));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = d.activePosition!.dx;
    final plot = d.plotArea;
    // Over the plot, so the scale's figures stay in sight; over them only
    // where the plot is narrower than the tag.
    final wide = child.width <= plot.width;
    final left = wide ? math.max(_edge, plot.left) : _edge;
    final right = math.max(
      left,
      (wide ? math.min(size.width - _edge, plot.right + 14) : size.width) -
          child.width,
    );
    var clear = gap;
    if (mark == ChartMark.bar) {
      final b = _Bars(d);
      clear = gap / 2 + (b.width * b.n + b.gap * (b.n - 1)) / 2;
    }
    final after = x + clear, before = x - clear - child.width;
    final low = math.max(_edge, plot.bottom - child.height - _edge);
    final heights = [_edge, (_edge + low) / 2, low];
    if (mark == ChartMark.scatter) {
      final y = d.activePosition!.dy;
      final top = y - clear - child.height, foot = y + clear;
      final middle = y - child.height / 2, centre = x - child.width / 2;
      bool fits(double top) => top >= _edge && top <= low;
      // Beside its dot, over it or under it.
      return _clearest([
        for (final side
            in d.textDirection == TextDirection.ltr
                ? [after, before]
                : [before, after])
          if (side >= left && side <= right) ...[
            if (fits(middle)) Offset(side, middle),
            if (fits(top)) Offset(side, top),
            if (fits(foot)) Offset(side, foot),
          ],
        for (final v in [top, foot])
          if (fits(v))
            for (final at in [centre, x - 24, x + 24 - child.width])
              Offset(at.clamp(left, right), v),
        Offset(after.clamp(left, right), fits(top) ? top : foot),
      ], child);
    }
    final places = [
      // Over the bars it reads, or beside what it reads, at any height.
      if (mark == ChartMark.bar)
        Offset((x - child.width / 2).clamp(left, right), _edge),
      for (final side
          in d.textDirection == TextDirection.ltr
              ? [after, before]
              : [before, after])
        if (side >= left && side <= right)
          for (final top in heights) Offset(side, top),
    ];
    if (places.isEmpty) return Offset(after.clamp(left, right), _edge);
    return _clearest(places, child);
  }

  // Of [places], where a tag the size of [child] hides least.
  Offset _clearest(List<Offset> places, Size child) {
    final values = _values();
    final margin = switch (mark) {
      ChartMark.bar => 3.0,
      // Dots lie anywhere: a tag may stand close by one.
      ChartMark.scatter => 4.0,
      _ => 8.0,
    };
    var best = places.first;
    var least = double.infinity;
    for (final place in places) {
      final box = (place & child).inflate(margin);
      var cost = 0.0;
      for (final (at, weight) in values) {
        if (box.contains(at)) cost += weight;
      }
      // The first place wins a tie.
      if (cost < least - 0.5) {
        least = cost;
        best = place;
      }
    }
    return best;
  }

  @override
  bool shouldRelayout(_TagLayout old) =>
      old.d != d || old.mark != mark || old.gap != gap;
}

// ---- the charts

class _Cartesian extends StatelessWidget {
  const _Cartesian({
    required this.kind,
    required this.mark,
    required this.series,
    required this.semanticLabel,
    required this.xAxis,
    required this.categories,
    required this.formatX,
    required this.formatY,
    required this.height,
    required this.yIncludesZero,
    required this.semanticSummary,
    required this.onActivePointChanged,
    required this.emptyLabel,
    this.highlighted,
  });

  // The kind of part it is drawn for, whose choice to sit in a seat it
  // follows (StreamlineMerges.byKind).
  final Type kind;

  final ChartMark mark;
  final List<RawChartSeries> series;
  final String semanticLabel;
  final RawChartXAxis xAxis;
  final List<String>? categories;
  final String Function(double)? formatX;
  final String Function(double)? formatY;
  final double height;
  final bool yIncludesZero;
  final String? semanticSummary;
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;
  final String? emptyLabel;
  final int? highlighted;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, kind);
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = chartLabels(context, m);
    final line = labels.fontSize! * 1.2;
    final empty = series.every((s) => s.points.every((p) => p.y == null));
    // The last name stands under the last point, half of it past the plot.
    var past = 18.0;
    if (mark != ChartMark.bar) {
      double? last;
      for (final s in series) {
        for (final p in s.points) {
          last = math.max(last ?? p.x, p.x);
        }
      }
      if (last != null) {
        final name = setWords(
          _xWords(l, xAxis, last, categories, formatX),
          labels,
          direction,
        );
        past = (name.width / 2 + 12).clamp(18.0, 60.0);
        name.dispose();
      }
    }
    final chart = SizedBox(
      height: height,
      child: RawChart(
        series: series,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        xAxis: xAxis,
        categories: categories,
        formatX:
            formatX ??
            (xAxis == RawChartXAxis.linear && categories != null
                ? (x) => _xWords(l, xAxis, x, categories, null)
                : null),
        formatY: formatY,
        yIncludesZero: yIncludesZero,
        picking: mark == ChartMark.scatter
            ? RawChartPicking.nearest
            : RawChartPicking.alongX,
        onActivePointChanged: onActivePointChanged,
        padding: EdgeInsetsDirectional.fromSTEB(
          14,
          22,
          past,
          12 + line + _namesGap(line),
        ).resolve(direction),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: labels,
              textDirection: direction,
            ) +
            12,
        builder: (context, d) {
          final a = d.active;
          // The series with a value where the pick is; of dots, the one.
          final read = [
            if (a != null)
              for (final (i, s) in d.series.indexed)
                if ((mark != ChartMark.scatter || i == a.series) &&
                    a.index < s.points.length &&
                    s.points[a.index].y != null)
                  i,
          ];
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: MetalPart(
                  states: d.states,
                  paint: (c, s, v) => chartWindow(
                    c,
                    m,
                    rr(Offset.zero & s, m.theme.shapes.field),
                    v,
                    seated,
                  ),
                ),
              ),
              Positioned.fill(
                child: RepaintBoundary(
                  child: StreamlinePaint(
                    painter: _Card(
                      m: m,
                      d: d,
                      mark: mark,
                      labels: labels,
                      highlighted: highlighted,
                    ),
                  ),
                ),
              ),
              if (a != null)
                Positioned.fill(
                  child: RepaintBoundary(
                    child: StreamlinePaint(
                      painter: _Pick(m, d, mark, highlighted),
                    ),
                  ),
                ),
              if (empty)
                Positioned.fromRect(
                  rect: d.plotArea,
                  child: IgnorePointer(
                    child: Center(
                      child: Text(
                        emptyLabel ?? l.noResultsLabel,
                        style: m.theme.textTheme.small,
                      ),
                    ),
                  ),
                ),
              if (a != null && d.activePosition != null)
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _TagLayout(
                      d,
                      mark,
                      d.activeBy == PointerDeviceKind.touch
                          ? 42
                          : mark == ChartMark.scatter
                          ? 12
                          : 16,
                    ),
                    child: ChartTag(
                      active: mark == ChartMark.scatter
                          ? null
                          : read.indexOf(a.series),
                      title: _xWords(
                        l,
                        xAxis,
                        d.series[a.series].points[a.index].x,
                        categories,
                        formatX,
                      ),
                      rows: [
                        for (final i in read)
                          (
                            SeriesSample(mark, i),
                            d.series[i].label,
                            switch (d.series[i].points[a.index].y!) {
                              final y => formatY?.call(y) ?? l.formatDecimal(y),
                            },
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
        chart,
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: ChartLegend(mark, [for (final s in series) s.label]),
        ),
      ],
    );
  }
}

/// A line chart. Each series has its own colour and marker.
///
/// A mouse, a finger or the arrow keys pick a point: a needle stands at it, and
/// a tag shows the values. A missing value leaves a gap in the line.
///
/// ```dart
/// StreamlineLineChart(
///   semanticLabel: 'Passengers this week',
///   categories: const ['Mon', 'Tue', 'Wed'],
///   series: const [
///     StreamlineChartSeries(
///       label: 'Northbound',
///       points: [
///         StreamlineChartPoint(0, 320),
///         StreamlineChartPoint(1, 410),
///         StreamlineChartPoint(2, 380),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class StreamlineLineChart extends StatelessWidget {
  /// A line chart of [series].
  const StreamlineLineChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.xAxis = RawChartXAxis.linear,
    this.categories,
    this.formatX,
    this.formatY,
    this.yIncludesZero = false,
    this.height = 230,
    this.semanticSummary,
    this.onActivePointChanged,
    this.emptyLabel,
    this.style,
  });

  /// The series.
  final List<StreamlineChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// What the x values are.
  final StreamlineChartXAxis xAxis;

  /// The names of whole x values, as days or months.
  final List<String>? categories;

  /// Writes an x value.
  final String Function(double value)? formatX;

  /// Writes a y value.
  final String Function(double value)? formatY;

  /// Whether the y scale starts at zero.
  final bool yIncludesZero;

  /// The height of the chart.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<StreamlineChartPointRef?>? onActivePointChanged;

  /// The text in a chart without values; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [StreamlineThemeData.chartStyle]. Uses `foregroundColor`,
  /// `textStyle` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).chartStyle], _build);

  Widget _build(BuildContext context) => _Cartesian(
    kind: StreamlineLineChart,
    mark: ChartMark.line,
    series: series,
    semanticLabel: semanticLabel,
    xAxis: xAxis,
    categories: categories,
    formatX: formatX,
    formatY: formatY,
    height: height,
    yIncludesZero: yIncludesZero,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    emptyLabel: emptyLabel,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(EnumProperty<StreamlineChartXAxis>('xAxis', xAxis))
      ..add(DoubleProperty('height', height));
  }
}

/// A line chart with the area under each line filled with dots, down to zero.
///
/// ```dart
/// StreamlineAreaChart(
///   semanticLabel: 'Tickets sold today',
///   categories: const ['6:00', '9:00', '12:00'],
///   series: const [
///     StreamlineChartSeries(
///       label: 'Sold',
///       points: [
///         StreamlineChartPoint(0, 40),
///         StreamlineChartPoint(1, 310),
///         StreamlineChartPoint(2, 180),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class StreamlineAreaChart extends StatelessWidget {
  /// An area chart of [series].
  const StreamlineAreaChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.xAxis = RawChartXAxis.linear,
    this.categories,
    this.formatX,
    this.formatY,
    this.height = 230,
    this.semanticSummary,
    this.onActivePointChanged,
    this.emptyLabel,
    this.style,
  });

  /// The series.
  final List<StreamlineChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// What the x values are.
  final StreamlineChartXAxis xAxis;

  /// The names of whole x values, as days or months.
  final List<String>? categories;

  /// Writes an x value.
  final String Function(double value)? formatX;

  /// Writes a y value.
  final String Function(double value)? formatY;

  /// The height of the chart.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<StreamlineChartPointRef?>? onActivePointChanged;

  /// The text in a chart without values; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [StreamlineThemeData.chartStyle]. Uses the same as
  /// [StreamlineLineChart.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).chartStyle], _build);

  Widget _build(BuildContext context) => _Cartesian(
    kind: StreamlineAreaChart,
    mark: ChartMark.area,
    series: series,
    semanticLabel: semanticLabel,
    xAxis: xAxis,
    categories: categories,
    formatX: formatX,
    formatY: formatY,
    height: height,
    yIncludesZero: true,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    emptyLabel: emptyLabel,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(EnumProperty<StreamlineChartXAxis>('xAxis', xAxis))
      ..add(DoubleProperty('height', height));
  }
}

/// A bar chart, with bars of coloured glass. Each series has its own colour and
/// pattern.
///
/// Picking a category lights its bars, and a tag shows the values.
/// [highlightedIndex] marks one category, as today. A zero or a missing value
/// leaves the slot empty.
///
/// ```dart
/// StreamlineBarChart(
///   semanticLabel: 'Trains on time',
///   categories: const ['Mon', 'Tue', 'Wed'],
///   highlightedIndex: 2,
///   series: const [
///     StreamlineChartSeries(
///       label: 'On time',
///       points: [
///         StreamlineChartPoint(0, 42),
///         StreamlineChartPoint(1, 38),
///         StreamlineChartPoint(2, 45),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class StreamlineBarChart extends StatelessWidget {
  /// A bar chart of [series] over [categories].
  const StreamlineBarChart({
    super.key,
    required this.series,
    required this.categories,
    required this.semanticLabel,
    this.highlightedIndex,
    this.formatY,
    this.height = 230,
    this.semanticSummary,
    this.onActivePointChanged,
    this.emptyLabel,
    this.style,
  });

  /// The series. The x of a point is the index of its category.
  final List<StreamlineChartSeries> series;

  /// The categories, in order.
  final List<String> categories;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The index of the category to mark, with the accent colour and a bold name,
  /// as today; null marks none.
  final int? highlightedIndex;

  /// Writes a value.
  final String Function(double value)? formatY;

  /// The height of the chart.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked bar, or with null when none is picked any more.
  final ValueChanged<StreamlineChartPointRef?>? onActivePointChanged;

  /// The text in a chart without values; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [StreamlineThemeData.chartStyle]. Uses the same as
  /// [StreamlineLineChart.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).chartStyle], _build);

  Widget _build(BuildContext context) => _Cartesian(
    kind: StreamlineBarChart,
    mark: ChartMark.bar,
    series: series,
    semanticLabel: semanticLabel,
    xAxis: RawChartXAxis.band,
    categories: categories,
    formatX: null,
    formatY: formatY,
    height: height,
    yIncludesZero: true,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    emptyLabel: emptyLabel,
    highlighted: highlightedIndex,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('categories', categories.length))
      ..add(IntProperty('highlightedIndex', highlightedIndex));
  }
}

/// A scatter chart: points by two values. The point nearest the pointer lights
/// up, and a tag shows its values.
///
/// ```dart
/// StreamlineScatterChart(
///   semanticLabel: 'Delay by distance',
///   formatX: (km) => '${km.round()} km',
///   formatY: (minutes) => '${minutes.round()} min',
///   series: const [
///     StreamlineChartSeries(
///       label: 'Express',
///       points: [StreamlineChartPoint(120, 4), StreamlineChartPoint(310, 9)],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class StreamlineScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const StreamlineScatterChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.formatX,
    this.formatY,
    this.yIncludesZero = false,
    this.height = 230,
    this.semanticSummary,
    this.onActivePointChanged,
    this.emptyLabel,
    this.style,
  });

  /// The series.
  final List<StreamlineChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes an x value.
  final String Function(double value)? formatX;

  /// Writes a y value.
  final String Function(double value)? formatY;

  /// Whether the y scale starts at zero.
  final bool yIncludesZero;

  /// The height of the chart.
  final double height;

  /// A sentence on what the data shows, for a screen reader; null makes one
  /// from the data.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<StreamlineChartPointRef?>? onActivePointChanged;

  /// The text in a chart without values; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Its style, over [StreamlineThemeData.chartStyle]. Uses the same as
  /// [StreamlineLineChart.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).chartStyle], _build);

  Widget _build(BuildContext context) => _Cartesian(
    kind: StreamlineScatterChart,
    mark: ChartMark.scatter,
    series: series,
    semanticLabel: semanticLabel,
    xAxis: RawChartXAxis.linear,
    categories: null,
    formatX: formatX,
    formatY: formatY,
    height: height,
    yIncludesZero: yIncludesZero,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    emptyLabel: emptyLabel,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(DoubleProperty('height', height));
  }
}

/// A small line chart without a surface or a scale, for a line of text or a
/// tile. The last value is marked.
///
/// ```dart
/// const StreamlineSparkline(
///   values: [3, 4, 2, 5, 4, 6],
///   semanticLabel: 'Passengers, rising',
/// )
/// ```
///
/// {@category Charts}
class StreamlineSparkline extends StatelessWidget {
  /// A sparkline of [values].
  const StreamlineSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.width = 96,
    this.height = 28,
    this.style,
  });

  /// The values, in order; null where one is missing.
  final List<double?> values;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// Its style, over [StreamlineThemeData.chartStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) =>
      dressed(context, [style, StreamlineTheme.of(context).chartStyle], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: StreamlinePaint(
        size: Size(width, height),
        painter: _Spark(
          values,
          seriesInk(
            m,
            0,
            ground: streamlineOnEnamel(context) ? m.enamel : m.colors.page,
          ),
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('values', values.length))
      ..add(StringProperty('semanticLabel', semanticLabel));
  }
}

class _Spark extends CustomPainter {
  _Spark(this.values, this.ink, {required this.rtl});

  final List<double?> values;
  final Color ink;
  final bool rtl;

  // Room for the last value's marker at either end.
  static const double _pad = 4;

  @override
  void paint(Canvas c, Size s) {
    final known = values.nonNulls;
    if (known.isEmpty) return;
    final least = known.reduce(math.min), most = known.reduce(math.max);
    var run = <Offset>[];
    Offset? last;
    void finish() {
      if (run.length > 1) trace(c, run, ink, width: 2);
      if (run.length == 1) c.disc(run.single, 1.4, Ink(ink));
      run = [];
    }

    for (final (i, v) in values.indexed) {
      if (v == null) {
        finish();
        continue;
      }
      final along = values.length == 1 ? 0.5 : i / (values.length - 1);
      // Values that never change run along the middle.
      final up = most == least ? 0.5 : (v - least) / (most - least);
      last = Offset(
        _pad + (s.width - 2 * _pad) * (rtl ? 1 - along : along),
        _pad + (s.height - 2 * _pad) * (1 - up),
      );
      run.add(last);
    }
    finish();
    if (last != null) c.disc(last, 3.4, Ink(ink));
  }

  @override
  bool shouldRepaint(_Spark old) =>
      !listEquals(old.values, values) || old.ink != ink || old.rtl != rtl;
}
