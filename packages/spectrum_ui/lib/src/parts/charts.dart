import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A series of a chart, with a name and points.
///
/// {@category Charts}
typedef SpectrumChartSeries = RawChartSeries;

/// A point of a series, with `x` and `y`; `y` is null for a missing value.
///
/// {@category Charts}
typedef SpectrumChartPoint = RawChartPoint;

/// What the x values of a chart are: numbers, times or categories.
///
/// {@category Charts}
typedef SpectrumChartXAxis = RawChartXAxis;

/// A point in a chart, as the index of its series and its own.
///
/// {@category Charts}
typedef SpectrumChartPointRef = RawChartPointRef;

/// How a chart writes its values, such as with a unit or with decimals.
///
/// {@category Charts}
typedef SpectrumChartValueFormat = RawChartValueFormat;

/// Which gestures pick a point of a chart.
///
/// {@category Charts}
typedef SpectrumChartInteraction = RawChartInteraction;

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
    this.interaction = SpectrumChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The series. Their points must be in the order of x.
  final List<SpectrumChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The categories below the chart. The x of a point is then the index of its
  /// category.
  final List<String>? categories;

  /// The height without the legend; when null, 300, or as much as the rows of a
  /// horizontal bar chart need.
  final double? height;

  /// How values are written; as plain numbers when null.
  final SpectrumChartValueFormat? valueFormat;

  /// A point that stands out while none is picked, such as the one of today.
  final SpectrumChartPointRef? highlighted;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a point. In a card that can be pressed, use
  /// [SpectrumChartInteraction.dragOnly].
  final SpectrumChartInteraction interaction;

  /// The text when there are no values; "No results" in the app's language when
  /// null.
  final String? emptyLabel;

  /// Called with the picked point, and with null when none is picked.
  final ValueChanged<SpectrumChartPointRef?>? onActivePointChanged;

  /// Called when a screen reader asks for the values as a table; null doesn't
  /// offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the first series, `sideColor`,
  /// the fill of the marked points of a line, and `foregroundColor` and
  /// `textStyle` for the texts.
  final SpectrumStyle? style;

  _Mark get _mark;

  SpectrumChartXAxis get _xAxis =>
      categories == null ? SpectrumChartXAxis.linear : SpectrumChartXAxis.band;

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
        DiagnosticsProperty<SpectrumChartPointRef>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line chart.
///
/// A pointer, a finger or the arrow keys show the values of a point.
///
/// ```dart
/// SpectrumLineChart(
///   semanticLabel: 'Visits this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   series: const [
///     SpectrumChartSeries(
///       label: 'Visits',
///       points: [
///         SpectrumChartPoint(0, 42),
///         SpectrumChartPoint(1, 58),
///         SpectrumChartPoint(2, 51),
///         SpectrumChartPoint(3, 74),
///         SpectrumChartPoint(4, 69),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class SpectrumLineChart extends _SeriesChart {
  /// A line chart with [series].
  const SpectrumLineChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = SpectrumChartXAxis.linear,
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
  final SpectrumChartXAxis xAxis;

  /// Writes a value of x; when null, a number or a date in the app's language.
  final String Function(double value)? formatX;

  /// Whether the values start at 0.
  final bool yIncludesZero;

  @override
  _Mark get _mark => _Mark.line;

  @override
  SpectrumChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;

  @override
  bool get _fromZero => yIncludesZero;
}

/// A line chart with the area below each line filled, for amounts.
///
/// ```dart
/// SpectrumAreaChart(
///   semanticLabel: 'Storage used',
///   categories: const ['Jan', 'Feb', 'Mar', 'Apr'],
///   valueFormat: const SpectrumChartValueFormat(suffix: ' GB'),
///   series: const [
///     SpectrumChartSeries(
///       label: 'Files',
///       points: [
///         SpectrumChartPoint(0, 12),
///         SpectrumChartPoint(1, 18),
///         SpectrumChartPoint(2, 17),
///         SpectrumChartPoint(3, 26),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class SpectrumAreaChart extends _SeriesChart {
  /// An area chart with [series].
  const SpectrumAreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = SpectrumChartXAxis.linear,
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
  final SpectrumChartXAxis xAxis;

  /// Writes a value of x; when null, a number or a date in the app's language.
  final String Function(double value)? formatX;

  @override
  _Mark get _mark => _Mark.area;

  @override
  SpectrumChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;
}

