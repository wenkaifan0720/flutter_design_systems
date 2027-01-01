# A component of your own

`MinimalPressable` makes any widget a button that shows hover, press and the keyboard focus as Minimal's do. The theme has the colours and corners of the box. For what else moves, `MinimalMotion.of(context)` has the durations and their curve.

A seat to choose:

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
    final theme = context.minimalTheme, c = theme.colors;
    return MinimalPressable(
      onPressed: onPressed,
      enabled: onPressed != null,
      selected: chosen,
      radius: theme.shapes.corners.medium,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: chosen ? c.primarySubtle : c.card,
          border: Border.all(color: chosen ? c.primary : c.border),
          borderRadius: BorderRadius.circular(theme.shapes.corners.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.text.label.copyWith(
              color: onPressed == null ? c.textTertiary : c.foreground,
            ),
          ),
        ),
      ),
    );
  }
}
```

## `MinimalPressable`

`MinimalPressable(…)`

- `Widget? child`: What it shows, the same in every state.
- `Widget Function(BuildContext, Set<WidgetState>)? builder`: Builds what it shows for its states, in place of `child`.
- `VoidCallback? onPressed`: Called when pressed.
- `bool enabled = true`: Whether it can be used.
- `HitTestBehavior behavior = HitTestBehavior.opaque`: Whether the empty places of `child` can be pressed too, as in a `GestureDetector`.
- `double? radius`: The corner radius of the highlight and the focus ring; when null, `shape`.
- `OutlinedBorder? shape`: The shape of the highlight and the focus ring.
- `String? semanticLabel`: The name for a screen reader, when the child has no text.
- `bool? selected`: Whether it is the current one of several, such as a tab; null when it isn't one of several.
- `bool? toggled`: Whether a switch is on; null when it isn't a switch.
- `bool? checked`: Whether a checkbox or a radio is checked; null when it isn't one.
- `bool mixed = false`: Whether a checkbox is partly checked, as for "Select all" with some selected.
- `bool inMutuallyExclusiveGroup = false`: Whether `checked` belongs to a radio, where only one can be checked.
- `bool link = false`: Whether it is a link, not a button.
- `bool focusable = true`: Whether the Tab key reaches it.
- `bool? focusInside`: Whether the focus ring is drawn inside the edge, for something that reaches the edge of the screen or is cut off there.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Color? backgroundColor`: The control's own background, from which `minimalPressColor` chooses the colour of the highlight; the page's when null.
- `Color? foregroundColor`: The colour of the text on `backgroundColor`; the page's when null.
- `EdgeInsetsGeometry? outset`: How far the highlight and the focus ring reach past the child.
- `bool tapTarget = true`: Whether it takes at least the minimum tap target.
- `AlignmentGeometry? tapAlignment`: Where it stands in its tap target when that is larger; in the middle when null.
- `bool invalid = false`: Whether its value is wrong: a screen reader says so and the focus ring is red.
- `bool hovers = true`: Whether it is highlighted under the pointer.

Has to be true: `(child == null) != (builder == null)`.

## The motion: `MinimalMotion.of(context)`

- `fast`: The time for a press or a check.
- `base`: The time for a fade or a change of state.
- `slow`: The time for something that appears.
- `curve`: The curve of every change.
