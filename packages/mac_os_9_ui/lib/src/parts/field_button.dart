import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../theme/theme.dart';
import 'bevel_button.dart';
import 'common.dart';

/// A small button at the end of a field, with a [picture] on it.
class MacOs9FieldButton extends StatelessWidget {
  /// Does something with the field around it.
  const MacOs9FieldButton({
    super.key,
    required this.picture,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected = false,
  });

  /// The sign.
  final MacOs9Picture picture;

  /// What screen readers say.
  final String semanticLabel;

  /// Called with a press. Null switches it off.
  final VoidCallback? onPressed;

  /// Whether it stays pressed.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final times = macOs9TimesOf(context, theme.textTheme.list);
    final touched = MacOs9Theme.isTouched(context);
    final side = touched ? math.max(22, 11 * times) : 15 * times;
    final wide = math.max(side, (picture.width + 6) * times);
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states, _) {
          final pressed = states.contains(WidgetState.pressed);
          final disabled = states.contains(WidgetState.disabled);
          return MacOs9Paint(
            size: (wide, side),
            painter: (canvas) {
              macOs9BevelFace(
                canvas,
                c,
                pressed: pressed,
                disabled: disabled,
                selected: isSelected,
              );
              canvas.picture(
                picture,
                (wide - picture.width * times) ~/ 2,
                (side - picture.height * times) ~/ 2,
                c,
                times: times,
                color: disabled
                    ? c.disabledText
                    : pressed
                    ? c.onPressed
                    : null,
              );
              if (states.contains(WidgetState.focused)) {
                canvas
                  ..outline(0, 0, wide, side, c.focus)
                  ..outline(1, 1, wide - 2, side - 2, c.focus);
              }
            },
          );
        },
      ),
    );
  }
}
