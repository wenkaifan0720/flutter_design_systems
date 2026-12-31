# Over the page

## `showExpressiveDialog`

Opens a dialog and waits for its answer.

`showExpressiveDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` builds, and returns what it closes with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: Escape and the back button close it, and so does a press outside unless `barrierDismissible` is false.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.

## `ExpressiveDialogAction`

One button of a dialog and the answer it gives.

`ExpressiveDialogAction(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when pressed, after the dialog has closed.
- `Object? value`: What the dialog returns.
- `bool closesDialog = true`: Whether it closes the dialog.
- `bool enabled = true`: Whether it can be pressed.
- `bool filled = false`: Whether it is a filled button, for the one action that matters most.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
