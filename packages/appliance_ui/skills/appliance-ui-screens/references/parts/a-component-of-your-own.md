# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedApplianceSurface` draws a key, up or down, with the light of the keyboard focus, and moves from one to the other by itself. For what else moves, `theme.motion` has Appliance's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
    final theme = context.applianceTheme, c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final key = chosen || states.contains(WidgetState.pressed)
            ? ApplianceSurfaceDecoration.keyDown(c)
            : ApplianceSurfaceDecoration.key(c);
        return AnimatedApplianceSurface(
          decoration: key.copyWith(
            focus: states.contains(WidgetState.focused) ? c.focus : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off ? c.textDisabled : c.text,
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

## `AnimatedApplianceSurface`

`AnimatedApplianceSurface(…)`

- `required ApplianceSurfaceDecoration decoration`: The surface to move to.
- `Widget? child`: The content.
- `ApplianceMerge? merge`: Whether a raised surface on a panel stands in a recess, as `ApplianceSurface.merge`.

## The motion: `theme.motion`

- `press`: A button going down.
- `release`: A button coming up, with a small bounce.
- `snap`: The knob of a switch, or the chosen part of a segmented button, moving to its new place.
- `lamp`: A light going on or off, a check mark, or a change of colour.
- `lid`: A dialog, a menu or the list of a select opening.
- `slide`: A sheet sliding in.

## Its pieces

`ApplianceMerge`: `merge`, `separate`

`ApplianceSurfaceDecoration(…)`: How a surface looks: its colours from `top` to `bottom`, how high or low it is (`lift`), how far it is pressed (`travel`), its corners and its light when it has the keyboard focus.

- `required Color top`: The colour at the top.
- `required Color bottom`: The colour at the bottom.
- `double lift = 0`: How high it is: 1 for higher, as a button, 0 for level and -1 for lower, as a text field.
- `double seam = 0`: How much of the line round a panel shows, from 0 to 1.
- `double travel = 0`: How far it is pressed, from 0 to 1 of `ApplianceMoulding.travel`.
- `BorderRadius radius = BorderRadius.zero`: The corners, as `ApplianceThemeData.radiusKey`.
- `RawCorners? corners`: The corners as steps of the theme's `ApplianceThemeData.shapeScheme`; one that is null keeps that of `radius`.
- `BorderRadiusGeometry? borderRadius`: The corners as radii, which come before `corners` and `radius`.
- `bool circle = false`: Whether it is a circle, as a radio button.
- `Color foreground`: The colour of the text and icons on it.
- `Color focus`: The colour of the light for the keyboard focus; transparent without it.
- `Color edge`: The colour of a border, as for an error; transparent for none.
- `double edgeWidth = 1.5`: The width of the border in `edge`; 1.5 by default.
- `double? borderWidth`: The width of the line round a disabled component with a border of its own; null uses the usual one.
- `OutlinedBorder? shape`: A shape of your own, as a `BeveledRectangleBorder`, which comes before the corners.
- `List<BoxShadow>? shadows`: Shadows in place of the usual one of a raised surface; null keeps that.

`ApplianceSurfaceDecoration.key(…)`: The surface of a button in `colors`. Also takes `ApplianceColors colors`. Without `top`, `bottom`, `lift`, `seam`, `travel`, `corners`, `borderRadius`, `foreground`, `focus`, `edge`, `edgeWidth`, `borderWidth`, `shape`, `shadows`.

`ApplianceSurfaceDecoration.keyDown(…)`: The surface of a button that is pressed or stays down. Also takes `ApplianceColors colors`. Without `top`, `bottom`, `lift`, `seam`, `travel`, `corners`, `borderRadius`, `foreground`, `focus`, `edge`, `edgeWidth`, `borderWidth`, `shape`, `shadows`.

`ApplianceSurfaceDecoration.well(…)`: A surface lower than the panel, as of a text field or a display. Also takes `ApplianceColors colors`, `Color? fill`. Without `top`, `bottom`, `lift`, `seam`, `travel`, `corners`, `borderRadius`, `circle`, `foreground`, `focus`, `edge`, `edgeWidth`, `borderWidth`, `shape`, `shadows`.

`ApplianceSurfaceDecoration.plate(…)`: The surface of a panel. Also takes `ApplianceColors colors`. Without `top`, `bottom`, `lift`, `seam`, `travel`, `corners`, `borderRadius`, `circle`, `foreground`, `focus`, `edge`, `edgeWidth`, `borderWidth`, `shape`, `shadows`.

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`
