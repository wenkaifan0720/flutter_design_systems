# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedBrutalSurface` draws the box with its line and its hard shadow, and moves towards the shadow when it is pressed. For what else moves, `theme.motion` has Brutalism's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
    final theme = BrutalTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        const none = Color(0x00000000);
        final ink = off
            ? c.disabled
            : chosen
            ? c.onSignal
            : c.foreground;
        return AnimatedBrutalSurface(
          decoration: BrutalSurfaceDecoration(
            fill: chosen && !off ? c.signal : c.surface,
            border: off ? c.disabled : theme.ruleColor,
            foreground: ink,
            shadow: off ? none : theme.shadowColor,
            travel: states.contains(WidgetState.pressed)
                ? 1
                : states.contains(WidgetState.hovered)
                ? .5
                : 0,
            focus: states.contains(WidgetState.focused)
                ? theme.focusColor
                : none,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(color: ink),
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

## `AnimatedBrutalSurface`

`AnimatedBrutalSurface(…)`

- `required BrutalSurfaceDecoration decoration`: How it looks.
- `RawMotion? motion`: The animation; null uses `BrutalMotion.press`.
- `Widget? child`: The content.
- `Widget Function(BuildContext, Color)? builder`: Builds the content instead of `child`, with the text colour at that moment, so that the text can always be read while the surface changes its colour.
- `Color? ground`: The colour behind the content when something below the surface draws it; null uses that of `decoration`.
- `Clip clipBehavior = Clip.none`: Whether `child` is cut to the shape of the surface, as `BrutalSurface.clipBehavior`.

Has to be true: `child == null || builder == null`.

## The motion: `theme.motion`

- `press`: A press, which moves a surface into its shadow and back.
- `color`: A change of colour, within 150 ms.
- `move`: The knob of a switch, an indicator or a tick that moves.
- `overlay`: A dialog, a sheet, a menu or a toast that appears or goes.
- `moveSpring`: `move` as a spring (`brutalSpringOf`).
- `overlaySpring`: `overlay` as a spring (`brutalSpringOf`).

## Its pieces

`BrutalSurfaceDecoration(…)`: How a `BrutalSurface` looks.

- `required Color fill`: The colour of the surface.
- `required Color border`: The colour of the border; transparent for none.
- `required Color foreground`: The colour of text and icons.
- `Color shadow = const Color(0x00000000)`: The colour of the hard shadow; transparent for none.
- `double travel = 0`: How far the surface has moved into its shadow: 0 not at all, 1 so far that the shadow is covered.
- `Color focus = const Color(0x00000000)`: The colour of the keyboard focus; transparent for none.
- `double? borderWidth`: The width of the border; null uses `BrutalThemeData.borderWidth`.
- `OutlinedBorder? shape`: The shape; null uses `BrutalThemeData.shape`.
- `RawCorners? corners`: The corners, with the radii of `BrutalThemeData.cornerScale`.
- `Color? iconColor`: The colour of icons; null uses `foreground`.
- `List<BoxShadow>? shadows`: Ordinary shadows instead of the hard one; null keeps the hard one, and an empty list has none.
- `double? depth`: How far the hard shadow is from the surface, as a part of the theme's distance; null is 1, and 0 has no shadow.
- `RawMotion? motion`: How an `AnimatedBrutalSurface` changes to this one; null uses the surface's own animation.
- `RawStyleWidgetBuilder? backgroundBuilder`: Builds something behind the content for the `states`.
- `RawStyleWidgetBuilder? foregroundBuilder`: Builds something around the content for the `states`.
- `Set<WidgetState> states = const <WidgetState>{}`: The states for `backgroundBuilder` and `foregroundBuilder`.
- `BrutalShadow? cast`: The component's own hard shadow (`brutalShadowSlot`); null uses `BrutalThemeData.shadow`.

Has to be true: `travel >= 0 && travel <= 1`; `borderWidth == null || borderWidth >= 0`.

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`
