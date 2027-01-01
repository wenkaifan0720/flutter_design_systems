import 'dart:math' as math;
import 'dart:ui' show PathMetric, VertexMode, Vertices;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/lights.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A series of a chart: a name and its points.
///
/// {@category Charts}
typedef AuroraChartSeries = RawChartSeries;

/// A point of a series, with an `x` and a `y`; a `y` of null is a missing
/// value.
///
/// {@category Charts}
typedef AuroraChartPoint = RawChartPoint;

/// What is along the x axis: numbers, times or categories.
///
/// {@category Charts}
typedef AuroraChartXAxis = RawChartXAxis;

/// A point of a chart, by its series and its place in it.
///
/// {@category Charts}
typedef AuroraChartPointRef = RawChartPointRef;

/// How the values of a chart are written: what is before and after them, and
/// the decimals.
///
/// {@category Charts}
typedef AuroraChartValueFormat = RawChartValueFormat;

/// Which touches and clicks choose a point of a chart.
///
/// {@category Charts}
typedef AuroraChartInteraction = RawChartInteraction;

enum _Mark { line, area, bar, scatter }

abstract class _SeriesChart extends StatelessWidget {
  const _SeriesChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.categories,
    this.height,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.interaction = AuroraChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The series, each with its points in the order of x.
  final List<AuroraChartSeries> series;

  /// The name for a screen reader, which reads a summary of the values after
  /// it.
  final String semanticLabel;

  /// The names of the categories. The x of a point is then the number of its
  /// category, from 0.
  final List<String>? categories;

  /// The height, without the names of the series below; null is 200, or what
  /// the rows of an [AuroraBarChart] need.
  final double? height;

  /// How the values are written.
  final AuroraChartValueFormat? valueFormat;

  /// The point that is lit while no other is chosen, such as today.
  final AuroraChartPointRef? highlighted;

  /// The summary for a screen reader; null takes one made from the values.
  final String? semanticSummary;

  /// Which touches and clicks choose a point. The mouse over it and the arrow
  /// keys always do.
  final AuroraChartInteraction interaction;

  /// What is shown while there are no values; null is "no results" in the app's
  /// language.
  final String? emptyLabel;

  /// Called with the chosen point, or null when none is chosen any more.
  final ValueChanged<AuroraChartPointRef?>? onActivePointChanged;

  /// Shows the values as a table. A screen reader offers it; null: it doesn't.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AuroraThemeData.chartStyle]: the light of the chosen
  /// point and the text around the chart.
  final AuroraStyle? style;

  _Mark get _mark;

  AuroraChartXAxis get _xAxis =>
      categories == null ? AuroraChartXAxis.linear : AuroraChartXAxis.band;

  String Function(double value)? get _formatX => null;

  bool get _fromZero => true;

  Axis get _direction => Axis.horizontal;

  @override
  Widget build(BuildContext context) => _Chart(this);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('series', series.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraChartPointRef>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// Values over time or over categories, as lines.
///
/// ```dart
/// AuroraLineChart(
///   semanticLabel: 'Visits this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   series: const [
///     AuroraChartSeries(
///       label: 'Visits',
///       points: [
///         AuroraChartPoint(0, 42),
///         AuroraChartPoint(1, 58),
///         AuroraChartPoint(2, 51),
///         AuroraChartPoint(3, 74),
///         AuroraChartPoint(4, 69),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AuroraLineChart extends _SeriesChart {
  /// A line for each of [series].
  const AuroraLineChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = AuroraChartXAxis.linear,
    this.formatX,
    this.yIncludesZero = false,
    super.height,
    super.valueFormat,
    super.highlighted,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.onShowTable,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// What is along the x axis if there are no [categories].
  final AuroraChartXAxis xAxis;

  /// Writes an x value; null writes numbers or dates in the app's language.
  final String Function(double value)? formatX;

  /// Whether the scale starts at 0.
  final bool yIncludesZero;

  @override
  _Mark get _mark => _Mark.line;

  @override
  AuroraChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;

  @override
  bool get _fromZero => yIncludesZero;
}

/// Values over time or over categories, as lines with a filled area below them.
/// Use it for how much there was, and an [AuroraLineChart] for how it changed.
///
/// ```dart
/// AuroraAreaChart(
///   semanticLabel: 'Storage used',
///   categories: const ['Jan', 'Feb', 'Mar', 'Apr'],
///   valueFormat: const AuroraChartValueFormat(suffix: ' GB'),
///   series: const [
///     AuroraChartSeries(
///       label: 'Files',
///       points: [
///         AuroraChartPoint(0, 12),
///         AuroraChartPoint(1, 18),
///         AuroraChartPoint(2, 17),
///         AuroraChartPoint(3, 26),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AuroraAreaChart extends _SeriesChart {
  /// An area for each of [series].
  const AuroraAreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = AuroraChartXAxis.linear,
    this.formatX,
    super.height,
    super.valueFormat,
    super.highlighted,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.onShowTable,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// What is along the x axis if there are no [categories].
  final AuroraChartXAxis xAxis;

