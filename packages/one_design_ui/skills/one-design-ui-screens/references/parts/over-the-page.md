# Over the page

## `showOneDialog`

Opens a dialog and returns what it was closed with.

`showOneDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.
- `Rect? from`: On a wide window it opens beside `from`; null takes what was just pressed, or the middle of the window.

## `OneActionSheet`

A short list of actions.

`OneActionSheet(…)`

- `required List<OneSheetAction> actions`: The actions.
- `required VoidCallback onCancel`: Called when the cancel button is pressed.
- `Widget? title`: What the actions are for.
- `Widget? message`: The text below the title.
- `Widget? cancelLabel`: The label of the cancel button; null is "Cancel" in the app's language.

## `OneSideSheet`

A sheet at the side of the window.

`OneSideSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button; null shows none.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it is at.
- `required Widget child`: What is on it.

## `OneContextMenu`

A menu that opens on a right click or a long press.

`OneContextMenu(…)`

- `required List<RawMenuEntry> entries`: The entries of the menu.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What the menu is for.

## Its pieces

`OneSheetAction(label, …)`: An action of a `OneActionSheet`.

- `String label`: Its label.
- `required VoidCallback? onPressed`: Called after the sheet has closed; null disables it.
- `Widget? icon`: The icon before its label.
- `bool isDestructiveAction = false`: Whether it deletes something: its label is red.

`RawSheetEdge`: `start`, `end`
