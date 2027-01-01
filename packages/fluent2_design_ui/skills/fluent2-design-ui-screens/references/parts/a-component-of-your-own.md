# A component of your own

`Fluent2Pressable` makes any widget a button with Fluent's focus ring, and gives your builder its states: `states.press.pick` chooses the colour for them. The theme has the colours and corners of the box. For what else moves, `theme.motion` has the durations and curves.

A seat to choose:

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
    final theme = Fluent2Theme.of(context), c = theme.colors;
    final on = chosen && onPressed != null;
    return Fluent2Pressable(
      onPressed: onPressed,
      selected: chosen,
      builder: (context, states) => DecoratedBox(
        decoration: BoxDecoration(
          color: states.press.pick(
            c.neutralBackground1,
            c.neutralBackground1Hover,
            c.neutralBackground1Pressed,
          ),
          border: Border.all(
            color: on ? c.compoundBrandStroke : c.neutralStroke1,
            width: on ? 2 : 1,
            strokeAlign: BorderSide.strokeAlignCenter,
          ),
          borderRadius: BorderRadius.circular(theme.radiusMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.body1Strong.copyWith(
              color: states.enabled
                  ? c.neutralForeground1
                  : c.neutralForegroundDisabled,
            ),
          ),
        ),
      ),
    );
  }
}
```

## `Fluent2Pressable`

`Fluent2Pressable(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it, unless there is an `onLongPress`.
- `Widget? child`: The content, the same in every state.
- `Widget Function(BuildContext, Set<WidgetState>)? builder`: Builds the content for the current states.
- `String? semanticLabel`: The name for a screen reader; when null, the text inside.
- `String? value`: The value for a screen reader.
- `String? hint`: A hint for a screen reader.
- `Fluent2PressRole role = Fluent2PressRole.button`: Whether it is a button or a link.
- `bool? selected`: Whether it is selected, for one option of several; otherwise null.
- `bool? toggled`: Whether it is on, for a switch or a toggle button; otherwise null.
- `bool? checked`: Whether it is checked, for a check box or a radio button; otherwise null.
- `bool mixed = false`: Whether a check box is partly checked.
- `bool inGroup = false`: Whether it is a radio button, one of several of which one is selected.
- `bool? expanded`: Whether it is open, for something that opens and closes; otherwise null.
- `bool isError = false`: Whether its value is wrong, which adds `WidgetState.error`.
- `double? radius`: The focus ring's corner radius; `Fluent2ThemeData.radiusMedium` when null.
- `WidgetStateProperty<OutlinedBorder?>? shape`: The focus ring's outline; it wins over `radius`.
- `EdgeInsetsGeometry ringInsets = EdgeInsets.zero`: The space between the edge and the focus ring.
- `bool ring = true`: Whether it draws a focus ring.
- `bool excludeChild = true`: Whether `semanticLabel` replaces the text inside for a screen reader.
- `bool semantics = true`: Whether it is announced to a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onLongPress`: Called on a long press.
- `Map<LogicalKeyboardKey, void Function()>? keys`: More keys that press it while it is focused, besides Enter and Space.
- `MouseCursor? mouseCursor`: The mouse cursor; a hand when null, while it can be pressed.
- `WidgetStatesController? statesController`: The controller of its states.
- `bool padded = true`: Whether it has at least the minimum tap area on a touch platform.
- `AlignmentGeometry? childAlignment`: Where the content is in a larger tap area.
- `bool mergeSemantics = true`: Whether a screen reader gets it as one item.

Has to be true: `(child == null) != (builder == null)`.

## The motion: `theme.motion`

- `ultraFast`: `durationUltraFast`: 50 ms unless given.
- `faster`: `durationFaster`: 100 ms unless given.
- `fast`: `durationFast`: 150 ms unless given.
- `normal`: `durationNormal`: 200 ms unless given.
- `gentle`: `durationGentle`: 250 ms unless given.
- `slow`: `durationSlow`: 300 ms unless given.
- `slower`: `durationSlower`: 400 ms unless given.
- `ultraSlow`: `durationUltraSlow`: 500 ms unless given.
- `accelerateMax`: `curveAccelerateMax` unless given.
- `accelerateMid`: `curveAccelerateMid` unless given.
- `accelerateMin`: `curveAccelerateMin` unless given.
- `decelerateMax`: `curveDecelerateMax` unless given.
- `decelerateMid`: `curveDecelerateMid` unless given.
- `decelerateMin`: `curveDecelerateMin` unless given.
- `easyEaseMax`: `curveEasyEaseMax` unless given.
- `easyEase`: `curveEasyEase` unless given.
- `linear`: `curveLinear` unless given.

## Its pieces

`Fluent2PressRole`: `button`, `link`