  /// Writes an x value; null writes numbers or dates in the app's language.
  final String Function(double value)? formatX;

  @override
  _Mark get _mark => _Mark.area;

  @override
  AuroraChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;
}

/// Values of a few categories, as columns or, with [horizontal], as rows.
///
/// ```dart
/// AuroraBarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: const AuroraChartPointRef(0, 3),
///   series: const [
///     AuroraChartSeries(
///       label: 'Hours',
///       points: [
///         AuroraChartPoint(0, 6),
///         AuroraChartPoint(1, 7.5),
///         AuroraChartPoint(2, 5),
///         AuroraChartPoint(3, 8),
///         AuroraChartPoint(4, 4),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AuroraBarChart extends _SeriesChart {
  /// A chart of [series] over [categories].
  const AuroraBarChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    required List<String> super.categories,
    this.horizontal = false,
    super.height,
    super.valueFormat,
    super.highlighted,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.onShowTable,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// Whether the bars are rows, for long names or many categories.
  final bool horizontal;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  Axis get _direction => horizontal ? Axis.vertical : Axis.horizontal;
}

/// Points with two numbers each, for how one goes with the other.
///
/// ```dart
/// AuroraScatterChart(
///   semanticLabel: 'Sleep and focus',
///   series: const [
///     AuroraChartSeries(
///       label: 'Days',
///       points: [
///         AuroraChartPoint(6, 3.5),
///         AuroraChartPoint(7.5, 5),
///         AuroraChartPoint(8, 6),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AuroraScatterChart extends _SeriesChart {
  /// The points of [series].
  const AuroraScatterChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    this.formatX,
    this.yIncludesZero = false,
    super.height,
    super.valueFormat,
    super.highlighted,
    super.semanticSummary,
    super.interaction,
    super.emptyLabel,
    super.onActivePointChanged,
    super.onShowTable,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// Writes an x value; null writes numbers in the app's language.
  final String Function(double value)? formatX;

  /// Whether the scale of the values starts at 0.
  final bool yIncludesZero;

  @override
  _Mark get _mark => _Mark.scatter;

  @override
  String Function(double value)? get _formatX => formatX;

  @override
  bool get _fromZero => yIncludesZero;
}

class _Chart extends StatelessWidget {
  const _Chart(this.chart);

  final _SeriesChart chart;

  _Mark get _mark => chart._mark;

  bool get _rows => chart._direction == Axis.vertical;

  AuroraPart _part(BuildContext context, Set<WidgetState> states) => AuroraPart(
    context,
    [chart.style, AuroraTheme.of(context).chartStyle],
    states,
  );

