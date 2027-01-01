# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CarbonFrame` draws the background and the lines and fades to new ones by itself, and `CarbonFocusBorder` draws the focus border. For what else moves, `theme.motion` has Carbon's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    final theme = CarbonTheme.of(context), c = theme.colors;
    final layer = CarbonLayer.levelOf(context) + 1;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final over = states.contains(WidgetState.hovered);
        return CarbonFocusBorder(
          shown: states.contains(WidgetState.focused),
          child: CarbonFrame(
            decoration: CarbonDecoration(
              fill: over && !off ? c.layerHoverAt(layer) : c.layerAt(layer),
              edge: chosen && !off ? c.borderInverse : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                seat,
                style: theme.textTheme.bodyCompact02.copyWith(
                  color: off ? c.textDisabled : c.textPrimary,
                ),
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

## `CarbonFrame`

`CarbonFrame(…)`

- `required CarbonDecoration decoration`: What it draws.
- `Widget? child`: What is inside.
- `({double dampingRatio, double stiffness})? spring`: The spring of a change; null uses `CarbonMotion.state`.

## `CarbonFocusBorder`

`CarbonFocusBorder(…)`

- `required bool shown`: Whether the border shows.
- `required Widget child`: What has the focus.
- `Color? color`: Its colour; null uses the theme's focus colour.
- `double width = 2`: Its width.
- `bool filled = false`: Whether there is a thin line in the page's colour inside it.
- `EdgeInsets inset = EdgeInsets.zero`: How far inside `child` it is; negative values put it outside.
- `CarbonDecoration? decoration`: What it takes its corners from; null uses `child` when that is a `CarbonFrame`, and square corners otherwise.

## The motion: `theme.motion`

- `press`: What follows a finger, such as a slider's thumb.
- `release`: The colour of a button when it is let go.
- `state`: A change of state: the colours of a button, a switch, or the line of a tab.
- `focus`: The focus border; it has no animation.
- `panel`: A menu, a list, a toast or a section that opens or closes.
- `panelExit`: A menu, a list or a toast that closes.
- `sheet`: A dialog or a sheet that opens or closes.
- `sheetExit`: A dialog or a sheet that closes.
- `page`: The change from one page to the next in a `CarbonPageRoute` or a `CarbonPage`, and text that arrives in a `CarbonArrivingText`.
- `theme`: The change to another theme, in an `AnimatedCarbonTheme`.
- `pressSpring`: `press` as a spring.
- `stateSpring`: `state` as a spring.
- `panelSpring`: `panel` as a spring.
- `sheetSpring`: `sheet` as a spring.
- `themeSpring`: `theme` as a spring.

## Its pieces

`CarbonDecoration(…)`: A background with a border, lines along its sides and shadows, for widgets of your own.

- `Color? fill`: The background colour; null for none.
- `Color? edge`: The colour of the border; null for none.
- `double stroke = 1`: The width of the border.
- `Color? overlayColor`: A colour over `fill`, such as for hover.
- `List<CarbonLine> rules = const []`: Lines along the sides, over the background.
- `bool round = false`: Whether it is a circle, or a pill when it isn't square.
- `BorderRadiusGeometry radii = BorderRadiusDirectional.zero`: The radius of each corner.
- `ShapeBorder? shape`: The shape; null uses a box with `radii`, or `round`.
- `List<BoxShadow>? shadows`: The shadows below it.

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

Used with it: [`CarbonLayer`](page.md).
