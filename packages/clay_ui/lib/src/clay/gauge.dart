/// A value on a round scale.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show claySeriesColor;
import 'arc_words.dart';
import 'shared/volume.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A gauge: a round scale from [min] to [max] with a value on it and in its
/// middle, such as a speed. It only shows the value; to choose one, use a
/// [ClayDialPicker].
///
/// With [low] or [high], its colour says whether the value is good; see
/// [optimum].
///
/// ```dart
/// ClayGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class ClayGauge extends StatelessWidget {
  /// A gauge from [min] to [max], at [value].
  const ClayGauge({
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

  /// The value.
  final double value;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// Values below this are low; null has no low range.
  final double? low;

  /// Values above this are high; null has no high range.
  final double? high;

  /// The best value, which decides which range is good; null uses the middle of
  /// the scale.
  final double? optimum;

  /// What it measures, below the value.
  final String? label;

  /// Writes the value and the ends of the scale, with their unit; null writes
  /// the numbers in the user's language.
  final RawChartValueFormat? valueFormat;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The value as a screen reader says it; null uses [valueFormat].
  final String? semanticValue;

  /// The width.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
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
        final quiet = type.caption.copyWith(
          color: c.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        // Without zones the accent's coil; with them, the zone's colour.
        final fill = low == null && high == null
            ? c.accent
            : switch (d.zone) {
                RawMeterZone.optimum => c.success,
                RawMeterZone.suboptimal => claySeriesColor(c, 4),
                RawMeterZone.critical => c.danger,
              };
        // The arc's thickness, its radius and where its ends stand: the
        // scale's ends are written under them.
        const thick = 14.0;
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
                          child: ClayArcWords(
                            reading: d.valueLabel,
                            readingStyle: type.headline.copyWith(
                              color: c.text,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            label: label,
                            labelStyle: type.secondary.copyWith(
                              color: c.textSecondary,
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

// The groove pressed along the arc, and the coil of clay in it to the
// reading.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
  });

  final RawGaugeDetails details;
  final ClayColors colors;
  final Color fill;
  final double thick;
  final double radius;

  // The arc from [from] through [sweep] as a band [width] wide, its ends
  // round.
  Path _band(Offset centre, double from, double sweep, double width) {
    final r = radius;
    final outer = Rect.fromCircle(center: centre, radius: r + width / 2);
    final inner = Rect.fromCircle(center: centre, radius: r - width / 2);
    final end = from + sweep;
    final cap = Radius.circular(width / 2);
    final clockwise = sweep >= 0;
    return Path()
      ..arcTo(outer, from, sweep, true)
      ..arcToPoint(
        centre + RawGaugeDetails.offsetOf(end, r - width / 2),
        radius: cap,
        clockwise: clockwise,
      )
      ..arcTo(inner, end, -sweep, false)
      ..arcToPoint(
        centre + RawGaugeDetails.offsetOf(from, r + width / 2),
        radius: cap,
        clockwise: clockwise,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final centre = Offset(size.width / 2, size.width / 2);
    final mirrored = d.sweepAngle < 0;
    clayPaintWell(
      canvas,
      _band(centre, d.startAngle, d.sweepAngle, thick),
      colors: c,
      side: thick,
      mirrored: mirrored,
    );
    final sweep = d.valueAngle - d.startAngle;
    if (sweep.abs() < 1e-6) {
      // The least reading: a ball of clay at the arc's start.
      final at = centre + RawGaugeDetails.offsetOf(d.startAngle, radius);
      clayPaintVolume(
        canvas,
        Path()..addOval(Rect.fromCircle(center: at, radius: thick / 2 - 2)),
        colors: c,
        color: fill,
        side: thick,
        mirrored: mirrored,
      );
      return;
    }
    clayPaintVolume(
      canvas,
      _band(centre, d.startAngle, sweep, thick - 4),
      colors: c,
      color: fill,
      side: thick,
      mirrored: mirrored,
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
