import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A slider for a value between [min] and [max], with a mark for each step.
///
/// It is as wide as the space it gets.
///
/// ```dart
/// MacOsXSlider(
///   value: speed,
///   divisions: 4,
///   onChanged: (value) => setState(() => speed = value),
///   semanticLabel: 'Speed',
/// )
/// ```
///
/// {@category Forms}
class MacOsXSlider extends StatelessWidget {
  /// A slider at [value].
  const MacOsXSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeStart,
    this.onChangeEnd,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// The value.
  final double value;

  /// Called with the new value; null disables it.
  final ValueChanged<double>? onChanged;

  /// The smallest value.
  final double min;

  /// The largest value.
  final double max;

  /// The number of steps, each with a mark; null allows every value and has no
  /// marks.
  final int? divisions;

  /// Called with the value when the user begins to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user lets go.
  final ValueChanged<double>? onChangeEnd;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How a screen reader says a value; null says the percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Holds its states, for you to listen to; null creates one.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOsXThemeData.sliderStyle].
  ///
  /// Uses only `foregroundColor`, for the marks, and `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.sliderStyle];
    final divisions = this.divisions;
    final scale = macOsXScaleOf(context, theme.textTheme.body);
    final knob = const Size(15, 16) * scale;
    final height = knob.height + (divisions == null ? 0 : 8 * scale);
    return RawSlider(
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      onChanged: onChanged,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      semanticLabel: semanticLabel,
      semanticFormatterCallback: semanticFormatterCallback,
      focusNode: focusNode,
      autofocus: autofocus,
      statesController: statesController,
      mouseCursor: macOsXCursor(layers),
      thumbSize: Size(
        knob.width + 2 * scale,
        math.max(height, RawTapTargets.of(context).sizeOn().height),
      ),
      trackBuilder: (context, details) {
        final states = details.states;
        final look = RawStyleOf(layers, states);
        final disabled = states.contains(WidgetState.disabled);
        final opacity = disabled ? .5 : 1.0;
        final held =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged);
        return MacOsXPaint(
          painter: (canvas) {
            final width = canvas.size.width;
            final y = canvas.snap((canvas.size.height - height) / 2);
            // The track goes on a little beyond the knob at both ends.
            final travel = width - knob.width - 2 * scale;
            canvas.gel(
              0,
              y + 5 * scale,
              width,
              7 * scale,
              MacOsXGelLook(MacOsXGels.track, opacity: opacity, scale: scale),
            );
            if (divisions != null) {
              final mark = macOsXInk(
                look.foregroundColor ?? c.separator,
                disabled: disabled,
              );
              for (var i = 0; i <= divisions; i++) {
                canvas.rect(
                  scale + (knob.width - 1) / 2 + travel * i / divisions,
                  y + 18 * scale,
                  1,
                  6 * scale,
                  mark,
                );
              }
            }
            final x = canvas.snap(scale + travel * details.fraction);
            canvas.gel(
              x,
              y,
              knob.width,
              knob.height,
              MacOsXGelLook(
                held ? MacOsXGels.knobPressed : MacOsXGels.knob,
                opacity: opacity,
                scale: scale,
              ),
            );
            if (states.contains(WidgetState.focused)) {
              canvas.ring(
                x,
                y,
                knob.width,
                knob.height,
                MacOsXRing(c.focus, radius: knob.width / 2, scale: scale),
              );
            }
          },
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
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}
