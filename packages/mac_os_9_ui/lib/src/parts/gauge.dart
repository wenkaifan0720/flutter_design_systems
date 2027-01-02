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
/// MacOs9Gauge(
///   value: 31,
///   max: 40,
///   high: 36,
///   optimum: 30,
///   semanticLabel: 'Hours this week',
/// )
/// ```
///
/// {@category Status}
class MacOs9Gauge extends StatelessWidget {
  /// Creates a dial from [min] to [max].
  const MacOs9Gauge({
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
  final MacOs9ChartValueFormat? valueFormat;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// How it differs from the theme's [MacOs9ThemeData.chartStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final look = MacOs9StyleOf([style, theme.chartStyle], const {});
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
              child: MacOs9Paint(
                painter: (canvas) => _paint(canvas, context, details),
                child: const SizedBox.expand(),
              ),
            ),
            SizedBox(height: grid.size(4)),
            Text(
              valueFormat == null
                  ? l.formatPercent(details.fraction)
                  : details.valueLabel,
              style: look
                  .text(theme.textTheme.heading)
                  .copyWith(color: look.foregroundColor ?? c.text),
            ),
            if (label case final label?)
              DefaultTextStyle.merge(
                style: theme.textTheme.caption.copyWith(color: c.secondaryText),
                textAlign: TextAlign.center,
                child: label,
              ),
          ],
        ),
      ),
    );
  }

  void _paint(
    MacOs9Canvas canvas,
    BuildContext context,
    RawGaugeDetails details,
  ) {
    final c = MacOs9Theme.of(context).colors;
    final look = MacOs9StyleOf([
      style,
      MacOs9Theme.of(context).chartStyle,
    ], const {});
    final size = canvas.width, half = size ~/ 2, foot = canvas.height;
    // The face: half a disc, and a foot for the needle.
    for (var y = 0; y < foot; y++) {
      final wide = y < half ? macOs9DiscRow(size, y) : size;
      final x = (size - wide) ~/ 2;
      canvas.rect(x, y, wide, 1, c.fieldText);
      if (y == 0 || y == foot - 1) continue;
      final inner = y < half ? macOs9DiscRow(size - 2, y - 1) : size - 2;
      canvas.rect(
        (size - inner) ~/ 2,
        y,
        inner,
        1,
        look.backgroundColor ?? c.list,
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
    Color zoneAt(double share) => switch (RawMeterDetails(
      value: min + (max - min) * share,
      min: min,
      max: max,
      low: details.low,
      high: details.high,
      optimum: details.optimum,
    ).zone) {
      RawMeterZone.optimum => c.accent.base,
      RawMeterZone.suboptimal => macOs9ToneColors(c, MacOs9Tone.caution).$2,
      RawMeterZone.critical => macOs9ToneColors(c, MacOs9Tone.critical).$2,
    };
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
      macOs9Line(
        canvas,
        on(i / 10, half - 5),
        on(i / 10, half - (i.isEven ? 14 : 10)),
        c.fieldText,
      );
    }
    final needle = on(details.fraction, half - 17);
    for (final shift in const [-1, 0, 1]) {
      macOs9Line(canvas, (half + shift, half), needle, c.error);
    }
    macOs9Disc(canvas, half - 5, half - 5, 11, c.fieldText);
    macOs9Disc(canvas, half - 4, half - 4, 9, c.shades[11]);
    canvas.rect(half - 2, half - 2, 2, 2, c.shades[15]);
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}
