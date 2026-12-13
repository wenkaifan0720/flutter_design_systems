import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';

/// A slider: a thin track of light, lit up to the value, and a knob of
/// light that brightens under the pointer and while dragged.
///
/// ```dart
/// HologramSlider(value: focus, onChanged: (v) => setState(() => focus = v), semanticLabel: 'Focus time')
/// ```
///
/// {@category Parts}
class HologramSlider extends StatelessWidget {
  /// A slider of [value] between [min] and [max].
  const HologramSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(min < max);

  /// The value.
  final double value;

  /// Called as it moves; null disables it.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most value.
  final double max;

  /// How many steps the range has, or null for any value.
  final int? divisions;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Called as a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus first.
  final bool autofocus;

  /// Its style over the theme's: `sideColor` (the light).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final layers = [style, theme.sliderStyle];
    const knob = 20.0;
    return SizedBox(
      height: 40,
      child: RawSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        semanticLabel: semanticLabel,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        thumbSize: const Size(knob, knob),
        trackBuilder: (context, details) {
          final look = RawStyleOf(layers, details.states);
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final quiet = {if (!details.enabled) WidgetState.disabled};
          return LayoutBuilder(
            builder: (context, box) {
              final span = math.max(0.0, box.maxWidth - 2 * details.inset);
              final lit = span * details.fraction;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: details.inset - 3,
                    right: details.inset - 3,
                    child: HologramSurface(
                      kind: HologramSurfaceKind.track,
                      states: quiet,
                      color: look.sideColor,
                      radius: 3,
                      child: const SizedBox(height: 6),
                    ),
                  ),
                  if (lit > 0.5)
                    Positioned(
                      left: rtl ? null : details.inset - 3,
                      right: rtl ? details.inset - 3 : null,
                      width: lit + 6,
                      child: HologramSurface(
                        kind: HologramSurfaceKind.track,
                        states: {...quiet, WidgetState.selected},
                        color: look.sideColor,
                        radius: 3,
                        child: const SizedBox(height: 6),
                      ),
                    ),
                ],
              );
            },
          );
        },
        thumbBuilder: (context, details) {
          final states = details.thumbStates;
          final look = RawStyleOf(layers, states);
          return HologramSurface(
            kind: HologramSurfaceKind.knob,
            states: {
              ...states,
              if (states.contains(WidgetState.dragged)) WidgetState.pressed,
              if (details.enabled) WidgetState.selected,
            },
            color: look.sideColor,
            radius: knob / 2,
            child: const SizedBox.square(dimension: knob),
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
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 1));
  }
}
