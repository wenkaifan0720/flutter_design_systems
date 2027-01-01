import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';
import 'ground.dart';

/// A series of a chart, with a name and points.
///
/// {@category Charts}
typedef WeChartSeries = RawChartSeries;

/// A point of a series, with `x` and `y`; `y` is null for a missing value.
///
/// {@category Charts}
typedef WeChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
///
/// {@category Charts}
typedef WeChartXAxis = RawChartXAxis;

/// A point in a chart, as the index of its series and its own.
///
/// {@category Charts}
typedef WeChartPointRef = RawChartPointRef;

/// How a chart writes its values, such as with a unit or with decimals.
///
/// {@category Charts}
typedef WeChartValueFormat = RawChartValueFormat;

/// Which gestures pick a point of a chart.
///
/// {@category Charts}
typedef WeChartInteraction = RawChartInteraction;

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
    this.interaction = WeChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The series. Their points must be in the order of x.
  final List<WeChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The categories below the chart. The x of a point is then the index of its
  /// category.
  final List<String>? categories;

  /// The height without the legend; when null, 200, or as much as the rows of a
  /// horizontal bar chart need.
  final double? height;

  /// How values are written; as plain numbers when null.
  final WeChartValueFormat? valueFormat;

  /// The point that is highlighted while none is picked, such as the one of
  /// today.
  final WeChartPointRef? highlighted;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a point. In a card that can be pressed, use
  /// [WeChartInteraction.dragOnly].
  final WeChartInteraction interaction;

  /// The text when there are no values; "No results" in the app's language when
  /// null.
  final String? emptyLabel;

  /// Called with the picked point, and with null when none is picked.
  final ValueChanged<WeChartPointRef?>? onActivePointChanged;

  /// Called when a screen reader asks for the values as a table; null doesn't
  /// offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [WeThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`, those of the texts around the
  /// chart, and `borderRadius`, for the focus ring.
  final WeStyle? style;

  _Mark get _mark;

  double? get _limit => null;

  WeChartXAxis get _xAxis =>
      categories == null ? WeChartXAxis.linear : WeChartXAxis.band;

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
        DiagnosticsProperty<WeChartPointRef>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A line chart.
///
/// A pointer, a finger or the arrow keys show the values of a point.
///
/// ```dart
/// WeLineChart(
///   semanticLabel: 'Visits this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   series: const [
///     WeChartSeries(
///       label: 'Visits',
///       points: [
///         WeChartPoint(0, 42),
///         WeChartPoint(1, 58),
///         WeChartPoint(2, 51),
///         WeChartPoint(3, 74),
///         WeChartPoint(4, 69),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class WeLineChart extends _SeriesChart {
  /// A line chart with [series].
  const WeLineChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = WeChartXAxis.linear,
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
  final WeChartXAxis xAxis;

  /// Writes a value of x; when null, a number or a date in the app's language.
  final String Function(double value)? formatX;

  /// Whether the values start at 0.
  final bool yIncludesZero;

  @override
  _Mark get _mark => _Mark.line;

  @override
  WeChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;

  @override
  bool get _fromZero => yIncludesZero;
}

/// A line chart with the area below each line filled, for amounts.
///
/// ```dart
/// WeAreaChart(
///   semanticLabel: 'Storage used',
///   categories: const ['Jan', 'Feb', 'Mar', 'Apr'],
///   valueFormat: const WeChartValueFormat(suffix: ' GB'),
///   series: const [
///     WeChartSeries(
///       label: 'Files',
///       points: [
///         WeChartPoint(0, 12),
///         WeChartPoint(1, 18),
///         WeChartPoint(2, 17),
///         WeChartPoint(3, 26),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class WeAreaChart extends _SeriesChart {
  /// An area chart with [series].
  const WeAreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = WeChartXAxis.linear,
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
  final WeChartXAxis xAxis;

  /// Writes a value of x; when null, a number or a date in the app's language.
  final String Function(double value)? formatX;

  @override
  _Mark get _mark => _Mark.area;

  @override
  WeChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;
}

/// A bar chart, with [horizontal] bars for many categories or long names.
///
/// While a bar is picked or [highlighted], the others are pale.
///
/// ```dart
/// WeBarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: const WeChartPointRef(0, 3),
///   series: const [
///     WeChartSeries(
///       label: 'Hours',
///       points: [
///         WeChartPoint(0, 6),
///         WeChartPoint(1, 7.5),
///         WeChartPoint(2, 5),
///         WeChartPoint(3, 8),
///         WeChartPoint(4, 4),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class WeBarChart extends _SeriesChart {
  /// A bar chart with [series].
  const WeBarChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    required List<String> super.categories,
    this.horizontal = false,
    this.limit,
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

  /// A limit, such as a budget. What is above it is red.
  final double? limit;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  double? get _limit => limit;

  @override
  Axis get _direction => horizontal ? Axis.vertical : Axis.horizontal;
}

