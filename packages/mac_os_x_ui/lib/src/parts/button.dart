import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../paint/canvas.dart';
import '../paint/gel.dart';
import '../paint/gels.dart';
import '../paint/window_light.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';

/// A push button.
///
/// It turns blue while it is pressed. The [isDefault] one, such as OK in a
/// dialog, is always blue and breathes between dark and light, which stops with
/// Reduce Motion. Leave 12 pixels between two buttons.
///
/// ```dart
/// MacOsXButton(isDefault: true, onPressed: save, child: const Text('OK'))
/// ```
///
/// {@category Buttons}
class MacOsXButton extends StatelessWidget {
  /// A button with the text [child].
  const MacOsXButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDefault = false,
    this.isCancel = false,
    this.onLongPress,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// The text.
  final Widget child;

  /// A picture before the text, 16 pixels large. It grows with the text.
  final Widget? icon;

  /// Whether Return presses it from anywhere in its [MacOsXDefaults]. It is
  /// blue.
  final bool isDefault;

  /// Whether Escape presses it from anywhere in its [MacOsXDefaults].
  final bool isCancel;

  /// Called when it is held.
  final VoidCallback? onLongPress;

  /// The name for a screen reader, in place of the text.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOsXThemeData.buttonStyle].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `textStyle` and
  /// `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.buttonStyle];
    return MacOsXKeyedButton(
      isDefault: isDefault,
      isCancel: isCancel,
      onPressed: onPressed,
      builder: (context, keyed, onStatesChanged) => RawTapTargetPadding(
        child: RawButton(
          onPressed: onPressed,
          onLongPress: onLongPress,
          semanticLabel: semanticLabel,
          excludeSemantics: semanticLabel != null,
          focusNode: focusNode,
          autofocus: autofocus,
          statesController: statesController,
          onStatesChanged: onStatesChanged,
          mouseCursor: macOsXCursor(layers),
          builder: (context, states, _) {
            final look = RawStyleOf(layers, states);
            final text = theme.textTheme.body.merge(look.textStyle);
            final scale = macOsXScaleOf(context, text);
            final touched = MacOsXTheme.isTouched(context);
            final disabled = states.contains(WidgetState.disabled);
            final pressed =
                keyed.flashes || states.contains(WidgetState.pressed);
            final isActive = MacOsXWindowLight.of(context);
            final ink = macOsXInk(
              look.foregroundColor ?? theme.colors.text,
              disabled: disabled,
            );
            final words = macOsXLabel(
              child,
              style: text.copyWith(
                shadows: [
                  Shadow(
                    color: ink.withValues(alpha: ink.a * .2),
                    offset: Offset(0, scale),
                  ),
                ],
              ),
              color: ink,
              // Large text has no room in one line on a phone.
              maxLines: touched ? 2 : 1,
              textAlign: TextAlign.center,
            );
            final least =
                look.minimumSize ??
                (touched
                    ? Size(56 * scale, 40 / 21 * 14 * scale)
                    : Size(69 * scale, 21 * scale));
            final side = touched ? 20.0 : 16 * scale;
            final direction = Directionality.of(context);
            return MacOsXButtonFace(
              minSize: Size(least.width, math.max(least.height, 21 * scale)),
              scale: scale,
              light: switch ((isDefault, pressed)) {
                _ when disabled || !isActive => MacOsXButtonLight.clear,
                (true, true) => MacOsXButtonLight.deep,
                (true, _) when keyed.isHeld => MacOsXButtonLight.bright,
                (false, true) => MacOsXButtonLight.bright,
                _ when keyed.isBlue => MacOsXButtonLight.breathing,
                _ => MacOsXButtonLight.clear,
              },
              isDefault: isDefault,
              isDisabled: disabled,
              isFocused: states.contains(WidgetState.focused),
              child: Padding(
                padding:
                    look.padding(direction) ??
                    // The words stand a little above the middle.
                    EdgeInsets.fromLTRB(side, 2, side, 2 + scale),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: switch (icon) {
                    null => words,
                    final icon => Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Opacity(
                          opacity: disabled ? .5 : 1,
                          child: SizedBox.square(
                            dimension: macOsXLineOf(context, text),
                            child: FittedBox(child: icon),
                          ),
                        ),
                        Flexible(child: words),
                      ],
                    ),
                  },
                ),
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
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('isDefault', value: isDefault, ifTrue: 'default'));
  }
}

/// How a push button is lit.
enum MacOsXButtonLight {
  /// Without colour.
  clear,

