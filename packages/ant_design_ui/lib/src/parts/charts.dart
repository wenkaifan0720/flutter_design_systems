import 'dart:math' as math;
import 'dart:ui' show PathMetric, PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A series of a chart, with a name and points.
///
/// {@category Charts}
typedef AntChartSeries = RawChartSeries;

/// A point of a series, with `x` and `y`; `y` is null for a missing value.
///
/// {@category Charts}
typedef AntChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
///
/// {@category Charts}
typedef AntChartXAxis = RawChartXAxis;

/// A point in a chart, as the index of its series and its own.
///
/// {@category Charts}
typedef AntChartPointRef = RawChartPointRef;

/// How a chart writes its values, such as with a unit or with decimals.
///
/// {@category Charts}
typedef AntChartValueFormat = RawChartValueFormat;

/// Which gestures pick a point of a chart.
///
/// {@category Charts}
typedef AntChartInteraction = RawChartInteraction;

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
    this.interaction = AntChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The series. Their points must be in the order of x.
  final List<AntChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The categories below the chart. The x of a point is then the index of its
  /// category.
  final List<String>? categories;

  /// The height without the legend; when null, 300, or as much as the rows of a
  /// horizontal bar chart need.
  final double? height;

  /// How values are written; as plain numbers when null.
  final AntChartValueFormat? valueFormat;

  /// A point that stands out while none is picked, such as the one of today.
  final AntChartPointRef? highlighted;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a point. In a card that can be pressed, use
  /// [AntChartInteraction.dragOnly].
  final AntChartInteraction interaction;

  /// The text when there are no values; "No results" in the app's language when
  /// null.
  final String? emptyLabel;

  /// Called with the picked point, and with null when none is picked.
  final ValueChanged<AntChartPointRef?>? onActivePointChanged;

  /// Called when a screen reader asks for the values as a table; null doesn't
  /// offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the first series, `sideColor`,
  /// the fill of the marked points of a line, and `foregroundColor` and
  /// `textStyle` for the texts.
  final AntStyle? style;

  _Mark get _mark;

  AntChartXAxis get _xAxis =>
      categories == null ? AntChartXAxis.linear : AntChartXAxis.band;

  String Function(double value)? get _formatX => null;

  bool get _fromZero => true;

  Axis get _direction => Axis.horizontal;

  @override
  Widget build(BuildContext context) => _Chart(this);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('series', series.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A line chart, for values over time or for categories.
///
/// ```dart
/// AntLineChart(
///   semanticLabel: 'Visits this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   series: const [
///     AntChartSeries(
///       label: 'Visits',
///       points: [
///         AntChartPoint(0, 42),
///         AntChartPoint(1, 58),
///         AntChartPoint(2, 51),
///         AntChartPoint(3, 74),
///         AntChartPoint(4, 69),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AntLineChart extends _SeriesChart {
  /// A line chart with [series].
  const AntLineChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = AntChartXAxis.linear,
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

  /// What the x values are, without [categories].
  final AntChartXAxis xAxis;

  /// Writes a value of x; when null, a number or a date in the app's language.
  final String Function(double value)? formatX;

  /// Whether the values start at 0.
  final bool yIncludesZero;

  @override
  _Mark get _mark => _Mark.line;

  @override
  AntChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;

  @override
  bool get _fromZero => yIncludesZero;
}

/// A line chart with the area below each line filled, for amounts.
///
/// ```dart
/// AntAreaChart(
///   semanticLabel: 'Storage used',
///   categories: const ['Jan', 'Feb', 'Mar', 'Apr'],
///   valueFormat: const AntChartValueFormat(suffix: ' GB'),
///   series: const [
///     AntChartSeries(
///       label: 'Files',
///       points: [
///         AntChartPoint(0, 12),
///         AntChartPoint(1, 18),
///         AntChartPoint(2, 17),
///         AntChartPoint(3, 26),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AntAreaChart extends _SeriesChart {
  /// An area chart with [series].
  const AntAreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = AntChartXAxis.linear,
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

  /// What the x values are, without [categories].
  final AntChartXAxis xAxis;

  /// Writes a value of x; when null, a number or a date in the app's language.
  final String Function(double value)? formatX;

  @override
  _Mark get _mark => _Mark.area;

  @override
  AntChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;
}