  @override
  Widget build(BuildContext context) {
    final rest = _part(context, const {});
    final labels = auroraChartLabels(rest);
    final scaler = MediaQuery.textScalerOf(context);
    final l = RawWidgetsLocalizations.of(context);
    final series = chart.series;
    final line = scaler.scale(labels.fontSize!) * (labels.height ?? 1.3);
    final names = _rows ? chart.categories! : const <String>[];
    final count = math.max(1, series.length);
    final plot = LayoutBuilder(
      builder: (context, box) {
        final room = _rows
            ? math.min(
                _widest(names, labels, scaler, rest.direction),
                box.maxWidth * 0.42,
              )
            : 0.0;
        // Every row is as high as the longest name needs in its room.
        final row = _rows
            ? math.max(
                _highest(names, labels, scaler, rest.direction, room) + 14,
                count * 16.0 + 14,
              )
            : 0.0;
        return SizedBox(
          height:
              chart.height ?? (_rows ? names.length * row + line + 12 : 200),
          child: RawChart(
            series: series,
            semanticLabel: chart.semanticLabel,
            semanticSummary: chart.semanticSummary,
            xAxis: chart._xAxis,
            categories: chart.categories,
            formatX: chart._formatX,
            valueFormat: chart.valueFormat,
            yIncludesZero: chart._fromZero,
            direction: chart._direction,
            tickCount: _rows ? 4 : 5,
            picking: _mark == _Mark.scatter
                ? RawChartPicking.nearest
                : RawChartPicking.alongX,
            interaction: chart.interaction,
            onActivePointChanged: chart.onActivePointChanged,
            onShowTable: chart.onShowTable,
            focusNode: chart.focusNode,
            autofocus: chart.autofocus,
            padding: EdgeInsetsDirectional.fromSTEB(
              _rows ? room + 12 : 0,
              _rows ? 4 : math.max(6, line / 2),
              6,
              line + 10,
            ),
            yLabelGutter: (ticks) =>
                RawScaleTick.widestLabel(
                  ticks,
                  style: labels,
                  textScaler: scaler,
                  textDirection: rest.direction,
                ) +
                10,
            builder: (context, details) => _plot(
              context,
              _part(context, details.states),
              details,
              labels,
              scaler,
              room,
              l,
            ),
          ),
        );
      },
    );
    if (series.length < 2) return plot;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        plot,
        const SizedBox(height: 12),
        AuroraChartLegend(
          part: rest,
          entries: [
            for (final (i, s) in series.indexed) (_key(rest, i), s.label),
          ],
        ),
      ],
    );
  }

  static double _widest(
    List<String> names,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
  ) => RawScaleTick.widestLabel(
    [for (final n in names) RawScaleTick(value: 0, position: 0, label: n)],
    style: style,
    textScaler: scaler,
    textDirection: direction,
  );

  static double _highest(
    List<String> names,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
    double width,
  ) {
    var highest = 0.0;
    final words = TextPainter(textDirection: direction, textScaler: scaler);
    for (final name in names) {
      words
        ..text = TextSpan(text: name, style: style)
        ..layout(maxWidth: math.max(1, width));
      highest = math.max(highest, words.height);
    }
    words.dispose();
    return highest;
  }

  Widget _key(AuroraPart part, int index) {
    if (_mark == _Mark.bar) {
      return AuroraSwatch(
        auroraSeriesShade(part.colors, index, chart.series.length),
      );
    }
    return CustomPaint(
      size: _mark == _Mark.scatter ? const Size.square(10) : const Size(18, 10),
      painter: _KeyPainter(
        index: index,
        color: _lineInk(part.colors, index),
        scatter: _mark == _Mark.scatter,
      ),
    );
  }

  Widget _plot(
    BuildContext context,
    AuroraPart part,
    RawChartDetails d,
    TextStyle labels,
    TextScaler scaler,
    double room,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final picked = d.active;
    final shown = picked ?? _held(d);
    final empty = d.series.every((s) => s.points.every((p) => p.y == null));
    final lit = shown == null ? const <Widget>[] : _lit(part, d, shown);
    final over = _mark == _Mark.bar || _mark == _Mark.scatter;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The light under a line lies behind it; a lit column covers its grey.
        if (!over) ...lit,
        CustomPaint(
          size: d.size,
          painter: _PlotPainter(
            details: d,
            mark: _mark,
            colors: c,
            labels: labels,
            scaler: scaler,
            room: room,
            shown: shown,
            guide: picked != null,
          ),
        ),
        if (over) ...lit,
        if (shown != null && _mark != _Mark.bar)
          CustomPaint(
            size: d.size,
            painter: _KnobPainter(
              at: _knobs(d, shown),
              first: d.positionOf(shown),
              fill: c.ink,
              ground: c.panel,
              scatter: _mark == _Mark.scatter,
            ),
          ),
        if (empty)
          Positioned.fromRect(
            rect: d.plotArea,
            child: IgnorePointer(
              child: Center(
                child: Text(
                  chart.emptyLabel ?? l.noResultsLabel,
                  textAlign: TextAlign.center,
                  style: part.text(
                    part.theme.textTheme.secondary,
                    part.ink(c.inkMuted),
                  ),
                ),
              ),
            ),
          ),
        AuroraPlotFocus(part: part, plot: d.plotArea),
        if (picked != null) _readout(part, d, picked, l),
      ],
    );
  }

  // [highlighted], where there is such a point and it has a value.
  AuroraChartPointRef? _held(RawChartDetails d) {
    final h = chart.highlighted;
    if (h == null || h.series >= d.series.length) return null;
    final points = d.series[h.series].points;
    return h.index < points.length && points[h.index].y != null ? h : null;
  }

  Widget _readout(
    AuroraPart part,
    RawChartDetails d,
    AuroraChartPointRef picked,
    RawWidgetsLocalizations l,
  ) {
    final x = d.series[picked.series].points[picked.index].x;
    String words(double y) =>
        chart.valueFormat?.format(y, l) ?? l.formatFigure(y);
    final scatter = _mark == _Mark.scatter;
    final alone = d.series.length < 2;
    return AuroraReadout(
      part: part,
      anchor: _placeOf(d, picked),
      gap: d.activeBy == PointerDeviceKind.touch ? 40 : 10,
      title: _xWords(l, x),
      rows: [
        for (final (i, s) in d.series.indexed)
          if (!scatter || i == picked.series)
            // The readout says the values given, not those on the way there.
            if (picked.index < chart.series[i].points.length)
              if (chart.series[i].points[picked.index].y case final double y)
                AuroraReadoutRow(
                  mark: alone ? null : _key(part, i),
                  label: alone ? null : s.label,
                  value: words(y),
                ),
      ],
    );
  }

  // What a readout stands clear of: the column, or the point.
  Rect _placeOf(RawChartDetails d, AuroraChartPointRef at) {
    if (_mark == _Mark.bar) {
      final columns = _barsOf(d).where((b) => b.index == at.index);
      if (_rows) {
        return columns.firstWhere((b) => b.series == at.series).rect;
      }
      return columns.map((b) => b.rect).reduce((a, b) => a.expandToInclude(b));
    }
    return Rect.fromCircle(center: d.positionOf(at), radius: 5);
  }

  String _xWords(RawWidgetsLocalizations l, double x) {
    final format = chart._formatX;
    if (format != null) return format(x);
    final names = chart.categories;
    if (names != null) {
      final i = x.round();
      return i >= 0 && i < names.length ? names[i] : '';
    }
    return chart._xAxis == RawChartXAxis.time
        ? l.formatFullDate(DateTime.fromMillisecondsSinceEpoch(x.round()))
        : l.formatFigure(x);
  }

  // Where the knobs of the picked place stand: on every line, or on the one
  // point of a scatter.
  List<Offset> _knobs(RawChartDetails d, AuroraChartPointRef at) => [
    if (_mark == _Mark.scatter)
      d.positionOf(at)
    else
      for (final (i, s) in d.series.indexed)
        if (at.index < s.points.length && s.points[at.index].y != null)
          d.positionOf(AuroraChartPointRef(i, at.index)),
  ];

  List<Widget> _lit(
    AuroraPart part,
    RawChartDetails d,
    AuroraChartPointRef at,
  ) {
    final c = part.colors;
    final key = ValueKey((at.series, at.index));
    final fill = part.look.backgroundColor;
    switch (_mark) {
      case _Mark.bar:
        final bar = _barsOf(d)
            .where((b) => b.series == at.series && b.index == at.index)
            .firstOrNull;
        if (bar == null) return const [];
        final up = _rows || bar.rect.top < _baseOf(d) - 0.5;
        return [
          AuroraLitPiece(
            key: key,
            rect: bar.rect,
            part: part,
            face: AuroraFace(
              fill: fill ?? (part.isPlain ? c.ink : c.bar),
              hairline: part.isPlain ? 0 : 0.12,
              radius: bar.radius,
              reach: 0,
              flare: part.isPlain || bar.isEmpty
                  ? null
                  : _rows
                  ? AuroraFlare(
                      width: math.min(1, 150 / bar.rect.width),
                      height: 18,
                      at: AlignmentDirectional(
                        1 - math.min(1, 130 / bar.rect.width),
                        0,
                      ),
                    )
                  : AuroraFlare(width: 1, height: 46, fromTop: up),
            ),
          ),
        ];
      case _Mark.line || _Mark.area:
        if (part.isPlain) return const [];
        final run = _runsOf(
          d,
          at.series,
        ).where((r) => r.any((p) => p.$1 == at.index)).firstOrNull;
        if (run == null || run.length < 2) return const [];
        return [
          Positioned.fill(
            key: key,
            child: AuroraFadeIn(
              child: CustomPaint(
                painter: _CurtainPainter(
                  run: [for (final (_, o) in run) o],
                  spot: d.positionOf(at),
                  base: _baseOf(d),
                  lights: part.theme.lights,
                  light: part.effects.light ?? 1,
                  rise: part.effects.rise ?? 1,
                  isDark: c.isDark,
                ),
              ),
            ),
          ),
        ];
      case _Mark.scatter:
        if (part.isPlain) return const [];
        final spot = d.positionOf(at);
        return [
          AuroraLitPiece(
            key: key,
            rect: Rect.fromCircle(center: spot, radius: 13),
            part: part,
            face: AuroraFace(
              fill: fill ?? c.lit,
              hairline: 0.16,
              radius: 13,
              reach: 0,
              flare: const AuroraFlare(width: 1, height: 22),
            ),
          ),
        ];
    }
  }
}

