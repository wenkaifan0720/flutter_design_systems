/// Frosted's heatmap: [FrostedHeatmap], values in a grid of glass.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartInteraction, RawChartValueFormat, RawHeatmapCell;

/// Values in a grid of rows by columns (hours by days, weeks by months),
/// drawn in Frosted's glass: each cell a rounded piece of the glass's well
/// in a hairline ring, filled with iris at one of five strengths under the
/// tube's sheen (on a scale that crosses zero, the values under it in
/// coral). A missing value is the bare well. The rows' names float at the
/// start, the columns' under the grid; a legend of the five strengths sits
/// under it.
///
/// A mouse picks the cell under it, a finger scrubs, a tap holds; the
/// picked cell fills in full with a glow and a ring of the page round it,
/// and a pane of glass reads it. The keyboard (one tab stop): the arrows
/// move a cell at a time past empty ones, Home and End to a row's ends
/// (with Control the grid's), Escape lets go; Frosted's focus clears the
/// frost and lights the rim while the keys are on it. A screen reader
/// hears [semanticLabel] and the grid in a sentence, or the picked cell;
/// "Show data table" calls [onShowTable].
///
/// {@category Charts}
///
/// In a card that opens on a tap, give [interaction]
/// [RawChartInteraction.dragOnly] so the tap reaches the card.
///
/// ```dart
/// FrostedHeatmap(semanticLabel: 'Glasses by hour', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['8 AM', '12 PM', '4 PM'], values: const [[1, 3, 2], [0, 4, null]])
/// ```
class FrostedHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const FrostedHeatmap({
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
    final t = FrostedTheme.pageOf(context);
    final c = t;
    final type = t.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = type.labelMedium.copyWith(
      color: t.colorScheme.textSecondary,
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
    const inset = FrostedSpacing.s12;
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
        start: inset + widest(rowLabels) + FrostedSpacing.s8,
        top: inset + FrostedSpacing.s4,
        end: inset + FrostedSpacing.s4,
        bottom: inset + line + FrostedSpacing.s8,
      ),
      builder: (context, d) {
        final a = d.active;
        final at = d.activeRect;
        return FrostedFocusRing(
          // Frosted's focus: the frost clears and the rim lights while the
          // keys are on the chart.
          shown: d.states.contains(WidgetState.focused),
          radius: FrostedCorners.r12,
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
          const SizedBox(height: FrostedSpacing.s8),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: FrostedSpacing.s8,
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
        ? d.grid.right + FrostedSpacing.s8
        : d.grid.left - FrostedSpacing.s8 - words.width;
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
  final every = math.max(1, ((widest + FrostedSpacing.s8) / pitch).ceil());
  final order = [for (var i = 0; i < names.length; i += every) i];
  var lastEdge = double.negativeInfinity;
  for (final col in rtl ? order.reversed : order) {
    final words = names[col];
    final rect = d.cellRect(RawHeatmapCell(0, col));
    final left = (rect.center.dx - words.width / 2)
        .clamp(0.0, math.max(0.0, d.size.width - words.width))
        .toDouble();
    if (left >= lastEdge + FrostedSpacing.s8) {
      words.paint(canvas, Offset(left, d.grid.bottom + FrostedSpacing.s4));
      lastEdge = left + words.width;
    }
  }
  for (final words in names) {
    words.dispose();
  }
}

// The strength of [value] on a scale from [lo] to [hi]: one of five, of
// iris, or of coral under zero on a scale that crosses it.
(FrostedHue, double) _step(
  FrostedThemeData t,
  double value,
  double lo,
  double hi,
) {
  // From .3, so the faintest still stands off the bare well.
  double five(double f) => 0.3 + 0.7 * (f.clamp(0.0, 1.0) * 4).round() / 4;
  if (lo < 0 && hi > 0) {
    return value < 0
        ? (t.hues.coral, five(value / lo))
        : (t.hues.iris, five(value / hi));
  }
  return (t.hues.iris, five(hi <= lo ? 1 : (value - lo) / (hi - lo)));
}

// The legend's colour of [value]: its hue at its strength.
Color _stepColor(FrostedThemeData t, double value, double lo, double hi) {
  final (hue, strength) = _step(t, value, lo, hi);
  return hue.a.withValues(alpha: hue.a.a * strength);
}

// A piece of glass of [box]: the ring, the well, and [hue] at [strength]
// under the tube's sheen.
void _glassCell(
  Canvas canvas,
  RRect box,
  FrostedThemeData t,
  FrostedHue? hue,
  double strength,
) {
  canvas
    ..drawRRect(
      box.inflate(FrostedChromeMetrics.outline),
      Paint()..color = t.sheens.tubeRing,
    )
    ..drawRRect(box, Paint()..color = t.glass.track);
  if (hue == null) return;
  final rect = box.outerRect;
  canvas
    ..drawRRect(
      box,
      Paint()
        ..shader = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [
          hue.b.withValues(alpha: hue.b.a * strength),
          hue.a.withValues(alpha: hue.a.a * strength),
        ]),
    )
    ..save()
    ..clipRRect(box)
    ..drawRect(
      Rect.fromLTRB(
        rect.left,
        rect.top,
        rect.right,
        rect.top + rect.height * 0.6,
      ),
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          Offset(rect.center.dx, rect.top + rect.height * 0.6),
          [
            t.sheens.tubeSheen.withValues(
              alpha: t.sheens.tubeSheen.a * strength,
            ),
            t.sheens.tubeSheen.withValues(alpha: 0),
          ],
        ),
    )
    ..restore();
}

// The cells, the picked one lit with its glow and ring, and the labels.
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
  final FrostedThemeData colors;
  final TextStyle labels;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final t = colors;
    const gap = 4.0;
    final (lo, hi) = (d.min, d.max);
    RRect piece(RawHeatmapCell cell) => RRect.fromRectAndRadius(
      d.cellRect(cell).deflate(gap / 2),
      const Radius.circular(FrostedCorners.r6),
    );
    for (var r = 0; r < d.rows; r++) {
      for (var col = 0; col < d.columns; col++) {
        final cell = RawHeatmapCell(r, col);
        final v = d.valueAt(cell);
        if (v == null) {
          _glassCell(canvas, piece(cell), t, null, 0);
          continue;
        }
        final (hue, strength) = _step(t, v, lo, hi);
        _glassCell(canvas, piece(cell), t, hue, strength);
      }
    }
    if (d.active case final a? when d.valueAt(a) != null) {
      final box = piece(a);
      final (hue, _) = _step(t, d.valueAt(a)!, lo, hi);
      canvas
        ..drawRRect(
          box.inflate(5),
          Paint()
            ..color = hue.a.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        )
        ..drawRRect(box.inflate(2.5), Paint()..color = t.charts.endRing);
      _glassCell(canvas, box, t, hue, 1);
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

// A legend's step: a piece of the glass at its strength.
class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.colors,
    required this.color,
    required this.mirrored,
  });

  final FrostedThemeData colors;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(FrostedCorners.r2 * 2),
    );
    canvas
      ..drawRRect(box, Paint()..color = colors.glass.track)
      ..drawRRect(box, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.colors != colors || old.color != color || old.mirrored != mirrored;
}

// The readout's pane: a small sheet of glass over the chart.
Widget _pane(FrostedThemeData t, Widget child) => IgnorePointer(
  child: FrostedGlass(
    material: FrostedMaterial.pane,
    radius: BorderRadius.circular(FrostedCorners.r12),
    edge: t.glass.edge,
    sheen: t.glass.rim,
    padding: const EdgeInsets.symmetric(
      horizontal: FrostedSpacing.s12,
      vertical: FrostedSpacing.s8,
    ),
    child: child,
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

/// The picked cell in words, on a pane of glass.
class _Readout extends StatelessWidget {
  const _Readout({required this.words});

  final String words;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    return _pane(
      t,
      Text(
        words,
        style: t.textTheme.labelMedium.copyWith(
          color: t.colorScheme.textPrimary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
