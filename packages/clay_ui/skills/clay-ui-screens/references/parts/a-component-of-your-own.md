# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedClaySurface` draws the clay, and moves by itself when it is lifted, pressed or focused. For what else moves, `theme.motion` has Claymorphism's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:clay_ui/clay_ui.dart';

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
    final theme = ClayTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final clay = off
            ? ClaySurfaceDecoration.flat(c)
            : ClaySurfaceDecoration.raised(c, color: chosen ? c.accent : null);
        return AnimatedClaySurface(
          decoration: clay.copyWith(
            press: states.contains(WidgetState.pressed) ? 1 : 0,
            lift: states.contains(WidgetState.hovered) ? 1 : 0,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
            focusColor: c.focus,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(
                color: off
                    ? c.textDisabled
                    : chosen
                    ? c.onAccent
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

## `AnimatedClaySurface`

`AnimatedClaySurface(…)`

- `required ClaySurfaceDecoration decoration`: How it is drawn; a new one starts a change.
- `Widget? child`: The content.
- `Color? foreground`: The colour of the text that `builder` builds.
- `Widget Function(BuildContext, Color)? builder`: Builds the content in place of `child`.
- `Clip clipBehavior = Clip.none`: Whether `child` is clipped at the corners.
- `double? stiffness`: The stiffness of the spring that moves it; null uses `ClayMotion.press` of the theme.

Has to be true: `child == null || builder == null`; `(foreground == null) == (builder == null)`.

## The motion: `theme.motion`

- `press`: A press on a button.
- `lift`: A component that rises, under the mouse or with the keyboard focus.
- `slide`: Something that moves to another place, such as the knob of a switch.
- `color`: A change of colour, such as in a checkbox.
- `panel`: A dialog, a sheet or a menu that opens.
- `pressSpring`: `press` as a spring.
- `liftSpring`: `lift` as a spring.
- `slideSpring`: `slide` as a spring.
- `colorSpring`: `color` as a spring.
- `panelSpring`: `panel` as a spring.

## Its pieces

`ClaySurfaceDecoration(…)`: How a `ClaySurface` is drawn: its `color`, its corners, how high it is (`elevation`), and how far it is pressed or has the focus.

- `required Color color`: The colour of the surface.
- `required Color shade`: The colour of the shadows, inside and below.
- `required Color light`: The colour of the light at the edge.
- `double radius = 16`: The corner radius.
- `double elevation = 1`: How high the surface is: -1 is recessed, 0 is flat, 1 is raised and 2 is over the page.
- `double press = 0`: How far it is pressed, from 0 to 1.
- `double lift = 0`: How far it is raised by a mouse over it, from 0 to 1.
- `double focus = 0`: How much of the keyboard focus it shows, from 0 to 1, as a light in `focusColor`.
- `Color focusColor = const Color(0x00000000)`: The colour of the light for the keyboard focus.
- `double lightOpacity = 0.8`: How strong the light inside its edge is, from 0 to 1.
- `double shadeOpacity = 0.3`: How strong the shadow inside its edge is, from 0 to 1.
- `double shadowOpacity = 0.32`: How strong the shadow below it is, from 0 to 1.
- `OutlinedBorder? shape`: A shape of your own, in place of the corners with `radius`; null uses those.
- `BorderSide? side`: The outline, inside the edge; null uses `ClayThemeData.edge`.
- `List<BoxShadow>? shadows`: Shadows of your own in place of the one below the surface; null keeps that one.

`ClaySurfaceDecoration.raised(…)`: A raised surface, such as a button or a card; `color` is the theme's by default. Also takes `ClayColors colors`. Without `shade`, `light`, `elevation`, `press`, `lift`, `focus`, `focusColor`, `lightOpacity`, `shadeOpacity`, `shadowOpacity`, `shape`, `side`, `shadows`.

`ClaySurfaceDecoration.floating(…)`: A surface over the page, such as a dialog, a sheet or a menu. Also takes `ClayColors colors`. Without `shade`, `light`, `elevation`, `press`, `lift`, `focus`, `focusColor`, `lightOpacity`, `shadeOpacity`, `shadowOpacity`, `shape`, `side`, `shadows`.

`ClaySurfaceDecoration.well(…)`: A recessed surface, such as a field or the track of a slider. Also takes `ClayColors colors`. Without `shade`, `light`, `elevation`, `press`, `lift`, `focus`, `focusColor`, `lightOpacity`, `shadeOpacity`, `shadowOpacity`, `shape`, `side`, `shadows`.

`ClaySurfaceDecoration.flat(…)`: A flat surface, such as a disabled button. Also takes `ClayColors colors`. Without `shade`, `light`, `elevation`, `press`, `lift`, `focus`, `focusColor`, `lightOpacity`, `shadeOpacity`, `shadowOpacity`, `shape`, `side`, `shadows`.

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`
