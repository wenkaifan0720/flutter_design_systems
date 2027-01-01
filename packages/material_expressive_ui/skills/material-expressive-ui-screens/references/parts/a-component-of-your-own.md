# A component of your own

`ExpressivePressable` is the press area and the surface in one: it changes its shape and its colour in each state, with Material's ripple and focus ring. For what else moves, `ExpressiveSpringTween` moves a value on one of the springs that `ExpressiveMotionKey` names.

A seat to choose:

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
    final theme = context.expressiveTheme, c = theme.colors;
    final off = onPressed == null;
    return ExpressivePressable(
      onPressed: onPressed,
      role: ExpressivePressRole.toggle,
      selected: chosen,
      shapes: ExpressivePressShapes(
        shape: theme.shapes.large,
        pressed: theme.shapes.small,
      ),
      motion: ExpressiveMotionKey.fastSpatial,
      color: off
          ? c.onSurface.withValues(alpha: .1)
          : chosen
          ? c.primary
          : c.surfaceContainerHigh,
      contentColor: off
          ? c.onSurface.withValues(alpha: .38)
          : chosen
          ? c.onPrimary
          : c.onSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(seat, style: theme.type.titleMedium),
      ),
    );
  }
}
```

## `ExpressivePressable`

`ExpressivePressable(…)`

- `required ExpressivePressShapes shapes`: The shape in each state.
- `required ExpressiveMotionKey motion`: How the shape moves.
- `required Color color`: The background colour.
- `required Color contentColor`: The colour of the text and icons, and of the effect on a press.
- `required Widget child`: The content.
- `ExpressiveComponentThemeData? componentStyle`: The style from the theme.
- `VoidCallback? onPressed`: Called when pressed.
- `VoidCallback? onLongPress`: Called on a long press.
- `ValueChanged<bool>? onPressedChanged`: Called when a press starts and when it ends.
- `bool busy = false`: Whether it is waiting.
- `bool selected = false`: Whether it is selected.
- `bool dragged = false`: Whether it is being dragged.
- `bool error = false`: Whether its value is wrong, for a style that depends on it.
- `ExpressivePressRole role = ExpressivePressRole.button`: What it is for a screen reader.
- `SemanticsRole? semanticsRole`: A role for a screen reader besides `role`, such as `SemanticsRole.tab`.
- `bool? expanded`: Whether what it opens is open; null when it opens nothing.
- `String? semanticLabel`: The name for a screen reader, in place of the text in it.
- `String? tooltip`: The text of its tooltip.
- `BorderSide side = BorderSide.none`: The border.
- `ExpressiveStateElevation elevation = ExpressiveStateElevation.none`: The height of the shadow in each state.
- `ExpressiveMotionKey elevationMotion = ExpressiveMotionKey.defaultEffects`: How the shadow moves.
- `ExpressiveElevationLevel tonalElevation = ExpressiveElevationLevel.level0`: How strongly it is tinted.
- `ExpressiveMotionKey? colorMotion = ExpressiveMotionKey.fastEffects`: How a change of colour is animated; null changes it at once.
- `bool bounded = true`: Whether the effect of a press stays within the shape.
- `double? rippleRadius`: The radius of that circle, when not `bounded`.
- `Rect Function(Size)? rippleRect`: The area that the circle is around, when not `bounded`; all of it when null.
- `bool minimumInteractiveSize = true`: Whether it keeps a tap target that is large enough when it is smaller than that.
- `AlignmentGeometry tapTargetAlignment = AlignmentDirectional.center`: Where it is within its tap target.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The controller of its states.
- `MouseCursor? mouseCursor`: The mouse cursor; a hand when null, while it can be pressed.
- `bool stateLayers = true`: Whether hover, focus, drag and press show on it.
- `Rect Function(Size)? focusRect`: The area that the focus ring is around; all of it when null.
- `OutlinedBorder? focusShape`: The shape of the focus ring; its own when null.
- `bool focusInward = false`: Whether the focus ring is inside it, for rows without space between them.
- `bool focusRing = true`: Whether to show the focus ring.
- `Widget? focusTarget`: A widget that takes the focus in its place, such as a `RawRadio`.
- `ExpressiveOuterCorners outerCorners = ExpressiveOuterCorners.all`: The corners that a style's `corners` change.

Has to be true: `focusTarget == null || (focusNode == null && !autofocus)`.

## `ExpressiveSpringTween`

`ExpressiveSpringTween<T>(…)`

- `required T value`: The value to move to.
- `required ExpressiveMotionKey motion`: The spring.
- `required ExpressiveLerp<T> lerp`: Finds the values on the way.
- `required ValueWidgetBuilder<T> builder`: Builds the content with the current value.
- `RawMotion? token`: A motion to use instead of the spring, such as one from a style.
- `Widget? child`: Given to `builder` as it is.

## `ExpressiveMotionKey`

`ExpressiveMotionKey`: `defaultSpatial`, `fastSpatial`, `slowSpatial`, `defaultEffects`, `fastEffects`, `slowEffects`

## Its pieces

`ExpressiveComponentThemeData(…)`: The style of a component: its colours, border, shape, sizes and text, for each state it is in.

- `WidgetStateProperty<Color?>? backgroundColor`: The background colour.
- `WidgetStateProperty<Color?>? foregroundColor`: The colour of the text and the icons.
- `WidgetStateProperty<Color?>? outline`: The colour of the border, when there is no `side`.
- `WidgetStateProperty<Color?>? overlayColor`: The colour over the background while it is hovered, focused or pressed.
- `WidgetStateProperty<BorderSide?>? side`: The border.
- `WidgetStateProperty<OutlinedBorder?>? shape`: The outline.
- `WidgetStateProperty<RawCorners?>? corners`: The step for each corner; one that is null keeps the component's own.
- `WidgetStateProperty<EdgeInsetsGeometry?>? padding`: The space around the content.
- `WidgetStateProperty<Size?>? minimumSize`: The least size.
- `WidgetStateProperty<TextStyle?>? textStyle`: The style of the text.
- `WidgetStateProperty<double?>? iconSize`: The size of the icons.
- `WidgetStateProperty<Color?>? iconColor`: The colour of the icons; that of `foregroundColor` when null.
- `WidgetStateProperty<BorderRadiusGeometry?>? borderRadius`: The radius of each corner.
- `WidgetStateProperty<Size?>? maximumSize`: The largest size; null has no limit.
- `WidgetStateProperty<Size?>? fixedSize`: The size, within `minimumSize` and `maximumSize`.
- `AlignmentGeometry? alignment`: Where the content is in a component that is larger than it.
- `WidgetStateProperty<MouseCursor?>? mouseCursor`: The mouse cursor.
- `WidgetStateProperty<double?>? elevation`: The height of the shadow.
- `WidgetStateProperty<List<BoxShadow>?>? shadows`: The shadows, in place of those of `elevation`.
- `Size? tapTargetSize`: The least size of the tap target; 48 by 48 when null.
- `RawMotion? motion`: How it moves between its states; the theme's motion when null.
- `RawStyleWidgetBuilder? backgroundBuilder`: Builds something behind the content, over the background colour.
- `RawStyleWidgetBuilder? foregroundBuilder`: Builds something over or around the content, which it gets as `child`.

`ExpressiveComponentThemeData.layered(…)`: One style from several `layers`, the first being the strongest. Also takes `List<ExpressiveComponentThemeData?> layers`. Without `backgroundColor`, `foregroundColor`, `outline`, `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`, `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`, `fixedSize`, `alignment`, `mouseCursor`, `elevation`, `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder`, `foregroundBuilder`.

`ExpressiveElevationLevel`: `level0`, `level1`, `level2`, `level3`, `level4`, `level5`

`ExpressiveOuterCorners(…)`: The corners of a component that a style's `corners` change.

- `bool topStart = true`: Whether the top corner at the start changes.
- `bool topEnd = true`: Whether the top corner at the end changes.
- `bool bottomStart = true`: Whether the bottom corner at the start changes.
- `bool bottomEnd = true`: Whether the bottom corner at the end changes.

`ExpressivePressRole`: `button`, `toggle`, `tab`, `checkbox`, `radio`, `link`, `none`

`ExpressivePressShapes(…)`: The shapes of a control in each state.

- `required OutlinedBorder shape`: The usual shape.
- `OutlinedBorder? pressed`: The shape while pressed; `shape` when null.
- `OutlinedBorder? selected`: The shape while selected; `shape` when null.
- `OutlinedBorder? focused`: The shape while it has the keyboard's focus; `shape` when null.
- `OutlinedBorder? hovered`: The shape while hovered; `shape` when null.

`ExpressivePressShapes.all(…)`: The same shape in every state. Without `pressed`, `selected`, `focused`, `hovered`.

`ExpressiveStateElevation(…)`: The height of a surface in each state.

- `required ExpressiveElevationLevel rest`: The usual height.
- `ExpressiveElevationLevel? pressed`: The height while pressed; `rest` when null.
- `ExpressiveElevationLevel? focused`: The height while focused; `rest` when null.
- `ExpressiveElevationLevel? hovered`: The height while hovered; `rest` when null.
- `ExpressiveElevationLevel? dragged`: The height while dragged; `rest` when null.
- `ExpressiveElevationLevel? disabled`: The height while disabled; `rest` when null.

`ExpressiveStateElevation.all(…)`: The same height in every state. Also takes `ExpressiveElevationLevel level`. Without `rest`, `pressed`, `focused`, `hovered`, `dragged`, `disabled`.
