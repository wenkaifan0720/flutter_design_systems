import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bar_chart.dart';
import 'chart_parts.dart';
import 'common.dart';

/// The place of a number in a [MacOs9Heatmap].
///
/// {@category Status}
typedef MacOs9HeatmapCell = RawHeatmapCell;

/// Numbers in rows and columns, the higher the darker, such as the hours of
/// each weekday.
///
/// ```dart
/// MacOs9Heatmap(
///   semanticLabel: 'Hours by day and person',
///   rowLabels: const ['Ana', 'Ben'],
///   columnLabels: const ['Mon', 'Tue', 'Wed'],
///   values: const [
///     [4, 6, 5],
///     [7, null, 3],
///   ],
/// )
/// ```
///
/// {@category Status}
class MacOs9Heatmap extends StatelessWidget {
  /// Creates a field for each of [values].
  const MacOs9Heatmap({
    super.key,
    required this.values,
    required this.rowLabels,
    required this.columnLabels,
    required this.semanticLabel,
    this.min,
    this.max,
    this.cellHeight = 20,
    this.legend = true,
    this.valueFormat,
    this.highlighted,
    this.semanticSummary,
    this.onActiveCellChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The numbers, row by row. Null leaves a field empty.
  final List<List<double?>> values;

  /// The names of the rows.
  final List<String> rowLabels;

  /// The names of the columns.
  final List<String> columnLabels;

  /// What a screen reader calls the chart.
  final String semanticLabel;

  /// The number of the lightest field, if it isn't the lowest.
  final double? min;

  /// The number of the darkest field, if it isn't the highest.
  final double? max;

  /// The height of a field.
  final double cellHeight;

  /// Whether the steps from light to dark stand below.
  final bool legend;

  /// Writes the values, such as with a unit.
  final MacOs9ChartValueFormat? valueFormat;

  /// A field with a line round it, such as today's.
  final MacOs9HeatmapCell? highlighted;

  /// What a screen reader says about the numbers as a whole.
  final String? semanticSummary;

  /// Called with the field under the pointer, or null.
  final ValueChanged<MacOs9HeatmapCell?>? onActiveCellChanged;

  /// Opens the numbers as a table. A screen reader offers it.
  final VoidCallback? onShowTable;

  /// The focus of the chart. The arrow keys go from field to field.
  final FocusNode? focusNode;

  /// Whether the chart takes the focus when it appears.
  final bool autofocus;

  /// How it differs from the theme's [MacOs9ThemeData.chartStyle].
  final MacOs9Style? style;

  // Six flat steps, as on a screen with few colours.
  static List<Color> _steps(MacOs9Colors c) => c.isDark
      ? [
          for (final share in const [.16, .32, .48, .64, .82, 1.0])
            Color.lerp(c.list, c.accent.base, share)!,
        ]
      : [
          for (final share in const [.18, .45])
            Color.lerp(c.list, c.accent.base, share)!,
          c.accent.base,
          c.accent.dark,
          c.accent.deep,
          c.accent.deepest,
        ];

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.chartStyle], const {});
    final words = look.text(theme.textTheme.caption).copyWith(color: c.text);
    final l = RawWidgetsLocalizations.of(context);
    final line = macOs9LineOf(context, words);
    final row = math.max(grid.round(cellHeight), line + 2);
    final names = rowLabels.fold<int>(
      0,
      (most, name) => math.max(most, macOs9WidthOf(context, name, words)),
    );
    final steps = _steps(c);
    String write(double value) =>
        valueFormat?.format(value, l) ?? l.formatFigure(value);
    final cells = SizedBox(
      height: grid.size(values.length * row + 1 + line + 4),
      child: LayoutBuilder(
        builder: (context, room) {
          final beside = math.min(names, grid.round(room.maxWidth * .4)) + 6;
          return RawHeatmap(
            values: values,
            rowLabels: rowLabels,
            columnLabels: columnLabels,
            semanticLabel: semanticLabel,
            semanticSummary: semanticSummary,
            min: min,
            max: max,
            valueFormat: valueFormat,
            onActiveCellChanged: onActiveCellChanged,
            onShowTable: onShowTable,
            focusNode: focusNode,
            autofocus: autofocus,
            padding: EdgeInsetsDirectional.only(
              start: grid.size(beside),
              bottom: grid.size(line + 5),
            ),
            builder: (context, details) =>
                _cells(context, details, words, steps, row, beside, write),
          );
        },
      ),
    );
    if (!legend) return cells;
    final all = values.expand((row) => row).nonNulls;
    if (all.isEmpty) return cells;
    final end = words.copyWith(color: c.secondaryText);
    return RawChartBounds(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: grid.size(6),
        children: [
          cells,
          ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: grid.size(6),
              children: [
                Text(write(min ?? all.reduce(math.min)), style: end),
                MacOs9Paint(
                  size: (6 * 12 + 1, 12),
                  painter: (canvas) {
                    canvas.rect(0, 0, canvas.width, 12, c.fieldText);
                    for (final (i, color) in steps.indexed) {
                      canvas.rect(1 + 12 * i, 1, 11, 10, color);
                    }
                  },
                ),
                Text(write(max ?? all.reduce(math.max)), style: end),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cells(
    BuildContext context,
    RawHeatmapDetails details,
    TextStyle words,
    List<Color> steps,
    int row,
    int beside,
    String Function(double value) write,
  ) {
    final c = MacOs9Theme.of(context).colors;
    final grid = MacOs9Grid.of(context);
    final rtl = details.textDirection == TextDirection.rtl;
    final width = (details.size.width / grid.unit + .01).floor() - beside;
    int left(int column) =>
        beside + (width - 1) * column ~/ math.max(1, details.columns);
    final active = details.active;
    final widths = [
      for (final name in columnLabels)
        grid.size(macOs9WidthOf(context, name, words)),
    ];
    final starts = [
      for (final (i, wide) in widths.indexed)
        math.max<double>(
          0,
          math.min(
            grid.size(left(i) + left(i + 1)) / 2 - wide / 2,
            details.size.width - wide,
          ),
        ),
    ];
    final step = RawScaleTick.labelStep([
      for (final (i, start) in starts.indexed) (start, start + widths[i]),
    ], gap: grid.size(4));
    void frame(MacOs9Canvas canvas, MacOs9HeatmapCell cell, Color color) {
      final x = left(cell.column), wide = left(cell.column + 1) - x + 1;
      canvas
        ..outline(x, cell.row * row, wide, row + 1, color)
        ..outline(x + 1, cell.row * row + 1, wide - 2, row - 1, color);
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: MacOs9Paint(
            painter: (canvas) {
              final rows = details.rows, high = rows * row + 1;
              canvas.rect(beside, 0, width, high, c.shades[c.isDark ? 2 : 8]);
              for (var y = 0; y < rows; y++) {
                for (var x = 0; x < details.columns; x++) {
                  final value = details.valueAt(MacOs9HeatmapCell(y, x));
                  final from = left(x) + 1;
                  canvas.rect(
                    from,
                    y * row + 1,
                    left(x + 1) - from,
                    row - 1,
                    value == null
                        ? c.list
                        : steps[(details.fractionOf(value) * steps.length)
                              .floor()
                              .clamp(0, steps.length - 1)],
                  );
                }
              }
              if (highlighted case final cell?) frame(canvas, cell, c.text);
              if (active != null) {
                frame(
                  canvas,
                  active,
                  details.states.contains(WidgetState.focused)
                      ? c.focus
                      : c.text,
                );
              } else if (details.states.contains(WidgetState.focused)) {
                macOs9FocusLines(canvas, beside, 0, width, high, c.focus);
              }
            },
            child: const SizedBox.expand(),
          ),
        ),
        for (final (i, name) in rowLabels.indexed)
          PositionedDirectional(
            start: 0,
            top: grid.size(i * row),
            width: grid.size(beside - 6),
            height: grid.size(row + 1),
            child: macOs9Label(
              Text(name),
              style: words,
              color: c.text,
              alignment: AlignmentDirectional.centerEnd,
            ),
          ),
        for (var i = 0; i < starts.length; i += step)
          Positioned(
            left: rtl ? details.size.width - starts[i] - widths[i] : starts[i],
            top: grid.size(details.rows * row + 4),
            child: Text(
              columnLabels[i],
              maxLines: 1,
              softWrap: false,
              style: words,
            ),
          ),
        if (active != null)
          MacOs9Readout(
            anchor: details.cellRect(active),
            gap: details.activeBy == PointerDeviceKind.touch ? 24 : 6,
            title: [
              if (active.row < rowLabels.length) rowLabels[active.row],
              if (active.column < columnLabels.length)
                columnLabels[active.column],
            ].join(RawWidgetsLocalizations.of(context).listSeparator),
            rows: [
              (
                null,
                null,
                switch (details.valueAt(active)) {
                  final value? => write(value),
                  null => '–',
                },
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
      ..add(DoubleProperty('cellHeight', cellHeight, defaultValue: 20))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
