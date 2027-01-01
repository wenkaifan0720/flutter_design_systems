# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedGlossSurface` draws the coloured gel or the white pearl, and goes down and comes up by itself. For what else moves, `theme.motion` has Gloss's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
    final theme = GlossTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final face = states.contains(WidgetState.disabled)
            ? GlossSurfaceDecoration.pearlOff(c)
            : chosen
            ? GlossSurfaceDecoration.gel(c)
            : GlossSurfaceDecoration.pearl(c);
        return AnimatedGlossSurface(
          decoration: face.copyWith(
            travel: states.contains(WidgetState.pressed) ? 1 : 0,
            focus: states.contains(WidgetState.focused) ? c.focus : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(color: face.foreground),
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

## `AnimatedGlossSurface`

`AnimatedGlossSurface(…)`

- `required GlossSurfaceDecoration decoration`: The surface to move to.
- `Widget? child`: The content.
- `Widget Function(BuildContext, Color)? builder`: Builds the content in place of `child` with the current text colour, which changes on the way from a light surface to a dark one.
- `RawMotion? motion`: The spring for this surface.

Has to be true: `child == null || builder == null`.

## The motion: `theme.motion`

- `press`: A button pressed and released.
- `snap`: A thumb moving to its place, as in a switch.
- `colour`: A change of colour.
- `panel`: A panel opening and closing.
- `panelSpring`: `panel` as spring parameters, for a physics controller.

## Its pieces

`GlossSurfaceDecoration(…)`: What a `GlossSurface` paints.

- `required Color top`: The colour at the top.
- `required Color middle`: The colour in the middle, behind the text.
- `required Color bottom`: The colour at the bottom.
- `required Color foreground`: The colour of text and icons on the surface.
- `Color edge`: The colour of the border; transparent for none.
- `Color glow`: The light at the bottom, inside the surface.
- `Color shade = const Color(0xFF14283C)`: The colour of its shadow: below when raised, inside along the top when recessed.
- `Color lip`: The light line along the bottom of a recessed surface or the top of a level one.
- `double lens = 0`: How strong the highlight on a raised surface is, 0 to 1.
- `double lift = 0`: Its height: 1 raised, 0 level, -1 recessed.
- `double travel = 0`: How far a raised surface is pressed down, 0 to 1.
- `Color focus`: The light on a focused or hovered surface, its opacity the strength.
- `double? radius`: The corner radius; null rounds the ends fully.
- `OutlinedBorder? shape`: Another outline for the surface.
- `BorderSide? side`: The border with its width.
- `List<BoxShadow>? shadows`: Your own shadows round it.
- `double? depth`: How deep it is drawn; null is Gloss's own, 1.
- `BorderRadius? corners`: The radius of each corner, over `radius`, as for one half of a split button.

Has to be true: `lift >= -1 && lift <= 1`; `travel >= 0 && travel <= 1`; `lens >= 0 && lens <= 1`.

`GlossSurfaceDecoration.gel(…)`: The main action's button: raised, in the accent colour. Also takes `GlossColors colors`. Without `top`, `middle`, `bottom`, `foreground`, `edge`, `glow`, `shade`, `lip`, `lens`, `lift`, `travel`, `focus`, `shape`, `side`, `shadows`, `depth`, `corners`.

`GlossSurfaceDecoration.ruby(…)`: A destructive button: raised, in red. Also takes `GlossColors colors`. Without `top`, `middle`, `bottom`, `foreground`, `edge`, `glow`, `shade`, `lip`, `lens`, `lift`, `travel`, `focus`, `shape`, `side`, `shadows`, `depth`, `corners`.

`GlossSurfaceDecoration.pearl(…)`: A plain button: raised, off-white. Also takes `GlossColors colors`. Without `top`, `middle`, `bottom`, `foreground`, `edge`, `glow`, `shade`, `lip`, `lens`, `lift`, `travel`, `focus`, `shape`, `side`, `shadows`, `depth`, `corners`.

`GlossSurfaceDecoration.pearlOff(…)`: A disabled plain button: lower, with faded text and no highlight. Also takes `GlossColors colors`. Without `top`, `middle`, `bottom`, `foreground`, `edge`, `glow`, `shade`, `lip`, `lens`, `lift`, `travel`, `focus`, `shape`, `side`, `shadows`, `depth`, `corners`.

`GlossSurfaceDecoration.well(…)`: A recessed surface: a field, a list's background or a slider's track. Also takes `GlossColors colors`. Without `top`, `middle`, `bottom`, `foreground`, `edge`, `glow`, `shade`, `lip`, `lens`, `lift`, `travel`, `focus`, `shape`, `side`, `shadows`, `depth`, `corners`.

`GlossSurfaceDecoration.porcelain(…)`: A level panel: a card, with a thin border and a soft shadow. Also takes `GlossColors colors`. Without `top`, `middle`, `bottom`, `foreground`, `edge`, `glow`, `shade`, `lip`, `lens`, `lift`, `travel`, `focus`, `shape`, `side`, `shadows`, `depth`, `corners`.

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`
