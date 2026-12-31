# Over the page

## `showGlossDialog`

Shows a dialog and gives back its answer.

`showGlossDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` builds.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `bool? barrierDismissible`: Whether a press outside closes it.

## `GlossDialogAction`

A button of a GlossDialog.

`GlossDialogAction(…)`

- `required Widget label`: Its text.
- `String? semanticLabel`: The name for a screen reader, where the label isn't text.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool isDefaultAction = false`: Whether it is the dialog's main action, in the accent colour, or red with `isDestructiveAction`.
- `bool isDestructiveAction = false`: Whether it destroys something.
