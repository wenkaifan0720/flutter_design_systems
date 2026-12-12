/// Neumorphism's heatmap and scatter chart: pressed into the surface, raised out of it.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'frames.dart';
import 'helpers/geometry.dart';
import 'helpers/part_layout.dart' show neumorphicOwnSize;
import 'helpers/moulded.dart';
import 'helpers/relief.dart';
import 'theme.dart';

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

/// A grid of values pressed into the surface: each cell a dimple, a raised
/// chip in it as large as its value in four steps, values below zero (on a
/// scale that crosses it) in the danger ink, zero the dimple alone; the
/// picked cell, and the app's own ([highlight]), lifted out of the grid as a
/// focused surface lifts, its value on a raised readout. The grid lies in the look's well, and keyboard
/// focus lifts it, as it lifts every surface of the look.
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
/// NeumorphicHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
class NeumorphicHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const NeumorphicHeatmap({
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
    final ink = _NeumorphicDataInk.of(context);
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
        _widest(rowLabels, ink.label, scaler, direction) + ink.labelGap;
    final line = _lineOf(ink.label, scaler);
    final grid = RawHeatmap(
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
      padding: EdgeInsetsDirectional.only(
        start: rowGutter,
        top: ink.wellOutset,
        end: ink.wellOutset,
        bottom: line + ink.labelGap,
      ),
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
                neumorphicOwnSize(
                  width: map.size.width,
                  height: map.size.height,
                  child: CustomPaint(
                    painter: _NeumorphicHeatmapPainter(
                      map,
                      ink,
                      scaler,
                      rowLabels: rowLabels,
                      columnLabels: columnLabels,
                      highlight: highlight,
                    ),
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
                  neumorphicOwnSize(
                    width: 5 * ink.swatch + 4 * ink.cellGap,
                    height: ink.swatch,
                    child: CustomPaint(
                      painter: _NeumorphicRampPainter(
                        ink,
                        signed: least < 0 && most > 0,
                        rtl: direction == TextDirection.rtl,
                      ),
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
      ..add(IterableProperty<List<double?>>('values', values))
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

class _NeumorphicHeatmapPainter extends CustomPainter {
  _NeumorphicHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
  });

  final RawHeatmapDetails map;
  final _NeumorphicDataInk ink;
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
      ink.paintCellMark(canvas, _inset(map.cellRect(mark)));
    }
    final rtl = map.textDirection == TextDirection.rtl;
    final cellHeight = map.grid.height / map.rows;
    // Row names at each row's start, as many as their lines leave room for.
    final rowStride = cellHeight <= 0
        ? map.rows
        : math.max(1, (_lineOf(ink.label, scaler) / cellHeight).ceil());
    for (var r = 0; r < map.rows && r < rowLabels.length; r += rowStride) {
      final text = _text(rowLabels[r], ink.label, scaler, map.textDirection);
      final y = map.grid.top + cellHeight * (r + 0.5) - text.height / 2;
      final x = rtl
          ? map.grid.right + ink.labelGap
          : map.grid.left - ink.labelGap - text.width;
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
      top: map.grid.bottom + ink.labelGap,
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
  bool shouldRepaint(_NeumorphicHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// The scale's key: five cells from the least value to the greatest.
class _NeumorphicRampPainter extends CustomPainter {
  _NeumorphicRampPainter(this.ink, {required this.signed, required this.rtl});

  final _NeumorphicDataInk ink;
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
  bool shouldRepaint(_NeumorphicRampPainter old) =>
      old.ink != ink || old.signed != signed || old.rtl != rtl;
}

/// Points against two scales in the look's well: a raised knob per point in
/// its series' ink (round, a rounded square, round with a dimple), on the
/// well's crease hairlines; the picked one stands higher, its values on a
/// raised readout. Keyboard focus lifts the plot, as it lifts every surface of
/// the look.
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
/// NeumorphicScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
class NeumorphicScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const NeumorphicScatterChart({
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
    final ink = _NeumorphicDataInk.of(context);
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
      height: height,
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
        padding: EdgeInsetsDirectional.fromSTEB(
          0,
          math.max(line / 2 + ink.markRadius * 2, ink.wellOutset),
          math.max(line / 2, ink.wellOutset),
          line + ink.labelGap,
        ),
        yLabelGutter: (ticks) =>
            RawScaleTick.widestLabel(
              ticks,
              style: ink.figure,
              textScaler: scaler,
              textDirection: direction,
            ) +
            ink.labelGap,
        builder: (context, chart) {
          final active = chart.active;
          final at = chart.activePosition;
          return ink.focusFrame(
            context,
            focused: chart.states.contains(WidgetState.focused),
            frame: chart.plotArea,
            mark: at == null ? null : Rect.fromCircle(center: at, radius: 0),
            child: MouseRegion(
              cursor: SystemMouseCursors.precise,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  neumorphicOwnSize(
                    width: chart.size.width,
                    height: chart.size.height,
                    child: CustomPaint(
                      painter: _NeumorphicScatterPainter(
                        chart,
                        ink,
                        scaler,
                        many: many,
                      ),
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
                            neumorphicOwnSize(
                              width: ink.markRadius * 2 + 4,
                              height: ink.markRadius * 2 + 4,
                              child: CustomPaint(
                                painter: _NeumorphicKeyPainter(ink, s),
                              ),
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

class _NeumorphicScatterPainter extends CustomPainter {
  _NeumorphicScatterPainter(
    this.chart,
    this.ink,
    this.scaler, {
    required this.many,
  });

  final RawChartDetails chart;
  final _NeumorphicDataInk ink;
  final TextScaler scaler;
  final bool many;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = chart.plotArea;
    final rtl = chart.textDirection == TextDirection.rtl;
    ink.paintPlot(canvas, plot);
    final yStride = _tickStride(chart.yTicks, _lineOf(ink.figure, scaler));
    for (final (i, tick) in chart.yTicks.indexed) {
      ink.paintRule(canvas, plot, tick.position);
      if (i % yStride != 0) continue;
      final text = _text(tick.label, ink.figure, scaler, chart.textDirection);
      final x = rtl
          ? plot.right + ink.labelGap
          : plot.left - ink.labelGap - text.width;
      text.paint(canvas, Offset(x, tick.position - text.height / 2));
      text.dispose();
    }
    _paintFoot(
      canvas,
      [for (final tick in chart.xTicks) (tick.label, tick.position)],
      top: plot.bottom + ink.labelGap,
      from: 0,
      to: size.width,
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
  bool shouldRepaint(_NeumorphicScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// A series' mark in the key.
class _NeumorphicKeyPainter extends CustomPainter {
  _NeumorphicKeyPainter(this.ink, this.series);

  final _NeumorphicDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintMark(canvas, size.center(Offset.zero), series, picked: false);

  @override
  bool shouldRepaint(_NeumorphicKeyPainter old) =>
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

class _NeumorphicDataInk {
  _NeumorphicDataInk._(this.theme, this.flat)
    : elevation = neumorphicElevation(
        theme,
        neumorphicStyleOf(const [], const {}),
      );

  factory _NeumorphicDataInk.of(BuildContext context) => _NeumorphicDataInk._(
    NeumorphicTheme.of(context),
    NeumorphicFlatScope.of(context),
  );

  final NeumorphicThemeData theme;

  /// The look turned flat: no relief, an outline in its place.
  final bool flat;

  final NeumorphicReliefDepth elevation;

  NeumorphicColors get c => theme.colors;

  TextStyle get figure => theme.textTheme.micro.tabular;
  TextStyle get label => theme.textTheme.micro;
  TextStyle get caption => theme.textTheme.caption;

  // The well's padding round the plot.
  static const double _margin = 14;

  // How far the well stands out round the plot: the chart keeps that room, so
  // the well ends at the chart's own edge.
  double get wellOutset => _margin;

  double get gap => 8;

  // The scales' labels stand clear of the well round the plot.
  double get labelGap => _margin + gap;
  double get markRadius => 7;
  double get cellGap => 4;
  double get swatch => 14;

  // A series' ink, from the pigment towards the words, each at least 3:1 on
  // the wall and in the well, day and night.
  Color _ink(int series) {
    final base = switch (series % 3) {
      0 => c.pigment,
      1 => Color.lerp(c.pigment, c.text, .5)!,
      _ => c.textSecondary,
    };
    var ink = base;
    for (var step = 1; step <= 10 && !_clear(ink); step++) {
      ink = Color.lerp(base, c.text, step / 10)!;
    }
    return ink;
  }

  bool _clear(Color ink) =>
      [c.background, c.wellStart, c.wellEnd].every((ground) {
        final a = ink.computeLuminance(), b = ground.computeLuminance();
        return (math.max(a, b) + .05) / (math.min(a, b) + .05) >= 3;
      });

  // A knob raised out of the surface in [ink]; picked, it stands higher.
  void _knob(Canvas canvas, Path shape, Color ink, {required bool picked}) {
    final box = shape.getBounds();
    neumorphicPaintRaised(
      canvas,
      shape,
      c,
      light: picked
          ? (const Offset(-2.5, -2.5), 5)
          : (const Offset(-1.5, -1.5), 3),
      dark: picked ? (const Offset(3, 3), 6) : (const Offset(2, 2), 4),
      surface: neumorphicLinearGradient(box, 145, [
        Color.lerp(ink, c.highlight, .18)!,
        ink,
      ]),
      base: ink,
      flat: flat,
      elevation: elevation,
    );
    if (flat) canvas.drawPath(shape, neumorphicStrokePaint(c.edge, 1));
  }

  // The plot is the chart's well (drawn by [focusFrame]).
  void paintPlot(Canvas canvas, Rect plot) {}

  // The crease hairline across the well.
  void paintRule(Canvas canvas, Rect plot, double y) => canvas.drawLine(
    Offset(plot.left, y),
    Offset(plot.right, y),
    neumorphicStrokePaint(c.crease, 1),
  );

  // No hard baseline: the marks stand in the well.
  void paintBaseline(Canvas canvas, Rect plot) {}

  // A raised knob per point in the series' ink: round, then a rounded
  // square, then round with a dimple, so a series reads apart without its
  // colour. The picked one stands higher.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    final r = picked ? 7.0 : 5.5;
    final box = Rect.fromCircle(center: centre, radius: r);
    final shape = switch (series % 3) {
      1 =>
        Path()..addRRect(
          RRect.fromRectAndRadius(box.deflate(.5), Radius.circular(r * .4)),
        ),
      _ => Path()..addOval(box),
    };
    _knob(canvas, shape, _ink(series), picked: picked);
    if (series % 3 == 2) {
      canvas.drawCircle(centre, r * .35, neumorphicFillPaint(c.background));
    }
  }

  void paintGuides(Canvas canvas, Rect plot, Offset at) => canvas.drawLine(
    Offset(at.dx, plot.top),
    Offset(at.dx, plot.bottom),
    neumorphicStrokePaint(c.textTertiary, 1),
  );

  double _corner(Rect cell) =>
      math.min(theme.shapes.chip, cell.shortestSide / 4);

  // A dimple pressed into the surface per cell, a raised chip in it scaled to
  // the value in four steps (below zero, on a scale that crosses it, in the
  // danger ink); zero the dimple alone.
  void paintCell(Canvas canvas, Rect cell, double f, double? signed) {
    final dimple = Path()
      ..addRRect(RRect.fromRectAndRadius(cell, Radius.circular(_corner(cell))));
    neumorphicPaintPressed(
      canvas,
      dimple,
      c,
      light: (const Offset(-1, -1), 2),
      dark: (const Offset(1, 1), 2),
      flat: flat,
      elevation: elevation,
    );
    if (flat) canvas.drawPath(dimple, neumorphicStrokePaint(c.quiet, 1));
    final step = ((signed?.abs() ?? f) * 4).ceil() / 4;
    if (step == 0) return;
    final chip = Rect.fromCenter(
      center: cell.center,
      width: cell.width * (.3 + .55 * step),
      height: cell.height * (.3 + .55 * step),
    );
    _knob(
      canvas,
      Path()..addRRect(
        RRect.fromRectAndRadius(chip, Radius.circular(_corner(chip))),
      ),
      signed != null && signed < 0 ? c.danger : _ink(0),
      picked: false,
    );
  }

  // The picked cell lifts out of the grid as a focused surface lifts, with
  // no line round it.
  void paintCellMark(Canvas canvas, Rect cell) => neumorphicPaintFocusLift(
    canvas,
    Path()
      ..addRRect(RRect.fromRectAndRadius(cell, Radius.circular(_corner(cell)))),
    c,
    elevation: elevation,
  );

  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => NeumorphicSurface(
    cast: NeumorphicSurfaceLevel.part,
    themeStyle: theme.tooltipStyle,
    radius: theme.shapes.chip,
    outlined: true,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title.isNotEmpty) Text(title, style: figure),
        for (final (series, name, value) in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (series != null) ...[
                neumorphicOwnSize(
                  width: swatch,
                  height: swatch,
                  child: CustomPaint(
                    painter: _NeumorphicKeyPainter(this, series),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  name.isEmpty ? value : '$name  $value',
                  style: theme.textTheme.caption.tabular.copyWith(
                    color: c.text,
                  ),
                ),
              ),
            ],
          ),
      ],
    ),
  );

  // The chart lies in the look's well; keyboard focus lifts the plot, as it
  // lifts every surface of the look.
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fromRect(
        rect: frame.inflate(_margin),
        child: NeumorphicWell(
          padding: const EdgeInsets.all(_margin),
          child: NeumorphicTapSurface(
            states: {if (focused) WidgetState.focused},
            padToTarget: false,
            pressRelief: false,
            child: const SizedBox.expand(),
          ),
        ),
      ),
      child,
    ],
  );

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: NeumorphicWell(
      child: Center(
        child: Text(
          words ?? RawWidgetsLocalizations.of(context).noResultsLabel,
          textAlign: TextAlign.center,
          style: caption,
        ),
      ),
    ),
  );

  // The ruler and the dial.

  double get tickSpacing => 10;

  // How far the look's frame stands round the ruler's scale.
  double get frameOutset => _margin;
  double get offOpacity => 0.45;
  bool get rulerFade => true;

  double tickLength({required bool major}) => major ? 16 : 8;

  // A tick: a crease in the well, the numbered ones in the quiet text ink.
  void paintTick(
    Canvas canvas,
    Size size, {
    required bool major,
    required double distance,
  }) => canvas.drawLine(
    Offset(size.width / 2, 0),
    Offset(size.width / 2, size.height),
    neumorphicStrokePaint(major ? c.textTertiary : c.crease, major ? 1.5 : 1),
  );

  // The indicator: a raised pill in the pigment standing in the well; the
  // danger ink in error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) => _knob(
    canvas,
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(scale.center.dx, scale.top + 13),
          width: 8,
          height: 26,
        ),
        const Radius.circular(4),
      ),
    ),
    error ? c.danger : c.pigment,
    picked: true,
  );

  TextStyle rulerReading({required bool error}) =>
      theme.textTheme.title.tabular.copyWith(color: error ? c.danger : c.text);
}
