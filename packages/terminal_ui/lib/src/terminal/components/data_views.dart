/// Terminal's gauge, heatmap and scatter chart: blocks, shades and braille on the screen's cells.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid.dart';
import '../primitives/control.dart' show termStrokeWidth;
import '../theme.dart';
import '../primitives/box.dart' show TermBlocksPainter;

export 'package:ui_core/ui_core.dart'
    show
        RawChartFormat,
        RawChartInteraction,
        RawChartPoint,
        RawChartPointRef,
        RawChartSeries,
        RawChartValueFormat,
        RawHeatmapCell;

part 'value_pickers.dart';

/// A reading as a bar of blocks on the screen's cells, as Terminal draws a
/// meter: what it measures in the dim ink, the reading in brackets (`[72 km/h]`)
/// in the zone's ink, the bar filled to the eighth of a cell over a dim track,
/// and the scale's ends under it. No dial: a terminal has none.
///
/// The gauge is ui_core's [RawGauge]: a screen reader hears one node, its
/// [semanticLabel] (else [label]) and the reading as [valueFormat] writes it
/// ("72 km/h"), else a whole percentage of the scale. [low], [high] and
/// [optimum] split the scale into zones as an HTML meter's do: the reading
/// and the bar take the success ink in the best zone, the warning ink in the
/// next and the danger ink in the worst. The bar fills from the reading
/// start, from the right right to left.
///
/// ```dart
/// TermGauge(
///   value: 72,
///   max: 120,
///   high: 100,
///   label: 'Speed',
///   valueFormat: const RawChartValueFormat(suffix: ' km/h'),
/// )
/// ```
class TermGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
  const TermGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.valueFormat,
    this.cols = 20,
    this.semanticLabel,
    this.semanticValue,
  }) : assert(min <= max, 'min passes max'),
       assert(cols > 0, 'a bar needs a cell');

  /// The reading, from [min] to [max] (held between them).
  final double value;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// Where the low part of the scale ends; null, at [min].
  final double? low;

  /// Where the high part of the scale starts; null, at [max].
  final double? high;

  /// The best reading, which says which part of the scale is good; null,
  /// the middle of the scale.
  final double? optimum;

  /// What it measures, before the reading; also its screen reader name when
  /// [semanticLabel] is null.
  final String? label;

  /// How the reading and the scale's ends are written, with their unit;
  /// null, a whole percentage of the scale.
  final RawChartValueFormat? valueFormat;

  /// The bar's length in cells, or as many whole ones as the line leaves it.
  final int cols;

  /// What a screen reader calls it; null, [label].
  final String? semanticLabel;

  /// What a screen reader hears as the reading; null, the reading as
  /// [valueFormat] writes it.
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final words = RawWidgetsLocalizations.of(context);
    final format = valueFormat;
    final label = this.label;
    final ends = format == null
        ? (words.formatPercent(0), words.formatPercent(1))
        : (format.format(min, words), format.format(max, words));
    return RawGauge(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      valueFormat: valueFormat,
      semanticLabel: semanticLabel ?? label,
      semanticValue: semanticValue,
      builder: (context, gauge) {
        final ink = switch (gauge.zone) {
          RawMeterZone.optimum => theme.success,
          RawMeterZone.suboptimal => theme.warning,
          RawMeterZone.critical => theme.danger,
        };
        return RawChartBounds(
          // The brackets and a few figures between them, at any text size.
          minWidth: grid.cols(6),
          child: LayoutBuilder(
            builder: (context, box) {
              final cells = box.hasBoundedWidth
                  ? math.max(1, math.min(cols, grid.colsIn(box.maxWidth)))
                  : cols;
              return SizedBox(
                width: grid.cols(cells),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: grid.cellWidth,
                      children: [
                        if (label != null) Text(label, style: theme.dimStyle),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('[', style: theme.dimStyle),
                            Flexible(
                              child: Text(
                                format == null
                                    ? words.formatPercent(gauge.fraction)
                                    : gauge.valueLabel,
                                style: theme.boldStyle.copyWith(color: ink),
                              ),
                            ),
                            Text(']', style: theme.dimStyle),
                          ],
                        ),
                      ],
                    ),
                    CustomPaint(
                      size: Size(grid.cols(cells), grid.lineHeight),
                      painter: TermBlocksPainter(
                        glyphs: theme.bars,
                        glyphStyle: theme.textStyle,
                        grid: grid,
                        value: gauge.fraction,
                        color: ink,
                        track: theme.rule,
                        textDirection: Directionality.of(context),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            ends.$1,
                            style: theme.dimStyle,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            ends.$2,
                            style: theme.dimStyle,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('cols', cols, defaultValue: 20))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null));
  }
}

