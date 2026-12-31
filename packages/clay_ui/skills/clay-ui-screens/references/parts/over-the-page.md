# Over the page

## `showClayDialog`

Shows a dialog and gives back its answer.

`showClayDialog<T>(…)` gives `Future<T?>`: Shows a dialog over the page and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `bool? barrierDismissible`: Whether a press outside closes it.

## `ClayDialogAction`

A key at the foot of a ClayDialog.

`ClayDialogAction(…)`

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool isDefaultAction = false`: Whether it is the main button, in the accent colour.
- `bool isDestructiveAction = false`: Whether it destroys something.

## `ClayContextMenu`

Commands on a right click or a long press.

`ClayContextMenu(…)`

- `required List<ClayMenuItem> items`: The items, in order.
- `required Widget child`: The widget the menu is for.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`ClayMenuItem(…)`: An item of a `ClayMenu` or a `ClayContextMenu`.

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is checked, with a tick at its end; null for an action that is no choice.
- `String? shortcut`: The keyboard shortcut to show at the end, such as "⌘D".
- `bool isDestructiveAction = false`: Whether it destroys something.
