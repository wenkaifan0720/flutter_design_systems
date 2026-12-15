/// Cyberdeck's heatmap: [CyberdeckHeatmap], a grid of values as flat cells.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'hud_marks.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartInteraction, RawChartValueFormat, RawHeatmapCell;

/// A grid of values (hours by weekdays, days by weeks) on a HUD panel: flat
/// square cells, each a step of the first series' ink from the well to
/// full as its value rises (from the second ink through the well when the
/// scale runs either side of zero), edged in a fine line; a cell with no
/// value an empty slot of the well. The [rowLabels] stand at the reading
/// start, the [columnLabels] under the grid (as many as fit side by side),
/// in the deck's mono lettering, and a legend of five steps from [min] to
/// [max] under them.
///
/// A mouse shows the cell under it and a block of the focus colour reads
/// it ("Mon, 9 AM: 4"); a tap holds a cell, a finger scrubs a row, and the
/// picked cell lights in the focus colour, bracketed. The keyboard (one tab stop)
/// moves a cell at a time past empty ones, Home and End to the row's ends
/// (with Control, the grid's), Escape lets go; the deck's focus brackets
/// close round the cell the keys are on (the first, before an arrow). A
/// screen reader hears [semanticLabel] and the data in a sentence, or the
/// picked cell; "Show data table" calls [onShowTable]. Colour is never the
/// only channel: the readout and the table say each value.
///
/// In a card that opens on a tap, give [interaction]
/// [RawChartInteraction.dragOnly] so the tap reaches the card.
///
/// ```dart
/// CyberdeckHeatmap(semanticLabel: 'Glasses by hour', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['8 AM', '12 PM', '4 PM'], values: const [[1, 3, 2], [0, 4, null]])
/// ```
class CyberdeckHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const CyberdeckHeatmap({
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
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = cyberdeckChartLabels(theme);
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.maybeLocaleOf(context);
    double widest(Iterable<String> words) => words.fold(0.0, (w, s) {
      final p = _label(
        cyberdeckLettered(theme, s, locale),
        labels,
        direction,
        scaler,
      );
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
    const inset = CyberdeckSpacing.small;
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
        start: inset + widest(rowLabels) + CyberdeckSpacing.small,
        top: inset + CyberdeckSpacing.tight,
        end: inset + CyberdeckSpacing.tight,
        bottom: inset + line + CyberdeckSpacing.small,
      ),
      builder: (context, d) {
        final a = d.active;
        final at = d.activeRect;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(decoration: cyberdeckChartPanel(theme)),
            ),
            CustomPaint(
              size: d.size,
              painter: _HeatPainter(
                details: d,
                colors: c,
                labels: labels,
                scaler: scaler,
                rowLabels: [
                  for (final l in rowLabels)
                    cyberdeckLettered(theme, l, locale),
                ],
                columnLabels: [
                  for (final l in columnLabels)
                    cyberdeckLettered(theme, l, locale),
                ],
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
          const SizedBox(height: CyberdeckSpacing.small),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CyberdeckSpacing.small,
                children: [
                  Text(written(lo), style: labels),
                  for (var i = 0; i < 5; i++)
                    SizedBox.square(
                      dimension: 14,
                      child: CustomPaint(
                        painter: _StepPainter(
                          colors: c,
                          color: _stepColor(c, lo + (hi - lo) * i / 4, lo, hi),
                          mirrored: direction == TextDirection.rtl,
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
        ? d.grid.right + CyberdeckSpacing.small
        : d.grid.left - CyberdeckSpacing.small - words.width;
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
  final every = math.max(1, ((widest + CyberdeckSpacing.small) / pitch).ceil());
  final order = [for (var i = 0; i < names.length; i += every) i];
  var lastEdge = double.negativeInfinity;
  for (final col in rtl ? order.reversed : order) {
    final words = names[col];
    final rect = d.cellRect(RawHeatmapCell(0, col));
    final left = (rect.center.dx - words.width / 2)
        .clamp(0.0, math.max(0.0, d.size.width - words.width))
        .toDouble();
    if (left >= lastEdge + CyberdeckSpacing.small) {
      words.paint(canvas, Offset(left, d.grid.bottom + CyberdeckSpacing.tight));
      lastEdge = left + words.width;
    }
  }
  for (final words in names) {
    words.dispose();
  }
}

/// The colour of [value] between [lo] and [hi]: a step of the first ink
/// from the well to full, or, when the scale runs either side of zero, from
/// the second ink through the well to the first.
Color _stepColor(CyberdeckColors c, double value, double lo, double hi) {
  final inks = cyberdeckSeriesInks(c);
  final low = Color.lerp(c.well, inks[0], 0.12)!;
  if (lo < 0 && hi > 0) {
    return value < 0
        ? Color.lerp(low, inks[1], value / lo)!
        : Color.lerp(low, inks[0], value / hi)!;
  }
  final f = hi <= lo ? 1.0 : ((value - lo) / (hi - lo)).clamp(0.0, 1.0);
  return Color.lerp(low, inks[0], 0.12 + 0.88 * f)!;
}

// The cells, the brackets and the labels.
class _HeatPainter extends CustomPainter {
  _HeatPainter({
    required this.details,
    required this.colors,
    required this.labels,
    required this.scaler,
    required this.rowLabels,
    required this.columnLabels,
  });

  final RawHeatmapDetails details;
  final CyberdeckColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;

  // The cell bracketed: the picked one, else (before an arrow) the first
  // with a value while the keys hold the focus.
  RawHeatmapCell? get _bracketed {
    final d = details;
    if (d.active case final a? when d.valueAt(a) != null) return a;
    if (!d.states.contains(WidgetState.focused)) return null;
    for (var r = 0; r < d.rows; r++) {
      for (var col = 0; col < d.columns; col++) {
        if (d.valueAt(RawHeatmapCell(r, col)) != null) {
          return RawHeatmapCell(r, col);
        }
      }
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    const gap = 3.0;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var r = 0; r < d.rows; r++) {
      for (var col = 0; col < d.columns; col++) {
        final cell = RawHeatmapCell(r, col);
        final rect = d.cellRect(cell).deflate(gap / 2);
        if (rect.isEmpty) continue;
        final v = d.valueAt(cell);
        final picked = cell == d.active && v != null;
        final fill = v == null
            ? c.well
            : picked
            ? c.focus
            : _stepColor(c, v, d.min, d.max);
        canvas
          ..drawRect(rect, Paint()..color = fill)
          ..drawRect(
            rect.deflate(0.5),
            edge
              ..color = v == null
                  ? c.rule
                  : picked
                  ? c.focusMark
                  : c.fillEdge,
          );
      }
    }
    // The picked cell's inner frame in the words' colour on the focus
    // block, so it stands apart from the fullest steps by day too.
    if (d.active case final a? when d.valueAt(a) != null) {
      final inner = d.cellRect(a).deflate(gap / 2 + 3);
      if (!inner.isEmpty) {
        canvas.drawRect(
          inner,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = c.onFocus,
        );
      }
    }
    if (_bracketed case final k?) {
      paintCyberdeckBrackets(canvas, d.cellRect(k).inflate(2), c.focusMark);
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
      !listEquals(old.columnLabels, columnLabels);
}

// A legend's step: a small flat cell of [color].
class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.colors,
    required this.color,
    required this.mirrored,
  });

  final CyberdeckColors colors;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(rect, Paint()..color = color)
      ..drawRect(
        rect.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = colors.fillEdge,
      );
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.colors != colors || old.color != color || old.mirrored != mirrored;
}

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

/// The picked cell in words, on a block of the focus colour.
class _Readout extends StatelessWidget {
  const _Readout({required this.words});

  final String words;

  @override
  Widget build(BuildContext context) => CyberdeckReadoutBlock(lines: [words]);
}
