import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'text_field.dart';
import 'window_scope.dart';

/// A field with two little arrows beside it, one over the other, to change what
/// is in it. With a finger they stand side by side, large enough each.
class MacOs9Arrows extends StatelessWidget {
  /// [field] with its arrows, two [MacOs9ArrowFace]s that can be pressed.
  const MacOs9Arrows({
    super.key,
    required this.field,
    required this.focusNode,
    required this.decrement,
    required this.increment,
  });

  /// The field, a [MacOs9TextField].
  final Widget field;

  /// The focus node of the field, which a press of the mouse brings the keyboard
  /// to. A finger doesn't, or it would open the phone's keyboard.
  final FocusNode focusNode;

  /// The lower arrow.
  final Widget decrement;

  /// The upper arrow.
  final Widget increment;

  Widget _pressed(Widget arrow) => TextFieldTapRegion(
    child: Listener(
      onPointerDown: (event) {
        if (event.kind == PointerDeviceKind.mouse) focusNode.requestFocus();
      },
      child: arrow,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final words = theme.textTheme.body;
    final line = macOs9LineOf(context, words);
    final (above, below) = macOs9RoomAbout(context, line, 4, 4);
    // Without the outer lines of the field.
    final height =
        math.max(above + line + below, MacOs9FieldWithArrows.height) - 2;
    final touched = MacOs9Theme.isTouched(context);
    final target = RawTapTargets.of(context).sizeOn().width;
    final width = touched
        ? grid.ceil(target)
        : 13 * macOs9TimesOf(context, words);
    final arrows = touched ? 2 * width : width;
    final box = SizedBox(
      width: grid.size(arrows),
      height: grid.size(height),
      child: touched
          ? MacOs9Row(
              children: [
                SizedBox(width: grid.size(width), child: _pressed(decrement)),
                SizedBox(width: grid.size(width), child: _pressed(increment)),
              ],
            )
          : Column(
              children: [
                SizedBox(
                  height: grid.size((height + 1) ~/ 2),
                  child: _pressed(increment),
                ),
                SizedBox(
                  height: grid.size(height ~/ 2),
                  child: _pressed(decrement),
                ),
              ],
            ),
    );
    return RawTapTargetPadding(
      mergeSemantics: false,
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (context, child) => MacOs9Paint(
          // The lines of the focus are round the field and the arrows together.
          painter: !focusNode.hasFocus
              ? null
              : (canvas) {
                  final w = canvas.width, h = canvas.height;
                  final color = theme.colors.focus;
                  canvas
                    ..rect(0, -1, w + 1, h + 2, color)
                    ..rect(-1, 0, w + 3, h, color);
                },
          child: child,
        ),
        child: MacOs9Row(
          children: [
            Expanded(
              child: MacOs9FieldWithArrows(
                child: macOs9Padding(context, field, end: 1),
              ),
            ),
            box,
          ],
        ),
      ),
    );
  }
}

/// How one of the two [MacOs9Arrows] looks.
class MacOs9ArrowFace extends StatelessWidget {
  /// The upper arrow with [isUp].
  const MacOs9ArrowFace({super.key, required this.isUp, required this.states});

  /// Whether it points up.
  final bool isUp;

  /// The states it shows.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors, s = c.shades;
    final touched = MacOs9Theme.isTouched(context);
    final times = macOs9TimesOf(context, theme.textTheme.body);
    final shown = macOs9Shown(context, states);
    final pressed = shown.contains(WidgetState.pressed);
    final disabled = shown.contains(WidgetState.disabled);
    return MacOs9Paint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final line = disabled ? s[8] : s[0];
        // The line between the two belongs to the upper one.
        final top = isUp || touched ? 1 : 0, foot = h - 1, high = foot - top;
        canvas
          ..rect(1, 0, w - 2, top, line)
          ..rect(0, top, 1, high, line)
          ..rect(w - 1, top, 1, high, line)
          ..rect(1, foot, w - 2, 1, line)
          ..rect(1, top, w - 2, high, pressed ? s[7] : c.face);
        if (isUp && !touched) {
          canvas
            ..rect(0, foot, 1, 1, line)
            ..rect(w - 1, foot, 1, 1, line);
        }
        if (!disabled) {
          final light = pressed ? s[5] : s[15], shade = pressed ? s[9] : s[10];
          canvas
            ..rect(1, top, w - 3, 1, light)
            ..rect(1, top + 1, 1, high - 2, light)
            ..rect(2, foot - 1, w - 3, 1, shade)
            ..rect(w - 2, top + 1, 1, high - 2, shade);
        }
        final arrow = touched
            ? (isUp ? macOs9LargeArrowUp : macOs9LargeArrowDown)
            : (isUp ? macOs9ArrowUp : macOs9ArrowDown);
        canvas.picture(
          arrow,
          (w - arrow.width * times) ~/ 2,
          top + (high - arrow.height * times) ~/ 2,
          c,
          color: disabled
              ? s[8]
              : pressed
              ? c.onPressed
              : c.text,
          times: times,
        );
      },
      child: const SizedBox.expand(),
    );
  }
}
