/// Civic's heatmap: [CivicHeatmap], amounts in a grid of cells.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/chart_look.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartInteraction, RawChartValueFormat, RawHeatmapCell;

/// Amounts in a grid of rows by columns (hours by days, weeks by months),
/// set plainly: each a square cell in a step of the action colour from its
/// tint, its figure printed in it where there is room, so the colour is
/// never alone. On a scale that crosses zero the amounts under it step
/// toward the error colour. A missing amount is an empty cell on the page,
/// edged in a hairline. The rows' names stand at the start, the columns'
/// under the grid in sentence case; a legend of five steps sits under it.
///
/// A mouse picks the cell under it, a finger scrubs, a tap holds; the
/// picked cell takes a 4-pixel rule in the text colour and its figure in
/// bold, and Civic's card reads it. The keyboard (one tab stop): the arrows
/// move a cell at a time past empty ones, Home and End to a row's ends
/// (with Control the grid's), Escape lets go; while the keys are on it the
/// grid stands in Civic's focus, the yellow ring round a text-coloured
/// edge. A screen reader hears [semanticLabel] and the grid in a sentence,
/// or the picked cell; "Show data table" calls [onShowTable].
///
/// In a card that opens on a tap, give [interaction]
/// [RawChartInteraction.dragOnly] so the tap reaches the card.
///
/// ```dart
/// CivicHeatmap(semanticLabel: 'Glasses by hour', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['8 AM', '12 PM', '4 PM'], values: const [[1, 3, 2], [0, 4, null]])
/// ```
class CivicHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const CivicHeatmap({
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
    final t = context.civicTheme;
    final c = t;
    final type = context.civicText;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = type.bodySmall.copyWith(
      color: t.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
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
    const inset = CivicSpacing.s4;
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
        start: inset + widest(rowLabels) + CivicSpacing.s8,
        top: inset + CivicSpacing.s4,
        end: inset + CivicSpacing.s4,
        bottom: inset + line + CivicSpacing.s8,
      ),
      builder: (context, d) {
        final a = d.active;
        final at = d.activeRect;
        return CivicChartFocus(
          focused: d.states.contains(WidgetState.focused),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: d.size,
                painter: _HeatPainter(
                  details: d,
                  colors: c,
                  labels: labels,
                  scaler: scaler,
                  rowLabels: rowLabels,
                  columnLabels: columnLabels,
                  write: written,
                  figures: type.bodySmall.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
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
          const SizedBox(height: CivicSpacing.s8),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CivicSpacing.s8,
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
  // Every row's name when their letters fit, else every second (third, ...).
  final rows = [
    for (var r = 0; r < d.rows && r < rowLabels.length; r++)
      _label(rowLabels[r], labels, d.textDirection, scaler),
  ];
  final rowPitch = d.cellRect(const RawHeatmapCell(0, 0)).height;
  final letters = scaler.scale(labels.fontSize!);
  final everyRow = rowPitch <= 0 ? 1 : math.max(1, (letters / rowPitch).ceil());
  for (final (r, words) in rows.indexed) {
    if (r % everyRow != 0) {
      words.dispose();
      continue;
    }
    final rect = d.cellRect(RawHeatmapCell(r, 0));
    final x = rtl
        ? d.grid.right + CivicSpacing.s8
        : d.grid.left - CivicSpacing.s8 - words.width;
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
  final every = math.max(1, ((widest + CivicSpacing.s8) / pitch).ceil());
  final order = [for (var i = 0; i < names.length; i += every) i];
  var lastEdge = double.negativeInfinity;
  for (final col in rtl ? order.reversed : order) {
    final words = names[col];
    final rect = d.cellRect(RawHeatmapCell(0, col));
    final left = (rect.center.dx - words.width / 2)
        .clamp(0.0, math.max(0.0, d.size.width - words.width))
        .toDouble();
    if (left >= lastEdge + CivicSpacing.s8) {
      words.paint(canvas, Offset(left, d.grid.bottom + CivicSpacing.s4));
      lastEdge = left + words.width;
    }
  }
  for (final words in names) {
    words.dispose();
  }
}

// The colour of [value] on a scale from [lo] to [hi]: a step of the action
// colour from its tint, or toward the error colour under zero on a scale
// that crosses it.
Color _stepColor(CivicThemeData t, double value, double lo, double hi) {
  if (lo < 0 && hi > 0) {
    return value < 0
        ? Color.lerp(t.secondaryFill, t.danger, 0.15 + 0.85 * value / lo)!
        : Color.lerp(t.secondaryFill, t.action, 0.15 + 0.85 * value / hi)!;
  }
  final f = hi <= lo ? 1.0 : ((value - lo) / (hi - lo)).clamp(0.0, 1.0);
  return Color.lerp(t.secondaryFill, t.action, 0.15 + 0.85 * f)!;
}

// Of the text colour and the page's, the one that reads better on [fill];
// where neither reaches 4.5 to 1, as on the middle steps by night, white or
// black, one of which always does.
Color _inkOn(CivicThemeData t, Color fill) {
  Color better(Color a, Color b) =>
      RawPalette.contrastRatio(a, fill) >= RawPalette.contrastRatio(b, fill)
      ? a
      : b;
  final own = better(t.textPrimary, t.background);
  return RawPalette.contrastRatio(own, fill) >= 4.5
      ? own
      : better(const Color(0xFFFFFFFF), const Color(0xFF000000));
}

// The cells with their figures, the picked one's rule, and the labels.
class _HeatPainter extends CustomPainter {
  _HeatPainter({
    required this.details,
    required this.colors,
    required this.labels,
    required this.scaler,
    required this.rowLabels,
    required this.columnLabels,
    required this.write,
    required this.figures,
  });

  final RawHeatmapDetails details;
  final CivicThemeData colors;
  final TextStyle labels;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;
  final String Function(double) write;
  final TextStyle figures;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final t = colors;
    const gap = 2.0;
    final (lo, hi) = (d.min, d.max);
    // The figures stand in the cells when the widest fits one.
    final cell0 = d.cellRect(const RawHeatmapCell(0, 0)).deflate(gap / 2);
    var fits = true;
    for (var r = 0; r < d.rows && fits; r++) {
      for (var col = 0; col < d.columns && fits; col++) {
        final v = d.valueAt(RawHeatmapCell(r, col));
        if (v == null) continue;
        final p = civicChartTextPainter(
          write(v),
          figures.copyWith(fontWeight: FontWeight.w700),
          scaler,
          d.textDirection,
        );
        fits =
            p.width <= cell0.width - CivicSpacing.s8 &&
            p.height <= cell0.height - CivicSpacing.s4;
        p.dispose();
      }
    }
    for (var r = 0; r < d.rows; r++) {
      for (var col = 0; col < d.columns; col++) {
        final cell = RawHeatmapCell(r, col);
        final box = d.cellRect(cell).deflate(gap / 2);
        final v = d.valueAt(cell);
        if (v == null) {
          canvas.drawRect(
            box.deflate(0.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = t.rule,
          );
          continue;
        }
        final fill = _stepColor(t, v, lo, hi);
        final picked = cell == d.active;
        canvas.drawRect(box, Paint()..color = fill);
        if (picked) {
          canvas.drawRect(
            box.deflate(2),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..color = t.textPrimary,
          );
        }
        if (fits) {
          final p = civicChartTextPainter(
            write(v),
            figures.copyWith(
              color: _inkOn(t, fill),
              fontWeight: picked ? FontWeight.w700 : null,
            ),
            scaler,
            d.textDirection,
          );
          p
            ..paint(canvas, box.center - Offset(p.width / 2, p.height / 2))
            ..dispose();
        }
      }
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
      old.write != write ||
      old.figures != figures;
}

// A legend's step: a square of it.
class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.colors,
    required this.color,
    required this.mirrored,
  });

  final CivicThemeData colors;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Offset.zero & size, Paint()..color = color);

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.colors != colors || old.color != color || old.mirrored != mirrored;
}

// Civic's readout card: the page's white, a small corner and a soft shadow,
// as its charts' readout.
ShapeDecoration _card(CivicThemeData t) => ShapeDecoration(
  color: t.background,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(t.shapeScheme.corners.small),
  ),
  shadows: [
    BoxShadow(
      color: const Color(0x40000000),
      blurRadius: t.isDark ? 6 : 4,
      offset: const Offset(0, 2),
    ),
  ],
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

/// The picked cell in words, on Civic's card.
class _Readout extends StatelessWidget {
  const _Readout({required this.words});

  final String words;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return DecoratedBox(
      decoration: _card(t),
      child: Padding(
        padding: const EdgeInsets.all(CivicSpacing.s12),
        child: Text(
          words,
          style: context.civicText.bodySmall.copyWith(color: t.textPrimary),
        ),
      ),
    );
  }
}
