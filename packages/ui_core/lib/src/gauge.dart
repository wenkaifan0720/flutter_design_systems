/// A gauge: a value shown on an arc.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'chart_scale.dart';
import 'internal/decimal.dart' show heldBetween;
import 'internal/slider_track.dart';
import 'localizations.dart';
import 'progress.dart';

/// What a [RawGauge]'s builder gets to draw it: what a [RawMeter]'s gets, and
/// the angles of the arc.
///
/// Angles are in radians, as on a [Canvas]: 0 is at the right, and they grow
/// clockwise.
///
/// {@category Data display}
@immutable
class RawGaugeDetails extends RawMeterDetails {
  /// Made by the gauge.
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

  /// The angle where the arc starts, at [min].
  final double startAngle;

  /// How far the arc goes to [max]. Negative when it goes anticlockwise, as in
  /// right-to-left text.
  final double sweepAngle;

  /// The ticks of the scale, each with its angle ([RawScaleTick.position]) and
  /// its label.
  final List<RawScaleTick> ticks;

  /// The value as text.
  final String valueLabel;

  /// The angle of [v], which is limited to the scale.
  double angleOf(double v) =>
      startAngle + sweepAngle * rawSliderFraction(v.clamp(min, max), min, max);

  /// The angle of the value, for a needle.
  double get valueAngle => angleOf(value);

  /// The point at [angle] and [radius] from the centre. Add it to the position
  /// of the centre.
  static Offset offsetOf(double angle, double radius) =>
      Offset(math.cos(angle) * radius, math.sin(angle) * radius);
}

/// Builds a [RawGauge].
///
/// {@category Data display}
typedef RawGaugeBuilder = Widget Function(
  BuildContext context,
  RawGaugeDetails details,
);

/// Shows a [value] on an arc, such as a speed or a score. [builder] draws it
/// from the angles and ticks it gets.
///
/// The arc goes from the lower left over the top to the lower right. For
/// another one set [startAngle] and [sweepAngle]; a half circle has `math.pi`
/// for both. [low], [high] and [optimum] say which values are good, as in a
/// [RawMeter].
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
  /// A gauge at [value], on a scale from [min] to [max].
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

  /// The value, which is limited to [min] and [max].
  final double value;

  /// Builds the gauge.
  final RawGaugeBuilder builder;

  /// The start of the scale.
  final double min;

  /// The end of the scale.
  final double max;

  /// Where the low part of the scale ends; null is [min].
  final double? low;

  /// Where the high part of the scale starts; null is [max].
  final double? high;

  /// The best value ([RawMeter.optimum]); null is the middle of the scale.
  final double? optimum;

  /// The angle where the arc starts, in radians clockwise from the right; at
  /// the lower left by default.
  final double startAngle;

  /// How far the arc goes, in radians clockwise; three quarters of a circle by
  /// default.
  final double sweepAngle;

  /// Whether the arc is mirrored in right-to-left text.
  final bool matchTextDirection;

  /// About how many ticks the scale has.
  final int tickCount;

  /// How the value and the ticks are written, such as "72 km/h". Null writes
  /// plain numbers, and a screen reader hears a percentage.
  final RawChartValueFormat? valueFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader hears as the value; null uses [valueFormat], or else
  /// the percentage of the scale.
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
    final held = heldBetween(value, min, max);
    final written = format?.format(held, l) ?? l.formatFigure(held);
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
