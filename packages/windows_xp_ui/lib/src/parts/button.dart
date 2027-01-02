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
import 'looks.dart';

/// A push button.
///
/// Under the pointer it has an orange ring. The one that the Enter key presses,
/// such as OK in a dialog, is the [WinXpButton.isDefault] one and has a blue
/// ring. The button with the focus takes the ring from it, since Enter presses
/// that one then.
///
/// ```dart
/// WinXpButton(isDefault: true, onPressed: save, child: const Text('OK'))
/// ```
///
/// {@category Buttons}
class WinXpButton extends StatelessWidget {
  /// A button with the text [child].
  const WinXpButton({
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

  /// Whether Enter presses it from anywhere in its [WinXpDefaults]. It has
  /// a blue ring.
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

  /// Its style, over [WinXpThemeData.buttonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize`, `textStyle` and `mouseCursor`.
  final WinXpStyle? style;

  /// The smallest width and height of a button, in pixels.
  static const (int, int) _least = (75, 23);

  @override
  Widget build(BuildContext context) {
    final theme = WinXpTheme.of(context);
    final c = theme.colors;
    final grid = WinXpGrid.of(context);
    final layers = [style, theme.buttonStyle];
    final open = WinXpOpened.of(context);
    final touched = WinXpTheme.isTouched(context);
    return WinXpDefaultButton(
      isDefault: isDefault,
      onPressed: onPressed,
      builder: (context, ringed, onStatesChanged) => RawTapTargetPadding(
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
          mouseCursor: winXpCursor(layers),
          builder: (context, states, _) {
            final disabled = states.contains(WidgetState.disabled);
            final pressed = states.contains(WidgetState.pressed);
            final focused = states.contains(WidgetState.focused);
            final look = WinXpStyleOf(layers, states);
            final room =
                look.pixelPadding(grid, Directionality.of(context)) ??
                (left: 11, top: 5, right: 11, bottom: 5);
            final unit = grid.unit;
            final text = look.text(theme.textTheme.body);
            final line = winXpLineOf(context, text);
            final (above, below) = winXpRoomAbout(
              context,
              line,
              room.top,
              room.bottom,
            );
            final words = winXpLabel(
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
                : WinXpAlign(
                    child: winXpBeside(
                      context,
                      winXpIcon(
                        context,
                        picture,
                        times: winXpTimesOf(context, text),
                        disabled: disabled,
                      ),
                      words,
                      text,
                    ),
                  );
            return WinXpFocusDots(
              focused: focused,
              builder: (context, dots) => WinXpPaint(
                minSize:
                    look.pixelMinimumSize(grid) ??
                    (touched ? (80, 40) : _least),
                painter: (canvas) {
                  final w = canvas.width, h = canvas.height;
                  final button = winXpButtonLook(
                    c,
                    disabled: disabled,
                    pressed: pressed || open,
                    ring: disabled
                        ? WinXpRing.none
                        : states.contains(WidgetState.hovered)
                        ? WinXpRing.hover
                        : ringed || focused
                        ? WinXpRing.accent
                        : WinXpRing.none,
                    surface: look.backgroundColor,
                  );
                  canvas.surface(button);
                  if (dots) {
                    canvas.dots(
                      3,
                      3,
                      w - 6,
                      h - 6,
                      (x, y) => winXpDotOn(button.colorAt(x, y, w, h, c.face)),
                    );
                  }
                },
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    room.left * unit,
                    above * unit,
                    room.right * unit,
                    below * unit,
                  ),
                  child: label,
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
