/// Appliance's heatmap: [ApplianceHeatmap], values in a grid of lit segments behind a display's glass.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/window.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartInteraction, RawChartValueFormat, RawHeatmapCell;

/// Values in a grid of rows by columns (hours by days, weeks by months), as
/// an energy monitor's display shows them: behind the window's glass (a pale
/// LCD by day, smoked glass at night), a recessed slot to each cell, lit in
/// the display's figure colour at one of five strengths (on a scale that
/// crosses zero, the values under it lit in the ready lamp's green). A
/// missing value is an unlit slot. The rows' names stand at the start and
/// the columns' under the grid, printed faint on the glass; a legend of the
/// five strengths sits on the panel under it.
///
/// A mouse picks the cell under it, a finger scrubs, a tap holds; the
/// picked cell lights in the display's signal, the only signal on the
/// glass, and a small pane of the glass reads it. The keyboard (one tab
/// stop): the arrows move a cell at a time past empty ones, Home and End to
/// a row's ends (with Control the grid's), Escape lets go; the window's
/// focus backlight shows while the keys are on it. A screen reader hears
/// [semanticLabel] and the grid in a sentence, or the picked cell; "Show
/// data table" calls [onShowTable].
///
/// {@category Charts}
///
/// In a card that opens on a tap, give [interaction]
/// [RawChartInteraction.dragOnly] so the tap reaches the card.
///
/// ```dart
/// ApplianceHeatmap(semanticLabel: 'Glasses by hour', rowLabels: const ['Mon', 'Tue'], columnLabels: const ['8 AM', '12 PM', '4 PM'], values: const [[1, 3, 2], [0, 4, null]])
/// ```
class ApplianceHeatmap extends StatelessWidget {
  /// A heatmap of [values], a list per row.
  const ApplianceHeatmap({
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
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final direction = Directionality.of(context);
    final labels = type.legend.copyWith(
      color: applianceDisplayFaint(c, 0.6),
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
    const inset = ApplianceSpacing.medium;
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
        start: inset + widest(rowLabels) + ApplianceSpacing.small,
        top: inset + ApplianceSpacing.tight,
        end: inset + ApplianceSpacing.tight,
        bottom: inset + line + ApplianceSpacing.small,
      ),
      builder: (context, d) {
        final a = d.active;
        final at = d.activeRect;
        return applianceGlass(
          theme,
          // The window's focus backlight while the keys are on the chart.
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
          const SizedBox(height: ApplianceSpacing.small),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ApplianceSpacing.small,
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
        ? d.grid.right + ApplianceSpacing.small
        : d.grid.left - ApplianceSpacing.small - words.width;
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
  final every = math.max(1, ((widest + ApplianceSpacing.small) / pitch).ceil());
  final order = [for (var i = 0; i < names.length; i += every) i];
  var lastEdge = double.negativeInfinity;
  for (final col in rtl ? order.reversed : order) {
    final words = names[col];
    final rect = d.cellRect(RawHeatmapCell(0, col));
    final left = (rect.center.dx - words.width / 2)
        .clamp(0.0, math.max(0.0, d.size.width - words.width))
        .toDouble();
    if (left >= lastEdge + ApplianceSpacing.small) {
      words.paint(canvas, Offset(left, d.grid.bottom + ApplianceSpacing.tight));
      lastEdge = left + words.width;
    }
  }
  for (final words in names) {
    words.dispose();
  }
}

// The light of [value] on a scale from [lo] to [hi]: the display's figure
// colour at one of five strengths, or the ready lamp's under zero on a
// scale that crosses it.
Color _stepColor(ApplianceColors c, double value, double lo, double hi) {
  Color step(Color light, double f) =>
      light.withValues(alpha: ((f.clamp(0.0, 1.0) * 4).round() + 1) / 5);
  if (lo < 0 && hi > 0) {
    return value < 0
        ? step(c.ready, value / lo)
        : step(c.onDisplay, value / hi);
  }
  return step(c.onDisplay, hi <= lo ? 1 : (value - lo) / (hi - lo));
}

// The slots, their lit segments, the picked one in the signal, and the
// labels.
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
  final ApplianceColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final List<String> rowLabels;
  final List<String> columnLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    const gap = 3.0;
    final (lo, hi) = (d.min, d.max);
    final slot = Paint()..color = applianceDisplaySlot(c);
    for (var r = 0; r < d.rows; r++) {
      for (var col = 0; col < d.columns; col++) {
        final cell = RawHeatmapCell(r, col);
        final box = RRect.fromRectAndRadius(
          d.cellRect(cell).deflate(gap / 2),
          const Radius.circular(2),
        );
        canvas.drawRRect(box, slot);
        final v = d.valueAt(cell);
        if (v == null) continue;
        final picked = d.active == cell;
        canvas.drawRRect(
          box,
          Paint()..color = picked ? c.displaySignal : _stepColor(c, v, lo, hi),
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
      !listEquals(old.columnLabels, columnLabels);
}

// A legend's step: a lit segment of it on the panel, in its slot.
class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.colors,
    required this.color,
    required this.mirrored,
  });

  final ApplianceColors colors;
  final Color color;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(2),
    );
    canvas
      ..drawRRect(box, Paint()..color = colors.display)
      ..drawRRect(box, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.colors != colors || old.color != color || old.mirrored != mirrored;
}

// The readout's pane: a small pane of the glass, lit a shade.
Widget _pane(ApplianceThemeData theme, Widget child) {
  final c = theme.colors;
  return IgnorePointer(
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ApplianceSpacing.small,
        vertical: ApplianceSpacing.tight,
      ),
      decoration: BoxDecoration(
        color: applianceDisplaySlot(c),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: c.onDisplay.withValues(alpha: 0.18)),
      ),
      child: applianceWindowFigures(theme, child),
    ),
  );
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

/// The picked cell in words, on a pane of the glass.
class _Readout extends StatelessWidget {
  const _Readout({required this.words});

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return _pane(
      theme,
      Text(
        words,
        style: theme.textTheme.secondary.copyWith(
          color: theme.colors.onDisplay,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
