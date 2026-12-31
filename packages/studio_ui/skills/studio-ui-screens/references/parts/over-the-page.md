# Over the page

## `showStudioDialog`

Opens a dialog and waits for its answer.

`showStudioDialog<T>(…)` gives `Future<T?>`: Shows a `StudioDialog` over the page and completes with the value it is closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.

## `StudioSheet`

The plate of a bottom sheet.

`StudioSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title.
