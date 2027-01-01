# Over the page

## `FrostedSheet`

A sheet for a short form or a choice; it gives back what was chosen.

`FrostedSheet(…)`

- `required Widget title`: The title.
- `required List<Widget> children`: The content, in a column.
- `List<Widget> foot = const []`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge of the window: at the end, or at the start.
- `VoidCallback? onClose`: Called by the close button; null closes the sheet.

`FrostedSheet.showSide<T>(context, …)` gives `Future<T?>`: Shows a side sheet at `edge` over the whole app and completes with its result, or null when it is dismissed.

- `BuildContext context`: A context inside the app.
- `required String title`: The title.
- `required List<Widget> Function(BuildContext) builder`: Builds what it shows.
- `List<Widget> Function(BuildContext)? foot`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge of the window: at the end, or at the start.
- `double width = FrostedChromeMetrics.sideSheetWidth`: `width` is how wide it is.

`FrostedSheet.show<T>(context, …)` gives `Future<T?>`: Shows a sheet over the whole app and completes with its result, or null when it is dismissed.

- `BuildContext context`: A context inside the app.
- `required String title`: The title.
- `required List<Widget> Function(BuildContext) builder`: `builder` makes its content.
- `List<Widget> Function(BuildContext)? foot`: The buttons at the bottom: one is as wide as the sheet, and two share the width.
- `bool close = true`: `close` is whether it has a close button.

## `FrostedContextMenu`

Commands on a right click or a long press.

`FrostedContextMenu(…)`

- `required List<RawMenuEntry> items`: The items: actions, submenus and dividers.
- `required Widget child`: What opens the menu.
- `String? semanticLabel`: The name of the menu for a screen reader; null for none.

## `FrostedNudge`

One line of advice inside a pane, with a small button.

`FrostedNudge(text, …)`

- `Widget text`: The text.
- `Widget? icon`: The icon; null uses a clock, or a check mark with `ok`.
- `bool ok = false`: Whether it is good news, which makes it green.
- `Widget? action`: The button at the end.

## Its pieces

`RawMenuEntry(…)`: An item of a menu: a command, a submenu with `children`, or a line between items.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `Object? data`: Anything else your builder needs to draw it.
- `bool isDestructiveAction = false`: Whether it deletes or removes something, for a warning colour.
- `Widget? labelWidget`: Shown in place of `label`; null shows `label`.
- `Widget? leading`: Shown before the label, such as an icon; null for none.
- `String? accessKey`: The letter that chooses it at once while its menu is open, such as "N" for New.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.

Has to be true: `accessKey == null || accessKey.length == 1`.

`RawMenuEntry.divider(…)`: A line between items. Without `label`, `onPressed`, `children`, `shortcut`, `checked`, `data`, `isDestructiveAction`, `labelWidget`, `leading`, `accessKey`, `isRadio`.

`RawSheetEdge`: `start`, `end`
