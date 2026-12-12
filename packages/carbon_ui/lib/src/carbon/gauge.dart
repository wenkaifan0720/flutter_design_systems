/// Carbon's gauge: [CarbonGauge], a reading on a half circle, as Carbon Charts' semi gauge.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/chart_inks.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A reading on a half circle, as Carbon Charts draws its semi gauge: a flat
/// arc over the layer's accent, filled to the reading in the first colour of
/// Carbon's categorical palette, square at its ends; the reading in large
/// tabular figures in the half circle, [label] under it, the scale's ends
/// under the arc's.
///
/// With [low] or [high] (an HTML meter's marks) the fill takes Carbon's
/// support colours, as Carbon Charts' gauge status does: success where the
/// reading is in the [optimum]'s zone, warning a step from it, error two
/// steps from it.
///
/// {@category Charts}
///
/// Display only: no focus. A screen reader hears one node, [semanticLabel]
/// (else [label]) and the reading as [valueFormat] writes it ("72 km/h"),
/// else as a percentage of the scale. Right to left the arc runs the other
/// way, as a progress bar fills.
///
/// ```dart
/// CarbonGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class CarbonGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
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
    final theme = CarbonTheme.of(context);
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
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  d.valueLabel,
                                  maxLines: 1,
                                  style: type.heading05.copyWith(
                                    color: c.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (label case final words?)
                                  Text(
                                    words,
                                    maxLines: 1,
                                    style: type.bodyCompact01.copyWith(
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
