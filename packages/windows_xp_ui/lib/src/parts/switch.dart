import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'panel_looks.dart';

/// A switch for something that is on or off at once, such as a setting on a
/// phone. It is green while it is on, and says so in a word. On a desktop, and in a form with an OK button, use a [WinXpCheckbox].
///
/// ```dart
/// WinXpSwitch(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value),
///   semanticLabel: 'Remind me',
/// )
/// ```
///
/// {@category Choices}
class WinXpSwitch extends StatelessWidget {
  /// A switch.
  const WinXpSwitch({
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

  /// Its style, over [WinXpThemeData.switchStyle].
  ///
  /// Uses only `backgroundColor`, which is the colour while it is on,
  /// `foregroundColor` and `textStyle` for the label, and `mouseCursor`.
  final WinXpStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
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
        mouseCursor: winXpCursor(layers),
        builder: (context, states, _) {
          final look = WinXpStyleOf(layers, states);
          return WinXpFocusDots(
            focused: states.contains(WidgetState.focused),
            builder: (context, focused) {
              final track = ExcludeSemantics(
                child: _Track(
                  value: value,
                  onChanged: change,
                  onText: onText,
                  offText: offText,
                  look: look,
                  focused: focused && label == null,
                  hovered: states.contains(WidgetState.hovered),
                ),
              );
              final words = label;
              if (words == null) return track;
              final text = winXpLabel(
                context,
                words,
                style: look.text(theme.textTheme.body),
                color: change == null
                    ? theme.colors.disabledText
                    : look.foregroundColor ?? theme.colors.text,
                maxLines: null,
              );
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  track,
                  Flexible(
                    child: winXpPadding(
                      context,
                      WinXpPaint(
                        painter: (canvas) {
                          if (!focused) return;
                          canvas.dots(
                            0,
                            0,
                            canvas.width,
                            canvas.height,
                            (_, _) => theme.colors.text,
                          );
                        },
                        child: winXpPadding(
                          context,
                          text,
                          start: 2,
                          top: 1,
                          end: 2,
                          bottom: 1,
                        ),
                      ),
                      start: 6,
                    ),
                  ),
                ],
              );
            },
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
        DiagnosticsProperty<WinXpStyle>('style', style, defaultValue: null),
      );
  }
}

// A track with the thumb on it, which is as high. On the side that the thumb
// leaves open stands the word.
class _Track extends StatelessWidget {
  const _Track({
    required this.value,
    required this.onChanged,
    required this.onText,
    required this.offText,
    required this.look,
    required this.focused,
    required this.hovered,
  });

  final bool value, focused, hovered;
  final ValueChanged<bool>? onChanged;
  final String onText, offText;
  final WinXpStyleOf look;

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final touched = WinXpTheme.isTouched(context);
    final words = theme.textTheme.caption.copyWith(fontWeight: FontWeight.w700);
    final line = winXpLineOf(context, words);
    final disabled = onChanged == null;
    final thumb = touched ? 34 : 21;
    // The words' side is as wide as the thumb or wider.
    final open = math.max(
      touched ? 32 : 21,
      math.max(
            winXpWidthOf(context, onText, words),
            winXpWidthOf(context, offText, words),
          ) +
          8,
    );
    final width = thumb + open;
    final height = math.max(touched ? 32 : 21, line + 6);
    final grooves = touched ? 12 : 9;
    final on = winXpSwitchLook(
      c,
      height,
      isOn: true,
      disabled: disabled,
      surface: look.backgroundColor,
    );
    final off = winXpSwitchLook(c, height, isOn: false, disabled: disabled);
    final face = winXpSwitchThumbLook(
      c,
      height,
      disabled: disabled,
      hovered: hovered,
    );
    final grip = winXpThumbGrip(c);
    Widget side(String text, Color color) => SizedBox(
      width: grid.size(open),
      child: winXpLabel(
        context,
        Text(text),
        style: words,
        color: color,
        alignment: Alignment.center,
      ),
    );
    return RawSwitchDrag(
      value: value,
      onChanged: onChanged,
      travel: grid.size(open),
      builder: (context, held) => TweenAnimationBuilder<double>(
        tween: Tween(end: held.position),
        duration: held.isHeld || rawReduceMotionOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 100),
        builder: (context, position, _) {
          // Where the thumb begins, in whole pixels.
          final at = (position * open).round();
          return WinXpPaint(
            size: (width, height),
            painter: (canvas) {
              canvas.surface(off);
              // Its end is below the thumb.
              if (at > 0) {
                canvas.surface(
                  on,
                  area: (x: 0, y: 0, w: at + thumb - 4, h: height),
                );
              }
            },
            foregroundPainter: (canvas) {
              canvas.surface(face, area: (x: at, y: 0, w: thumb, h: height));
              final top = (height - grooves) ~/ 2;
              if (!disabled) {
                for (final x in const [-4, 0, 4]) {
                  canvas.rect(at + thumb ~/ 2 + x, top, 1, grooves, grip);
                }
              }
              if (focused) {
                canvas.dots(at + 3, 3, thumb - 6, height - 6, (_, _) => c.text);
              }
            },
            child: ClipRect(
              child: Stack(
                children: [
                  for (final (from, word) in [
                    (
                      at - open,
                      side(
                        onText,
                        disabled ? c.disabledText : winXpSwitchWord(c),
                      ),
                    ),
                    (
                      at + thumb,
                      side(
                        offText,
                        disabled ? c.disabledText : c.secondaryText,
                      ),
                    ),
                  ])
                    PositionedDirectional(
                      start: grid.size(from),
                      top: 0,
                      bottom: 0,
                      child: word,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
