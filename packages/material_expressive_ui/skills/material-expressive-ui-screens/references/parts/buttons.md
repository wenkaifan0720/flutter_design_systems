# Buttons

## `ExpressiveButton`

The common button in one of five kinds and five sizes.

## `ExpressiveOutlinedButton`

A button of middle weight, with an outline.

`ExpressiveOutlinedButton(…)`

- `required Widget child`: The label.
- `VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool busy = false`: Whether its action is going on.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: The corners.
- `Widget? icon`: An icon before the label.
- `Widget? leading`: Another widget before the label, in place of `icon`.
- `Widget? trailingIcon`: An icon after the label.
- `bool expand = false`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `ExpressiveTextButton`

The least of a page's buttons.

`ExpressiveTextButton(…)`

- `required Widget child`: The label.
- `VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool busy = false`: Whether its action is going on.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: The corners.
- `Widget? icon`: An icon before the label.
- `Widget? leading`: Another widget before the label, in place of `icon`.
- `Widget? trailingIcon`: An icon after the label.
- `bool expand = false`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `ExpressiveFabMenu`

A floating button that opens into a few related acts.

`ExpressiveFabMenu(…)`

- `required Widget icon`: The icon while closed.
- `required List<ExpressiveFabMenuItem> items`: The actions, from top to bottom.
- `String? semanticLabel`: The name of the button for a screen reader, such as `Create`.
- `Widget closeIcon = const ExpressiveGlyph(RawGlyph.close)`: The icon while open.
- `bool? expanded`: Whether it is open, when you keep that yourself.
- `bool initiallyExpanded = false`: Whether it is open at the start, when it keeps that itself.
- `ValueChanged<bool>? onExpandedChanged`: Called when the user opens or closes it.
- `ExpressiveFabSize size = ExpressiveFabSize.standard`: The size of the closed button.
- `ExpressiveFabMenuColor color = ExpressiveFabMenuColor.primary`: The colours.
- `CrossAxisAlignment alignment = CrossAxisAlignment.end`: On which side the items and the button line up.
- `bool padded = true`: Whether there is a space of 16 around it.
- `bool overlayItems = false`: Whether the items open over the page instead of in the menu's own space, so that the menu never takes more space than its button.
- `bool scrim = false`: Whether the page is dimmed while it is open.
- `Key? buttonKey`: A key for the button, such as for a tour.
- `ExpressiveComponentThemeData? itemStyle`: The style of all items, below each item's own.

Has to be true: `!scrim || overlayItems`. A FAB menu aligns its items start, center or end.

## `ExpressiveToggleButton`

A button that stays on or off.

`ExpressiveToggleButton(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `required Widget label`: The label.
- `ExpressiveToggleButtonKind kind = ExpressiveToggleButtonKind.filled`: The kind.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: The corners while off.
- `Widget? icon`: An icon before the label.
- `ExpressiveToggleButtonColors? colors`: The colours, in place of those of its kind.
- `ExpressivePressShapes? shapes`: The shapes, in place of those of its size.
- `bool expand = false`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`ExpressiveButtonKind`: `filled`, `tonal`, `outlined`, `elevated`, `text`

`ExpressiveButtonShape`: `round`, `square`

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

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

`ExpressiveFabMenuColor`: `primary`, `secondary`, `tertiary`, `vibrant`

`ExpressiveFabMenuItem(…)`: One action in an `ExpressiveFabMenu`.

- `required Widget icon`: The icon, such as an `Icon` with one of `ExpressiveSymbols`.
- `required Widget label`: The label.
- `required void Function(BuildContext) onPressed`: Called when pressed.

`ExpressiveFabSize`: `standard`, `medium`, `large`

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

`ExpressiveToggleButtonColors(…)`: The colours of a toggle button.

- `Color? container`: The background while off.
- `Color? content`: The label and the icon while off.
- `Color? checkedContainer`: The background while on.
- `Color? checkedContent`: The label and the icon while on.

`ExpressiveToggleButtonKind`: `filled`, `elevated`, `tonal`, `outlined`
