/// Civic's dial picker: [CivicDialPicker], a value set round an arc, its
/// figure written in the middle.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../material.dart';
import '../../parts/slider_parts.dart';
import '../../theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A value set round an arc, such as a heating's temperature: the slider's
/// well-edged track bent round three quarters of a circle, filled in the
/// action colour to the slider's thumb standing across it, the value
/// written in words in the middle ([format]: "21 °C") with [label] under it,
/// and the scale's ends under the arc's. GOV.UK has no dial; this one is its
/// slider bent round. Where the exact figure matters, ask for it in a
/// [CivicNumberField].
///
/// A press on the dial moves the thumb there and a drag carries it round.
/// The arrow keys step it, Page Up and Page Down by [pageStep], Home and
/// End to the ends; a screen reader hears a slider with [semanticLabel] (or
/// [label]) and the value in [format]'s words. The keyboard's focus floods
/// the thumb yellow over the text colour bar, as it does the slider's;
/// inside a field in error the track's edge and the value take the error
/// colour. Right to left the scale runs the other way round.
///
/// ```dart
/// CivicDialPicker(value: degrees, min: 10, max: 30, step: 0.5, label: 'Living room', format: (v, l) => '${l.formatDecimal(v)} °C', onChanged: (v) => setState(() => degrees = v))
/// ```
///
/// {@category Forms}
class CivicDialPicker extends StatelessWidget {
  /// A dial picker at [value].
  const CivicDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.pageStep,
    this.format,
    this.label,
    this.semanticLabel,
    this.size = 220,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value, between [min] and [max].
  final double value;

  /// Called with each new value; null turns the dial off.
  final ValueChanged<double>? onChanged;

  /// The scale's lowest value.
  final double min;

  /// The scale's highest value.
  final double max;

  /// What the arrow keys and a drag move by.
  final double step;

  /// What Page Up and Page Down move by; null: a tenth of the scale.
  final double? pageStep;

  /// The value in words, written in the middle and at the arc's ends and
  /// read to a screen reader; null writes the figure alone.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// What the value is, written under it.
  final String? label;

  /// What the value is, for a screen reader; null: [label].
  final String? semanticLabel;

  /// The dial's side.
  final double size;

  /// Called when a drag or a key starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the value settles.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// {@macro civic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final l = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, l) ?? l.formatDecimal(v);
    const figures = [FontFeature.tabularFigures()];
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      pageStep: pageStep,
      format: format,
      semanticLabel: semanticLabel ?? label,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, d) {
        final states = d.states;
        final enabled = !states.contains(WidgetState.disabled);
        final error = states.contains(WidgetState.error);
        final thumb = CivicSliderMetrics.thumb;
        // The thumb stands across the track and stays inside the dial.
        final radius = size / 2 - thumb.height / 2 - 2;
        final centre = Offset(size / 2, size / 2);
        final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
        final quiet = text.bodySmall.copyWith(
          fontFeatures: figures,
          color: enabled ? t.textSecondary : t.textDisabled,
        );
        // An end of the scale written under where the arc ends.
        Widget end(double v) {
          final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
          const width = 64.0;
          return Positioned(
            left: x.dx - width / 2,
            top: x.dy + thumb.width / 2 + CivicSpacing.s4,
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(written(v), maxLines: 1, style: quiet),
            ),
          );
        }

        final side = thumb.longestSide;
        return SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DialPainter(
                    details: d,
                    well: enabled ? t.background : t.disabledFill,
                    edge: error
                        ? t.danger
                        : enabled
                        ? t.border
                        : t.textDisabled,
                    fill: enabled ? t.action : t.textDisabled,
                    radius: radius,
                    thick: civicSliderTrack(thumb),
                  ),
                ),
              ),
              // The figures in the middle, shrinking to stay inside the arc.
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(size / 2 - radius * 0.62),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            d.label,
                            maxLines: 1,
                            style: text.headingL.copyWith(
                              fontFeatures: figures,
                              color: !enabled
                                  ? t.textDisabled
                                  : error
                                  ? t.danger
                                  : t.textPrimary,
                            ),
                          ),
                          if (label case final words?)
                            Text(
                              words,
                              maxLines: 1,
                              style: text.body.copyWith(
                                color: enabled
                                    ? t.textSecondary
                                    : t.textDisabled,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              end(d.min),
              end(d.max),
              Positioned(
                left: at.dx - side / 2,
                top: at.dy - side / 2,
                width: side,
                height: side,
                // The slider's thumb, turned to stand across the track.
                child: Center(
                  child: Transform.rotate(
                    angle: d.valueAngle - math.pi / 2,
                    child: CivicSliderThumb(
                      states: {...states, if (error) WidgetState.error},
                      styles: [t.sliderStyle],
                    ),
                  ),
                ),
              ),
            ],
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
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('step', step, defaultValue: 1.0))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 220.0));
  }
}

// The slider's track bent round: a well in the field's fill, its edge, and
// the action colour from the start to the value, square at its ends.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.details,
    required this.well,
    required this.edge,
    required this.fill,
    required this.radius,
    required this.thick,
  });

  final RawDialDetails details;
  final Color well;
  final Color edge;
  final Color fill;
  final double radius;
  final double thick;

  // The arc from [from] through [sweep] as a band [width] wide.
  Path _arc(Offset centre, double from, double sweep, double width) {
    final outer = Rect.fromCircle(center: centre, radius: radius + width / 2);
    final inner = Rect.fromCircle(center: centre, radius: radius - width / 2);
    return Path()
      ..arcTo(outer, from, sweep, true)
      ..arcTo(inner, from + sweep, -sweep, false)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final centre = Offset(size.width / 2, size.height / 2);
    final band = _arc(centre, d.startAngle, d.sweepAngle, thick);
    canvas.drawPath(band, Paint()..color = well);
    final to = d.valueAngle - d.startAngle;
    if (to.abs() > 0) {
      canvas.drawPath(
        _arc(centre, d.startAngle, to, thick - 2 * CivicMetrics.edge),
        Paint()..color = fill,
      );
    }
    canvas.drawPath(
      _arc(centre, d.startAngle, d.sweepAngle, thick - CivicMetrics.edge),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = CivicMetrics.edge
        ..color = edge,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.well != well ||
      old.edge != edge ||
      old.fill != fill ||
      old.radius != radius ||
      old.thick != thick;
}
