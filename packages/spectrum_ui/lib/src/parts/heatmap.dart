import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';

/// A cell of a [SpectrumHeatmap], as its row and its column.
///
/// {@category Charts}
typedef SpectrumHeatmapCell = RawHeatmapCell;

/// A chart that shows each value of a table as a colour, such as hours by days.
///
/// A pointer, a finger or the arrow keys show one value.
///
/// ```dart
/// SpectrumHeatmap(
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
class SpectrumHeatmap extends StatelessWidget {
  /// A chart of [values].
  const SpectrumHeatmap({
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
    this.interaction = SpectrumChartInteraction.tapAndDrag,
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

  /// The value of the weakest colour; the lowest value when null.
  final double? min;

  /// The value of the strongest colour; the highest value when null.
  final double? max;

  /// The height of a row, at least that of its name.
  final double cellHeight;

  /// How a value is written; as a plain number when null.
  final SpectrumChartValueFormat? valueFormat;

  /// The cell with a ring while none is picked, such as the one of today.
  final SpectrumHeatmapCell? highlighted;

  /// Whether the colours are explained under the chart.
  final bool showLegend;

  /// A sentence about the values, for a screen reader; when null, one is made
  /// from them.
  final String? semanticSummary;

  /// Which gestures pick a cell. In a card that can be pressed, use
  /// [SpectrumChartInteraction.dragOnly].
  final SpectrumChartInteraction interaction;

  /// Called with the picked cell, and with null when none is picked.
  final ValueChanged<SpectrumHeatmapCell?>? onActiveCellChanged;

  /// Called when a screen reader asks for the values as a table; null doesn't
  /// offer it.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.chartStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).chartStyle];
    final rest = SpectrumPart(context, layers, const {});
    final labels = spectrumChartLabels(rest);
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
              SpectrumPart(context, layers, d.states),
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
                  spacing: _gap,
                  children: [
                    end(least),
                    const SizedBox(width: 4),
                    for (var i = 0; i < 5; i++)
                      SizedBox.square(
                        dimension: 14,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _colorOf(rest.colors, i / 4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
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
    SpectrumPart part,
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
            colors: c,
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
                  border: Border.all(color: c.heading, width: 2),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        SpectrumPlotFocus(part: part, plot: d.grid.deflate(_gap / 2)),
        if (picked != null)
          SpectrumReadout(
            part: part,
            anchor: d.cellRect(picked),
            gap: d.activeBy == PointerDeviceKind.touch ? 40 : 8,
            title: [
              if (picked.row < rowLabels.length) rowLabels[picked.row],
              if (picked.column < columnLabels.length)
                columnLabels[picked.column],
            ].join(l.listSeparator),
            rows: [
              SpectrumReadoutRow(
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
        DiagnosticsProperty<SpectrumHeatmapCell>(
          'highlighted',
          highlighted,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

const double _gap = 2;

// The piece in [cell], a gap from its neighbours'.
Rect _pieceIn(Rect cell) => cell.deflate(_gap / 2);

// From the least to the most: Spectrum's sequence of blues and greens.
const _sequence = [
  Color(0xFFEAFFF1),
  Color(0xFFA7E3D7),
  Color(0xFF6CC5C0),
  Color(0xFF44A2B1),
  Color(0xFF2880A0),
  Color(0xFF215D8B),
  Color(0xFF1C3B77),
  Color(0xFF1A1662),
];

// The colour of [share] of the way. The least is nearest to the page: on a dark
// one the sequence runs the other way.
Color _colorOf(SpectrumColors c, double share) {
  final at = (c.isDark ? 1 - share : share) * (_sequence.length - 1);
  final from = at.floor().clamp(0, _sequence.length - 2);
  return Color.lerp(_sequence[from], _sequence[from + 1], at - from)!;
}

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
  final SpectrumColors colors;
  final TextStyle labels;
  final TextScaler scaler;
  final double room;
  final List<String> rowLabels, columnLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    for (var row = 0; row < d.rows; row++) {
      for (var column = 0; column < d.columns; column++) {
        final cell = SpectrumHeatmapCell(row, column);
        final value = d.valueAt(cell);
        final piece = RRect.fromRectAndRadius(
          _pieceIn(d.cellRect(cell)),
          const Radius.circular(4),
        );
        if (value == null) {
          canvas.drawRRect(
            piece.deflate(0.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1
              ..color = colors.gray[200],
          );
          continue;
        }
        canvas.drawRRect(
          piece,
          Paint()..color = _colorOf(colors, d.fractionOf(value)),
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
      spectrumDrawWords(
        canvas,
        words,
        Offset(
          mirrored ? d.grid.right + 10 : d.grid.left - 10,
          d.cellRect(SpectrumHeatmapCell(row, 0)).center.dy,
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
            d.cellRect(SpectrumHeatmapCell(0, i)).center.dx -
                words[i].width / 2,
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
