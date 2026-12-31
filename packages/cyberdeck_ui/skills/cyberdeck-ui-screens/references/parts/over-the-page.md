# Over the page

## `showCyberdeckDialog`

Opens a dialog and returns what it was closed with.

`showCyberdeckDialog<T>(…)` gives `Future<T?>`: Shows a `CyberdeckDialog`.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Escape, back and a press beside it close it, unless `barrierDismissible` is false.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
