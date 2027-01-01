# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `OneSurface` draws the box that a `OneFace` describes, and changes its colour by itself for the states you pass on. For what else moves, `OneMotion` has One UI's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
    final theme = OneTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return OneSurface(
          face: OneFace(
            fill: on ? c.accent : c.card,
            line: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          states: states,
          sinks: true,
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

## `OneSurface`

`OneSurface(…)`

- `required OneFace face`: How it looks.
- `Set<WidgetState> states = const <WidgetState>{}`: Its states: hovered, pressed and focused change how it looks.
- `OneFeel? feel`: The values of `OneFeel` for it; null takes those of the theme.
- `bool washes = true`: Whether it changes its colour when it is hovered or pressed.
- `bool sinks = false`: Whether it gets a little smaller when it is pressed, as a button does.
- `Color? wash`: The colour that is laid over it then; null takes `OneColors.wash`.
- `bool isQuiet = false`: Whether it is beside a chosen one, so that it changes less when it is hovered.
- `OneRoundedCorners corners = OneRoundedCorners.all`: Which of its corners are round.
- `EdgeInsets overhang = EdgeInsets.zero`: How far the box is drawn beyond `child`, such as past the edge of the screen.
- `Animation<double>? opacity`: The opacity of the box, but not of `child`.
- `Widget? child`: What is on it.
- `Color? foreground`: The colour of the text that `builder` builds.
- `Widget Function(BuildContext, Color)? builder`: Builds what is on it, in place of `child`, with the colour that can be read at this moment while the box fades from one colour to another.

Has to be true: `child == null || builder == null`; `(foreground == null) == (builder == null)`.

## `OneFace`

`OneFace(…)`

- `required Color fill`: The background colour.
- `double radius = 26`: The radius of the corners, at most half of the shorter side.
- `double smooth = 0`: How much longer than a quarter circle the corners are, as a share of `radius`; 0 is a quarter circle.
- `double opacity = 1`: The opacity of the whole surface.
- `double through = 0`: How much of what is behind it shows through, blurred, from 0 to 1.
- `Color? edge`: The colour of the outline; null for none.
- `double edgeWidth = 0`: The width of the outline, which is inside the box.
- `double line = 0`: How much of the focus ring is shown, from 0 to 1.
- `double lineGap = 2`: The distance from the box to the focus ring; a negative one is inside.
- `OneLift lift = OneLift.none`: Its shadow.
- `BorderSide? rim`: The border of a style, in place of the `edge`.
- `List<BoxShadow>? shadows`: The shadows, in place of the one from `lift`.

## The motion: `OneMotion`

- `curve`: The curve of everything that moves.
- `knob`: The knob of a switch that moves.
- `grow`: The circle around a knob that is held.
- `color`: A colour that changes with a state.
- `pressIn`: The start of a press.
- `pressOut`: The end of a press, and hovering.
- `comesBack`: A button that gets its size back after a press.
- `pop`: A menu, a popover or a command palette.
- `dialog`: A dialog, and what dims the page behind it.
- `dialogCurve`: The curve of the dialog itself.
- `sheet`: A sheet, and the sidebar.
- `pill`: The background of what is chosen, which moves to another item.
- `fold`: Something that folds.
- `fade`: A toast.
- `tick`: A check mark that is drawn.
- `page`: A page that opens above another.
- `pageBack`: The same page when it closes.
- `pageBackCurve`: The curve with which it closes.
- `pageFade`: A page that fades in, as a search does.

## Its pieces

`OneLift`: `none`, `slight`, `low`, `high`

`OneRoundedCorners`: `all`, `top`, `bottom`, `none`

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

Used with it: [`OneFeel`](page.md).
