import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';

/// A cell of a heatmap, by its row and its column.
///
/// {@category Charts}
typedef OneHeatmapCell = RawHeatmapCell;

/// Values in rows and columns as cells in paler and stronger shades, such as
/// how busy each hour of a week is.
///
/// ```dart
/// OneHeatmap(
///   semanticLabel: 'Visits by day and hour',
///   rowLabels: const ['Mon', 'Tue', 'Wed'],
///   columnLabels: const ['9', '12', '15', '18'],
///   values: const [
///     [2, 8, 6, 3],
///     [4, 9, 7, 5],
///     [1, 6, null, 2],
///   ],
/// )
/// ```
///
/// {@category Charts}
class OneHeatmap extends StatelessWidget {
  /// A heatmap of [values], with a row for each of [rowLabels].
  const OneHeatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.cellHeight = 28,
    this.valueFormat,
    this.highlighted,
    this.showLegend = true,
    this.semanticSummary,
    this.interaction = OneChartInteraction.tapAndDrag,
    this.onActiveCellChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The values by row and then by column; null for a missing one.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// The name for a screen reader, which reads a summary of the values after
  /// it.
  final String semanticLabel;

  /// The value of the faintest colour; null takes the lowest one.
  final double? min;

  /// The value of the strongest colour; null takes the highest one.
  final double? max;

  /// The height of a row. The columns share the width.
  final double cellHeight;

  /// How the values are written.
  final OneChartValueFormat? valueFormat;

  /// The cell that has a ring while no other is chosen, such as today.
  final OneHeatmapCell? highlighted;

  /// Whether a legend below says what pale and strong colours mean.
  final bool showLegend;

  /// The summary for a screen reader; null takes one made from the values.
  final String? semanticSummary;

  /// Which touches and clicks choose a cell. The mouse over it and the arrow
  /// keys always do.
  final OneChartInteraction interaction;

  /// Called with the chosen cell, or null when none is chosen any more.
  final ValueChanged<OneHeatmapCell?>? onActiveCellChanged;