/// Amounts for a few categories as bars, vertical or [horizontal].
///
/// ```dart
/// AntBarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: const AntChartPointRef(0, 3),
///   series: const [
///     AntChartSeries(
///       label: 'Hours',
///       points: [
///         AntChartPoint(0, 6),
///         AntChartPoint(1, 7.5),
///         AntChartPoint(2, 5),
///         AntChartPoint(3, 8),
///         AntChartPoint(4, 4),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AntBarChart extends _SeriesChart {
  /// A bar chart with [series].
  const AntBarChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    required List<String> super.categories,
    this.horizontal = false,
    this.showValues = false,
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

  /// Whether the bars are horizontal.
  final bool horizontal;

  /// Whether each value is written above its bar, or after a horizontal one. A
  /// value without enough space is left out.
  final bool showValues;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  Axis get _direction => horizontal ? Axis.vertical : Axis.horizontal;
}

/// Points with two numbers each, to show how one depends on the other.
///
/// ```dart
/// AntScatterChart(
///   semanticLabel: 'Sleep and focus',
///   series: const [
///     AntChartSeries(
///       label: 'Days',
///       points: [
///         AntChartPoint(6, 3.5),
///         AntChartPoint(7.5, 5),
///         AntChartPoint(8, 6),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class AntScatterChart extends _SeriesChart {
  /// A chart with the points of [series].
  const AntScatterChart({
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

  /// Writes a value of x; when null, a number in the app's language.
  final String Function(double value)? formatX;

  /// Whether the values start at 0.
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

  bool get _hasValues => switch (chart) {
    AntBarChart(:final showValues) => showValues,
    _ => false,
  };

  String _value(RawWidgetsLocalizations l, double value) =>
      chart.valueFormat?.format(value, l) ?? l.formatFigure(value);

  // Every amount in words.
  List<String> _values(RawWidgetsLocalizations l) => [
    for (final series in chart.series)
      for (final point in series.points)
        if (point.y case final double y when y != 0) _value(l, y),
  ];

  AntPart _part(BuildContext context, Set<WidgetState> states) =>
      AntPart(context, [chart.style, AntTheme.of(context).chartStyle], states);

  @override
  Widget build(BuildContext context) {
    final rest = _part(context, const {});
    final labels = antChartLabels(rest);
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
        final over = _hasValues && !_rows ? line : 0.0;
        final row = _rows
            ? math.max(
                _highest(names, labels, scaler, rest.direction, room) + 8,
                count * 14.0 + 8,
              )
            : 0.0;
        return SizedBox(
          height:
              chart.height ?? (_rows ? names.length * row + line + 12 : 300),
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
              _rows ? room + 8 : 0,
              _rows ? 4 : math.max(6, line / 2) + over,
              _rows && _hasValues
                  ? _widest(_values(l), labels, scaler, rest.direction) + 6
                  : 6,
              line + 8,
            ),
            yLabelGutter: (ticks) =>
                RawScaleTick.widestLabel(
                  ticks,
                  style: labels,
                  textScaler: scaler,
                  textDirection: rest.direction,
                ) +
                8,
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
      spacing: 8,
      children: [
        AntChartLegend(
          part: rest,
          entries: [
            for (final (i, s) in series.indexed)
              (
                AntChartMark(
                  antSeriesColor(rest, i),
                  isLine: _mark == _Mark.line,
                ),
                s.label,
              ),
          ],
        ),
        plot,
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

  Widget _key(AntPart part, int index) =>
      AntChartMark(antSeriesColor(part, index), isDot: true);

  Widget _plot(
    BuildContext context,
    AntPart part,
    RawChartDetails d,
    TextStyle labels,
    TextScaler scaler,
    double room,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final picked = d.active;
    final held = picked == null ? _held(d) : null;
    final shown = picked ?? held;
    final empty = d.series.every((s) => s.points.every((p) => p.y == null));
    final series = [
      for (var i = 0; i < d.series.length; i++) antSeriesColor(part, i),
    ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: d.size,
          painter: _ScalePainter(
            details: d,
            rule: antChartGrid(c),
            tick: c.textTertiary,
            guide: c.text.withValues(alpha: c.isDark ? 0.25 : 0.5),
            band: _mark == _Mark.bar && picked != null ? picked.index : null,
            isGrid: _mark == _Mark.scatter,
            labels: labels,
            scaler: scaler,
            room: room,
            at: _mark == _Mark.line || _mark == _Mark.area ? shown : null,
          ),
        ),
        AntDrawIn(
          builder: (context, drawn) => TweenAnimationBuilder<double>(
            tween: Tween(end: held == null ? 1 : antFaded),
            duration: rawReduceMotionOf(context) ? Duration.zero : antFast,
            builder: (context, others, _) => CustomPaint(
              size: d.size,
              painter: _MarksPainter(
                details: d,
                mark: _mark,
                series: series,
                // Told apart by more than their colour where the reader asks
                // for more contrast.
                hasStrokes: MediaQuery.highContrastOf(context),
                shown: held,
                others: others,
                drawn: drawn,
              ),
            ),
          ),
        ),
        if (_hasValues)
          CustomPaint(
            size: d.size,
            painter: _ValuesPainter(
              details: d,
              style: labels,
              scaler: scaler,
              words: (value) => _value(l, value),
            ),
          ),
        if (shown != null && (_mark == _Mark.line || _mark == _Mark.area))
          CustomPaint(
            size: d.size,
            painter: _RingPainter(
              at: _rings(d, shown),
              series: series,
              ground: part.look.sideColor ?? c.container,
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
                  style: antChartLabels(part),
                ),
              ),
            ),
          ),
        AntPlotFocus(part: part, plot: d.plotArea),
        if (picked != null) _readout(part, d, picked, l),
      ],
    );
  }

  // [highlighted], where there is such a point and it has a value.
  AntChartPointRef? _held(RawChartDetails d) {
    final h = chart.highlighted;
    if (h == null || h.series >= d.series.length) return null;
    final points = d.series[h.series].points;
    return h.index < points.length && points[h.index].y != null ? h : null;
  }

  Widget _readout(
    AntPart part,
    RawChartDetails d,
    AntChartPointRef picked,
    RawWidgetsLocalizations l,
  ) {
    final x = d.series[picked.series].points[picked.index].x;
    String words(double y) => _value(l, y);
    final scatter = _mark == _Mark.scatter;
    final alone = d.series.length < 2;
    return AntReadout(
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
                AntReadoutRow(
                  mark: alone ? null : _key(part, i),
                  label: alone ? null : s.label,
                  value: words(y),
                ),
      ],
    );
  }

  // What a readout stands clear of: the column, or the point.
  Rect _placeOf(RawChartDetails d, AntChartPointRef at) {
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

  // Where the rings of the picked place stand: one on every line, by its
  // series.
  List<(int, Offset)> _rings(RawChartDetails d, AntChartPointRef at) => [
    for (final (i, s) in d.series.indexed)
      if (at.index < s.points.length && s.points[at.index].y != null)
        (i, d.positionOf(AntChartPointRef(i, at.index))),
  ];
}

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
  const _Bar(this.series, this.index, this.rect);

  final int series, index;
  final Rect rect;
}

