/// Sketch's gauge, heatmap and scatter chart.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/chart_inks.dart';
import 'parts/menu.dart' show SketchPanel;
import 'pencil.dart';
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

/// A gauge: a scale in an arc, with a needle at the [value] and the value as
/// text. With [low], [high] and [optimum], a value in the worst range is red.
///
/// ```dart
/// SketchGauge(
///   value: 72,
///   max: 120,
///   high: 100,
///   label: 'Speed',
///   valueFormat: const RawChartValueFormat(suffix: ' km/h'),
/// )
/// ```
///
/// {@category Charts}
class SketchGauge extends StatelessWidget {
  /// A gauge from [min] to [max], at [value].
  const SketchGauge({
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

  /// The value. One outside of the scale is shown at its end.
  final double value;

  /// The smallest value of the scale.
  final double min;

  /// The largest value of the scale.
  final double max;

  /// Values below this are low; null has no low range.
  final double? low;

  /// Values above this are high; null has no high range.
  final double? high;

  /// The best value, which decides which range is good; null uses the middle of
  /// the scale.
  final double? optimum;

  /// What it measures, below the value.
  final String? label;

  /// Writes the value and the ends of the scale, with their unit; null writes a
  /// percentage of the scale.
  final RawChartValueFormat? valueFormat;

  /// About how many marks the scale has.
  final int tickCount;

  /// The width and height.
  final double size;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The value as a screen reader says it; null uses [valueFormat].
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final ink = _SketchDataInk.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final format = valueFormat;
    // The scale's ends as the reading is written: in its unit, else as a
    // share of the scale.
    final ends = format == null
        ? (words.formatPercent(0), words.formatPercent(1))
        : (format.format(min, words), format.format(max, words));
    final inner = ink.gaugeInner(size);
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
      builder: (context, gauge) {
        final reading = format == null
            ? words.formatPercent(gauge.fraction)
            : gauge.valueLabel;
        final readingStyle = ink.readingOf(gauge);
        // A label that would be cut inside the arc stands under the scale's
        // ends, as wide as the gauge.
        final room = inner.deflateSize(Size.square(size));
        final caption = label == null
            ? null
            : _arcCaption(
                context,
                room,
                reading: reading,
                readingStyle: readingStyle,
                label: label,
                labelStyle: ink.caption,
              );
        final under = caption != null && caption.cut;
        final said = _SketchArcWords(
          reading: reading,
          readingStyle: readingStyle,
          label: under ? null : label,
          labelStyle: ink.caption,
          // The reading stands as it does over a label of one line, where
          // that line leaves it any size.
          kept: under && room.height > caption.line * 1.5 ? caption.line : 0,
        );
        final dial = SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _SketchGaugePainter(
              gauge,
              ink,
              scaler,
              ends,
              said.placesIn(context, inner.topLeft & room),
            ),
            child: Padding(padding: inner, child: said),
          ),
        );
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: under ? _captioned(context, dial, gauge, ink, ends) : dial,
        );
      },
    );
  }

  // The [dial] with its label under the scale's written ends.
  Widget _captioned(
    BuildContext context,
    Widget dial,
    RawGaugeDetails gauge,
    _SketchDataInk ink,
    (String, String) ends,
  ) {
    final label = this.label!;
    final scaler = MediaQuery.textScalerOf(context);
    // It grows with the reader's text as far as two lines hold it whole.
    final ambient = DefaultTextStyle.of(context);
    bool whole(TextScaler scaler) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: ambient.style.merge(ink.caption)),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 2,
      )..layout(maxWidth: size);
      final fits =
          !painter.didExceedMaxLines && painter.minIntrinsicWidth <= size;
      painter.dispose();
      return fits;
    }

    var most = 3.0;
    var fit = scaler.clamp(maxScaleFactor: most);
    while (most > 1 && !whole(fit)) {
      most = math.max(1, most - .1);
      fit = scaler.clamp(maxScaleFactor: most);
    }
    final height = _wordsSize(
      context,
      label,
      ink.caption,
      fit,
      lines: 2,
      width: size,
    ).height;
    final box = Size.square(size);
    final figure = _wordsSize(context, ends.$2, ink.figure, scaler).height;
    final foot =
        box.center(Offset.zero).dy +
        RawGaugeDetails.offsetOf(gauge.startAngle, ink.gaugeRadius(box)).dy +
        ink.gap;
    final top = math.min(foot, size - figure) + figure;
    return SizedBox(
      width: size,
      height: math.max(size, top + height),
      child: Stack(
        children: [
          dial,
          Positioned(
            top: top,
            left: 0,
            right: 0,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              textScaler: fit,
              style: ink.caption,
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
// How large a text is drawn.
Size _wordsSize(
  BuildContext context,
  String text,
  TextStyle style,
  TextScaler scaler, {
  int lines = 1,
  double width = double.infinity,
}) {
  final ambient = DefaultTextStyle.of(context);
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

// How a gauge's label stands under its reading in [room]: how large, on one
// line or two, how tall, and whether even so it would be cut.
({TextScaler scaler, int lines, double height, double line, bool cut})
_arcCaption(
  BuildContext context,
  Size room, {
  required String reading,
  required TextStyle readingStyle,
  required String label,
  required TextStyle labelStyle,
}) {
  final scaler = MediaQuery.textScalerOf(context);
  Size sizeOf(String text, TextScaler scaler) =>
      _wordsSize(context, text, labelStyle, scaler);
  // The label grows with the reader's text while its longest word fits
  // and a line of it leaves the reading half the room.
  final line = sizeOf(label, TextScaler.noScaling).height;
  final word = label
      .split(' ')
      .map((w) => sizeOf(w, TextScaler.noScaling).width)
      .reduce(math.max);
  final grown = scaler.clamp(
    maxScaleFactor: math.max(
      1,
      math.min(room.height / 2 / line, room.width / word),
    ),
  );
  final one = sizeOf(label, grown);
  final two = _wordsSize(
    context,
    label,
    labelStyle,
    grown,
    lines: 2,
    width: room.width,
  ).height;
  final figure = _wordsSize(context, reading, readingStyle, scaler);
  final tall = figure.height * math.min(1, room.width / figure.width);
  final wraps =
      one.width > room.width && word <= room.width && room.height - two >= tall;
  // What one line of any label leaves the reading, which so keeps its size
  // from gauge to gauge.
  final whole = math.min(
    sizeOf(label, scaler).height,
    math.max(line, room.height / 2),
  );
  return (
    scaler: grown,
    lines: wraps ? 2 : 1,
    height: wraps ? two : one.height,
    line: whole,
    cut: !wraps && one.width > room.width || room.height - whole < line * 0.7,
  );
}

class _SketchArcWords extends StatelessWidget {
  const _SketchArcWords({
    required this.reading,
    required this.readingStyle,
    required this.label,
    required this.labelStyle,
    this.kept = 0,
  });

  // The value, written.
  final String reading;

  // The reading's style.
  final TextStyle readingStyle;

  // What it measures; null, the reading alone.
  final String? label;

  // The label's style.
  final TextStyle labelStyle;

  // The room left empty under the reading where no label stands.
  final double kept;

  // Where the reading and the label stand inside [room], as [build] lays them
  // out: the needle stops for them.
  List<Rect> placesIn(BuildContext context, Rect room) {
    final scaler = MediaQuery.textScalerOf(context);
    final figure = _wordsSize(context, reading, readingStyle, scaler);
    Size fitted(Size box) =>
        applyBoxFit(BoxFit.scaleDown, figure, box).destination;
    final label = this.label;
    if (label == null) {
      final box = EdgeInsets.only(bottom: kept).deflateRect(room);
      final number = fitted(box.size);
      return [
        Rect.fromCenter(
          center: box.center,
          width: number.width,
          height: number.height,
        ),
      ];
    }
    final caption = _arcCaption(
      context,
      room.size,
      reading: reading,
      readingStyle: readingStyle,
      label: label,
      labelStyle: labelStyle,
    );
    final number = fitted(
      Size(room.width, math.max(0, room.height - caption.height)),
    );
    final words = _wordsSize(
      context,
      label,
      labelStyle,
      caption.scaler,
      lines: caption.lines,
      width: room.width,
    );
    final top = room.center.dy - (number.height + words.height) / 2;
    Rect under(double top, Size size) => Rect.fromLTWH(
      room.center.dx - size.width / 2,
      top,
      size.width,
      size.height,
    );
    return [under(top, number), under(top + number.height, words)];
  }

  @override
  Widget build(BuildContext context) {
    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(reading, maxLines: 1, style: readingStyle),
    );
    final label = this.label;
    if (label == null) {
      return Padding(
        padding: EdgeInsets.only(bottom: kept),
        child: Center(child: number),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.biggest;
        final caption = _arcCaption(
          context,
          room,
          reading: reading,
          readingStyle: readingStyle,
          label: label,
          labelStyle: labelStyle,
        );
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(0, room.height - caption.height),
                ),
                child: number,
              ),
              Text(
                label,
                maxLines: caption.lines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textScaler: caption.scaler,
                style: labelStyle,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SketchGaugePainter extends CustomPainter {
  _SketchGaugePainter(this.gauge, this.ink, this.scaler, this.ends, this.words);

  final RawGaugeDetails gauge;
  final _SketchDataInk ink;
  final TextScaler scaler;

  /// The ends of the scale as text.
  final (String, String) ends;

  /// Where the reading and the label stand.
  final List<Rect> words;

  @override
  void paint(Canvas canvas, Size size) {
    ink.paintGauge(canvas, size, gauge, words);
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
  bool shouldRepaint(_SketchGaugePainter old) =>
      old.gauge != gauge ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.ends != ends ||
      !listEquals(old.words, words);
}

/// A heatmap: values by row and column, each a square with denser lines for a
/// larger value, in four steps. Values below zero are red.
///
/// The pointer, a tap or the arrow keys pick a cell and show its value.
///
/// ```dart
/// SketchHeatmap(
///   semanticLabel: 'Commits',
///   values: const [
///     [1, 0, 4],
///     [2, 6, null],
///   ],
///   rowLabels: const ['Mon', 'Tue'],
///   columnLabels: const ['9 AM', '10 AM', '11 AM'],
/// )
/// ```
///
/// {@category Charts}
class SketchHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list for each row.
  const SketchHeatmap({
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

  /// The values, a list for each row; null where one is missing.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns, below the cells. Only as many as fit are shown.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The smallest value of the scale; null uses the smallest of [values].
  final double? min;

  /// The largest value of the scale; null uses the largest of [values].
  final double? max;

  /// Writes a value with its unit; null writes the number in the user's
  /// language.
  final RawChartValueFormat? valueFormat;

  /// Writes a value, in place of [valueFormat].
  final RawChartFormat? formatValue;

  /// A cell to mark, such as today. It has the same outline as the picked one.
  final RawHeatmapCell? highlight;

  /// Whether the scale, from the smallest to the largest value, shows below.
  final bool legend;

  /// A sentence about the data, for a screen reader; null makes one from the
  /// data.
  final String? semanticSummary;

  /// The text of a heatmap without values; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Called with the picked cell, or with null when none is picked any more.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Called by a screen reader's "Show data table"; null has no such action.
  /// Show the values in a table, as with `RawChartTable` and
  /// [RawHeatmap.seriesOf].
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a finger or a click does: it picks a cell, or, with
  /// [RawChartInteraction.dragOnly] or [RawChartInteraction.hoverOnly], a tap
  /// goes to a card round the heatmap. A hovering mouse, the keyboard and a
  /// screen reader always pick.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The row names' gutter is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _heatmap(context),
  );

  Widget _heatmap(BuildContext context) {
    final ink = _SketchDataInk.of(context);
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
                  painter: _SketchHeatmapPainter(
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
                    painter: _SketchRampPainter(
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

class _SketchHeatmapPainter extends CustomPainter {
  _SketchHeatmapPainter(
    this.map,
    this.ink,
    this.scaler, {
    required this.rowLabels,
    required this.columnLabels,
    required this.highlight,
  });

  final RawHeatmapDetails map;
  final _SketchDataInk ink;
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
  bool shouldRepaint(_SketchHeatmapPainter old) =>
      old.map != map ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.highlight != highlight ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}

/// The scale of a heatmap: five cells from the smallest value to the largest.
class _SketchRampPainter extends CustomPainter {
  _SketchRampPainter(this.ink, {required this.signed, required this.rtl});

  final _SketchDataInk ink;
  final bool signed;

  /// Whether the smallest value is at the right.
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
  bool shouldRepaint(_SketchRampPainter old) =>
      old.ink != ink || old.signed != signed || old.rtl != rtl;
}

/// A scatter chart: a point for each pair of values. Each series has its own
/// colour and its own mark.
///
/// The pointer, a tap or the arrow keys pick the nearest point and show its
/// values. The points are sorted by x, and [RawChartPointRef.index] counts them
/// in that order.
///
/// ```dart
/// SketchScatterChart(
///   semanticLabel: 'Height and weight',
///   series: const [
///     RawChartSeries(label: 'Cats', points: [
///       RawChartPoint(2.1, 3.9),
///       RawChartPoint(2.6, 4.4),
///     ]),
///   ],
/// )
/// ```
///
/// {@category Charts}
class SketchScatterChart extends StatelessWidget {
  /// A scatter chart of [series].
  const SketchScatterChart({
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

  /// The series of points.
  final List<RawChartSeries> series;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The height of the chart with its labels. The names of several series are
  /// below that.
  final double height;

  /// Writes an x value; null writes the number in the user's language.
  final RawChartFormat? formatX;

  /// Writes a y value, in place of [valueFormat].
  final RawChartFormat? formatY;

  /// Writes a y value with its unit; null writes the number in the user's
  /// language.
  final RawChartValueFormat? valueFormat;

  /// A sentence about the data, for a screen reader; null makes one from the
  /// data.
  final String? semanticSummary;

  /// The text of a chart without points; null says "No results" in the user's
  /// language.
  final String? emptyLabel;

  /// Called with the picked point, or with null when none is picked any more.
  final ValueChanged<RawChartPointRef?>? onActivePointChanged;

  /// Called by a screen reader's "Show data table"; null has no such action.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What a finger or a click does: it picks a point, or, with
  /// [RawChartInteraction.dragOnly] or [RawChartInteraction.hoverOnly], a tap
  /// goes to a card round the chart. A hovering mouse, the keyboard and a
  /// screen reader always pick.
  final RawChartInteraction interaction;

  @override
  Widget build(BuildContext context) {
    final ink = _SketchDataInk.of(context);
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
                    painter: _SketchScatterPainter(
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
                              painter: _SketchKeyPainter(ink, s),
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

class _SketchScatterPainter extends CustomPainter {
  _SketchScatterPainter(
    this.chart,
    this.ink,
    this.scaler, {
    required this.many,
  });

  final RawChartDetails chart;
  final _SketchDataInk ink;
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
  bool shouldRepaint(_SketchScatterPainter old) =>
      old.chart != chart ||
      old.ink != ink ||
      old.scaler != scaler ||
      old.many != many;
}

/// Draws the mark of a series beside its name.
class _SketchKeyPainter extends CustomPainter {
  _SketchKeyPainter(this.ink, this.series);

  final _SketchDataInk ink;
  final int series;

  @override
  void paint(Canvas canvas, Size size) =>
      ink.paintMark(canvas, size.center(Offset.zero), series, picked: false);

  @override
  bool shouldRepaint(_SketchKeyPainter old) =>
      old.ink != ink || old.series != series;
}

/// Puts a value above [anchor], or below it when there is no space, and inside
/// the box.
class _Readout extends StatelessWidget {
  const _Readout({
    required this.anchor,
    required this.lift,
    this.extent = 0,
    required this.child,
  });

  final Offset anchor;
  final double lift;

  /// How far the mark reaches below [anchor], so that a value below doesn't
  /// cover it.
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

/// How many of [ticks] share one number, so that numbers with a height of
/// [line] don't touch.
int _tickStride(List<RawScaleTick> ticks, double line) {
  if (ticks.length < 2) return 1;
  final pitch = (ticks[1].position - ticks[0].position).abs();
  return pitch <= 0 ? ticks.length : math.max(1, (line / pitch).ceil());
}

/// Draws [names] below a plot at [top], each centred on its position. If they
/// would be closer than [gap], only every second or third one shows.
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

class _SketchDataInk {
  _SketchDataInk._(this.theme, this.direction);

  factory _SketchDataInk.of(BuildContext context) =>
      _SketchDataInk._(SketchTheme.of(context), Directionality.of(context));

  final SketchThemeData theme;
  final TextDirection direction;

  SketchColors get c => theme.colors;

  // How much a line wobbles: the theme's [SketchEffects.line].
  double get _rough => theme.effects.line;

  TextStyle get figure => theme.textTheme.bodySmall.copyWith(
    color: c.textMuted,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  TextStyle get label => theme.textTheme.bodySmall.copyWith(color: c.textMuted);
  TextStyle get caption =>
      theme.textTheme.bodySmall.copyWith(color: c.textMuted);

  double get gap => 8;
  double get markRadius => 4;
  double get cellGap => 3;
  double get swatch => 12;

  Color _tone(int series) => sketchSeriesColor(c, series);

  Paint _pencil(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  // One pencil stroke from [a] to [b].
  Path _line(int seed, Offset a, Offset b, {double wobble = 1.4}) {
    final p = Path();
    SketchPencil.stroke(p, SketchRandom(seed), a, b, wobble * _rough, 0);
    return p;
  }

  // The plot is the paper itself.
  void paintPlot(Canvas canvas, Rect plot) {}

  // Faint pencil ruling.
  void paintRule(Canvas canvas, Rect plot, double y) => canvas.drawPath(
    _line(0x6772 ^ y.round(), Offset(plot.left, y), Offset(plot.right, y)),
    _pencil(c.hairline, 1),
  );

  // A pencil stroke along the foot.
  void paintBaseline(Canvas canvas, Rect plot) => canvas.drawPath(
    _line(
      0x6261,
      Offset(plot.left - 2, plot.bottom),
      Offset(plot.right + 2, plot.bottom),
      wobble: 1.6,
    ),
    _pencil(c.pencil, 1.4),
  );

  // A small pencil circle per point in the series' colour: filled, then
  // open, then a small box, so a series reads apart without its colour. The
  // picked one crossed through in heavier pencil.
  void paintMark(
    Canvas canvas,
    Offset centre,
    int series, {
    required bool picked,
  }) {
    final tone = _tone(series);
    final seed = 0x7063 ^ (centre.dx * 31 + centre.dy).round();
    final box = Rect.fromCircle(center: centre, radius: picked ? 5 : 4);
    if (series % 3 == 2) {
      canvas.drawPath(
        SketchPencil.box(seed, box, wobble: 0.5 * _rough, overshoot: 0),
        _pencil(tone, 1.4),
      );
    } else {
      if (series % 3 == 0) {
        canvas.drawPath(
          SketchPencil.disc(seed, box, wobble: 0.6 * _rough),
          Paint()..color = tone,
        );
      }
      canvas.drawPath(
        SketchPencil.circle(seed, box, wobble: 0.6 * _rough),
        _pencil(tone, 1.4),
      );
    }
    if (picked) {
      final arm = box.width * .9;
      final pen = _pencil(c.pencil, 2);
      canvas
        ..drawPath(
          _line(
            seed ^ 1,
            centre - Offset(arm, arm),
            centre + Offset(arm, arm),
            wobble: .6,
          ),
          pen,
        )
        ..drawPath(
          _line(
            seed ^ 2,
            centre + Offset(-arm, arm),
            centre + Offset(arm, -arm),
            wobble: .6,
          ),
          pen,
        );
    }
  }

  void paintGuides(Canvas canvas, Rect plot, Offset at) => canvas.drawPath(
    _line(0x6775, Offset(at.dx, plot.top), Offset(at.dx, plot.bottom)),
    _pencil(c.textMuted, 1),
  );

  // Hatching across [rect], its strokes [gap] apart; [back], the other way.
  void _hatch(
    Canvas canvas,
    Rect rect,
    int seed,
    double gap,
    Color ink, {
    bool back = false,
  }) {
    canvas
      ..save()
      ..clipRect(rect);
    if (back) {
      canvas
        ..translate(rect.center.dx, 0)
        ..scale(-1, 1)
        ..translate(-rect.center.dx, 0);
    }
    canvas
      ..drawPath(
        SketchPencil.hatch(seed, rect, gap: gap, wobble: 0.5 * _rough),
        _pencil(ink, 1.1),
      )
      ..restore();
  }

  // A pencil square per cell, hatched denser with its value in four steps,
  // the top step cross-hatched; below zero (on a scale that crosses it) in
  // the danger ink; zero a short pencil dash.
  void paintCell(Canvas canvas, Rect cell, double f, double? signed) {
    final seed = 0x6365 ^ (cell.left * 17 + cell.top).round();
    final step = ((signed?.abs() ?? f) * 4).ceil();
    if (step == 0) {
      final half = math.min(6.0, cell.width / 4);
      canvas.drawPath(
        _line(
          seed,
          cell.center - Offset(half, 0),
          cell.center + Offset(half, 0),
          wobble: .6,
        ),
        _pencil(c.hairline, 1.4),
      );
      return;
    }
    final ink = signed != null && signed < 0 ? c.danger : _tone(0);
    final square = cell.deflate(1);
    _hatch(canvas, square, seed, const [7.0, 5.0, 3.6, 3.6][step - 1], ink);
    if (step == 4) _hatch(canvas, square, seed ^ 0x5a, 3.6, ink, back: true);
    canvas.drawPath(
      SketchPencil.box(seed, square, wobble: 0.6 * _rough, overshoot: 0),
      _pencil(ink, 1.2),
    );
  }

  // The picked cell: a heavier pencil box round it.
  void paintCellMark(Canvas canvas, Rect cell) => canvas.drawPath(
    SketchPencil.box(
      0x6d6b,
      cell.inflate(2),
      wobble: 0.8 * _rough,
      overshoot: 1.5 * _rough,
    ),
    _pencil(c.pencil, 2.2),
  );

  Widget readout(
    BuildContext context,
    String title,
    List<(int?, String, String)> rows,
  ) => SketchPanel(
    style: RawStyleOf([theme.popoverStyle], const {}),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Text(
            title,
            style: theme.textTheme.bodySmall.copyWith(color: c.textMuted),
          ),
        for (final (series, name, value) in rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (series != null) ...[
                CustomPaint(
                  size: Size.square(swatch),
                  painter: _SketchKeyPainter(this, series),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: SketchSpacing.small,
                  children: [
                    if (name.isNotEmpty)
                      Text(
                        name,
                        style: theme.textTheme.bodySmall.copyWith(
                          color: c.text,
                        ),
                      ),
                    Text(
                      value,
                      style: theme.textTheme.strong.copyWith(
                        color: c.text,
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
  );

  // Keyboard focus: the look's scribbled zigzag under the chart, as under a
  // focused part's words.
  Widget focusFrame(
    BuildContext context, {
    required bool focused,
    required Rect frame,
    Rect? mark,
    required Widget child,
  }) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (focused)
        Positioned(
          left: frame.left,
          width: frame.width,
          bottom: -10,
          height: 5,
          child: IgnorePointer(
            child: CustomPaint(
              painter: _SketchFocusZigzag(c.accent, direction),
            ),
          ),
        ),
    ],
  );

  Widget empty(BuildContext context, String? words, double height) => SizedBox(
    height: height,
    child: Center(
      child: Text(
        words ?? RawWidgetsLocalizations.of(context).noResultsLabel,
        textAlign: TextAlign.center,
        style: caption,
      ),
    ),
  );

  Color _zoneInk(RawGaugeDetails gauge) => switch (gauge.zone) {
    RawMeterZone.critical => c.danger,
    _ => c.text,
  };

  TextStyle readingOf(RawGaugeDetails gauge) => theme.textTheme.title.copyWith(
    color: _zoneInk(gauge),
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  double gaugeRadius(Size size) => size.shortestSide / 2 - 16;

  // The reading under the needle's hub, inside the arc and above the scale's
  // written ends.
  EdgeInsets gaugeInner(double size) =>
      EdgeInsets.fromLTRB(size * .27, size * .56, size * .27, size * .2);

  // A pencil arc round the scale, gone over again in the zone's ink up to the
  // reading, tick scratches at the scale's steps and a hand-drawn needle, which
  // stops for the [words] it would run through near the scale's ends.
  void paintGauge(
    Canvas canvas,
    Size size,
    RawGaugeDetails gauge,
    List<Rect> words,
  ) {
    final centre = size.center(Offset.zero);
    final radius = gaugeRadius(size);
    final rand = SketchRandom(0x6761);
    Path arc(double from, double to, double r) {
      final p = Path();
      final steps = math.max(2, ((to - from).abs() * r / 6).ceil());
      for (var i = 0; i <= steps; i++) {
        final angle = from + (to - from) * i / steps;
        final at =
            centre +
            RawGaugeDetails.offsetOf(
              angle,
              r + (rand.next() - .5) * 1.2 * _rough,
            );
        i == 0 ? p.moveTo(at.dx, at.dy) : p.lineTo(at.dx, at.dy);
      }
      return p;
    }

    final start = gauge.startAngle, end = gauge.startAngle + gauge.sweepAngle;
    canvas.drawPath(arc(start, end, radius), _pencil(c.pencil, 1.4));
    if (gauge.fraction > 0) {
      canvas.drawPath(
        arc(start, gauge.valueAngle, radius - 4),
        _pencil(gauge.zone == RawMeterZone.critical ? c.danger : c.accent, 3),
      );
    }
    for (final (i, tick) in gauge.ticks.indexed) {
      final angle = gauge.angleOf(tick.value);
      canvas.drawPath(
        _line(
          0x7463 + i,
          centre + RawGaugeDetails.offsetOf(angle, radius + 2),
          centre + RawGaugeDetails.offsetOf(angle, radius - 9),
          wobble: .6,
        ),
        _pencil(c.pencil, 1.2),
      );
    }
    final clear = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(radius));
    for (final place in words) {
      clear.addRect(
        Rect.fromLTRB(place.left - 3, place.top, place.right + 3, place.bottom),
      );
    }
    canvas
      ..save()
      ..clipPath(clear)
      ..drawPath(
        _line(
          0x6e64,
          centre,
          centre + RawGaugeDetails.offsetOf(gauge.valueAngle, radius - 12),
          wobble: .8,
        ),
        _pencil(c.text, 2),
      )
      ..restore();
    final hub = Rect.fromCircle(center: centre, radius: 4);
    canvas
      ..drawPath(
        SketchPencil.disc(0x6875, hub, wobble: .5 * _rough),
        Paint()..color = c.pencil,
      )
      ..drawPath(
        SketchPencil.circle(0x6875, hub, wobble: .5 * _rough),
        _pencil(c.pencil, 1.2),
      );
  }

  // The ruler and the dial.

  double get tickSpacing => 10;

  // How far the look's frame stands round the ruler's scale.
  double get frameOutset => 0;
  double get offOpacity => 0.45;
  bool get rulerFade => true;

  double tickLength({required bool major}) => major ? 16 : 8;

  // How far down the scale its numbers start: past the indicator's foot, so it
  // never stands on the number it picks.
  double get numberTop => 24;

  // A tick: a short pencil stroke, the numbered ones heavier.
  void paintTick(
    Canvas canvas,
    Size size, {
    required bool major,
    required double distance,
  }) => canvas.drawPath(
    _line(
      major ? 0x7431 : 0x7432,
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      wobble: .5,
    ),
    _pencil(major ? c.text : c.pencil, major ? 1.6 : 1.1),
  );

  // The indicator: a heavy accent stroke over the middle, as the gauge's
  // reading is drawn; the danger pencil in error.
  void paintIndicator(
    Canvas canvas,
    Rect scale, {
    required bool error,
    bool focused = false,
  }) => canvas.drawPath(
    _line(
      0x6964,
      Offset(scale.center.dx, scale.top + 1),
      Offset(scale.center.dx, scale.top + 21),
      wobble: .6,
    ),
    _pencil(error ? c.danger : c.accent, 3),
  );

  TextStyle rulerReading({required bool error}) =>
      theme.textTheme.title.copyWith(
        color: error ? c.danger : c.text,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  // The knob: a pencilled disc in the accent at the needle's tip.
  void paintKnob(
    Canvas canvas,
    Offset centre,
    double radius,
    double angle,
    Set<WidgetState> states,
  ) {
    final oval = Rect.fromCircle(
      center: centre + RawGaugeDetails.offsetOf(angle, radius - 4),
      radius: 8,
    );
    canvas
      ..drawPath(
        SketchPencil.disc(0x6b6e, oval, wobble: .5 * _rough),
        Paint()
          ..color = states.contains(WidgetState.error) ? c.danger : c.accent,
      )
      ..drawPath(
        SketchPencil.circle(0x6b6e, oval, wobble: .5 * _rough),
        _pencil(c.pencil, 1.2),
      );
  }
}

class _SketchFocusZigzag extends CustomPainter {
  const _SketchFocusZigzag(this.color, this.direction);

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    SketchPencil.zigzag(0x667a, Offset.zero & size, direction),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  bool shouldRepaint(_SketchFocusZigzag old) =>
      old.color != color || old.direction != direction;
}