/// A bar chart, with [horizontal] bars for many categories or long names.
///
/// While a bar is picked or [highlighted], the others are pale.
///
/// ```dart
/// SpectrumBarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: const SpectrumChartPointRef(0, 3),
///   series: const [
///     SpectrumChartSeries(
///       label: 'Hours',
///       points: [
///         SpectrumChartPoint(0, 6),
///         SpectrumChartPoint(1, 7.5),
///         SpectrumChartPoint(2, 5),
///         SpectrumChartPoint(3, 8),
///         SpectrumChartPoint(4, 4),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class SpectrumBarChart extends _SeriesChart {
  /// A bar chart with [series].
  const SpectrumBarChart({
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

  /// Whether the bars are horizontal.
  final bool horizontal;

  @override
  _Mark get _mark => _Mark.bar;

  @override
  Axis get _direction => horizontal ? Axis.vertical : Axis.horizontal;
}

/// A chart of points with two numbers each, such as weight and height.
///
/// While a point is picked or [highlighted], the others are pale.
///
/// ```dart
/// SpectrumScatterChart(
///   semanticLabel: 'Sleep and focus',
///   series: const [
///     SpectrumChartSeries(
///       label: 'Days',
///       points: [
///         SpectrumChartPoint(6, 3.5),
///         SpectrumChartPoint(7.5, 5),
///         SpectrumChartPoint(8, 6),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class SpectrumScatterChart extends _SeriesChart {
  /// A chart with the points of [series].
  const SpectrumScatterChart({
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

  SpectrumPart _part(BuildContext context, Set<WidgetState> states) =>
      SpectrumPart(context, [
        chart.style,
        SpectrumTheme.of(context).chartStyle,
      ], states);

  @override
  Widget build(BuildContext context) {
    final rest = _part(context, const {});
    final labels = spectrumChartLabels(rest);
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
                _highest(names, labels, scaler, rest.direction, room) + 16,
                count * 20.0 + 16,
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
        SpectrumChartLegend(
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

  Widget _key(SpectrumPart part, int index) =>
      SpectrumSwatch(spectrumSeriesColor(part, index));

  Widget _plot(
    BuildContext context,
    SpectrumPart part,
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
    final series = [
      for (var i = 0; i < d.series.length; i++) spectrumSeriesColor(part, i),
    ];
    final measure = _Measure.of(d.size.width);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: d.size,
          painter: _ScalePainter(
            details: d,
            rule: c.gray[300],
            guide: c.gray[800],
            labels: labels,
            scaler: scaler,
            room: room,
            measure: measure,
            at: _mark == _Mark.line || _mark == _Mark.area ? shown : null,
          ),
        ),
        SpectrumDrawIn(
          duration: Duration(milliseconds: _mark == _Mark.bar ? 700 : 850),
          builder: (context, drawn) => TweenAnimationBuilder<double>(
            tween: Tween(end: shown == null ? 1 : spectrumFaded),
            duration: rawReduceMotionOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            builder: (context, others, _) => CustomPaint(
              size: d.size,
              painter: _MarksPainter(
                details: d,
                mark: _mark,
                series: series,
                measure: measure,
                // Told apart by more than their colour where the reader asks
                // for more contrast.
                hasStrokes: MediaQuery.highContrastOf(context),
                shown: shown,
                others: others,
                drawn: drawn,
              ),
            ),
          ),
        ),
        if (shown != null && (_mark == _Mark.line || _mark == _Mark.area))
          CustomPaint(
            size: d.size,
            painter: _RingPainter(
              at: _rings(d, shown),
              series: series,
              fill: part.look.sideColor,
              measure: measure,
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
                  style: part.text(part.type.ui.s, part.ink(c.subdued)),
                ),
              ),
            ),
          ),
        SpectrumPlotFocus(part: part, plot: d.plotArea),
        if (picked != null) _readout(part, d, picked, l),
      ],
    );
  }

  // [highlighted], where there is such a point and it has a value.
  SpectrumChartPointRef? _held(RawChartDetails d) {
    final h = chart.highlighted;
    if (h == null || h.series >= d.series.length) return null;
    final points = d.series[h.series].points;
    return h.index < points.length && points[h.index].y != null ? h : null;
  }

  Widget _readout(
    SpectrumPart part,
    RawChartDetails d,
    SpectrumChartPointRef picked,
    RawWidgetsLocalizations l,
  ) {
    final x = d.series[picked.series].points[picked.index].x;
    String words(double y) =>
        chart.valueFormat?.format(y, l) ?? l.formatFigure(y);
    final scatter = _mark == _Mark.scatter;
    final alone = d.series.length < 2;
    return SpectrumReadout(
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
                SpectrumReadoutRow(
                  mark: alone ? null : _key(part, i),
                  label: alone ? null : s.label,
                  value: words(y),
                ),
      ],
    );
  }

  // What a readout stands clear of: the column, or the point.
  Rect _placeOf(RawChartDetails d, SpectrumChartPointRef at) {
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
}

