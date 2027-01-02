import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'common.dart';

/// How the values of a chart are written: what is before and after them, and the
/// decimals.
///
/// {@category Status}
typedef Win95ChartValueFormat = RawChartValueFormat;

/// Values of a few categories, as columns.
///
/// ```dart
/// Win95BarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: 4,
///   values: const [2.5, 3, 3.5, 4, 2.75],
///   valueFormat: const Win95ChartValueFormat(suffix: ' h'),
/// )
/// ```
///
/// {@category Status}
class Win95BarChart extends StatelessWidget {
  /// A chart of [values] over [categories].
  const Win95BarChart({
    super.key,
    required this.values,
    required this.categories,
    required this.semanticLabel,
    this.highlighted,
    this.valueFormat,
    this.height,
    this.semanticSummary,
    this.onActiveChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The values, 0 or more; null for none, such as a day to come.
  final List<double?> values;

  /// The names below the columns, one for each value.
  final List<String> categories;

  /// The name for a screen reader, which reads a summary of the values after
  /// it.
  final String semanticLabel;

  /// The index of a column in another colour, such as today's.
  final int? highlighted;

  /// How the values above the columns are written.
  final Win95ChartValueFormat? valueFormat;

  /// The height; null is 170, or 130 with a mouse.
  final double? height;

  /// The summary for a screen reader; null takes one made from the values.
  final String? semanticSummary;

  /// Called with the index of the column under the mouse, a finger or the arrow
  /// keys; null when there is none.
  final ValueChanged<int?>? onActiveChanged;

  /// Shows the values as a table. A screen reader offers it; null: it doesn't.
  final VoidCallback? onShowTable;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [Win95ThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` for the columns, and
  /// `textStyle`.
  final Win95Style? style;

  // From the edge to the columns.
  static const int _side = 8;

  // Where a name [size] pixels wide starts round [center], and how wide it is.
  static (int, int) _place(int center, int size, int width) => (
    math.max(0, math.min(center - size ~/ 2, width - size)),
    math.min(size, width),
  );

  @override
  Widget build(BuildContext context) {
    assert(
      values.length == categories.length,
      'A chart needs a value, or null, for each of its categories.',
    );
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final look = Win95StyleOf([style, theme.chartStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final line = win95LineOf(context, words);
    final foot = line + 10, head = line + 10;
    final count = categories.length;
    final l = RawWidgetsLocalizations.of(context);
    final labels = [
      for (final value in values)
        value == null
            ? null
            : (valueFormat ?? const Win95ChartValueFormat()).format(value, l),
    ];
    final bold = words.copyWith(fontWeight: FontWeight.w700);
    return SizedBox(
      height: height ?? grid.size(touched ? 170 : 130),
      child: Win95Paint(
        painter: (canvas) => canvas
          ..rect(
            0,
            0,
            canvas.width,
            canvas.height,
            look.backgroundColor ?? c.field,
          )
          ..edge(Win95Edge.field, c),
        child: RawChart(
          series: [
            RawChartSeries(
              label: semanticLabel,
              points: [
                for (final (i, value) in values.indexed)
                  RawChartPoint(i.toDouble(), value),
              ],
            ),
          ],
          semanticLabel: semanticLabel,
          semanticSummary: semanticSummary,
          xAxis: RawChartXAxis.band,
          categories: categories,
          valueFormat: valueFormat,
          motion: RawMotion.none,
          onActivePointChanged: onActiveChanged == null
              ? null
              : (point) => onActiveChanged!(point?.index),
          onShowTable: onShowTable,
          focusNode: focusNode,
          autofocus: autofocus,
          padding: EdgeInsets.fromLTRB(
            grid.size(_side),
            grid.size(head),
            grid.size(_side),
            grid.size(foot),
          ),
          builder: (context, chart) {
            final width = grid.round(chart.size.width);
            final int slot = count == 0 ? 0 : (width - 2 * _side) ~/ count;
            final bar = math.max<int>(
              2,
              slot - math.max<int>(2, slot * 2 ~/ 9),
            );
            final base = grid.round(chart.plotArea.bottom);
            int top(double value) => grid.round(chart.y.map(value));
            int left(int i) => _side + i * slot + (slot - bar) ~/ 2;
            final widths = [
              for (final label in labels)
                label == null ? 0 : win95WidthOf(context, label, words),
            ];
            final fits = widths.every((width) => width <= slot);
            final active = chart.active?.index;
            // Where the names would touch, every second or third is written.
            final names = [
              for (final (i, category) in categories.indexed)
                _place(
                  _side + i * slot + slot ~/ 2,
                  win95WidthOf(
                    context,
                    category,
                    i == highlighted ? bold : words,
                  ),
                  width,
                ),
            ];
            final step = RawScaleTick.labelStep([
              for (final (start, size) in names)
                (start.toDouble(), (start + size).toDouble()),
            ], gap: 3);
            Widget name(
              String text,
              (int, int) place,
              int y,
              TextStyle style,
            ) => PositionedDirectional(
              start: grid.size(place.$1),
              top: grid.size(y),
              width: grid.size(place.$2),
              child: win95Label(
                context,
                Text(text),
                style: style,
                color: c.fieldText,
                alignment: Alignment.center,
              ),
            );
            return ExcludeSemantics(
              child: Win95Paint(
                painter: (canvas) {
                  for (final tick in chart.yTicks) {
                    if (tick.value == 0) continue;
                    win95GridLine(
                      canvas,
                      c,
                      _side,
                      top(tick.value),
                      width - 2 * _side,
                    );
                  }
                  // A line stops beside a value.
                  for (final (i, width) in widths.indexed) {
                    if (width == 0 || !(fits || i == active)) continue;
                    final room = math.min(slot, width + 4);
                    canvas.rect(
                      _side + i * slot + (slot - room) ~/ 2,
                      top(values[i]!) - line - 2,
                      room,
                      line + 2,
                      look.backgroundColor ?? c.field,
                    );
                  }
                  for (final (i, value) in values.indexed) {
                    if (value == null || value <= 0) continue;
                    final x = left(i), y = top(value);
                    final color = i == highlighted
                        ? c.progress
                        : look.foregroundColor ?? c.column;
                    final light = Color.lerp(
                      color,
                      const Color(0xFFFFFFFF),
                      .4,
                    )!;
                    canvas
                      ..rect(x, y, bar, base - y, color)
                      ..rect(x, y, bar - 1, 1, light)
                      ..rect(x, y + 1, 1, base - y - 1, light)
                      ..rect(
                        x + bar - 1,
                        y,
                        1,
                        base - y,
                        const Color(0xFF000000),
                      );
                    if (i == active) {
                      canvas.dots(x + 2, y + 2, bar - 5, base - y - 4, light);
                    }
                  }
                  canvas.rect(_side, base, width - 2 * _side, 1, c.fieldText);
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const SizedBox.expand(),
                    for (final (i, category) in categories.indexed)
                      if (i % step == 0)
                        name(
                          category,
                          names[i],
                          base + 5,
                          i == highlighted ? bold : words,
                        ),
                    for (final (i, label) in labels.indexed)
                      if (label != null && (fits || i == active))
                        name(
                          label,
                          (_side + i * slot, slot),
                          top(values[i]!) - line - 2,
                          words,
                        ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double?>('values', values))
      ..add(IterableProperty<String>('categories', categories))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('highlighted', highlighted, defaultValue: null))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
