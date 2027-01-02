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

/// A part of a [MacOs9PieChart].
///
/// {@category Status}
typedef MacOs9PieSlice = RawPieSlice;

/// The shares of a whole as slices of a disc, with their names beside it.
///
/// ```dart
/// const MacOs9PieChart(
///   semanticLabel: 'Hours by project',
///   slices: [
///     MacOs9PieSlice(label: 'Field guide', value: 18),
///     MacOs9PieSlice(label: 'Workshop', value: 9),
///   ],
/// )
/// ```
///
/// {@category Status}
class MacOs9PieChart extends StatelessWidget {
  /// Creates a disc of [slices].
  const MacOs9PieChart({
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

  /// The shares, most often the largest first.
  final List<MacOs9PieSlice> slices;

  /// What a screen reader calls the chart.
  final String semanticLabel;

  /// The width and height of the disc.
  final double size;

  /// Whether the names and shares stand beside it.
  final bool legend;

  /// Writes the values, such as with a unit.
  final MacOs9ChartValueFormat? valueFormat;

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

  /// How it differs from the theme's [MacOs9ThemeData.chartStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.chartStyle], const {});
    final words = look.text(theme.textTheme.caption).copyWith(color: c.text);
    final l = RawWidgetsLocalizations.of(context);
    final whole = slices.fold<double>(
      0,
      (sum, slice) => sum + math.max(0, slice.value),
    );
    final disc = SizedBox.square(
      dimension: size,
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
        builder: (context, details) {
          final active = details.active;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: MacOs9Paint(
                  painter: (canvas) {
                    _paint(canvas, context, details);
                    if (details.states.contains(WidgetState.focused)) {
                      macOs9Ring(
                        canvas,
                        0,
                        0,
                        math.min(canvas.width, canvas.height),
                        c.focus,
                        2,
                      );
                    }
                  },
                  child: const SizedBox.expand(),
                ),
              ),
              if (active != null)
                MacOs9Readout(
                  anchor: Rect.fromCircle(
                    center:
                        details.centre +
                        Offset.fromDirection(
                          details.slices[active].midAngle,
                          details.radius * .6,
                        ),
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
        },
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
              maxWidth: 220.0 * macOs9TimesOf(context, words),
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
                        MacOs9Swatch(i),
                        Expanded(child: Text(slice.label, style: words)),
                        SizedBox(width: grid.size(8)),
                        Text(
                          l.formatPercent(
                            whole == 0 ? 0 : math.max(0, slice.value) / whole,
                          ),
                          style: words.copyWith(fontWeight: FontWeight.w700),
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

  void _paint(
    MacOs9Canvas canvas,
    BuildContext context,
    RawPieChartDetails details,
  ) {
    final c = MacOs9Theme.of(context).colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final size = math.min(canvas.width, canvas.height);
    final parts = details.slices;
    if (parts.isEmpty || size < 6) return;
    final inner = size - 2;
    const turn = 2 * math.pi;
    int at(int x, int y) {
      final dx = x + .5 - inner / 2, dy = y + .5 - inner / 2;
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

    macOs9Disc(canvas, 0, 0, size, c.fieldText);
    final above = List<int?>.filled(inner, null);
    for (var y = 0; y < inner; y++) {
      final wide = macOs9DiscRow(inner, y);
      final from = (inner - wide) ~/ 2;
      var start = from;
      int? here;
      for (var x = from; x <= from + wide; x++) {
        final next = x == from + wide ? null : at(x, y);
        if (x < from + wide && next == here) continue;
        if (here != null) {
          macOs9SeriesRow(
            canvas,
            c,
            here,
            1 + start,
            1 + y,
            x - start,
            isLit: details.active == here,
          );
          // A line of a pixel between two slices, beside and above.
          if (next != null) canvas.rect(1 + x - 1, 1 + y, 1, 1, c.fieldText);
        }
        start = x;
        here = next;
      }
      for (var x = from; x < from + wide; x++) {
        final now = at(x, y), before = above[x];
        if (before != null && before != now) {
          canvas.rect(1 + x, 1 + y, 1, 1, c.fieldText);
        }
        above[x] = now;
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
