# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `keycapKeyDecoration` says how a key looks in each state, and `AnimatedKeycapCap` draws it and lets it go down and come up. For what else moves, `theme.motion` has Keycap's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    final theme = KeycapTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final face = keycapKeyDecoration(
          theme,
          KeycapKind.alpha,
          states,
          latched: chosen,
        );
        return AnimatedKeycapCap(
          decoration: face,
          walls: keycapWalls(theme, 56),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(color: face.legend),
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

## `keycapKeyDecoration`

`keycapKeyDecoration(theme, kind, states, …)` gives `KeycapCapDecoration`: The decoration of a button of the given `kind` in its `states`.

- `KeycapThemeData theme`
- `KeycapKind kind`
- `Set<WidgetState> states`
- `bool latched = false`
- `bool backlit = true`
- `double? radius`
- `RawCorner corner = RawCorner.small`
- `KeycapStrength? strength`
- `bool chosen = false`
- `KeycapGround? ground`

## `AnimatedKeycapCap`

`AnimatedKeycapCap(…)`

- `required KeycapCapDecoration decoration`: How it is drawn; a new one starts a change.
- `required KeycapWalls walls`: How much of its sides shows when it isn't pressed.
- `RawMotion? motion`: How it moves; null uses the values of the theme.
- `bool seated = true`: Whether it has a small recess round it when it is on a card or a sheet; see `KeycapCap.seated`.
- `Widget? child`: The content.

## The motion: `theme.motion`

- `press`: A button that goes down.
- `release`: A button that comes up again.
- `latch`: A button that is switched on or off, and the knob of a switch.
- `colour`: A change of colour.
- `panel`: A dialog or a menu that opens.
- `sheet`: A sheet that opens or closes.
- `theme`: A change of the theme, such as from light to dark.
- `panelSpring`: `panel` as a spring.
- `sheetSpring`: `sheet` as a spring.
- `latchSpring`: `latch` as a spring.

## Its pieces

`KeycapCapDecoration(…)`: How a `KeycapCap` is drawn: its colours, its corners, how far it is pressed and the light round it.

- `required Color top`: The colour of the top.
- `required Color wall`: The colour of the left, the right and the back side.
- `required Color front`: The colour of the front side.
- `required Color legend`: The colour of the text and the icons on it.
- `required Color edge`: The colour of the thin line round it.
- `required Color shadow`: The colour of its shadow; transparent for none.
- `Color? back`: The colour of the back side; null mixes it from `top` and `wall`.
- `Color backlight = const Color(0x00000000)`: The colour of the light below it.
- `KeycapGlow glow = KeycapGlow.halo`: How the `backlight` shows: softly round it, or as a thin line.
- `Color focus = const Color(0x00000000)`: The colour of the ring for the keyboard focus; transparent without the focus.
- `double radius = KeycapMetrics.keyRadius`: The corner radius.
- `OutlinedBorder? shape`: A shape of your own in place of the corners; null uses the `radius`.
- `double edgeWidth = 1`: The width of the line in the colour `edge`.
- `KeycapDish dish = KeycapDish.cylindrical`: How the top is curved.
- `KeycapFinish finish = KeycapFinish.smooth`: The finish of the top.
- `double travel = 0`: How far it is pressed: 0 is not at all, 1 is all the way, and 0.55 is for a button that is switched on.
- `double sculpt = 1`: How much of its relief shows: 1 is all of it, and 0 is a flat surface, such as of a disabled button.
- `double depth = 1`: How high it is, and how far it goes down when it is pressed. 1 is the default, and 0 is flat and doesn't move.
- `List<BoxShadow>? shadows`: Shadows of your own in place of the `shadow`; null keeps that.

`KeycapCapDecoration.of(…)`: The decoration of a button in the colours `cap` that isn't pressed. Also takes `KeycapCapColors cap`, `KeycapColors colors`. Without `top`, `wall`, `front`, `legend`, `edge`, `shadow`, `back`, `backlight`, `glow`, `focus`, `radius`, `shape`, `edgeWidth`, `dish`, `finish`, `travel`, `sculpt`, `depth`, `shadows`.

`KeycapGround`: `plate`, `card`, `sheet`, `well`

`KeycapKind`: `alpha`, `modifier`, `accent`, `danger`

`KeycapStrength`: `full`, `half`, `low`

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

`RawCorner`: `none`, `extraSmall`, `small`, `medium`, `large`, `extraLarge`, `full`
