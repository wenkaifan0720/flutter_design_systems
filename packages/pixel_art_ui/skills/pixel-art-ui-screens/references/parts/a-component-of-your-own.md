# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `PixelPaint` paints on the grid of pixels, a whole key with `canvas.key`, and `PixelFocusMark` draws the corners of the keyboard focus. What else moves does so in steps: `theme.motion.frames(4)` is how long four of them take.

A seat to choose:

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.chosen,
    this.onPressed,
  });

  final String seat;
  final bool chosen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final ramp = chosen ? c.fill : c.key;
        final state = off
            ? PixelKeyState.disabled
            : states.contains(WidgetState.pressed)
            ? PixelKeyState.pressed
            : states.contains(WidgetState.hovered)
            ? PixelKeyState.hover
            : PixelKeyState.rest;
        return PixelFocusMark(
          shown: states.contains(WidgetState.focused),
          child: PixelPaint(
            painter: (canvas) => canvas.key(
              ramp,
              colors: c,
              effects: theme.relief,
              state: state,
            ),
            child: Padding(
              padding: EdgeInsets.all(PixelGrid.of(context).art(8)),
              child: PixelText(
                seat,
                style: theme.textTheme.label.copyWith(
                  color: off ? c.textFaint : ramp.onFace,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## `RawButton`

`RawButton(…)`

- `required RawButtonBuilder builder`: Draws it for its current states.
- `Widget? child`: Passed to `builder` as it is.
- `VoidCallback? onPressed`: Called when it is pressed: by a tap, Enter, Space or a screen reader.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool? enabled`: Whether it can be used.
- `bool selected = false`: Whether it is selected or switched on (`WidgetState.selected`).
- `bool isError = false`: Whether its value is wrong (`WidgetState.error`).
- `WidgetStatesController? statesController`: Its states, to watch or set from outside.
- `FocusNode? focusNode`: Its focus node, to move the focus from outside.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool focusOnClick = false`: Whether a press of the mouse gives it the focus, which then shows, as on Windows.
- `MouseCursor? mouseCursor`: The mouse cursor.
- `Size minimumSize = Size.zero`: The smallest area that takes a tap, with what is drawn in its centre.
- `Map<ShortcutActivator, Intent>? shortcuts`: More keyboard shortcuts while it has the focus, beside Enter and Space.
- `Map<Type, Action<Intent>>? actions`: More actions, beside `ActivateIntent` and `ButtonActivateIntent`.
- `KeyEventResult Function(FocusNode, KeyEvent)? onKeyEvent`: Called for keys that `shortcuts` doesn't cover, while it or something inside it has the focus.
- `ValueChanged<Set<WidgetState>>? onStatesChanged`: Called with the new states whenever they change.
- `String? semanticLabel`: The name for a screen reader.
- `String? semanticValue`: The value a screen reader reads after the name, such as "3 of 5".
- `String? semanticHint`: What a press does, for a screen reader, where the name doesn't say it.
- `RawButtonRole role = RawButtonRole.button`: What a screen reader says it is.
- `bool? semanticSelected`: Whether a screen reader calls it selected.
- `bool? checked`: Whether a checkbox, a radio button or a switch (`role`) is on; null is off.
- `bool mixed = false`: Whether a checkbox is partly on.
- `bool? expanded`: Whether what it opens is open, for a screen reader; null when it opens nothing.
- `bool excludeSemantics = false`: Whether a screen reader hears only `semanticLabel` and none of the text that `builder` draws.
- `bool mergeSemantics = true`: Whether everything inside is read as one button.
- `bool enableFeedback = true`: Whether a tap makes the platform's click sound or vibration.
- `RawPressReach? reach`: How far the pointer may slide away before the press is dropped.

role replaces button, link, tab, toggled and inMutuallyExclusiveGroup: give role alone. only a checkbox is mixed. checked belongs to a checkbox, a radio or a switch.

## `PixelPaint`

Its constructors and parameters are on [its own page](drawn-in-pixels.md).

## `PixelFocusMark`

`PixelFocusMark(…)`

- `required bool shown`: Whether the marks show.
- `required Widget child`: The component that can have the focus.
- `int gap = 1`: The art pixels between the child and the marks.
- `EdgeInsets insets = EdgeInsets.zero`: What the marks leave out at the edges of the child, such as a shadow, in art pixels.
- `Color? color`: The colour of the marks; `PixelColors.focus` when null.

## Its pieces

`PixelCanvas(canvas, origin, grid, …)`: Draws rectangles, shapes, dot patterns and pictures in art pixels, with sharp edges.

- `Canvas canvas`: The canvas it draws on.
- `Offset origin`: The position of art pixel (0, 0).
- `PixelGrid grid`: The grid.
- `required int width`: The width in art pixels.
- `required int height`: The height in art pixels.
- `TextDirection textDirection = TextDirection.ltr`: The text direction, which says where the start side is.
- `int gridX = 0`: The column of `origin` on the grid of the whole window, so that dot patterns beside each other fit together.
- `int gridY = 0`: The row of `origin` on the grid of the whole window.

`PixelKeyState`: `rest`, `hover`, `pressed`, `latched`, `disabled`

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

Used with it: [`PixelGrid`](drawn-in-pixels.md), [`PixelText`](drawn-in-pixels.md).
