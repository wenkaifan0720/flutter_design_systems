# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedStudioSurface` draws a key, raised or lit, and goes down and comes up by itself. For what else moves, `theme.motion` has Studio's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:studio_ui/studio_ui.dart';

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
    final theme = context.studioTheme, c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final key = chosen ? c.litKeyDecoration : c.keyDecoration;
        return AnimatedStudioSurface(
          decoration: key.copyWith(
            travel: chosen || states.contains(WidgetState.pressed) ? 1 : 0,
            focus: states.contains(WidgetState.focused) ? c.focusRing : null,
          ),
          states: states,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(
                color: states.contains(WidgetState.disabled)
                    ? c.disabled
                    : key.foreground,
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

## `AnimatedStudioSurface`

`AnimatedStudioSurface(…)`

- `required StudioDecoration decoration`: The surface to move to.
- `RawMotion? motion`: How it moves, when `style` has no `motion`; null uses the theme's `StudioMotion.press`.
- `Set<WidgetState> states = const {}`: The states of the component, for `style`.
- `bool seated = false`: Whether it is a button with a narrow gap round it when it stands on a metal surface (`StudioGroundScope`).
- `Widget? child`: The content on the surface.

`AnimatedStudioSurface.inBank(…)`: A button inside a lower group, as in a segmented button. Without `seated`.

## The motion: `theme.motion`

- `press`: A button going down and coming back, in about 142 ms.
- `toggle`: A switch changing over, in about 148 ms.
- `detent`: A knob coming to rest at a step, a little past it and back.
- `move`: A slider or a bar moving to another value by itself, as after a key or a press on a tab, in about 148 ms.
- `lamp`: A light going on or off, as under the pointer or in a chosen row, in about 148 ms.
- `overlay`: A dialog, a sheet, a menu or a toast opening or closing.

## Its pieces

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

`StudioDecoration(…)`: How a surface looks: its colours, corners, height and light.

- `required Color fill`: The colour at the top.
- `required Color fillLow`: The colour at the bottom.
- `required StudioDepth depth`: Whether it is lower, level or higher.
- `Color? foreground`: The colour of the text and icons on it; null leaves them as they are.
- `double radius = 6`: The radius of its corners; 6 is that of a button.
- `RawCorners? corners`: A radius for each corner as a step of the theme's `StudioThemeData.shapeScheme`; null, or a corner left null, uses `radius`.
- `BorderRadiusGeometry? borderRadius`: A radius for each corner, which comes before `corners` and `radius`.
- `double travel = 0`: How far a higher surface is pressed down, from 0 to 1.
- `Color glow = const Color(0x00000000)`: The colour of the light round it; transparent for none.
- `Color edge = const Color(0x00000000)`: The colour of a line along its edge; transparent for none.
- `Color focus = const Color(0x00000000)`: The colour of the light of the keyboard focus; transparent for none.
- `bool brushed = false`: Whether it has the grain of brushed metal, by `StudioThemeData.textureStrength`.
- `double presence = 1`: How visible the surface is, from 0 to 1.
- `ShapeBorder? shape`: Any other outline, as a bevel, which comes before `borderRadius`, `corners` and `radius`.
- `Color? iconColor`: The colour of the icons on it; null uses `foreground`.
- `double? relief`: How deep or high it is, compared with the theme's: 1 is the same and 0 is flat.
- `List<BoxShadow>? shadows`: Shadows in place of the one that Studio draws below a level or higher surface.
- `Color recessGlow = const Color(0x00000000)`: The colour of a light inside a lower surface along its edge, as red for an error; transparent for none.
