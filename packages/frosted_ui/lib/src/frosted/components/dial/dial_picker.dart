/// Frosted's dial picker: [FrostedDialPicker], the gauge's glass tube with
/// the slider's knob riding it.
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/knob.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';

export 'package:ui_core/ui_core.dart' show RawDialDetails;

/// A number set round a dial, as a thermostat's: the gauge's glass tube bent
/// to an open arc, filled to the value with the iris hue under the tube's
/// sheen, and the slider's white knob riding it at the value. The value in
/// the stat figures inside the arc, [label] under it, the scale's ends under
/// the arc's.
///
/// Drag round the arc, or press where the value should be. With the dial
/// focused the arrow keys move a [step], Page Up and Page Down a [pageStep],
/// Home and End to the ends; held by the keys, the frost round the knob
/// clears and the knob grows, as the slider's does, and a little under a
/// resting pointer. A screen reader hears a slider named [semanticLabel]
/// (else [label]) with the value as [format] writes it ("21 °C"). Right to
/// left the arc runs the other way. Inside a field in error the hue turns
/// coral and the value takes the over text colour.
///
/// ```dart
/// FrostedDialPicker(value: 21, min: 10, max: 30, step: 0.5, label: 'Living room', onChanged: setTarget)
/// ```
class FrostedDialPicker extends StatelessWidget {
  /// A dial picker at [value].
  const FrostedDialPicker({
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

  /// The value in words, written in the middle and under the arc's ends and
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
    // The dial stands straight on the page: the page's ink.
    final t = FrostedTheme.pageOf(context);
    final type = t.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    String written(double v) =>
        format?.call(v, words) ?? words.formatDecimal(v);
    // The dial stands where its column starts, as a slider does, never
    // centred in it; off, it is drawn off once, as one thing.
    return FrostedDim(
      off: onChanged == null,
      child: Align(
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
            final keyed = states.contains(WidgetState.focused);
            final pointed =
                enabled &&
                (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.dragged) ||
                    states.contains(WidgetState.pressed));
            // The knob, held by the keys at its largest, stays inside the
            // dial.
            const reach = _knob * frostedKnobHeld / 2 + 2;
            final radius = size / 2 - reach;
            final centre = Offset(size / 2, size / 2);
            final at = centre + RawGaugeDetails.offsetOf(d.valueAngle, radius);
            final hue = error ? t.hues.coral : t.hues.iris;
            final quiet = type.labelMedium.copyWith(
              color: t.colorScheme.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
            // An end of the scale written under where the arc ends.
            Widget end(double v) {
              final x = centre + RawGaugeDetails.offsetOf(d.angleOf(v), radius);
              const width = 56.0;
              return Positioned(
                left: (x.dx - width / 2).clamp(0, size - width),
                top: x.dy + _thick / 2 + FrostedSpacing.s8,
                bottom: 0,
                width: width,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.topCenter,
                  child: Text(written(v), maxLines: 1, style: quiet),
                ),
              );
            }

            // The knob: the slider's, white in its shadow, a white
            // reflection on its rim.
            final knobColor = t.colorScheme.toggleKnob.computeLuminance() > .5
                ? t.colorScheme.toggleKnob
                : t.colorScheme.textPrimary;
            final motion = FrostedMotion.of(context);
            return SizedBox.square(
              dimension: size,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _DialPainter(
                        details: d,
                        colors: t,
                        hue: hue,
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
                        reach + _thick + FrostedSpacing.s8,
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                d.label,
                                maxLines: 1,
                                style: type.stat.copyWith(
                                  color: error
                                      ? t.colorScheme.over
                                      : t.colorScheme.textPrimary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              if (label case final words?)
                                Text(
                                  words,
                                  maxLines: 1,
                                  style: type.labelMedium.copyWith(
                                    color: t.colorScheme.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  end(min),
                  end(max),
                  // The knob at the value: held by the keys the frost round
                  // it clears and it grows, as the slider's knob does.
                  Positioned(
                    left: at.dx - _knob / 2,
                    top: at.dy - _knob / 2,
                    width: _knob,
                    height: _knob,
                    child: IgnorePointer(
                      child: FrostedFocusRing(
                        shown: keyed,
                        hovered: pointed,
                        radius: _knob / 2,
                        child: AnimatedScale(
                          scale: keyed
                              ? frostedKnobHeld
                              : pointed
                              ? frostedKnobPointed
                              : 1,
                          duration: motion.fast,
                          curve: motion.curve,
                          child: FrostedGlass(
                            material: FrostedMaterial.paint,
                            radius: BorderRadius.circular(_knob / 2),
                            color: knobColor,
                            edge: t.glass.rim,
                            edges: const EdgeInsets.all(FrostedStrokes.regular),
                            shadows: t.shadows.toggleKnob,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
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

// The tube's thickness (the gauge's) and the knob's side (the slider's).
const double _thick = FrostedChromeMetrics.tubeLarge;
const double _knob = FrostedChromeMetrics.sliderThumb;

// The tube: its ring, its track, the hue to the value and the sheen along
// the hue's outer edge: the gauge's.
class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.details,
    required this.colors,
    required this.hue,
    required this.thick,
    required this.radius,
  });

  final RawDialDetails details;
  final FrostedThemeData colors;
  final FrostedHue hue;
  final double thick;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final d = details;
    final t = colors;
    final centre = Offset(size.width / 2, size.width / 2);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    Paint tube(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas
      ..drawArc(
        rect,
        d.startAngle,
        d.sweepAngle,
        false,
        tube(thick + 2 * FrostedChromeMetrics.outline)
          ..color = t.sheens.tubeRing,
      )
      ..drawArc(
        rect,
        d.startAngle,
        d.sweepAngle,
        false,
        tube(thick)..color = t.glass.track,
      );
    final sweep = d.valueAngle - d.startAngle;
    if (sweep.abs() < 1e-6) return;
    canvas
      ..drawArc(
        rect,
        d.startAngle,
        sweep,
        false,
        tube(thick)
          ..shader = ui.Gradient.linear(rect.bottomLeft, rect.topRight, [
            hue.b,
            hue.a,
          ]),
      )
      ..drawArc(
        Rect.fromCircle(center: centre, radius: radius + thick / 4),
        d.startAngle,
        sweep,
        false,
        tube(thick / 3)..color = t.sheens.tubeSheen,
      );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.details != details ||
      old.colors != colors ||
      old.hue != hue ||
      old.thick != thick ||
      old.radius != radius;
}
