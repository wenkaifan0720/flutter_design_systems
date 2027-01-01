# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `LacquerDecoBorder` is the shape with the stepped corners, for a `ShapeDecoration` in the theme's colours. For what else moves, `theme.motion` has Lacquer's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
    final theme = LacquerTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        return DecoratedBox(
          decoration: ShapeDecoration(
            color: off
                ? c.sunk
                : chosen
                ? c.lacquer
                : states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.pressed)
                ? c.raised
                : c.surface,
            shape: LacquerDecoBorder(
              cut: 8,
              side: BorderSide(
                color: off
                    ? c.line
                    : focused
                    ? c.accent
                    : c.metal,
                width: focused ? 2 : 1,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.textDisabled
                    : chosen
                    ? c.onLacquer
                    : c.text,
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

## `LacquerDecoBorder`

`LacquerDecoBorder(…)`

- `BorderSide side = BorderSide.none`: The border outline's color and weight.
- `double cut = 10`: How far each corner is cut along its two sides.
- `BorderRadiusGeometry? corners`: How far each corner is cut, in place of `cut`: `x` along the top or the bottom, `y` along the side.
- `LacquerStep step = LacquerStep.setback`: How the corners are cut.
- `bool foot = true`: Whether the bottom corners are cut too; false keeps them square, as on a sheet.

## `ShapeDecoration`

`ShapeDecoration(…)`

- `Color? color`: The color to fill in the background of the shape.
- `DecorationImage? image`: An image to paint inside the shape (clipped to its outline).
- `Gradient? gradient`: A gradient to use when filling the shape.
- `List<BoxShadow>? shadows`: A list of shadows cast by the `shape`.
- `required ShapeBorder shape`: The shape to fill the `color`, `gradient`, and `image` into and to cast as the `shadows`.

Has to be true: `!(color != null && gradient != null)`.

`ShapeDecoration.fromBoxDecoration(…)`: Creates a shape decoration configured to match a `BoxDecoration`. Also takes `BoxDecoration source`. Without `color`, `image`, `gradient`, `shadows`, `shape`.

## The motion: `theme.motion`

- `hover`: For a component under the mouse pointer.
- `press`: For a button that is pressed.
- `release`: For a button that is released.
- `toggle`: For a switch or a checkbox that changes.
- `baton`: For the selection as it moves to another tab.
- `focus`: For the focus that appears.
- `colour`: For a change of colour.
- `panel`: For a dialog, a sheet or a panel that opens or closes.
- `theme`: For a change of theme, in an `AnimatedLacquerTheme`.
- `hoverSpring`: `hover` as a spring.
- `pressSpring`: `press` as a spring.
- `releaseSpring`: `release` as a spring.
- `toggleSpring`: `toggle` as a spring.
- `batonSpring`: `baton` as a spring.
- `focusSpring`: `focus` as a spring.
- `colourSpring`: `colour` as a spring.
- `panelSpring`: `panel` as a spring.
- `themeSpring`: `theme` as a spring.

## Its pieces

`LacquerStep`: `setback`, `notch`, `clip`

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`
