import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small button at the end of a field, with a [picture] on it.
class Win95FieldButton extends StatelessWidget {
  /// Does something with the field round it.
  const Win95FieldButton({
    super.key,
    required this.picture,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected = false,
  });

  /// The sign.
  final Win95Bitmap picture;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// Whether it stays pressed.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final times = win95TimesOf(context, theme.textTheme.body);
    final touched = Win95Theme.isTouched(context);
    final wide = touched ? 28 : (picture.width + 6) * times;
    final high = touched ? 26 : 17 * times;
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) {
          final sunk = isSelected || states.contains(WidgetState.pressed);
          return Win95Paint(
            size: (wide, high),
            painter: (canvas) {
              canvas.rect(0, 0, wide, high, c.face);
              isSelected
                  ? win95StaysPressed(canvas, c)
                  : canvas.edge(sunk ? Win95Edge.pressed : Win95Edge.window, c);
              final by = sunk ? 1 : 0;
              canvas.bitmap(
                picture,
                (wide - picture.width * times) ~/ 2 + by,
                (high - picture.height * times) ~/ 2 + by,
                states.contains(WidgetState.disabled) ? c.disabledText : c.text,
                times: times,
              );
              if (states.contains(WidgetState.focused)) {
                canvas.dots(2, 2, wide - 4, high - 4, c.text);
              }
            },
          );
        },
      ),
    );
  }
}

/// A button at the edge of a field with what it says and the arrow of a list: the
/// currency of an amount, or the country of a phone number.
class Win95FieldListFace extends StatelessWidget {
  /// A button that says [label].
  const Win95FieldListFace({
    super.key,
    required this.label,
    required this.states,
    this.isOpen = false,
  });

  /// What is chosen, in few letters.
  final String label;

  /// The states it shows.
  final Set<WidgetState> states;

  /// Whether its list is open.
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body;
    final times = win95TimesOf(context, words);
    final touched = Win95Theme.isTouched(context);
    final arrow = win95ArrowFor(context);
    final disabled = states.contains(WidgetState.disabled);
    final pressed = isOpen || states.contains(WidgetState.pressed);
    final ink = disabled ? c.disabledText : c.text;
    final side = touched ? 8 : 4;
    final end = arrow.width * times + side;
    return Win95Paint(
      minSize: (0, touched ? 36 : win95LineOf(context, words) + 4),
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        canvas.rect(0, 0, w, h, c.face);
        pressed
            ? canvas.outline(0, 0, w, h, c.shadow)
            : canvas.edge(Win95Edge.window, c);
        final by = pressed ? 1 : 0;
        canvas.bitmap(
          arrow,
          w - end + by,
          (h - arrow.height * times + 1) ~/ 2 + by,
          ink,
          times: times,
        );
        if (states.contains(WidgetState.focused)) {
          canvas.dots(2, 2, w - 4, h - 4, c.text);
        }
      },
      child: win95Padding(
        context,
        Win95Align(
          alignment: AlignmentDirectional.centerStart,
          child: win95Shift(
            context,
            pressed ? 1 : 0,
            pressed ? 1 : 0,
            win95Label(context, Text(label), style: words, color: ink),
          ),
        ),
        start: side,
        end: end + (touched ? 6 : 4),
      ),
    );
  }
}

/// Puts [child], a button, at the very edge of a [Win95TextField] as its leading or
/// trailing widget.
class Win95AtFieldEdge extends StatelessWidget {
  /// Puts [child] there.
  const Win95AtFieldEdge({super.key, required this.child});

  /// The button.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Puts [child], such as a unit, in the line of the text of a [Win95TextField].
class Win95InFieldLine extends StatelessWidget {
  /// Puts [child] there.
  const Win95InFieldLine({super.key, required this.child});

  /// What stands beside the text.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
