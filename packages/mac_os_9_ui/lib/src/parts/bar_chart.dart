import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'list.dart';

/// How the values of a chart are written: what is before and after them, and the
/// decimals.
///
/// {@category Status}
typedef MacOs9ChartValueFormat = RawChartValueFormat;

/// Values of a few categories, as columns in flat colours with a black line.
///
/// ```dart
/// MacOs9BarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: 4,
///   values: const [2.5, 3, 3.5, 4, 2.75],
///   valueFormat: const MacOs9ChartValueFormat(suffix: ' h'),
/// )
/// ```
///
/// {@category Status}
class MacOs9BarChart extends StatelessWidget {
  /// A chart of [values] over [categories].
  const MacOs9BarChart({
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
  final MacOs9ChartValueFormat? valueFormat;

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

  /// Its style, over [MacOs9ThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` for the columns, and
  /// `textStyle`.
  final MacOs9Style? style;

  // From the edge to the columns.
  static const int _side = 8;

  @override
  Widget build(BuildContext context) {
    assert(
      values.length == categories.length,
      'A chart needs a value, or null, for each of its categories.',
    );
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final look = MacOs9StyleOf([style, theme.chartStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final line = macOs9LineOf(context, words);
    final foot = line + 10, head = line + 10;
    final count = categories.length;
    final l = RawWidgetsLocalizations.of(context);
    final labels = [
      for (final value in values)
        value == null
            ? null
            : (valueFormat ?? const MacOs9ChartValueFormat()).format(value, l),
    ];
    final bold = words.copyWith(fontWeight: FontWeight.w700);
    return SizedBox(
      height: height ?? grid.size(touched ? 170 : 130),
      child: MacOs9Paint(
        painter: (canvas) =>
            macOs9ListFrame(canvas, c, ground: look.backgroundColor ?? c.list),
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
            final fits = labels.every(
              (label) =>
                  label == null || macOs9WidthOf(context, label, words) <= slot,
            );
            final active = chart.active?.index;
            // Where the names have no room, every second or third is there.
            final widest = [
              for (final category in categories)
                macOs9WidthOf(context, category, bold),
            ].fold(0, math.max);
            final every = slot == 0 ? 1 : math.max(1, (widest + 3) ~/ slot + 1);
            Widget name(
              String text,
              int i,
              int y,
              TextStyle style, {
              int slots = 1,
            }) => PositionedDirectional(
              start: grid.size(_side + i * slot - (slots - 1) * slot ~/ 2),
              top: grid.size(y),
              width: grid.size(slots * slot),
              child: macOs9Label(
                Text(text),
                style: style,
                color: c.fieldText,
                alignment: Alignment.center,
              ),
            );
            return ExcludeSemantics(
              child: MacOs9Paint(
                painter: (canvas) {
                  for (final tick in chart.yTicks) {
                    if (tick.value == 0) continue;
                    canvas.rect(
                      _side,
                      top(tick.value),
                      width - 2 * _side,
                      1,
                      c.shades[c.isDark ? 11 : 12],
                    );
                  }
                  // No line goes through a value.
                  for (final (i, label) in labels.indexed) {
                    if (label == null || !fits && i != active) continue;
                    final wide = macOs9WidthOf(context, label, words) + 4;
                    canvas.rect(
                      _side + i * slot + (slot - wide) ~/ 2,
                      top(values[i]!) - line - 2,
                      wide,
                      line,
                      look.backgroundColor ?? c.list,
                    );
                  }
                  for (final (i, value) in values.indexed) {
                    if (value == null || value <= 0) continue;
                    final x = left(i), y = top(value);
                    final color = i == highlighted
                        ? c.accent.base
                        : look.foregroundColor ?? c.shades[c.isDark ? 15 : 11];
                    canvas
                      ..rect(x, y, bar, base - y, c.shades[0])
                      ..rect(x + 1, y + 1, bar - 2, base - y - 1, color);
                    // The one under the pointer is filled with a pattern.
                    if (i != active) continue;
                    final dark = Color.lerp(color, c.shades[0], .35)!;
                    for (var line = y + 2; line < base; line += 2) {
                      canvas.rect(x + 1, line, bar - 2, 1, dark);
                    }
                  }
                  canvas.rect(_side, base, width - 2 * _side, 1, c.fieldText);
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const SizedBox.expand(),
                    for (final (i, category) in categories.indexed)
                      if (i % every == 0)
                        name(
                          category,
                          i,
                          base + 5,
                          i == highlighted ? bold : words,
                          slots: every,
                        ),
                    for (final (i, label) in labels.indexed)
                      if (label != null && (fits || i == active))
                        name(label, i, top(values[i]!) - line - 2, words),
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
