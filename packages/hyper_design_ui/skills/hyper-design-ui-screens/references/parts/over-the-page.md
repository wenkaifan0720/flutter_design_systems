# Over the page

## `showHyperDialog`

Opens a dialog and returns what it was closed with.

`showHyperDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `HyperDialog`

A dialog with a title, a text and buttons.

`HyperDialog(…)`

- `required Widget title`: The title.
- `Widget? content`: The text or the form below the title.
- `List<Widget> actions = const []`: The buttons, the main one last.
