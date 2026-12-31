# Over the page

## `showStreamlineDialog`

Opens a dialog and waits for its answer.

`showStreamlineDialog<T>(…)` gives `Future<T?>`: Shows a `StreamlineDialog`, or whatever `builder` builds, over the darkened page.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool? barrierDismissible`: `barrierDismissible` says for both whether the press does.
- `bool isAlert = false`: `isAlert` tells a screen reader that it is an alert.
- `String? semanticLabel`: The name for a screen reader.

## `StreamlineSheet`

The plate of a bottom sheet: a grip, a title, its content.

`StreamlineSheet(…)`

- `required Widget child`: The content of the sheet.
- `Widget? title`: Its heading.
- `List<Widget> footer = const []`: Buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button beside the heading; null shows no close button.
- `ScrollController? scrollController`: The scroll controller of the content, from a sheet that can be dragged.

## `StreamlineSideSheet`

The plate of a side sheet.

`StreamlineSideSheet(…)`

- `required Widget child`: The content of the sheet.
- `Widget? title`: Its heading.
- `List<Widget> footer = const []`: Buttons at the bottom, the main one last.
- `VoidCallback? onClose`: Called by the close button beside the heading; null shows no close button.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge it slides in from.

## `StreamlineContextMenu`

Commands on a right click or a long press.

`StreamlineContextMenu(…)`

- `required List<StreamlineMenuEntry> entries`: The entries, in order.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawSheetEdge`: `start`, `end`

`StreamlineMenuEntry(…)`: One entry of a `StreamlineMenu`: an action, or a line between groups.

- `required String label`: Its text.
- `Widget? labelWidget`: A widget in place of `label`, as a `StreamlineSwap` that changes while the menu is open.
- `VoidCallback? onPressed`: Called when chosen; null disables it.
- `Widget? icon`: An icon before the text.
- `bool? checked`: Whether it is the option in use, shown by a check mark and told by a screen reader.
- `String? shortcut`: A keyboard shortcut after the text.
- `bool isDestructiveAction = false`: Whether the action destroys something; the text is then in the error colour.
- `List<StreamlineMenuEntry>? children`: The entries of a submenu, in a `StreamlineMenuBar` or a `StreamlineContextMenu`.

`StreamlineMenuEntry.divider(…)`: A line between groups of entries. Without `label`, `labelWidget`, `onPressed`, `icon`, `checked`, `shortcut`, `isDestructiveAction`, `children`.
