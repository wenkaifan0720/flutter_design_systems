# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AntSurface` draws the box that an `AntFace` describes, with its focus ring, and fades to a new one by itself.

A seat to choose:

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    final theme = AntTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        return AntSurface(
          face: AntFace(
            fill: off
                ? c.fillTertiary
                : chosen
                ? c.primary.bg
                : c.container,
            line: off
                ? c.border
                : states.contains(WidgetState.pressed)
                ? c.primary.active
                : chosen || states.contains(WidgetState.hovered)
                ? c.primary.base
                : c.border,
            radius: theme.corners.lg,
            focus: states.contains(WidgetState.focused),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.large.copyWith(
                color: off ? c.textQuaternary : c.text,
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

## `AntSurface`

`AntSurface(…)`

- `required AntFace face`: The background, the border, the corners and the shadow.
- `Duration duration = antMid`: How long a change takes.
- `Curve curve = Curves.ease`: The curve of a change.
- `Widget? child`: The content.

## `AntFace`

`AntFace(…)`

- `Color fill = const Color(0x00000000)`: The colour.
- `Color? line`: The colour of the border; null for none.
- `double lineWidth = 1`: The width of the border.
- `bool isRimmed = false`: Whether the border is drawn over the content instead of under it.
- `bool dashed = false`: Whether the border is dashed.
- `double radius = 6`: The radius of all corners; `double.infinity` makes round ends.
- `BorderRadius? corners`: The radius of each corner, instead of `radius`, such as for a button in a group.
- `List<BoxShadow> shadows = const []`: The shadows.
- `Color? glow`: The colour of the band around a focused field, 2 wide; null for none.
- `Color? veil`: The colour over the box and its border while it is pressed; null for none.
- `bool focus = false`: Whether the focus ring is shown.
- `double focusGap = 1`: The space between the box and the focus ring; below 0, the ring is inside the box.

## Its pieces

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`
