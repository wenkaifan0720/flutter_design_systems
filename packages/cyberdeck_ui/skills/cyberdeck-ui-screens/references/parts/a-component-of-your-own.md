# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CyberdeckSurface` draws the box with its cut corners, and fades to new colours by itself. For what else moves, `theme.motion` has Cyberpunk's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
    final theme = CyberdeckTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final down = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        return CyberdeckSurface(
          border: const CyberdeckCutBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          fill: off
              ? c.disabled
              : down
              ? c.focus
              : chosen
              ? c.fill
              : states.contains(WidgetState.hovered)
              ? c.raised
              : c.surface,
          edge: focused ? c.focus : c.edge,
          width: focused ? 2 : 1,
          foreground: off
              ? c.textFaint
              : down
              ? c.onFocus
              : chosen
              ? c.onFill
              : c.text,
          builder: (context, ink) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(color: ink),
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

## `CyberdeckSurface`

`CyberdeckSurface(…)`

- `required OutlinedBorder border`: The outline.
- `required Color fill`: The background colour.
- `required Color edge`: The colour of the border.
- `double width = 1`: The width of the border; 0 for none.
- `required Color foreground`: The colour of text and icons on it.
- `required Widget Function(BuildContext, Color) builder`: Builds what is on it, with the text colour.
- `Duration duration = const Duration(milliseconds: 70)`: The duration over which to animate the parameters of this container.
- `Curve curve = Curves.linear`: The curve to apply when animating the parameters of this container.

## The motion: `theme.motion`

- `state`: When something is hovered or pressed.
- `toggle`: When a switch, a checkbox or a radio button changes.
- `strip`: When another tab or segment is chosen.
- `pips`: When the keyboard focus appears.
- `travel`: When a page opens, a value moves or the theme changes.

## Its pieces

`CyberdeckCutBorder(…)`: An outline with cut corners, as all components have it.

- `BorderSide side = BorderSide.none`: The border outline's color and weight.
- `RawCornerStyle style = RawCornerStyle.bevel`: How the corners are cut.
- `BorderRadiusGeometry borderRadius = BorderRadius.zero`: The radius of each corner.
- `bool full = false`: Whether the corners reach to the middle of the shorter side.
- `double? maxRadius`
- `CyberdeckLineStyle line = CyberdeckLineStyle.solid`: How the border is drawn.
- `List<double> dashPattern = const [6, 4]`: The lengths of a dash and a gap, as multiples of the border's width.
- `double glowSigma = 1.5`: How far a glowing border is blurred.
- `double glow = 1`: How strong a glowing border is: 1 by default, 0 for no glow.

`CyberdeckCutBorder.from(…)`: The outline `corner` with its border drawn in `line`. Also takes `RawCornerBorder corner`. Without `side`, `style`, `borderRadius`, `full`, `maxRadius`.

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`
