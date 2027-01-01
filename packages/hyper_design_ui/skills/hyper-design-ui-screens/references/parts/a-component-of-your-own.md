# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `HyperSurface` draws the box that a `HyperFace` describes, and changes its colour by itself for the states you pass on. For what else moves, `HyperMotion` has HyperOS's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
    final theme = HyperTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return HyperSurface(
          face: HyperFace(
            fill: on ? c.accent : c.card,
            line: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          states: states,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.inkOff
                    : on
                    ? c.onAccent
                    : c.ink,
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

## `HyperSurface`

`HyperSurface(…)`

- `required HyperFace face`: How it looks.
- `Set<WidgetState> states = const <WidgetState>{}`: Its states: hovered, pressed and focused change how it looks.
- `HyperFeel? feel`: The values of `HyperFeel` for it; null takes those of the theme.
- `double? sink`: How small it gets under a finger, as a share of its size; null keeps its size.
- `bool tilts = false`: Whether it tilts toward the finger, as a card does.
- `bool washes = true`: Whether it changes its colour when it is hovered or pressed.
- `Color? wash`: The colour that is laid over it then; null takes `HyperColors.wash`.
- `double hoverBy = 1`: How strongly it changes when it is hovered; 1 is the usual strength.
- `double pressBy = 1`: How strongly it changes when it is pressed; 1 is the usual strength.
- `HyperRoundedCorners corners = HyperRoundedCorners.all`: Which of its corners are round.
- `EdgeInsets overhang = EdgeInsets.zero`: How far the box is drawn beyond `child`, such as past the edge of the screen.
- `Animation<double>? opacity`: The opacity of the box, but not of `child`.
- `Widget? child`: What is on it.
- `Color? foreground`: The colour of the text that `builder` builds.
- `Widget Function(BuildContext, Color)? builder`: Builds what is on it, in place of `child`, with the colour that can be read at this moment while the box fades from one colour to another.

Has to be true: `child == null || builder == null`; `(foreground == null) == (builder == null)`.

## `HyperFace`

`HyperFace(…)`

- `required Color fill`: The background colour.
- `HyperMaterial material = HyperMaterial.solid`: What it is made of.
- `double radius = 20`: The radius of the corners, at most half of the shorter side.
- `double smooth = 0`: How much longer than a quarter circle the corners are, as a share of `radius`; 0 is a quarter circle.
- `double opacity = 1`: The opacity of the whole surface.
- `Color? edge`: The colour of the outline; null for none.
- `double edgeWidth = 0`: The width of the outline, which is inside the box.
- `double line = 0`: How much of the focus ring is shown, from 0 to 1.
- `double lineGap = 2.5`: The distance from the box to the focus ring; a negative one is inside.
- `HyperLift lift = HyperLift.none`: Its shadow.
- `Color? glow`: The colour of the shadow, in place of black.
- `BorderSide? rim`: The border of a style, in place of the `edge`.
- `List<BoxShadow>? shadows`: The shadows, in place of the one from `lift`.

## The motion: `HyperMotion`

- `knob`: The knob of a switch that moves.
- `grow`: A knob that grows under a finger.
- `color`: A colour that changes with a state.
- `pressIn`: The start of a press.
- `pressOut`: The end of a press.
- `lightOut`: The light on glass that goes out after a press.
- `hoverIn`: The start of hovering.
- `hoverOut`: The end of hovering.
- `sink`: A card that gets smaller under a finger.
- `tilt`: A card that tilts.
- `pop`: A popover or a toast.
- `menu`: A menu that opens.
- `menuOut`: A menu that closes.
- `places`: The pages of two destinations that move sideways.
- `dialog`: A dialog that opens on a phone.
- `wide`: A dialog that opens on a wide window.
- `dialogOut`: A dialog that closes.
- `sheet`: A sheet that opens.
- `sheetOut`: A sheet that closes.
- `pill`: The background of what is chosen, which moves to another item.
- `fold`: Something that folds, and the sidebar.
- `titleIn`: The small title that appears.
- `titleOut`: The small title that goes away.
- `tick`: A check mark that is drawn.

## Its pieces

`HyperLift`: `none`, `low`, `high`, `modal`

`HyperMaterial`: `solid`, `card`, `glass`

`HyperRoundedCorners`: `all`, `top`, `bottom`, `none`

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

Used with it: [`HyperFeel`](page.md).
