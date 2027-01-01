import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

/// A slider, to choose a number in a range.
///
/// Give it a [label] to show the value while it is dragged.
///
/// ```dart
/// PixelSlider(value: goal, min: 1, max: 12, divisions: 11, onChanged: (v) => setState(() => goal = v))
/// ```
///
/// {@category Forms}
class PixelSlider extends StatelessWidget {
  /// A slider for [value].
  const PixelSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(min < max);

  /// The value.
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; when null, any value can be chosen.
  final int? divisions;

  /// The value as a text, shown above the thumb while it is dragged.
  final String? label;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes the value for a screen reader; null reads a percentage.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.sliderStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final shown = label;
    final layers = [style, theme.sliderStyle];
    final relief = PixelStyleOf(layers, const {}).relief(theme.relief);
    return SizedBox(
      height: grid.art(14),
      child: RawSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        thumbSize: Size(grid.art(10), grid.art(14)),
        trackBuilder: (context, details) => PixelPaint(
          painter: (canvas) {
            final disabled = !details.enabled;
            final ty = (canvas.height - 5) ~/ 2;
            final inset = grid.round(details.inset);
            canvas.well(
              colors: c,
              effects: relief,
              corner: PixelCorners.small,
              y: ty,
              h: 5,
              disabled: disabled,
            );
            final span = canvas.width - 2 * inset;
            final at = inset + (span * details.fraction).round();
            final fill = PixelStyleOf(layers, {
              if (disabled) WidgetState.disabled,
            }).ramp(c.fill);
            if (!disabled) {
              final x0 = canvas.rtl ? canvas.width - at : 1;
              final x1 = canvas.rtl ? canvas.width - 1 : at;
              canvas.rect(x0, ty + 1, x1 - x0, 3, fill.face);
              if (relief.bevels) {
                canvas.rect(x0, ty + 1, x1 - x0, 1, fill.light);
              }
            }
            final marks = details.divisions != null && details.divisions! <= 12
                ? details.divisions!
                : 4;
            for (var i = 0; i <= marks; i++) {
              canvas.rect(
                inset + (span * i / marks).round(),
                canvas.height - 1,
                1,
                1,
                c.textFaint,
              );
            }
          },
        ),
        thumbBuilder: (context, details) {
          final states = {...details.states, ...details.thumbStates};
          final disabled = !details.enabled;
          final pressed =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.dragged);
          final hovered = states.contains(WidgetState.hovered);
          final look = PixelStyleOf(layers, states);
          final thumb = PixelPaint(
            size: (10, 14),
            painter: (canvas) {
              final t = PixelShape.box(10, 10, PixelCorners.large);
              final r = c.surface;
              final face = disabled
                  ? c.well.face
                  : pressed
                  ? r.shade
                  : hovered
                  ? Color.lerp(r.light, r.face, 0.5)!
                  : (c.isDark ? const Color(0xFFF4F4FF) : r.light);
              canvas.shape(t, face, dy: 2);
              if (look.relief(theme.relief).bevels && !disabled) {
                final (light, shade) = t.erode().bevel(rtl: canvas.rtl);
                canvas
                  ..runs(light, const Color(0xFFFFFFFF), dy: 2)
                  ..runs(
                    shade,
                    c.isDark ? const Color(0xFFB8BCE0) : c.well.band,
                    dy: 2,
                  );
              }
              canvas.runs(
                t.outline(),
                disabled ? c.textFaint : look.outline(c.well.edge),
                dy: 2,
              );
              if (pressed) {
                canvas.shape(
                  PixelShape.box(2, 2),
                  look.ramp(c.fill).face,
                  dx: 4,
                  dy: 6,
                );
              }
            },
          );
          return PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            insets: const EdgeInsets.only(top: 2, bottom: 2),
            child: thumb,
          );
        },
        valueIndicatorBuilder: shown == null
            ? null
            : (context, details) => PixelPaint(
                painter: (canvas) => canvas.window(
                  colors: c,
                  effects: relief,
                  corner: PixelCorners.small,
                  raised: false,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: grid.art(3),
                    vertical: grid.art(2),
                  ),
                  child: pixelLabel(
                    Text(shown),
                    style: theme.textTheme.label,
                    color: c.text,
                  ),
                ),
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}
