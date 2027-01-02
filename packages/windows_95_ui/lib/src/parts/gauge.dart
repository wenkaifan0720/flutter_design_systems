import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'bar_chart.dart';
import 'common.dart';
import 'sparkline.dart';
import 'tone.dart';

/// A number on a dial, with a needle as on a measuring instrument.
///
/// ```dart
/// Win95Gauge(
///   value: 31,
///   max: 40,
///   high: 36,
///   optimum: 30,
///   semanticLabel: 'Hours this week',
/// )
/// ```
///
/// {@category Status}
class Win95Gauge extends StatelessWidget {
  /// Creates a dial from [min] to [max].
  const Win95Gauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.size = 150,
    this.valueFormat,
    this.semanticLabel,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// The number.
  final double value;

  /// The start of the scale.
  final double min;

  /// The end of the scale.
  final double max;

  /// Below it the value is low.
  final double? low;

  /// Above it the value is high.
  final double? high;

  /// The best value. What is far from it is marked on the scale.
  final double? optimum;

  /// What the number is, below it.
  final Widget? label;

  /// The width of the dial.
  final double size;

  /// Writes the number, such as with a unit.
  final Win95ChartValueFormat? valueFormat;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How it differs from the theme's [Win95ThemeData.chartStyle].
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final look = Win95StyleOf([style, theme.chartStyle], const {});
    final l = RawWidgetsLocalizations.of(context);
    return RawGauge(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      startAngle: math.pi,
      sweepAngle: math.pi,
      valueFormat: valueFormat,
      semanticLabel: semanticLabel,
      builder: (context, details) => SizedBox(
        width: size,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: grid.size(grid.round(size) ~/ 2 + 8),
              width: size,
              child: Win95Paint(
                painter: (canvas) => _paint(canvas, context, details),
                child: const SizedBox.expand(),
              ),
            ),
            SizedBox(height: grid.size(4)),
            win95Label(
              context,
              Text(
                valueFormat == null
                    ? l.formatPercent(details.fraction)
                    : details.valueLabel,
              ),
              style: look.text(theme.textTheme.heading),
              color: look.foregroundColor ?? c.text,
            ),
            if (label case final label?)
              win95Label(
                context,
                label,
                style: theme.textTheme.caption,
                color: c.secondaryText,
                maxLines: null,
                textAlign: TextAlign.center,
                alignment: Alignment.center,
              ),
          ],
        ),
      ),
    );
  }

  void _paint(
    Win95Canvas canvas,
    BuildContext context,
    RawGaugeDetails details,
  ) {
    final c = Win95Theme.of(context).colors;
    final look = Win95StyleOf([
      style,
      Win95Theme.of(context).chartStyle,
    ], const {});
    final size = canvas.width, half = size ~/ 2, foot = canvas.height;
    // The face: half a disc, and a foot for the needle.
    for (var y = 0; y < foot; y++) {
      final wide = y < half ? win95DiscWidth(size, y) : size;
      final x = (size - wide) ~/ 2;
      // Sunk, as a field: dark from the top and light from the foot.
      canvas
        ..rect(x, y, wide, 1, y == foot - 1 ? c.light : c.shadow)
        ..rect(x + wide - 1, y, 1, 1, y * 3 < half ? c.shadow : c.light);
      if (y == 0 || y == foot - 1) continue;
      final inner = y < half ? win95DiscWidth(size - 2, y - 1) : size - 2;
      canvas.rect(
        (size - inner) ~/ 2,
        y,
        inner,
        1,
        look.backgroundColor ?? c.field,
      );
    }
    (int, int) on(double share, num radius) {
      final angle = math.pi * (1 - share);
      return (
        half + (radius * math.cos(angle)).round(),
        half - (radius * math.sin(angle)).round(),
      );
    }

    // The band of the scale, each part in the colour of how good it is.
    final RawGaugeDetails(:min, :max) = details;
    Color zoneAt(double share) => win95ZoneColor(
      c,
      RawMeterDetails(
        value: min + (max - min) * share,
        min: min,
        max: max,
        low: details.low,
        high: details.high,
        optimum: details.optimum,
      ).zone,
    );
    final steps = (math.pi * half).round() * 2;
    for (var i = 0; i <= steps; i++) {
      final share = i / steps;
      final color = zoneAt(share);
      for (var thick = 5; thick < 9; thick++) {
        final (x, y) = on(share, half - thick);
        canvas.rect(x, y, 1, 1, color);
      }
    }
    for (var i = 0; i <= 10; i++) {
      win95Line(
        canvas,
        on(i / 10, half - 5),
        on(i / 10, half - (i.isEven ? 14 : 10)),
        c.fieldText,
      );
    }
    final needle = on(details.fraction, half - 17);
    for (final shift in const [-1, 0, 1]) {
      win95Line(canvas, (half + shift, half), needle, c.error);
    }
    win95Disc(canvas, half - 5, half - 5, 11, c.face);
    win95Ring(canvas, half - 5, half - 5, 11, c.light, c.darkShadow);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 150))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
