/// A number on an arc.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../internal/arc_words.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// Shows a number on an arc, such as a speed or how full a disk is. The user
/// can't change it; for that use [Fluent2DialPicker].
///
/// It is in the brand colour. With [low] or [high] it turns green, orange or
/// red, by how far the value is from the good part of the range; see [optimum].
///
/// ```dart
/// Fluent2Gauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class Fluent2Gauge extends StatelessWidget {
  /// A gauge that shows [value].
  const Fluent2Gauge({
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

  /// The number. Below [min] or above [max] it is drawn at that end.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Values below this are low; null for no low part.
  final double? low;

  /// Values above this are high; null for no high part.
  final double? high;

  /// The best value, which decides whether the low, the middle or the high part
  /// is the good one. When null, the middle of the range.
  final double? optimum;

  /// A text under the number, such as "Speed".
  final String? label;

  /// How the numbers are written.
  final RawChartValueFormat? valueFormat;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// What a screen reader says instead of the number.
  final String? semanticValue;

  /// The width. The height is a little less.
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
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
        final quiet = t.caption1.figuresIn(t).c(t.textSecondary);
        final zoned = low != null || high != null;
        final fill = !zoned
            ? c.compoundBrandBackground
            : switch (d.zone) {
                // In dark mode the lighter green and red of Fluent's own chart
                // palette; its orange is as light in both.
                RawMeterZone.optimum =>
                  t.isDark ? t.success : c.statusSuccessBackground3,
                RawMeterZone.suboptimal => c.statusWarningBackground3,
                RawMeterZone.critical =>
                  t.isDark ? t.danger : c.statusDangerBackground3,
              };
        // The arc's thickness, its radius and where its ends stand: the
        // scale's ends are written under them.
        const thick = 12.0;
        final radius = size / 2 - thick;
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
                          child: Fluent2ArcWords(
                            reading: d.valueLabel,
                            readingStyle: t.title3
                                .figuresIn(t)
                                .c(t.textPrimary),
                            label: label,
                            labelStyle: t.body1.c(t.textSecondary),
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

// The track along the arc, and the fill over it to the reading.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
  });

  final RawGaugeDetails details;
  final Fluent2Colors colors;
  final Color fill;
  final double thick;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final centre = Offset(size.width / 2, size.width / 2);
    final ring = Rect.fromCircle(center: centre, radius: radius);
    Paint band(Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thick
      ..color = color;
    canvas.drawArc(
      ring,
      d.startAngle,
      d.sweepAngle,
      false,
      band(colors.neutralBackground6),
    );
    final sweep = d.valueAngle - d.startAngle;
    if (sweep.abs() > 1e-6) {
      canvas.drawArc(ring, d.startAngle, sweep, false, band(fill));
    }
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
