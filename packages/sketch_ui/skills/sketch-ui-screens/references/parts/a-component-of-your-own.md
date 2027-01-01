# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `SketchFrame` draws the box in pencil and changes by itself, and `SketchScribble` draws a zigzag line under the text that has the keyboard focus. For what else moves, `theme.motion` has Sketch's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
    final theme = context.sketchTheme, c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        return SketchFrame(
          seed: seat.hashCode,
          decoration: SketchDecoration(
            fill: c.surface,
            edge: off
                ? c.disabledLine
                : chosen
                ? c.accent
                : c.pencil,
            emphasis: chosen ? 1 : 0,
            overlay: states.contains(WidgetState.pressed)
                ? c.pressOverlay
                : states.contains(WidgetState.hovered)
                ? c.hoverOverlay
                : null,
            radii: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SketchScribble(
              shown: states.contains(WidgetState.focused),
              child: Text(
                seat,
                style: theme.textTheme.label.copyWith(
                  color: off ? c.disabledText : c.text,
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

## `SketchFrame`

Its constructors and parameters are on [its own page](drawn-by-hand.md).

## `SketchScribble`

`SketchScribble(…)`

- `required bool shown`: Whether the line shows.
- `required Widget child`: The text above the line.
- `Color? color`: The colour; null uses the accent colour.
- `int? seed`: The number that decides how the line looks.
- `double gap = 1`: The space between the text and the line.
- `double band = 3.6`: The height of the zigzag.
- `double? width`: The length of the line; null uses the width of the text.

## The motion: `theme.motion`

- `press`: A button that is pressed.
- `release`: A button that is released.
- `state`: A change of state, such as hover, or a switch.
- `scribble`: The line that appears below a label with keyboard focus.
- `panel`: A dialog, a menu or a toast that opens or closes.
- `sheet`: A sheet that opens or closes.
- `theme`: A change of the theme in an `AnimatedSketchTheme`.
- `pressSpring`: `press` as a spring.
- `releaseSpring`: `release` as a spring.
- `stateSpring`: `state` as a spring.
- `scribbleSpring`: `scribble` as a spring.
- `panelSpring`: `panel` as a spring.
- `sheetSpring`: `sheet` as a spring.
- `themeSpring`: `theme` as a spring.

## Its pieces

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

Used with it: [`SketchDecoration`](drawn-by-hand.md).