// Where every column stands. One without an amount is a line.
List<_Bar> _barsOf(RawChartDetails d, {double drawn = 1}) {
  final band = d.x;
  if (band is! RawBandScale) return const [];
  final rows = d.direction == Axis.vertical;
  final base = _baseOf(d);
  final n = math.max(1, d.series.length);
  // A tenth of the way from one category to the next stays free, and of the
  // way from one column of a category to the next.
  final whole = band.step.abs() * 0.9;
  final step = n == 1 ? whole : whole / (n + 0.1);
  final group = n == 1 ? whole : step * (n - 0.1);
  final wide = n == 1 ? whole : step * 0.9;
  final mirrored = !rows && d.textDirection == TextDirection.rtl;
  final up = (d.y.map(d.y.max) - base).sign;
  return [
    for (final (i, s) in d.series.indexed)
      for (final (j, p) in s.points.indexed)
        if (p.y case final double y)
          () {
            final slot = mirrored ? n - 1 - i : i;
            final from = band.map(p.x) - group / 2 + slot * step;
            var end = base + (d.y.map(y) - base) * drawn;
            if ((end - base).abs() < 1) end = base + (up == 0 ? -1 : up);
            final low = math.min(base, end), high = math.max(base, end);
            return _Bar(
              i,
              j,
              rows
                  ? Rect.fromLTRB(low, from, high, from + wide)
                  : Rect.fromLTRB(from, low, from + wide, high),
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

// The picked place on each line: a dot in its colour, clear of the line.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.at,
    required this.series,
    required this.ground,
  });

  final List<(int, Offset)> at;
  final List<Color> series;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, o) in at) {
      canvas
        ..drawCircle(o, 5, Paint()..color = ground)
        ..drawCircle(o, 3, Paint()..color = series[i]);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_RingPainter old) =>
      !listEquals(old.at, at) ||
      !listEquals(old.series, series) ||
      old.ground != ground;
}

