/// A value on an arc.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/arc_words.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A value on an arc, such as a speed.
///
/// With [low] or [high] the colour shows whether the value is good.
///
/// ```dart
/// CivicGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class CivicGauge extends StatelessWidget {
  /// A gauge for [value].
  const CivicGauge({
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
  final String? label;

  /// How the value, [min] and [max] are written; as plain numbers when null.
  final RawChartValueFormat? valueFormat;

  /// The name for a screen reader; [label] when null.
  final String? semanticLabel;

  /// What a screen reader says for the value; when null, the value as
  /// [valueFormat] writes it, or a percentage.
  final String? semanticValue;

  /// The width. The height is a little less.
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final c = t;
    final type = context.civicText;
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
        final quiet = type.bodySmall.copyWith(
          color: t.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final zoned = low != null || high != null;
        final fill = !zoned
            ? t.action
            : switch (d.zone) {
                RawMeterZone.optimum => t.action,
                RawMeterZone.suboptimal => t.textPrimary,
                RawMeterZone.critical => t.danger,
              };
        // The arc's thickness, its radius and where its ends stand: the
        // scale's ends are written under them.
        const thick = 14.0;
        // The zones' marks stand 3 past the band, inside the box.
        final radius = size / 2 - thick / 2 - 4;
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
                      marks: [
                        for (final m in [low, high])
                          if (m != null && max > min)
                            ((m - min) / (max - min)).clamp(0.0, 1.0),
                      ],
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
                          child: CivicArcWords(
                            reading: d.valueLabel,
                            readingStyle: type.headingL.copyWith(
                              color: t.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            label: label,
                            labelStyle: type.body.copyWith(
                              color: t.textSecondary,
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

// The band: the action's tint, the fill to the reading, the hairline, and
// a text-coloured mark across it at each zone's edge.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
    required this.marks,
  });

  final RawGaugeDetails details;
  final CivicThemeData colors;
  final Color fill;
  final double thick;
  final double radius;

  /// Where the limits are, from 0 to 1.
  final List<double> marks;

  // The arc from [from] through [sweep] as a band, square at its ends.
  Path _arc(Offset centre, double from, double sweep) {
    final outer = Rect.fromCircle(center: centre, radius: radius + thick / 2);
    final inner = Rect.fromCircle(center: centre, radius: radius - thick / 2);
    return Path()
      ..arcTo(outer, from, sweep, true)
      ..arcTo(inner, from + sweep, -sweep, false)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final t = colors;
    final centre = Offset(size.width / 2, size.width / 2);
    final band = _arc(centre, d.startAngle, d.sweepAngle);
    canvas.drawPath(band, Paint()..color = t.secondaryFill);
    if (d.fraction > 0) {
      canvas.drawPath(
        _arc(centre, d.startAngle, d.valueAngle - d.startAngle),
        Paint()..color = fill,
      );
    }
    canvas.drawPath(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = t.rule,
    );
    final mark = Paint()
      ..color = t.textPrimary
      ..strokeWidth = 2;
    for (final m in marks) {
      final angle = d.startAngle + d.sweepAngle * m;
      canvas.drawLine(
        centre + RawGaugeDetails.offsetOf(angle, radius - thick / 2 - 3),
        centre + RawGaugeDetails.offsetOf(angle, radius + thick / 2 + 3),
        mark,
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.fill != fill ||
      old.thick != thick ||
      old.radius != radius ||
      !listEquals(old.marks, marks);
}

// The least room between the scale's two ends.
const double _endGap = 4;
