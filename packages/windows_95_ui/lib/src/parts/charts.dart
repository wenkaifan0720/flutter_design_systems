import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bar_chart.dart';
import 'chart_parts.dart';
import 'common.dart';
import 'sparkline.dart';

/// The numbers of a line in a chart, with its name.
///
/// {@category Status}
typedef Win95ChartSeries = RawChartSeries;

/// A number in a [Win95ChartSeries].
///
/// {@category Status}
typedef Win95ChartPoint = RawChartPoint;

/// What the places along the bottom of a chart are: numbers, times or names.
///
/// {@category Status}
typedef Win95ChartXAxis = RawChartXAxis;

/// The place of a point: its series and its index in it.
///
/// {@category Status}
typedef Win95ChartPointRef = RawChartPointRef;

enum _Kind { line, area, scatter }

abstract class _Chart extends StatelessWidget {
  const _Chart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.categories,
    this.height,
    this.valueFormat,
    this.semanticSummary,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The numbers. Each series has a colour and a mark of its own.
  final List<Win95ChartSeries> series;

  /// What a screen reader calls the chart.
  final String semanticLabel;

  /// The names along the bottom, if the x values of the points are their indexes.
  final List<String>? categories;

  /// The height of the chart without the names of its series.
  final double? height;

  /// Writes the values, such as with a unit.
  final Win95ChartValueFormat? valueFormat;

  /// What a screen reader says about the numbers as a whole.
  final String? semanticSummary;

  /// What stands in the chart when there are no numbers.
  final String? emptyLabel;

  /// Called with the point under the pointer, or null.
  final ValueChanged<Win95ChartPointRef?>? onActivePointChanged;

  /// Opens the numbers as a table. A screen reader offers it.
  final VoidCallback? onShowTable;

  /// The focus of the chart. The arrow keys go from point to point.
  final FocusNode? focusNode;

  /// Whether the chart takes the focus when it appears.
  final bool autofocus;

  /// How it differs from the theme's [Win95ThemeData.chartStyle].
  final Win95Style? style;

  _Kind get _kind;
  Win95ChartXAxis get _xAxis;
  String Function(double value)? get _formatX;
  bool get _fromZero;

