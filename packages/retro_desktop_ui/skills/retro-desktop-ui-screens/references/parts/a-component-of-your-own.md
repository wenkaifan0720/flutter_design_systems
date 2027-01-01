# A component of your own

`RetroDesktopPressable` makes any widget a button with Retro Desktop's focus ring and room for a finger. `RetroDesktopSurface` draws the panel, raised, pressed or chosen. Everything changes at once, unless the app gives `theme.motion` times.

A seat to choose:

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    final theme = context.retroDesktopTheme, c = theme.colors;
    final on = chosen && onPressed != null;
    return RetroDesktopPressable(
      onPressed: onPressed,
      selected: chosen,
      builder: (context, states) => RetroDesktopSurface(
        selected: on,
        pressed: states.contains(WidgetState.pressed),
        child: Text(
          seat,
          style: theme.textTheme.row.copyWith(
            color: onPressed == null
                ? c.textTertiary
                : on
                ? c.onHighlight
                : c.text,
          ),
        ),
      ),
    );
  }
}
```

## `RetroDesktopPressable`

`RetroDesktopPressable(…)`

- `Widget? child`: What it shows.
- `Widget Function(BuildContext, Set<WidgetState>)? builder`: Builds what it shows in its states, in place of `child`.
- `VoidCallback? onPressed`: Called when pressed.
- `VoidCallback? onLongPress`: Called when held.
- `String? label`: The name for a screen reader; null reads what is in it.
- `String? value`: What a screen reader reads as its value.
- `String? hint`: What a screen reader says after the name.
- `bool? selected`: Whether it is selected; null for something that can't be.
- `bool? checked`: Whether it is checked, as a checkbox is; null for something that can't be.
- `bool? toggled`: Whether it is on, as a switch is; null for something that can't be.
- `bool? expanded`: Whether what it opens is open; null for something that opens nothing.
- `bool button = true`: Whether a screen reader says that it is a button.
- `bool link = false`: Whether a screen reader says that it is a link.
- `bool inGroup = false`: Whether it is one of a group where one can be chosen, as a radio button is.
- `bool isError = false`: Whether it is shown as wrong.
- `bool mixed = false`: Whether it is a checkbox that is partly checked.
- `bool busy = false`: Whether it is working: it can't be pressed then, but keeps the focus.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Holds its states, if you want to read or set them.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `AlignmentGeometry alignment = Alignment.center`: Where `child` is in the room for a finger.
- `OutlinedBorder? focusShape`: The outline of the focus ring; null takes a small rounded one.
- `bool ringInside = false`: Whether the focus ring is inside, for something that touches its neighbours, such as a row.
- `MouseCursor? cursor`: The mouse pointer over it; null shows a hand.
- `bool inside = false`: Whether it is in another control, such as a button in a field; it then doesn't make that higher.
- `Size? tapTargetSize`: The least size that can be pressed; it can't be made less than what the theme and a finger need.

Has to be true: `child != null || builder != null`.

## `RetroDesktopSurface`

Its constructors and parameters are on [its own page](page.md).

## The motion: `theme.motion`

- `press`: A control that is pressed.
- `state`: Something that is selected, checked or turned on.
- `move`: Something that moves within a page.
- `raise`: A menu or a dialog that opens.
- `travel`: A page or a sheet that opens.
- `leave`: Something that closes.
- `timings`: These animations as times and curves.
