/// Gloss's gauge: [GlossGauge], a reading as gel in a groove.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/chart_gels.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A reading on an arc: a groove pressed into the porcelain from the lower
/// left round the top to the lower right, and in it a capsule of jade gel
/// from the scale's least value to the reading, lit from inside, the lens's
/// band of light along its crown. The reading stands in the middle in large
/// figures of one width, [label] under it, the scale's ends under the arc.
///
/// With [low] or [high] (an HTML meter's marks) the gel takes the zone's
/// colour: jade where the reading is in the [optimum]'s zone, amber a step
/// from it, ruby two steps from it, as [GlossMeter] turns ruby past its
/// high mark.
///
/// Display only: no focus. A screen reader hears one node, [semanticLabel]
/// (else [label]) and the reading as [valueFormat] writes it ("72 km/h"),
/// else as a percentage of the scale. Right to left the arc runs the other
/// way, as a progress bar fills.
///
/// ```dart
/// GlossGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class GlossGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
  const GlossGauge({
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
    final theme = GlossTheme.of(context);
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
        final zoned = low != null || high != null;
        final fill = switch (d.zone) {
          RawMeterZone.critical when zoned => GlossSurfaceDecoration.ruby(c),
          RawMeterZone.suboptimal when zoned => glossGelOf(
            glossSeriesGels(c)[2],
          ),
          _ => GlossSurfaceDecoration.gel(c),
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

// The arc from [from] through [sweep] at [radius] about [centre] as a band
// [width] wide, its ends round.
Path _band(
  Offset centre,
  double radius,
  double from,
  double sweep,
  double width,
) {
  final outer = Rect.fromCircle(center: centre, radius: radius + width / 2);
  final inner = Rect.fromCircle(center: centre, radius: radius - width / 2);
  final end = from + sweep;
  final cap = Radius.circular(width / 2);
  final clockwise = sweep >= 0;
  return Path()
    ..arcTo(outer, from, sweep, true)
    ..arcToPoint(
      centre + RawGaugeDetails.offsetOf(end, radius - width / 2),
      radius: cap,
      clockwise: clockwise,
    )
    ..arcTo(inner, end, -sweep, false)
    ..arcToPoint(
      centre + RawGaugeDetails.offsetOf(from, radius + width / 2),
      radius: cap,
      clockwise: clockwise,
    )
    ..close();
}

// The groove pressed along the arc, and the gel in it to the reading.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
  });

  final RawGaugeDetails details;
  final GlossColors colors;
  final GlossSurfaceDecoration fill;
  final double thick;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final centre = Offset(size.width / 2, size.width / 2);
    // The groove: its floor, the rim's shadow inside its upper edges and a
    // fine cut round it.
    final groove = _band(centre, radius, d.startAngle, d.sweepAngle, thick);
    final well = GlossSurfaceDecoration.well(c);
    canvas
      ..drawPath(groove, Paint()..color = well.middle)
      ..save()
      ..clipPath(groove)
      ..drawPath(
        groove.shift(const Offset(0, 1.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = well.shade
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      )
      ..restore()
      ..drawPath(
        groove,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = c.hairline,
      );
    // The gel, a little narrower than the groove.
    final w = thick - 4;
    final sweep = d.valueAngle - d.startAngle;
    final least = sweep.abs() < 1e-6;
    final gel = least
        ? (Path()..addOval(
            Rect.fromCircle(
              center: centre + RawGaugeDetails.offsetOf(d.startAngle, radius),
              radius: w / 2,
            ),
          ))
        : _band(centre, radius, d.startAngle, sweep, w);
    final outer = radius + w / 2;
    final inner = radius - w / 2;
    final ring = Rect.fromCircle(center: centre, radius: outer);
    canvas
      ..drawPath(
        gel.shift(const Offset(0, 1)),
        Paint()
          ..color = fill.shade.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      )
      // The glaze: deeper at the inner edge, lighter at the outer.
      ..drawPath(
        gel,
        Paint()
          ..shader = RadialGradient(
            colors: [fill.bottom, fill.middle, fill.top],
            stops: [inner / outer, radius / outer, 1],
          ).createShader(ring),
      )
      // The light glowing up from inside, along the inner edge.
      ..drawPath(
        gel,
        Paint()
          ..shader = RadialGradient(
            colors: [fill.glow, fill.glow.withValues(alpha: 0)],
            stops: [inner / outer, (inner + w * 0.45) / outer],
          ).createShader(ring),
      );
    // The lens's band of light along the crown, short of the round ends.
    final capAngle = w / 2 / radius;
    final lit = sweep.abs() - 2 * capAngle;
    if (fill.lens > 0 && !least && lit > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius + w * 0.2),
        d.startAngle + capAngle * sweep.sign,
        lit * sweep.sign,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.22
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.5 * fill.lens),
      );
    }
    canvas.drawPath(
      gel,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = fill.edge,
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
