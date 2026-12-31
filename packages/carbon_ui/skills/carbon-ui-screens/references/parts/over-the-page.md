# Over the page

## `showCarbonDialog`

Shows a dialog and returns its answer.

`showCarbonDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` returns, usually a `CarbonDialog`.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Escape, or a press beside it, closes it unless `barrierDismissible` is false.
- `bool isAlert = false`: Set `isAlert` for a warning, so that a screen reader reads it as one.

## `CarbonContextMenu`

Commands on a right click or a long press.

`CarbonContextMenu(…)`

- `required List<CarbonMenuItem> items`: The items.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`CarbonMenuItem(…)`: An item of a `CarbonMenu`, a `CarbonContextMenu` or a `CarbonMenuBar`.

- `required String label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it has a checkmark, for a menu of choices; null for an item that isn't a choice.
- `String? shortcut`: Its keyboard shortcut as a text, such as "⌘D".
- `bool isDestructiveAction = false`: Whether it deletes something: it is red under the mouse.
