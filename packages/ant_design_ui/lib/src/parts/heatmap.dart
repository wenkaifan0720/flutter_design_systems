import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';

/// A cell of an [AntHeatmap], as the index of its row and of its column.
///
/// {@category Charts}
typedef AntHeatmapCell = RawHeatmapCell;

/// Values in rows and columns, shown as colours from pale yellow to dark blue,
/// such as the busy hours of a week.
///
/// A cell without a value is empty.
///
/// ```dart
/// AntHeatmap(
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
class AntHeatmap extends StatelessWidget {
  /// A heatmap of [values].
  const AntHeatmap({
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
    this.showLegend = false,
    this.semanticSummary,
    this.interaction = AntChartInteraction.tapAndDrag,
    this.onActiveCellChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The values, a list for each row; null for a missing one.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// The name for a screen reader.
  final String semanticLabel;

  /// The value of the palest colour; the lowest of the [values] when null.
  final double? min;

  /// The value of the darkest colour; the highest of the [values] when null.
  final double? max;

  /// The height of a row, at least that of its name.
  final double cellHeight;

  /// How a value is written; as a plain number when null.
  final AntChartValueFormat? valueFormat;

  /// The cell with a ring while none is picked, such as the one of today.
  final AntHeatmapCell? highlighted;

  /// Whether a legend above it shows what the colours stand for.
  final bool showLegend;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a cell. In a card that can be pressed, use
  /// [AntChartInteraction.dragOnly].
  final AntChartInteraction interaction;

  /// Called with the picked cell, and with null when none is picked.
  final ValueChanged<AntHeatmapCell?>? onActiveCellChanged;

  /// Called when a screen reader asks for the values as a table; null doesn't
  /// offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AntThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).chartStyle];
    final rest = AntPart(context, layers, const {});
    final labels = antChartLabels(rest);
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
              start: room + 8,
              bottom: line + 8,
            ),
            builder: (context, d) => _cells(
              AntPart(context, layers, d.states),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          ExcludeSemantics(
            child: DefaultTextStyle(
              style: labels,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 160,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 3,
                    children: [
                      const SizedBox(
                        height: 12,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RawLinearGradient(
                              begin: AlignmentDirectional.centerStart,
                              end: AlignmentDirectional.centerEnd,
                              colors: _sequence,
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [end(least), end(most)],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          cells,
        ],
      ),
    );
  }

  Widget _cells(
    AntPart part,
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
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          size: d.size,
          painter: _CellPainter(
            details: d,
            tick: c.textTertiary,
            labels: labels,
            scaler: scaler,
            room: room,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
          ),
        ),
        if (shown != null)
          Positioned.fromRect(
            rect: _pieceIn(d.cellRect(shown)).inflate(1),
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: c.text, width: 2),
                ),
              ),
            ),
          ),
        AntPlotFocus(part: part, plot: d.grid.deflate(_gap / 2)),
        if (picked != null)
          AntReadout(
            part: part,
            anchor: d.cellRect(picked),
            gap: d.activeBy == PointerDeviceKind.touch ? 40 : 8,
            title: [
              if (picked.row < rowLabels.length) rowLabels[picked.row],
              if (picked.column < columnLabels.length)
                columnLabels[picked.column],
            ].join(l.listSeparator),
            rows: [
              AntReadoutRow(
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
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('rows', values.length))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

const double _gap = 1;

// The piece in [cell], a gap from its neighbours'.
Rect _pieceIn(Rect cell) => cell.deflate(_gap / 2);

// From the least to the most.
const _sequence = [
  Color(0xFFFFFFD9),
  Color(0xFFEDF8B1),
  Color(0xFFC7E9B4),
  Color(0xFF7FCDBB),
  Color(0xFF41B6C4),
  Color(0xFF1D91C0),
  Color(0xFF225EA8),
  Color(0xFF253494),
  Color(0xFF081D58),
];

// The colour of [share] of the way.
Color _colorOf(double share) {
  final at = share.clamp(0.0, 1.0) * (_sequence.length - 1);
  final from = at.floor().clamp(0, _sequence.length - 2);
  return Color.lerp(_sequence[from], _sequence[from + 1], at - from)!;
}

class _CellPainter extends CustomPainter {
  const _CellPainter({
    required this.details,
    required this.tick,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.rowLabels,
    required this.columnLabels,
  });

  final RawHeatmapDetails details;
  final Color tick;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final List<String> rowLabels, columnLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    for (var row = 0; row < d.rows; row++) {
      for (var column = 0; column < d.columns; column++) {
        final cell = AntHeatmapCell(row, column);
        final value = d.valueAt(cell);
        if (value == null) continue;
        canvas.drawRect(
          _pieceIn(d.cellRect(cell)),
          Paint()
            ..color = _colorOf(d.fractionOf(value)).withValues(alpha: 0.95),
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
    final pen = Paint()
      ..color = tick
      ..strokeWidth = 1;
    final edge = mirrored ? d.grid.right : d.grid.left;
    for (var row = 0; row < math.min(d.rows, rowLabels.length); row++) {
      final y = d.cellRect(AntHeatmapCell(row, 0)).center.dy;
      canvas.drawLine(
        Offset(edge, y),
        Offset(edge + (mirrored ? 4 : -4), y),
        pen,
      );
      final words = _words(rowLabels[row], maxWidth: math.max(1, room));
      antDrawWords(
        canvas,
        words,
        Offset(
          mirrored ? d.grid.right + 8 : d.grid.left - 8,
          d.cellRect(AntHeatmapCell(row, 0)).center.dy,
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
            d.cellRect(AntHeatmapCell(0, i)).center.dx - words[i].width / 2,
            d.size.width - words[i].width,
          ),
        ),
    ];
    final step = RawScaleTick.labelStep([
      for (final (i, from) in starts.indexed) (from, from + words[i].width),
    ], gap: 6);
    for (var i = 0; i < columns; i += step) {
      final x = d.cellRect(AntHeatmapCell(0, i)).center.dx;
      canvas.drawLine(
        Offset(x, d.grid.bottom),
        Offset(x, d.grid.bottom + 4),
        pen,
      );
      words[i].paint(canvas, Offset(starts[i], d.grid.bottom + 8));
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
      old.tick != tick ||
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}