Color _lineInk(AuroraColors c, int index) => switch (index % 3) {
  0 => c.ink,
  1 => Color.lerp(c.value, c.ink, 0.25)!,
  _ => c.value,
};

// The strokes of a series' line: the first is whole.
List<double> _strokes(int index) => switch (index % 4) {
  0 => const [],
  1 => const [7, 5],
  2 => const [0.1, 4.6],
  _ => const [9, 4.6, 0.1, 4.6],
};

double _baseOf(RawChartDetails d) =>
    d.y.map(d.y.min <= 0 && d.y.max >= 0 ? 0 : d.y.min);

// The unbroken runs of a series, each point with its place in the series.
List<List<(int, Offset)>> _runsOf(RawChartDetails d, int series) {
  final runs = <List<(int, Offset)>>[[]];
  for (final (i, p) in d.series[series].points.indexed) {
    final y = p.y;
    if (y == null) {
      if (runs.last.isNotEmpty) runs.add([]);
      continue;
    }
    runs.last.add((i, Offset(d.x.map(p.x), d.y.map(y))));
  }
  return runs.where((r) => r.isNotEmpty).toList();
}

Path _under(List<Offset> run, double base) {
  final path = Path()..moveTo(run.first.dx, base);
  for (final o in run) {
    path.lineTo(o.dx, o.dy);
  }
  return path
    ..lineTo(run.last.dx, base)
    ..close();
}

