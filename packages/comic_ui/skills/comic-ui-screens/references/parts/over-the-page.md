# Over the page

## `showComicDialog`

Shows a dialog and gives back its answer.

`showComicDialog<T>(context, …)` gives `Future<T?>`: Opens a dialog and completes with the value given to `Navigator.pop`.

- `BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: With `barrierDismissible` false, a press beside it doesn't close it; Escape and back still do.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `String? closeLabel`: `closeLabel` is what a screen reader calls the place beside it, where a press closes it; null takes a text in the app's language.

## `ComicSwitchRow`

A setting in one row with its switch.

`ComicSwitchRow(…)`

- `required Widget label`: The label, also the name for a screen reader.
- `Widget? note`: A quieter text below the label.
- `required bool value`: Whether the switch is on.
- `ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `bool? isFirst`: Whether it is the first of a list and has no line above it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## `ComicContextMenu`

Commands on a right click or a long press.

`ComicContextMenu(…)`

- `required List<RawMenuEntry> entries`: The entries, in order.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name for a screen reader.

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
