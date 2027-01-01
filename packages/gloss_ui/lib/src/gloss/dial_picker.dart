/// The dial.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'arc_words.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A number set on a dial, as for a temperature or a volume. Press or drag
/// along the arc, or use the arrow keys for a [step], Page Up and Page Down for
/// a [pageStep] and Home and End for the ends.
class GlossDialPicker extends StatelessWidget {
  /// A dial at [value].
  const GlossDialPicker({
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

  /// Called with each new value; null disables the dial.
  final ValueChanged<double>? onChanged;

  /// The scale's lowest value.
  final double min;

  /// The scale's highest value.
  final double max;

  /// The step for the arrow keys and dragging.
  final double step;

  /// The step for Page Up and Page Down; a tenth of the scale when null.
  final double? pageStep;

  /// The value as text, shown in the middle and read by a screen reader; null
  /// shows the number.
  final String Function(double value, RawWidgetsLocalizations words)? format;

  /// The label under the value.
  final String? label;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The dial's side.
  final double size;

  /// Called when a drag or a key starts to change the value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the change ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) => format?.call(v, words) ?? words.formatFigure(v);
    // The dial stands where its column starts, as a slider does, never
    // centred in it.
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawDialPicker(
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
          final pressed = states.contains(WidgetState.pressed);
          // The bead stays inside the dial.
          const reach = _bead / 2 + 2;
          final radius = size / 2 - reach;
          final centre = Offset(size / 2, size / 2);
          final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
          final fill = !enabled
              ? GlossSurfaceDecoration.pearlOff(c)
              : error
              ? GlossSurfaceDecoration.ruby(c)
              : GlossSurfaceDecoration.gel(c);
          final quiet = type.caption.copyWith(
            color: enabled ? c.textSecondary : c.textDisabled,
            fontFeatures: const [FontFeature.tabularFigures()],
          );
          // An end of the scale written under where the arc ends.
          Widget end(double v) {
            final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
            const width = 56.0;
            return Positioned(
              left: (x.dx - width / 2).clamp(0, size - width),
              top: x.dy + _thick / 2 + GlossSpacing.tight,
              bottom: 0,
              width: width,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topCenter,
                child: Text(written(v), maxLines: 1, style: quiet),
              ),
            );
          }

          return SizedBox.square(
            dimension: size,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DialPainter(
                      details: d,
                      colors: c,
                      fill: fill,
                      thick: _thick,
                      radius: radius,
                    ),
                  ),
                ),
                // The value and its label in the middle, shrinking to stay
                // inside the arc.
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(
                      reach + _thick + GlossSpacing.regular,
                    ),
                    child: GlossArcWords(
                      reading: d.label,
                      readingStyle: type.headline.copyWith(
                        color: !enabled
                            ? c.textDisabled
                            : error
                            ? c.danger
                            : c.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      label: label,
                      labelStyle: type.secondary.copyWith(
                        color: enabled ? c.textSecondary : c.textDisabled,
                      ),
                    ),
                  ),
                ),
                end(min),
                end(max),
                // The slider's pearl bead at the value, the jade reflection
                // on it while the keys hold the dial.
                Positioned(
                  left: at.dx - _bead / 2,
                  top: at.dy - _bead / 2,
                  width: _bead,
                  height: _bead,
                  child: IgnorePointer(
                    child: AnimatedGlossSurface(
                      decoration: GlossSurfaceDecoration.pearl(c).copyWith(
                        travel: pressed ? 0.6 : 0,
                        lens: enabled ? null : 0.3,
                        lift: enabled ? null : 0.4,
                        focus: glossGlazeOf(c, states),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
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
      ..add(DoubleProperty('size', size, defaultValue: 220.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('pageStep', pageStep, defaultValue: null))
      ..add(
        ObjectFlagProperty<
          String Function(double, RawWidgetsLocalizations)?
        >.has('format', format),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The groove's width and the bead's side: the slider's.
const double _thick = 12;
const double _bead = 28;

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

// The groove pressed along the arc, and the gel in it to the value: the
// gauge's.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.thick,
    required this.radius,
  });

  final RawDialDetails details;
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
          ..shader = RawRadialGradient(
            colors: [fill.bottom, fill.middle, fill.top],
            stops: [inner / outer, radius / outer, 1],
          ).createShader(ring),
      )
      // The light glowing up from inside, along the inner edge.
      ..drawPath(
        gel,
        Paint()
          ..shader = RawRadialGradient(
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
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.fill != fill ||
      old.thick != thick ||
      old.radius != radius;
}
