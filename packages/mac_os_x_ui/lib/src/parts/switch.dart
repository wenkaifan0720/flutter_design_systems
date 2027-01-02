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

/// A switch for something that is on or off at once, such as a setting on a
/// phone. On a desktop use a [MacOsXCheckbox].
///
/// ```dart
/// MacOsXSwitch(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value),
///   semanticLabel: 'Remind me',
/// )
/// ```
///
/// {@category Choices}
class MacOsXSwitch extends StatelessWidget {
  /// A switch.
  const MacOsXSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.onText = 'On',
    this.offText = 'Off',
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  });

  /// Whether it is on.
  final bool value;

  /// Called with the new value; null disables it.
  final ValueChanged<bool>? onChanged;

  /// The label.
  final Widget? label;

  /// The word on it while it is on. Translate it with [offText].
  final String onText;

  /// The word on it while it is off.
  final String offText;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOsXThemeData.switchStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle` for the label, and
  /// `mouseCursor`.
  final MacOsXStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final layers = [style, theme.switchStyle];
    final change = onChanged;
    return RawTapTargetPadding(
      alignment: label == null
          ? Alignment.center
          : AlignmentDirectional.centerStart,
      child: RawButton(
        role: RawButtonRole.toggleSwitch,
        onPressed: change == null ? null : () => change(!value),
        checked: value,
        selected: value,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        statesController: statesController,
        mouseCursor: macOsXCursor(layers),
        builder: (context, states, _) {
          final look = RawStyleOf(layers, states);
          final track = ExcludeSemantics(
            child: _Track(
              value: value,
              onChanged: change,
              onText: onText,
              offText: offText,
              states: states,
            ),
          );
          final words = label;
          if (words == null) return track;
          return Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              track,
              Flexible(
                child: macOsXLabel(
                  words,
                  style: theme.textTheme.body.merge(look.textStyle),
                  color: macOsXInk(
                    look.foregroundColor ?? theme.colors.text,
                    disabled: change == null,
                  ),
                  maxLines: null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('value', value: value, ifTrue: 'on', ifFalse: 'off'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<MacOsXStyle>('style', style, defaultValue: null),
      );
  }
}

// A gel that is blue up to the knob on it. On the side that the knob leaves open
// stands the word.
class _Track extends StatelessWidget {
  const _Track({
    required this.value,
    required this.onChanged,
    required this.onText,
    required this.offText,
    required this.states,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String onText, offText;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = MacOsXTheme.of(context);
    final c = theme.colors;
    final touched = MacOsXTheme.isTouched(context);
    final scale = macOsXScaleOf(context, theme.textTheme.body);
    final small = theme.textTheme.caption;
    final words = small.copyWith(
      fontSize: small.fontSize! * (touched ? 12 / 13 : 10 / 11),
      fontWeight: FontWeight.w700,
    );
    final disabled = onChanged == null;
    final height = 20 * scale, knob = 18.6 * scale;
    // The words' side is wide enough for the longer one.
    final open = math
        .max(
          23 * scale,
          math.max(
                macOsXWidthOf(context, onText, words),
                macOsXWidthOf(context, offText, words),
              ) +
              9 * scale,
        )
        .ceilToDouble();
    final width = open + knob + 1.5 * scale;
    final ink = macOsXInk(c.text, disabled: disabled);
    Widget word(String text) => SizedBox(
      width: open,
      child: Center(
        child: Text(text, maxLines: 1, style: words.copyWith(color: ink)),
      ),
    );
    return RawSwitchDrag(
      value: value,
      onChanged: onChanged,
      travel: open,
      builder: (context, held) => TweenAnimationBuilder<double>(
        tween: Tween(end: held.position),
        duration: held.isHeld || rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        builder: (context, position, _) {
          final at = position * open;
          final opacity = disabled ? .5 : 1.0;
          final middle = at + .75 * scale + knob / 2;
          return MacOsXPaint(
            painter: (canvas) {
              if (position < 1) {
                canvas.gel(
                  0,
                  0,
                  width,
                  height,
                  MacOsXGelLook(
                    MacOsXGels.clear,
                    scale: scale,
                    opacity: opacity,
                    from: position == 0 ? 0 : middle,
                  ),
                );
              }
              if (position > 0) {
                canvas.gel(
                  0,
                  0,
                  width,
                  height,
                  MacOsXGelLook(
                    MacOsXGels.deep,
                    scale: scale,
                    opacity: opacity,
                    to: position == 1 ? double.infinity : middle,
                  ),
                );
              }
            },
            foregroundPainter: (canvas) {
              canvas.gel(
                at + .75 * scale,
                .4 * scale,
                knob,
                19.2 * scale,
                MacOsXGelLook(
                  states.contains(WidgetState.pressed)
                      ? MacOsXGels.radioPressed
                      : MacOsXGels.radio,
                  scale: 1.35 * scale,
                ),
              );
              if (states.contains(WidgetState.focused)) {
                canvas.ring(
                  0,
                  0,
                  width,
                  height,
                  MacOsXRing(c.focus, radius: height / 2, scale: scale),
                );
              }
            },
            child: SizedBox(
              width: width,
              height: height,
              child: ClipRect(
                child: Stack(
                  children: [
                    PositionedDirectional(
                      start: at - open,
                      top: 0,
                      bottom: 0,
                      child: word(onText),
                    ),
                    PositionedDirectional(
                      start: at + width - open,
                      top: 0,
                      bottom: 0,
                      child: word(offText),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
