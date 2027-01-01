# A component of your own

`FrostedPressable` makes any widget a button that gets a little smaller when pressed and clearer with the keyboard focus, as Frosted's components do. `FrostedSurface` draws the glass. For what else moves, `FrostedMotion.of(context)` has the durations and their curve.

A seat to choose:

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
    final theme = context.frostedTheme;
    final ink = onPressed == null
        ? theme.colorScheme.textTertiary
        : theme.colorScheme.textPrimary;
    return FrostedPressable(
      onPressed: onPressed,
      selected: chosen,
      radius: 18,
      child: FrostedSurface(
        material: chosen ? FrostedMaterial.slab : FrostedMaterial.pane,
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (chosen)
              IconTheme.merge(
                data: IconThemeData(size: 16, color: ink),
                child: const FrostedGlyph(RawGlyph.check),
              ),
            Text(seat, style: theme.textTheme.titleMedium.copyWith(color: ink)),
          ],
        ),
      ),
    );
  }
}
```

## `FrostedPressable`

`FrostedPressable(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `Widget? child`: What can be pressed.
- `Widget Function(BuildContext, Set<WidgetState>, Widget?)? builder`: Builds what can be pressed from the states of the control, with `child`.
- `VoidCallback? onLongPress`: Called by a long press.
- `String? semanticLabel`: Its name for a screen reader; null reads the child.
- `String? value`: Its value for a screen reader, after the name.
- `FrostedPressRole role = FrostedPressRole.button`: What it is for a screen reader.
- `bool? selected`: Whether it is selected, as a tab; null for a control that can't be.
- `bool? toggled`: Whether it is on, as a switch; null for a control without that.
- `bool? checked`: Whether it is checked, as a radio button; null for a control without that.
- `bool? expanded`: Whether what it opens is open; null for a control without that.
- `bool inMutuallyExclusiveGroup = false`: Whether only one control of its group can be checked, as with radio buttons.
- `double radius = 0`: The corner radius of its focus ring.
- `OutlinedBorder? shape`: The shape of its focus ring, instead of `radius`.
- `EdgeInsetsGeometry ringInsets = EdgeInsets.zero`: The distance of the focus ring from the edges of the child.
- `bool ringInside = false`: Whether the focus is shown inside the edges, as for the row of a list.
- `bool excludeChild = true`: Whether `semanticLabel` replaces what a screen reader reads of the child.
- `double pressedOpacity = 1`: The opacity while it is pressed.
- `bool padded = true`: Whether the tap target needs space round the control.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

Has to be true: `child != null || builder != null`.

## `FrostedSurface`

`FrostedSurface(…)`

- `required FrostedMaterial material`: What it is made of.
- `BorderRadiusGeometry borderRadius = BorderRadius.zero`: Its corners, unless it has a `shape`.
- `OutlinedBorder? shape`: Its outline, instead of `borderRadius`.
- `EdgeInsetsGeometry padding = EdgeInsets.zero`: The space round `child`.
- `Widget? child`: What is on it.

## The motion: `FrostedMotion.of(context)`

- `fast`: For a control that changes its state, such as a switch.
- `base`: For what moves in a page or appears over it, such as a menu or a sheet.
- `slow`: For a number that counts up to its value.
- `curve`: The curve of all three.
- `moves`: Whether anything moves; false for `still`.

## Its pieces

`FrostedGlyph(role, …)`: An icon that the theme has for a `role`, such as an arrow or a check mark (`FrostedThemeData.glyphs`).

- `RawGlyph role`: What the icon is for.
- `double? size`: The size; null uses that of the `IconTheme`.
- `Color? color`: The colour; null uses that of the `IconTheme`.

`FrostedMaterial`: `paint`, `sheer`, `pane`, `well`, `slab`, `bar`

`FrostedPressRole`: `button`, `link`, `tab`, `control`