/// A chart of points with two numbers each, such as weight and height.
///
/// While a point is picked or [highlighted], the others are pale.
///
/// ```dart
/// WeScatterChart(
///   semanticLabel: 'Sleep and focus',
///   series: const [
///     WeChartSeries(
///       label: 'Days',
///       points: [
///         WeChartPoint(6, 3.5),
///         WeChartPoint(7.5, 5),
///         WeChartPoint(8, 6),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class WeScatterChart extends _SeriesChart {
  /// A chart with the points of [series].
  const WeScatterChart({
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

  WePart _part(BuildContext context, Set<WidgetState> states) =>
      WePart(context, [chart.style, WeTheme.of(context).chartStyle], states);

  @override
  Widget build(BuildContext context) {
    final rest = _part(context, const {});
    final labels = weChartLabels(rest);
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
        WeChartLegend(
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

  Widget _key(WePart part, int index) {
    if (_mark == _Mark.bar) {
      return WeSwatch(weSeriesColor(part.colors, index, chart.series.length));
    }
    return CustomPaint(
      size: _mark == _Mark.scatter ? const Size.square(10) : const Size(12, 10),
      painter: _KeyPainter(
        index: index,
        color: weSeriesColor(part.colors, index, chart.series.length),
        scatter: _mark == _Mark.scatter,
      ),
    );
  }

  Widget _plot(
    BuildContext context,
    WePart part,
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
    return Stack(
      clipBehavior: Clip.none,
      children: [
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
            limit: chart._limit,
          ),
        ),
        if (shown != null && _mark != _Mark.bar)
          CustomPaint(
            size: d.size,
            painter: _KnobPainter(
              at: _knobs(c, d, shown),
              ground: WeGround.colorOf(context),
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
                  style: part.text(part.type.secondary, part.ink(c.inkMuted)),
                ),
              ),
            ),
          ),
        WePlotFocus(part: part, plot: d.plotArea),
        if (picked != null) _readout(part, d, picked, l),
      ],
    );
  }

  // [highlighted], where there is such a point and it has a value.
  WeChartPointRef? _held(RawChartDetails d) {
    final h = chart.highlighted;
    if (h == null || h.series >= d.series.length) return null;
    final points = d.series[h.series].points;
    return h.index < points.length && points[h.index].y != null ? h : null;
  }

  Widget _readout(
    WePart part,
    RawChartDetails d,
    WeChartPointRef picked,
    RawWidgetsLocalizations l,
  ) {
    final x = d.series[picked.series].points[picked.index].x;
    String words(double y) =>
        chart.valueFormat?.format(y, l) ?? l.formatFigure(y);
    final scatter = _mark == _Mark.scatter;
    final alone = d.series.length < 2;
    return WeReadout(
      part: part,
      anchor: _placeOf(d, picked),
      gap: d.activeBy == PointerDeviceKind.touch ? 40 : 12,
      title: _xWords(l, x),
      rows: [
        for (final (i, s) in d.series.indexed)
          if (!scatter || i == picked.series)
            // The readout says the values given, not those on the way there.
            if (picked.index < chart.series[i].points.length)
              if (chart.series[i].points[picked.index].y case final double y)
                WeReadoutRow(
                  mark: alone ? null : _key(part, i),
                  label: alone ? null : s.label,
                  value: words(y),
                ),
      ],
    );
  }

  // What a readout stands clear of: the column, or the point.
  Rect _placeOf(RawChartDetails d, WeChartPointRef at) {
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
  List<(Offset, Color)> _knobs(
    WeColors c,
    RawChartDetails d,
    WeChartPointRef at,
  ) => [
    if (_mark == _Mark.scatter)
      (d.positionOf(at), weSeriesColor(c, at.series, d.series.length))
    else
      for (final (i, s) in d.series.indexed)
        if (at.index < s.points.length && s.points[at.index].y != null)
          (
            d.positionOf(WeChartPointRef(i, at.index)),
            weSeriesColor(c, i, d.series.length),
          ),
  ];
}

// The strokes of a series' line: the first two are whole.
List<double> _strokes(int index) => switch (index % 4) {
  0 => const [],
  1 => const [],
  2 => const [6, 5],
  _ => const [0.1, 5],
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
  const _Bar(this.series, this.index, this.rect, this.end);

  final int series, index;
  final Rect rect;

  // Where its value stands along the scale.
  final double end;
}

