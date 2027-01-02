import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';

/// A push button.
///
/// While it is pressed, its edge sinks in and its text moves with it. Over a
/// [Win95Menu] it stays so until the menu closes. The one
/// that the Enter key presses, such as OK in a dialog, is the
/// [Win95Button.isDefault] one and has a black frame. The button with the focus
/// takes the frame from it, since Enter presses that one then.
///
/// ```dart
/// Win95Button(isDefault: true, onPressed: save, child: const Text('OK'))
/// ```
///
/// {@category Buttons}
class Win95Button extends StatelessWidget {
  /// A button with the text [child].
  const Win95Button({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDefault = false,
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

  /// An icon before the text, 16 pixels wide and high.
  final Widget? icon;

  /// Whether Enter presses it from anywhere in its [Win95Window] or
  /// [Win95Dialog]. It has a black frame.
  final bool isDefault;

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

  /// Its style, over [Win95ThemeData.buttonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize`, `textStyle` and `mouseCursor`.
  final Win95Style? style;

  /// The smallest width and height of a button, in pixels.
  static const (int, int) _least = (75, 23);

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final layers = [style, theme.buttonStyle];
    final open = Win95Opened.of(context);
    final touched = Win95Theme.isTouched(context);
    return Win95DefaultButton(
      isDefault: isDefault,
      onPressed: onPressed,
      builder: (context, framed, onStatesChanged) => RawTapTargetPadding(
        child: RawButton(
          onPressed: onPressed,
          onLongPress: onLongPress,
          semanticLabel: semanticLabel,
          excludeSemantics: semanticLabel != null,
          focusNode: focusNode,
          autofocus: autofocus,
          focusOnClick: true,
          statesController: statesController,
          onStatesChanged: onStatesChanged,
          mouseCursor: win95Cursor(layers),
          builder: (context, states, _) {
            final disabled = states.contains(WidgetState.disabled);
            final pressed = states.contains(WidgetState.pressed);
            final focused = states.contains(WidgetState.focused);
            final look = Win95StyleOf(layers, states);
            final room =
                look.pixelPadding(grid, Directionality.of(context)) ??
                (left: 11, top: 4, right: 11, bottom: 6);
            final unit = grid.unit;
            final text = look.text(theme.textTheme.body);
            final line = win95LineOf(context, text);
            final (above, below) = win95RoomAbout(
              context,
              line,
              room.top,
              room.bottom,
            );
            final words = win95Label(
              context,
              child,
              style: text,
              color:
                  look.foregroundColor ?? (disabled ? c.disabledText : c.text),
              // Large text has no room in one line on a phone.
              maxLines: touched ? 2 : 1,
              textAlign: TextAlign.center,
              alignment: Alignment.topCenter,
            );
            final picture = icon;
            final label = picture == null
                ? words
                : Win95Align(
                    child: win95Beside(
                      context,
                      win95Icon(
                        context,
                        picture,
                        times: win95TimesOf(context, text),
                        disabled: disabled,
                      ),
                      words,
                      text,
                    ),
                  );
            return Win95Paint(
              minSize:
                  look.pixelMinimumSize(grid) ?? (touched ? (80, 40) : _least),
              painter: (canvas) {
                final w = canvas.width, h = canvas.height;
                canvas.rect(0, 0, w, h, look.backgroundColor ?? c.face);
                if (pressed) {
                  canvas
                    ..outline(0, 0, w, h, c.darkShadow)
                    ..outline(1, 1, w - 2, h - 2, c.shadow);
                } else if (open) {
                  win95StaysPressed(canvas, c);
                } else if (framed || focused) {
                  canvas
                    ..outline(0, 0, w, h, c.frame)
                    ..edge(
                      Win95Edge.button,
                      c,
                      area: (x: 1, y: 1, w: w - 2, h: h - 2),
                    );
                } else {
                  canvas.edge(Win95Edge.button, c);
                }
                if (pressed || focused && !open) {
                  canvas.dots(4, 4, w - 8, h - 8, c.text);
                }
              },
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  room.left * unit,
                  above * unit,
                  room.right * unit,
                  below * unit,
                ),
                child: pressed || open
                    ? win95Shift(context, 1, 1, label)
                    : label,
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
