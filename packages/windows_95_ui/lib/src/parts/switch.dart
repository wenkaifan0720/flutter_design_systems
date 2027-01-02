import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A switch for something that is on or off at once, such as a setting on a
/// phone. On a desktop, and in a form with an OK button, use a [Win95Checkbox].
///
/// ```dart
/// Win95Switch(
///   value: reminders,
///   onChanged: (value) => setState(() => reminders = value),
///   semanticLabel: 'Remind me',
/// )
/// ```
///
/// {@category Choices}
class Win95Switch extends StatelessWidget {
  /// A switch.
  const Win95Switch({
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

  /// The word on it while it is on, such as "On". Without one it has the line of a
  /// power switch, which needs no translation. Give it together with [offText].
  final String onText;

  /// The word on it while it is off. Without one it has the ring of a power switch.
  final String offText;

  /// The name for a screen reader; the label when null.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [Win95ThemeData.switchStyle].
  ///
  /// Uses only `backgroundColor`, which is the colour while it is on,
  /// `foregroundColor` and `textStyle` for the label, and `mouseCursor`.
  final Win95Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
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
        mouseCursor: win95Cursor(layers),
        builder: (context, states, _) {
          final look = Win95StyleOf(layers, states);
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
          final text = win95Label(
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
                child: win95Padding(
                  context,
                  Win95Paint(
                    painter: (canvas) {
                      if (!focused) return;
                      canvas.dots(
                        0,
                        0,
                        canvas.width,
                        canvas.height,
                        theme.colors.text,
                      );
                    },
                    child: win95Padding(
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
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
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

  static final Win95Bitmap _line = Win95Bitmap(const [
    '##',
    '##',
    '##',
    '##',
    '##',
    '##',
    '##',
  ]);

  static final Win95Bitmap _ring = Win95Bitmap(const [
    '..###..',
    '.#...#.',
    '#.....#',
    '#.....#',
    '#.....#',
    '.#...#.',
    '..###..',
  ]);
  final Win95StyleOf look;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final touched = Win95Theme.isTouched(context);
    final plain = theme.textTheme.caption;
    final bold = plain.copyWith(fontWeight: FontWeight.w700);
    final line = win95LineOf(context, plain);
    final disabled = onChanged == null;
    final thumb = touched ? 28 : 16;
    final times = win95TimesOf(context, plain);
    final words = math.max(
      onText.isEmpty ? 2 * times : win95WidthOf(context, onText, bold),
      offText.isEmpty ? 7 * times : win95WidthOf(context, offText, plain),
    );
    // The words' side is as wide as the thumb or wider.
    final open = math.max(touched ? 30 : 20, words + 6);
    final width = 4 + thumb + open;
    final height = math.max(touched ? 30 : 17, line + 4);
    final inner = height - 4;
    final grooves = touched ? 12 : 7;
    Widget side(String text, Win95Bitmap sign, TextStyle style, Color color) =>
        SizedBox(
          width: grid.size(open),
          child: text.isEmpty
              ? Win95Paint(
                  painter: (canvas) => canvas.bitmap(
                    sign,
                    (canvas.width - sign.width * times) ~/ 2,
                    (canvas.height - sign.height * times) ~/ 2,
                    color,
                    times: times,
                  ),
                )
              : win95Label(
                  context,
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
            : const Duration(milliseconds: 100),
        builder: (context, position, _) {
          // Where the thumb begins, in whole pixels.
          final at = (position * open).round();
          return Win95Paint(
            size: (width, height),
            painter: (canvas) => canvas
              ..rect(0, 0, width, height, disabled ? c.face : c.field)
              ..rect(
                0,
                0,
                2 + at,
                height,
                disabled ? c.face : look.backgroundColor ?? c.selection,
              )
              ..edge(Win95Edge.field, c),
            foregroundPainter: (canvas) {
              final x = 2 + at;
              canvas
                ..rect(x, 2, thumb, inner, c.face)
                ..edge(
                  Win95Edge.window,
                  c,
                  area: (x: x, y: 2, w: thumb, h: inner),
                );
              for (var i = 0; i < 3; i++) {
                final groove = x + (thumb - 10) ~/ 2 + 4 * i;
                final top = (height - grooves) ~/ 2;
                canvas
                  ..rect(groove, top, 1, grooves, c.light)
                  ..rect(groove + 1, top, 1, grooves, c.shadow);
              }
              if (focused) {
                canvas.dots(x + 3, 5, thumb - 6, inner - 6, c.text);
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
                          bold,
                          disabled ? c.disabledText : c.onSelection,
                        ),
                      ),
                      (
                        at + thumb,
                        side(
                          offText,
                          _ring,
                          plain,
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
            ),
          );
        },
      ),
    );
  }
}
