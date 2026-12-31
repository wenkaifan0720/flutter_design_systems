# Over the page

## `showPolariscopeDialog`

Opens a dialog and waits for its answer.

`showPolariscopeDialog<T>(…)` gives `Future<T?>`: Shows the dialog that `builder` builds.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: Whether a press outside closes it.
- `bool isAlert = false`: Set `isAlert` for a question that needs an answer.
- `String? semanticLabel`: The name for a screen reader.

## `PolariscopeSheet`

The plate of a bottom sheet: a grip, a title, its content.

`PolariscopeSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title.
- `List<Widget> footer = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `ScrollController? scrollController`: The scroll controller of the content.

## `PolariscopeSideSheet`

The plate of a side sheet.

`PolariscopeSideSheet(…)`

- `required Widget child`: The content.
- `Widget? title`: The title.
- `List<Widget> footer = const []`: The buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called when the close button is pressed; null shows no button.
- `RawSheetEdge edge = RawSheetEdge.end`: The side of the window.

## `PolariscopeContextMenu`

Commands on a right click or a long press.

`PolariscopeContextMenu(…)`

- `required List<PolariscopeMenuEntry> entries`: The items.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PolariscopeMenuEntry(…)`: An entry of a `PolariscopeMenuBar`, a `PolariscopeMenu` or a `PolariscopeContextMenu`.

- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which stays its name for a screen reader.
- `VoidCallback? onPressed`: Called when it is chosen; null disables it, unless it has `children`.
- `List<PolariscopeMenuEntry>? children`: The entries of the menu that it opens; null for a command.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether it is checked; null for an entry that can't be.
- `String? shortcut`: Its keyboard shortcut, such as "Ctrl+S", shown at the end.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

`PolariscopeMenuEntry.divider(…)`: A line between two groups of entries. Without `label`, `labelWidget`, `onPressed`, `children`, `icon`, `checked`, `shortcut`, `isDestructiveAction`.

`RawSheetEdge`: `start`, `end`
