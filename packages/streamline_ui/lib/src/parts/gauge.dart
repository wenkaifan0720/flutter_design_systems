import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/ink.dart';
import '../material/metal.dart';
import '../material/touch.dart';
import 'chart_marks.dart';
import 'common.dart';

/// A reading on an arc: a round dial behind glass in a chrome bezel, its arc
/// a slot that coloured glass fills up to the value, the reading printed in
/// the middle.
///
/// [low], [high] and [optimum] say which readings are good, as an HTML
/// `meter`'s do: the glass is teal in the good zone, brass beside it and red
/// past that. A long printed tick stands where each zone ends, and outside the
/// good one the glass is reeded, so a reading past its limit shows without
/// its colour.
///
/// ```dart
/// StreamlineGauge(
///   value: 31,
///   max: 40,
///   valueFormat: const StreamlineChartValueFormat(suffix: ' h'),
///   label: const Text('of 40 h'),
///   semanticLabel: 'Hours this week',
/// )
/// ```
///
/// {@category Charts}
class StreamlineGauge extends StatelessWidget {
  /// A gauge reading [value] between [min] and [max].
  const StreamlineGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.size = 180,
    this.semanticLabel,
    this.semanticValue,
    this.valueFormat,
  }) : assert(min < max, 'min must be less than max');

  /// The reading.
  final double value;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// Under this the reading is low.
  final double? low;

  /// Over this the reading is high.
  final double? high;

  /// The best reading; the middle when null.
  final double? optimum;

  /// What it measures, under the reading.
  final Widget? label;

  /// Its diameter. The reading is set inside the scale's ticks, smaller as
  /// the gauge is: from about 150 it is larger than the text round it.
  final double size;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// What a screen reader says for the reading.
  final String? semanticValue;

  /// How the reading is written; null: as a whole percentage of the scale,
  /// as a screen reader says it.
  final RawChartValueFormat? valueFormat;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final seated = streamlineSeated(context, StreamlineGauge);
    final words = label;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox.square(
      dimension: size,
      child: RawGauge(
        value: value,
        min: min,
        max: max,
        low: low,
        high: high,
        optimum: optimum,
        valueFormat: valueFormat,
        semanticLabel: semanticLabel,
        semanticValue: semanticValue,
        builder: (context, d) => Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: InkPaint(painter: _Dial(m, d, seated)),
              ),
            ),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: d.fraction),
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 600),
                curve: Curves.easeOut,
                builder: (context, fraction, _) =>
                    InkPaint(painter: _Fill(m, d, fraction)),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(top: size * 0.04),
                child: Center(
                  // A reading too long for the room inside the ticks is set
                  // smaller, not run over them.
                  child: SizedBox(
                    width: _Arc(size).inside * 1.64,
                    height: _Arc(size).inside * 1.16,
                    child: ExcludeSemantics(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              valueFormat == null
                                  ? RawWidgetsLocalizations.of(context)
                                        .formatPercent(d.fraction)
                                  : d.valueLabel,
                              style: m.theme.textTheme.title.copyWith(
                                color: m.colors.ink,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (words != null)
                              DefaultTextStyle.merge(
                                style: m.theme.textTheme.small.copyWith(
                                  color: m.colors.inkSoft,
                                ),
                                textAlign: TextAlign.center,
                                child: words,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 180.0));
  }
}

/// Where the parts of a gauge [size] across stand.
class _Arc {
  _Arc(this.size)
    : bezel = math.min(4.2, size * 0.03),
      slot = (size * 0.085).clamp(8.0, 18.0) {
    radius = size / 2 - bezel - math.max(5, size * 0.045) - slot / 2;
  }

  final double size;
  final double bezel;

  /// The slot's width.
  final double slot;

  /// The radius of its middle.
  late final double radius;

  /// How far the glass stands inside the slot.
  static const double lip = 1.8;

  double get ticks => radius - slot / 2 - 4;

  /// The radius of the room inside the ticks.
  double get inside => math.max(0, ticks - size * 0.05 - 2);

  Offset get centre => Offset(size / 2, size / 2);

  Rect get ring => Rect.fromCircle(center: centre, radius: radius);
}

/// The dial: its window, its slot and its printed ticks. It does not change
/// with the reading.
class _Dial extends CustomPainter {
  _Dial(this.m, this.d, this.seated);

  final Metal m;
  final RawGaugeDetails d;
  final bool seated;

  @override
  void paint(Canvas c, Size s) {
    final arc = _Arc(s.width);
    chartDial(c, m, Offset.zero & s, arc.bezel, PV.rest, seated);
    arcSlot(c, m, arc.ring, arc.slot, start: d.startAngle, sweep: d.sweepAngle);
    for (final (from, to) in _poor(d)) {
      arcReeds(
        c,
        arc.ring,
        arc.slot - 2 * _Arc.lip,
        slotGround(m),
        start: d.angleOf(from),
        sweep: d.angleOf(to) - d.angleOf(from),
      );
    }
    _ticks(c, arc);
  }

  void _ticks(Canvas c, _Arc arc) {
    final long = arc.size * 0.05;
    void tick(double angle, double length, double width, Color color) =>
        c.drawLine(
          arc.centre + RawGaugeDetails.offsetOf(angle, arc.ticks),
          arc.centre + RawGaugeDetails.offsetOf(angle, arc.ticks - length),
          Paint()
            ..strokeWidth = width
            ..color = color,
        );
    final zones = {if (d.low > d.min) d.low, if (d.high < d.max) d.high};
    for (final t in d.ticks) {
      if (!zones.contains(t.value)) {
        tick(t.position, long * 0.6, 1.2, m.colors.inkSoft);
      }
    }
    for (final v in zones) {
      tick(d.angleOf(v), long, 2.4, m.colors.ink);
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Dial old) =>
      old.m != m ||
      old.seated != seated ||
      old.d.startAngle != d.startAngle ||
      old.d.sweepAngle != d.sweepAngle ||
      old.d.min != d.min ||
      old.d.max != d.max ||
      old.d.low != d.low ||
      old.d.high != d.high ||
      !listEquals(old.d.ticks, d.ticks);
}

// The stretches of the scale outside its good zone.
List<(double, double)> _poor(RawGaugeDetails d) {
  final (from, to) = d.optimum < d.low
      ? (d.min, d.low)
      : d.optimum > d.high
      ? (d.high, d.max)
      : (d.low, d.high);
  return [if (from > d.min) (d.min, from), if (to < d.max) (to, d.max)];
}

/// The glass in the slot, lit from behind, up to [fraction] of the scale. At
/// the least value there is none: the slot stands empty.
class _Fill extends CustomPainter {
  _Fill(this.m, this.d, this.fraction);

  final Metal m;
  final RawGaugeDetails d;
  final double fraction;

  @override
  void paint(Canvas c, Size s) {
    if (fraction <= 0) return;
    final arc = _Arc(s.width);
    final glass = switch (d.zone) {
      RawMeterZone.optimum => seriesGlass(m, 0),
      RawMeterZone.suboptimal => seriesGlass(m, 1),
      RawMeterZone.critical => alarmGlass(m),
    };
    glassArc(
      c,
      m,
      arc.ring,
      arc.slot - 2 * _Arc.lip,
      glass,
      start: d.startAngle,
      sweep: d.sweepAngle * fraction,
      glow: m.night ? 0.5 : 0.28,
      cap: StrokeCap.round,
    );
    for (final (from, to) in _poor(d)) {
      final start = d.angleOf(from), sweep = d.angleOf(to) - start;
      arcReeds(
        c,
        arc.ring,
        arc.slot - 2 * _Arc.lip,
        glass,
        start: start,
        sweep: sweep,
        shown: (d.startAngle + d.sweepAngle * fraction - start) / sweep,
      );
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_Fill old) =>
      old.m != m ||
      old.fraction != fraction ||
      old.d.zone != d.zone ||
      old.d.low != d.low ||
      old.d.high != d.high ||
      old.d.startAngle != d.startAngle ||
      old.d.sweepAngle != d.sweepAngle;
}