class _Bar {
  const _Bar(this.series, this.index, this.rect, {required this.isEmpty});

  final int series, index;
  final Rect rect;
  final bool isEmpty;

  double get radius => math.min(8, rect.shortestSide * 0.32);
}

// Where every column stands. One without an amount is a low stub.
List<_Bar> _barsOf(RawChartDetails d) {
  final band = d.x;
  if (band is! RawBandScale) return const [];
  final rows = d.direction == Axis.vertical;
  final base = _baseOf(d);
  final n = math.max(1, d.series.length);
  const gap = 3.0;
  final wide = math.min(
    n > 1 ? 24.0 : 32.0,
    math.max(2.0, (band.bandwidth * 0.86 - gap * (n - 1)) / n),
  );
  final group = wide * n + gap * (n - 1);
  final mirrored = !rows && d.textDirection == TextDirection.rtl;
  return [
    for (final (i, s) in d.series.indexed)
      for (final (j, p) in s.points.indexed)
        if (p.y case final double y)
          () {
            final slot = mirrored ? n - 1 - i : i;
            final from = band.map(p.x) - group / 2 + slot * (wide + gap);
            var end = d.y.map(y);
            final empty = (end - base).abs() < 3;
            if (empty) {
              final up = d.y.map(d.y.max) >= base ? 1 : -1;
              end = base + 3.0 * up;
            }
            final low = math.min(base, end), high = math.max(base, end);
            return _Bar(
              i,
              j,
              rows
                  ? Rect.fromLTRB(low, from, high, from + wide)
                  : Rect.fromLTRB(from, low, from + wide, high),
              isEmpty: empty,
            );
          }(),
  ];
}

