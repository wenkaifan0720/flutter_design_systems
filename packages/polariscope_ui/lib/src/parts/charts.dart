import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/relief.dart';
import '../material/resting.dart';
import '../material/moulding.dart';
import '../material/stress.dart';
import '../material/surface.dart';
import '../theme/colors.dart';
import '../theme/dye.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';

/// One series of a chart: a label and its points.
///
/// {@category Charts}
typedef PolariscopeChartSeries = RawChartSeries;

/// A point of a series, with `x` and `y`; `y` is null for a missing value.
///
/// {@category Charts}
typedef PolariscopeChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
///
/// {@category Charts}
typedef PolariscopeChartXAxis = RawChartXAxis;

/// A picked point: the index of its series and its own.
///
/// {@category Charts}
typedef PolariscopeChartPointRef = RawChartPointRef;

/// A slice of a donut chart.
///
/// {@category Charts}
typedef PolariscopePieSlice = RawPieSlice;

/// A cell of a heatmap: its row and its column.
///
/// {@category Charts}
typedef PolariscopeHeatmapCell = RawHeatmapCell;

/// How a chart writes its values, such as with a unit or with decimals.
///
/// {@category Charts}
typedef PolariscopeChartValueFormat = RawChartValueFormat;

/// The colour of series [index] in a chart.
///
/// The first is [PolariscopeColors.key]. Then come the colours for information,
/// success, warning and errors, except one that is too close to the first.
Color polariscopeSeriesInk(PolariscopeColors c, int index) {
  final (hue, hued) = polariscopeHueOf(c.key);
  final inks = [
    c.key,
    for (final s in [c.info, c.success, c.warning, c.danger])
      if (!hued || !polariscopeHuesNear(hue, polariscopeHueOf(s).$1)) s,
    c.inkSoft,
  ];
  return RawPalette.seriesColor(inks, index, on: [c.stage], ratio: 3);
}

/// The space between the plot and the edge of the plastic behind it.
const EdgeInsets _kPlateOut = EdgeInsets.fromLTRB(10, 14, 10, 8);

/// How strongly a value picked with the keyboard presses the plastic.
const double _kPickForce = 0.85;

/// The text style of a chart's scale, at the user's text size.
TextStyle _labels(BuildContext context) {
  final theme = PolariscopeTheme.of(context);
  final caption = theme.textTheme.caption;
  return caption.copyWith(
    color: theme.colors.inkSoft,
    fontFeatures: const [FontFeature.tabularFigures()],
    fontSize: MediaQuery.textScalerOf(context).scale(caption.fontSize ?? 12),
  );
}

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

void _text(
  Canvas canvas,
  String words,
  TextStyle style,
  Offset at, {
  required TextDirection direction,
  double alignX = 0,
  double alignY = 0,
}) {
  final painter = TextPainter(
    text: TextSpan(text: words, style: style),
    textDirection: direction,
    maxLines: 1,
  )..layout();
  painter.paint(
    canvas,
    at - Offset(painter.width * alignX, painter.height * alignY),
  );
  painter.dispose();
}

/// The plastic behind a chart. [load] is where a value picked with the keyboard
/// presses it.
class _PlotPlate extends StatelessWidget {
  const _PlotPlate({
    required this.rect,
    this.load,
    this.radius = 12,
    this.focused = false,
  });

  final Rect rect;
  final Offset? load;
  final double radius;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final at = load;
    return Positioned.fromRect(
      rect: rect,
      child: Moulding(
        mould: Mould(
          ground: groundOf(context),
          radius: radius,
          plate: true,
          // On a card the marks stand on the card's own plastic.
          clear: Relief.maybeOf(context) != null,
          loads: [
            if (at != null) PolariscopeLoad(at - rect.topLeft, _kPickForce, 9),
          ],
        ),
        focused: focused,
        child: const Calm(child: SizedBox.expand()),
      ),
    );
  }
}

/// The values of the picked point in a small box.
class _Readout extends StatelessWidget {
  const _Readout({required this.title, required this.rows});

