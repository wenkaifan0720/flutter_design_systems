import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// How the values of a chart are written: what is before and after them, and the
/// decimals.
///
/// {@category Status}
typedef MacOsXChartValueFormat = RawChartValueFormat;

/// Values of a few categories, as columns.
///
/// ```dart
/// MacOsXBarChart(
///   semanticLabel: 'Hours this week',
///   categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
///   highlighted: 4,
///   values: const [2.5, 3, 3.5, 4, 2.75],
///   valueFormat: const MacOsXChartValueFormat(suffix: ' h'),
/// )
/// ```
///
/// {@category Status}
class MacOsXBarChart extends StatelessWidget {
  /// A chart of [values] over [categories].
  const MacOsXBarChart({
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

  /// The index of a column with bold text, such as today's.
  final int? highlighted;

  /// How the values above the columns are written.
  final MacOsXChartValueFormat? valueFormat;

  /// The height; null is 170, or 140 with a mouse.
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

  /// Whether it gets the focus when it appears.
  final bool autofocus;

  /// Its style, over [MacOsXThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` for the columns, and
  /// `textStyle`.
  final MacOsXStyle? style;

  static const List<Color> _light = [
    Color(0xFFA8CCF2),
    Color(0xFF5A98E4),
    Color(0xFF7FC0FF),
  ];
  static const List<Color> _dark = [
    Color(0xFF5B8FD6),
    Color(0xFF2C5FB4),
    Color(0xFF4A86DC),
  ];

  @override
  Widget build(BuildContext context) {
    assert(
      values.length == categories.length,
      'A chart needs a value, or null, for each of its categories.',
    );
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final look = RawStyleOf([style, theme.chartStyle], const {});
    final words = theme.textTheme.caption.merge(look.textStyle);
    final line = macOsXLineOf(context, words);
    final count = categories.length;
    final l = RawWidgetsLocalizations.of(context);
    final labels = [
      for (final value in values)
        value == null
            ? null
            : (valueFormat ?? const MacOsXChartValueFormat()).format(value, l),
    ];
    final bold = words.copyWith(fontWeight: FontWeight.w700);
    final own = look.foregroundColor;
    return MacOsXPaint(
      painter: (canvas) {
        if (look.backgroundColor case final ground?) {
          canvas.rect(0, 0, canvas.size.width, canvas.size.height, ground);
        }
      },
      child: SizedBox(
        height: height ?? (touched ? 170 : 140),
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
          padding: EdgeInsets.only(top: line + 4, bottom: line + 7),
          builder: (context, chart) {
            final width = chart.size.width;
            final double slot = count == 0 ? 0 : width / count;
            final bar = (slot * .76).roundToDouble();
            final base = chart.plotArea.bottom.roundToDouble();
            double top(double value) => chart.y.map(value).roundToDouble();
            double left(int i) => (i * slot + (slot - bar) / 2).roundToDouble();
            final fits = labels.every(
              (label) =>
                  label == null || macOsXWidthOf(context, label, words) <= slot,
            );
            final active = chart.active?.index;
            // All in one size, in which the widest fits.
            final widest = categories.fold(
              1.0,
              (wide, text) =>
                  math.max(wide, macOsXWidthOf(context, text, bold)),
            );
            final size = math.min(1.0, (slot - 4) / widest);
            Widget name(String text, int i, double y, TextStyle style) =>
                PositionedDirectional(
                  start: i * slot,
                  top: y,
                  width: slot,
                  child: macOsXLabel(
                    Text(text),
                    style: style,
                    color: c.text,
                    textAlign: TextAlign.center,
                  ),
                );
            return ExcludeSemantics(
              child: MacOsXPaint(
                painter: (canvas) {
                  final colors = own == null
                      ? canvas.isDark
                            ? _dark
                            : _light
                      : [
                          Color.lerp(own, const Color(0xFFFFFFFF), .4)!,
                          own,
                          Color.lerp(own, const Color(0xFFFFFFFF), .2)!,
                        ];
                  final edge = own == null
                      ? canvas.either(
                          const Color(0xFF2B5FB0),
                          const Color(0xFF16325F),
                        )
                      : Color.lerp(own, const Color(0xFF000000), .4)!;
                  for (final (i, value) in values.indexed) {
                    if (value == null || value <= 0) continue;
                    final x = left(i), y = top(value), high = base - y;
                    canvas
                      ..rect(x, y, bar, high, edge)
                      ..blend(
                        x + 1,
                        y + 1,
                        bar - 2,
                        high - 1,
                        colors,
                        stops: const [0, .4, 1],
                        sideways: true,
                      );
                    if (i == active) {
                      canvas.ring(
                        x,
                        y,
                        bar,
                        high,
                        MacOsXRing(c.focus, radius: 1),
                      );
                    }
                  }
                  canvas.rect(0, base, width, 1, c.text.withValues(alpha: .5));
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const SizedBox.expand(),
                    for (final (i, category) in categories.indexed)
                      name(
                        category,
                        i,
                        base + 5,
                        (i == highlighted ? bold : words).apply(
                          fontSizeFactor: math.max(.5, size),
                        ),
                      ),
                    for (final (i, label) in labels.indexed)
                      if (label != null && (fits || i == active))
                        name(
                          label,
                          i,
                          math.max(0, top(values[i]!) - line - 2),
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
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