  /// Blue, at its darkest.
  deep,

  /// Blue, at its lightest.
  bright,

  /// Blue, going from dark to light and back once a second.
  breathing,
}

/// The gel of a push button behind [child].
class MacOsXButtonFace extends StatefulWidget {
  /// The gel behind [child].
  const MacOsXButtonFace({
    super.key,
    required this.minSize,
    required this.scale,
    required this.light,
    this.isDefault = false,
    this.isDisabled = false,
    this.isFocused = false,
    required this.child,
  });

  /// The smallest size.
  final Size minSize;

  /// How much larger than with a mouse it is.
  final double scale;

  /// How it is lit.
  final MacOsXButtonLight light;

  /// Whether it is of the button that breathes when nothing else is held.
  final bool isDefault;

  /// Whether it is half see-through.
  final bool isDisabled;

  /// Whether it has the lines of the focus.
  final bool isFocused;

  /// What stands on it.
  final Widget child;

  @override
  State<MacOsXButtonFace> createState() => _MacOsXButtonFaceState();
}

class _MacOsXButtonFaceState extends State<MacOsXButtonFace> {
  // From dark to light and back, in as many steps as a screen of the time showed.
  static const int _steps = 28;

  // Where the clock stood when it began to breathe, so that it begins dark.
  double _start = 0;

  // How light the blue is, from 0 to 1. The same numbers come on the way back, so
  // that the triangles are worked out once.
  double _lightnessAt(double value) {
    final step = ((value - _start) * _steps).round() % _steps;
    final up = math.min(step, _steps - step);
    return (1 - math.cos(math.pi * up / (_steps / 2))) / 2;
  }

  Widget _face(BuildContext context, double lightness, Widget child) {
    final focus = MacOsXTheme.of(context).colors.focus;
    return MacOsXPaint(
      minSize: widget.minSize,
      painter: (canvas) {
        final width = canvas.size.width, height = canvas.size.height;
        final opacity = widget.isDisabled ? .5 : 1.0;
        canvas.gel(0, 0, width, height, switch (widget.light) {
          MacOsXButtonLight.clear => MacOsXGelLook(
            MacOsXGels.clear,
            opacity: opacity,
            scale: widget.scale,
          ),
          MacOsXButtonLight.deep => MacOsXGelLook(
            MacOsXGels.deep,
            scale: widget.scale,
          ),
          MacOsXButtonLight.bright => MacOsXGelLook(
            MacOsXGels.bright,
            scale: widget.scale,
          ),
          MacOsXButtonLight.breathing => MacOsXGelLook(
            MacOsXGels.deep,
            other: MacOsXGels.bright,
            mix: lightness,
            scale: widget.scale,
          ),
        });
        if (widget.isFocused) {
          canvas.ring(
            0,
            0,
            width,
            height,
            MacOsXRing(focus, radius: height / 2, scale: widget.scale),
          );
        }
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isDefault) return _face(context, 0, widget.child);
    final breathes =
        widget.light == MacOsXButtonLight.breathing &&
        !RawMotionPolicy.of(context).reduceMotion;
    // While it breathes only it is drawn again, and not what is round it.
    return RepaintBoundary(
      child: RawLoopBuilder(
        time: const Duration(seconds: 1),
        steps: _steps,
        running: breathes,
        builder: (context, value, child) {
          if (!breathes) _start = value;
          return _face(context, breathes ? _lightnessAt(value) : .5, child!);
        },
        child: widget.child,
      ),
    );
  }
}
