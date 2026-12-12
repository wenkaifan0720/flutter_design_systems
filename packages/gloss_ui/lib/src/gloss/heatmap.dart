/// Gloss's heatmap: [GlossHeatmap], a grid of values as tiles of gel.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/chart_gels.dart';
import 'parts/corners.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartInteraction, RawChartValueFormat, RawHeatmapCell;

/// A grid of values (hours by weekdays, days by weeks) as small tiles of
/// gel in a shallow well, each a step of jade from pale to full as its
/// value rises (from lagoon blue through pale to jade when the scale runs
/// either side of zero), a cell with no value a socket pressed into the
/// well. The [rowLabels] stand at the reading start, the [columnLabels]
/// under the grid (as many as fit side by side), and a legend of five steps
/// from [min] to [max] under them.
///
/// A mouse shows the cell under it and the tooltip's smoke capsule reads it
/// ("Mon, 9 AM: 4"); a tap holds a cell, a finger scrubs a row, and the
/// picked tile swells, lit by the jade glow. The keyboard (one tab stop)
/// moves a cell at a time past empty ones, Home and End to the row's ends
/// (with Control, the grid's), Escape lets go; while it is on the heatmap
/// the well is edged in the focus jade and lit from its foot. A screen
/// reader hears [semanticLabel] and the data in a sentence, or the picked
/// cell; "Show data table" calls [onShowTable]. Colour is never the only
/// channel: the readout and the table say each value.
///
/// In a card that opens on a tap, give [interaction]
/// [RawChartInteraction.dragOnly] so the tap reaches the card.
///
/// ```dart
/// GlossHeatmap(semanticLabel: 'Glasses by hour', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['8 AM', '12 PM', '4 PM'], values: const [[1, 3, 2], [0, 4, null]])
/// ```
class GlossHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const GlossHeatmap({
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
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = type.caption.copyWith(
      color: c.textSecondary,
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
    const inset = GlossSpacing.small;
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
        start: inset + widest(rowLabels) + GlossSpacing.small,
        top: inset + GlossSpacing.tight,
        end: inset + GlossSpacing.tight,
        bottom: inset + line + GlossSpacing.small,
      ),
      builder: (context, d) {
        final a = d.active;
        final at = d.activeRect;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GlossSurface(decoration: glossChartTray(theme, d.states)),
            ),
            CustomPaint(
              size: d.size,
              painter: _HeatPainter(
                details: d,
                colors: c,
                labels: labels,
                scaler: scaler,
                rowLabels: rowLabels,
                columnLabels: columnLabels,
                corner: glossCorner(theme, RawCorner.small),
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
          const SizedBox(height: GlossSpacing.small),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: GlossSpacing.small,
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
        ? d.grid.right + GlossSpacing.small
        : d.grid.left - GlossSpacing.small - words.width;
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
  final every = math.max(1, ((widest + GlossSpacing.small) / pitch).ceil());
  final order = [for (var i = 0; i < names.length; i += every) i];
  var lastEdge = double.negativeInfinity;
  for (final col in rtl ? order.reversed : order) {
    final words = names[col];
    final rect = d.cellRect(RawHeatmapCell(0, col));
    final left = (rect.center.dx - words.width / 2)
        .clamp(0.0, math.max(0.0, d.size.width - words.width))
        .toDouble();
    if (left >= lastEdge + GlossSpacing.small) {
      words.paint(canvas, Offset(left, d.grid.bottom + GlossSpacing.tight));
      lastEdge = left + words.width;
    }
  }
  for (final words in names) {
    words.dispose();
  }
}

/// The gel of [value] between [lo] and [hi]: a step of jade from pale to
/// full, or, when the scale runs either side of zero, from lagoon blue
/// through pale to jade.
Color _stepColor(GlossColors c, double value, double lo, double hi) {
  final pale = Color.lerp(c.well, c.jade, 0.14)!;
  if (lo < 0 && hi > 0) {
    return value < 0
        ? Color.lerp(pale, glossSeriesGels(c)[1], value / lo)!
        : Color.lerp(pale, c.jade, value / hi)!;
  }
  final f = hi <= lo ? 1.0 : ((value - lo) / (hi - lo)).clamp(0.0, 1.0);
  return Color.lerp(pale, c.jade, f)!;
}

// The cells and the labels.
class _HeatPainter extends CustomPainter {
  _HeatPainter({
    required this.details,
    required this.colors,
    required this.labels,
    required this.scaler,
    required this.rowLabels,
    required this.columnLabels,
    required this.corner,
  });

  final RawHeatmapDetails details;
  final GlossColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    // Each cell a tile 3 in from its neighbours, its corners the theme's
    // small step (at most a quarter of its side).
    const gap = 3.0;
    void tile(Rect rect, GlossSurfaceDecoration face) => paintGlossSurface(
      canvas,
      rect,
      face,
      brightness: c.brightness,
      textDirection: d.textDirection,
    );
    double round(Rect rect) => math.min(corner, rect.shortestSide / 4);
    for (var r = 0; r < d.rows; r++) {
      for (var col = 0; col < d.columns; col++) {
        final cell = RawHeatmapCell(r, col);
        if (cell == d.active) continue;
        final rect = d.cellRect(cell).deflate(gap / 2);
        if (rect.isEmpty) continue;
        final v = d.valueAt(cell);
        tile(
          rect,
          v == null
              ? GlossSurfaceDecoration.well(
                  c,
                  radius: round(rect),
                ).copyWith(lift: -0.7)
              : glossGelOf(_stepColor(c, v, d.min, d.max), radius: round(rect)),
        );
      }
    }
    if (d.active case final a?) {
      final v = d.valueAt(a);
      if (v != null) {
        // The picked tile swells a step, lit by the jade glow.
        final rect = d.cellRect(a).inflate(1);
        tile(
          rect,
          glossGelOf(_stepColor(c, v, d.min, d.max), radius: round(rect)),
        );
        paintGlossHalo(
          canvas,
          glossOutline(rect, round(rect)),
          c.jadeGlow,
          brightness: c.brightness,
        );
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
      old.corner != corner;
}

// A legend's step: a small tile of [color]'s gel.
class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.colors,
    required this.color,
    required this.mirrored,
  });

  final GlossColors colors;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) => paintGlossSurface(
    canvas,
    Offset.zero & size,
    glossGelOf(color, radius: size.shortestSide / 4),
    brightness: colors.brightness,
    textDirection: mirrored ? TextDirection.rtl : TextDirection.ltr,
  );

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

/// The picked cell in words, on the tooltip's smoke capsule.
class _Readout extends StatelessWidget {
  const _Readout({required this.words});

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final smoke = glossReadoutSmoke(theme);
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: GlossSurface(
          decoration: smoke,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GlossSpacing.medium,
              vertical: GlossSpacing.small - 2,
            ),
            child: Text(
              words,
              style: theme.textTheme.caption.copyWith(
                color: smoke.foreground,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
