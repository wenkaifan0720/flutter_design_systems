/// Appliance's dial picker: [ApplianceDialPicker], a value set round an arc
/// with a cap, its figure written in the middle.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'shared/control_light.dart';
import 'shared/window.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A value set round an arc, as a heater's thermostat is set: the slider's
/// slot bent round three quarters of a circle, lit in the signal colour to
/// a round moulded cap whose index line points at the middle, the value
/// written in the display's figures in the middle ([format]: "21 °C") with
/// [label] under it, and the scale's ends under the arc's.
///
/// A press on the dial moves the cap there and a drag carries it round;
/// the cap settles into its moulding while held. The arrow keys step it,
/// Page Up and Page Down by [pageStep], Home and End to the ends; a screen
/// reader hears a slider with [semanticLabel] (or [label]) and the value in
/// [format]'s words. The keyboard's focus lights the cap's rim and its index
/// line, as it lights the slider's cap; inside a field in error the slot's
/// light and the value take the danger colour. Right to left the scale runs
/// the other way round.
///
/// ```dart
/// ApplianceDialPicker(value: degrees, min: 10, max: 30, step: 0.5, label: 'Living room', format: (v, l) => '${l.formatDecimal(v)} °C', onChanged: (v) => setState(() => degrees = v))
/// ```
///
/// {@category Inputs}
class ApplianceDialPicker extends StatelessWidget {
  /// A dial picker at [value].
  const ApplianceDialPicker({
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

  /// The dial's focus node; null: its own.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first shows.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final type = theme.textTheme;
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
        // The cap stays inside the dial.
        final radius = size / 2 - _cap / 2 - 2;
        final centre = Offset(size / 2, size / 2);
        final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
        final quiet = type.legend.copyWith(
          fontFeatures: figures,
          color: enabled ? c.textMuted : c.textDisabled,
        );
        // An end of the scale written under where the arc ends.
        Widget end(double v) {
          final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
          const width = 64.0;
          return Positioned(
            left: x.dx - width / 2,
            top: x.dy + _cap / 2 + ApplianceSpacing.tight,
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
                    light: !enabled
                        ? c.textDisabled
                        : error
                        ? c.danger
                        : c.signal,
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
                            style: type.display.copyWith(
                              fontFeatures: figures,
                              color: !enabled
                                  ? c.textDisabled
                                  : error
                                  ? c.danger
                                  : c.text,
                            ),
                          ),
                          if (label case final words?)
                            Text(
                              words,
                              maxLines: 1,
                              style: type.label.copyWith(
                                color: enabled ? c.textMuted : c.textDisabled,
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
                left: at.dx - _cap / 2,
                top: at.dy - _cap / 2,
                width: _cap,
                height: _cap,
                child: _Cap(states: states, angle: d.valueAngle),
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

// The cap: a round moulded key whose index line points at the dial's
// middle; held it settles, focused its rim and its line light.
class _Cap extends StatelessWidget {
  const _Cap({required this.states, required this.angle});

  final Set<WidgetState> states;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final enabled = !states.contains(WidgetState.disabled);
    final focused = enabled && states.contains(WidgetState.focused);
    final hovered = enabled && states.contains(WidgetState.hovered);
    final held =
        enabled &&
        (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged));
    final layered = RawStyleOf(
      [theme.sliderStyle],
      {...states, if (held) WidgetState.pressed},
    );
    final face = layered.on(
      ApplianceSurfaceDecoration.key(c, circle: true).copyWith(
        lift: !enabled ? 0.35 : (held ? 0.6 : 1),
        foreground: enabled
            ? Color.lerp(
                c.text,
                c.signal,
                focused
                    ? 0.85
                    : hovered
                    ? 0.14
                    : 0,
              )
            : c.textDisabled,
        focus: c.focus.withValues(
          alpha: focused
              ? applianceControlLight(const {WidgetState.focused})
              : 0,
        ),
      ),
      colors: c,
    );
    return AnimatedApplianceSurface(
      decoration: face,
      child: Center(
        // The index line, turned to point along the dial's radius.
        child: Transform.rotate(
          angle: angle - math.pi / 2,
          child: Container(width: 2, height: 12, color: face.foreground),
        ),
      ),
    );
  }
}

// The slider's slot bent round, its seam light under it, and the signal's
// light along it from the start to the value.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.details,
    required this.colors,
    required this.light,
    required this.radius,
  });

  final RawDialDetails details;
  final ApplianceColors colors;
  final Color light;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final centre = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas
      ..drawArc(
        rect.shift(const Offset(0, 1)),
        d.startAngle,
        d.sweepAngle,
        false,
        stroke(colors.seamLight, _slot),
      )
      ..drawArc(
        rect,
        d.startAngle,
        d.sweepAngle,
        false,
        stroke(applianceDisplaySlot(colors), _slot),
      );
    final to = d.valueAngle - d.startAngle;
    if (to.abs() > 0) {
      canvas.drawArc(rect, d.startAngle, to, false, stroke(light, 2));
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.light != light ||
      old.radius != radius;
}

// The cap's side.
const double _cap = 32;

// The slot's width, as the slider's.
const double _slot = 6;
