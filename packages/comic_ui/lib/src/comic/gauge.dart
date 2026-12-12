/// Comic's gauge: [ComicGauge], a reading on an inked arc.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'ink.dart' show ComicScreen;
import 'layout.dart' show comicOwnSize;
import 'parts/lettering.dart' show comicDisplayFor;
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A reading on an arc, inked as Comic's bars are: a band from the lower
/// left round the top to the lower right, round at both ends, its track the
/// bar's track and the part up to the reading printed in the bar's fill and
/// its halftone dots, an ink line where the fill ends, the whole band
/// outlined in ink. The reading stands in the middle in the display letters,
/// [label] under it, the scale's ends under the arc.
///
/// With [low] or [high] (an HTML meter's marks) the fill takes the status
/// tones, flat: success where the reading is in the [optimum]'s zone,
/// warning a step from it, danger two steps from it.
///
/// Display only: no focus. A screen reader hears one node, [semanticLabel]
/// (else [label]) and the reading as [valueFormat] writes it ("72 km/h"),
/// else as a percentage of the scale. Right to left the arc runs the other
/// way, as a progress bar fills.
///
/// ```dart
/// ComicGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
class ComicGauge extends StatelessWidget {
  /// A gauge reading [value] on a scale from [min] to [max].
  const ComicGauge({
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
    final t = ComicTheme.of(context);
    final c = t.colors;
    final type = t.type;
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
        final quiet = type.small.copyWith(
          color: c.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final zoned = low != null || high != null;
        final fill = !zoned
            ? c.shadeTint
            : switch (d.zone) {
                RawMeterZone.optimum => c.tones.success,
                RawMeterZone.suboptimal => c.tones.warning,
                RawMeterZone.critical => c.tones.danger,
              };
        // The arc's thickness, its radius and where its ends stand: the
        // scale's ends are written under them.
        const thick = 16.0;
        // The band's ink line on the box's edges, as the column starts.
        final radius = size / 2 - thick / 2 - t.borderWidth() / 2;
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
          child: comicOwnSize(
            width: size,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: size / 2 + drop + thick / 2 + 2,
                  child: CustomPaint(
                    painter: _GaugePainter(
                      details: d,
                      colors: c,
                      fill: fill,
                      thick: thick,
                      radius: radius,
                      dots: zoned ? null : c.shade,
                      screen: t.screen,
                      dpr: MediaQuery.devicePixelRatioOf(context),
                      edge: t.borderWidth(),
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
                                  style:
                                      comicDisplayFor(
                                        d.valueLabel,
                                        type.section,
                                      ).copyWith(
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
                                    style: type.label.copyWith(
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

// The band: the track, the fill to the reading with its dots, the ink line
// where the fill ends, the outline.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
    required this.dots,
    required this.screen,
    required this.dpr,
    required this.edge,
  });

  final RawGaugeDetails details;
  final ComicColors colors;
  final Color fill;
  final double thick;
  final double radius;

  /// The halftone's ink over the fill; null: the fill is flat.
  final Color? dots;
  final ComicScreen screen;
  final double dpr;
  final double edge;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final centre = Offset(size.width / 2, size.width / 2);
    final band = _band(centre, radius, d.startAngle, d.sweepAngle, thick);
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = edge
      ..color = c.nightLine;
    canvas.drawPath(band, Paint()..color = c.track);
    if (d.fraction > 0) {
      // A wedge from the centre to the reading cuts the band; it starts a
      // little before the arc so the round start is filled too.
      // At a full reading it runs a little past the arc's end too.
      final sign = d.sweepAngle.sign;
      final from = d.startAngle - sign * thick / radius;
      final to = d.fraction >= 1
          ? d.valueAngle + sign * thick / radius
          : d.valueAngle;
      final lit = Path()
        ..moveTo(centre.dx, centre.dy)
        ..arcTo(
          Rect.fromCircle(center: centre, radius: radius + thick),
          from,
          to - from,
          false,
        )
        ..close();
      canvas
        ..save()
        ..clipPath(band)
        ..drawPath(lit, Paint()..color = fill);
      if (dots case final dot?) {
        screen.paintPath(canvas, lit, dot, dpr: dpr, pitch: 8, radius: 1.8);
      }
      if (d.fraction < 1) {
        canvas.drawLine(
          centre + RawGaugeDetails.offsetOf(d.valueAngle, radius - thick),
          centre + RawGaugeDetails.offsetOf(d.valueAngle, radius + thick),
          ink,
        );
      }
      canvas.restore();
    }
    canvas.drawPath(band, ink);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.fill != fill ||
      old.thick != thick ||
      old.radius != radius ||
      old.dots != dots ||
      old.screen != screen ||
      old.dpr != dpr ||
      old.edge != edge;
}
