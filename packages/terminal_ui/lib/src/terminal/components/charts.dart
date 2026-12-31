/// Charts.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/box.dart';
import '../primitives/control.dart';
import '../primitives/series_color.dart';
import '../primitives/snap.dart';
import '../primitives/style_slots.dart';
import '../style.dart';
import '../theme.dart';
import '../localizations.dart';
import 'containers.dart' show TermDisclosure, TermTable;

/// A number in the app's language, with one decimal below ten.
String _num(RawWidgetsLocalizations l, double v) => l.formatDecimal(
  v,
  fractionDigits: v == v.roundToDouble() || v.abs() >= 10 ? 0 : 1,
);

({double min, double max}) _range(
  Iterable<double> values, {
  double? min,
  double? max,
}) {
  var lo = double.infinity;
  var hi = double.negativeInfinity;
  for (final v in values) {
    lo = math.min(lo, v);
    hi = math.max(hi, v);
  }
  if (lo == double.infinity) return (min: 0, max: 1);
  lo = min ?? lo;
  hi = max ?? hi;
  if (hi <= lo) hi = lo + 1;
  return (min: lo, max: hi);
}

double _at(List<double> values, double t) {
  if (values.length == 1) return values.first;
  final x = t * (values.length - 1);
  final i = x.floor().clamp(0, values.length - 2);
  final f = x - i;
  return values[i] + (values[i + 1] - values[i]) * f;
}

/// A small bar chart in one line, for a trend.
///
/// ```dart
/// TermSparkline(values: const [3, 5, 4, 8, 6, 9], semanticLabel: 'build time, last 6 runs')
/// ```
class TermSparkline extends StatelessWidget {
  /// A bar for each of [values].
  const TermSparkline({
    super.key,
    required this.values,
    this.cols,
    this.semanticLabel,
    this.style,
  });

  /// The values, the oldest first.
  final List<double> values;

  /// Its width in cells; null gives each value a cell.
  final int? cols;

