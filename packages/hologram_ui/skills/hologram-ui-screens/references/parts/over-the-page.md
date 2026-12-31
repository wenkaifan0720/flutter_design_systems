# Over the page

## `showHologramDialog`

Shows a dialog and gives back its answer.

`showHologramDialog<T>(…)` gives `Future<T?>`: Shows the dialog of `builder` over the page, and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `HologramDialog`

The question, its words and its buttons.

`HologramDialog(…)`

- `required Widget title`: The title.
- `Widget? content`: The text or other content below the title.
- `List<Widget> actions = const []`: The buttons, with the main one last.