  /// Shows the values as a table. A screen reader offers it; null: it doesn't.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [OneThemeData.chartStyle]: the colour of the cells
  /// ([OneStyle.backgroundColor]) and the text around them.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).chartStyle];
    final rest = OnePart(context, layers, const {});
    final labels = oneChartLabels(rest);
    final scaler = MediaQuery.textScalerOf(context);
    final l = RawWidgetsLocalizations.of(context);
    final line = scaler.scale(labels.fontSize!) * (labels.height ?? 1.3);
    final row = math.max(cellHeight, line + 2);
    final names = RawScaleTick.widestLabel(
      [
        for (final name in rowLabels)
          RawScaleTick(value: 0, position: 0, label: name),
      ],
      style: labels,
      textScaler: scaler,
      textDirection: rest.direction,
    );
    final cells = SizedBox(
      height: values.length * row + line + 8,
      child: LayoutBuilder(
        builder: (context, box) {
          final room = math.min(names, box.maxWidth * 0.42);
          return RawHeatmap(
            values: values,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
            semanticLabel: semanticLabel,
            semanticSummary: semanticSummary,
            min: min,
            max: max,
            valueFormat: valueFormat,
            interaction: interaction,
            onActiveCellChanged: onActiveCellChanged,
            onShowTable: onShowTable,
            focusNode: focusNode,
            autofocus: autofocus,
            padding: EdgeInsetsDirectional.only(
              start: room + 10,
              bottom: line + 8,
            ),
            builder: (context, d) => _cells(
              OnePart(context, layers, d.states),
              d,
              labels,
              scaler,
              room,
              l,
            ),
          );
        },
      ),
    );
    if (!showLegend) return cells;
    var least = min ?? double.infinity, most = max ?? double.negativeInfinity;
    for (final value in values.expand((row) => row).nonNulls) {
      if (min == null) least = math.min(least, value);
      if (max == null) most = math.max(most, value);
    }
    if (least > most) return cells;
    Widget end(double value) =>
        Text(valueFormat?.format(value, l) ?? l.formatFigure(value));
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          cells,
          ExcludeSemantics(
            child: DefaultTextStyle(
              style: labels,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    end(least),
                    const SizedBox(width: 2),
                    for (var i = 0; i < 5; i++)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: _shadeOf(rest, i / 4),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(4),
                          ),
                        ),
                        child: const SizedBox.square(dimension: 14),
                      ),
                    const SizedBox(width: 2),
                    end(most),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cells(
    OnePart part,
    RawHeatmapDetails d,
    TextStyle labels,
    TextScaler scaler,
    double room,
    RawWidgetsLocalizations l,
  ) {
    final c = part.colors;
    final picked = d.active;
    final h = highlighted;
    final shown =
        picked ??
        (h != null && h.row < d.rows && h.column < d.columns ? h : null);
    final value = picked == null ? null : d.valueAt(picked);
    final at = shown == null ? null : d.valueAt(shown);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: d.size,
          painter: _CellPainter(
            details: d,
            colors: c,
            shades: [for (var i = 0; i <= 20; i++) _shadeOf(part, i / 20)],
            labels: labels,
            scaler: scaler,
            room: room,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
          ),
        ),
        if (shown != null)
          OnePickedPiece(
            key: ValueKey(shown),
            rect: d.cellRect(shown).deflate(_gap / 2).inflate(3),
            part: part,
            face: OneFace(
              fill: at == null
                  ? oneChartGround(part)
                  : _shadeOf(part, d.fractionOf(at)),
              radius: _corner + 3,
              edge: c.ink,
              edgeWidth: 2,
            ),
          ),
        // A picked cell has the line.
        if (picked == null)
          OnePlotFocus(part: part, plot: d.grid.deflate(_gap / 2)),
        if (picked != null)
          OneReadout(
            part: part,
            anchor: d.cellRect(picked),
            gap: d.activeBy == PointerDeviceKind.touch ? 40 : 8,
            title: [
              if (picked.row < rowLabels.length) rowLabels[picked.row],
              if (picked.column < columnLabels.length)
                columnLabels[picked.column],
            ].join(l.listSeparator),
            rows: [
              OneReadoutRow(
                value: value == null
                    ? '–'
                    : valueFormat?.format(value, l) ?? l.formatFigure(value),
              ),
            ],
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('rows', rowLabels.length))
      ..add(IntProperty('columns', columnLabels.length))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('cellHeight', cellHeight, defaultValue: 28.0))
      ..add(FlagProperty('showLegend', value: showLegend, ifFalse: 'no legend'))
      ..add(
        DiagnosticsProperty<OneHeatmapCell>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

const double _gap = 4, _corner = 7;

// From the grey of an empty field to the accent.
Color _shadeOf(OnePart part, double share) => Color.lerp(
  part.ground.fillColor(part.colors),
  part.look.backgroundColor ?? part.accent,
  0.1 + 0.9 * share,
)!;

class _CellPainter extends CustomPainter {
  const _CellPainter({
    required this.details,
    required this.colors,
    required this.shades,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.rowLabels,
    required this.columnLabels,
  });

  final RawHeatmapDetails details;
  final OneColors colors;
  final List<Color> shades;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final List<String> rowLabels, columnLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    for (var row = 0; row < d.rows; row++) {
      for (var column = 0; column < d.columns; column++) {
        final cell = OneHeatmapCell(row, column);
        final value = d.valueAt(cell);
        final box = RRect.fromRectAndRadius(
          d.cellRect(cell).deflate(_gap / 2),
          const Radius.circular(_corner),
        );
        if (value == null) {
          canvas.drawRRect(
            box.deflate(0.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..color = colors.rule,
          );
          continue;
        }
        canvas.drawRRect(
          box,
          Paint()..color = shades[(d.fractionOf(value) * 20).round()],
        );
      }
    }
    _names(canvas);
  }

  TextPainter _words(String label, {double maxWidth = double.infinity}) =>
      TextPainter(
        text: TextSpan(text: label, style: labels),
        textDirection: details.textDirection,
        textScaler: scaler,
        textAlign: TextAlign.end,
      )..layout(maxWidth: maxWidth);

  void _names(Canvas canvas) {
    final d = details;
    final mirrored = d.textDirection == TextDirection.rtl;
    for (var row = 0; row < math.min(d.rows, rowLabels.length); row++) {
      final words = _words(rowLabels[row], maxWidth: math.max(1, room));
      oneDrawWords(
        canvas,
        words,
        Offset(
          mirrored ? d.grid.right + 10 : d.grid.left - 10,
          d.cellRect(OneHeatmapCell(row, 0)).center.dy,
        ),
        along: mirrored ? 0 : 1,
      );
      words.dispose();
    }
    if (d.rows == 0) return;
    final columns = math.min(d.columns, columnLabels.length);
    final words = [for (var i = 0; i < columns; i++) _words(columnLabels[i])];
    final starts = [
      for (var i = 0; i < columns; i++)
        math.max(
          0.0,
          math.min(
            d.cellRect(OneHeatmapCell(0, i)).center.dx - words[i].width / 2,
            d.size.width - words[i].width,
          ),
        ),
    ];
    final step = RawScaleTick.labelStep([
      for (final (i, from) in starts.indexed) (from, from + words[i].width),
    ], gap: 6);
    for (var i = 0; i < columns; i += step) {
      words[i].paint(canvas, Offset(starts[i], d.grid.bottom + 6));
    }
    for (final w in words) {
      w.dispose();
    }
  }

  @override
  bool? hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_CellPainter old) =>
      old.details != details ||
      old.colors != colors ||
      !listEquals(old.shades, shades) ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}
