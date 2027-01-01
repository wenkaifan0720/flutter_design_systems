/// A gauge.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/arc_words.dart';
import 'parts/chart_inks.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A gauge that shows a value on a half circle, such as a speed.
///
/// With [low], [high] and [optimum] it turns yellow or red where the value
/// isn't good, as the HTML `meter` does.
///
/// {@category Charts}
///
/// ```dart
/// CarbonGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class CarbonGauge extends StatelessWidget {
  /// A gauge from [min] to [max], at [value].
  const CarbonGauge({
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

  /// The value; outside the scale it shows the nearest end.
  final double value;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Where the low part of the scale ends; null for none.
  final double? low;

  /// Where the high part of the scale starts; null for none.
  final double? high;

  /// The best value: the part of the scale it is in is the good one. Null is
  /// the middle.
  final double? optimum;

  /// The label below the value, also the name for a screen reader.
  final String? label;

  /// How the value and the two ends are written, such as with a unit; null
  /// writes the value as a percentage.
  final RawChartValueFormat? valueFormat;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// What a screen reader reads as the value; null uses the text that is shown.
  final String? semanticValue;

  /// Its width; it is a little more than half as high.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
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
        final quiet = type.helperText01.copyWith(
          color: c.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final zoned = low != null || high != null;
        final fill = !zoned
            ? carbonSeriesColor(c, 0)
            : switch (d.zone) {
                RawMeterZone.optimum => c.supportSuccess,
                RawMeterZone.suboptimal => c.supportWarning,
                RawMeterZone.critical => c.supportError,
              };
        // The arc's thickness and its radius; its ends stand on the line
        // through its centre, the scale's ends written under them.
        const thick = 16.0;
        // A half circle, its outer edge on the box's.
        final radius = size / 2 - thick / 2;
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
        final endInset = math.max(0.0, size / 2 - radius - endWidth / 2);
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
                  height: size / 2 + thick / 2 + 2,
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
                        size / 2 - radius * 0.62,
                        thick * 2,
                        0,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          height: radius * 0.62,
                          child: CarbonArcWords(
                            reading: d.valueLabel,
                            readingStyle: type.heading05.copyWith(
                              color: c.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            label: label,
                            labelStyle: type.bodyCompact01.copyWith(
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

// The half circle: the layer's accent, then the fill to the reading.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
  });

  final RawGaugeDetails details;
  final CarbonColors colors;
  final Color fill;
  final double thick;
  final double radius;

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
    final centre = Offset(size.width / 2, size.width / 2);
    // Left round the top to the right; right to left, the other way, as a
    // bar fills.
    final rtl = d.sweepAngle < 0;
    final from = rtl ? 0.0 : math.pi;
    final sweep = rtl ? -math.pi : math.pi;
    canvas.drawPath(
      _arc(centre, from, sweep),
      Paint()..color = colors.layerAccent01,
    );
    if (d.fraction > 0) {
      canvas.drawPath(
        _arc(centre, from, sweep * d.fraction),
        Paint()..color = fill,
      );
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
