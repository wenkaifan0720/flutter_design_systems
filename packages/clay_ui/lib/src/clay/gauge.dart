/// Clay's gauge: [ClayGauge], a reading on an arc of clay.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show claySeriesColor;
import 'shared/volume.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A reading on an arc: a groove pressed into the clay from the lower left
/// round the top to the lower right, and in it a coil of the accent's clay
/// from the scale's least value to the reading, its ends round. The reading
/// stands in the middle in large figures of one width, [label] under it, the
/// scale's ends under the arc.
///
/// With [low] or [high] (an HTML meter's marks) the coil takes the zone's
/// colour in place of the accent: the success green where the reading is in
/// the [optimum]'s zone, the butter clay a step from it, the danger red two
/// steps from it.
///
/// Display only: no focus. A screen reader hears one node, [semanticLabel]
/// (else [label]) and the reading as [valueFormat] writes it ("72 km/h"),
/// else as a percentage of the scale. Right to left the arc runs the other
/// way, as a progress bar fills.
///
/// ```dart
/// ClayGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class ClayGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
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

  /// The reading, from [min] to [max] (held between them).
  final double value;

  /// The scale's least value.
  final double min;

  /// The scale's greatest value.
  final double max;

  /// Where the low zone ends; null: none.
  final double? low;

  /// Where the high zone starts; null: none.
  final double? high;

  /// The best value, which sets which zone is good; null: the middle.
  final double? optimum;

  /// What it reads, under the reading ("Speed").
  final String? label;

  /// How the reading and the scale's ends are written.
  final RawChartValueFormat? valueFormat;

  /// What a screen reader calls it; null: [label].
  final String? semanticLabel;

  /// What a screen reader hears in place of the reading.
  final String? semanticValue;

  /// Its width; it stands a little shorter, the arc open at its foot.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => valueFormat?.format(v, l) ?? l.formatDecimal(v);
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
        final endWidth = thick * 3;
        // The ends shrink by one measure (the wider's), so neither reads
        // larger than the other.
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
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  d.valueLabel,
                                  maxLines: 1,
                                  style: type.headline.copyWith(
                                    color: c.text,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (label case final words?)
                                  Text(
                                    words,
                                    maxLines: 1,
                                    style: type.secondary.copyWith(
                                      color: c.textSecondary,
                                    ),
                                  ),
                              ],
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