void _stroke(Canvas canvas, Path path, List<double> strokes, Paint paint) {
  if (strokes.isEmpty) {
    canvas.drawPath(path, paint);
    return;
  }
  final cut = Path();
  for (final PathMetric metric in path.computeMetrics()) {
    var at = 0.0;
    var i = 0;
    while (at < metric.length) {
      final next = at + strokes[i % strokes.length];
      if (i.isEven) {
        cut.addPath(
          metric.extractPath(at, math.min(next, metric.length)),
          Offset.zero,
        );
      }
      at = next;
      i++;
    }
  }
  canvas.drawPath(cut, paint);
}

Paint _pen(Color color) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1.75
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round
  ..color = color;

// The mark of a scatter's series: a disc, a ring, a square, a diamond.
void _dot(Canvas canvas, Offset at, int index, Color color, double r) {
  final fill = Paint()..color = color;
  switch (index % 4) {
    case 0:
      canvas.drawCircle(at, r, fill);
    case 1:
      canvas.drawCircle(at, r - 0.8, _pen(color));
    case 2:
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: at, radius: r * 0.88),
          const Radius.circular(1.5),
        ),
        fill,
      );
    default:
      final path = Path()
        ..moveTo(at.dx, at.dy - r * 1.2)
        ..lineTo(at.dx + r * 1.2, at.dy)
        ..lineTo(at.dx, at.dy + r * 1.2)
        ..lineTo(at.dx - r * 1.2, at.dy)
        ..close();
      canvas.drawPath(path, fill);
  }
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter({
    required this.index,
    required this.color,
    required this.scatter,
  });

  final int index;
  final Color color;
  final bool scatter;

  @override
  void paint(Canvas canvas, Size size) {
    if (scatter) {
      _dot(canvas, size.center(Offset.zero), index, color, 4);
      return;
    }
    final y = size.height / 2;
    _stroke(
      canvas,
      Path()
        ..moveTo(1, y)
        ..lineTo(size.width - 1, y),
      _strokes(index),
      _pen(color),
    );
  }

  @override
  bool shouldRepaint(_KeyPainter old) =>
      old.index != index || old.color != color || old.scatter != scatter;
}

class _KnobPainter extends CustomPainter {
  const _KnobPainter({
    required this.at,
    required this.first,
    required this.fill,
    required this.ground,
    required this.scatter,
  });

  final List<Offset> at;
  // The point that is picked; the others stand at the same place along x.
  final Offset first;
  final Color fill, ground;
  final bool scatter;

  @override
  void paint(Canvas canvas, Size size) {
    for (final o in at) {
      final r = o == first ? 4.5 : 3.0;
      if (!scatter) canvas.drawCircle(o, r + 2, Paint()..color = ground);
      canvas.drawCircle(o, r, Paint()..color = fill);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_KnobPainter old) =>
      !listEquals(old.at, at) ||
      old.first != first ||
      old.fill != fill ||
      old.ground != ground ||
      old.scatter != scatter;
}

// The light under the picked point of a line: it hangs from the line, strongest
// at the point, and ends softly to both sides and below.
class _CurtainPainter extends CustomPainter {
  const _CurtainPainter({
    required this.run,
    required this.spot,
    required this.base,
    required this.lights,
    required this.light,
    required this.rise,
    required this.isDark,
  });

  final List<Offset> run;
  final Offset spot;
  final double base, light, rise;
  final AuroraLights lights;
  final bool isDark;

  static const double _reach = 66, _step = 3;