// The picked place on each line.
List<(int, Offset)> _rings(RawChartDetails d, SpectrumChartPointRef at) => [
  for (final (i, s) in d.series.indexed)
    if (at.index < s.points.length && s.points[at.index].y != null)
      (i, d.positionOf(SpectrumChartPointRef(i, at.index))),
];

// Leaves the rings of the picked place [at] out of what is painted next, so
// that they show what the chart stands on.
void _leaveOutRings(
  Canvas canvas,
  RawChartDetails d,
  SpectrumChartPointRef at,
  _Measure measure,
) {
  final all = (Offset.zero & d.size).inflate(24);
  for (final (_, o) in _rings(d, at)) {
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(all)
        ..addOval(Rect.fromCircle(center: o, radius: measure.dot / 2)),
    );
  }
}

// How strong the lines and how large the points are: more in a wider chart.
enum _Measure {
  small(1.5, 6),
  medium(2, 8),
  large(2.5, 10);

  const _Measure(this.line, this.dot);

  final double line, dot;

  static _Measure of(double width) => width < 400
      ? small
      : width < 800
      ? medium
      : large;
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
  const _Bar(this.series, this.index, this.rect, {required this.isUp});

  final int series, index;
  final Rect rect;
  // Whether it goes the way the scale goes, from the base.
  final bool isUp;
}

// Where every column stands. One without an amount is a line.
List<_Bar> _barsOf(RawChartDetails d, {double drawn = 1}) {
  final band = d.x;
  if (band is! RawBandScale) return const [];
  final rows = d.direction == Axis.vertical;
  final base = _baseOf(d);
  final n = math.max(1, d.series.length);
  // Two fifths of the way from one category to the next stay free, and as much
  // between two columns of one.
  final group = band.step.abs() * 0.6;
  final step = group / (n - 0.4);
  final wide = step * 0.6;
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
              isUp: y >= 0,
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

// The picked place on each line: a ring in its colour, open in the middle.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.at,
    required this.series,
    required this.fill,
    required this.measure,
  });

  final List<(int, Offset)> at;
  final List<Color> series;

  /// The fill of the circles; null for none.
  final Color? fill;
  final _Measure measure;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (i, o) in at) {
      if (fill case final fill?) {
        canvas.drawCircle(o, measure.dot / 2, Paint()..color = fill);
      }
      canvas.drawCircle(
        o,
        measure.dot / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = measure.line + 0.5
          ..color = series[i],
      );
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_RingPainter old) =>
      !listEquals(old.at, at) ||
      !listEquals(old.series, series) ||
      old.fill != fill ||
      old.measure != measure;
}

