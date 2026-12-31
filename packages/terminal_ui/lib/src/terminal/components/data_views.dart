/// A gauge, a heatmap and a scatter chart.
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
import '../primitives/series_color.dart';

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

/// A value on a scale, such as a speed, as a bar.
///
/// With [low], [high] and [optimum] its colour says whether the value is good.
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
  /// A gauge for [value].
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

  /// The value.
  final double value;

  /// The start of the scale.
  final double min;

  /// The end of the scale.
  final double max;

  /// Below it a value is low; null for no such limit.
  final double? low;

  /// Above it a value is high; null for no such limit.
  final double? high;

  /// The best value, which says whether low, middle or high is good; null takes
  /// the middle of the scale.
  final double? optimum;

  /// What is measured, before the value.
  final String? label;

  /// How the value and the ends of the scale are written, with their unit; null
  /// writes a percentage.
  final RawChartValueFormat? valueFormat;

  /// The length of the bar in cells, if there is room.
  final int cols;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// The value for a screen reader; null reads it as it is written.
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

/// A grid of cells that are darker the greater their value is, such as for the
/// days of a year.
///
/// A mouse, a finger or the arrow keys pick a cell and show its value.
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
  /// A heatmap of [values].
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

  /// The values, with a list for each row; null leaves a cell empty.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns; those that don't fit are left out.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The value of the lightest cell; null takes the least one.
  final double? min;

  /// The value of the darkest cell; null takes the greatest one.
  final double? max;

  /// How a value is written, with its unit.
  final RawChartValueFormat? valueFormat;

  /// Writes a value, in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// A cell that is marked, such as today's.
  final RawHeatmapCell? highlight;

  /// Whether there is a legend below it.
  final bool legend;

  /// What a screen reader says about the values; null makes a sentence of them.
  final String? semanticSummary;

  /// Shown when there are no values.
  final String? emptyLabel;

  /// Called with the cell that is picked, or with null when none is.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Called when a screen reader asks for the values as a table; show them in
  /// one yourself.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether a finger picks a cell by a tap, by dragging or not at all. Change
  /// it where the grid is inside something that can be pressed or dragged.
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

/// Paints the legend.
class _TermRampPainter extends CustomPainter {
  _TermRampPainter(this.ink, {required this.signed, required this.rtl});

  final _TermDataInk ink;
  final bool signed;

  /// Whether the least value is at the right.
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

/// Points on two scales, such as price and size.
///
/// A mouse, a finger or the arrow keys pick a point and show its values.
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
  /// A chart of [series].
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

  /// The points, in groups with a name.
  final List<RawChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height with the labels, without the legend.
  final double height;

  /// Writes a value of the horizontal scale.
  final RawChartFormat? formatX;

  /// Writes a value of the vertical scale, in place of [valueFormat].
  final RawChartFormat? formatY;

  /// How a value of the vertical scale is written, with its unit.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader says about the values; null makes a sentence of them.
  final String? semanticSummary;

  /// Shown when there are no points.
  final String? emptyLabel;

  /// Called with the point that is picked, or with null when none is.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Called when a screen reader asks for the values as a table; show them in
  /// one yourself.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether a finger picks a point by a tap, by dragging or not at all. Change
  /// it where the chart is inside something that can be pressed or dragged.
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

/// Paints a mark of the legend.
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

/// Shows the value of what is picked.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.anchor,
    required this.lift,
    this.extent = 0,
    required this.child,
  });

  final Offset anchor;
  final double lift;

  /// How far what is picked reaches down.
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

/// How many marks of the scale go without a label between two labels.
int _tickStride(List<RawScaleTick> ticks, double line) {
  if (ticks.length < 2) return 1;
  final pitch = (ticks[1].position - ticks[0].position).abs();
  return pitch <= 0 ? ticks.length : math.max(1, (line / pitch).ceil());
}

/// Paints the labels below a chart, only every second or third where they don't
/// fit.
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
  final stride = RawScaleTick.labelStep([
    for (final (i, left) in lefts.indexed) (left, left + texts[i].width),
  ], gap: gap);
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

  /// Whether the chart has the keyboard's focus.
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

  Color _ink(int series) => termSeriesColor(theme, series);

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

/// Lays a heatmap out on whole cells.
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
