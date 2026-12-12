/// Keycap's gauge, heatmap and scatter chart: keys in a plate.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'foot_light.dart';
import 'parts/backlight.dart';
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

/// A reading on an arc of keys, as a keyboard's lit row would show it: small
/// keys round the scale, lit in the reading's cap up to the reading and unlit
/// in the well's shade past it, the figure in the middle. The lit keys take
/// the accent's cap, or an amber or the danger cap in the zone [low], [high]
/// and [optimum] call worse.
///
/// The gauge is ui_core's [RawGauge]: a screen reader hears one node, its
/// [semanticLabel] (else [label]) and the reading as [valueFormat] writes it
/// ("72 km/h"), else a whole percentage of the scale. [low], [high] and
/// [optimum] split the scale into zones as an HTML meter's do, and the
/// reading takes its zone's colour. The arc runs from the reading start, the
/// other way round right to left.
///
/// ```dart
/// KeycapGauge(
///   value: 72,
///   max: 120,
///   high: 100,
///   label: 'Speed',
///   valueFormat: const RawChartValueFormat(suffix: ' km/h'),
/// )
/// ```
class KeycapGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
  const KeycapGauge({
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
    final ink = _KeycapDataInk.of(context);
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
            painter: _KeycapGaugePainter(gauge, ink, scaler, ends),
            child: Padding(
              padding: ink.gaugeInner(size),
              child: _KeycapArcWords(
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
class _KeycapArcWords extends StatelessWidget {
  const _KeycapArcWords({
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

class _KeycapGaugePainter extends CustomPainter {
  _KeycapGaugePainter(this.gauge, this.ink, this.scaler, this.ends);

  final RawGaugeDetails gauge;
  final _KeycapDataInk ink;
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
  bool shouldRepaint(_KeycapGaugePainter old) =>
      old.gauge != gauge ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.ends != ends;
}

/// A grid of values as small keys in the chart's well, as Keycap draws a
/// chart: each cell a key moulded in one of four steps from the well to the
/// accent, a zero an unlit key in the well's shade, values below zero (on a
/// scale that crosses it) in steps toward the danger ink; the picked cell,
/// and the app's own ([highlight]), lit from under by the backlight, with
/// the value on a flat panel over the well. While the keys are on it, light
/// spills from under the well's foot, with no line round it.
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
/// KeycapHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
class KeycapHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const KeycapHeatmap({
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
    final ink = _KeycapDataInk.of(context);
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
        top: ink.wellOutset,
        end: ink.wellOutset,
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
                  painter: _KeycapHeatmapPainter(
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
                    painter: _KeycapRampPainter(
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

class _KeycapHeatmapPainter extends CustomPainter {
  _KeycapHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
  });

  final RawHeatmapDetails map;
  final _KeycapDataInk ink;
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
  bool shouldRepaint(_KeycapHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// The scale's key: five cells from the least value to the greatest.
class _KeycapRampPainter extends CustomPainter {
  _KeycapRampPainter(this.ink, {required this.signed, required this.rtl});

  final _KeycapDataInk ink;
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
  bool shouldRepaint(_KeycapRampPainter old) =>
      old.ink != ink || old.signed != signed || old.rtl != rtl;
}

/// Points against two scales in the chart's well, as Keycap draws a chart: a
/// square key per point in its series' cap (the accent's for the first),
/// the next series round keys, then each with a legend dot; the picked one
/// lit from under by the backlight with its values on a flat panel. While
/// the keys are on it, light spills from under the well's foot, with no line
/// round it.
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
/// KeycapScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
class KeycapScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const KeycapScatterChart({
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
    final ink = _KeycapDataInk.of(context);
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
                    painter: _KeycapScatterPainter(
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
                              painter: _KeycapKeyPainter(ink, s),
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

class _KeycapScatterPainter extends CustomPainter {
  _KeycapScatterPainter(
    this.chart,
    this.ink,
    this.scaler, {
    required this.many,
  });

  final RawChartDetails chart;
  final _KeycapDataInk ink;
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
  bool shouldRepaint(_KeycapScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// A series' mark in the key.
class _KeycapKeyPainter extends CustomPainter {
  _KeycapKeyPainter(this.ink, this.series);

  final _KeycapDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintMark(canvas, size.center(Offset.zero), series, picked: false);

  @override
  bool shouldRepaint(_KeycapKeyPainter old) =>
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

/// The series' caps in order: an accent key, then keys moulded in inks that
/// stay apart from it and each other, each clear on the well.
List<KeycapCapColors> _caps(KeycapColors c) => [
  c.accent,
  for (final ink
      in c.brightness == Brightness.light
          ? const [Color(0xFF0F5C66), Color(0xFF6A2C7C), Color(0xFF7A4A0C)]
          : const [Color(0xFF6CC8C6), Color(0xFFD6A4E6), Color(0xFFE2B465)])
    KeycapCapColors.moulded(ink, legend: c.background, shade: c.shadow),
];

class _KeycapDataInk {
  _KeycapDataInk._(this.theme);

  factory _KeycapDataInk.of(BuildContext context) =>
      _KeycapDataInk._(KeycapTheme.of(context));

  final KeycapThemeData theme;

  KeycapColors get c => theme.colors;

  TextStyle get figure => theme.textTheme.figure.copyWith(
    fontSize: 12,
    height: 16 / 12,
    color: c.textMuted,
  );
  TextStyle get label => theme.textTheme.secondary;
  TextStyle get caption => theme.textTheme.secondary;

  // The well's margin round the plot, inside the label gap.
  static const double _margin = KeycapSpacing.small;

  // How far the well stands out round the plot: the chart keeps that room, so
  // the well ends at the chart's own edge.
  double get wellOutset => _margin;

  double get gap => KeycapSpacing.small + KeycapSpacing.tight;
  double get markRadius => 6;
  double get cellGap => KeycapSpacing.hairline;
  double get swatch => 12;

  KeycapCapColors _zone(RawMeterZone zone) => switch (zone) {
    RawMeterZone.optimum => c.accent,
    RawMeterZone.suboptimal => _caps(c)[3],
    RawMeterZone.critical => KeycapCapColors.moulded(
      c.dangerText,
      legend: c.background,
      shade: c.shadow,
    ),
  };

  TextStyle readingOf(RawGaugeDetails gauge) => theme.textTheme.figure.copyWith(
    fontSize: 28,
    height: 34 / 28,
    color: switch (gauge.zone) {
      RawMeterZone.optimum => c.text,
      RawMeterZone.suboptimal => _caps(c)[3].top,
      RawMeterZone.critical => c.dangerText,
    },
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  /// A key in [rect]: its skirt in the cap's front colour, its top face
  /// inset by the profile's walls; [round], a round key.
  void _cap(
    Canvas canvas,
    Rect rect,
    KeycapCapColors cap, {
    bool round = false,
  }) {
    final walls = theme.profile.walls(math.min(36, rect.shortestSide));
    final radius = round
        ? rect.shortestSide / 2
        : math.min(theme.radius(RawCorner.extraSmall), rect.shortestSide / 3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = cap.front,
    );
    final face = Rect.fromLTRB(
      rect.left + walls.side,
      rect.top + walls.back,
      rect.right - walls.side,
      rect.bottom - walls.front,
    );
    if (face.isEmpty) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        face,
        Radius.circular(math.max(0, radius - walls.side)),
      ),
      Paint()..color = cap.top,
    );
  }

  /// An unlit key: flat, in the well's shade.
  void _unlit(Canvas canvas, Rect rect, {bool round = false}) =>
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(
            round
                ? rect.shortestSide / 2
                : math.min(
                    theme.radius(RawCorner.extraSmall),
                    rect.shortestSide / 3,
                  ),
          ),
        ),
        Paint()..color = c.wellShade,
      );

  /// Keyboard focus in a chart or picker: Keycap's backlight, in the lighter
  /// of the focus and accent colours so it shows by day as well (the
  /// backlight itself is dark then).
  Color get focusLight {
    final accent = c.accent.top;
    final light = accent.computeLuminance() > c.focus.computeLuminance()
        ? accent
        : c.focus;
    return light.withValues(alpha: 0.75);
  }

  /// The theme's backlight round [rect] ([color] when given): the key read
  /// out lit from under.
  void _glow(Canvas canvas, Rect rect, {bool round = false, Color? color}) {
    final radius = round
        ? rect.shortestSide / 2 + 3
        : theme.radius(RawCorner.extraSmall) + 3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(3), Radius.circular(radius)),
      Paint()
        ..color = color ?? c.backlight
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
  }

  // The plot is the chart's well (drawn by [focusFrame]).
  void paintPlot(Canvas canvas, Rect plot) {}

  void paintRule(Canvas canvas, Rect plot, double y) => canvas.drawLine(
    Offset(plot.left, y),
    Offset(plot.right, y),
    Paint()
      ..color = c.hairline
      ..strokeWidth = 1,
  );

  // The well's own lip is the baseline.
  void paintBaseline(Canvas canvas, Rect plot) {}

  // A square key per point in the series' cap; the next series round keys,
  // then each with a legend dot. The point read out is lit from under.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    final caps = _caps(c);
    final cap = caps[series % caps.length];
    final round = series % 2 == 1;
    final rect = Rect.fromCircle(center: centre, radius: picked ? 7.5 : 6);
    if (picked) _glow(canvas, rect, round: round);
    _cap(canvas, rect, cap, round: round);
    if (series >= 2) {
      canvas.drawCircle(
        centre - const Offset(0, 1),
        1.5,
        Paint()..color = cap.legend,
      );
    }
  }

  void paintGuides(Canvas canvas, Rect plot, Offset at) => canvas.drawLine(
    Offset(at.dx, plot.top),
    Offset(at.dx, plot.bottom),
    Paint()
      ..color = c.hairline.withValues(alpha: math.min(1, c.hairline.a * 2))
      ..strokeWidth = 1,
  );

  // A small key per cell in four steps of the accent; zero an unlit key;
  // below zero (a diverging scale) steps of the danger ink.
  void paintCell(Canvas canvas, Rect cell, double f, double? signed) {
    final step = ((signed?.abs() ?? f) * 4).ceil() / 4;
    if (step == 0) {
      _unlit(canvas, cell);
      return;
    }
    final top = signed != null && signed < 0 ? c.dangerText : c.accent.top;
    _cap(
      canvas,
      cell,
      KeycapCapColors.moulded(
        Color.lerp(c.well, top, 0.2 + 0.8 * step)!,
        legend: c.background,
        shade: c.shadow,
      ),
    );
  }

  // The picked cell lit from under: the light in the gap round its foot,
  // with no line round it.
  void paintCellMark(Canvas canvas, Rect cell) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      cell.inflate(2.5),
      Radius.circular(theme.radius(RawCorner.extraSmall) + 2.5),
    ),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = focusLight.withValues(alpha: 1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
  );

  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => KeycapPanel(
    radius: BorderRadius.circular(theme.radius(RawCorner.extraSmall)),
    elevated: false,
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KeycapSpacing.small,
        vertical: KeycapSpacing.tight,
      ),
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
                  CustomPaint(
                    size: const Size.square(12),
                    painter: _KeycapKeyPainter(this, series),
                  ),
                  const SizedBox(width: KeycapSpacing.tight),
                ],
                Flexible(
                  child: Text(
                    name.isEmpty ? value : '$name  $value',
                    style: theme.textTheme.figure.copyWith(color: c.text),
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );

  // The chart sits in a well; while its focus shows, light spills from under
  // the well's foot (Keycap's backlight), with no line round it.
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      if (focused)
        Positioned.fromRect(
          rect: frame.inflate(_margin),
          child: CustomPaint(
            painter: KeycapFootLight(
              // Under the well's foot the light is on the plate: the
              // colourway's focus colour, as under a key.
              color: keycapFocusLight(c).withValues(alpha: 0.75),
              outline: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  theme.radius(RawCorner.medium),
                ),
              ),
              direction: Directionality.of(context),
            ),
          ),
        ),
      Positioned.fromRect(
        rect: frame.inflate(_margin),
        child: const KeycapWell(),
      ),
      child,
    ],
  );

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: KeycapWell(
      child: Center(
        child: Text(
          words ?? RawWidgetsLocalizations.of(context).noResultsLabel,
          textAlign: TextAlign.center,
          style: theme.textTheme.secondary,
        ),
      ),
    ),
  );

  double gaugeRadius(Size size) => size.shortestSide / 2 - 14;

  EdgeInsets gaugeInner(double size) => EdgeInsets.all(size * 0.2);

  // A ring of small keys round the scale, lit in the zone's cap up to the
  // reading, the rest unlit in the well's shade.
  void paintGauge(Canvas canvas, Size size, RawGaugeDetails gauge) {
    final centre = size.center(Offset.zero);
    final radius = gaugeRadius(size);
    const keys = 21;
    final pitch = gauge.sweepAngle.abs() * radius / (keys - 1);
    final side = math.min(12.0, pitch * 0.72);
    final lit = (gauge.fraction * (keys - 1)).round();
    final cap = _zone(gauge.zone);
    for (var i = 0; i < keys; i++) {
      final angle = gauge.startAngle + gauge.sweepAngle * i / (keys - 1);
      final rect = Rect.fromCircle(
        center: centre + RawGaugeDetails.offsetOf(angle, radius),
        radius: side / 2,
      );
      if (i <= lit && gauge.fraction > 0) {
        _cap(canvas, rect, cap);
      } else {
        _unlit(canvas, rect);
      }
    }
  }

  // The ruler and the dial.

  double get tickSpacing => 10;

  // How far the look's frame stands round the ruler's scale.
  double get frameOutset => _margin;
  double get offOpacity => 0.45;
  bool get rulerFade => true;

  double tickLength({required bool major}) => major ? 18 : 10;

  // A tick: a slim key's edge in the legend ink, a major one heavier.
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
      Paint()..color = major ? c.text : c.textMuted,
    );
  }

  // The indicator: a slim key in the accent's cap standing over the middle,
  // lit from under by the backlight (by the focus light while the keys are
  // on it); the danger cap in error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) {
    final rect = Rect.fromCenter(
      center: Offset(scale.center.dx, scale.top + 13),
      width: 8,
      height: 26,
    );
    _glow(canvas, rect, color: focused ? focusLight : null);
    _cap(canvas, rect, error ? _zone(RawMeterZone.critical) : c.accent);
  }

  TextStyle rulerReading({required bool error}) =>
      theme.textTheme.figure.copyWith(
        fontSize: 28,
        height: 34 / 28,
        color: error ? c.dangerText : c.text,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // The knob: a round key in the accent's cap on the ring at the value,
  // lit from under while it is held, and by the focus light while the keys
  // are on it.
  void paintKnob(
    Canvas canvas,
    Offset centre,
    double radius,
    double angle,
    Set<WidgetState> states,
  ) {
    final rect = Rect.fromCircle(
      center: centre + RawGaugeDetails.offsetOf(angle, radius),
      radius: 10,
    );
    if (states.contains(WidgetState.focused)) {
      _glow(canvas, rect, round: true, color: focusLight);
    } else if (states.contains(WidgetState.dragged) ||
        states.contains(WidgetState.pressed)) {
      _glow(canvas, rect, round: true);
    }
    _cap(
      canvas,
      rect,
      states.contains(WidgetState.error)
          ? _zone(RawMeterZone.critical)
          : c.accent,
      round: true,
    );
  }
}
