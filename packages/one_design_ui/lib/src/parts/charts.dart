import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A series of a chart: a name and its points.
///
/// {@category Charts}
typedef OneChartSeries = RawChartSeries;

/// A point of a series, with an `x` and a `y`; a `y` of null is a missing
/// value.
///
/// {@category Charts}
typedef OneChartPoint = RawChartPoint;

/// What is along the x axis: numbers, times or categories.
///
/// {@category Charts}
typedef OneChartXAxis = RawChartXAxis;

/// A point of a chart, by its series and its place in it.
///
/// {@category Charts}
typedef OneChartPointRef = RawChartPointRef;

/// How the values of a chart are written: what is before and after them, and
/// the decimals.
///
/// {@category Charts}
typedef OneChartValueFormat = RawChartValueFormat;

/// Which touches and clicks choose a point of a chart.
///
/// {@category Charts}
typedef OneChartInteraction = RawChartInteraction;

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
    this.interaction = OneChartInteraction.tapAndDrag,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The series, each with its points in the order of x.
  final List<OneChartSeries> series;

  /// The name for a screen reader, which reads a summary of the values after
  /// it.
  final String semanticLabel;

  /// The names of the categories. The x of a point is then the number of its
  /// category, from 0.
  final List<String>? categories;

  /// The height, without the names of the series below; null is 200, or what
  /// the rows of a [OneBarChart] need.
  final double? height;

  /// How the values are written.
  final OneChartValueFormat? valueFormat;

  /// The point that has the accent colour while no other is chosen, such as
  /// today.
  final OneChartPointRef? highlighted;

  /// The summary for a screen reader; null takes one made from the values.
  final String? semanticSummary;

  /// Which touches and clicks choose a point. The mouse over it and the arrow
  /// keys always do.
  final OneChartInteraction interaction;

  /// What is shown while there are no values; null is "no results" in the app's
  /// language.
  final String? emptyLabel;

  /// Called with the chosen point, or null when none is chosen any more.
  final ValueChanged<OneChartPointRef?>? onActivePointChanged;

  /// Shows the values as a table. A screen reader offers it; null: it doesn't.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [OneThemeData.chartStyle]: the colour of the first series
  /// and the text around the chart.
  final OneStyle? style;

  _Mark get _mark;

  OneChartXAxis get _xAxis =>
      categories == null ? OneChartXAxis.linear : OneChartXAxis.band;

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
        DiagnosticsProperty<OneChartPointRef>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

/// Values over time or over categories, as lines.
///
/// ```dart
/// OneLineChart(
///   semanticLabel: 'Visits this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   series: const [
///     OneChartSeries(
///       label: 'Visits',
///       points: [
///         OneChartPoint(0, 42),
///         OneChartPoint(1, 58),
///         OneChartPoint(2, 51),
///         OneChartPoint(3, 74),
///         OneChartPoint(4, 69),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class OneLineChart extends _SeriesChart {
  /// A line for each of [series].
  const OneLineChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = OneChartXAxis.linear,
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
  final OneChartXAxis xAxis;

  /// Writes an x value; null writes numbers or dates in the app's language.
  final String Function(double value)? formatX;

  /// Whether the scale starts at 0.
  final bool yIncludesZero;

  @override
  _Mark get _mark => _Mark.line;

  @override
  OneChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;

  @override
  bool get _fromZero => yIncludesZero;
}

/// Values over time or over categories, as lines with a filled area below them.
/// Use it for how much there was, and a [OneLineChart] for how it changed.
///
/// ```dart
/// OneAreaChart(
///   semanticLabel: 'Storage used',
///   categories: const ['Jan', 'Feb', 'Mar', 'Apr'],
///   valueFormat: const OneChartValueFormat(suffix: ' GB'),
///   series: const [
///     OneChartSeries(
///       label: 'Files',
///       points: [
///         OneChartPoint(0, 12),
///         OneChartPoint(1, 18),
///         OneChartPoint(2, 17),
///         OneChartPoint(3, 26),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class OneAreaChart extends _SeriesChart {
  /// An area for each of [series].
  const OneAreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = OneChartXAxis.linear,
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
  final OneChartXAxis xAxis;

  /// Writes an x value; null writes numbers or dates in the app's language.
  final String Function(double value)? formatX;

  @override
  _Mark get _mark => _Mark.area;

  @override
  OneChartXAxis get _xAxis => categories == null ? xAxis : super._xAxis;

  @override
  String Function(double value)? get _formatX => formatX;
}

