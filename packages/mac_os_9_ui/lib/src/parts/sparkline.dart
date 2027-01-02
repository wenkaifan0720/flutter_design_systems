import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../grid/canvas.dart';
import '../theme/style.dart';
import '../theme/theme.dart';

/// A small line of how a number went, without axes, such as in a table.
///
/// ```dart
/// const MacOs9Sparkline(
///   data: [3, 5, 4, 7, 6, 9],
///   semanticLabel: 'Hours, from 3 to 9',
/// )
/// ```
///
/// {@category Status}
class MacOs9Sparkline extends StatelessWidget {
  /// Creates a line through [data].
  const MacOs9Sparkline({
    super.key,
    required this.data,
    this.semanticLabel,
    this.width = 96,
    this.height = 24,
    this.area = false,
    this.style,
  });

  /// The numbers, oldest first.
  final List<double> data;

  /// What a screen reader says about it. Without it, it is skipped.
  final String? semanticLabel;

  /// Its width, or null for all the room there is.
  final double? width;

  /// Its height.
  final double height;

  /// Whether the area below the line is filled.
  final bool area;

  /// How it differs from the theme's [MacOs9ThemeData.chartStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final look = MacOs9StyleOf([style, theme.chartStyle], const {});
    final line = look.foregroundColor ?? (c.isDark ? c.accent.light : c.text);
    final fill = c.isDark ? c.accent.dark : c.accent.light;
    final chart = SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: MacOs9Paint(
        painter: (canvas) {
          if (data.isEmpty) return;
          final w = canvas.width, h = canvas.height;
          final low = data.reduce(math.min), high = data.reduce(math.max);
          (int, int) at(int i) => (
            data.length < 2 ? w - 3 : 2 + (w - 5) * i ~/ (data.length - 1),
            high == low
                ? h ~/ 2
                : 2 + ((h - 5) * (high - data[i]) / (high - low)).round(),
          );
          if (area) {
            for (var i = 1; i < data.length; i++) {
              macOs9Columns(
                at(i - 1),
                at(i),
                (x, y) => canvas.rect(x, y, 1, h - y, fill),
              );
            }
          }
          for (var i = 1; i < data.length; i++) {
            macOs9Line(canvas, at(i - 1), at(i), line);
          }
          final (x, y) = at(data.length - 1);
          canvas.rect(
            x - 1,
            y - 1,
            3,
            3,
            look.foregroundColor ?? c.accent.base,
          );
        },
        child: const SizedBox.expand(),
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: chart)
        : Semantics(label: semanticLabel, image: true, child: chart);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<double>('data', data))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: 96))
      ..add(DoubleProperty('height', height, defaultValue: 24))
      ..add(FlagProperty('area', value: area, ifTrue: 'filled'))
      ..add(
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

/// Draws a line of pixels from [from] to [to], [thick] pixels high or wide.
void macOs9Line(
  MacOs9Canvas canvas,
  (int, int) from,
  (int, int) to,
  Color color, {
  int thick = 1,
}) {
  final (x0, y0) = from;
  final (x1, y1) = to;
  final dx = x1 - x0, dy = y1 - y0;
  final flat = dx.abs() >= dy.abs();
  final long = flat ? dx.abs() : dy.abs();
  final step = (flat ? dx : dy) < 0 ? -1 : 1;
  int across(int i) => long == 0 ? 0 : ((flat ? dy : dx) * i / long).round();
  // Runs of pixels in the same row, or in the same column.
  var start = 0;
  for (var i = 1; i <= long + 1; i++) {
    final side = across(start);
    if (i <= long && across(i) == side) continue;
    final at = step > 0 ? start : 1 - i;
    flat
        ? canvas.rect(x0 + at, y0 + side, i - start, thick, color)
        : canvas.rect(x0 + side, y0 + at, thick, i - start, color);
    start = i;
  }
}

/// Calls [column] with each column between two points and the height of the line
/// there.
void macOs9Columns(
  (int, int) from,
  (int, int) to,
  void Function(int x, int y) column,
) {
  final (x0, y0) = from;
  final (x1, y1) = to;
  for (var x = x0; x <= x1; x++) {
    column(x, x1 == x0 ? y1 : y0 + ((y1 - y0) * (x - x0) / (x1 - x0)).round());
  }
}
