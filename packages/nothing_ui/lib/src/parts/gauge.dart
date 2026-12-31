import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'charts.dart';
import 'common.dart';

/// A value on a round scale, such as a load or a score. With [low], [high] and
/// [optimum], the colour says whether the value is good.
///
/// ```dart
/// NothingGauge(
///   value: 0.72,
///   semanticLabel: 'Storage',
///   label: const Text('of 512 GB'),
/// )
/// ```
///
/// {@category Charts}
class NothingGauge extends StatelessWidget {
  /// A gauge with [value] between [min] and [max].
  const NothingGauge({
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

  /// A ring with a hand at [value] and [child] in the middle, such as for a
  /// timer. To set a value, use a [NothingDialPicker].
  const NothingGauge.dial({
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

  /// What is in the middle of a dial.
  final Widget? child;

  final bool _isDial;

  /// What is below the value.
  final Widget? label;

  /// Its width.
  final double size;

  /// How the value is written; null writes it in percent of the scale.
  final NothingChartValueFormat? valueFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The value for a screen reader; null reads the one that is shown.
  final String? semanticValue;

  /// Its style, over [NothingThemeData.chartStyle]: the hand of a dial
  /// ([NothingStyle.iconColor]) and the text.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).chartStyle,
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
                  duration: still
                      ? Duration.zero
                      : const Duration(milliseconds: 420),
                  curve: nothingEase,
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
                      value: nothingZoneInk(part, d.zone),
                      hand: _isDial ? part.look.iconColor ?? c.accent : null,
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
                                    (size < 144 ? text.title : text.headline)
                                        .copyWith(
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                    part.ink(
                                      d.zone == RawMeterZone.critical
                                          ? c.dangerText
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The colour of a value in [zone], which is grey while the value is good.
Color nothingZoneInk(NothingPart part, RawMeterZone zone) => switch (zone) {
  RawMeterZone.optimum => part.look.backgroundColor ?? part.colors.ink,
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
    required this.hand,
  });

  final double fraction, start, sweep;
  final double? low, high;
  final bool mirrored;
  final NothingColors colors;
  final Color value;

  // The disc of a dial, inside its strokes; null for a scale open below.
  final Color? hand;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final centre = Offset(size.width / 2, size.width / 2);
    if (hand case final disc?) return _dial(canvas, centre, disc);
    final radius = size.width / 2 - 1.5;
    final count = (sweep / (2 * math.pi) * 60).round();
    // A longer stroke where the reading begins to be low or high.
    final marks = {
      for (final at in [?low, ?high]) (at * count).round(),
    };
    final pen = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width < 120 ? 2 : 3;
    final long = size.width * 0.06;
    for (var i = 0; i <= count; i++) {
      final angle = start + sweep * i / count;
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + way * (radius - long * (marks.contains(i) ? 2 : 1)),
        centre + way * radius,
        pen
          ..color = fraction > 0 && i <= fraction * count + 0.01
              ? value
              : colors.dotOff,
      );
    }
  }

  void _dial(Canvas canvas, Offset centre, Color disc) {
    const count = 36;
    final edge = centre.dx - 1;
    final k = edge / 160;
    final pen = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.5, 2 * k);
    for (var i = 0; i < count; i++) {
      final angle = start + sweep * i / count;
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + way * (edge - (i == 0 ? 16 : 7) * k),
        centre + way * edge,
        pen..color = i <= fraction * count + 0.01 ? value : colors.tick,
      );
    }
    final at = start + sweep * fraction;
    canvas.drawCircle(
      centre + Offset(math.cos(at), math.sin(at)) * (edge * 0.695),
      15.5 * k,
      Paint()..color = disc,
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
      old.hand != hand;
}
