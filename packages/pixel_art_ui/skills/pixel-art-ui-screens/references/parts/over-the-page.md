# Over the page

## `showPixelDialog`

Opens a dialog and waits for its answer.

`showPixelDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` builds.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `PixelSheet`

The panel of a bottom sheet.

`PixelSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title, usually a `Text`.
- `List<Widget> footer = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `ScrollController? scrollController`: The controller for scrolling `child`.

## `PixelSideSheet`

The panel of a side sheet.

`PixelSideSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title, usually a `Text`.
- `List<Widget> footer = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `RawSheetEdge edge = RawSheetEdge.end`: The side of the window, in the reading direction.

## `PixelContextMenu`

Commands on a right click or a long press.

`PixelContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, lines and submenus, in order.
- `required Widget child`: The widget that the menu is for.
- `String? semanticLabel`: The name for a screen reader.
