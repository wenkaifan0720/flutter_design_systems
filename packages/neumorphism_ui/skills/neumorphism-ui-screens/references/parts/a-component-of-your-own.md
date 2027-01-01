# A component of your own

`NeumorphicTap` makes any widget a button that is pressed in under a finger and raised with the keyboard focus. `NeumorphicSurface` draws the surface, raised or pressed in. For what else moves, `NeumorphicMotion.of(context)` has the durations and curves.

A seat to choose:

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
    final theme = context.neumorphicTheme, c = theme.colors;
    return NeumorphicTap(
      onPressed: onPressed,
      selected: chosen,
      radius: theme.shapes.control,
      child: NeumorphicSurface(
        cast: chosen
            ? NeumorphicSurfaceLevel.well
            : NeumorphicSurfaceLevel.part,
        radius: theme.shapes.control,
        padding: const EdgeInsets.all(16),
        child: Text(
          seat,
          style: theme.textTheme.title.copyWith(
            color: onPressed == null
                ? c.textTertiary
                : chosen
                ? c.accentText
                : c.text,
          ),
        ),
      ),
    );
  }
}
```

## `NeumorphicTap`

`NeumorphicTap(…)`

- `required Widget child`: The content.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader; null reads the content.
- `String? semanticValue`: The value for a screen reader.
- `String? semanticHint`: What a press does, for a screen reader.
- `bool? enabled`: Whether it can be used; null decides it by `onPressed`.
- `bool? selected`: Whether it is selected.
- `bool? expanded`: Whether what it opens is open, for a screen reader.
- `bool? checked`: Whether it is checked, for a screen reader.
- `bool? toggled`: Whether it is on, for a screen reader.
- `bool mixed = false`: Whether it is partly checked, for a screen reader.
- `bool inMutuallyExclusiveGroup = false`: Whether it is one of a group in which only one can be chosen, for a screen reader.
- `bool isError = false`: Whether its value is wrong.
- `ValueChanged<bool>? onDown`: Called with true when a press begins and with false when it ends.
- `ValueChanged<Set<WidgetState>>? onStatesChanged`: Called with all states when one changes.
- `double? radius`: The corner radius of the outline; null uses the theme's for a control.
- `bool round = false`: Whether the outline is a circle.
- `double focusInset = 0`: The space between the outline and the edge of the control.
- `Size? focusSize`: The size of the outline; null uses the control's.
- `AlignmentGeometry surfaceAlignment = AlignmentDirectional.center`: Where the outline is in a control that is larger than it.
- `EdgeInsetsGeometry surfaceOutset = EdgeInsets.zero`: How far the outline reaches outside the control on each side.
- `FocusNode? focusNode`: The focus node; null creates one.
- `double focusReach = 1`: How much the keyboard focus raises it: 1 is the default; use less for a small control among others.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool button = true`: Whether a screen reader calls it a button.
- `KeyEventResult Function(FocusNode, KeyEvent)? onKeyEvent`: Called with the keys that don't press it.
- `NeumorphicStyle? themeStyle`: The style from the theme for this kind of control.
- `OutlinedBorder? shape`: The outline, unless a style sets one.
- `bool showFocus = true`: Whether it is raised with the keyboard focus.
- `bool pressRelief = true`: Whether it is pressed in while it is pressed.
- `bool hoverRelief = true`: Whether a mouse over it raises it a little.
- `MouseCursor? mouseCursor`: The mouse cursor while it can be used; null uses `SystemMouseCursors.click`.
- `bool mergeSemantics = true`: Whether a screen reader reads `child` and this control as one.

## `NeumorphicSurface`

`NeumorphicSurface(…)`

- `required NeumorphicSurfaceLevel cast`: How far it is raised or pressed in.
- `double? radius`: The corner radius, if there is no shape.
- `bool round = false`: Whether it is a circle, if there is no shape.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The space round `child`.
- `bool live = false`: Whether it has a tint of the accent colour, as something that is on.
- `bool outlined = false`: Whether it has an outline in high contrast.
- `bool boundary = false`: Whether its edge has to be clear, as for a checkbox or a field.
- `double depression = 0`: How far a raised surface is pressed in, from 0 to 1.
- `NeumorphicStyle? themeStyle`: The style from the theme.
- `OutlinedBorder? shape`: The shape, if no style sets one.
- `Set<WidgetState> states = const {}`: The states to show.
- `NeumorphicMerge? merge`: How it is drawn on another surface: as one piece with it, or as on the page.
- `double extendBelow = 0`: How far it is drawn on below its box.
- `Widget? child`: The content placed inside this component.

Has to be true: `(radius ?? 0) >= 0`; `extendBelow >= 0`; `depression >= 0 && depression <= 1`.

## The motion: `NeumorphicMotion.of(context)`

- `press`: A press on a button.
- `state`: A change of state, such as of a switch or a checkbox.
- `move`: Something that moves within a component, such as the mark of a tab bar.
- `raise`: A sheet, a menu or a dialog that opens.
- `travel`: A page that opens.
- `leave`: Something that closes.
- `enter`: The curves for what appears, what goes and what moves.
- `exit`: The curves for what appears, what goes and what moves.
- `standard`: The curves for what appears, what goes and what moves.
- `still`: This motion if the user asks for less: none.

## Its pieces

`NeumorphicMerge`: `merge`, `separate`

`NeumorphicSurfaceLevel`: `part`, `slab`, `casting`, `groove`, `well`