  double _lineAt(double x) {
    for (var i = 1; i < run.length; i++) {
      final a = run[i - 1], b = run[i];
      final low = math.min(a.dx, b.dx), high = math.max(a.dx, b.dx);
      if (x < low || x > high || high == low) continue;
      return a.dy + (b.dy - a.dy) * (x - a.dx) / (b.dx - a.dx);
    }
    return (x - run.first.dx).abs() < (x - run.last.dx).abs()
        ? run.first.dy
        : run.last.dy;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final first = math.min(run.first.dx, run.last.dx);
    final last = math.max(run.first.dx, run.last.dx);
    final left = math.max(first, spot.dx - _reach);
    final right = math.min(last, spot.dx + _reach);
    if (right - left < 8 || light <= 0) return;
    // At an end of the line the light stands a little inside it.
    final inside = math.min(18.0, (right - left) / 2);
    final top = spot.dx.clamp(left + inside, right - inside);
    final set = [
      lights.green,
      lights.teal,
      lights.sky,
      lights.violet,
      lights.magenta,
      lights.rose,
      lights.amber,
    ];
    final down = spot.dy <= base ? 1.0 : -1.0;
    final deep = math.min(78.0, (base - spot.dy).abs()) * rise;
    final columns = math.max(2, ((right - left) / _step).ceil());
    final places = <Offset>[];
    final colors = <Color>[];
    final corners = <int>[];
    for (var i = 0; i <= columns; i++) {
      final x = left + (right - left) * i / columns;
      final away = x < top
          ? (top - x) / (top - left)
          : (x - top) / (right - top);
      final near = 0.5 + 0.5 * math.cos(math.pi * away.clamp(0.0, 1.0));
      final hue = (x - spot.dx + _reach) / (2 * _reach) * (set.length - 1);
      final at = hue.floor().clamp(0, set.length - 2);
      final color = Color.lerp(set[at], set[at + 1], (hue - at).clamp(0, 1))!;
      final y = _lineAt(x);
      for (final (share, strength) in const [
        (0.0, 1.0),
        (0.22, 0.5),
        (0.55, 0.16),
        (1.0, 0.0),
      ]) {
        places.add(Offset(x, y + down * deep * share));
        colors.add(
          color.withValues(
            alpha: (light * near * strength * (isDark ? 0.8 : 0.62)).clamp(
              0,
              1,
            ),
          ),
        );
      }
      if (i == 0) continue;
      for (var row = 0; row < 3; row++) {
        final a = (i - 1) * 4 + row, b = i * 4 + row;
        corners.addAll([a, a + 1, b, b, a + 1, b + 1]);
      }
    }
    final mesh = Vertices(
      VertexMode.triangles,
      places,
      colors: colors,
      indices: corners,
    );
    canvas
      ..save()
      ..clipPath(_under(run, base))
      ..drawVertices(mesh, BlendMode.dst, Paint())
      ..restore();
    mesh.dispose();
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_CurtainPainter old) =>
      !listEquals(old.run, run) ||
      old.spot != spot ||
      old.base != base ||
      old.lights != lights ||
      old.light != light ||
      old.rise != rise ||
      old.isDark != isDark;
}

class _PlotPainter extends CustomPainter {
  const _PlotPainter({
    required this.details,
    required this.mark,
    required this.colors,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.shown,
    required this.guide,
  });

  final RawChartDetails details;
  final _Mark mark;
  final AuroraColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final AuroraChartPointRef? shown;
  final bool guide;

  bool get _rows => details.direction == Axis.vertical;

  bool get _mirrored => details.textDirection == TextDirection.rtl;

  @override
  void paint(Canvas canvas, Size size) {
    _values(canvas);
    _places(canvas);
    final at = shown;
    if (guide && at != null && mark != _Mark.bar) _guides(canvas, at);
    switch (mark) {
      case _Mark.line || _Mark.area:
        for (var i = details.series.length - 1; i >= 0; i--) {
          _line(canvas, i);
        }
      case _Mark.bar:
        final edge = Paint()
          ..style = PaintingStyle.stroke
          ..color = colors.ink.withValues(alpha: 0.09);
        for (final bar in _barsOf(details)) {
          final box = RRect.fromRectAndRadius(
            bar.rect,
            Radius.circular(bar.radius),
          );
          canvas
            ..drawRRect(
              box,
              Paint()
                ..color = auroraSeriesShade(
                  colors,
                  bar.series,
                  details.series.length,
                ),
            )
            ..drawRRect(box.deflate(0.5), edge);
        }
      case _Mark.scatter:
        for (final (i, s) in details.series.indexed) {
          for (final p in s.points) {
            final y = p.y;
            if (y == null) continue;
            _dot(
              canvas,
              Offset(details.x.map(p.x), details.y.map(y)),
              i,
              _lineInk(colors, i).withValues(alpha: 0.86),
              4,
            );
          }
        }
    }
  }

  TextPainter _words(String label, {double maxWidth = double.infinity}) =>
      TextPainter(
        text: TextSpan(text: label, style: labels),
        textDirection: details.textDirection,
        textScaler: scaler,
        textAlign: TextAlign.end,
      )..layout(maxWidth: maxWidth);