  final String title;
  final List<(Color, String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final text = theme.textTheme.small.copyWith(color: c.ink);
    // It stands clear of the pointer and lets it through to the plot.
    return IgnorePointer(
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Moulding(
            mould: Mould(
              ground: c.raised,
              radius: theme.shapes.small,
              plate: true,
              // It floats over the chart: the press under it is the chart's.
              inherit: false,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: text.copyWith(
                      fontVariations: const [FontVariation.weight(620)],
                    ),
                  ),
                  for (final (ink, label, value) in rows)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Swatch(ink),
                        const Gap(6),
                        Flexible(
                          child: Text(
                            label,
                            style: text.copyWith(color: c.inkSoft),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Gap(8),
                        Text(
                          value,
                          style: text.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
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
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.ink);

  final Color ink;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 8,
    child: DecoratedBox(
      decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
    ),
  );
}

/// Places the box above [anchor], or below it at the top of the chart.
class _ReadoutLayout extends SingleChildLayoutDelegate {
  _ReadoutLayout(this.anchor, this.gap);

  final Offset anchor;
  final double gap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final double x = (anchor.dx - child.width / 2).clamp(
      0.0,
      math.max(0.0, size.width - child.width),
    );
    var y = anchor.dy - gap - child.height;
    if (y < 0) y = anchor.dy + gap;
    final double top = y.clamp(0.0, math.max(0.0, size.height - child.height));
    return Offset(x, top);
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) =>
      old.anchor != anchor || old.gap != gap;
}

class _Legend extends StatelessWidget {
  const _Legend(this.entries);

  final List<(Color, String)> entries;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return ExcludeSemantics(
      child: Wrap(
        spacing: 16,
        runSpacing: 6,
        children: [
          for (final (ink, label) in entries)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Swatch(ink),
                const Gap(6),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.small.copyWith(
                      color: theme.colors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

enum _Mark { line, area, bar, scatter }

/// A dot in a chart, with the space around it.
class _Dot {
  const _Dot(this.at, this.ink, this.r);

  final Offset at;
  final Color ink;
  final double r;

  Path get room => Path()..addOval(Rect.fromCircle(center: at, radius: r + 2));
}

/// Draws the scale and the values of a line, area, bar or scatter chart.
class _Painter extends CustomPainter {
  _Painter({
    required this.details,
    required this.mark,
    required this.colors,
    required this.labels,
    required this.direction,
    required this.inks,
  });

  final RawChartDetails details;
  final _Mark mark;
  final PolariscopeColors colors;
  final TextStyle labels;
  final TextDirection direction;
  final List<Color> inks;

  bool get _focused => details.states.contains(WidgetState.focused);

  double get _base {
    final d = details;
    return d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final dots = switch (mark) {
      _Mark.line || _Mark.area => _dotsOnLines(),
      _Mark.scatter => _dotsAlone(),
      _Mark.bar => const <_Dot>[],
    };
    final all = (Offset.zero & size).inflate(8);
    // The points are cut free of the lines, down to what the chart stands on.
    canvas.save();
    clipOut(canvas, all, [for (final dot in dots) dot.room]);
    _axes(canvas);
    switch (mark) {
      case _Mark.line || _Mark.area:
        _lines(canvas, filled: mark == _Mark.area);
      case _Mark.bar:
        _bars(canvas);
      case _Mark.scatter:
    }
    canvas.restore();
    for (final (i, dot) in dots.indexed) {
      // Where two are close, the later one is cut free of the other.
      final over = [
        for (final next in dots.skip(i + 1))
          if ((next.at - dot.at).distance < next.r + 2 + dot.r) next.room,
      ];
      canvas.save();
      clipOut(canvas, all, over);
      canvas
        ..drawCircle(dot.at, dot.r, Paint()..color = dot.ink)
        ..restore();
    }
    // Keyboard focus on the picked mark: a ring in the ink.
    if (_picked case final at? when _focused && mark != _Mark.bar) {
      canvas.drawCircle(
        at,
        mark == _Mark.scatter ? 11 : 10,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = colors.ink,
      );
    }
  }

  /// Where the picked point is; null for none.
  Offset? get _picked {
    final a = details.active;
    return a == null ? null : _at(details.series[a.series].points[a.index]);
  }

  Offset? _at(RawChartPoint p) => switch (p.y) {
    final y? => Offset(details.x.map(p.x), details.y.map(y)),
    _ => null,
  };

  /// The dots on the lines: at each point when there is enough space, at a
  /// point that stands alone, and a larger one at the picked point.
  List<_Dot> _dotsOnLines() {
    final d = details, a = d.active;
    final n = d.series.fold(0, (m, s) => math.max(m, s.points.length));
    final dotted = n > 1 && d.plotArea.width / (n - 1) >= 22;
    final still = <_Dot>[], picked = <_Dot>[];
    for (final (i, s) in d.series.indexed) {
      final ink = inks[i % inks.length];
      for (final (j, p) in s.points.indexed) {
        final at = _at(p);
        if (at == null) continue;
        bool open(int j) =>
            j < 0 || j >= s.points.length || s.points[j].y == null;
        if (a != null && a.index == j) {
          picked.add(_Dot(at, ink, 5));
        } else if (dotted || open(j - 1) && open(j + 1)) {
          still.add(_Dot(at, ink, 3));
        }
      }
    }
    return [...still, ...picked];
  }

  /// The dots of a scatter chart, the picked one larger.
  List<_Dot> _dotsAlone() {
    final a = details.active;
    return [
      for (final (i, s) in details.series.indexed)
        for (final (j, p) in s.points.indexed)
          if (_at(p) case final at?)
            _Dot(
              at,
              inks[i % inks.length],
              a != null && a.series == i && a.index == j ? 5.5 : 4,
            ),
    ];
  }

  void _axes(Canvas canvas) {
    final d = details;
    final plot = d.plotArea;
    final rtl = direction == TextDirection.rtl;
    final grid = Paint()
      ..color = colors.rule
      ..strokeWidth = 1;
    // Value labels closer than a line apart (a short plot at large text) name
    // every other rule, or every third; the rules all stay.
    final values = d.yTicks;
    var every = 1;
    if (values.length > 1) {
      final line = TextPainter(
        text: TextSpan(text: values.first.label, style: labels),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final apart = (values[1].position - values[0].position).abs();
      if (apart > 0) every = math.max(1, ((line.height + 2) / apart).ceil());
      line.dispose();
    }
    for (var i = 0; i < values.length; i++) {
      final t = values[i];
      canvas.drawLine(
        Offset(plot.left, t.position),
        Offset(plot.right, t.position),
        grid,
      );
      if (i % every != 0) continue;
      _text(
        canvas,
        t.label,
        labels,
        Offset(
          rtl
              ? plot.right + _kPlateOut.right + 8
              : plot.left - _kPlateOut.left - 8,
          t.position,
        ),
        direction: direction,
        alignX: rtl ? 0 : 1,
        alignY: 0.5,
      );
    }
    final ticks = d.xTicks;
    final painters = [
      for (final t in ticks)
        TextPainter(
          text: TextSpan(text: t.label, style: labels),
          textDirection: direction,
          maxLines: 1,
        )..layout(),
    ];
    bool clearAt(int step) {
      for (var i = 0; i + step < ticks.length; i += step) {
        final j = i + step;
        final apart = (ticks[j].position - ticks[i].position).abs();
        if (apart - (painters[i].width + painters[j].width) / 2 < 8) {
          return false;
        }
      }
      return true;
    }

    var step = 1;
    while (step < ticks.length && !clearAt(step)) {
      step++;
    }
    for (var i = 0; i < ticks.length; i += step) {
      final p = painters[i];
      final left = ticks[i].position - p.width / 2;
      if (left >= 0 && left + p.width <= d.size.width) {
        p.paint(canvas, Offset(left, plot.bottom + _kPlateOut.bottom + 6));
      }
    }
    for (final p in painters) {
      p.dispose();
    }
    if (mark != _Mark.scatter) {
      canvas.drawLine(
        Offset(plot.left, _base),
        Offset(plot.right, _base),
        Paint()
          ..color = colors.inkFaint
          ..strokeWidth = 1,
      );
    }
  }

  void _lines(Canvas canvas, {required bool filled}) {
    final d = details;
    final plot = d.plotArea;
    final base = _base;
    for (final (i, s) in d.series.indexed) {
      final ink = inks[i % inks.length];
      final runs = <List<Offset>>[[]];
      for (final p in s.points) {
        final y = p.y;
        if (y == null) {
          if (runs.last.isNotEmpty) runs.add([]);
          continue;
        }
        runs.last.add(Offset(d.x.map(p.x), d.y.map(y)));
      }
      for (final run in runs.where((r) => r.isNotEmpty)) {
        final path = Path()..moveTo(run.first.dx, run.first.dy);
        for (final o in run.skip(1)) {
          path.lineTo(o.dx, o.dy);
        }
        if (filled && run.length > 1) {
          canvas.drawPath(
            Path.from(path)
              ..lineTo(run.last.dx, base)
              ..lineTo(run.first.dx, base)
              ..close(),
            Paint()..color = ink.withValues(alpha: 0.16),
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..color = ink,
        );
      }
    }
    final a = details.active;
    if (a == null) return;
    final x = d.x.map(d.series[a.series].points[a.index].x);
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, base),
      Paint()
        ..color = colors.inkFaint
        ..strokeWidth = 1,
    );
  }

  void _bars(Canvas canvas) {
    final d = details;
    final band = d.x as RawBandScale;
    final base = _base;
    final n = math.max(1, d.series.length);
    final inner = n > 1 ? 4.0 : 0.0;
    final w = math.min(
      48.0,
      math.max(2.0, (band.bandwidth - inner * (n - 1)) / n),
    );
    final group = w * n + inner * (n - 1);
    final rtl = direction == TextDirection.rtl;
    final a = details.active;
    for (final (i, s) in d.series.indexed) {
      final ink = inks[i % inks.length];
      for (final (j, p) in s.points.indexed) {
        final y = p.y;
        if (y == null) continue;
        final slot = rtl ? n - 1 - i : i;
        final left = band.map(p.x) - group / 2 + slot * (w + inner);
        final top = d.y.map(y);
        var r = Rect.fromLTRB(
          left,
          math.min(top, base),
          left + w,
          math.max(top, base),
        );
        // Zero: a 2 px stub on the floor, in the series' ink.
        if (r.height < 2) r = Rect.fromLTWH(left, base - 2, w, 2);
        final radius = Radius.circular(math.min(4, math.min(w, r.height) / 2));
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, radius),
          Paint()..color = ink,
        );
        if (a != null && a.series == i && a.index == j && _focused) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              r.inflate(3),
              radius + const Radius.circular(3),
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = colors.ink,
          );
        }
      }
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Painter old) =>
      old.details != details ||
      old.mark != mark ||
      old.colors != colors ||
      old.labels != labels ||
      old.direction != direction ||
      !listEquals(old.inks, inks);
}

/// A line, area, bar or scatter chart.
class _Cartesian extends StatelessWidget {
  const _Cartesian({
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
  });

  final _Mark mark;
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

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = _labels(context);
    final grown = MediaQuery.textScalerOf(context).scale(12) / 12;
    final inks = [
      for (var i = 0; i < series.length; i++) polariscopeSeriesInk(c, i),
    ];
    final empty = series.every((s) => s.points.every((p) => p.y == null));
    final words =
        formatX ??
        (xAxis == RawChartXAxis.linear && categories != null
            ? (double x) => _xWords(l, xAxis, x, categories, null)
            : null);
    final room = EdgeInsetsDirectional.fromSTEB(
      10 + 30 * grown,
      _kPlateOut.top + 6,
      _kPlateOut.right + 6,
      _kPlateOut.bottom + 22 + 18 * grown,
    ).resolve(direction);
    final chart = SizedBox(
      height: height,
      child: RawChart(
        series: series,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        xAxis: xAxis,
        categories: categories,
        formatX: words,
        formatY: formatY,
        yIncludesZero: yIncludesZero,
        picking: mark == _Mark.scatter
            ? RawChartPicking.nearest
            : RawChartPicking.alongX,
        onActivePointChanged: onActivePointChanged,
        padding: room,
        yLabelGutter: (ticks) => math.max(
          0,
          RawScaleTick.widestLabel(
                ticks,
                style: labels,
                textDirection: direction,
              ) +
              _kPlateOut.left +
              8 -
              (direction == TextDirection.rtl ? room.right : room.left),
        ),
        builder: (context, d) {
          final a = d.active;
          final at = d.activePosition;
          Offset? load;
          if (a != null) {
            final p = d.series[a.series].points[a.index];
            final y = p.y;
            if (y != null) load = Offset(d.x.map(p.x), d.y.map(y));
          }
          return Stack(
            clipBehavior: Clip.none,
            children: [
              _PlotPlate(
                rect: _kPlateOut.inflateRect(d.plotArea),
                load: d.activeBy == null ? load : null,
                focused: d.states.contains(WidgetState.focused),
              ),
              CustomPaint(
                size: d.size,
                painter: _Painter(
                  details: d,
                  mark: mark,
                  colors: c,
                  labels: labels,
                  direction: direction,
                  inks: inks,
                ),
              ),
              if (empty)
                Positioned.fromRect(
                  rect: d.plotArea,
                  child: IgnorePointer(
                    child: Center(
                      child: Text(
                        emptyLabel ?? l.noResultsLabel,
                        style: theme.textTheme.small.copyWith(color: c.inkSoft),
                      ),
                    ),
                  ),
                ),
              if (a != null && at != null)
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _ReadoutLayout(
                      at,
                      d.activeBy == PointerDeviceKind.touch ? 40 : 16,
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
                          if ((mark != _Mark.scatter || i == a.series) &&
                              a.index < s.points.length &&
                              s.points[a.index].y != null)
                            (
                              inks[i % inks.length],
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
        chart,
        const SizedBox(height: 12),
        _Legend([
          for (final (i, s) in series.indexed) (inks[i % inks.length], s.label),
        ]),
      ],
    );
  }
}

/// A line chart.
///
/// A pointer, a finger or the arrow keys show the values of a point.
///
/// ```dart
/// PolariscopeLineChart(
///   semanticLabel: 'Focus hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   series: const [
///     PolariscopeChartSeries(
///       label: 'Focus',
///       points: [
///         PolariscopeChartPoint(0, 3),
///         PolariscopeChartPoint(1, 4.5),
///         PolariscopeChartPoint(2, 2),
///         PolariscopeChartPoint(3, 5),
///         PolariscopeChartPoint(4, 3.5),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class PolariscopeLineChart extends StatelessWidget {
  /// A line for each of the [series].
  const PolariscopeLineChart({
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
    this.emptyLabel,
    this.style,
  });

  /// The series.
  final List<PolariscopeChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// What the x values are.
  final PolariscopeChartXAxis xAxis;

  /// The names of whole x values, as days or months.
  final List<String>? categories;

  /// Writes an x value.
  final String Function(double value)? formatX;

  /// Writes a y value.
  final String Function(double value)? formatY;

  /// Whether the y scale starts at zero.
  final bool yIncludesZero;

  /// Its height.
  final double height;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<PolariscopeChartPointRef?>? onActivePointChanged;

  /// Shown when there are no values; a text in the app's language when null.
  final String? emptyLabel;

  /// Its style, over [PolariscopeThemeData.chartStyle].
  ///
  /// Uses `foregroundColor`, `textStyle` and `sideColor`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the first series.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).chartStyle,
  ], _build);

  Widget _build(BuildContext context) => _chart(_Mark.line, yIncludesZero);

  Widget _chart(_Mark mark, bool zero) => _Cartesian(
    mark: mark,
    series: series,
    semanticLabel: semanticLabel,
    xAxis: xAxis,
    categories: categories,
    formatX: formatX,
    formatY: formatY,
    height: height,
    yIncludesZero: zero,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    emptyLabel: emptyLabel,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(EnumProperty('xAxis', xAxis))
      ..add(DoubleProperty('height', height));
  }
}

/// A line chart with the area below each line filled, for amounts.
///
/// Its scale always starts at zero.
///
/// {@category Charts}
class PolariscopeAreaChart extends PolariscopeLineChart {
  /// An area for each of the [series].
  const PolariscopeAreaChart({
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
    super.emptyLabel,
    super.style,
  }) : super(yIncludesZero: true);

  @override
  Widget _build(BuildContext context) => _chart(_Mark.area, true);
}

/// A bar chart.
///
/// Its scale always starts at zero.
///
/// {@category Charts}
class PolariscopeBarChart extends StatelessWidget {
  /// A bar for each category and each of the [series].
  const PolariscopeBarChart({
    super.key,
    required this.series,
    required this.categories,
    required this.semanticLabel,
    this.formatY,
    this.height = 220,
    this.semanticSummary,
    this.onActivePointChanged,
    this.emptyLabel,
    this.style,
  });

  /// The series. The `x` of a point is the index of its category.
  final List<PolariscopeChartSeries> series;

  /// The categories, in order.
  final List<String> categories;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes a value.
  final String Function(double value)? formatY;

  /// Its height.
  final double height;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the picked bar, or with null when none is picked any more.
  final ValueChanged<PolariscopeChartPointRef?>? onActivePointChanged;

  /// Shown when there are no values; a text in the app's language when null.
  final String? emptyLabel;

  /// Its style, over [PolariscopeThemeData.chartStyle], as in
  /// [PolariscopeLineChart.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).chartStyle,
  ], _build);

  Widget _build(BuildContext context) => _Cartesian(
    mark: _Mark.bar,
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
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(IntProperty('categories', categories.length));
  }
}

/// A chart of points with two numbers each, such as weight and height.
///
/// {@category Charts}
class PolariscopeScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const PolariscopeScatterChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.formatX,
    this.formatY,
    this.height = 240,
    this.semanticSummary,
    this.onActivePointChanged,
    this.emptyLabel,
    this.style,
  });

  /// The series.
  final List<PolariscopeChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Writes an x value.
  final String Function(double value)? formatX;

  /// Writes a y value.
  final String Function(double value)? formatY;

  /// Its height.
  final double height;

  /// What a screen reader reads about the data; null builds a sentence from it.
  final String? semanticSummary;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<PolariscopeChartPointRef?>? onActivePointChanged;

  /// Shown when there are no values; a text in the app's language when null.
  final String? emptyLabel;

  /// Its style, over [PolariscopeThemeData.chartStyle], as in
  /// [PolariscopeLineChart.style].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).chartStyle,
  ], _build);

  Widget _build(BuildContext context) => _Cartesian(
    mark: _Mark.scatter,
    series: series,
    semanticLabel: semanticLabel,
    xAxis: RawChartXAxis.linear,
    categories: null,
    formatX: formatX,
    formatY: formatY,
    height: height,
    yIncludesZero: false,
    semanticSummary: semanticSummary,
    onActivePointChanged: onActivePointChanged,
    emptyLabel: emptyLabel,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('series', series.length));
  }
}

