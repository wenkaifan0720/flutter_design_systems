import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/align.dart';
import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/row.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'window_scope.dart';

final MacOs9Picture _rest = MacOs9Picture(const [
  '..200002..',
  '.0bddddb0.',
  '2bfffffdb2',
  '0dffddda70',
  '0dfdddda70',
  '0dfdddaa70',
  '2bdaaaa772',
  '.0b777770.',
  '..200002..',
]);

final MacOs9Picture _pressed = MacOs9Picture(const [
  '..200002..',
  '.04444440.',
  '2445555672',
  '0455666780',
  '0456666780',
  '0456667780',
  '2467777882',
  '.07888880.',
  '..200002..',
]);

final MacOs9Picture _off = MacOs9Picture(const [
  '..888888..',
  '.8dddddd8.',
  '8dddddddd8',
  '8dddddddd8',
  '8dddddddd8',
  '8dddddddd8',
  '8dddddddd8',
  '.8dddddd8.',
  '..888888..',
]);

// Three pixels outside the button.
final MacOs9Picture _ring = MacOs9Picture(const [
  '...2000000002...',
  '..0dddddddddc0..',
  '.0ddaaaaaaaaab0.',
  '2dda7......7aa82',
  '0da7........7a70',
  '0da..........a70',
  '0da..........a70',
  '0da..........a70',
  '0da..........a70',
  '0da..........a70',
  '0da7........7a70',
  '2caa7......7a872',
  '.0baaaaaaaaa870.',
  '..087777777770..',
  '...2000000002...',
]);

// Two pixels outside the button.
final MacOs9Picture _focus = MacOs9Picture(const [
  '...FFFFFFFF...',
  '..FFFFFFFFFF..',
  '.FFF......FFF.',
  'FFF........FFF',
  'FF..........FF',
  'FF..........FF',
  'FF..........FF',
  'FF..........FF',
  'FF..........FF',
  'FFF........FFF',
  '.FFF......FFF.',
  '..FFFFFFFFFF..',
  '...FFFFFFFF...',
]);

/// Draws the lines of the focus round a button of [w] by [h] pixels at [x], [y].
void macOs9RoundFocus(
  MacOs9Canvas canvas,
  int x,
  int y,
  int w,
  int h,
  MacOs9Colors c,
) => canvas.stretch(_focus, x - 2, y - 2, w + 4, h + 4, c, column: 6, row: 6);

// On a dark window a ring of the window's own grey can't be seen.
MacOs9Colors _brighter(MacOs9Colors c) => c.copyWith(
  shades: [
    for (final (i, grey) in c.shades.indexed)
      i < 7 ? grey : Color.lerp(grey, c.text, .27 + .038 * (i - 7))!,
  ],
);

/// Draws a push button without its label at [x], [y], [w] by [h] pixels large.
void macOs9ButtonFace(
  MacOs9Canvas canvas,
  int x,
  int y,
  int w,
  int h,
  MacOs9ThemeData theme,
  Set<WidgetState> states, {
  Color? color,
  bool ringed = false,
}) {
  final c = theme.colors;
  final focused = states.contains(WidgetState.focused);
  if (focused) {
    macOs9RoundFocus(canvas, x, y, w, h, c);
  } else if (ringed) {
    final colors = c.isDark ? _brighter(c) : c;
    canvas.stretch(
      _ring,
      x - 3,
      y - 3,
      w + 6,
      h + 6,
      colors,
      column: 7,
      row: 7,
    );
  }
  final disabled = states.contains(WidgetState.disabled);
  canvas.stretch(
    disabled
        ? _off
        : states.contains(WidgetState.pressed)
        ? _pressed
        : _rest,
    x,
    y,
    w,
    h,
    c,
    column: 4,
    row: 4,
  );
  if (color != null) canvas.rect(x + 3, y + 3, w - 6, h - 6, color);
}

/// A push button.
///
/// It is dark while it is pressed. The [isDefault] one, such as OK in a dialog,
/// has a ring round it, 3 pixels wide, which takes no room in the layout: leave
/// 12 pixels between it and the button before it.
///
/// ```dart
/// MacOs9Button(isDefault: true, onPressed: save, child: const Text('OK'))
/// ```
///
/// {@category Buttons}
class MacOs9Button extends StatelessWidget {
  /// A button with the text [child].
  const MacOs9Button({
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

  /// Whether Return presses it from anywhere in its dialog. It has a ring.
  final bool isDefault;

  /// Whether Escape presses it from anywhere in its dialog.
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

  /// Its style, over [MacOs9ThemeData.buttonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`,
  /// `minimumSize`, `textStyle` and `mouseCursor`.
  final MacOs9Style? style;

  // The smallest width and height of a button, in pixels.
  static const (int, int) _least = (59, 20);

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final c = theme.colors;
    final grid = MacOs9Grid.of(context);
    final layers = [style, theme.buttonStyle];
    final touched = MacOs9Theme.isTouched(context);
    return MacOs9KeyedButton(
      isDefault: isDefault,
      isCancel: isCancel,
      onPressed: onPressed,
      builder: (context, ringed, flashes, onStatesChanged) =>
          RawTapTargetPadding(
            child: RawButton(
              onPressed: onPressed,
              onLongPress: onLongPress,
              semanticLabel: semanticLabel,
              excludeSemantics: semanticLabel != null,
              focusNode: focusNode,
              autofocus: autofocus,
              statesController: statesController,
              onStatesChanged: onStatesChanged,
              mouseCursor: macOs9Cursor(layers),
              builder: (context, own, _) {
                final states = {
                  ...macOs9Shown(context, own),
                  if (flashes) WidgetState.pressed,
                };
                final look = MacOs9StyleOf(layers, states);
                // An odd pixel is after the text.
                final room =
                    look.pixelPadding(grid, Directionality.of(context)) ??
                    (left: 11, top: 2, right: 12, bottom: 2);
                final text = look.text(theme.textTheme.body);
                final (
                  above,
                  below,
                ) = look.padding(Directionality.of(context)) != null
                    ? (room.top, room.bottom)
                    : macOs9RoomAbout(
                        context,
                        macOs9LineOf(context, text),
                        room.top,
                        room.bottom,
                      );
                final disabled = states.contains(WidgetState.disabled);
                final words = macOs9Label(
                  child,
                  style: text,
                  color:
                      look.foregroundColor ??
                      (disabled
                          ? c.disabledText
                          : states.contains(WidgetState.pressed)
                          ? c.onPressed
                          : c.text),
                  // Large text has no room in one line on a phone.
                  maxLines: touched ? 2 : 1,
                  textAlign: TextAlign.center,
                  alignment: Alignment.topCenter,
                );
                return MacOs9Paint(
                  minSize:
                      look.pixelMinimumSize(grid) ??
                      (_least.$1, touched ? macOs9TouchHeight : _least.$2),
                  painter: (canvas) => macOs9ButtonFace(
                    canvas,
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    theme,
                    states,
                    color: look.backgroundColor,
                    ringed: ringed && MacOs9WindowScope.isActiveOf(context),
                  ),
                  child: MacOs9Align(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        grid.size(room.left),
                        grid.size(above),
                        grid.size(room.right),
                        grid.size(below),
                      ),
                      child: switch (icon) {
                        null => words,
                        final icon => MacOs9Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // As high as a line of the text.
                            MacOs9Align(
                              height: macOs9LineOf(context, text),
                              child: macOs9Icon(
                                context,
                                icon,
                                times: macOs9TimesOf(context, text),
                                disabled: disabled,
                              ),
                            ),
                            SizedBox(width: grid.size(6)),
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
