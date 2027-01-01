/// [BrutalGauge], a value on an arc.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'arc_words.dart';
import 'shared/chart_marks.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawChartValueFormat, RawGaugeDetails, RawMeterZone;

/// A value on an arc, such as a speed, with the value and its [label] in the
/// middle and the ends of the scale below.
///
/// With [low] or [high] the arc takes the colour of the zone: blue where the
/// best value is, the accent colour in the next zone, and the danger colour in
/// the one after it.
///
/// The user can't change it; for that, use a [BrutalDialPicker].
///
/// ```dart
/// BrutalGauge(value: 72, max: 120, high: 100, label: 'Speed', valueFormat: RawChartValueFormat(suffix: ' km/h'))
/// ```
///
/// {@category Charts}
class BrutalGauge extends StatelessWidget {
  /// A gauge that shows [value], from [min] to [max].
  const BrutalGauge({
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

  /// The value, kept between [min] and [max].
  final double value;

  /// The least value.
  final double min;

  /// The greatest value.
  final double max;

  /// Where the low zone ends; null for none.
  final double? low;

  /// Where the high zone starts; null for none.
  final double? high;

  /// The best value, which says which zone is good; null uses the middle.
  final double? optimum;

  /// The label below the value.
  final String? label;

  /// How the value and the ends of the scale are written.
  final RawChartValueFormat? valueFormat;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// What a screen reader reads instead of the value.
  final String? semanticValue;

  /// The width. The height is a little less, because the arc is open at the
  /// bottom.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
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
          color: c.textMuted,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final zoned = low != null || high != null;
        final fill = !zoned
            ? c.blue
            : switch (d.zone) {
                RawMeterZone.optimum => c.blue,
                RawMeterZone.suboptimal => c.signal,
                RawMeterZone.critical => c.danger,
              };
        // The arc's thickness, its radius and where its ends stand: the
        // scale's ends are written under them.
        const thick = 20.0;
        // The band and its rule, with room for its shadow.
        final radius = size / 2 - thick / 2 - theme.shadowReach;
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
                      theme: theme,
                      direction: Directionality.of(context),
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
                          child: BrutalArcWords(
                            reading: d.valueLabel,
                            readingStyle: type.headline.copyWith(
                              color: c.foreground,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            label: label,
                            labelStyle: type.label.copyWith(
                              color: c.foreground,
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

// The band: its hard shadow, the surface, the fill to the reading with a
// rule across its end, and the rule round it.
class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
    required this.theme,
    required this.direction,
  });

  final RawGaugeDetails details;
  final BrutalColors colors;
  final Color fill;
  final double thick;
  final double radius;
  final BrutalThemeData theme;
  final TextDirection direction;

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
    final band = _arc(centre, d.startAngle, d.sweepAngle);
    paintBrutalShadow(canvas, band, theme, direction);
    canvas.drawPath(band, Paint()..color = colors.surface);
    final rule = theme.borderWidth;
    if (d.fraction > 0) {
      canvas.drawPath(
        _arc(centre, d.startAngle, d.valueAngle - d.startAngle),
        Paint()..color = fill,
      );
    }
    if (rule <= 0) return;
    final ink = Paint()
      ..color = theme.ruleColor
      ..strokeWidth = rule;
    if (d.fraction > 0 && d.fraction < 1) {
      canvas.drawLine(
        centre + RawGaugeDetails.offsetOf(d.valueAngle, radius - thick / 2),
        centre + RawGaugeDetails.offsetOf(d.valueAngle, radius + thick / 2),
        ink,
      );
    }
    canvas.drawPath(band, ink..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.fill != fill ||
      old.thick != thick ||
      old.radius != radius ||
      old.theme != theme ||
      old.direction != direction;
}

// The least room between the scale's two ends.
const double _endGap = 4;