// The lines, the fields, the columns or the points.
class _MarksPainter extends CustomPainter {
  const _MarksPainter({
    required this.details,
    required this.mark,
    required this.series,
    required this.measure,
    required this.hasStrokes,
    required this.shown,
    required this.others,
    required this.drawn,
  });

  final RawChartDetails details;
  final _Mark mark;
  final List<Color> series;
  final _Measure measure;
  final bool hasStrokes;
  final SpectrumChartPointRef? shown;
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
        if (shown case final picked?) {
          _leaveOutRings(canvas, details, picked, measure);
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
            final at = SpectrumChartPointRef(i, j);
            canvas.drawCircle(
              Offset(details.x.map(p.x), details.y.map(y)),
              5 * drawn,
              Paint()
                ..color = series[i].withValues(
                  alpha: shown == null || shown == at ? 1 : others,
                ),
            );
          }
        }
    }
  }

  void _column(Canvas canvas, _Bar bar) {
    const corner = Radius.circular(4);
    final rect = bar.rect;
    final rows = details.direction == Axis.vertical;
    // Round at its end, square on the base.
    final toStart = rows && details.textDirection == TextDirection.rtl;
    final shape = !rows
        ? RRect.fromRectAndCorners(
            rect,
            topLeft: bar.isUp ? corner : Radius.zero,
            topRight: bar.isUp ? corner : Radius.zero,
            bottomLeft: bar.isUp ? Radius.zero : corner,
            bottomRight: bar.isUp ? Radius.zero : corner,
          )
        : RRect.fromRectAndCorners(
            rect,
            topLeft: bar.isUp == toStart ? corner : Radius.zero,
            bottomLeft: bar.isUp == toStart ? corner : Radius.zero,
            topRight: bar.isUp == toStart ? Radius.zero : corner,
            bottomRight: bar.isUp == toStart ? Radius.zero : corner,
          );
    canvas.drawRRect(
      shape,
      Paint()
        ..color = series[bar.series].withValues(
          alpha: shown == null || shown!.index == bar.index ? 1 : others,
        ),
    );
  }

  void _line(Canvas canvas, int index) {
    final ink = series[index];
    final base = _baseOf(details);
    for (final run in _runsOf(details, index)) {
      final points = [for (final (_, o) in run) o];
      if (points.length == 1) {
        canvas.drawCircle(points.single, measure.dot / 2, Paint()..color = ink);
        continue;
      }
      if (mark == _Mark.area) {
        canvas.drawPath(
          _under(points, base),
          Paint()..color = ink.withValues(alpha: 0.8),
        );
        continue;
      }
      if (details.series.length == 1) {
        final plot = details.plotArea;
        final top = points.map((o) => o.dy).reduce(math.min);
        canvas.drawPath(
          _under(points, plot.bottom),
          Paint()
            ..shader =
                LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ink.withValues(alpha: 0.2),
                    ink.withValues(alpha: 0),
                  ],
                ).createShader(
                  Rect.fromLTRB(0, top, 1, math.max(top + 1, plot.bottom)),
                ),
        );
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
          ..strokeWidth = measure.line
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
      old.measure != measure ||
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
    required this.guide,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.measure,
    required this.at,
  });

  final RawChartDetails details;
  final Color rule, guide;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final _Measure measure;
  final SpectrumChartPointRef? at;

  bool get _rows => details.direction == Axis.vertical;

  bool get _mirrored => details.textDirection == TextDirection.rtl;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (at case final picked?) {
      _leaveOutRings(canvas, details, picked, measure);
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
    canvas.restore();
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
      ..color = rule
      ..strokeWidth = 1;
    for (final t in ticks) {
      final at = t.position;
      canvas.drawLine(
        _rows ? Offset(at, plot.top) : Offset(plot.left, at),
        _rows ? Offset(at, plot.bottom) : Offset(plot.right, at),
        pen,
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
      spectrumDrawWords(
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
      spectrumDrawWords(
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

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ScalePainter old) =>
      old.details != details ||
      old.rule != rule ||
      old.guide != guide ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      old.measure != measure ||
      old.at != at;
}
