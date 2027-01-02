# A component of your own

`Win95Paint` draws in whole pixels behind its child, with the edges that the components have, and `RawButton` makes any widget a button for a mouse, a finger, the keyboard and a screen reader.

The button of a window in a task bar, which stays down while its window is in front:

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class TaskButton extends StatelessWidget {
  const TaskButton({
    super.key,
    required this.name,
    required this.isActive,
    this.onPressed,
  });

  final String name;
  final bool isActive;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final Win95ThemeData(:colors, :textTheme) = Win95Theme.of(context);
    final size = Win95Grid.of(context).size;
    return RawButton(
      selected: isActive,
      onPressed: onPressed,
      builder: (context, states, _) {
        final isDown = isActive || states.contains(WidgetState.pressed);
        return Win95Paint(
          minSize: (160, Win95Theme.isTouched(context) ? 40 : 22),
          painter: (canvas) {
            if (isActive) {
              canvas.chequer(
                0,
                0,
                canvas.width,
                canvas.height,
                colors.face,
                colors.light,
              );
            }
            canvas.edge(isDown ? Win95Edge.pressed : Win95Edge.button, colors);
          },
          child: Padding(
            padding: EdgeInsets.all(size(4)),
            child: Text(
              name,
              style: isActive ? textTheme.title : textTheme.body,
            ),
          ),
        );
      },
    );
  }
}
```

## `Win95Paint`

`Win95Paint(…)`

- `Win95PainterCallback? painter`: Draws behind the child.
- `Win95PainterCallback? foregroundPainter`: Draws over the child.
- `(int, int)? size`: The width and height in pixels; null takes the size of the child.
- `(int, int)? minSize`: The smallest width and height in pixels, when `size` is null.
- `Listenable? repaint`: Draws again when this notifies, such as an animation.
- `Widget? child`: The widget below this widget in the tree.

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

## Its pieces

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

`Win95Canvas(canvas, origin, grid, …)`: Draws rectangles, edges, dots and pictures in whole pixels, with sharp edges.

- `Canvas canvas`: The canvas it draws on.
- `Offset origin`: The position of its top left corner.
- `Win95Grid grid`: The grid.
- `required int width`: The width in pixels.
- `required int height`: The height in pixels.
- `TextDirection textDirection = TextDirection.ltr`: The text direction, which says where the start side is.
- `int column = 0`: The column of `origin` in the control that this is a part of, so that the dots of its pieces fit together; 0 when it is the whole control.
- `int row = 0`: The row of `origin` in that control.

`Win95Edge`: `button`, `window`, `field`, `status`, `tool`, `pressed`

Used with it: [`Win95Grid`](page.md).
