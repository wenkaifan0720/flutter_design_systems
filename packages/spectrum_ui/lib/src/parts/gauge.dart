import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'chart_parts.dart';
import 'charts.dart';
import 'common.dart';
import 'tone.dart';

/// A value on an arc, such as a speed.
///
/// With [low] or [high] the colour shows whether the value is good.
///
/// ```dart
/// SpectrumGauge(
///   value: 0.72,
///   semanticLabel: 'Storage',
///   label: const Text('of 512 GB'),
/// )
/// ```
///
/// {@category Charts}
class SpectrumGauge extends StatelessWidget {
  /// A gauge for [value].
  const SpectrumGauge({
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

  /// The value; outside [min] and [max] it is shown at the end.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Below this the value is low; null for no such limit.
  final double? low;

  /// Above this the value is high; null for no such limit.
  final double? high;

  /// The best value. It decides whether low or high is good; the middle when
  /// null.
  final double? optimum;

  /// The label under the value.
  final Widget? label;

  /// The width. The height is a little less.
  final double size;

  /// How the value is written; as a percentage of the scale when null.
  final SpectrumChartValueFormat? valueFormat;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader says for the value; the shown value when null.
  final String? semanticValue;

  /// Its style, over [SpectrumThemeData.chartStyle].
  ///
  /// Uses only `backgroundColor`, the colour of a good value, `foregroundColor`
  /// and `textStyle`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).chartStyle,
    ], const {});
    final c = part.colors;
    final l = RawWidgetsLocalizations.of(context);
    final words = label;
    // The arc is open at the bottom, and no room is kept there.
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
          startAngle: 3 * math.pi / 4,
          sweepAngle: 3 * math.pi / 2,
          valueFormat: valueFormat,
          semanticLabel: semanticLabel,
          semanticValue: semanticValue,
          builder: (context, d) => Stack(
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: d.fraction),
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 750),
                  curve: spectrumDrawIn,
                  builder: (context, fraction, _) => CustomPaint(
                    painter: _ArcPainter(
                      fraction: fraction,
                      marks: [
                        if (low != null) d.lowFraction,
                        if (high != null) d.highFraction,
                      ],
                      start: d.startAngle,
                      sweep: d.sweepAngle,
                      track: c.gray[300],
                      value: switch (d.zone) {
                        RawMeterZone.optimum =>
                          part.look.backgroundColor ??
                              SpectrumTone.informative.mark(c),
                        RawMeterZone.suboptimal => SpectrumTone.notice.mark(c),
                        RawMeterZone.critical => SpectrumTone.negative.mark(c),
                      },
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
                                  part.type.title.l.copyWith(
                                    fontSize: size < 120 ? 20 : size * 0.2,
                                    height: 1.2,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                  part.ink(c.body),
                                ),
                              ),
                              if (words != null)
                                DefaultTextStyle(
                                  style: spectrumChartLabels(part),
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
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(DoubleProperty('optimum', optimum, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// How high a gauge is for its width.
const double _tall = 0.88;

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.fraction,
    required this.marks,
    required this.start,
    required this.sweep,
    required this.track,
    required this.value,
  });

  final double fraction, start, sweep;
  // Where the reading begins to be low or high.
  final List<double> marks;
  final Color track, value;

  @override
  void paint(Canvas canvas, Size size) {
    final wide = size.width < 120
        ? 8.0
        : size.width < 200
        ? 12.0
        : 16.0;
    final centre = Offset(size.width / 2, size.width / 2);
    final arc = Rect.fromCircle(
      center: centre,
      radius: (size.width - wide) / 2,
    );
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = wide;
    // Cut open where the reading begins to be low or high.
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawArc(arc, start, sweep, false, pen..color = track);
    if (fraction > 0) {
      canvas.drawArc(arc, start, sweep * fraction, false, pen..color = value);
    }
    for (final mark in marks) {
      final angle = start + sweep * mark;
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + way * (arc.width / 2 - wide),
        centre + way * (arc.width / 2 + wide),
        Paint()
          ..strokeWidth = 2
          ..blendMode = BlendMode.clear,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.fraction != fraction ||
      !listEquals(old.marks, marks) ||
      old.start != start ||
      old.sweep != sweep ||
      old.track != track ||
      old.value != value;
}
