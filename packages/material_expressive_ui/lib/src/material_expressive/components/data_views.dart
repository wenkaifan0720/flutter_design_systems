/// Material Expressive's gauge, heatmap and scatter chart.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../internal/tokens/shape_tokens.g.dart';
import '../parts/focus_ring.dart';
import '../color.dart';
import '../spacing.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../theme.dart';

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

/// A reading on an arc, as Material 3 draws a circular indicator: a thick
/// round-capped arc, the track in the highest container and the reading in
/// the primary along it from the scale's start (the tertiary, or the error,
/// in the zone [low], [high] and [optimum] call worse), a 4 dp gap between
/// them; the figure in the middle.
///
/// The gauge is ui_core's [RawGauge]: a screen reader hears one node, its
/// [semanticLabel] (else [label]) and the reading as [valueFormat] writes it
/// ("72 km/h"), else a whole percentage of the scale. [low], [high] and
/// [optimum] split the scale into zones as an HTML meter's do, and the
/// reading takes its zone's colour. The arc runs from the reading start, the
/// other way round right to left.
///
/// ```dart
/// ExpressiveGauge(
///   value: 72,
///   max: 120,
///   high: 100,
///   label: 'Speed',
///   valueFormat: const RawChartValueFormat(suffix: ' km/h'),
/// )
/// ```
class ExpressiveGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
  const ExpressiveGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.valueFormat,
    this.tickCount = 5,
    this.size = 160,
    this.semanticLabel,
    this.semanticValue,
  }) : assert(min <= max, 'min passes max');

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

  /// What it measures, under the reading; also its screen reader name when
  /// [semanticLabel] is null.
  final String? label;

  /// How the reading and the scale's ends are written, with their unit;
  /// null, a whole percentage of the scale.
  final RawChartValueFormat? valueFormat;

  /// About how many ticks the scale has.
  final int tickCount;

  /// The gauge's width and height.
  final double size;

  /// What a screen reader calls it; null, [label].
  final String? semanticLabel;

  /// What a screen reader hears as the reading; null, the reading as
  /// [valueFormat] writes it.
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final ink = _ExpressiveDataInk.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final format = valueFormat;
    // The scale's ends as the reading is written: in its unit, else as a
    // share of the scale.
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
      tickCount: tickCount,
      valueFormat: valueFormat,
      semanticLabel: semanticLabel ?? label,
      semanticValue: semanticValue,
      builder: (context, gauge) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _ExpressiveGaugePainter(gauge, ink, scaler, ends),
            child: Padding(
              padding: ink.gaugeInner(size),
              child: _ExpressiveArcWords(
                reading: format == null
                    ? words.formatPercent(gauge.fraction)
                    : gauge.valueLabel,
                readingStyle: ink.readingOf(gauge),
                label: label,
                labelStyle: ink.caption,
              ),
            ),
          ),
        ),
      ),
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
      ..add(IntProperty('tickCount', tickCount, defaultValue: 5))
      ..add(DoubleProperty('size', size, defaultValue: 160.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null));
  }
}

// The reading in the middle of an arc over what it measures. The reading
// shrinks to stay inside the arc, the label never under its own size: a long
// one wraps onto a second line where there is room for it and ends in an
// ellipsis.
class _ExpressiveArcWords extends StatelessWidget {
  const _ExpressiveArcWords({
    required this.reading,
    required this.readingStyle,
    required this.label,
    required this.labelStyle,
  });

  // The value, written.
  final String reading;

  // The reading's style.
  final TextStyle readingStyle;

  // What it measures; null, the reading alone.
  final String? label;