/// A grid of values on the screen's cells: each cell one to four cells of a
/// shade glyph, ░ ▒ ▓ █ by value in the text's ink, values below zero (on a
/// scale that crosses it) in the danger ink, zero a dim dot; the picked cell,
/// and the app's own ([highlight]), in the accent, its value in brackets.
/// While its focus shows, the names down its start stand in inverse video, as
/// a terminal selection does.
///
/// The heatmap is ui_core's [RawHeatmap]. A mouse shows the cell under it,
/// a tap holds one, a finger scrubs along a row; it is one Tab stop, the
/// arrows move a cell at a time (passing over cells with no value), Home
/// and End go to a row's ends and, with Control or Command, the grid's,
/// Escape lets go. A screen reader hears [semanticLabel] and a sentence
/// about the data, or the picked cell ("Mon, 9 AM: 4"), and "Show data
/// table" when [onShowTable] is given. Colour is never the only channel:
/// the readout and the table say every value. Its cells are square, filling
/// the width.
///
/// ```dart
/// TermHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
class TermHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const TermHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.valueFormat,
    this.formatValue,
    this.highlight,
    this.legend = true,
    this.semanticSummary,
    this.emptyLabel,
    this.onActiveCellChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.interaction = RawChartInteraction.tapAndDrag,
  });

  /// The values, a list per row; null, a cell with no value (drawn empty).
  final List<List<double?>> values;

  /// Each row's name, at the row's start.
  final List<String> rowLabels;

  /// Each column's name, under the grid (as many as fit).
  final List<String> columnLabels;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// The scale's least value; null, the least value given.
  final double? min;

  /// The scale's greatest value; null, the greatest value given.
  final double? max;

  /// How a value is written, with its unit, in the readout, the legend and
  /// what a screen reader hears; null, the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// Writes a value in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// The app's own cell to mark (today, the current hour), drawn as the
  /// picked cell is.
  final RawHeatmapCell? highlight;

  /// Show the scale's key, least to greatest, under the grid.
  final bool legend;

  /// What a screen reader hears of the data; null, a sentence built from it.
  final String? semanticSummary;

  /// The words a heatmap with no values shows; null, the look's own.
  final String? emptyLabel;

  /// Called when the picked cell changes; null when none is picked.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Offered to a screen reader as "Show data table": show the values as a
  /// table (`RawChartTable` of [RawHeatmap.seriesOf]).
  final VoidCallback? onShowTable;

  /// The grid's focus node.
  final FocusNode? focusNode;

  /// Whether the grid takes the focus when it first builds.
  final bool autofocus;

  /// What a touch or a click does: picks a cell (the default), or goes on to
  /// a card holding the grid ([RawChartInteraction.dragOnly],
  /// [RawChartInteraction.hoverOnly]). A mouse's hover, the keyboard and a
  /// screen reader pick in every mode.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The row names' gutter is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _heatmap(context),
  );

  Widget _heatmap(BuildContext context) {
    final ink = _TermDataInk.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    String say(double v) =>
        formatValue?.call(v) ??
        (valueFormat ?? const RawChartValueFormat()).format(v, words);
    final given = [
      for (final row in values)
        for (final v in row) ?v,
    ];
    if (given.isEmpty) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ink.empty(context, emptyLabel, 120),
      );
    }
    final least = min ?? given.reduce(math.min);
    final most = max ?? given.reduce(math.max);
    final rowGutter =
        _widest(rowLabels, ink.label, scaler, direction) + ink.gap;
    final line = _lineOf(ink.label, scaler);
    final Widget grid = _TermCellBox(
      columns: values.fold(0, (most, row) => math.max(most, row.length)),
      rows: values.length,
      gutter: rowGutter,
      foot: line,
      child: RawHeatmap(
        values: values,
        rowLabels: rowLabels,
        columnLabels: columnLabels,
        semanticLabel: semanticLabel,
        min: min,
        max: max,
        valueFormat: valueFormat,
        formatValue: formatValue,
        semanticSummary: semanticSummary,
        onActiveCellChanged: onActiveCellChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        interaction: interaction,
        padding: EdgeInsetsDirectional.only(start: rowGutter, bottom: line),
        builder: (context, map) {
          final active = map.active;
          final rect = map.activeRect;
          return ink.focusFrame(
            context,
            focused: map.states.contains(WidgetState.focused),
            frame: map.grid,
            mark: rect,
            child: MouseRegion(
              cursor: SystemMouseCursors.precise,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(
                    size: map.size,
                    painter: _TermHeatmapPainter(
                      map,
                      ink,
                      scaler,
                      rowLabels: rowLabels,
                      columnLabels: columnLabels,
                      highlight: highlight,
                    ),
                  ),
                  if (active != null && rect != null)
                    if (map.valueAt(active) case final v?)
                      Positioned.fill(
                        child: _Readout(
                          anchor: rect.topCenter,
                          extent: rect.height,
                          lift: map.activeBy == PointerDeviceKind.touch
                              ? 40
                              : ink.gap,
                          child: ink.readout(context, _cellTitle(active), [
                            (null, '', say(v)),
                          ]),
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (!legend) return grid;
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          grid,
          SizedBox(height: ink.gap * 2),
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: rowGutter),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ink.gap,
                runSpacing: ink.gap / 2,
                children: [
                  Text(say(least), style: ink.label),
                  CustomPaint(
                    size: Size(5 * ink.swatch + 4 * ink.cellGap, ink.swatch),
                    painter: _TermRampPainter(
                      ink,
                      signed: least < 0 && most > 0,
                      rtl: direction == TextDirection.rtl,
                    ),
                  ),
                  Text(say(most), style: ink.label),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _cellTitle(RawHeatmapCell cell) => [
    if (cell.row < rowLabels.length) rowLabels[cell.row],
    if (cell.column < columnLabels.length) columnLabels[cell.column],
  ].join(', ');

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rows', values.length))
      ..add(IterableProperty<String>('rowLabels', rowLabels))
      ..add(IterableProperty<String>('columnLabels', columnLabels))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatValue', formatValue))
      ..add(
        DiagnosticsProperty<RawHeatmapCell>(
          'highlight',
          highlight,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawHeatmapCell?>>.has(
          'onActiveCellChanged',
          onActiveCellChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      );
  }
}

class _TermHeatmapPainter extends CustomPainter {
  _TermHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
  });

  final RawHeatmapDetails map;
  final _TermDataInk ink;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;
  final RawHeatmapCell? highlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (map.rows == 0 || map.columns == 0) return;
    ink.paintPlot(canvas, map.grid);
    final signed = map.min < 0 && map.max > 0;
    final reach = math.max(map.min.abs(), map.max.abs());
    for (var r = 0; r < map.rows; r++) {
      for (var c = 0; c < map.columns; c++) {
        final cell = RawHeatmapCell(r, c);
        final v = map.valueAt(cell);
        if (v == null) continue;
        ink.paintCell(
          canvas,
          _inset(map.cellRect(cell)),
          map.fractionOf(v),
          signed ? (reach == 0 ? 0.0 : clampDouble(v / reach, -1, 1)) : null,
        );
      }
    }
    for (final mark in {?highlight, ?map.active}) {
      if (mark.row >= map.rows || mark.column >= map.columns) continue;
      if (map.valueAt(mark) == null) continue;
      final v = map.valueAt(mark)!;
      ink.paintCellMark(
        canvas,
        _inset(map.cellRect(mark)),
        map.fractionOf(v),
        signed ? (reach == 0 ? 0.0 : clampDouble(v / reach, -1, 1)) : null,
      );
    }
    final rtl = map.textDirection == TextDirection.rtl;
    final cellHeight = map.grid.height / map.rows;
    // Row names at each row's start, as many as their lines leave room for.
    final rowStride = cellHeight <= 0
        ? map.rows
        : math.max(1, (_lineOf(ink.label, scaler) / cellHeight).ceil());
    for (var r = 0; r < map.rows && r < rowLabels.length; r += rowStride) {
      final text = _text(rowLabels[r], ink.rowLabel, scaler, map.textDirection);
      final y = map.grid.top + cellHeight * (r + 0.5) - text.height / 2;
      final x = rtl
          ? map.grid.right + ink.gap
          : map.grid.left - ink.gap - text.width;
      text.paint(canvas, Offset(x, y));
      text.dispose();
    }
    // Column names under the grid, as many as fit side by side.
    _paintFoot(
      canvas,
      [
        for (var c = 0; c < map.columns && c < columnLabels.length; c++)
          (columnLabels[c], map.cellRect(RawHeatmapCell(0, c)).center.dx),
      ],
      top: map.grid.bottom,
      from: map.grid.left,
      to: size.width,
      gap: ink.gap,
      style: ink.label,
      scaler: scaler,
      direction: map.textDirection,
    );
  }

  Rect _inset(Rect cell) => cell.deflate(ink.cellGap / 2);

  @override
  bool shouldRepaint(_TermHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// The scale's key: five cells from the least value to the greatest.
class _TermRampPainter extends CustomPainter {
  _TermRampPainter(this.ink, {required this.signed, required this.rtl});

  final _TermDataInk ink;
  final bool signed;

  /// Whether the least value stands at the right, as the reader reads.
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final f = i / 4;
      final rect = Rect.fromLTWH(
        (rtl ? 4 - i : i) * (ink.swatch + ink.cellGap),
        0,
        ink.swatch,
        ink.swatch,
      );
      ink.paintCell(canvas, rect, f, signed ? f * 2 - 1 : null);
    }
  }

  @override
  bool shouldRepaint(_TermRampPainter old) =>
      old.ink != ink || old.signed != signed || old.rtl != rtl;
}

/// Points against two scales in braille, two dots across and four down a
/// cell: a dot per point in its series' ink (one, two side by side, two
/// stacked), on dim dotted rules; the picked one a block cell, a dotted line
/// down to its place and its values in brackets. While its focus shows, the
/// scale's column stands in inverse video, as a terminal selection does.
///
/// The chart is ui_core's [RawChart] picking the nearest point: a mouse
/// shows the point nearest it, a tap holds one, a finger scrubs; it is one
/// Tab stop, Left and Right step through a series' points in x order, Up and
/// Down go to the next or previous series at the point nearest along x.
/// A screen reader hears [semanticLabel] and a sentence about the data, or
/// the picked point ("2.6, Cats: 4.4"), and "Show data table" when
/// [onShowTable] is given. Each series has its own mark as well as its own
/// ink, so colour is never the only channel. Points are taken in x order
/// (the chart sorts them), and [RawChartPointRef.index] counts them in that
/// order.
///
/// ```dart
/// TermScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
class TermScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const TermScatterChart({
    super.key,
    required this.series,
    required this.semanticLabel,
    this.height = 220,
    this.formatX,
    this.formatY,
    this.valueFormat,
    this.semanticSummary,
    this.emptyLabel,
    this.onActivePointChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.interaction = RawChartInteraction.tapAndDrag,
  });

  /// The points, a series each.
  final List<RawChartSeries> series;

  /// What a screen reader calls it.
  final String semanticLabel;

  /// The plot's height with its labels (the key, for more than one series,
  /// goes under it).
  final double height;

  /// Writes an x value on the axis, in the readout and to a screen reader;
  /// null, the reader's numbers.
  final RawChartFormat? formatX;

  /// Writes a y value in place of [valueFormat].
  final RawChartFormat? formatY;

  /// How y values are written, with their unit; null, the reader's numbers.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader hears of the data; null, a sentence built from it.
  final String? semanticSummary;

  /// The words a chart with no points shows; null, the look's own.
  final String? emptyLabel;

  /// Called when the picked point changes; null when none is picked.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Offered to a screen reader as "Show data table".
  final VoidCallback? onShowTable;

  /// The chart's focus node.
  final FocusNode? focusNode;

  /// Whether the chart takes the focus when it first builds.
  final bool autofocus;

  /// What a touch or a click does: picks a point and a drag scrubs (the
  /// default), or goes on to a card holding the chart
  /// ([RawChartInteraction.dragOnly], [RawChartInteraction.hoverOnly]). A
  /// mouse's hover, the keyboard and a screen reader pick in every mode.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) {
    final ink = _TermDataInk.of(context);
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final ordered = [
      for (final s in series)
        RawChartSeries(
          label: s.label,
          points: [...s.points]..sort((a, b) => a.x.compareTo(b.x)),
        ),
    ];
    if (!ordered.any((s) => s.points.any((p) => p.y != null))) {
      return Semantics(
        container: true,
        label: semanticLabel,
        child: ink.empty(context, emptyLabel, height),
      );
    }
    String sayX(double x) =>
        formatX?.call(x) ?? const RawChartValueFormat().format(x, words);
    String sayY(double y) =>
        formatY?.call(y) ??
        (valueFormat ?? const RawChartValueFormat()).format(y, words);
    final line = _lineOf(ink.figure, scaler);
    final many = ordered.length > 1;
    final chart = SizedBox(
      height: ink.lines(height),
      child: RawChart(
        series: ordered,
        semanticLabel: semanticLabel,
        picking: RawChartPicking.nearest,
        yIncludesZero: false,
        formatX: formatX,
        formatY: formatY,
        valueFormat: valueFormat,
        semanticSummary: semanticSummary,
        onActivePointChanged: onActivePointChanged,
        onShowTable: onShowTable,
        focusNode: focusNode,
        autofocus: autofocus,
        interaction: interaction,
        padding: EdgeInsetsDirectional.fromSTEB(0, line, line / 2, line),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: ink.figure,
              textScaler: scaler,
              textDirection: direction,
            ) +
            ink.gap,
        builder: (context, chart) {
          final active = chart.active;
          final at = chart.activePosition;
          return ink.focusFrame(
            context,
            focused: chart.states.contains(WidgetState.focused),
            // The scale's column holds the half lines its end figures stand out by.
            frame: Rect.fromLTRB(
              chart.plotArea.left,
              chart.plotArea.top - line / 2,
              chart.plotArea.right,
              chart.plotArea.bottom + line / 2,
            ),
            mark: at == null ? null : Rect.fromCircle(center: at, radius: 0),
            child: MouseRegion(
              cursor: SystemMouseCursors.precise,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(
                    size: chart.size,
                    painter: _TermScatterPainter(
                      chart,
                      ink,
                      scaler,
                      many: many,
                    ),
                  ),
                  if (active != null && at != null)
                    if (chart.series[active.series].points[active.index]
                        case RawChartPoint(:final x, :final y?))
                      Positioned.fill(
                        child: _Readout(
                          anchor: at,
                          lift: chart.activeBy == PointerDeviceKind.touch
                              ? 40
                              : ink.markRadius * 2 + ink.gap,
                          child: ink.readout(context, sayX(x), [
                            (
                              many ? active.series : null,
                              ordered[active.series].label,
                              sayY(y),
                            ),
                          ]),
                        ),
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
    return RawChartBounds(
      plotHeight: height,
      minWidth: context.termGrid.cols(8),
      child: !many
          ? chart
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(child: chart),
                SizedBox(height: ink.gap * 2),
                ExcludeSemantics(
                  child: Wrap(
                    spacing: ink.gap * 3,
                    runSpacing: ink.gap,
                    children: [
                      for (var s = 0; s < ordered.length; s++)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomPaint(
                              size: Size(
                                ink.grid.cellWidth,
                                ink.grid.lineHeight,
                              ),
                              painter: _TermKeyPainter(ink, s),
                            ),
                            SizedBox(width: ink.gap),
                            Flexible(
                              child: Text(ordered[s].label, style: ink.label),
                            ),
                          ],
                        ),
                    ],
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
      ..add(IterableProperty<RawChartSeries>('series', series))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('height', height, defaultValue: 220.0))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatX', formatX))
      ..add(ObjectFlagProperty<RawChartFormat>.has('formatY', formatY))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(StringProperty('emptyLabel', emptyLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<RawChartPointRef?>>.has(
          'onActivePointChanged',
          onActivePointChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onShowTable', onShowTable))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
        ),
      );
  }
}

class _TermScatterPainter extends CustomPainter {
  _TermScatterPainter(this.chart, this.ink, this.scaler, {required this.many});

  final RawChartDetails chart;
  final _TermDataInk ink;
  final TextScaler scaler;
  final bool many;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = chart.plotArea;
    final rtl = chart.textDirection == TextDirection.rtl;
    ink.paintPlot(canvas, plot);
    final yStride = _tickStride(chart.yTicks, _lineOf(ink.rowLabel, scaler));
    for (final (i, tick) in chart.yTicks.indexed) {
      ink.paintRule(canvas, plot, tick.position);
      if (i % yStride != 0) continue;
      final text = _text(tick.label, ink.rowLabel, scaler, chart.textDirection);
      final x = rtl ? plot.right + ink.gap : plot.left - ink.gap - text.width;
      text.paint(canvas, Offset(x, tick.position - text.height / 2));
      text.dispose();
    }
    _paintFoot(
      canvas,
      [for (final tick in chart.xTicks) (tick.label, tick.position)],
      top: plot.bottom,
      // Clear of the lowest value's name, which hangs half a line under the
      // plot.
      from: rtl ? 0 : plot.left,
      to: rtl ? plot.right : size.width,
      gap: ink.gap,
      style: ink.figure,
      scaler: scaler,
      direction: chart.textDirection,
    );
    ink.paintBaseline(canvas, plot);
    final active = chart.active;
    for (var s = 0; s < chart.series.length; s++) {
      final points = chart.series[s].points;
      for (var i = 0; i < points.length; i++) {
        final ref = RawChartPointRef(s, i);
        if (points[i].y == null || ref == active) continue;
        ink.paintMark(
          canvas,
          chart.positionOf(ref),
          many ? s : 0,
          picked: false,
        );
      }
    }
    if (active != null &&
        chart.series[active.series].points[active.index].y != null) {
      final at = chart.positionOf(active);
      ink.paintGuides(canvas, plot, at);
      ink.paintMark(canvas, at, many ? active.series : 0, picked: true);
    }
  }

  @override
  bool shouldRepaint(_TermScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// A series' mark in the key.
class _TermKeyPainter extends CustomPainter {
  _TermKeyPainter(this.ink, this.series);

  final _TermDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.drawMark(canvas, size.center(Offset.zero), series);

  @override
  bool shouldRepaint(_TermKeyPainter old) =>
      old.ink != ink || old.series != series;
}

/// Lays a readout over [anchor]: above it by [lift], below it when there is
/// no room above, and inside the box.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.anchor,
    required this.lift,
    this.extent = 0,
    required this.child,
  });

  final Offset anchor;
  final double lift;

  /// How far the mark reaches below [anchor]: a readout with no room above
  /// stands that far lower, clear of it.
  final double extent;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: CustomSingleChildLayout(
        delegate: _ReadoutLayout(anchor, lift, extent),
        child: child,
      ),
    ),
  );
}

class _ReadoutLayout extends SingleChildLayoutDelegate {
  _ReadoutLayout(this.anchor, this.lift, this.extent);

  final Offset anchor;
  final double lift;
  final double extent;

  // A readout may be wider than a small grid: it then stands centred over
  // it, past its edges.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: math.max(constraints.maxWidth, 240));

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = child.width > size.width
        ? (size.width - child.width) / 2
        : clampDouble(anchor.dx - child.width / 2, 0, size.width - child.width);
    var y = anchor.dy - lift - child.height;
    if (y < 0) {
      y = math.min(
        anchor.dy + extent + lift,
        math.max(0.0, size.height - child.height),
      );
    }
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) =>
      old.anchor != anchor || old.lift != lift || old.extent != extent;
}

TextPainter _text(
  String text,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: direction,
  textScaler: scaler,
  maxLines: 1,
)..layout();

/// How many of [ticks] each named one stands for, so that names [line] high
/// up a plot's side stay clear of each other.
int _tickStride(List<RawScaleTick> ticks, double line) {
  if (ticks.length < 2) return 1;
  final pitch = (ticks[1].position - ticks[0].position).abs();
  return pitch <= 0 ? ticks.length : math.max(1, (line / pitch).ceil());
}

/// Paints the (name, centre) pairs [names] along a plot's foot at [top], each
/// centred on its mark and held between [from] and [to]: every one, or every
/// second, third and so on from the reading start, the most that stand [gap]
/// apart.
void _paintFoot(
  Canvas canvas,
  List<(String, double)> names, {
  required double top,
  required double from,
  required double to,
  required double gap,
  required TextStyle style,
  required TextScaler scaler,
  required TextDirection direction,
}) {
  final texts = [
    for (final (name, _) in names) _text(name, style, scaler, direction),
  ];
  final lefts = [
    for (final (i, (_, centre)) in names.indexed)
      clampDouble(
        centre - texts[i].width / 2,
        math.min(from, to - texts[i].width),
        math.max(0.0, to - texts[i].width),
      ),
  ];
  bool clear(int stride) {
    for (var i = stride; i < names.length; i += stride) {
      final (a, b) = lefts[i - stride] <= lefts[i]
          ? (i - stride, i)
          : (i, i - stride);
      if (lefts[a] + texts[a].width + gap > lefts[b]) return false;
    }
    return true;
  }

  var stride = 1;
  while (!clear(stride)) {
    stride++;
  }
  for (var i = 0; i < names.length; i += stride) {
    texts[i].paint(canvas, Offset(lefts[i], top));
  }
  for (final text in texts) {
    text.dispose();
  }
}

double _widest(
  List<String> texts,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) {
  var widest = 0.0;
  for (final t in texts) {
    final text = _text(t, style, scaler, direction);
    widest = math.max(widest, text.width);
    text.dispose();
  }
  return widest.ceilToDouble();
}

double _lineOf(TextStyle style, TextScaler scaler) =>
    (scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.3)).ceilToDouble();

class _TermDataInk {
  _TermDataInk._(this.theme, this.grid, this.direction, this.scaler);

  factory _TermDataInk.of(BuildContext context) => _TermDataInk._(
    TermTheme.of(context),
    context.termGrid,
    Directionality.of(context),
    MediaQuery.textScalerOf(context),
  );

  final TermThemeData theme;
  final TermGrid grid;
  final TextDirection direction;
  final TextScaler scaler;

  /// Whether the keyboard's focus shows: the scale's column then stands in
  /// inverse video, as a terminal selection does. Set by [focusFrame], read
  /// when the chart paints.
  bool focused = false;

  TextStyle get figure => theme.dimStyle;
  TextStyle get label => theme.dimStyle;
  TextStyle get caption => theme.dimStyle;

  // The names down the scale's column: the background's ink on the accent
  // while the focus shows.
  TextStyle get rowLabel => focused
      ? theme.textStyle.copyWith(color: theme.background)
      : theme.dimStyle;

  double get gap => grid.cellWidth;
  double get markRadius => grid.cellWidth / 2;
  double get cellGap => 0;
  double get swatch => grid.cellWidth;

  // A run of [glyph] across [cell], a cell each, set on its line.
  void _glyphs(Canvas canvas, Rect cell, String glyph, Color color) {
    final count = math.max(1, (cell.width / grid.cellWidth).round());
    final text = TextPainter(
      text: TextSpan(
        text: glyph * count,
        style: theme.textStyle.copyWith(color: color),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    text.paint(canvas, Offset(cell.left, cell.center.dy - text.height / 2));
    text.dispose();
  }

  // The value's shade, in four steps; zero a dim dot.
  static String _shade(int step) => const ['·', '░', '▒', '▓', '█'][step];

  int _step(double f, double? signed) =>
      ((signed?.abs() ?? f) * 4).ceil().clamp(0, 4);

  Color _ink(int series) => [
    theme.accent,
    TermAnsi.magenta.of(theme.palette),
    TermAnsi.yellow.of(theme.palette),
    TermAnsi.green.of(theme.palette),
    TermAnsi.blue.of(theme.palette),
    TermAnsi.red.of(theme.palette),
  ][series % 6];

  // A braille dot's place: two across and four down a cell.
  Offset _dot(Offset at) {
    final across = grid.cellWidth / 2, down = grid.lineHeight / 4;
    return Offset(
      ((at.dx / across).floor() + .5) * across,
      ((at.dy / down).floor() + .5) * down,
    );
  }

  double get _dotRadius => math.max(1.0, grid.cellWidth * 0.11);

  // The plot stands on the screen's cells.
  void paintPlot(Canvas canvas, Rect plot) {}

  // A dim dotted rule, in braille dots.
  void paintRule(Canvas canvas, Rect plot, double y) {
    final dot = Paint()..color = theme.rule;
    final at = _dot(Offset(plot.left, y)).dy;
    for (
      var x = plot.left + grid.cellWidth / 4;
      x < plot.right;
      x += grid.cellWidth / 2
    ) {
      canvas.drawCircle(Offset(x, at), _dotRadius * .8, dot);
    }
  }

  // The axes, as the look's line chart rules them: along the start and the foot.
  void paintBaseline(Canvas canvas, Rect plot) {
    final rule = Paint()
      ..color = theme.rule
      ..strokeWidth = termStrokeWidth(theme, grid);
    final start = direction == TextDirection.rtl ? plot.right : plot.left;
    canvas
      ..drawLine(
        Offset(plot.left, plot.bottom),
        Offset(plot.right, plot.bottom),
        rule,
      )
      ..drawLine(Offset(start, plot.top), Offset(start, plot.bottom), rule);
  }

  // A mark of a cell's weight per point, in the series' ink, on the braille
  // dots' places: [drawMark]. The picked one a block cell, as the cursor
  // stands on a cell.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    if (picked) {
      final cell = Rect.fromLTWH(
        (centre.dx / grid.cellWidth).floor() * grid.cellWidth,
        (centre.dy / grid.lineHeight).floor() * grid.lineHeight,
        grid.cellWidth,
        grid.lineHeight,
      );
      canvas.drawRect(cell, Paint()..color = _ink(series));
      return;
    }
    drawMark(canvas, _dot(centre), series);
  }

  // A half block, then a full braille cell, then an open half block, so a
  // series reads apart without its ink, and none as a rule's small dots.
  void drawMark(Canvas canvas, Offset at, int series) {
    final ink = Paint()..color = _ink(series);
    final across = grid.cellWidth, down = grid.lineHeight;
    final block = Rect.fromCenter(center: at, width: across, height: down / 2);
    switch (series % 3) {
      case 0:
        canvas.drawRect(block, ink);
      case 1:
        for (final x in const [-1, 1]) {
          for (final y in const [-3, -1, 1, 3]) {
            canvas.drawCircle(
              at + Offset(x * across / 4, y * down / 8),
              across * .18,
              ink,
            );
          }
        }
      case 2:
        final stroke = across * .2;
        canvas.drawRect(
          block.deflate(stroke / 2),
          ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke,
        );
    }
  }

  // A dim dotted line down to the picked place.
  void paintGuides(Canvas canvas, Rect plot, Offset at) {
    final dot = Paint()..color = theme.rule;
    final x = _dot(at).dx;
    for (
      var y = plot.top + grid.lineHeight / 8;
      y < plot.bottom;
      y += grid.lineHeight / 4
    ) {
      canvas.drawCircle(Offset(x, y), _dotRadius * .8, dot);
    }
  }

  // A shade glyph per cell of the screen, ░ ▒ ▓ █ by value in the text's
  // ink; below zero (on a scale that crosses it) in the danger ink; zero a
  // dim dot.
  void paintCell(Canvas canvas, Rect cell, double f, double? signed) {
    final step = _step(f, signed);
    _glyphs(
      canvas,
      cell,
      _shade(step),
      step == 0
          ? theme.dim
          : (signed != null && signed < 0 ? theme.danger : theme.foreground),
    );
  }

  // The picked cell, and the app's own, in the accent, as the look's bar
  // chart marks its picked bar.
  void paintCellMark(Canvas canvas, Rect cell, double f, double? signed) {
    final line = Rect.fromLTWH(
      cell.left,
      cell.center.dy - grid.lineHeight / 2,
      cell.width,
      grid.lineHeight,
    );
    canvas.drawRect(line, Paint()..color = theme.background);
    _glyphs(canvas, cell, _shade(_step(f, signed)), theme.accent);
  }

  // The reading on the screen's cells, its value in brackets: [12].
  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => ColoredBox(
    color: theme.background,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: grid.cellWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title.isNotEmpty) Text(title, style: theme.dimStyle),
          for (final (series, name, value) in rows)
            Text.rich(
              TextSpan(
                children: [
                  if (series != null)
                    TextSpan(
                      text: '${context.termGlyphs.filled} ',
                      style: theme.textStyle.copyWith(color: _ink(series)),
                    ),
                  if (name.isNotEmpty)
                    TextSpan(text: '$name ', style: theme.dimStyle),
                  TextSpan(text: '[', style: theme.dimStyle),
                  TextSpan(text: value, style: theme.boldStyle),
                  TextSpan(text: ']', style: theme.dimStyle),
                ],
              ),
            ),
        ],
      ),
    ),
  );

  // Keyboard focus: the scale's column in inverse video, as the look's line
  // chart shows it.
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) {
    this.focused = focused;
    final rtl = direction == TextDirection.rtl;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (focused)
          Positioned(
            left: rtl ? frame.right + gap : 0,
            right: rtl ? 0 : null,
            width: rtl ? null : math.max(0.0, frame.left - gap),
            top: frame.top,
            height: frame.height,
            child: ColoredBox(color: theme.accent),
          ),
        child,
      ],
    );
  }

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: Center(
      child: Text(
        words ?? RawWidgetsLocalizations.of(context).noResultsLabel,
        textAlign: TextAlign.center,
        style: theme.dimStyle,
      ),
    ),
  );

  // A screen's whole lines, as near [height] as they come.
  double lines(double height) =>
      grid.lines(math.max(2, (height / grid.lineHeight).round()));

  // The ruler and the dial.

  double get tickSpacing => grid.cellWidth;

  // How far the look's frame stands round the ruler's scale.
  double get frameOutset => 0;
  double get offOpacity => 0.5;
  bool get rulerFade => false;

  double tickLength({required bool major}) =>
      major ? grid.lineHeight : grid.lineHeight / 2;

  // A tick: a 1 px rule in the dim ink, a whole line tall where a number
  // stands.
  void paintTick(
    Canvas canvas,
    Size size, {
    required bool major,
    required double distance,
  }) => canvas.drawLine(
    Offset(size.width / 2, 0),
    Offset(size.width / 2, size.height),
    Paint()
      ..color = major ? theme.foreground : theme.dim
      ..strokeWidth = 1,
  );

  // The indicator: the block cursor over the middle, a cell wide; the
  // danger ink in error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) {
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(scale.center.dx, scale.top + grid.lineHeight / 2),
        width: grid.cellWidth,
        height: grid.lineHeight,
      ),
      Paint()..color = error ? theme.danger : theme.accent,
    );
    // While the focus shows, a 1 px frame in the accent round the scale, as
    // round a focused pane.
    if (focused) {
      canvas.drawRect(
        scale.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = theme.accent,
      );
    }
  }

  TextStyle rulerReading({required bool error}) =>
      theme.boldStyle.copyWith(color: error ? theme.danger : theme.accent);
}

/// Lays a heatmap on whole cells of the screen: [columns] of one to four
/// cells each after the [gutter], [rows] lines, and the [foot] under them.
class _TermCellBox extends StatelessWidget {
  const _TermCellBox({
    required this.columns,
    required this.rows,
    required this.gutter,
    required this.foot,
    required this.child,
  });

  final int columns;
  final int rows;
  final double gutter;
  final double foot;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    return LayoutBuilder(
      builder: (context, box) {
        final room =
            (box.hasBoundedWidth ? box.maxWidth : grid.cols(48)) - gutter;
        final across = (grid.colsIn(room) ~/ math.max(1, columns)).clamp(1, 4);
        return Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: gutter + grid.cols(across * columns),
            height: grid.lines(rows) + foot,
            child: child,
          ),
        );
      },
    );
  }
}
