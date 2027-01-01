# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AuroraSurface` draws the box that an `AuroraFace` describes, and its light answers by itself to the states you pass on.

A seat to choose:

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
    final theme = AuroraTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return AuroraSurface(
          face: AuroraFace(
            fill: on
                ? c.lit
                : states.contains(WidgetState.hovered)
                ? c.raisedOver
                : c.raised,
            flare: on ? const AuroraFlare() : null,
            line: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          states: states,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off ? c.inkOff : c.ink,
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

## `AuroraSurface`

Its constructors and parameters are on [its own page](light.md).

## `AuroraFace`

`AuroraFace(…)`

- `required Color fill`: The background colour.
- `double hairline = 0.055`: How much the outline differs from `fill`: it is lighter in dark mode and darker in light mode.
- `double radius = 19`: The radius of the corners, at most half of the shorter side.
- `double opacity = 1`: The opacity of the whole surface.
- `AuroraFlare? flare`: The light at one edge; null for none.
- `double reach = 1`: How much of the edge is lit while it is hovered or pressed: 1 as for a button, 0 for nothing.
- `double open = 0`: How much of the whole edge is always lit, from 0 to 1.
- `double line = 0`: How strong the line of the keyboard focus is, from 0 to 1.
- `double lift = 0`: How large its shadow is, for a surface above the page, such as a menu.
- `AuroraLights? lights`: Its colours; null takes the theme's.
- `Color? edge`: The colour of the outline while it isn't lit, such as red for an error; null draws the `hairline`.
- `bool bare = false`: Whether the light is drawn without the background, as for a link.
- `BorderSide? rim`: A border in place of the `hairline`; an `edge` sets its colour.
- `List<BoxShadow>? shadows`: The shadows, in place of the one from `lift`.

## Its pieces

`AuroraFlare(…)`: Light at one edge of a surface, with colours above it, as of a button that is on.

- `double strength = 1`: How strong it is, from 0 to 1.
- `double width = 0.62`: How much of the surface's width it takes, from 0 to 1.
- `double? height`: How high it is; null is 0.62 of the surface's height, up to 64.
- `AlignmentGeometry at = AlignmentDirectional.center`: Where its middle is across the surface.
- `bool fromTop = false`: Whether it is at the top edge, and not at the bottom one.
- `double curtain = 0`: How high above the edge the colours of a curtain start; 0 for no curtain.
- `double fold = 0.2`: How much of its height moves while the surface is running.
- `int shift = 0`: Which of the eight colours it starts with.
- `double white = 1`: How white its line is in the middle, from 0 to 1.
- `double? maxWidth`: Its greatest width; null for no limit.
- `bool followsPointer = false`: Whether it grows under the mouse and moves toward it.

`AuroraFlare.behindEnd(…)`: Light that follows the end of a bar, as in a progress bar. Without `width`, `height`, `at`, `fromTop`, `curtain`, `fold`, `shift`, `white`, `maxWidth`, `followsPointer`.

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

Used with it: [`AuroraEffects`](light.md), [`AuroraLights`](light.md).
