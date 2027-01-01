# Over the page

## `showCivicDialog`

Shows a dialog and gives back its answer.

`showCivicDialog<T>(…)` gives `Future<T?>`: Opens a `CivicDialog` and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: With `barrierDismissible` false only its own buttons close it.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.

## `CivicContextMenu`

Commands on a right click or a long press.

`CivicContextMenu(…)`

- `required List<RawMenuEntry> entries`: The commands, in order; `RawMenuEntry.divider` is a line between two groups.
- `required Widget child`: What the menu is for.
- `String? semanticLabel`: The name of the menu for a screen reader.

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