/// A small line chart without axes and names, beside a number or in a table.
///
/// ```dart
/// const PolariscopeSparkline(
///   values: [3, 4, 2, 5, 4, 6],
///   semanticLabel: 'Focus, rising',
/// )
/// ```
///
/// {@category Charts}
class PolariscopeSparkline extends StatelessWidget {
  /// A sparkline of [values].
  const PolariscopeSparkline({
    super.key,
    required this.values,
    required this.semanticLabel,
    this.color,
    this.width = 96,
    this.height = 28,
    this.style,
  });

  /// The values, in order; null where one is missing.
  final List<double?> values;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The colour of the line; that of main buttons when null.
  final Color? color;

  /// The width.
  final double width;

  /// The height.
  final double height;

  /// Its style, over [PolariscopeThemeData.chartStyle].
  ///
  /// Uses `backgroundColor`, and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the line, unless [color] is set.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).chartStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _Spark(
            values: values,
            ink: color ?? c.key,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('values', values.length));
  }
}

class _Spark extends CustomPainter {
  _Spark({required this.values, required this.ink, required this.rtl});

  final List<double?> values;
  final Color ink;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final known = values.whereType<double>();
    if (known.isEmpty) return;
    final lo = known.reduce(math.min);
    final hi = known.reduce(math.max);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    const pad = 4.0;
    final n = values.length;
    Offset at(int i, double v) {
      final f = n == 1 ? 0.5 : i / (n - 1);
      final x = pad + (size.width - 2 * pad) * (rtl ? 1 - f : f);
      return Offset(x, pad + (size.height - 2 * pad) * (1 - (v - lo) / span));
    }