/// Values of a few categories, as columns or, with [horizontal], as rows.
///
/// ```dart
/// OneBarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: const OneChartPointRef(0, 3),
///   series: const [
///     OneChartSeries(
///       label: 'Hours',
///       points: [
///         OneChartPoint(0, 6),
///         OneChartPoint(1, 7.5),
///         OneChartPoint(2, 5),
///         OneChartPoint(3, 8),
///         OneChartPoint(4, 4),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class OneBarChart extends _SeriesChart {
  /// A chart of [series] over [categories].
  const OneBarChart({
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
/// OneScatterChart(
///   semanticLabel: 'Sleep and focus',
///   series: const [
///     OneChartSeries(
///       label: 'Days',
///       points: [
///         OneChartPoint(6, 3.5),
///         OneChartPoint(7.5, 5),
///         OneChartPoint(8, 6),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Charts}
class OneScatterChart extends _SeriesChart {
  /// The points of [series].
  const OneScatterChart({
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

  OnePart _part(BuildContext context, Set<WidgetState> states) =>
      OnePart(context, [chart.style, OneTheme.of(context).chartStyle], states);

  @override
  Widget build(BuildContext context) {
    final rest = _part(context, const {});
    final labels = oneChartLabels(rest);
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
        var figures = 0.0;
        return SizedBox(
          height:
              chart.height ?? (_rows ? names.length * row + line + 12 : 160),
          child: _FiguresAtEnd(
            room: () => _rows ? 0 : figures,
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
              tickCount: _rows ? 4 : 3,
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
              yLabelGutter: (ticks) => figures =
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
        OneChartLegend(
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

  Widget _key(OnePart part, int index) {
    if (_mark == _Mark.bar) {
      return OneSwatch(oneSeriesColor(part, index));
    }
    return CustomPaint(
      size: _mark == _Mark.scatter ? const Size.square(10) : const Size(18, 10),
      painter: _KeyPainter(
        index: index,
        color: oneSeriesColor(part, index),
        scatter: _mark == _Mark.scatter,
      ),
    );
  }

  Widget _plot(
    BuildContext context,
    OnePart part,
    RawChartDetails d,
    TextStyle labels,
    TextScaler scaler,
    double room,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final picked = d.active;
    final shown = picked ?? _held(d);
    final alone = d.series.length < 2;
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
            series: [
              for (var i = 0; i < d.series.length; i++) oneSeriesColor(part, i),
            ],
            labels: labels,
            scaler: scaler,
            room: room,
            shown: shown,
            guide: picked != null,
          ),
        ),
        if (shown != null && _mark == _Mark.bar && alone)
          _figure(part, d, shown, l),
        if (shown != null && _mark != _Mark.bar)
          CustomPaint(
            size: d.size,
            painter: _KnobPainter(
              at: _knobs(part, d, shown),
              first: d.positionOf(shown),
              ground: oneChartGround(part),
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
        OnePlotFocus(part: part, plot: d.plotArea),
        if (picked != null && !(_mark == _Mark.bar && alone))
          _readout(part, d, picked, l),
      ],
    );
  }

  // [highlighted], where there is such a point and it has a value.
  OneChartPointRef? _held(RawChartDetails d) {
    final h = chart.highlighted;
    if (h == null || h.series >= d.series.length) return null;
    final points = d.series[h.series].points;
    return h.index < points.length && points[h.index].y != null ? h : null;
  }

  Widget _readout(
    OnePart part,
    RawChartDetails d,
    OneChartPointRef picked,
    RawWidgetsLocalizations l,
  ) {
    final x = d.series[picked.series].points[picked.index].x;
    String words(double y) =>
        chart.valueFormat?.format(y, l) ?? l.formatFigure(y);
    final scatter = _mark == _Mark.scatter;
    final alone = d.series.length < 2;
    return OneReadout(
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
                OneReadoutRow(
                  mark: alone ? null : _key(part, i),
                  label: alone ? null : s.label,
                  value: words(y),
                ),
      ],
    );
  }

  // What a readout stands clear of: the column, or the point.
  Rect _placeOf(RawChartDetails d, OneChartPointRef at) {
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
    OnePart part,
    RawChartDetails d,
    OneChartPointRef at,
  ) => [
    if (_mark == _Mark.scatter)
      (d.positionOf(at), oneSeriesColor(part, at.series))
    else
      for (final (i, s) in d.series.indexed)
        if (at.index < s.points.length && s.points[at.index].y != null)
          (
            d.positionOf(OneChartPointRef(i, at.index)),
            oneSeriesColor(part, i),
          ),
  ];

  // The amount of the picked bar, on a small dark piece over it.
  Widget _figure(
    OnePart part,
    RawChartDetails d,
    OneChartPointRef at,
    RawWidgetsLocalizations l,
  ) {
    final bar = _placeOf(d, at);
    final y = chart.series[at.series].points[at.index].y;
    if (y == null) return const SizedBox.shrink();
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomSingleChildLayout(
          delegate: _OverBar(bar, rows: _rows, direction: d.textDirection),
          child: OneSurface(
            face: OneFace(fill: part.colors.toast, radius: 9),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Text(
                chart.valueFormat?.format(y, l) ?? l.formatFigure(y),
                maxLines: 1,
                style: oneWeight(part.theme.textTheme.caption, 600).copyWith(
                  fontSize: 11.5,
                  height: 18 / 11.5,
                  color: part.colors.onToast,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Over the end of a bar, inside the chart.
class _OverBar extends SingleChildLayoutDelegate {
  const _OverBar(this.bar, {required this.rows, required this.direction});

  final Rect bar;
  final bool rows;
  final TextDirection direction;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final Offset at;
    if (rows) {
      at = Offset(
        direction == TextDirection.ltr
            ? bar.right + 7
            : bar.left - 7 - childSize.width,
        bar.center.dy - childSize.height / 2,
      );
    } else {
      at = Offset(
        bar.center.dx - childSize.width / 2,
        bar.top - 7 - childSize.height,
      );
    }
    return Offset(
      at.dx.clamp(0.0, math.max(0.0, size.width - childSize.width)),
      math.max(-childSize.height / 2, at.dy),
    );
  }

  @override
  bool shouldRelayout(_OverBar old) => bar != old.bar || rows != old.rows;
}

// Takes the room RawChart leaves for the figures at the start of the lines to
// their end.
class _FiguresAtEnd extends SingleChildRenderObjectWidget {
  const _FiguresAtEnd({required this.room, required super.child});

  // How wide the room is, once the chart has been laid out.
  final ValueGetter<double> room;

  @override
  _RenderFiguresAtEnd createRenderObject(BuildContext context) =>
      _RenderFiguresAtEnd(room, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFiguresAtEnd renderObject,
  ) => renderObject
    ..room = room
    ..direction = Directionality.of(context);
}

class _RenderFiguresAtEnd extends RenderShiftedBox {
  _RenderFiguresAtEnd(this.room, this._direction) : super(null);

  ValueGetter<double> room;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child.size);
    (child.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.ltr ? -room() : room(),
      0,
    );
  }
}

// The strokes of a series' line: the first is whole.
List<double> _strokes(int index) => switch (index % 4) {
  0 => const [],
  1 => const [8, 6.5],
  2 => const [0.1, 6],
  _ => const [10, 6, 0.1, 6],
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

  double get radius => rect.shortestSide / 2;
}

// Where every column stands. One without an amount is a dot.
List<_Bar> _barsOf(RawChartDetails d) {
  final band = d.x;
  if (band is! RawBandScale) return const [];
  final rows = d.direction == Axis.vertical;
  final base = _baseOf(d);
  final n = math.max(1, d.series.length);
  const gap = 3.0;
  final wide = math.min(
    8.0,
    math.max(2.0, (band.bandwidth * 0.8 - gap * (n - 1)) / n),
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
            final empty = (end - base).abs() < 4;
            if (empty) {
              final up = d.y.map(d.y.max) >= base ? 1 : -1;
              end = base + 4.0 * up;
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
  ..strokeWidth = 2.5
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
    required this.ground,
  });

  // Where each stands, and the colour of its series.
  final List<(Offset, Color)> at;
  // The point that is picked; the others stand at the same place along x.
  final Offset first;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (o, color) in at) {
      final r = o == first ? 6.5 : 4.5;
      canvas
        ..drawCircle(o, r + 1.5, Paint()..color = ground)
        ..drawCircle(o, r, Paint()..color = color)
        ..drawCircle(o, r - 3, Paint()..color = const Color(0xFFFFFFFF));
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_KnobPainter old) =>
      !listEquals(old.at, at) || old.first != first || old.ground != ground;
}

class _PlotPainter extends CustomPainter {
  const _PlotPainter({
    required this.details,
    required this.mark,
    required this.colors,
    required this.series,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.shown,
    required this.guide,
  });

  final RawChartDetails details;
  final _Mark mark;
  final OneColors colors;
  final List<Color> series;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final OneChartPointRef? shown;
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
        for (final bar in _barsOf(details)) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(bar.rect, Radius.circular(bar.radius)),
            Paint()..color = bar.isEmpty ? colors.track : series[bar.series],
          );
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
              series[i].withValues(alpha: 0.75),
              4.5,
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
      ..color = colors.rule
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
      oneDrawWords(
        canvas,
        words[i],
        // Past the end of the lines.
        Offset(_mirrored ? plot.left - 10 : plot.right + 10, ticks[i].position),
        along: _mirrored ? 1 : 0,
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
      oneDrawWords(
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
    // The room at the start of the lines has gone to their end, see
    // _FiguresAtEnd: the chart begins where the lines do.
    final from = _rows || _mirrored ? 0.0 : details.plotArea.left;
    final to = !_rows && _mirrored
        ? details.plotArea.right
        : details.size.width;
    final starts = [
      for (final (i, t) in ticks.indexed)
        math.max(
          from,
          math.min(t.position - words[i].width / 2, to - words[i].width),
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

  void _guides(Canvas canvas, OneChartPointRef at) {
    final plot = details.plotArea;
    final spot = details.positionOf(at);
    final line = Paint()
      ..color = colors.inkMuted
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
    final ink = series[index];
    final base = _baseOf(details);
    for (final run in _runsOf(details, index)) {
      final points = [for (final (_, o) in run) o];
      if (points.length == 1) {
        canvas.drawCircle(points.single, 3, Paint()..color = ink);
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
                ink.withValues(alpha: colors.isDark ? 0.32 : 0.2),
                ink.withValues(alpha: 0),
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
      !listEquals(old.series, series) ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      old.shown != shown ||
      old.guide != guide;
}
