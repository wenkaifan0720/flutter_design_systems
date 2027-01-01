/// A gauge: [FrostedGauge].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../internal/arc_words.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A gauge: a value on a round scale from [min] to [max], with the number in
/// the middle and the [label] below it.
///
/// With [low] or [high] it has a colour for each zone: green in the zone of the
/// [optimum], orange beside it, and red further away.
///
/// It only shows a value. A screen reader reads the name with the value as
/// [valueFormat] writes it, or else as a percentage.
///
/// ```dart
/// FrostedGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
///
/// {@category Charts}
class FrostedGauge extends StatelessWidget {
  /// A gauge with a [value].
  const FrostedGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.label,
    this.valueFormat,
    this.semanticLabel,
    this.semanticValue,
    this.size = 168,
  }) : assert(min <= max, 'min passes max');

  /// The value, between [min] and [max].
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Where the low zone ends; null for none.
  final double? low;

  /// Where the high zone begins; null for none.
  final double? high;

  /// The best value, whose zone is the good one; null for the middle.
  final double? optimum;

  /// The text below the value.
  final String? label;

  /// How the value and the ends of the scale are written.
  final RawChartValueFormat? valueFormat;

  /// Its name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// What a screen reader reads instead of the value.
  final String? semanticValue;

  /// Its width. It is a little lower than wide.
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final c = t;
    final type = t.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => valueFormat?.format(v, l) ?? l.formatFigure(v);
    return RawGauge(
      value: value,
      min: min,
      max: max,
      low: low,
      high: high,
      optimum: optimum,
      valueFormat: valueFormat,
      semanticLabel: semanticLabel ?? label,
      semanticValue: semanticValue,
      builder: (context, d) {
        final quiet = type.labelMedium.copyWith(
          color: t.colorScheme.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final zoned = low != null || high != null;
        final fill = !zoned
            ? t.hues.iris
            : switch (d.zone) {
                RawMeterZone.optimum => t.hues.mint,
                RawMeterZone.suboptimal => t.hues.apricot,
                RawMeterZone.critical => t.hues.coral,
              };
        // The arc's thickness, its radius and where its ends stand: the
        // scale's ends are written under them.
        const thick = FrostedChromeMetrics.tubeLarge;
        // The tube and its ring inside the box.
        final radius = size / 2 - thick / 2 - FrostedChromeMetrics.outline;
        final drop = radius * math.sin(math.pi / 4);
        // The ends take their own width, up to half the gauge's each; past it
        // both shrink by one measure (the wider's), so neither reads larger.
        var endText = 0.0;
        for (final end in [min, max]) {
          final painter = TextPainter(
            text: TextSpan(text: written(end), style: quiet),
            textScaler: MediaQuery.textScalerOf(context),
            textDirection: Directionality.of(context),
            maxLines: 1,
          )..layout();
          endText = math.max(endText, painter.width.ceilToDouble());
          painter.dispose();
        }
        final endWidth = math.min(
          math.max(thick * 3, endText),
          (size - _endGap) / 2,
        );
        final endInset = math.max(0.0, size / 2 - drop - endWidth / 2);
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: size,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: size,
                  height: size / 2 + drop + thick / 2 + 2,
                  child: CustomPaint(
                    painter: _GaugePainter(
                      details: d,
                      colors: c,
                      fill: fill,
                      thick: thick,
                      radius: radius,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        thick * 2,
                        size / 2 - radius * 0.45,
                        thick * 2,
                        0,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          height: radius * 0.9,
                          child: FrostedArcWords(
                            reading: d.valueLabel,
                            readingStyle: type.stat.copyWith(
                              color: t.colorScheme.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            label: label,
                            labelStyle: type.labelMedium.copyWith(
                              color: t.colorScheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // The scale's ends under the arc's: the least where the arc
                // starts (the reading start), the greatest where it ends.
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: endInset),
                  child: Row(
                    children: [
                      for (final (i, end) in [min, max].indexed) ...[
                        if (i == 1) const Spacer(),
                        SizedBox(
                          width: endWidth,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: SizedBox(
                              width: endText,
                              child: Text(
                                written(end),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                style: quiet,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<RawChartValueFormat>(
          'valueFormat',
          valueFormat,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 168.0));
  }
}

// The tube: its ring, its track, the hue to the reading and the sheen
// along the hue's outer edge.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
  });

  final RawGaugeDetails details;
  final FrostedThemeData colors;
  final FrostedHue fill;
  final double thick;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final t = colors;
    final centre = Offset(size.width / 2, size.width / 2);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    Paint tube(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas
      ..drawArc(
        rect,
        d.startAngle,
        d.sweepAngle,
        false,
        tube(thick + 2 * FrostedChromeMetrics.outline)
          ..color = t.sheens.tubeRing,
      )
      ..drawArc(
        rect,
        d.startAngle,
        d.sweepAngle,
        false,
        tube(thick)..color = t.glass.track,
      );
    if (d.fraction <= 0) return;
    final sweep = d.valueAngle - d.startAngle;
    canvas
      ..drawArc(
        rect,
        d.startAngle,
        sweep,
        false,
        tube(thick)
          ..shader = RawGradient.linear(rect.bottomLeft, rect.topRight, [
            fill.b,
            fill.a,
          ]),
      )
      ..drawArc(
        Rect.fromCircle(center: centre, radius: radius + thick / 4),
        d.startAngle,
        sweep,
        false,
        tube(thick / 3)..color = t.sheens.tubeSheen,
      );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.fill != fill ||
      old.thick != thick ||
      old.radius != radius;
}

// The least room between the scale's two ends.
const double _endGap = 4;
