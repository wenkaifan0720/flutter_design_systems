# A component of your own

`LedgerPressable` makes any widget a button that shows hover, press and the keyboard focus as Ledger's do. `LedgerSurface` takes the style of your box and fades to a new one by itself. For what else moves, `LedgerMotion.of(context)` has Ledger's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
    final theme = context.ledgerTheme;
    final on = chosen && onPressed != null;
    return LedgerPressable(
      onTap: onPressed,
      selected: chosen,
      child: LedgerSurface(
        style: LedgerSurfaceStyle(
          decoration: BoxDecoration(
            color: on ? theme.textPrimary : theme.surface,
            border: Border.all(color: on ? theme.textPrimary : theme.border),
          ),
          foregroundColor: on
              ? theme.surface
              : onPressed == null
              ? theme.textFaint
              : theme.textPrimary,
        ),
        builder: (context, style, _) => DecoratedBox(
          decoration: style.decoration,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.title.copyWith(color: style.foregroundColor),
            ),
          ),
        ),
      ),
    );
  }
}
```

## `LedgerPressable`

`LedgerPressable(…)`

- `required VoidCallback? onTap`: Called when pressed; null disables it.
- `required Widget child`: What it shows.
- `String? semanticLabel`: The name for a screen reader; null reads what `child` says.
- `String? value`: The value a screen reader reads after the name.
- `String? hint`: What a screen reader adds about what a press does.
- `LedgerPressRole role = LedgerPressRole.button`: What it is for a screen reader.
- `bool? selected`: Whether it is selected; null when it can't be.
- `bool? toggled`: Whether a switch is on; null when it isn't one.
- `bool? checked`: Whether a checkbox or a radio button is checked; null when it isn't one.
- `bool mixed = false`: Whether a checkbox is partly checked.
- `bool inMutuallyExclusiveGroup = false`: Whether it is one of a group of which only one can be chosen.
- `bool? expanded`: Whether what it opens is open; null when it opens nothing.
- `bool isError = false`: Whether its value is wrong.
- `BorderRadiusGeometry borderRadius = BorderRadius.zero`: The corners of `child`, for what shows a press and the focus.
- `EdgeInsetsGeometry ringInsets = EdgeInsets.zero`: How far inside `child` its background is.
- `bool rulesFocus = true`: Whether the focus is shown as two lines below it.
- `bool excludeChild = true`: Whether a screen reader reads only the `semanticLabel` and not `child`.
- `double pressedOpacity = 1`: The opacity while it is pressed; at 1 its colours get darker instead.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onLongPress`: Called on a long press.

Has to be true: `pressedOpacity >= 0 && pressedOpacity <= 1`.

## `LedgerSurface`

`LedgerSurface(…)`

- `required LedgerSurfaceStyle style`: The style it goes to.
- `required Widget Function(BuildContext, LedgerSurfaceStyle, Widget?) builder`: Draws the control in the style of the moment.
- `Duration? duration`: How long a change takes; null takes `LedgerMotion.fast` of the theme.
- `Widget? child`: What doesn't change with the style.

## The motion: `LedgerMotion.of(context)`

- `fast`: A press, a check mark or the focus of a field.
- `base`: A section that opens, a row, or a sheet that closes.
- `slow`: A sheet that opens, a counter, or a change of theme.
- `fastDuration`: The time of `fast`.
- `baseDuration`: The time of `base`.
- `slowDuration`: The time of `slow`.
- `fastCurve`: The curve of `fast`.
- `baseCurve`: The curve of `base`.
- `slowCurve`: The curve of `slow`.

## Its pieces

`LedgerPressRole`: `button`, `link`

`LedgerSurfaceStyle(…)`: How a control looks in a state, for a `LedgerSurface`: its background, border, shadow and colours.

- `required Color foregroundColor`: The colour of the text and the icons.
- `BoxDecoration decoration = const BoxDecoration()`: The background, the border and the shadow.
- `Color? quiet`: A lighter colour for what is beside the text, such as a number; null for none.
- `Color? rule`: The colour of a line below the text; null for none.