  // As spreadsheets do it: a scale leaves out 0 only if the values differ by less
  // than a sixth of the largest.
  bool get _nearZero {
    final values = [
      for (final one in series)
        for (final point in one.points) ?point.y,
    ];
    if (values.isEmpty) return true;
    final least = values.reduce(math.min), most = values.reduce(math.max);
    return most - least > math.max(least.abs(), most.abs()) / 6;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.chartStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final line = win95LineOf(context, words);
    final chart = SizedBox(
      height: height ?? grid.size(touched ? 220 : 180),
      child: Win95Paint(
        painter: (canvas) =>
            win95ListFrame(canvas, c, ground: look.backgroundColor ?? c.field),
        child: RawChart(
          series: series,
          semanticLabel: semanticLabel,
          semanticSummary: semanticSummary,
          xAxis: categories == null ? _xAxis : Win95ChartXAxis.band,
          categories: categories,
          formatX: _formatX,
          valueFormat: valueFormat,
          yIncludesZero: _fromZero,
          picking: _kind == _Kind.scatter
              ? RawChartPicking.nearest
              : RawChartPicking.alongX,
          motion: RawMotion.none,
          onActivePointChanged: onActivePointChanged,
          onShowTable: onShowTable,
          focusNode: focusNode,
          autofocus: autofocus,
          padding: EdgeInsetsDirectional.fromSTEB(
            grid.size(8),
            grid.size(line ~/ 2 + 6),
            grid.size(12),
            grid.size(line + 11),
          ),
          yLabelGutter: (ticks) => grid.size(
            ticks.fold<int>(
                  0,
                  (most, tick) =>
                      math.max(most, win95WidthOf(context, tick.label, words)),
                ) +
                7,
          ),
          builder: (context, details) => _plot(context, details, words),
        ),
      ),
    );
    if (series.length < 2) return chart;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: grid.size(8),
      children: [
        chart,
        Win95Legend([
          for (final one in series) one.label,
        ], isLined: _kind != _Kind.scatter),
      ],
    );
  }

  Widget _plot(BuildContext context, RawChartDetails details, TextStyle words) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final active = details.active;
    final rtl = details.textDirection == TextDirection.rtl;
    (int, int) pixel(Offset at) => (
      grid.round(rtl ? details.size.width - at.dx : at.dx),
      grid.round(at.dy),
    );
    final empty = details.series.every(
      (one) => one.points.every((point) => point.y == null),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: Win95Scales(details: details, style: words),
          ),
        ),
        Positioned.fill(
          child: Win95Paint(
            painter: (canvas) {
              _paint(canvas, context, details, pixel);
              if (details.states.contains(WidgetState.focused)) {
                win95FocusDots(
                  canvas,
                  c,
                  3,
                  3,
                  canvas.width - 6,
                  canvas.height - 6,
                );
              }
            },
            child: const SizedBox.expand(),
          ),
        ),
        if (empty)
          Positioned.fromRect(
            rect: details.plotArea,
            child: Center(
              child: win95Label(
                context,
                Text(emptyLabel ?? l.noResultsLabel),
                style: words,
                color: c.secondaryText,
                maxLines: null,
                textAlign: TextAlign.center,
                alignment: Alignment.center,
              ),
            ),
          ),
        if (active != null)
          Win95Readout(
            anchor: Rect.fromCircle(
              center: details.positionOf(active),
              radius: grid.size(4),
            ),
            gap: details.activeBy == PointerDeviceKind.touch ? 30 : 8,
            title: _place(
              l,
              details.series[active.series].points[active.index].x,
            ),
            rows: [
              for (final (i, one) in details.series.indexed)
                if (_kind != _Kind.scatter || i == active.series)
                  if (active.index < one.points.length)
                    if (one.points[active.index].y case final y?)
                      (
                        series.length < 2 ? null : i,
                        series.length < 2 ? null : one.label,
                        valueFormat?.format(y, l) ?? l.formatFigure(y),
                      ),
            ],
          ),
      ],
    );
  }

  String _place(RawWidgetsLocalizations l, double x) {
    if (_formatX case final format?) return format(x);
    if (categories case final names?) {
      final i = x.round();
      return i >= 0 && i < names.length ? names[i] : '';
    }
    return _xAxis == Win95ChartXAxis.time
        ? l.formatFullDate(DateTime.fromMillisecondsSinceEpoch(x.round()))
        : l.formatFigure(x);
  }

  void _paint(
    Win95Canvas canvas,
    BuildContext context,
    RawChartDetails details,
    (int, int) Function(Offset at) pixel,
  ) {
    final c = Win95Theme.of(context).colors;
    final foot = Win95Grid.of(context).round(details.plotArea.bottom);
    final active = details.active;
    if (active != null && _kind != _Kind.scatter) {
      final (x, _) = pixel(details.positionOf(active));
      for (var y = 4; y < foot; y += 2) {
        canvas.rect(x, y, 1, 1, c.fieldText);
      }
    }
    final lines = [
      for (var i = 0; i < details.series.length; i++)
        [
          for (final part in details.linesOf(i))
            [for (final at in part) pixel(at)],
        ],
    ];
    if (_kind == _Kind.area) {
      // The highest first, so that each of them shows.
      double mean(int i) {
        final points = lines[i].expand((part) => part);
        return points.isEmpty
            ? 0
            : points.fold<int>(0, (sum, at) => sum + at.$2) / points.length;
      }

      final order = [for (var i = 0; i < lines.length; i++) i]
        ..sort((a, b) => mean(a).compareTo(mean(b)));
      for (final i in order) {
        final pale = Color.lerp(
          win95SeriesColor(c, i),
          c.field,
          c.isDark ? .55 : .62,
        )!;
        for (final part in lines[i]) {
          final sorted = [...part]..sort((a, b) => a.$1.compareTo(b.$1));
          for (var at = 1; at < sorted.length; at++) {
            win95Columns(
              sorted[at - 1],
              sorted[at],
              (x, y) => canvas.rect(x, y, 1, foot - y, pale),
            );
          }
        }
      }
    }
    if (_kind != _Kind.scatter) {
      for (final (i, one) in lines.indexed) {
        for (final part in one) {
          win95SeriesLine(canvas, c, i, part);
        }
      }
    }
    for (final (i, one) in lines.indexed) {
      final count = one.fold<int>(0, (sum, part) => sum + part.length);
      final fits = _kind == _Kind.scatter || count * 14 <= canvas.width;
      if (!fits && count > 1) continue;
      for (final part in one) {
        for (final (x, y) in part) {
          win95Mark(canvas, c, i, x, y);
        }
      }
    }
    if (active == null) return;
    for (final (i, one) in details.series.indexed) {
      if (_kind == _Kind.scatter && i != active.series) continue;
      if (active.index >= one.points.length) continue;
      if (one.points[active.index].y == null) continue;
      final (x, y) = pixel(
        details.positionOf(Win95ChartPointRef(i, active.index)),
      );
      win95Mark(canvas, c, i, x, y, times: 2);
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IterableProperty<String>('series', series.map((one) => one.label)))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// A chart of lines, such as the hours of each week.
///
/// ```dart
/// Win95LineChart(
///   semanticLabel: 'Hours',
///   categories: const ['Mon', 'Tue', 'Wed'],
///   series: [
///     Win95ChartSeries(
///       label: 'Ana',
///       points: const [
///         Win95ChartPoint(0, 4),
///         Win95ChartPoint(1, 6),
///         Win95ChartPoint(2, 5),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// {@category Status}
class Win95LineChart extends _Chart {
  /// Creates a chart with a line for each of [series].
  const Win95LineChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = Win95ChartXAxis.linear,
    this.formatX,
    this.yIncludesZero,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.emptyLabel,
    super.onActivePointChanged,
    super.onShowTable,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// What the x values are, without [categories].
  final Win95ChartXAxis xAxis;

  /// Writes the x values.
  final String Function(double value)? formatX;

  /// Whether the scale begins at 0. When null, it does unless the values lie close
  /// together far from it.
  final bool? yIncludesZero;

  @override
  _Kind get _kind => _Kind.line;
  @override
  Win95ChartXAxis get _xAxis => xAxis;
  @override
  String Function(double value)? get _formatX => formatX;
  @override
  bool get _fromZero => yIncludesZero ?? _nearZero;
}

/// A chart of lines with the areas below them filled. It begins at 0.
///
/// ```dart
/// Win95AreaChart(
///   semanticLabel: 'Hours',
///   categories: days,
///   series: [Win95ChartSeries(label: 'Ana', points: points)],
/// )
/// ```
///
/// {@category Status}
class Win95AreaChart extends _Chart {
  /// Creates a chart with an area for each of [series].
  const Win95AreaChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    super.categories,
    this.xAxis = Win95ChartXAxis.linear,
    this.formatX,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.emptyLabel,
    super.onActivePointChanged,
    super.onShowTable,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// What the x values are, without [categories].
  final Win95ChartXAxis xAxis;

  /// Writes the x values.
  final String Function(double value)? formatX;

  @override
  _Kind get _kind => _Kind.area;
  @override
  Win95ChartXAxis get _xAxis => xAxis;
  @override
  String Function(double value)? get _formatX => formatX;
  @override
  bool get _fromZero => true;
}

/// A chart of points by two numbers, such as what was guessed and what it took.
///
/// ```dart
/// Win95ScatterChart(
///   semanticLabel: 'Guessed and real hours',
///   series: [Win95ChartSeries(label: 'Tasks', points: points)],
/// )
/// ```
///
/// {@category Status}
class Win95ScatterChart extends _Chart {
  /// Creates a chart with a mark for each point.
  const Win95ScatterChart({
    super.key,
    required super.series,
    required super.semanticLabel,
    this.formatX,
    this.yIncludesZero,
    super.height,
    super.valueFormat,
    super.semanticSummary,
    super.emptyLabel,
    super.onActivePointChanged,
    super.onShowTable,
    super.focusNode,
    super.autofocus,
    super.style,
  });

  /// Writes the x values.
  final String Function(double value)? formatX;

  /// Whether the scale of the y values begins at 0. When null, it does unless the
  /// values lie close together far from it.
  final bool? yIncludesZero;

  @override
  _Kind get _kind => _Kind.scatter;
  @override
  Win95ChartXAxis get _xAxis => Win95ChartXAxis.linear;
  @override
  String Function(double value)? get _formatX => formatX;
  @override
  bool get _fromZero => yIncludesZero ?? _nearZero;
}