    final path = Path();
    var open = false;
    Offset? last;
    for (var i = 0; i < n; i++) {
      final v = values[i];
      if (v == null) {
        open = false;
        continue;
      }
      final o = at(i, v);
      open ? path.lineTo(o.dx, o.dy) : path.moveTo(o.dx, o.dy);
      open = true;
      last = o;
    }
    canvas.save();
    // The last point is cut free of the line, on whatever the words stand on.
    clipOut(canvas, (Offset.zero & size).inflate(1), [
      if (last case final last?)
        Path()..addOval(Rect.fromCircle(center: last, radius: 4.5)),
    ]);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = ink,
    );
    canvas.restore();
    if (last != null) canvas.drawCircle(last, 3, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Spark old) =>
      !listEquals(old.values, values) || old.ink != ink || old.rtl != rtl;
}

/// A ring that shows the shares of a whole.
///
/// A pointer, a finger or the arrow keys show the name and the value of a slice
/// in the middle.
///
/// {@category Charts}
class PolariscopeDonutChart extends StatelessWidget {
  /// A ring of [slices].
  const PolariscopeDonutChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.center,
    this.size = 200,
    this.formatValue,
    this.semanticSummary,
    this.onActiveSliceChanged,
    this.style,
  });

  /// The slices.
  final List<PolariscopePieSlice> slices;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Shown in the middle while no slice is picked, such as the total.
  final Widget? center;

  /// The diameter.
  final double size;

  /// Writes a value.
  final String Function(double value)? formatValue;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Called with the index of the picked slice, or with null when none is
  /// picked any more.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Its style, over [PolariscopeThemeData.donutChartStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the first slice.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).donutChartStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    // The ring is 13% of the diameter, 18 px at least.
    final hole = 1 - math.max(18.0, size * 0.13) / (size / 2);
    final inks = [
      for (var i = 0; i < slices.length; i++) polariscopeSeriesInk(c, i),
    ];
    final donut = SizedBox.square(
      dimension: size,
      child: RawPieChart(
        slices: slices,
        semanticLabel: semanticLabel,
        semanticSummary: semanticSummary,
        holeRadius: hole,
        formatValue: formatValue,
        onActiveSliceChanged: onActiveSliceChanged,
        builder: (context, d) {
          final a = d.active;
          final band = d.radius - d.holeRadius;
          final mid = d.radius - band / 2;
          final load = a == null || d.activeBy != null
              ? null
              : d.centre +
                    Offset(
                      math.cos(d.slices[a].midAngle) * mid,
                      math.sin(d.slices[a].midAngle) * mid,
                    );
          final ring = Rect.fromCircle(center: d.centre, radius: d.radius);
          return Stack(
            children: [
              Positioned.fromRect(
                rect: ring,
                child: Moulding(
                  kind: PolariscopeDonutChart,
                  mould: Mould(
                    ground: groundOf(context),
                    shape: MouldShape.ring,
                    radius: d.radius,
                    ringInner: d.radius - band,
                    loads: [
                      if (load != null)
                        PolariscopeLoad(
                          load - ring.topLeft,
                          _kPickForce,
                          band * 0.6,
                        ),
                    ],
                  ),
                  // The keyboard's focus turns the analyser over the ring,
                  // before the keys pick a slice and while they do.
                  focused: d.states.contains(WidgetState.focused),
                ),
              ),
              CustomPaint(
                size: d.size,
                painter: _Arcs(
                  details: d,
                  inks: inks,
                  band: band,
                  focusInk: c.ink,
                ),
              ),
              Positioned.fill(
                child: Center(
                  child: a == null
                      ? (center == null
                            ? const SizedBox.shrink()
                            : AppContent.orWords(center!))
                      : ExcludeSemantics(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                slices[a].label,
                                style: theme.textTheme.small.copyWith(
                                  color: c.inkSoft,
                                ),
                              ),
                              Text(
                                formatValue?.call(slices[a].value) ??
                                    l.formatDecimal(slices[a].value),
                                style: theme.textTheme.title.copyWith(
                                  color: c.ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        donut,
        const SizedBox(height: 14),
        _Legend([
          for (final (i, s) in slices.indexed) (inks[i % inks.length], s.label),
        ]),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('slices', slices.length))
      ..add(DoubleProperty('size', size));
  }
}

/// How far the slices move back from the edge with the keyboard focus.
const double _kArcPull = 3;

class _Arcs extends CustomPainter {
  _Arcs({
    required this.details,
    required this.inks,
    required this.band,
    required this.focusInk,
  });

  final RawPieChartDetails details;
  final List<Color> inks;
  final double band;
  final Color focusInk;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    // The ink keeps 4 px inside the ring's plastic, both sides; under the
    // keys' focus it pulls back further, as a print's ink does, so the
    // tinted plastic shows on both sides of it.
    final focused = d.states.contains(WidgetState.focused);
    final r = d.radius - band / 2;
    final width = band - 8 - (focused ? 2 * _kArcPull : 0);
    final rect = Rect.fromCircle(center: d.centre, radius: r);
    final gap = d.slices.length > 1 ? 3 / r : 0.0;
    for (final (i, s) in d.slices.indexed) {
      // Counter-clockwise (negative) right to left.
      final turn = s.sweepAngle.sign;
      if (s.sweepAngle.abs() <= gap) continue;
      canvas.drawArc(
        rect,
        s.startAngle + turn * gap / 2,
        s.sweepAngle - turn * gap,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = inks[i % inks.length],
      );
    }
    final a = d.active;
    if (a != null && d.states.contains(WidgetState.focused)) {
      final s = d.slices[a];
      canvas.drawArc(
        Rect.fromCircle(center: d.centre, radius: d.radius + 4),
        s.startAngle,
        s.sweepAngle,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = focusInk,
      );
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Arcs old) =>
      old.details != details ||
      !listEquals(old.inks, inks) ||
      old.band != band ||
      old.focusInk != focusInk;
}

/// A value on a dial, such as a speed.
///
/// Its colour says whether the value is good. [low], [high] and [optimum]
/// decide that.
///
/// {@category Charts}
class PolariscopeGauge extends StatelessWidget {
  /// A gauge for [value] between [min] and [max].
  const PolariscopeGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.size = 180,
    this.semanticLabel,
    this.semanticValue,
    this.valueFormat,
    this.style,
  }) : assert(min < max);

  /// The value; outside [min] and [max] it is shown at the end.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Below this the value is low; null for no such limit.
  final double? low;

  /// Above this the value is high; null for no such limit.
  final double? high;

  /// The best value. It decides whether low or high is good; the middle when
  /// null.
  final double? optimum;

  /// The label under the value.
  final Widget? label;

  /// The diameter.
  ///
  /// Below about 160 the value gets smaller than normal text, so keep it short.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader; null reads what is shown.
  final String? semanticValue;

  /// How the value is written; as a whole percentage of the scale when null.
  final PolariscopeChartValueFormat? valueFormat;

  /// Its style, over [PolariscopeThemeData.gaugeStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).gaugeStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final words = label;
    // Where the parent sets another size it stays round, in the middle.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox.square(
        dimension: size,
        child: RawGauge(
          value: value,
          min: min,
          max: max,
          low: low,
          high: high,
          optimum: optimum,
          valueFormat: valueFormat,
          semanticLabel: semanticLabel,
          semanticValue: semanticValue,
          builder: (context, d) {
            final ink = switch (d.zone) {
              RawMeterZone.optimum => c.success,
              RawMeterZone.suboptimal => c.warning,
              RawMeterZone.critical => c.danger,
            };
            return Stack(
              children: [
                Positioned.fill(
                  child: Moulding(
                    kind: PolariscopeGauge,
                    mould: Mould(ground: groundOf(context), radius: size / 2),
                  ),
                ),
                CustomPaint(
                  size: Size.square(size),
                  painter: _Dial(
                    details: d,
                    ink: ink,
                    track: c.rule,
                    tickInk: c.inkFaint,
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: Padding(
                      padding: EdgeInsets.only(top: size * 0.1),
                      // The readout keeps to the opening inside the ticks; one
                      // too large for it (a small gauge, large text, a long
                      // reading) is set smaller rather than run over them.
                      child: Center(
                        child: SizedBox(
                          width: _Dial.opening(size) * 1.5,
                          height: _Dial.opening(size) * 1.2,
                          child: ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    // Unformatted, it reads as a screen reader hears it.
                                    valueFormat == null
                                        ? RawWidgetsLocalizations.of(context)
                                              .formatPercent(d.fraction)
                                        : d.valueLabel,
                                    style: theme.textTheme.heading.copyWith(
                                      color: c.ink,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  if (words != null)
                                    DefaultTextStyle.merge(
                                      style: theme.textTheme.small.copyWith(
                                        color: c.inkSoft,
                                      ),
                                      textAlign: TextAlign.center,
                                      child: words,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

class _Dial extends CustomPainter {
  _Dial({
    required this.details,
    required this.ink,
    required this.track,
    required this.tickInk,
  });

  final RawGaugeDetails details;
  final Color ink;
  final Color track;
  final Color tickInk;

  static double _radius(double side) => side / 2 - 16;

  static double _stroke(double side) => math.max(6.0, side * 0.05);

  /// The radius of the space inside the scale of a dial that is [side] wide.
  static double opening(double side) =>
      math.max(0, _radius(side) - _stroke(side) / 2 - 13);

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final centre = size.center(Offset.zero);
    final r = _radius(size.width);
    final rect = Rect.fromCircle(center: centre, radius: r);
    final stroke = _stroke(size.width);
    Paint arc(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, d.startAngle, d.sweepAngle, false, arc(track));
    final to = d.valueAngle - d.startAngle;
    if (to.abs() > 1e-3) {
      canvas.drawArc(rect, d.startAngle, to, false, arc(ink));
    }
    final tick = Paint()
      ..color = tickInk
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final t in d.ticks) {
      final a = t.position;
      canvas.drawLine(
        centre + RawGaugeDetails.offsetOf(a, r - stroke / 2 - 6),
        centre + RawGaugeDetails.offsetOf(a, r - stroke / 2 - 11),
        tick,
      );
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Dial old) =>
      old.details != details ||
      old.ink != ink ||
      old.track != track ||
      old.tickInk != tickInk;
}

/// A chart that shows each value of a table as a colour, such as hours by days.
///
/// A pointer, a finger or the arrow keys show one value.
///
/// {@category Charts}
class PolariscopeHeatmap extends StatelessWidget {
  /// A chart of [values].
  const PolariscopeHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.formatValue,
    this.semanticSummary,
    this.showLegend = true,
    this.onActiveCellChanged,
    this.style,
  });

  /// The values, a list for each row; null for a missing one.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The value of the lightest cell; null uses the lowest value.
  final double? min;

  /// The value of the strongest colour; the highest value when null.
  final double? max;

  /// Writes a value.
  final String Function(double value)? formatValue;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Whether the colours are explained under the chart.
  final bool showLegend;

  /// Called with the picked cell, or with null when none is picked any more.
  final ValueChanged<PolariscopeHeatmapCell?>? onActiveCellChanged;

  /// Its style, over [PolariscopeThemeData.heatmapStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `textStyle`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the cells.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).heatmapStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final labels = _labels(context);
    final direction = Directionality.of(context);
    double widest(List<String> words) => words.fold(0.0, (m, w) {
      final p = TextPainter(
        text: TextSpan(text: w, style: labels),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final width = p.width;
      p.dispose();
      return math.max(m, width);
    });
    final start = widest(rowLabels) + 12;
    final top = (labels.fontSize ?? 12) * 1.4 + 8;
    final columnRoom = widest(columnLabels) + 8;
    final rows = values.length;
    // The scale's two ends, for the key; none without a value.
    final known = [for (final row in values) ...row.nonNulls];
    final least = min ?? (known.isEmpty ? null : known.reduce(math.min));
    final most = max ?? (known.isEmpty ? null : known.reduce(math.max));
    String written(double v) => formatValue?.call(v) ?? l.formatDecimal(v);
    final chart = LayoutBuilder(
      builder: (context, constraints) {
        final columns = values.fold(0, (m, r) => math.max(m, r.length));
        final cell = columns == 0
            ? 24.0
            : ((constraints.maxWidth - start - 12) / columns).clamp(14.0, 40.0);
        return SizedBox(
          height: top + rows * cell + 12,
          child: RawHeatmap(
            values: values,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
            semanticLabel: semanticLabel,
            semanticSummary: semanticSummary,
            min: min,
            max: max,
            formatValue: formatValue,
            onActiveCellChanged: onActiveCellChanged,
            padding: EdgeInsetsDirectional.fromSTEB(start, top, 12, 12),
            builder: (context, d) {
              final a = d.active;
              final picked = a == null ? null : d.cellRect(a);
              final v = a == null ? null : d.valueAt(a);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  _PlotPlate(
                    rect: d.grid.inflate(6),
                    load: d.activeBy == null ? picked?.center : null,
                    radius: cornerOf(theme, 10),
                    focused: d.states.contains(WidgetState.focused),
                  ),
                  CustomPaint(
                    size: d.size,
                    painter: _Cells(
                      details: d,
                      ink: c.key,
                      empty: c.rule,
                      ground: groundOf(context),
                      labels: labels,
                      rowLabels: rowLabels,
                      columnLabels: columnLabels,
                      columnRoom: columnRoom,
                      focusInk: c.ink,
                    ),
                  ),
                  if (a != null && picked != null)
                    Positioned.fill(
                      child: CustomSingleChildLayout(
                        delegate: _ReadoutLayout(
                          picked.topCenter,
                          d.activeBy == PointerDeviceKind.touch ? 36 : 10,
                        ),
                        child: _Readout(
                          title: [
                            if (a.row < rowLabels.length) rowLabels[a.row],
                            if (a.column < columnLabels.length)
                              columnLabels[a.column],
                          ].join(', '),
                          rows: [
                            (
                              c.key,
                              l.chartValueHeader,
                              v == null
                                  ? '–'
                                  : formatValue?.call(v) ?? l.formatDecimal(v),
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
      },
    );
    if (!showLegend || least == null || most == null) return chart;
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chart,
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    Text(
                      written(least),
                      // Its style is at the reader's size already.
                      textScaler: TextScaler.noScaling,
                      style: labels,
                    ),
                    const SizedBox(width: 2),
                    for (final step in _Cells._steps)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.key.withValues(alpha: step),
                          borderRadius: BorderRadius.circular(3.5),
                        ),
                        child: const SizedBox.square(dimension: 14),
                      ),
                    const SizedBox(width: 2),
                    Text(
                      written(most),
                      textScaler: TextScaler.noScaling,
                      style: labels,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rows', rowLabels.length))
      ..add(IntProperty('columns', columnLabels.length));
  }
}

class _Cells extends CustomPainter {
  _Cells({
    required this.details,
    required this.ink,
    required this.empty,
    required this.labels,
    required this.rowLabels,
    required this.columnLabels,
    required this.columnRoom,
    required this.focusInk,
    required this.ground,
  });

  final RawHeatmapDetails details;
  final Color ink;
  final Color empty;
  final TextStyle labels;
  final List<String> rowLabels;
  final List<String> columnLabels;

  /// The width that the name of a column needs. With less, only every second or
  /// third column has its name.
  final double columnRoom;
  final Color focusInk;

  /// The colour behind the cells, so that the tint of the keyboard focus
  /// doesn't change them.
  final Color ground;

  /// The five strengths of the colour, the lightest first.
  static const List<double> _steps = [0.2, 0.38, 0.56, 0.78, 1];

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final rtl = d.textDirection == TextDirection.rtl;
    for (var row = 0; row < d.rows; row++) {
      final r0 = d.cellRect(RawHeatmapCell(row, 0));
      if (row < rowLabels.length) {
        _text(
          canvas,
          rowLabels[row],
          labels,
          Offset(rtl ? d.grid.right + 10 : d.grid.left - 10, r0.center.dy),
          direction: d.textDirection,
          alignX: rtl ? 0 : 1,
          alignY: 0.5,
        );
      }
      for (var column = 0; column < d.values[row].length; column++) {
        final cell = RawHeatmapCell(row, column);
        final r = d.cellRect(cell).deflate(1.5);
        final v = d.valueAt(cell);
        final rr = RRect.fromRectAndRadius(
          r,
          Radius.circular(math.min(4, r.shortestSide / 4)),
        );
        final solid = d.states.contains(WidgetState.focused);
        if (v == null) {
          if (solid) canvas.drawRRect(rr, Paint()..color = ground);
          canvas.drawRRect(
            rr,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = empty,
          );
          continue;
        }
        final f = d.fractionOf(v).clamp(0.0, 1.0);
        final step = _steps[(f * (_steps.length - 1)).round()];
        final cellInk = ink.withValues(alpha: step);
        canvas.drawRRect(
          rr,
          Paint()..color = solid ? Color.alphaBlend(cellInk, ground) : cellInk,
        );
      }
    }
    final columns = d.columns;
    if (columns > 0) {
      final w = d.cellRect(const RawHeatmapCell(0, 0)).width;
      final every = math.max(1, (columnRoom / w).ceil());
      for (var column = 0; column < columns; column += every) {
        if (column >= columnLabels.length) break;
        final r = d.cellRect(RawHeatmapCell(0, column));
        _text(
          canvas,
          columnLabels[column],
          labels,
          Offset(r.center.dx, d.grid.top - 8),
          direction: d.textDirection,
          alignX: 0.5,
          alignY: 1,
        );
      }
    }
    final a = d.active;
    if (a != null && d.states.contains(WidgetState.focused)) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          d.cellRect(a).inflate(1),
          const Radius.circular(5),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = focusInk,
      );
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Cells old) =>
      old.details != details ||
      old.ink != ink ||
      old.empty != empty ||
      old.labels != labels ||
      old.columnRoom != columnRoom ||
      old.focusInk != focusInk ||
      old.ground != ground;
}
