# Over the page

## `showSketchDialog`

Opens a dialog and waits for its answer.

`showSketchDialog<T>(…)` gives `Future<T?>`: Shows a dialog over the page and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.

## `SketchSheet`

A sheet with a title, a close key and a foot, for a short form.

`SketchSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title, usually a `Text`.
- `VoidCallback? onClose`: Called by the close button; null shows no close button.
- `List<Widget> footer = const []`: Buttons at the bottom, the main one last.

## `SketchContextMenu`

Commands on a right click or a long press.

`SketchContextMenu(…)`

- `required List<SketchMenuItem> items`: The items, in order.
- `required Widget child`: The widget the menu is for.
- `String? semanticLabel`: The name for a screen reader.
- `String? regionLabel`: The name for a screen reader of a `child` that holds several things; null uses the text in it.
- `bool mergeSemantics = false`: Whether a screen reader gets `child` and its menu as one item.

## Its pieces

`SketchMenuItem(…)`: An action in a menu.

- `required String label`: Its text.
- `required VoidCallback? onPressed`: Called when it is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is checked, with a tick at its end; null for an action that is no choice.
- `String? shortcut`: The keyboard shortcut to show at the end, such as "⌘D".
- `bool isDestructiveAction = false`: Whether it destroys something.
