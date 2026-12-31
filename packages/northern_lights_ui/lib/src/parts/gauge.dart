import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/arc.dart';
import '../light/lights.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'charts.dart';
import 'common.dart';

/// A value on a round scale, such as a load or a score.
///
/// With [low], [high] and [optimum], the colour says whether the value is good.
///
/// ```dart
/// AuroraGauge(
///   value: 0.72,
///   semanticLabel: 'Storage',
///   label: const Text('of 512 GB'),
/// )
/// ```
///
/// {@category Charts}
class AuroraGauge extends StatelessWidget {
  /// A gauge with [value] between [min] and [max].
  const AuroraGauge({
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
  }) : assert(min < max, 'min is not under max');

  /// The value.
  final double value;

  /// The lowest value of the scale.
  final double min;

  /// The highest value of the scale.
  final double max;

  /// A value below this is low.
  final double? low;

  /// A value above this is high.
  final double? high;

  /// The best value. It decides whether low or high values are good.
  final double? optimum;

  /// What is below the value.
  final Widget? label;

  /// Its width.
  final double size;

  /// How the value is written; null writes it in percent of the scale.
  final AuroraChartValueFormat? valueFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader; null reads the one that is shown.
  final String? semanticValue;

  /// Its style, over [AuroraThemeData.chartStyle]: the light at the end of the
  /// value and the text.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).chartStyle,
    ], const {});
    final c = part.colors;
    final text = part.theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    final words = label;
    final still = rawReduceMotionOf(context);
    // The ring is open at the bottom, and no room is kept there.
    // Where the parent sets another size it stays round, in the middle.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: size,
        height: size * _tall,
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
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: d.fraction),
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  builder: (context, fraction, _) => CustomPaint(
                    painter: _ArcPainter(
                      fraction: fraction,
                      low: d.lowFraction,
                      high: d.highFraction,
                      start: d.sweepAngle < 0
                          ? math.pi - d.startAngle
                          : d.startAngle,
                      sweep: d.sweepAngle.abs(),
                      mirrored: d.sweepAngle < 0,
                      colors: c,
                      value: auroraZoneInk(part, d.zone),
                      lights: part.theme.lights,
                      light: d.zone == RawMeterZone.optimum
                          ? part.effects.light!.clamp(0.0, 1.0)
                          : 0,
                    ),
                  ),
                ),
              ),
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
                                  (size < 144 ? text.title : text.headline)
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
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The colour of a value in [zone], which is grey while the value is good.
Color auroraZoneInk(AuroraPart part, RawMeterZone zone) => switch (zone) {
  RawMeterZone.optimum =>
    part.look.backgroundColor ??
        (part.isPlain ? part.colors.ink : part.colors.value),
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
    required this.lights,
    required this.light,
  });

  final double fraction, start, sweep, light;
  final double? low, high;
  final bool mirrored;
  final AuroraColors colors;
  final Color value;
  final AuroraLights lights;

  static const double _wide = 7;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final centre = Offset(size.width / 2, size.width / 2);
    final radius = (size.width - _wide) / 2;
    // The ring is cut where the reading begins to be low or high.
    final cuts = [
      for (final at in [?low, ?high])
        if (at > 0.001 && at < 0.999) start + sweep * at,
    ];
    if (cuts.isEmpty) {
      _ring(canvas, centre, radius);
      return;
    }
    canvas.saveLayer(Offset.zero & size, Paint());
    _ring(canvas, centre, radius);
    final cut = Paint()
      ..blendMode = BlendMode.clear
      ..strokeWidth = 2.5;
    for (final angle in cuts) {
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + way * (radius - _wide),
        centre + way * (radius + _wide),
        cut,
      );
    }
    canvas.restore();
  }

  void _ring(Canvas canvas, Offset centre, double radius) {
    final box = Rect.fromCircle(center: centre, radius: radius);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _wide;
    canvas.drawArc(box, start, sweep, false, pen..color = colors.track);
    if (fraction <= 0) return;
    final full = sweep * fraction.clamp(0.0, 1.0);
    canvas.drawArc(box, start, full, false, pen..color = value);
    auroraPaintArcLight(
      canvas,
      box,
      start: start,
      length: full,
      width: _wide,
      lights: lights,
      strength: light,
    );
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
      old.lights != lights ||
      old.light != light;
}