  // The scale of the values: a hairline and a figure at every step.
  void _values(Canvas canvas) {
    final plot = details.plotArea;
    final ticks = details.yTicks;
    final rule = Paint()
      // Lines to read by: they stay behind the values under Increase Contrast.
      ..color = colors.rule.withValues(alpha: math.min(colors.rule.a, 0.2))
      ..strokeWidth = 1;
    for (final t in ticks) {
      final at = t.position;
      canvas.drawLine(
        _rows ? Offset(at, plot.top) : Offset(plot.left, at),
        _rows ? Offset(at, plot.bottom) : Offset(plot.right, at),
        rule,
      );
    }
    if (_rows) {
      _along(canvas, ticks, plot.bottom + 8);
      return;
    }
    final words = [for (final t in ticks) _words(t.label)];
    final step = RawScaleTick.labelStep([
      for (final (i, t) in ticks.indexed)
        (t.position - words[i].height / 2, t.position + words[i].height / 2),
    ], gap: 2);
    for (var i = 0; i < ticks.length; i += step) {
      auroraDrawWords(
        canvas,
        words[i],
        Offset(_mirrored ? plot.right + 10 : plot.left - 10, ticks[i].position),
        along: _mirrored ? 0 : 1,
      );
    }
    for (final w in words) {
      w.dispose();
    }
  }

  // The places along x: their names under the plot, or beside the rows.
  void _places(Canvas canvas) {
    final plot = details.plotArea;
    if (!_rows) {
      _along(canvas, details.xTicks, plot.bottom + 8);
      return;
    }
    for (final t in details.xTicks) {
      final words = _words(t.label, maxWidth: math.max(1, room));
      auroraDrawWords(
        canvas,
        words,
        Offset(_mirrored ? plot.right + 12 : plot.left - 12, t.position),
        along: _mirrored ? 0 : 1,
      );
      words.dispose();
    }
  }

  // Names in a row at [top], as many as stand clear of each other.
  void _along(Canvas canvas, List<RawScaleTick> ticks, double top) {
    final words = [for (final t in ticks) _words(t.label)];
    final starts = [
      for (final (i, t) in ticks.indexed)
        math.max(
          0.0,
          math.min(
            t.position - words[i].width / 2,
            details.size.width - words[i].width,
          ),
        ),
    ];
    final step = RawScaleTick.labelStep([
      for (final (i, from) in starts.indexed) (from, from + words[i].width),
    ], gap: 8);
    for (var i = 0; i < ticks.length; i += step) {
      words[i].paint(canvas, Offset(starts[i], top));
    }
    for (final w in words) {
      w.dispose();
    }
  }

  void _guides(Canvas canvas, AuroraChartPointRef at) {
    final plot = details.plotArea;
    final spot = details.positionOf(at);
    final line = Paint()
      ..color = Color.lerp(colors.ground, colors.ink, 0.24)!
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(spot.dx, plot.top),
      Offset(spot.dx, plot.bottom),
      line,
    );
    if (mark == _Mark.scatter) {
      canvas.drawLine(
        Offset(plot.left, spot.dy),
        Offset(plot.right, spot.dy),
        line,
      );
    }
  }

  void _line(Canvas canvas, int index) {
    final ink = _lineInk(colors, index);
    final base = _baseOf(details);
    for (final run in _runsOf(details, index)) {
      final points = [for (final (_, o) in run) o];
      if (points.length == 1) {
        canvas.drawCircle(points.single, 2.5, Paint()..color = ink);
        continue;
      }
      if (mark == _Mark.area) {
        final top = points.map((o) => o.dy).reduce(math.min);
        canvas.drawPath(
          _under(points, base),
          Paint()
            ..shader = RawLinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                ink.withValues(alpha: 0.16),
                ink.withValues(alpha: 0.03),
              ],
            ).createShader(Rect.fromLTRB(0, top, 1, math.max(base, top + 1))),
        );
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final o in points.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      _stroke(canvas, path, _strokes(index), _pen(ink));
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_PlotPainter old) =>
      old.details != details ||
      old.mark != mark ||
      old.colors != colors ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      old.shown != shown ||
      old.guide != guide;
}