// The amounts over the columns, or after the rows.
class _ValuesPainter extends CustomPainter {
  const _ValuesPainter({
    required this.details,
    required this.style,
    required this.scaler,
    required this.words,
  });

  final RawChartDetails details;
  final TextStyle style;
  final TextScaler scaler;
  final String Function(double value) words;

  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rows = details.direction == Axis.vertical;
    final base = _baseOf(details);
    final all = <(TextPainter, Offset)>[];
    var fits = true;
    for (final bar in _barsOf(details)) {
      final value = details.series[bar.series].points[bar.index].y!;
      if (value == 0) continue;
      final text = TextPainter(
        text: TextSpan(text: words(value), style: style),
        textScaler: scaler,
        textDirection: details.textDirection,
      )..layout();
      final Rect(:left, :top, :right, :bottom, :center) = bar.rect;
      if (rows) {
        final after = center.dx >= base;
        all.add((
          text,
          Offset(
            after ? right + _gap : left - _gap - text.width,
            center.dy - text.height / 2,
          ),
        ));
      } else {
        // The room of a column is its own and what is free beside it.
        fits = fits && text.width <= bar.rect.width * 1.1;
        all.add((
          text,
          Offset(
            center.dx - text.width / 2,
            center.dy <= base ? top - text.height : bottom,
          ),
        ));
      }
    }
    for (final (text, at) in all) {
      if (fits) text.paint(canvas, at);
      text.dispose();
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ValuesPainter old) =>
      old.details != details || old.style != style || old.scaler != scaler;
}

// The lines, the fields, the columns or the points.
class _MarksPainter extends CustomPainter {
  const _MarksPainter({
    required this.details,
    required this.mark,
    required this.series,
    required this.hasStrokes,
    required this.shown,
    required this.others,
    required this.drawn,
  });

  final RawChartDetails details;
  final _Mark mark;
  final List<Color> series;
  final bool hasStrokes;
  final AntChartPointRef? shown;
  // How strong the marks that are not picked are, and how much of the chart is
  // drawn yet.
  final double others, drawn;

  @override
  void paint(Canvas canvas, Size size) {
    switch (mark) {
      case _Mark.line || _Mark.area:
        final plot = details.plotArea;
        final wide = plot.width * drawn;
        canvas.save();
        if (drawn < 1) {
          // It comes from where the reading begins.
          canvas.clipRect(
            details.textDirection == TextDirection.rtl
                ? Rect.fromLTRB(plot.right - wide, 0, size.width, size.height)
                : Rect.fromLTRB(0, 0, plot.left + wide, size.height),
          );
        }
        for (var i = details.series.length - 1; i >= 0; i--) {
          _line(canvas, i);
        }
        canvas.restore();
      case _Mark.bar:
        for (final bar in _barsOf(details, drawn: drawn)) {
          _column(canvas, bar);
        }
      case _Mark.scatter:
        for (final (i, s) in details.series.indexed) {
          for (final (j, p) in s.points.indexed) {
            final y = p.y;
            if (y == null) continue;
            final at = AntChartPointRef(i, j);
            canvas.drawCircle(
              Offset(details.x.map(p.x), details.y.map(y)),
              3 * drawn,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1
                ..color = series[i].withValues(
                  alpha: 0.95 * (shown == null || shown == at ? 1 : others),
                ),
            );
          }
        }
    }
  }

  void _column(Canvas canvas, _Bar bar) => canvas.drawRect(
    bar.rect,
    Paint()
      ..color = series[bar.series].withValues(
        alpha: 0.95 * (shown == null || shown!.index == bar.index ? 1 : others),
      ),
  );