  // The label's style.
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(reading, maxLines: 1, style: readingStyle),
    );
    final label = this.label;
    if (label == null) return Center(child: number);
    final ambient = DefaultTextStyle.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    Size sizeOf(
      String text,
      TextStyle style,
      TextScaler scaler, {
      int lines = 1,
      double width = double.infinity,
    }) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: ambient.style.merge(style)),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: lines,
        textHeightBehavior:
            DefaultTextHeightBehavior.maybeOf(context) ??
            ambient.textHeightBehavior,
      )..layout(maxWidth: width);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    return LayoutBuilder(
      builder: (context, box) {
        final room = box.biggest;
        // The label grows with the reader's text while its longest word fits
        // and a line of it leaves the reading half the room.
        final line = sizeOf(label, labelStyle, TextScaler.noScaling).height;
        final word = label
            .split(' ')
            .map((w) => sizeOf(w, labelStyle, TextScaler.noScaling).width)
            .reduce(math.max);
        final grown = scaler.clamp(
          maxScaleFactor: math.max(
            1,
            math.min(room.height / 2 / line, room.width / word),
          ),
        );
        final one = sizeOf(label, labelStyle, grown);
        final two = sizeOf(
          label,
          labelStyle,
          grown,
          lines: 2,
          width: room.width,
        ).height;
        final figure = sizeOf(reading, readingStyle, scaler);
        final tall = figure.height * math.min(1, room.width / figure.width);
        final wraps =
            one.width > room.width &&
            word <= room.width &&
            room.height - two >= math.min(tall, room.height * 0.4);
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    0,
                    room.height - (wraps ? two : one.height),
                  ),
                ),
                child: number,
              ),
              Text(
                label,
                maxLines: wraps ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textScaler: grown,
                style: labelStyle,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ExpressiveGaugePainter extends CustomPainter {
  _ExpressiveGaugePainter(this.gauge, this.ink, this.scaler, this.ends);

  final RawGaugeDetails gauge;
  final _ExpressiveDataInk ink;
  final TextScaler scaler;

  /// The scale's least and greatest values, written.
  final (String, String) ends;

  @override
  void paint(Canvas canvas, Size size) {
    ink.paintGauge(canvas, size, gauge);
    // The scale's ends, written under the arc's ends.
    final centre = size.center(Offset.zero);
    final radius = ink.gaugeRadius(size);
    // Both at one size: large text that would run the two into each other is
    // drawn as large as fits, each in its half of the box.
    final texts = [
      for (final written in [ends.$1, ends.$2])
        TextPainter(
          text: TextSpan(text: written, style: ink.figure),
          textDirection: TextDirection.ltr,
          textScaler: scaler,
          maxLines: 1,
        )..layout(),
    ];
    final half = (size.width - ink.gap) / 2;
    final widest = math.max(texts[0].width, texts[1].width);
    if (widest > half) {
      final own = ink.figure.fontSize ?? 14;
      final fit = TextScaler.linear(scaler.scale(own) / own * half / widest);
      for (final text in texts) {
        text
          ..textScaler = fit
          ..layout();
      }
    }
    for (final (value, text) in [
      (gauge.min, texts[0]),
      (gauge.max, texts[1]),
    ]) {
      final end =
          centre + RawGaugeDetails.offsetOf(gauge.angleOf(value), radius);
      final at = Offset(
        clampDouble(
          end.dx - text.width / 2,
          0,
          math.max(0.0, size.width - text.width),
        ),
        math.min(end.dy + ink.gap, size.height - text.height),
      );
      text
        ..paint(canvas, at)
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_ExpressiveGaugePainter old) =>
      old.gauge != gauge ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.ends != ends;
}

/// A grid of values as rounded squares, as Material Expressive draws a chart:
/// each cell in a tonal ramp of the primary, four steps from the highest
/// container, values below zero (on a scale that crosses it) in the
/// tertiary's; the picked cell, and the app's own ([highlight]), outlined in
/// the on-surface, its value in a rich tooltip. Keyboard focus rings the
/// picked cell in Material's focus indicator.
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
/// ExpressiveHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
class ExpressiveHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const ExpressiveHeatmap({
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
    final ink = _ExpressiveDataInk.of(context);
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
        bottom: line + ink.gap,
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
                CustomPaint(
                  size: map.size,
                  painter: _ExpressiveHeatmapPainter(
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
                    painter: _ExpressiveRampPainter(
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

class _ExpressiveHeatmapPainter extends CustomPainter {
  _ExpressiveHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
  });

  final RawHeatmapDetails map;
  final _ExpressiveDataInk ink;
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
      top: map.grid.bottom + ink.gap,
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
  bool shouldRepaint(_ExpressiveHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// The scale's key: five cells from the least value to the greatest.
class _ExpressiveRampPainter extends CustomPainter {
  _ExpressiveRampPainter(this.ink, {required this.signed, required this.rtl});

  final _ExpressiveDataInk ink;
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
  bool shouldRepaint(_ExpressiveRampPainter old) =>
      old.ink != ink || old.signed != signed || old.rtl != rtl;
}

/// Points against two scales, as Material Expressive draws a chart: a filled
/// circle per point (the next series a square, a triangle) in its series'
/// colour at the least strength that stands 3:1 on the surface; the picked
/// one in full colour and larger, with a guide down to the base and its
/// values in a rich tooltip. Keyboard focus rings the picked point in
/// Material's focus indicator.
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
/// ExpressiveScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
class ExpressiveScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const ExpressiveScatterChart({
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
    final ink = _ExpressiveDataInk.of(context);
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
          line / 2 + ink.markRadius * 2,
          line / 2,
          line + ink.gap,
        ),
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
            frame: chart.plotArea,
            mark: at == null ? null : Rect.fromCircle(center: at, radius: 0),
            child: MouseRegion(
              cursor: SystemMouseCursors.precise,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(
                    size: chart.size,
                    painter: _ExpressiveScatterPainter(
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
                              size: Size.square(ink.markRadius * 2 + 4),
                              painter: _ExpressiveKeyPainter(ink, s),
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

class _ExpressiveScatterPainter extends CustomPainter {
  _ExpressiveScatterPainter(
    this.chart,
    this.ink,
    this.scaler, {
    required this.many,
  });

  final RawChartDetails chart;
  final _ExpressiveDataInk ink;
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
      final x = rtl ? plot.right + ink.gap : plot.left - ink.gap - text.width;
      text.paint(canvas, Offset(x, tick.position - text.height / 2));
      text.dispose();
    }
    _paintFoot(
      canvas,
      [for (final tick in chart.xTicks) (tick.label, tick.position)],
      top: plot.bottom + ink.gap,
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
  bool shouldRepaint(_ExpressiveScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// A series' mark in the key.
class _ExpressiveKeyPainter extends CustomPainter {
  _ExpressiveKeyPainter(this.ink, this.series);

  final _ExpressiveDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintMark(canvas, size.center(Offset.zero), series, picked: false);

  @override
  bool shouldRepaint(_ExpressiveKeyPainter old) =>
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

/// The mark of series [shape]: a disc, a square, a triangle, a diamond, in
/// turn, each about as heavy as a disc of [radius] round [centre].
Path _markPath(int shape, Offset centre, double radius) {
  switch (shape % 4) {
    case 0:
      return Path()..addOval(Rect.fromCircle(center: centre, radius: radius));
    case 1:
      return Path()
        ..addRect(Rect.fromCircle(center: centre, radius: radius * 0.89));
    case 2:
      final r = radius * 1.3;
      return Path()
        ..moveTo(centre.dx, centre.dy - r)
        ..lineTo(centre.dx + r * 0.866, centre.dy + r / 2)
        ..lineTo(centre.dx - r * 0.866, centre.dy + r / 2)
        ..close();
    default:
      final r = radius * 1.25;
      return Path()
        ..moveTo(centre.dx, centre.dy - r)
        ..lineTo(centre.dx + r, centre.dy)
        ..lineTo(centre.dx, centre.dy + r)
        ..lineTo(centre.dx - r, centre.dy)
        ..close();
  }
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

class _ExpressiveDataInk {
  _ExpressiveDataInk._(this.theme);

  factory _ExpressiveDataInk.of(BuildContext context) =>
      _ExpressiveDataInk._(context.expressiveTheme);

  final ExpressiveThemeData theme;

  ExpressiveColorScheme get c => theme.colors;

  TextStyle get figure => theme.type.labelSmall.copyWith(
    color: c.onSurfaceVariant,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  TextStyle get label =>
      theme.type.labelMedium.copyWith(color: c.onSurfaceVariant);
  TextStyle get caption =>
      theme.type.bodyMedium.copyWith(color: c.onSurfaceVariant);

  double get gap => ExpressiveSpacing.s8;
  double get markRadius => 5;
  double get cellGap => ExpressiveSpacing.s4;
  double get swatch => 12;

  Color _series(int series) => switch (series % 3) {
    0 => theme.chartColors.series ?? c.primary,
    1 => theme.chartColors.secondSeries ?? c.tertiary,
    _ => c.secondary,
  };

  // A mark at rest: its colour over the surface at the least strength from
  // 60% that still stands 3:1 against it.
  Color _rest(Color colour) {
    for (var a = .6; a < 1; a += .05) {
      final mixed = Color.alphaBlend(colour.withValues(alpha: a), c.surface);
      if (_contrast(mixed, c.surface) >= 3) return mixed;
    }
    return colour;
  }

  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
  }

  Color _zone(RawMeterZone zone) => switch (zone) {
    RawMeterZone.optimum => c.primary,
    RawMeterZone.suboptimal => c.tertiary,
    RawMeterZone.critical => c.error,
  };

  TextStyle readingOf(RawGaugeDetails gauge) =>
      theme.type.headlineSmallEmphasized.copyWith(
        color: gauge.zone == RawMeterZone.critical ? c.error : c.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  void paintPlot(Canvas canvas, Rect plot) {}

  void paintRule(Canvas canvas, Rect plot, double y) => canvas.drawLine(
    Offset(plot.left, y),
    Offset(plot.right, y),
    Paint()
      ..color = c.outlineVariant
      ..strokeWidth = 1,
  );

  void paintBaseline(Canvas canvas, Rect plot) => canvas.drawLine(
    Offset(plot.left, plot.bottom),
    Offset(plot.right, plot.bottom),
    Paint()
      ..color = c.outline
      ..strokeWidth = 1,
  );

  // A filled circle in its series' colour (the next series a square, a
  // triangle), at rest at the strength that stands 3:1; the one read out in
  // full colour and larger, ringed in the surface so it stands off the
  // others.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    final colour = _series(series);
    final shape = const [0, 1, 2][series % 3];
    if (picked) {
      canvas.drawPath(_markPath(shape, centre, 9), Paint()..color = c.surface);
      canvas.drawPath(_markPath(shape, centre, 7), Paint()..color = colour);
    } else {
      canvas.drawPath(
        _markPath(shape, centre, markRadius),
        Paint()..color = _rest(colour),
      );
    }
  }

  void paintGuides(Canvas canvas, Rect plot, Offset at) => canvas.drawLine(
    Offset(at.dx, plot.top),
    Offset(at.dx, plot.bottom),
    Paint()
      ..color = c.outline
      ..strokeWidth = 1,
  );

  double _corner(Rect cell) =>
      math.min(ExpressiveShapeTokens.cornerValueSmall, cell.shortestSide / 4);

  // A rounded square per cell in a tonal ramp of the primary, four steps from
  // the highest container; below zero (a diverging scale) of the tertiary.
  void paintCell(Canvas canvas, Rect cell, double f, double? signed) {
    final step = ((signed?.abs() ?? f) * 4).round() / 4;
    final tone = signed != null && signed < 0 ? c.tertiary : c.primary;
    canvas.drawRRect(
      RRect.fromRectAndRadius(cell, Radius.circular(_corner(cell))),
      Paint()..color = Color.lerp(c.surfaceContainerHighest, tone, step)!,
    );
  }

  // The picked cell, and the app's own: an outline round it in the surface
  // then the on-surface, standing off the ramp.
  void paintCellMark(Canvas canvas, Rect cell) {
    final r = _corner(cell);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          cell.deflate(1),
          Radius.circular(math.max(0, r - 1)),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = c.surface,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(cell.inflate(1), Radius.circular(r + 1)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = c.onSurface,
      );
  }

  // Material's rich tooltip: the container on the medium corner, raised.
  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => DecoratedBox(
    decoration: BoxDecoration(
      color: c.surfaceContainer,
      borderRadius: BorderRadius.circular(
        ExpressiveShapeTokens.cornerValueMedium,
      ),
      boxShadow: [
        BoxShadow(
          color: c.shadow.withValues(alpha: .3),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: c.shadow.withValues(alpha: .15),
          blurRadius: 6,
          spreadRadius: 2,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ExpressiveSpacing.s12,
        vertical: ExpressiveSpacing.s8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            Text(
              title,
              style: theme.type.titleSmall.copyWith(color: c.onSurfaceVariant),
            ),
          for (final (series, name, value) in rows)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (series != null) ...[
                  CustomPaint(
                    size: const Size.square(12),
                    painter: _ExpressiveKeyPainter(this, series),
                  ),
                  const SizedBox(width: ExpressiveSpacing.s6),
                ],
                Flexible(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: ExpressiveSpacing.s8,
                    children: [
                      if (name.isNotEmpty)
                        Text(
                          name,
                          style: theme.type.bodyMedium.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      Text(
                        value,
                        style: theme.type.bodyMediumEmphasized.copyWith(
                          color: c.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );

  // Material's focus indicator, keyboard only: the secondary ring, 3 dp at
  // 2 dp off the picked mark (a cell's corner, a point's circle).
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) {
    if (!focused || mark == null) return child;
    final cell = !mark.isEmpty;
    final at = cell
        ? mark.deflate(cellGap / 2)
        : Rect.fromCircle(center: mark.center, radius: 9);
    return CustomPaint(
      painter: _ExpressiveRing(
        at,
        cell
            ? RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_corner(at)),
              )
            : const CircleBorder(),
        c.secondary,
        Directionality.of(context),
      ),
      child: child,
    );
  }

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: Center(
      child: Text(
        words ?? RawWidgetsLocalizations.of(context).noResultsLabel,
        textAlign: TextAlign.center,
        style: theme.type.bodyMedium.copyWith(color: c.onSurfaceVariant),
      ),
    ),
  );

  double gaugeRadius(Size size) => size.shortestSide / 2 - 14;

  EdgeInsets gaugeInner(double size) => EdgeInsets.all(size * 0.22);

  // A thick round-capped arc: the track in the highest container, the reading
  // along it from the scale's start in the zone's colour, the gap between
  // them Material's 4 dp.
  void paintGauge(Canvas canvas, Size size, RawGaugeDetails gauge) {
    final centre = size.center(Offset.zero);
    final radius = gaugeRadius(size);
    const width = 12.0;
    final arc = Rect.fromCircle(center: centre, radius: radius);
    Paint stroke(Color colour) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = colour;
    final sweep = gauge.valueAngle - gauge.startAngle;
    // The track's start sits a cap and a 4 dp gap past the reading's end.
    final gap = (width + 4) / radius * sweep.sign;
    final rest = gauge.sweepAngle - sweep - (sweep.abs() > .001 ? gap : 0);
    if (rest * gauge.sweepAngle > 0) {
      canvas.drawArc(
        arc,
        gauge.startAngle + gauge.sweepAngle - rest,
        rest,
        false,
        stroke(c.surfaceContainerHighest),
      );
    }
    if (sweep.abs() > .001) {
      canvas.drawArc(
        arc,
        gauge.startAngle,
        sweep,
        false,
        stroke(_zone(gauge.zone)),
      );
    }
  }

  // The ruler and the dial.

  double get tickSpacing => 10;

  // How far the look's frame stands round the ruler's scale.
  double get frameOutset => 0;
  double get offOpacity => 0.38;
  bool get rulerFade => true;

  double tickLength({required bool major}) => major ? 16 : 8;

  // A tick: a rounded stop, the numbered ones longer and in the on-surface
  // variant.
  void paintTick(
    Canvas canvas,
    Size size, {
    required bool major,
    required double distance,
  }) {
    final width = major ? 2.0 : 1.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width / 2 - width / 2, 0, width, size.height),
        Radius.circular(width / 2),
      ),
      Paint()..color = major ? c.onSurfaceVariant : c.outlineVariant,
    );
  }

  // The indicator: the slider's handle, a 4 dp bar in the primary; the
  // error colour in error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) {
    final at = Offset(scale.center.dx, scale.top + 14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: at, width: 4, height: 28),
        const Radius.circular(2),
      ),
      Paint()..color = error ? c.error : c.primary,
    );
    if (focused) _handleRing(canvas, at, math.pi / 2, 28);
  }

  // Material's focus ring round a slider's handle: 2 dp in the secondary,
  // standing 2 dp off it. [angle] lays the handle's length along it.
  void _handleRing(Canvas canvas, Offset at, double angle, double length) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: length + 6,
            height: 4 + 6,
          ),
          const Radius.circular(5),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = c.secondary,
      )
      ..restore();
  }

  TextStyle rulerReading({required bool error}) =>
      theme.type.headlineSmallEmphasized.copyWith(
        color: error ? c.error : c.onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // The knob: the slider's handle across the track where the reading ends,
  // in the gap the track leaves; narrower while it is held.
  void paintKnob(
    Canvas canvas,
    Offset centre,
    double radius,
    double angle,
    Set<WidgetState> states,
  ) {
    final held =
        states.contains(WidgetState.dragged) ||
        states.contains(WidgetState.pressed);
    final colour = states.contains(WidgetState.error) ? c.error : c.primary;
    canvas.drawLine(
      centre + RawGaugeDetails.offsetOf(angle, radius - 14),
      centre + RawGaugeDetails.offsetOf(angle, radius + 14),
      Paint()
        ..color = colour
        ..strokeWidth = held ? 2 : 4
        ..strokeCap = StrokeCap.round,
    );
    if (states.contains(WidgetState.focused)) {
      _handleRing(
        canvas,
        centre + RawGaugeDetails.offsetOf(angle, radius),
        angle,
        28,
      );
    }
  }
}

class _ExpressiveRing extends CustomPainter {
  const _ExpressiveRing(this.rect, this.shape, this.colour, this.direction);

  final Rect rect;
  final OutlinedBorder shape;
  final Color colour;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => expressivePaintFocusRing(
    canvas,
    rect,
    shape,
    color: colour,
    thickness: ExpressiveFocusRing.thickness,
    offset: ExpressiveFocusRing.offset,
    textDirection: direction,
  );

  @override
  bool shouldRepaint(_ExpressiveRing old) =>
      old.rect != rect ||
      old.shape != shape ||
      old.colour != colour ||
      old.direction != direction;
}
