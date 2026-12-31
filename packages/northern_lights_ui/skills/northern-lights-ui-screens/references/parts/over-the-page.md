# Over the page

## `showAuroraDialog`

Opens a dialog and returns what it was closed with.

`showAuroraDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`, and returns what it was closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `AuroraSheet`

A sheet at the bottom, with a title and buttons.

`AuroraSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button; null shows none.
- `ScrollController? scrollController`: The scroll controller of `child`, so that a drag moves the sheet when the content is at its top.
- `required Widget child`: What is on it.

## `AuroraSideSheet`

A sheet at the side.

`AuroraSideSheet(…)`

- `Widget? title`: The title.
- `List<Widget> actions = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button; null shows none.
- `RawSheetEdge edge = RawSheetEdge.end`: The side it is at.
- `required Widget child`: What is on it.

## `AuroraContextMenu`

A menu that opens with a right click or a long press.

`AuroraContextMenu(…)`

- `required List<RawMenuEntry> entries`: The entries of the menu.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What the menu is for.

## Its pieces

`RawSheetEdge`: `start`, `end`
