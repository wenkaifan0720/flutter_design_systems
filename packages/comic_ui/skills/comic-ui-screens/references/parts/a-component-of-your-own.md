# A component of your own

`ComicPressable` makes any widget a button, and shows hover, press and the keyboard focus as Comic's components do. `ComicPanel` draws the box. For what else moves, `ComicMotion.of(context)` has the durations and curves.

A seat to choose:

```dart
import 'package:comic_ui/comic_ui.dart';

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
    final theme = ComicTheme.of(context), c = theme.colors;
    return ComicPressable(
      onPressed: onPressed,
      selected: chosen,
      child: ComicPanel(
        shrinkWrap: true,
        style: ComicStyle(
          backgroundColor: WidgetStatePropertyAll(chosen ? c.primary : c.card),
        ),
        child: Text(
          seat,
          style: theme.type.item.copyWith(
            color: onPressed == null
                ? c.textSecondary
                : chosen
                ? c.onPrimary
                : c.text,
          ),
        ),
      ),
    );
  }
}
```

## `ComicPressable`

`ComicPressable(…)`

- `Widget? child`: The content.
- `Widget Function(BuildContext, Set<WidgetState>)? builder`: Builds the content for the current states, in place of `child`.
- `VoidCallback? onPressed`: Called when pressed, also with Enter or Space; null disables it.
- `VoidCallback? onLongPress`: Called on a long press.
- `String? semanticLabel`: The name for a screen reader, when the child has no text.
- `String? hint`: A hint for a screen reader.
- `String? value`: The value for a screen reader.
- `bool button = true`: Whether a screen reader reads it as a button.
- `bool link = false`: Whether it is a link, not a button.
- `bool? selected`: Whether it is the current one of several, such as a tab; null when it isn't one of several.
- `bool? checked`: Whether a checkbox or a radio is checked; null when it isn't one.
- `bool mixed = false`: Whether a checkbox is partly checked, as for "Select all" with some selected.
- `bool? toggled`: Whether a switch is on; null when it isn't a switch.
- `bool inGroup = false`: Whether it is a radio button, one of several of which one is selected.
- `bool? expanded`: Whether it is open, for something that opens and closes; otherwise null.
- `bool error = false`: Whether its value is wrong, which gives it the state `WidgetState.error`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The controller of its states.
- `double radius = 0`: The corner radius of the marks for hover and focus without an `outline`; 0 for the theme's.
- `bool ring = true`: Whether it shows the keyboard focus.
- `bool tint = true`: Whether it is darker on hover and press.
- `Color? tintColor`: The colour of hover and press on a coloured background; that of the text when null.
- `bool sink = true`: Whether it moves down a little when pressed.
- `bool plate = false`: Whether it is on a print and moves onto it when pressed.
- `bool target = false`: Whether it is at least as large as the smallest area to press, also inside a row.
- `AlignmentGeometry targetAlignment = AlignmentDirectional.center`: Where the content is when the area to press is larger.
- `bool busy = false`: Whether it is waiting.
- `KeyEventResult Function(FocusNode, KeyEvent)? keys`: Handles other keys than Enter and Space, such as the arrow keys.
- `WidgetStateProperty<OutlinedBorder?>? outline`: The shape of the marks for hover and focus, for each state; `radius` when null.
- `WidgetStateProperty<Color?>? overlay`: The colour over the content for each state, such as on hover; Comic's own when null.
- `MouseCursor? mouseCursor`: The mouse cursor; a hand when null, while it can be pressed.
- `RawStyleOf? look`: The style of the component: its `mouseCursor`, `depth`, `shadows` and `tapTargetSize` are used here.

Has to be true: `child != null || builder != null`.

## `ComicPanel`

Its constructors and parameters are on [its own page](panels.md).

## The motion: `ComicMotion.of(context)`

- `press`: For a button that is pressed.
- `state`: For a control that changes, such as a switch.
- `move`: For something that moves within the page, such as the mark of the selected tab.
- `raise`: For a menu or a dialog that opens.
- `travel`: For a sheet that comes from the bottom.
- `leave`: For something that closes.
- `spinner`: One turn of a spinner.
- `progress`: One run of a progress bar without a value.
- `pulse`: One change of brightness of a skeleton.
- `enter`: The curve of something that opens.
- `exit`: The curve of something that closes.
- `standard`: The curve of everything else.

## Its pieces

`ComicPanelFill`: `plain`, `inset`, `dots`, `currentUserDots`, `lamp`

`ComicSpeaker`: `narrator`, `fact`, `currentUser`, `group`, `plain`

`RawStyleOf(layers, states)`: Reads a component's styles for its current states: its own `style` first, then its component theme.

- `List<RawStyle?> layers`: The styles; the first with a value wins.
- `Set<WidgetState> states`: The component's states.