// Where every column stands. One without an amount is a low stub.
List<_Bar> _barsOf(RawChartDetails d) {
  final band = d.x;
  if (band is! RawBandScale) return const [];
  final rows = d.direction == Axis.vertical;
  final base = _baseOf(d);
  final n = math.max(1, d.series.length);
  const gap = 2.0;
  final wide = math.min(
    16.0,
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
            final at = d.y.map(y);
            var end = at;
            if ((end - base).abs() < 3) {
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
              at,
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
  ..strokeWidth = 2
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
    required this.ground,
    required this.scatter,
  });

  final List<(Offset, Color)> at;
  final Color ground;
  final bool scatter;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (place, color) in at) {
      canvas
        ..drawCircle(place, scatter ? 8 : 6, Paint()..color = ground)
        ..drawCircle(place, scatter ? 6 : 4, Paint()..color = color);
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_KnobPainter old) =>
      !listEquals(old.at, at) || old.ground != ground || old.scatter != scatter;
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
    required this.limit,
  });

  final RawChartDetails details;
  final _Mark mark;
  final WeColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final WeChartPointRef? shown;
  final bool guide;
  final double? limit;

  bool get _rows => details.direction == Axis.vertical;

  bool get _mirrored => details.textDirection == TextDirection.rtl;

  @override
  void paint(Canvas canvas, Size size) {
    _values(canvas);
    _places(canvas);
    final at = shown;
    if (at != null) {
      if (mark == _Mark.bar) {
        _held(canvas, at);
      } else if (guide) {
        _guides(canvas, at);
      }
    }
    switch (mark) {
      case _Mark.line || _Mark.area:
        for (var i = details.series.length - 1; i >= 0; i--) {
          _line(canvas, i);
        }
      case _Mark.bar:
        for (final bar in _barsOf(details)) {
          _column(canvas, bar);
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
              weSeriesColor(
                colors,
                i,
                details.series.length,
              ).withValues(alpha: 0.8),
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
      ..color = colors.line
      ..strokeWidth = weLine;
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
      weDrawWords(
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
      weDrawWords(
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

  void _guides(Canvas canvas, WeChartPointRef at) {
    final plot = details.plotArea;
    final spot = details.positionOf(at);
    final line = Paint()
      ..color = colors.inkFaint
      ..strokeWidth = weLine;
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

  // The grey behind the category that is picked.
  void _held(Canvas canvas, WeChartPointRef at) {
    final band = details.x;
    if (band is! RawBandScale || at.index >= band.count) return;
    final plot = details.plotArea;
    final middle = band.map(details.series[at.series].points[at.index].x);
    final half = band.step.abs() / 2;
    canvas.drawRect(
      _rows
          ? Rect.fromLTRB(plot.left, middle - half, plot.right, middle + half)
          : Rect.fromLTRB(middle - half, plot.top, middle + half, plot.bottom),
      Paint()..color = colors.fill,
    );
  }

  // A column, round where its value ends; what is over the limit is red.
  void _column(Canvas canvas, _Bar bar) {
    final base = _baseOf(details);
    final round = Radius.circular(math.min(4, bar.rect.shortestSide / 2));
    // Whether it runs down, or to the right in a row.
    final onward = bar.end >= base;
    final shape = RRect.fromRectAndCorners(
      bar.rect,
      topLeft: !onward ? round : Radius.zero,
      topRight: _rows == onward ? round : Radius.zero,
      bottomLeft: _rows != onward ? round : Radius.zero,
      bottomRight: onward ? round : Radius.zero,
    );
    canvas.drawRRect(
      shape,
      Paint()..color = weSeriesColor(colors, bar.series, details.series.length),
    );
    final most = limit;
    if (most == null) return;
    final from = details.y.map(most);
    final far = details.y.map(details.y.max);
    final over = _rows
        ? Rect.fromPoints(Offset(from, 0), Offset(far, details.size.height))
        : Rect.fromPoints(Offset(0, from), Offset(details.size.width, far));
    canvas
      ..save()
      ..clipRect(over)
      ..drawRRect(shape, Paint()..color = colors.danger)
      ..restore();
  }

  void _line(Canvas canvas, int index) {
    final ink = weSeriesColor(colors, index, details.series.length);
    final base = _baseOf(details);
    for (final run in _runsOf(details, index)) {
      final points = [for (final (_, o) in run) o];
      if (points.length == 1) {
        canvas.drawCircle(points.single, 2.5, Paint()..color = ink);
        continue;
      }
      if (mark == _Mark.area) {
        canvas.drawPath(
          _under(points, base),
          Paint()..color = ink.withValues(alpha: 0.1),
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
      old.guide != guide ||
      old.limit != limit;
}
