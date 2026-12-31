# Over the page

## `showLacquerDialog`

Shows a dialog and gives back its answer.

`showLacquerDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` builds.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Escape closes it, and so does a press outside, unless `barrierDismissible` is false.
- `bool isAlert = false`: With `isAlert`, a screen reader reads it as an alert.

## `LacquerContextMenu`

Commands on a right click or a long press.

`LacquerContextMenu(…)`

- `required List<LacquerMenuItem> items`: The items.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.
- `String? regionLabel`: The name for a screen reader of a `child` that holds several things; null uses the text in it.
- `bool mergeSemantics = false`: Whether a screen reader gets `child` and its menu as one item.

## Its pieces

`LacquerMenuItem(…)`: An action in a menu.

- `required Widget label`: Its label.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is the option in use, which shows a check mark; null when it isn't an option.
- `String? shortcut`: Its keyboard shortcut as a text, such as "⌘D".
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
