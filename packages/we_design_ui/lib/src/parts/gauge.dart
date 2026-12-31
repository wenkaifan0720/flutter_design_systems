import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'charts.dart';
import 'common.dart';

/// A value on an arc, such as a speed.
///
/// With [low] or [high] the colour shows whether the value is good.
///
/// ```dart
/// WeGauge(
///   value: 0.72,
///   semanticLabel: 'Storage',
///   label: const Text('of 512 GB'),
/// )
/// ```
///
/// {@category Charts}
class WeGauge extends StatelessWidget {
  /// A gauge for [value].
  const WeGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.size = 168,
    this.valueFormat,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : child = null,
       _isDial = false,
       assert(min < max, 'min is not under max');

  /// A whole ring that is filled up to [value], around [child], such as for a
  /// timer.
  ///
  /// To set a value, use a [WeDialPicker].
  const WeGauge.dial({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.child,
    this.size = 320,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : low = null,
       high = null,
       optimum = null,
       label = null,
       valueFormat = null,
       _isDial = true,
       assert(min < max, 'min is not under max');

  /// The value; outside [min] and [max] it is shown at the end.
  final double value;

  /// The lowest value of the scale.
  final double min;

  /// The highest value of the scale.
  final double max;

  /// Below this the value is low; null for no such limit.
  final double? low;

  /// Above this the value is high; null for no such limit.
  final double? high;

  /// The best value. It decides whether low or high is good; the middle when
  /// null.
  final double? optimum;

  /// What is in the middle of a dial.
  final Widget? child;

  final bool _isDial;

  /// What is below the value.
  final Widget? label;

  /// The width.
  final double size;

  /// How the value is written; when null, as a percentage of the scale.
  final WeChartValueFormat? valueFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader, when the shown text isn't enough.
  final String? semanticValue;

  /// Its style, over [WeThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the ring while the value is
  /// good, `foregroundColor` and `textStyle`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).chartStyle,
    ], const {});
    final c = part.colors;
    final text = part.type;
    final l = RawWidgetsLocalizations.of(context);
    final words = label;
    final still = rawReduceMotionOf(context);
    // The ring is open at the bottom, and no room is kept there.
    // Where the parent sets another size it stays round, in the middle.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: size,
        height: _isDial ? size : size * _tall,
        child: RawGauge(
          value: value,
          min: min,
          max: max,
          low: low,
          high: high,
          optimum: optimum,
          startAngle: _isDial ? -math.pi / 2 : 3 * math.pi / 4,
          sweepAngle: _isDial ? 2 * math.pi : 3 * math.pi / 2,
          valueFormat: valueFormat,
          semanticLabel: semanticLabel,
          semanticValue: semanticValue,
          builder: (context, d) => Stack(
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: d.fraction),
                  duration: still ? Duration.zero : weSlow,
                  curve: weEase,
                  builder: (context, fraction, _) => CustomPaint(
                    painter: _ArcPainter(
                      fraction: fraction,
                      low: d.lowFraction,
                      high: d.highFraction,
                      // A clock turns the same way in every language.
                      start: _isDial
                          ? -math.pi / 2
                          : d.sweepAngle < 0
                          ? math.pi - d.startAngle
                          : d.startAngle,
                      sweep: d.sweepAngle.abs(),
                      mirrored: !_isDial && d.sweepAngle < 0,
                      colors: c,
                      value: weZoneInk(part, d.zone),
                      dial: _isDial,
                    ),
                  ),
                ),
              ),
              if (_isDial)
                Positioned.fill(
                  child: Center(
                    child: SizedBox(
                      width: size * 0.46,
                      child: Center(heightFactor: 1, child: child),
                    ),
                  ),
                )
              else
                Positioned.fill(
                  bottom: null,
                  child: SizedBox(
                    height: size,
                    child: ExcludeSemantics(
                      child: Center(
                        child: SizedBox.square(
                          dimension: size * 0.6,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  valueFormat == null
                                      ? l.formatPercent(d.fraction)
                                      : d.valueLabel,
                                  style: part.text(
                                    (size < 144 ? text.title : text.figure)
                                        .copyWith(
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                    part.ink(
                                      d.zone == RawMeterZone.critical
                                          ? c.danger
                                          : c.ink,
                                    ),
                                  ),
                                ),
                                if (words != null)
                                  DefaultTextStyle(
                                    style: part.text(
                                      text.secondary,
                                      part.ink(c.inkMuted),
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
      ..add(DoubleProperty('size', size, defaultValue: 168.0))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The colour of a value in [zone].
Color weZoneInk(WePart part, RawMeterZone zone) => switch (zone) {
  RawMeterZone.optimum => part.look.backgroundColor ?? part.colors.accent,
  RawMeterZone.suboptimal => part.colors.warning,
  RawMeterZone.critical => part.colors.danger,
};

// How high a gauge is for its width.
const double _tall = 0.88;

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.fraction,
    required this.low,
    required this.high,
    required this.start,
    required this.sweep,
    required this.mirrored,
    required this.colors,
    required this.value,
    required this.dial,
  });

  final double fraction, start, sweep;
  final double? low, high;
  final bool mirrored;
  final WeColors colors;
  final Color value;

  // Whether it is a whole ring.
  final bool dial;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final centre = Offset(size.width / 2, size.width / 2);
    final wide = dial ? 2.0 : math.max(4.0, size.width * 0.05);
    final radius = size.width / 2 - math.max(wide / 2, dial ? 4 : 0);
    final ring = Rect.fromCircle(center: centre, radius: radius);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = wide
      ..color = colors.line;
    canvas.drawArc(ring, start, sweep, false, pen);
    final at = start + sweep * fraction;
    if (fraction > 0) {
      canvas.drawArc(ring, start, sweep * fraction, false, pen..color = value);
    }
    if (dial) {
      canvas.drawCircle(
        centre + Offset(math.cos(at), math.sin(at)) * radius,
        4,
        Paint()..color = value,
      );
      return;
    }
    // A dot where the reading begins to be low or high.
    for (final mark in [?low, ?high]) {
      final angle = start + sweep * mark;
      canvas.drawCircle(
        centre + Offset(math.cos(angle), math.sin(angle)) * (radius - wide - 2),
        1.5,
        Paint()..color = colors.inkFaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.fraction != fraction ||
      old.low != low ||
      old.high != high ||
      old.start != start ||
      old.sweep != sweep ||
      old.mirrored != mirrored ||
      old.colors != colors ||
      old.value != value ||
      old.dial != dial;
}