  /// What it shows, as the name for a screen reader, which reads the values
  /// after it.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.chart]. `foregroundColor` is the
  /// colour of the bars.
  ///
  /// Uses only `foregroundColor`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.chart], const {});
    final n = cols ?? values.length;
    final r = _range(values, min: 0);
    final words = TermLocalizations.of(context);
    final l = RawWidgetsLocalizations.of(context);
    final said = values.isEmpty
        ? words.noValuesLabel
        : words.sparklineLabel(
            _num(l, values.first),
            _num(l, values.last),
            _num(l, values.reduce(math.min)),
            _num(l, values.reduce(math.max)),
          );
    return Semantics(
      label: [?semanticLabel, said].join(', '),
      excludeSemantics: true,
      child: CustomPaint(
        size: Size(grid.cols(n), grid.lineHeight),
        painter: _SparkPainter(
          grid: grid,
          values: values,
          cells: n,
          min: r.min,
          max: r.max,
          color: own.foregroundColor ?? theme.dim,
          last: theme.accent,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.grid,
    required this.values,
    required this.cells,
    required this.min,
    required this.max,
    required this.color,
    required this.last,
    required this.rtl,
  });

  final TermGrid grid;
  final List<double> values;
  final int cells;
  final double min;
  final double max;
  final Color color;
  final Color last;

  // Whether the trend runs from the right, the last value at the left.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final cw = grid.cellWidth;
    final band = grid.fontSize;
    final bottom = (size.height + band) / 2;
    for (var i = 0; i < cells; i++) {
      final t = cells == 1 ? 1.0 : i / (cells - 1);
      final v = (_at(values, t) - min) / (max - min);
      final eighths = math.max(1, (v * 8).round());
      final h = band * eighths / 8;
      final x = (rtl ? cells - 1 - i : i) * cw;
      canvas.drawRect(
        Rect.fromLTWH(x + cw * 0.08, bottom - h, cw * 0.84, h),
        Paint()..color = i == cells - 1 ? last : color,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      !listEquals(old.values, values) ||
      old.cells != cells ||
      old.color != color ||
      old.rtl != rtl ||
      old.grid != grid;
}

/// A bar chart with a label and a value on each line.
///
/// ```dart
/// TermBarChart(bars: const [('api', 42), ('web', 18), ('worker', 7)], unit: 'min')
/// ```
class TermBarChart extends StatelessWidget {
  /// A bar for each of [bars].
  const TermBarChart({
    super.key,
    required this.bars,
    this.max,
    this.unit,
    this.semanticLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
    this.interaction = RawChartInteraction.tapOnly,
  });

  /// The label and the value of each bar.
  final List<(String, double)> bars;

  /// The value of a full bar; null takes the largest one.
  final double? max;

  /// The unit after each value.
  final String? unit;

  /// What it shows, as the name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.chart]. `foregroundColor` is the
  /// colour of the bars, `sideColor` that of the dots after them.
  ///
  /// Uses only `foregroundColor`, `sideColor`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment` and `textStyle`.
  final TermStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table; null shows none.
  final String? labelHeader;

  /// Whether a finger picks a bar by a tap only, or by dragging too. If it does
  /// by dragging, the page doesn't scroll there.
  final RawChartInteraction interaction;

  // The names and the values grow with the reader's text to 1.3 times its
  // size, as Material's slider's value label does, so a phone's width
  // keeps both and the bars between them.
  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    return _WithTable(
      toggle: showTableToggle,
      chart: (showTable) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Builder(builder: (context) => _bars(context, showTable)),
      ),
      table: () => RawChartTable(
        series: [
          RawChartSeries(
            label: semanticLabel ?? l.chartValueHeader,
            points: [
              for (final (i, (_, v)) in bars.indexed)
                RawChartPoint(i.toDouble(), v),
            ],
          ),
        ],
        xAxis: RawChartXAxis.band,
        categories: [for (final (label, _) in bars) label],
        formatY: (v) => unit == null ? _num(l, v) : '${_num(l, v)} $unit',
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
    );
  }

  Widget _bars(BuildContext context, VoidCallback showTable) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.chart], const {});
    final l = RawWidgetsLocalizations.of(context);
    String figure(double v) =>
        unit == null ? _num(l, v) : '${_num(l, v)} $unit';
    var labelCols = 0;
    var valueCols = 0;
    for (final (label, v) in bars) {
      labelCols = math.max(labelCols, label.characters.length);
      valueCols = math.max(valueCols, grid.colsIn(grid.widthOf(figure(v))));
    }
    final labelStyle = theme.dimStyle.merge(own.textStyle);
    // ui_core's chart picks a bar: the line under a pointer, a tap, the arrow
    // keys (Up and Down) once it has focus; a screen reader hears the name,
    // the summary and each bar. Each bar is one line, so its band is its line.
    return termSized(
      own,
      RawChartBounds(
        minWidth: grid.cols(labelCols + valueCols + 6),
        child: SizedBox(
          height: grid.lines(bars.length),
          child: RawChart(
            onShowTable: showTable,
            semanticLabel: semanticLabel ?? '',
            series: [
              RawChartSeries(
                label: semanticLabel ?? l.chartValueHeader,
                points: [
                  for (final (i, (_, v)) in bars.indexed)
                    RawChartPoint(i.toDouble(), v),
                ],
              ),
            ],
            xAxis: RawChartXAxis.band,
            categories: [for (final (label, _) in bars) label],
            direction: Axis.vertical,
            interaction: interaction,
            formatY: figure,
            builder: (context, chart) {
              final drawn = chart.series.isEmpty
                  ? const <double>[]
                  : [for (final p in chart.series.first.points) p.y ?? 0];
              final top = max ?? _range(drawn, min: 0).max;
              final focused = chart.states.contains(WidgetState.focused);
              // The bar picked, or while the keys are on the chart the one they
              // are on (before the first arrow, the first): its line shaded as
              // the plot shades a picked column, and with the keys on it the
              // cursor on its name.
              final lit =
                  chart.active?.index ??
                  (focused && bars.isNotEmpty ? 0 : null);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, (label, v)) in bars.indexed)
                    SizedBox(
                      height: grid.lineHeight,
                      child: ColoredBox(
                        color: i == lit
                            ? theme.rule.withValues(alpha: 0.35)
                            : const Color(0x00000000),
                        child: Row(
                          children: [
                            // The cursor stops a cell short of the bar.
                            SizedBox(
                              width: grid.cols(labelCols + 2),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TermStateSprings(
                                  pressed: false,
                                  focused: focused && i == lit,
                                  builder: (context, _, f) => ColoredBox(
                                    color: theme.accent.withValues(
                                      alpha: theme.accent.a * f,
                                    ),
                                    child: SizedBox(
                                      width: grid.cols(labelCols + 1),
                                      child: Text(
                                        label,
                                        style: labelStyle.copyWith(
                                          color: termCursorTextColor(
                                            theme,
                                            labelStyle.color ?? theme.dim,
                                            f,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, c) => CustomPaint(
                                  size: Size(
                                    grid.cols(grid.colsIn(c.maxWidth)),
                                    grid.lineHeight,
                                  ),
                                  painter: TermBlocksPainter(
                                    glyphs: theme.bars,
                                    glyphStyle: theme.textStyle,
                                    grid: grid,
                                    value: top == 0 || i >= drawn.length
                                        ? 0
                                        : drawn[i] / top,
                                    color: own.foregroundColor ?? theme.accent,
                                    track: own.sideColor ?? theme.rule,
                                    textDirection: Directionality.of(context),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: grid.cols(valueCols + 1),
                              child: Text(
                                figure(v),
                                textAlign: TextAlign.end,
                                style: theme.textStyle.merge(own.textStyle),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A chart with its values as a table below it.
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

  // Counts a screen reader's asks: the disclosure keeps its own open state,
  // so an ask builds it afresh, open.
  var _asked = 0;

  void _show() => setState(() {
    _open = true;
    _asked++;
  });

  @override
  Widget build(BuildContext context) => RawChartBounds(
    plotHeight: widget.height,
    // The scale's two ends stand on a line each.
    minPlotHeight: math.max(96, context.termGrid.lines(2)),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: widget.chart(_show)),
        if (widget.toggle || _open) ...[
          SizedBox(height: context.termGrid.lineHeight),
          TermDisclosure(
            key: ValueKey(_asked),
            title: Text(
              RawWidgetsLocalizations.of(context).chartShowTableLabel,
            ),
            initiallyExpanded: _open,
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

/// A cell of that table, drawn as in a [TermTable].
Widget _tableCell(BuildContext context, RawChartTableCellDetails cell) {
  final theme = TermTheme.of(context);
  final grid = context.termGrid;
  final numeric = cell.column > 0;
  return Container(
    height: grid.lineHeight,
    padding: EdgeInsetsDirectional.only(end: grid.cols(2)),
    alignment: numeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    decoration: cell.isHeader
        ? BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: theme.rule,
                width: termStrokeWidth(theme, grid),
              ),
            ),
          )
        : null,
    child: Text(
      cell.text,
      maxLines: 1,
      softWrap: false,
      style: cell.isHeader
          ? theme.boldStyle.copyWith(color: theme.dim)
          : theme.textStyle,
    ),
  );
}

/// A line of a [TermLineChart] or a [TermAreaChart].
@immutable
class TermSeries {
  /// A line called [label] through [values].
  const TermSeries({required this.label, required this.values, this.color});

  /// Its name in the legend.
  final String label;

  /// Its values, the oldest first.
  final List<double> values;

  /// Its colour; null takes the next one of the palette.
  final Color? color;
}

List<Color> _inks(TermThemeData theme, List<TermSeries> series) {
  return [
    for (final (i, s) in series.indexed) s.color ?? termSeriesColor(theme, i),
  ];
}

/// A line chart, drawn in dots.
///
/// A mouse, a finger or the arrow keys pick a point and show its value.
///
/// ```dart
/// TermLineChart(
///   series: const [TermSeries(label: 'p95 ms', values: [120, 135, 128, 160, 142])],
///   xLabels: ('mon', 'fri'),
/// )
/// ```
class TermLineChart extends StatelessWidget {
  /// A chart of [series].
  const TermLineChart({
    super.key,
    required this.series,
    this.lines = 8,
    this.min,
    this.max,
    this.xLabels,
    this.semanticLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  }) : fill = false;

  const TermLineChart._area({
    required this.series,
    this.lines = 8,
    this.min,
    this.max,
    this.xLabels,
    this.semanticLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  }) : fill = true;

  /// The lines.
  final List<TermSeries> series;

  /// Its height, in lines of the grid.
  final int lines;

  /// The value at the bottom; null takes the least one, and 0 in an area chart.
  final double? min;

  /// The value at the top; null takes the greatest one.
  final double? max;

  /// The labels below the start and the end.
  final (String, String)? xLabels;

  /// What it shows, as the name for a screen reader; null reads the names of
  /// the lines.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.chart]. `sideColor` is the colour of
  /// the axes.
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor` and `mouseCursor`.
  final TermStyle? style;

  /// Whether the area below each line is filled.
  final bool fill;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table; null shows none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    return _WithTable(
      height: context.termGrid.lines(lines),
      toggle: showTableToggle,
      chart: (showTable) =>
          Builder(builder: (context) => _chart(context, showTable)),
      table: () => RawChartTable(
        series: [
          for (final s in series)
            RawChartSeries(
              label: s.label,
              points: [
                for (final (i, v) in s.values.indexed)
                  RawChartPoint(i.toDouble(), v),
              ],
            ),
        ],
        formatX: (x) => l.formatDecimal(x.round() + 1),
        formatY: (y) => _num(l, y),
        xHeader: labelHeader ?? '',
        semanticLabel: semanticLabel,
        cellBuilder: _tableCell,
      ),
    );
  }

  Widget _chart(BuildContext context, VoidCallback showTable) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final own = RawStyleOf([style, theme.components.chart], const {});
    final cw = grid.cellWidth;
    final stroke = termStrokeWidth(theme, grid);
    final inks = _inks(theme, series);
    // The axis column is as wide as the widest label the data could give;
    // the plot takes whole cells after it.
    final r0 = _range(
      series.expand((s) => s.values),
      min: min ?? (fill ? 0 : null),
      max: max,
    );
    final l = RawWidgetsLocalizations.of(context);
    int cells(double v) => grid.colsIn(grid.widthOf(_num(l, v)));
    final axisCols = math.max(cells(r0.max), cells(r0.min)) + 1;
    final axisWidth = grid.cols(axisCols);
    // The chart reads in the page's direction: right to left, its points
    // run from the right and its scale stands at the right.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final plot = SizedBox(
      height: grid.lines(lines),
      child: LayoutBuilder(
        builder: (context, c) {
          final cols = grid.colsIn(c.maxWidth - axisWidth);
          final plotWidth = grid.cols(cols);
          // A shorter box takes whole lines off the plot.
          final plotHeight = grid.lines(
            c.hasBoundedHeight
                ? math.min(lines, (c.maxHeight / grid.lineHeight + .01).floor())
                : lines,
          );
          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: axisWidth + plotWidth,
              height: plotHeight,
              child: RawChart(
                onShowTable: showTable,
                series: [
                  for (final s in series)
                    RawChartSeries(
                      label: s.label,
                      points: [
                        for (final (i, v) in s.values.indexed)
                          RawChartPoint(i.toDouble(), v),
                      ],
                    ),
                ],
                semanticLabel:
                    semanticLabel ?? series.map((s) => s.label).join(', '),
                yIncludesZero: fill,
                // The points by their place, from 1.
                formatX: (x) => l.formatDecimal(x.round() + 1),
                formatY: (y) => _num(l, y),
                // ui_core's x runs between the first and last dot columns'
                // middles, a quarter cell in from the plot's sides.
                padding: EdgeInsetsDirectional.only(
                  start: axisWidth + cw / 4,
                  end: cw / 4,
                ),
                builder: (context, chart) {
                  final drawn = [
                    for (final s in chart.series)
                      [for (final p in s.points) p.y ?? 0],
                  ];
                  final r = _range(
                    drawn.expand((v) => v),
                    min: min ?? (fill ? 0 : null),
                    max: max,
                  );
                  final focused = chart.states.contains(WidgetState.focused);
                  final rule = own.sideColor ?? theme.rule;
                  final active = chart.active;
                  // While the keys are on the chart, the point they are on
                  // (before the first arrow, the first) has its column
                  // shaded; its value is written once picked.
                  final lit =
                      active ??
                      (focused && drawn.isNotEmpty && drawn.first.isNotEmpty
                          ? const RawChartPointRef(0, 0)
                          : null);
                  int? cell;
                  String? readout;
                  if (lit != null) {
                    final at = chart.positionOf(lit).dx - (rtl ? 0 : axisWidth);
                    cell = (at / cw).floor().clamp(0, math.max(0, cols - 1));
                  }
                  if (active != null) {
                    final v = drawn[active.series][active.index];
                    readout =
                        '${series.length > 1 ? '${series[active.series].label} ' : ''}${_num(l, v)}';
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TermStateSprings(
                        pressed: false,
                        focused: focused,
                        builder: (context, _, f) {
                          final scale = theme.dimStyle.copyWith(
                            color: termCursorTextColor(theme, theme.dim, f),
                          );
                          return ColoredBox(
                            color: theme.accent.withValues(
                              alpha: theme.accent.a * f,
                            ),
                            child: SizedBox(
                              width: axisWidth,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      end: cw,
                                    ),
                                    child: Text(_num(l, r.max), style: scale),
                                  ),
                                  Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      end: cw,
                                    ),
                                    child: Text(_num(l, r.min), style: scale),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(
                        width: plotWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: BorderDirectional(
                              start: BorderSide(color: rule, width: stroke),
                              bottom: BorderSide(color: rule, width: stroke),
                            ),
                          ),
                          child: Stack(
                            children: [
                              // The picked point's column, shaded.
                              if (cell != null)
                                Positioned(
                                  left: grid.cols(cell),
                                  top: 0,
                                  bottom: 0,
                                  width: cw,
                                  child: ColoredBox(
                                    color: theme.rule.withValues(alpha: 0.35),
                                  ),
                                ),
                              CustomPaint(
                                size: Size(plotWidth, plotHeight),
                                painter: _PlotPainter(
                                  grid: grid,
                                  series: drawn,
                                  inks: inks,
                                  min: r.min,
                                  max: r.max,
                                  fill: fill,
                                  rtl: rtl,
                                ),
                              ),
                              // Its value, on the top line, beside the
                              // column on the side with room.
                              if (cell != null && readout != null)
                                Positioned(
                                  top: 0,
                                  left: cell < cols / 2
                                      ? grid.cols(cell + 1)
                                      : null,
                                  right: cell < cols / 2
                                      ? null
                                      : plotWidth - grid.cols(cell),
                                  child: ColoredBox(
                                    color: theme.background,
                                    child: Text(
                                      readout,
                                      maxLines: 1,
                                      softWrap: false,
                                      style: theme.textStyle.copyWith(
                                        color: inks[active!.series],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
    return termSized(
      own,
      termPadded(
        own,
        Directionality.of(context),
        RawChartBounds(
          plotHeight: grid.lines(lines),
          minWidth: axisWidth + grid.cols(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(child: plot),
              ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (xLabels != null)
                      Padding(
                        padding: EdgeInsetsDirectional.only(start: axisWidth),
                        // As wide as the plot, whose cells are whole: the
                        // last word ends where the axis does.
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          heightFactor: 1,
                          child: TermSnap(
                            grid: grid,
                            fill: true,
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: cw,
                              children: [
                                Text(xLabels!.$1, style: theme.dimStyle),
                                Text(xLabels!.$2, style: theme.dimStyle),
                              ],
                            ),
                          ),
                        ),
                      ),
                    if (series.length > 1 ||
                        series.isNotEmpty && semanticLabel == null)
                      Padding(
                        padding: EdgeInsetsDirectional.only(start: axisWidth),
                        child: Wrap(
                          spacing: grid.cols(2),
                          children: [
                            for (final (i, s) in series.indexed)
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${context.termGlyphs.filled} ',
                                      style: theme.textStyle.copyWith(
                                        color: inks[i],
                                      ),
                                    ),
                                    TextSpan(
                                      text: s.label,
                                      style: theme.dimStyle,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A line chart whose area below each line is filled.
///
/// ```dart
/// TermAreaChart(series: const [TermSeries(label: 'requests', values: [4, 9, 7, 12, 10])])
/// ```
class TermAreaChart extends StatelessWidget {
  /// A chart of [series].
  const TermAreaChart({
    super.key,
    required this.series,
    this.lines = 8,
    this.min,
    this.max,
    this.xLabels,
    this.semanticLabel,
    this.style,
    this.showTableToggle = false,
    this.labelHeader,
  });

  /// The lines.
  final List<TermSeries> series;

  /// Its height, in lines of the grid.
  final int lines;

  /// The value at the bottom; null takes 0.
  final double? min;

  /// The value at the top; null takes the greatest one.
  final double? max;

  /// The labels below the start and the end.
  final (String, String)? xLabels;

  /// What it shows, as the name for a screen reader; null reads the names of
  /// the lines.
  final String? semanticLabel;

  /// Its style, over [TermComponentThemes.chart]. `sideColor` is the colour of
  /// the axes.
  ///
  /// Doesn't use `backgroundColor`, `foregroundColor` and `mouseCursor`.
  final TermStyle? style;

  /// Whether there is a button below the chart that opens its values as a
  /// table. A screen reader can always open it.
  final bool showTableToggle;

  /// The heading of the first column of that table; null shows none.
  final String? labelHeader;

  @override
  Widget build(BuildContext context) => TermLineChart._area(
    series: series,
    lines: lines,
    min: min,
    max: max,
    xLabels: xLabels,
    semanticLabel: semanticLabel,
    style: style,
    showTableToggle: showTableToggle,
    labelHeader: labelHeader,
  );
}

class _PlotPainter extends CustomPainter {
  _PlotPainter({
    required this.grid,
    required this.series,
    required this.inks,
    required this.min,
    required this.max,
    required this.fill,
    required this.rtl,
  });

  final TermGrid grid;
  final List<List<double>> series;
  final List<Color> inks;
  final double min;
  final double max;
  final bool fill;

  // Whether the points run from the right.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final cw = grid.cellWidth;
    final lh = grid.lineHeight;
    final across = (size.width / cw).round() * 2;
    final down = (size.height / lh).round() * 4;
    if (across < 2 || down < 2) return;
    final r = math.max(1.0, cw * 0.11);
    Offset dot(int x, int y) =>
        Offset(((rtl ? across - 1 - x : x) + 0.5) * cw / 2, (y + 0.5) * lh / 4);
    for (final (k, values) in series.indexed) {
      if (values.isEmpty) continue;
      final line = Paint()..color = inks[k];
      final under = Paint()..color = inks[k].withValues(alpha: 0.35);
      int? was;
      for (var x = 0; x < across; x++) {
        final v = (_at(values, x / (across - 1)) - min) / (max - min);
        final y = ((1 - v.clamp(0.0, 1.0)) * (down - 1)).round();
        if (fill) {
          for (var below = y + 1; below < down; below++) {
            canvas.drawCircle(dot(x, below), r, under);
          }
        }
        final from = was == null ? y : math.min(was + 1, y);
        final to = was == null ? y : math.max(was - 1, y);
        for (var yy = math.min(from, to); yy <= math.max(from, to); yy++) {
          canvas.drawCircle(dot(x, yy), r, line);
        }
        was = y;
      }
    }
  }

  @override
  bool shouldRepaint(_PlotPainter old) =>
      old.grid != grid ||
      old.min != min ||
      old.max != max ||
      old.fill != fill ||
      old.rtl != rtl ||
      !listEquals(old.inks, inks) ||
      old.series.length != series.length ||
      [
        for (var i = 0; i < series.length; i++)
          listEquals(old.series[i], series[i]),
      ].contains(false);
}
