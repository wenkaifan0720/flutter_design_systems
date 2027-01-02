import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'window_scope.dart';

/// A switch for something that is on or off at once, such as a setting on a
/// phone. On a desktop, and in a form with an OK button, use a [MacOs9Checkbox].
///
/// ```dart
/// MacOs9Switch(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value),
///   semanticLabel: 'Remind me',
/// )
/// ```
///
/// {@category Choices}
class MacOs9Switch extends StatelessWidget {
  /// A switch.
  const MacOs9Switch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.onText = '',
    this.offText = '',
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

  /// A word on it while it is on, such as On. Empty draws the line of a power
  /// switch, which needs no translation. Give it together with [offText].
  final String onText;

  /// A word on it while it is off. Empty draws the ring of a power switch.
  final String offText;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [MacOs9ThemeData.switchStyle].
  ///
  /// Uses only `backgroundColor`, which is the colour while it is on,
  /// `foregroundColor` and `textStyle` for the label, and `mouseCursor`.
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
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
        mouseCursor: macOs9Cursor(layers),
        builder: (context, own, _) {
          final states = macOs9Shown(context, own);
          final look = MacOs9StyleOf(layers, states);
          final focused = states.contains(WidgetState.focused);
          final track = ExcludeSemantics(
            child: _Track(
              value: value,
              onChanged: change,
              onText: onText,
              offText: offText,
              look: look,
              focused: focused && label == null,
            ),
          );
          final words = label;
          if (words == null) return track;
          final text = macOs9Label(
            words,
            style: look.text(theme.textTheme.body),
            color: change == null
                ? theme.colors.disabledText
                : look.foregroundColor ?? theme.colors.text,
            maxLines: null,
          );
          return MacOs9Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              track,
              Flexible(
                child: macOs9Padding(
                  context,
                  MacOs9Paint(
                    painter: (canvas) {
                      if (!focused) return;
                      macOs9FocusLines(
                        canvas,
                        0,
                        1,
                        canvas.width,
                        canvas.height - 2,
                        theme.colors.focus,
                      );
                    },
                    child: macOs9Padding(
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
        DiagnosticsProperty<MacOs9Style>('style', style, defaultValue: null),
      );
  }
}

// A sunk track with the raised thumb on it. On the side that the thumb leaves
// open stands the word.
class _Track extends StatelessWidget {
  const _Track({
    required this.value,
    required this.onChanged,
    required this.onText,
    required this.offText,
    required this.look,
    required this.focused,
  });

  final bool value, focused;
  final ValueChanged<bool>? onChanged;
  final String onText, offText;
  final MacOs9StyleOf look;

  // The signs of a power switch, in the height of a capital letter.
  static final MacOs9Picture _line = MacOs9Picture(List.filled(9, 'II'));
  static final MacOs9Picture _ring = MacOs9Picture(const [
    '..IIIII..',
    '.II...II.',
    'II.....II',
    'I.......I',
    'I.......I',
    'I.......I',
    'II.....II',
    '.II...II.',
    '..IIIII..',
  ]);

  @override
  Widget build(BuildContext context) {
    final c = MacOs9Theme.of(context).colors;
    final s = c.shades;
    final grid = MacOs9Grid.of(context);
    final touched = MacOs9Theme.isTouched(context);
    final style = macOs9SmallTitle(context);
    final disabled = look.states.contains(WidgetState.disabled);
    final thumb = touched ? 30 : 18;
    final times = macOs9TimesOf(context, style);
    int widthOf(String text, MacOs9Picture sign) =>
        text.isEmpty ? sign.width * times : macOs9WidthOf(context, text, style);
    final words = math.max(widthOf(onText, _line), widthOf(offText, _ring));
    // The words' side is as wide as the thumb or wider.
    final open = math.max(touched ? 33 : 22, words + 8);
    // Round both is a line, and round that the edge of something sunk.
    final width = thumb + open + 3;
    final height =
        math.max(touched ? 30 : 18, macOs9LineOf(context, style) + 2) + 2;
    final ribs = touched ? 11 : 6;
    Widget side(String text, MacOs9Picture sign, Color color) => SizedBox(
      width: grid.size(open),
      child: text.isEmpty
          ? MacOs9Align(
              child: MacOs9GridScope(
                grid: times == 1 ? grid : grid.enlarged(times),
                child: MacOs9Paint(
                  size: (sign.width, sign.height),
                  painter: (canvas) =>
                      canvas.picture(sign, 0, 0, c, color: color),
                ),
              ),
            )
          : macOs9Label(
              Text(text),
              style: style,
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
            : const Duration(milliseconds: 80),
        builder: (context, position, _) {
          // Where the thumb begins, in whole pixels.
          final at = (position * open).round();
          return MacOs9Paint(
            size: (width, height),
            painter: (canvas) {
              if (focused) {
                macOs9FocusLines(canvas, 1, 1, width - 2, height - 2, c.focus);
              } else {
                canvas
                  ..rect(0, 0, width - 1, height - 1, s[8])
                  ..rect(1, 1, width - 1, height - 1, s[15]);
              }
              canvas.rect(
                1,
                1,
                width - 2,
                height - 2,
                disabled ? s[8] : macOs9BoxLine(c),
              );
              void ground(int x, int w, Color color, Color shade) => canvas
                ..rect(x, 2, w, height - 4, color)
                ..rect(x, 2, w, 1, shade);
              if (disabled) {
                ground(2, width - 4, c.face, c.face);
                return;
              }
              final on = look.backgroundColor ?? c.highlight;
              ground(2, at, on, Color.lerp(on, s[0], .4)!);
              ground(at + 2, width - 4 - at, s[10], s[7]);
              canvas.rect(
                2,
                2,
                1,
                height - 4,
                at > 0 ? Color.lerp(on, s[0], .4)! : s[7],
              );
            },
            foregroundPainter: (canvas) {
              final x = 1 + at, h = height - 2;
              if (disabled) {
                canvas
                  ..rect(x, 1, thumb, h, s[8])
                  ..rect(x + 1, 2, thumb - 2, h - 2, c.face);
                return;
              }
              // It takes the accent as soon as it stands nearer to on.
              final a = c.accent;
              final (face, light, shade, rib) = position > .5
                  ? (a.base, a.light, a.dark, a.deep)
                  : (c.face, s[15], s[9], s[7]);
              canvas
                ..rect(x, 1, thumb, h, macOs9BoxLine(c))
                ..rect(x + 1, 2, thumb - 2, h - 2, face)
                ..rect(x + 1, 2, thumb - 3, 1, light)
                ..rect(x + 1, 2, 1, h - 3, light)
                ..rect(x + thumb - 2, 3, 1, h - 3, shade)
                ..rect(x + 2, h - 1, thumb - 3, 1, shade);
              final count = touched ? 4 : 3;
              final first = x + (thumb - 3 * count + 1) ~/ 2;
              final top = 1 + (h - ribs) ~/ 2;
              for (var i = 0; i < count; i++) {
                canvas
                  ..rect(first + i * 3, top - 1, 1, ribs, light)
                  ..rect(first + i * 3 + 1, top, 1, ribs, rib);
              }
            },
            child: Padding(
              padding: EdgeInsets.all(grid.size(2)),
              child: ClipRect(
                child: Stack(
                  children: [
                    for (final (from, word) in [
                      (
                        at - open,
                        side(
                          onText,
                          _line,
                          disabled ? c.disabledText : const Color(0xFFFFFFFF),
                        ),
                      ),
                      (
                        at + thumb - 1,
                        side(
                          offText,
                          _ring,
                          disabled ? c.disabledText : c.text,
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
            ),
          );
        },
      ),
    );
  }
}
