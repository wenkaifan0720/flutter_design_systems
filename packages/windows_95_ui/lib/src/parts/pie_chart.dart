import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bar_chart.dart';
import 'chart_parts.dart';
import 'common.dart';

/// A part of a [Win95PieChart].
///
/// {@category Status}
typedef Win95PieSlice = RawPieSlice;

/// The shares of a whole as slices of a thick disc that lies flat, with their
/// names beside it.
///
/// ```dart
/// const Win95PieChart(
///   semanticLabel: 'Hours by project',
///   slices: [
///     Win95PieSlice(label: 'Field guide', value: 18),
///     Win95PieSlice(label: 'Workshop', value: 9),
///   ],
/// )
/// ```
///
/// {@category Status}
class Win95PieChart extends StatelessWidget {
  /// Creates a disc of [slices].
  const Win95PieChart({
    super.key,
    required this.slices,
    required this.semanticLabel,
    this.size = 140,
    this.legend = true,
    this.valueFormat,
    this.semanticSummary,
    this.onActiveSliceChanged,
    this.onShowTable,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The slices, most often the largest first.
  final List<Win95PieSlice> slices;

  /// What a screen reader calls the chart.
  final String semanticLabel;

  /// The width of the disc; it is a little more than half as high.
  final double size;

  /// Whether the names and shares stand beside it.
  final bool legend;

  /// Writes the values, such as with a unit.
  final Win95ChartValueFormat? valueFormat;

  /// What a screen reader says about the numbers as a whole.
  final String? semanticSummary;

  /// Called with the index of the slice under the pointer, or null.
  final ValueChanged<int?>? onActiveSliceChanged;

  /// Opens the numbers as a table. A screen reader offers it.
  final VoidCallback? onShowTable;

  /// The focus of the chart. The arrow keys go from slice to slice.
  final FocusNode? focusNode;

  /// Whether the chart takes the focus when it appears.
  final bool autofocus;

  /// How it differs from the theme's [Win95ThemeData.chartStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.chartStyle], const {});
    final words = look.text(theme.textTheme.caption);
    final l = RawWidgetsLocalizations.of(context);
    final whole = slices.fold<double>(
      0,
      (sum, slice) => sum + math.max(0, slice.value),
    );
    // Half as high as it is wide, as seen from the front, and as thick as a
    // tenth of that.
    final thick = math.max(5, grid.round(size) ~/ 10);
    final disc = SizedBox(
      width: size,
      height: size / 2 + grid.size(thick),
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: size,
        maxWidth: size,
        minHeight: size,
        maxHeight: size,
        child: Transform(
          transform: Matrix4.diagonal3Values(1, .5, 1),
          child: RawPieChart(
            slices: slices,
            semanticLabel: semanticLabel,
            semanticSummary: semanticSummary,
            valueFormat: valueFormat,
            motion: RawMotion.none,
            onActiveSliceChanged: onActiveSliceChanged,
            onShowTable: onShowTable,
            focusNode: focusNode,
            autofocus: autofocus,
            padding: EdgeInsets.all(grid.size(1)),
            // Undoes the slant for what is drawn, which has its own.
            builder: (context, details) => Transform(
              transform: Matrix4.diagonal3Values(1, 2, 1),
              child: _plot(context, details, thick, l),
            ),
          ),
        ),
      ),
    );
    if (!legend) return disc;
    return RawWrap(
      spacing: grid.size(20),
      runSpacing: grid.size(12),
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        disc,
        ExcludeSemantics(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 220.0 * win95TimesOf(context, words),
            ),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: grid.size(5),
                children: [
                  for (final (i, slice) in slices.indexed)
                    Row(
                      spacing: grid.size(6),
                      children: [
                        Win95Swatch(i),
                        Expanded(
                          child: win95Label(
                            context,
                            Text(slice.label),
                            style: words,
                            color: c.text,
                            maxLines: null,
                          ),
                        ),
                        SizedBox(width: grid.size(8)),
                        win95Label(
                          context,
                          Text(
                            l.formatPercent(
                              whole == 0 ? 0 : math.max(0, slice.value) / whole,
                            ),
                          ),
                          style: words.copyWith(fontWeight: FontWeight.w700),
                          color: c.text,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _plot(
    BuildContext context,
    RawPieChartDetails details,
    int thick,
    RawWidgetsLocalizations l,
  ) {
    final c = Win95Theme.of(context).colors;
    final active = details.active;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Win95Paint(
            painter: (canvas) {
              _paint(canvas, context, details, thick);
              if (details.states.contains(WidgetState.focused)) {
                win95FocusDots(
                  canvas,
                  c,
                  0,
                  0,
                  canvas.width,
                  canvas.width ~/ 2 + thick,
                );
              }
            },
            child: const SizedBox.expand(),
          ),
        ),
        if (active != null)
          Win95Readout(
            anchor: Rect.fromCircle(
              center:
                  details.centre.scale(1, .5) +
                  Offset.fromDirection(
                    details.slices[active].midAngle,
                    details.radius * .6,
                  ).scale(1, .5),
              radius: 2,
            ),
            gap: details.activeBy == PointerDeviceKind.touch ? 24 : 6,
            title: slices[active].label,
            rows: [
              (
                null,
                null,
                valueFormat?.format(slices[active].value, l) ??
                    l.formatFigure(slices[active].value),
              ),
            ],
          ),
      ],
    );
  }

  // A disc that lies on a table: its top, and below the front half its edge.
  void _paint(
    Win95Canvas canvas,
    BuildContext context,
    RawPieChartDetails details,
    int thick,
  ) {
    final c = Win95Theme.of(context).colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final parts = details.slices;
    final wide = canvas.width, high = wide ~/ 2;
    if (parts.isEmpty || wide < 8) return;
    const turn = 2 * math.pi;
    int sliceAt(int x, int y) {
      final dx = x + .5 - wide / 2, dy = 2 * y + 1 - wide / 2;
      final angle = math.atan2(dy, rtl ? -dx : dx);
      for (final (i, part) in parts.indexed) {
        final from = math.min(
          part.startAngle,
          part.startAngle + part.sweepAngle,
        );
        if ((angle - from) % turn < part.sweepAngle.abs()) return i;
      }
      return parts.length - 1;
    }

    // The first and the last row of the top in each column.
    final ends = [
      for (var x = 0; x < wide; x++)
        () {
          final across = (2 * x + 1 - wide) / wide;
          final half = high * math.sqrt(1 - across * across) / 2;
          final above = math.max(0, (high / 2 - half).round());
          return (above, high - 1 - above);
        }(),
    ];
    final line = c.isDark ? c.light : c.darkShadow;
    Color? colorAt(int x, int y) {
      final (first, last) = ends[x];
      if (y < first || y > last + thick) return null;
      final beyond = x == 0 || x == wide - 1;
      if (beyond || y == first || y == last || y == last + thick) return line;
      // Where the edge of the disc is steep, its line has more than one row.
      for (final side in [ends[x - 1], ends[x + 1]]) {
        if (y < side.$1 || y > side.$2 + thick) return line;
        if (y <= last && y > side.$2) return line;
      }
      final onTop = y < last;
      final slice = sliceAt(x, onTop ? y : last);
      if (onTop
          ? sliceAt(x - 1, y) != slice ||
                y > first + 1 && sliceAt(x, y - 1) != slice
          : sliceAt(x - 1, ends[x - 1].$2) != slice) {
        return line;
      }
      final color = win95SeriesColor(c, slice);
      if (!onTop) return Color.lerp(color, const Color(0xFF000000), .45);
      if (win95IsHatched(slice) && (x + y) % 4 == 0) return c.field;
      return slice == details.active
          ? Color.lerp(color, const Color(0xFFFFFFFF), .35)
          : color;
    }

    for (var y = 0; y < high + thick; y++) {
      var start = 0;
      Color? here;
      for (var x = 0; x <= wide; x++) {
        final next = x == wide ? null : colorAt(x, y);
        if (next == here) continue;
        if (here != null) canvas.rect(start, y, x - start, 1, here);
        start = x;
        here = next;
      }
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        IterableProperty<String>('slices', slices.map((slice) => slice.label)),
      )
      ..add(DoubleProperty('size', size, defaultValue: 140))
      ..add(FlagProperty('legend', value: legend, ifFalse: 'no legend'))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
