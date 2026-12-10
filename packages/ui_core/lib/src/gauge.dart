/// A gauge, headless: a meter's reading on an arc, its angles and ticks
/// worked out for the design system to draw.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'chart_scale.dart';
import 'internal/slider_track.dart';
import 'localizations.dart';
import 'progress.dart';

/// What a [RawGauge]'s builder draws from: a [RawMeterDetails] with the
/// arc's angles, its ticks and the reading written.
///
/// Angles are in radians as a [Canvas] takes them: 0 at three o'clock,
/// growing clockwise.
///
/// {@category Data display}
@immutable
class RawGaugeDetails extends RawMeterDetails {
  /// A gauge's details; the gauge makes them.
  const RawGaugeDetails({
    required super.value,
    required super.min,
    required super.max,
    required super.low,
    required super.high,
    required super.optimum,
    required this.startAngle,
    required this.sweepAngle,
    required this.ticks,
    required this.valueLabel,
  });

  /// Where the arc starts: the scale's least value.
  final double startAngle;

  /// How far the arc runs to the greatest value: positive clockwise,
  /// negative when it runs the other way (mirrored right to left).
  final double sweepAngle;

  /// The scale's ticks, each at its angle ([RawScaleTick.position]) and
  /// labelled.
  final List<RawScaleTick> ticks;

  /// The reading, written as the gauge's format writes it.
  final String valueLabel;

  /// The angle of [v] on the arc, held between the scale's ends.
  double angleOf(double v) =>
      startAngle + sweepAngle * rawSliderFraction(v.clamp(min, max), min, max);

  /// The angle of the reading: where a needle points.
  double get valueAngle => angleOf(value);

  /// The point at [angle], [radius] from the centre: a tick's or a needle's
  /// end, before the centre is added.
  static Offset offsetOf(double angle, double radius) =>
      Offset(math.cos(angle) * radius, math.sin(angle) * radius);
}

/// Draws a [RawGauge] from its details.
///
/// {@category Data display}
typedef RawGaugeBuilder = Widget Function(
  BuildContext context,
  RawGaugeDetails details,
);

/// A reading on an arc: a speedometer, a dial, a score ring. It is a
/// [RawMeter] (the reading held between [min] and [max], the [low] and
/// [high] marks, the zone the reading is in) whose builder also gets the
/// arc's angles and ticks.
///
/// ## Anatomy
///
/// [builder] draws the track, the zones' bands, the ticks, the needle or the
/// filled arc and the reading from the [RawGaugeDetails]. The arc runs from
/// [startAngle] through [sweepAngle] (from the lower left round the top to
/// the lower right by default; a half circle is `startAngle: math.pi,
/// sweepAngle: math.pi`). With [matchTextDirection] (the default) it runs
/// from the reading start, the other way right to left, as a progress bar
/// fills.
///
/// ## Screen reader
///
/// As a [RawMeter]: one node with [semanticLabel] and the reading, as
/// [valueFormat] writes it ("72 km/h"), else as a whole percentage of the
/// scale; [semanticValue] overrides it. Nothing the builder paints is read.
///
/// The arc follows Carbon's gauge chart and Fluent's gauge; the zones are an
/// HTML meter's.
///
/// ```dart
/// RawGauge(
///   value: 72,
///   max: 120,
///   high: 100,
///   semanticLabel: 'Speed',
///   valueFormat: const RawChartValueFormat(suffix: ' km/h'),
///   builder: (context, details) => Text(details.valueLabel),
/// )
/// ```
///
/// {@category Data display}
class RawGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
  const RawGauge({
    super.key,
    required this.value,
    required this.builder,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.startAngle = 3 * math.pi / 4,
    this.sweepAngle = 3 * math.pi / 2,
    this.matchTextDirection = true,
    this.tickCount = 5,
    this.valueFormat,
    this.semanticLabel,
    this.semanticValue,
  }) : assert(min <= max, 'min passes max');

  /// The reading, from [min] to [max] (held between them).
  final double value;

  /// Draws the gauge.
  final RawGaugeBuilder builder;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// Where the low part of the scale ends; null: [min].
  final double? low;

  /// Where the high part of the scale starts; null: [max].
  final double? high;

  /// The best reading ([RawMeter.optimum]); null: the middle.
  final double? optimum;

  /// Where the arc starts, in radians from three o'clock, clockwise, as
  /// drawn left to right. Defaults to the lower left (135°).
  final double startAngle;

  /// How far the arc runs, in radians, clockwise as drawn left to right.
  /// Defaults to three quarters of a turn (270°).
  final double sweepAngle;

  /// Whether the arc runs from the reading start, mirrored right to left.
  /// True by default.
  final bool matchTextDirection;

  /// About how many ticks the scale has.
  final int tickCount;

  /// How the reading and the ticks are written ("72 km/h"); null: the
  /// reader's numbers, and a screen reader hears a percentage.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader hears as its reading; null: [valueFormat]'s text,
  /// else a whole percentage of the scale.
  final String? semanticValue;

  @override
  Widget build(BuildContext context) {
    final l = RawWidgetsLocalizations.of(context);
    final mirrored =
        matchTextDirection &&
        Directionality.maybeOf(context) == TextDirection.rtl;
    final start = mirrored ? math.pi - startAngle : startAngle;
    final sweep = mirrored ? -sweepAngle : sweepAngle;
    final format = valueFormat;
    final held = value.clamp(min, max);
    final written = format?.format(held, l) ?? l.formatDecimal(held);
    final scale = RawLinearScale(
      min: min,
      max: max,
      start: start,
      end: start + sweep,
    );
    final raw = scale.ticks(l, count: tickCount);
    final ticks = format?.labelTicks(raw, l) ?? raw;
    return RawMeter(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      semanticLabel: semanticLabel,
      semanticValue: semanticValue ?? (format == null ? null : written),
      builder: (context, m) => builder(
        context,
        RawGaugeDetails(
          value: m.value,
          min: m.min,
          max: m.max,
          low: m.low,
          high: m.high,
          optimum: m.optimum,
          startAngle: start,
          sweepAngle: sweep,
          ticks: ticks,
          valueLabel: written,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(ObjectFlagProperty<RawGaugeBuilder>.has('builder', builder))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(
        DoubleProperty('startAngle', startAngle, defaultValue: 3 * math.pi / 4),
      )
      ..add(
        DoubleProperty('sweepAngle', sweepAngle, defaultValue: 3 * math.pi / 2),
      )
      ..add(
        FlagProperty(
          'matchTextDirection',
          value: matchTextDirection,
          ifFalse: 'same arc right to left',
          defaultValue: true,
        ),
      )
      ..add(IntProperty('tickCount', tickCount, defaultValue: 5))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null));
  }
}