  void _line(Canvas canvas, int index) {
    final ink = series[index];
    final base = _baseOf(details);
    for (final run in _runsOf(details, index)) {
      final points = [for (final (_, o) in run) o];
      if (points.length == 1) {
        canvas.drawCircle(points.single, 3, Paint()..color = ink);
        continue;
      }
      if (mark == _Mark.area) {
        canvas.drawPath(
          _under(points, base),
          Paint()..color = ink.withValues(alpha: 0.85),
        );
        continue;
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final o in points.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      _stroke(
        canvas,
        path,
        hasStrokes ? _strokes(index) : const [],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = ink,
      );
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_MarksPainter old) =>
      old.details != details ||
      old.mark != mark ||
      !listEquals(old.series, series) ||
      old.hasStrokes != hasStrokes ||
      old.shown != shown ||
      old.others != others ||
      old.drawn != drawn;
}

// The scales: a line and a figure at every step, the names, and the line at the
// picked place.
class _ScalePainter extends CustomPainter {
  const _ScalePainter({
    required this.details,
    required this.rule,
    required this.tick,
    required this.guide,
    required this.band,
    required this.isGrid,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.at,
  });

  final RawChartDetails details;
  final Color rule, tick, guide;
  // The category that is picked.
  final int? band;
  // Whether lines stand at the places along x too.
  final bool isGrid;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final AntChartPointRef? at;

  bool get _rows => details.direction == Axis.vertical;

  bool get _mirrored => details.textDirection == TextDirection.rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (band case final picked?) {
      if (details.x case final RawBandScale scale) {
        final plot = details.plotArea;
        final at = scale.map(picked.toDouble()), half = scale.step.abs() / 2;
        canvas.drawRect(
          _rows
              ? Rect.fromLTRB(plot.left, at - half, plot.right, at + half)
              : Rect.fromLTRB(at - half, plot.top, at + half, plot.bottom),
          Paint()..color = const Color(0x4DCCD6EC),
        );
      }
    }
    _values(canvas);
    _places(canvas);
    if (at case final picked?) {
      final plot = details.plotArea;
      final x = details.positionOf(picked).dx;
      canvas.drawLine(
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        Paint()
          ..color = guide
          ..strokeWidth = 1,
      );
    }
  }

  TextPainter _words(String label, {double maxWidth = double.infinity}) =>
      TextPainter(
        text: TextSpan(text: label, style: labels),
        textDirection: details.textDirection,
        textScaler: scaler,
        textAlign: TextAlign.end,
      )..layout(maxWidth: maxWidth);

  // The scale of the values: a line and a figure at every step.
  void _values(Canvas canvas) {
    final plot = details.plotArea;
    final ticks = details.yTicks;
    final pen = Paint()
      ..color = tick
      ..strokeWidth = 1;
    for (final t in ticks) {
      final at = t.position;
      if (_rows) {
        antDrawGrid(
          canvas,
          Offset(at, plot.top),
          Offset(at, plot.bottom),
          rule,
        );
        canvas.drawLine(
          Offset(at, plot.bottom),
          Offset(at, plot.bottom + 4),
          pen,
        );
      } else {
        final edge = _mirrored ? plot.right : plot.left;
        antDrawGrid(
          canvas,
          Offset(plot.left, at),
          Offset(plot.right, at),
          rule,
        );
        canvas.drawLine(
          Offset(edge, at),
          Offset(edge + (_mirrored ? 4 : -4), at),
          pen,
        );
      }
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
      antDrawWords(
        canvas,
        words[i],
        Offset(_mirrored ? plot.right + 8 : plot.left - 8, ticks[i].position),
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
    final pen = Paint()
      ..color = tick
      ..strokeWidth = 1;
    if (!_rows) {
      for (final t in details.xTicks) {
        final at = t.position;
        if (isGrid) {
          antDrawGrid(
            canvas,
            Offset(at, plot.top),
            Offset(at, plot.bottom),
            rule,
          );
        }
        canvas.drawLine(
          Offset(at, plot.bottom),
          Offset(at, plot.bottom + 4),
          pen,
        );
      }
      _along(canvas, details.xTicks, plot.bottom + 8);
      return;
    }
    final edge = _mirrored ? plot.right : plot.left;
    for (final t in details.xTicks) {
      canvas.drawLine(
        Offset(edge, t.position),
        Offset(edge + (_mirrored ? 4 : -4), t.position),
        pen,
      );
      final words = _words(t.label, maxWidth: math.max(1, room));
      antDrawWords(
        canvas,
        words,
        Offset(_mirrored ? plot.right + 8 : plot.left - 8, t.position),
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

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ScalePainter old) =>
      old.details != details ||
      old.rule != rule ||
      old.tick != tick ||
      old.band != band ||
      old.isGrid != isGrid ||
      old.guide != guide ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      old.at != at;
}
