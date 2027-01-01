# A component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `HologramSurface` draws the light, and answers by itself to the states you pass on. For what else moves, `theme.motion` has Hologram's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
    final theme = HologramTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      selected: chosen,
      semanticSelected: chosen,
      builder: (context, states, _) => HologramSurface(
        kind: HologramSurfaceKind.control,
        states: states,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.textTheme.heading.copyWith(
              color: onPressed == null ? c.inkFaint : c.ink,
            ),
          ),
        ),
      ),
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

## `HologramSurface`

`HologramSurface(…)`

- `HologramSurfaceKind kind = HologramSurfaceKind.plane`: The kind of surface.
- `Set<WidgetState> states = const <WidgetState>{}`: Its states: hovered, focused, pressed, selected, disabled and error.
- `HologramTone? tone`: The status whose colour it takes.
- `Color? color`: Its colour, instead of the theme's or that of `tone`.
- `HologramEffects? effects`: Its effects, instead of the theme's.
- `double? radius`: The corner radius; null uses that of `light`, or of `kind`.
- `HologramLight? light`: The light itself, instead of the one for `kind` and `states`, for a component of your own.
- `Animation<double>? build`: How much of it has appeared, 0 to 1; null shows all of it.
- `bool buildDown = false`: Whether it appears from the top down, as a menu below its button, instead of from the bottom up.
- `bool raised = false`: Whether it lies over other things, as a floating button or a badge on an icon, and covers what is behind it.
- `Widget? child`: What is on the surface.

## The motion: `theme.motion`

- `state`: A change of a state, such as a press or a selection: 150 ms.
- `toggle`: The knob of a switch and the tick of a checkbox: 180 ms.
- `materialize`: A dialog, a menu, a sheet or a toast that appears, 210 ms, or goes, 160 ms.
- `travel`: A change of the theme and most movements in a component, such as a row that moves: 240 ms.

## Its pieces

`HologramLight(…)`: How a surface is lit at one moment, which Hologram's shader draws.

- `required Color light`: The accent colour in dark mode, and the colour of the lines in light mode.
- `required Color core`: The brightest colour in dark mode, and the tint of the surface in light mode.
- `bool? dark`: Whether it is drawn as in dark mode.
- `bool? inkInLightMode`: Whether filled surfaces in light mode have the dark colour of `light` instead of the bright `core` (`HologramLightModeStyle.ink`).
- `Color panel = const Color(0xFF000000)`: The colour behind a surface that lies over the page.
- `double blank = 0`: How much `panel` covers the page behind the surface: 1 for a menu or a dialog, 0 for a surface on the page.
- `double fill = 0`: How bright the surface is, 0 to 1.
- `double ink = 0`: In light mode, how strongly the surface is filled, 0 to 1.
- `double edge = 0`: How bright the border is.
- `double outline = 1`: How much of the border is drawn between the corners, 0 to 1; 0 leaves a bracket at each corner (`HologramEffects.outline`).
- `({double bottom, double left, double right, double top}) sides`: How strong the border is on each side: a tab has none at the top, a bar only one.
- `double bloom = 0`: How bright the glow is.
- `double bloomRadius = 6`: The radius of the glow, in logical pixels.
- `double raster = 0.45`: How strong the scan lines are, 0 to 1.
- `double pitch = 3`: The distance between the scan lines, in logical pixels.
- `double banding = 0.06`: How strong the wide bands across the surface are.
- `double bandPeriod = 140`: The distance between the bands, in logical pixels.
- `double rise = 0.5`: How much brighter the surface gets towards the bottom.
- `double base = 0`: How much brighter the bottom edge is than the other edges, with a little light below it.
- `double beam = 0`: How bright the bar at the bottom edge is that shows the keyboard focus.
- `double cone = 0`: How deep the light below a surface is (`HologramEffects.cone`).
- `double fringe = 0`: The distance between each edge and its faint copy, in logical pixels (`HologramEffects.fringe`).
- `double radius = 10`: The corner radius, in logical pixels.

Has to be true: `dark != null || night != null`.

`HologramLight.of(…)`: The light of a `kind` of surface in these `states`. Also takes `HologramSurfaceKind kind`, `Set<WidgetState> states`, `required HologramColors colors`, `HologramEffects effects = HologramEffects.calm`, `HologramTone? tone`. Without `light`, `core`, `dark`, `inkInLightMode`, `panel`, `blank`, `fill`, `ink`, `edge`, `outline`, `sides`, `bloom`, `bloomRadius`, `raster`, `pitch`, `banding`, `bandPeriod`, `rise`, `base`, `beam`, `cone`, `fringe`.

`HologramSurfaceKind`: `plane`, `control`, `primary`, `quiet`, `segment`, `tab`, `chip`, `box`, `indicator`, `track`, `knob`, `float`, `sheet`, `bar`, `rail`, `header`

`HologramTone`: `info`, `success`, `warning`, `danger`

`RawButtonRole`: `button`, `link`, `tab`, `checkbox`, `radio`, `toggleSwitch`, `menuItem`, `none`

Used with it: [`HologramEffects`](page.md).
