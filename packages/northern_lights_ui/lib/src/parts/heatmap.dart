import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';

/// A cell of a heatmap, by its row and its column.
///
/// {@category Charts}
typedef AuroraHeatmapCell = RawHeatmapCell;

/// Values in rows and columns as darker and lighter cells, such as how busy
/// each hour of a week is.
///
/// ```dart
/// AuroraHeatmap(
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
class AuroraHeatmap extends StatelessWidget {
  /// A heatmap of [values], with a row for each of [rowLabels].
  const AuroraHeatmap({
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
    this.semanticSummary,
    this.showLegend = true,
    this.interaction = AuroraChartInteraction.tapAndDrag,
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
  final AuroraChartValueFormat? valueFormat;

  /// The cell that is lit while no other is chosen, such as today.
  final AuroraHeatmapCell? highlighted;

  /// The summary for a screen reader; null takes one made from the values.
  final String? semanticSummary;

  /// Whether a legend below shows the colours, with the lowest and the highest
  /// value.
  final bool showLegend;

  /// Which touches and clicks choose a cell. The mouse over it and the arrow
  /// keys always do.
  final AuroraChartInteraction interaction;

  /// Called with the chosen cell, or null when none is chosen any more.
  final ValueChanged<AuroraHeatmapCell?>? onActiveCellChanged;

  /// Shows the values as a table. A screen reader offers it; null: it doesn't.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [AuroraThemeData.chartStyle]: the light of the chosen cell
  /// and the text around the cells.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).chartStyle];
    final rest = AuroraPart(context, layers, const {});
    final labels = auroraChartLabels(rest);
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
    // The scale's two ends, for the key; none without a value.
    final known = [for (final row in values) ...row.nonNulls];
    final least = min ?? (known.isEmpty ? null : known.reduce(math.min));
    final most = max ?? (known.isEmpty ? null : known.reduce(math.max));
    String written(double v) => valueFormat?.format(v, l) ?? l.formatFigure(v);
    final chart = SizedBox(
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
              AuroraPart(context, layers, d.states),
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
    if (!showLegend || least == null || most == null) return chart;
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chart,
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: _gap,
                children: [
                  Text(written(least), style: labels),
                  const SizedBox(width: 4),
                  for (var i = 0; i < 5; i++)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: _greyOf(rest.colors, i / 4),
                        // As round for its size as a cell is.
                        borderRadius: BorderRadius.circular(_corner / 2),
                      ),
                      child: const SizedBox.square(dimension: 14),
                    ),
                  const SizedBox(width: 4),
                  Text(written(most), style: labels),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cells(
    AuroraPart part,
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
            labels: labels,
            scaler: scaler,
            room: room,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
          ),
        ),
        if (shown != null)
          AuroraLitPiece(
            key: ValueKey(shown),
            rect: d.cellRect(shown).deflate(_gap / 2).inflate(2),
            part: part,
            // It keeps the grey of its value; what is lit is its edge.
            face: AuroraFace(
              fill:
                  part.look.backgroundColor ??
                  (at == null ? c.panel : _greyOf(c, d.fractionOf(at))),
              hairline: 0.3,
              radius: _corner + 2,
              reach: 0,
              open: part.isPlain ? 0 : 1,
              edge: part.isPlain ? c.ink : null,
            ),
          ),
        AuroraPlotFocus(part: part, plot: d.grid.deflate(_gap / 2)),
        if (picked != null)
          AuroraReadout(
            part: part,
            anchor: d.cellRect(picked),
            gap: d.activeBy == PointerDeviceKind.touch ? 40 : 8,
            title: [
              if (picked.row < rowLabels.length) rowLabels[picked.row],
              if (picked.column < columnLabels.length)
                columnLabels[picked.column],
            ].join(l.listSeparator),
            rows: [
              AuroraReadoutRow(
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
        DiagnosticsProperty<AuroraHeatmapCell>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

const double _gap = 3, _corner = 5;

Color _greyOf(AuroraColors c, double share) =>
    Color.lerp(c.bar, c.ink, 0.72 * share)!;

class _CellPainter extends CustomPainter {
  const _CellPainter({
    required this.details,
    required this.colors,
    required this.labels,
    required this.scaler,
    required this.room,
    required this.rowLabels,
    required this.columnLabels,
  });

  final RawHeatmapDetails details;
  final AuroraColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final List<String> rowLabels, columnLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    for (var row = 0; row < d.rows; row++) {
      for (var column = 0; column < d.columns; column++) {
        final cell = AuroraHeatmapCell(row, column);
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
          Paint()..color = _greyOf(colors, d.fractionOf(value)),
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
      auroraDrawWords(
        canvas,
        words,
        Offset(
          mirrored ? d.grid.right + 10 : d.grid.left - 10,
          d.cellRect(AuroraHeatmapCell(row, 0)).center.dy,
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
            d.cellRect(AuroraHeatmapCell(0, i)).center.dx - words[i].width / 2,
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
      old.labels != labels ||
      old.scaler != scaler ||
      old.room != room ||
      !listEquals(old.rowLabels, rowLabels) ||
      !listEquals(old.columnLabels, columnLabels);
}
