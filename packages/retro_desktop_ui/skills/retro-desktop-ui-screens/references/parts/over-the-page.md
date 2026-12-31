# Over the page

## `showRetroDesktopDialog`

Opens a dialog and returns what it was closed with.

`showRetroDesktopDialog<T>(context, …)` gives `Future<T?>`: Opens a dialog and returns what it was closed with.

- `BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: `barrierDismissible` is whether a press outside closes it.
- `bool? escapeDismissible`: `escapeDismissible` is whether Escape does; null does the same as for a press outside.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `String? closeLabel`: `closeLabel` is what a screen reader calls the place beside it, where a press closes it; null takes a text in the app's language.

## `RetroDesktopDialogAction`

A button of a dialog, with what it returns.

`RetroDesktopDialogAction<T>(label, …)`

- `Widget label`: Its label.
- `T? value`: What the dialog returns.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool enabled = true`: Whether it can be used.
- `bool isDefaultAction = false`: Whether it is the main button.
- `bool isDestructiveAction = false`: Whether it deletes something: a stop sign is before its label.

## `RetroDesktopAlert`

A message in a page with an icon and buttons.

`RetroDesktopAlert(…)`

- `required Widget title`: The title.
- `Widget? body`: The text below the title.
- `Widget icon = const RetroDesktopGlyph(RawGlyph.warning)`: The icon.
- `Widget? meta`: A small text beside the buttons, such as a time.
- `List<Widget> actions = const []`: The buttons.
- `bool liveRegion = true`: Whether a screen reader reads it when it appears.
- `Widget? mark`: A picture in place of `icon`.
- `bool floating = true`: Whether it has a shadow, as a window has.

## `showRetroDesktopBottomSheet`

Opens a sheet.

`showRetroDesktopBottomSheet<T>(context, …)` gives `Future<T?>`: Opens a sheet at the bottom of a phone, or a window from 1024 wide, and returns what it was closed with.

- `BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: `barrierDismissible` is whether a press outside closes it.
- `bool? escapeDismissible`: `escapeDismissible` is whether Escape does; null does the same as for a press outside.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `String? closeLabel`: `closeLabel` is what a screen reader calls the place beside it, where a press closes it; null takes a text in the app's language.
