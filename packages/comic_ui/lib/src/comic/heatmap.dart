/// Comic's heatmap: [ComicHeatmap], values printed as halftone cells.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'ink.dart' show ComicScreen;
import 'knobs.dart' show ComicSpace;
import 'press.dart' show ComicHighlight;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartInteraction, RawChartValueFormat, RawHeatmapCell;

/// Values in a grid of rows by columns (hours by days, weeks by months),
/// each printed as Comic prints its bars: a cell of paper under Ben-Day dots
/// of the first series' colour, the dots growing with the value in five
/// steps until the greatest prints solid, the cell outlined in ink. On a
/// scale that crosses zero the values under it print in the second series'
/// colour. A missing value is an empty slot in the track's tone. The rows'
/// names stand at the start, the columns' under the grid; a legend of the
/// five steps sits under it.
///
/// A mouse picks the cell under it, a finger scrubs, a tap holds; the picked
/// cell pops off its print, flat in the primary colour with a heavier
/// outline, and a plate reads it. The keyboard (one tab stop): the arrows
/// move a cell at a time past empty ones, Home and End to a row's ends (with
/// Control the grid's), Escape lets go; with the keys on it the whole map
/// pops, as Comic's focus does. A screen reader hears [semanticLabel] and the
/// grid in a sentence, or the picked cell; "Show data table" calls
/// [onShowTable].
///
/// In a card that opens on a tap, give [interaction]
/// [RawChartInteraction.dragOnly] so the tap reaches the card.
///
/// ```dart
/// ComicHeatmap(semanticLabel: 'Glasses by hour', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['8 AM', '12 PM', '4 PM'], values: const [[1, 3, 2], [0, 4, null]])
/// ```
class ComicHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const ComicHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.valueFormat,
    this.semanticSummary,
    this.showLegend = true,
    this.onActiveCellChanged,
    this.interaction = RawChartInteraction.tapAndDrag,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
  });

  /// The values, a list per row, each in column order; null, a cell with
  /// no value.
  final List<List<double?>> values;

  /// Each row's name ("Mon").
  final List<String> rowLabels;

  /// Each column's name ("9 AM").
  final List<String> columnLabels;

  /// Its name, said first ("Glasses by hour").
  final String semanticLabel;

  /// The colour scale's least value; null: the least value given.
  final double? min;

  /// The colour scale's greatest value; null: the greatest value given.
  final double? max;

  /// How a value is written in the readout, the legend and what a screen
  /// reader hears.
  final RawChartValueFormat? valueFormat;

  /// The data in a sentence for a screen reader, in place of the counts.
  final String? semanticSummary;

  /// Whether the legend of steps stands under the grid.
  final bool showLegend;

  /// Called with the cell picked, or null when none is.
  final ValueChanged<RawHeatmapCell?>? onActiveCellChanged;

  /// Which touches and clicks pick a cell.
  final RawChartInteraction interaction;

  /// Shows the values as a table ("Show data table"); null: not offered.
  final VoidCallback? onShowTable;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    // The row names' gutter is measured again when a font arrives.
    listenable: PaintingBinding.instance.systemFonts,
    builder: (context, _) => _heatmap(context),
  );

  Widget _heatmap(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = t.type.small.copyWith(color: c.textSecondary);
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    final scaler = MediaQuery.textScalerOf(context);
    double widest(Iterable<String> words) => words.fold(0.0, (w, s) {
      final p = _label(s, labels, direction, scaler);
      final width = p.width;
      p.dispose();
      return math.max(w, width);
    });
    final lineHeight = _label('0', labels, direction, scaler);
    final line = lineHeight.height;
    lineHeight.dispose();
    final given = [for (final row in values) ...row.nonNulls];
    final lo = min ?? (given.isEmpty ? 0.0 : given.reduce(math.min));
    final hi = max ?? (given.isEmpty ? 1.0 : given.reduce(math.max));
    // The rows' names start on the box's start, as Comic's column does.
    const inset = 0.0;
    final heatmap = RawHeatmap(
      values: values,
      rowLabels: rowLabels,
      columnLabels: columnLabels,
      semanticLabel: semanticLabel,
      min: min,
      max: max,
      valueFormat: valueFormat,
      semanticSummary: semanticSummary,
      onActiveCellChanged: onActiveCellChanged,
      interaction: interaction,
      onShowTable: onShowTable,
      focusNode: focusNode,
      autofocus: autofocus,
      padding: EdgeInsetsDirectional.only(
        start: inset + widest(rowLabels) + ComicSpace.close,
        top: inset + ComicSpace.tight,
        end: inset + ComicSpace.tight,
        bottom: inset + line + ComicSpace.close,
      ),
      builder: (context, d) {
        final a = d.active;
        final at = d.activeRect;
        return ComicHighlight(
          states: {
            if (d.states.contains(WidgetState.focused)) WidgetState.focused,
          },
          shape: t.shapes.small,
          tint: false,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SizedBox.fromSize(
                size: d.size,
                child: CustomPaint(
                  painter: _HeatPainter(
                    details: d,
                    colors: c,
                    labels: labels,
                    scaler: scaler,
                    rowLabels: rowLabels,
                    columnLabels: columnLabels,
                    screen: t.screen,
                    dpr: MediaQuery.devicePixelRatioOf(context),
                    edge: t.borderWidth(2),
                    lift: 2 * t.depth,
                  ),
                ),
              ),
              if (a != null && at != null && d.valueAt(a) != null)
                Positioned.fill(
                  child: CustomSingleChildLayout(
                    delegate: _ReadoutLayout(
                      at,
                      d.activeBy == PointerDeviceKind.touch ? 40 : 8,
                    ),
                    child: _Readout(
                      words:
                          '${rowLabels[a.row]}, ${columnLabels[a.column]}: '
                          '${written(d.valueAt(a)!)}',
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
    if (!showLegend) return heatmap;
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heatmap,
          const SizedBox(height: ComicSpace.close),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ComicSpace.close,
                children: [
                  Text(written(lo), style: labels),
                  for (var i = 0; i < 5; i++)
                    SizedBox.square(
                      dimension: 14,
                      child: CustomPaint(
                        painter: _StepPainter(
                          colors: c,
                          step: _step(c, lo + (hi - lo) * i / 4, lo, hi),
                          screen: t.screen,
                          dpr: MediaQuery.devicePixelRatioOf(context),
                        ),
                      ),
                    ),
                  Text(written(hi), style: labels),
                ],
              ),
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
      ..add(
        StringProperty('semanticSummary', semanticSummary, defaultValue: null),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<RawHeatmapCell?>>.has(
          'onActiveCellChanged',
          onActiveCellChanged,
        ),
      )
      ..add(
        FlagProperty(
          'showLegend',
          value: showLegend,
          ifFalse: 'no legend',
          defaultValue: true,
        ),
      )
      ..add(
        EnumProperty<RawChartInteraction>(
          'interaction',
          interaction,
          defaultValue: RawChartInteraction.tapAndDrag,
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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

TextPainter _label(
  String text,
  TextStyle style,
  TextDirection direction, [
  TextScaler scaler = TextScaler.noScaling,
]) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: direction,
  textScaler: scaler,
  maxLines: 1,
)..layout();

// The rows' names at the reading start, each centred on its row, and the
// columns' names under the grid, thinned to those that fit.
void _paintLabels(
  Canvas canvas,
  RawHeatmapDetails d,
  List<String> rowLabels,
  List<String> columnLabels,
  TextStyle labels,
  TextScaler scaler,
) {
  final rtl = d.textDirection == TextDirection.rtl;
  // Every row's name when their lines fit, else every second (third, ...).
  final rows = [
    for (var r = 0; r < d.rows && r < rowLabels.length; r++)
      _label(rowLabels[r], labels, d.textDirection, scaler),
  ];
  final rowPitch = d.cellRect(const RawHeatmapCell(0, 0)).height;
  final line = rows.fold<double>(0, (h, n) => math.max(h, n.height));
  final everyRow = rowPitch <= 0 ? 1 : math.max(1, (line / rowPitch).ceil());
  for (final (r, words) in rows.indexed) {
    if (r % everyRow != 0) {
      words.dispose();
      continue;
    }
    final rect = d.cellRect(RawHeatmapCell(r, 0));
    final x = rtl
        ? d.grid.right + ComicSpace.close
        : d.grid.left - ComicSpace.close - words.width;
    words
      ..paint(canvas, Offset(x, rect.center.dy - words.height / 2))
      ..dispose();
  }
  // Every column's name when they fit, else every second (third, ...) from
  // the first, so the names that stand are evenly spaced.
  final names = [
    for (var col = 0; col < d.columns && col < columnLabels.length; col++)
      _label(columnLabels[col], labels, d.textDirection, scaler),
  ];
  final pitch = d.columns < 2
      ? double.infinity
      : (d.cellRect(const RawHeatmapCell(0, 1)).center.dx -
                d.cellRect(const RawHeatmapCell(0, 0)).center.dx)
            .abs();
  final widest = names.fold<double>(0, (w, n) => math.max(w, n.width));
  final every = math.max(1, ((widest + ComicSpace.close) / pitch).ceil());
  final order = [for (var i = 0; i < names.length; i += every) i];
  var lastEdge = double.negativeInfinity;
  for (final col in rtl ? order.reversed : order) {
    final words = names[col];
    final rect = d.cellRect(RawHeatmapCell(0, col));
    final left = (rect.center.dx - words.width / 2)
        .clamp(0.0, math.max(0.0, d.size.width - words.width))
        .toDouble();
    if (left >= lastEdge + ComicSpace.close) {
      words.paint(canvas, Offset(left, d.grid.bottom + ComicSpace.tight));
      lastEdge = left + words.width;
    }
  }
  for (final words in names) {
    words.dispose();
  }
}

// A value's step: the ink it is printed in (the first series' colour, the
// second's under zero on a scale that crosses it) and which of five steps
// of dots it takes.
({Color ink, int level}) _step(
  ComicColors c,
  double value,
  double lo,
  double hi,
) {
  int level(double share) => (share.clamp(0.0, 1.0) * 4).round();
  if (lo < 0 && hi > 0) {
    return value < 0
        ? (ink: c.series[1 % c.series.length], level: level(value / lo))
        : (ink: c.series[0], level: level(value / hi));
  }
  return (
    ink: c.series[0],
    level: level(hi <= lo ? 1.0 : (value - lo) / (hi - lo)),
  );
}

// The dots' radius on a pitch of 6 at each step; the last prints solid.
const _dotRadius = [0.9, 1.35, 1.85, 2.4];

// [cell] printed at [step]: paper under the ink's dots, or solid ink.
void _printCell(
  Canvas canvas,
  Rect cell,
  ({Color ink, int level}) step,
  ComicColors c,
  ComicScreen screen,
  double dpr,
) {
  if (step.level >= _dotRadius.length) {
    canvas.drawRect(cell, Paint()..color = step.ink);
    return;
  }
  canvas
    ..drawRect(cell, Paint()..color = c.card)
    ..save()
    ..clipRect(cell);
  screen.paint(
    canvas,
    cell,
    step.ink,
    dpr: dpr,
    pitch: 6,
    radius: _dotRadius[step.level],
  );
  canvas.restore();
}

// The cells, the picked one off its print, and the labels.
class _HeatPainter extends CustomPainter {
  _HeatPainter({
    required this.details,
    required this.colors,
    required this.labels,
    required this.scaler,
    required this.rowLabels,
    required this.columnLabels,
    required this.screen,
    required this.dpr,
    required this.edge,
    required this.lift,
  });

  final RawHeatmapDetails details;
  final ComicColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;
  final ComicScreen screen;
  final double dpr;
  final double edge;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    const gap = 4.0;
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = edge
      ..color = c.nightLine;
    final (lo, hi) = (d.min, d.max);
    for (var r = 0; r < d.rows; r++) {
      for (var col = 0; col < d.columns; col++) {
        final cell = RawHeatmapCell(r, col);
        final box = d.cellRect(cell).deflate(gap / 2 + edge / 2);
        final v = d.valueAt(cell);
        if (v == null) {
          canvas
            ..drawRect(box, Paint()..color = c.track)
            ..drawRect(
              box,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1
                ..color = c.divider,
            );
          continue;
        }
        if (cell == d.active) continue;
        _printCell(canvas, box, _step(c, v, lo, hi), c, screen, dpr);
        canvas.drawRect(box, ink);
      }
    }
    // The picked cell pops: lifted up and to the start off a hard print,
    // flat in the primary colour with a heavier outline.
    if (d.active case final a? when d.valueAt(a) != null) {
      final box = d.cellRect(a).deflate(gap / 2 + edge / 2);
      final rtl = d.textDirection == TextDirection.rtl;
      final up = box.shift(Offset(rtl ? lift : -lift, -lift));
      canvas
        ..drawRect(
          box.shift(Offset(rtl ? -lift : lift, lift)),
          Paint()..color = c.nightLine,
        )
        ..drawRect(up, Paint()..color = c.primary)
        ..drawRect(
          up,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = edge * 1.4
            ..color = c.outline,
        );
    }
    _paintLabels(canvas, d, rowLabels, columnLabels, labels, scaler);
  }

  @override
  bool shouldRepaint(_HeatPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.labels != labels ||
      old.scaler != scaler ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels) ||
      old.screen != screen ||
      old.dpr != dpr ||
      old.edge != edge ||
      old.lift != lift;
}

// A legend's step: a cell of it.
class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.colors,
    required this.step,
    required this.screen,
    required this.dpr,
  });

  final ComicColors colors;
  final ({Color ink, int level}) step;
  final ComicScreen screen;
  final double dpr;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(0.75);
    _printCell(canvas, box, step, colors, screen, dpr);
    canvas.drawRect(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = colors.nightLine,
    );
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.colors != colors ||
      old.step != step ||
      old.screen != screen ||
      old.dpr != dpr;
}

// Comic's plate: the panel's card in an ink line.
ShapeDecoration _plate(ComicThemeData t) => ShapeDecoration(
  color: t.colors.card,
  shape: t.shapes.medium.copyWith(
    side: BorderSide(color: t.colors.nightLine, width: t.borderWidth(2)),
  ),
);

/// Places the readout above the cell it reads (below when there is no
/// room), clear of a finger, inside the heatmap.
class _ReadoutLayout extends SingleChildLayoutDelegate {
  _ReadoutLayout(this.anchor, this.gap);

  final Rect anchor;
  final double gap;

  // As tall as its words: in a short chart it runs past the plot.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = (anchor.center.dx - child.width / 2)
        .clamp(0.0, math.max(0.0, size.width - child.width))
        .toDouble();
    var y = anchor.top - gap - child.height;
    if (y < 0) y = anchor.bottom + gap;
    return Offset(
      x,
      y.clamp(0.0, math.max(0.0, size.height - child.height)).toDouble(),
    );
  }

  @override
  bool shouldRelayout(_ReadoutLayout old) =>
      old.anchor != anchor || old.gap != gap;
}

/// The picked cell in words, on Comic's plate.
class _Readout extends StatelessWidget {
  const _Readout({required this.words});

  final String words;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return DecoratedBox(
      decoration: _plate(t),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(words, style: t.type.small.copyWith(color: t.colors.text)),
      ),
    );
  }
}
