/// Clay's dial picker: [ClayDialPicker], a ball of clay turned round a
/// groove.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/volume.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A number set by turning a knob round an arc, as on a thermostat: a groove
/// pressed into the clay from the lower left round the top to the lower
/// right, the coral coil in it up to the value, and the slider's white ball
/// at the coil's end. The value stands in the middle in large figures of one
/// width, [label] under it, the scale's ends under the arc.
///
/// Press anywhere on the dial, or drag round it, to point it at a value; it
/// snaps to [step]. With the dial focused the arrow keys move a step, Page
/// Up and Page Down [pageStep], Home and End to the ends, and the ball takes
/// its focus glow. A screen reader hears a slider named [semanticLabel] (else
/// [label]) with the value as [format] writes it ("21.5 °C"). Right to left
/// the arc rises from the right. Inside a field in error the coil and the
/// figures take the danger colour.
///
/// ```dart
/// ClayDialPicker(value: 21, min: 10, max: 30, step: 0.5, label: 'Living room', onChanged: (degrees) {}, format: (v, l) => '${l.formatDecimal(v)} °C')
/// ```
class ClayDialPicker extends StatelessWidget {
  /// A dial at [value], between [min] and [max].
  const ClayDialPicker({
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
    this.size = 200,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  });

  /// The value the ball points at.
  final double value;

  /// Called with each new value. Null turns the dial off.
  final ValueChanged<double>? onChanged;

  /// The scale's least value, at the arc's start.
  final double min;

  /// The scale's greatest value, at the arc's end.
  final double max;

  /// The values it settles on: every [step] from [min].
  final double step;

  /// A page key's change; null: a tenth of the range, at least a [step].
  final double? pageStep;

  /// Writes a value for the figures, the ends and a screen reader, with its
  /// unit ("21.5 °C"); null: the reader's numbers.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// What it sets, under the figures ("Living room").
  final String? label;

  /// What a screen reader calls it; null: [label].
  final String? semanticLabel;

  /// The dial's width and height.
  final double size;

  /// A press or a drag begun.
  final ValueChanged<double>? onChangeStart;

  /// A press or a drag let go.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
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
        final fill = !enabled
            ? c.textDisabled
            : error
            ? c.danger
            : c.accent;
        // The ball is wider than the groove, so it stands proud of it; the
        // arc keeps it inside the dial.
        final radius = size / 2 - _ball / 2 - 2;
        final centre = Offset(size / 2, size / 2);
        final knob = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
        final l = RawWidgetsLocalizations.of(context);
        String written(double v) => format?.call(v, l) ?? l.formatDecimal(v);
        final quiet = type.caption.copyWith(
          color: enabled ? c.textSecondary : c.textDisabled,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        // An end of the scale written under where the arc ends.
        Widget end(double v) {
          final at = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
          const width = 56.0;
          return Positioned(
            left: at.dx - width / 2,
            top: at.dy + _ball / 2 + 2,
            width: width,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(written(v), maxLines: 1, style: quiet),
            ),
          );
        }

        return SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DialPainter(
                    details: d,
                    colors: c,
                    fill: fill,
                    radius: radius,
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
                            style: type.headline.copyWith(
                              color: !enabled
                                  ? c.textDisabled
                                  : error
                                  ? c.dangerText
                                  : c.text,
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
                                color: enabled
                                    ? c.textSecondary
                                    : c.textDisabled,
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
              // The slider's ball at the coil's end: pressed while held,
              // lifted under a pointer, rimmed under focus.
              Positioned(
                left: knob.dx - _ball / 2,
                top: knob.dy - _ball / 2,
                width: _ball,
                height: _ball,
                child: AnimatedClaySurface(
                  decoration: !enabled
                      ? ClaySurfaceDecoration.flat(
                          c,
                          color: c.knobDisabled,
                          radius: _ball / 2,
                        )
                      : ClaySurfaceDecoration.raised(
                          c,
                          color: c.knob,
                          radius: _ball / 2,
                        ).copyWith(
                          press:
                              states.contains(WidgetState.pressed) ||
                                  states.contains(WidgetState.dragged)
                              ? 1
                              : 0,
                          lift: states.contains(WidgetState.hovered) ? 1 : 0,
                          focus: states.contains(WidgetState.focused) ? 1 : 0,
                          focusColor: c.focus,
                          shade: Color.lerp(
                            c.shadeOf(c.knob),
                            c.shadeOf(fill),
                            0.5,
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
      ..add(DoubleProperty('size', size, defaultValue: 200.0));
  }
}

// The ball: the slider's, 28 across.
const double _ball = 28;

// The groove's width.
const double _groove = 14;

// The groove pressed along the arc and the coil of clay in it to the value.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.details,
    required this.colors,
    required this.fill,
    required this.radius,
  });

  final RawDialDetails details;
  final ClayColors colors;
  final Color fill;
  final double radius;

  // The arc from [from] through [sweep] as a band [width] wide, its ends
  // round.
  Path _band(Offset centre, double from, double sweep, double width) {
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

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final c = colors;
    final centre = size.center(Offset.zero);
    final mirrored = d.sweepAngle < 0;
    clayPaintWell(
      canvas,
      _band(centre, d.startAngle, d.sweepAngle, _groove),
      colors: c,
      side: _groove,
      mirrored: mirrored,
    );
    final sweep = d.valueAngle - d.startAngle;
    if (sweep.abs() < 1e-6) return;
    clayPaintVolume(
      canvas,
      _band(centre, d.startAngle, sweep, _groove - 4),
      colors: c,
      color: fill,
      side: _groove,
      mirrored: mirrored,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.fill != fill ||
      old.radius != radius;
}
