# Over the page

## `showTermConfirmDialog`

Asks a yes or no question and waits for the answer.

`showTermConfirmDialog(…)` gives `Future<bool?>`: Asks a question with yes and no.

- `required BuildContext context`: A context inside the app.
- `required Widget title`: The title.
- `required Widget message`: The text below the title.
- `required String confirmLabel`: The label of the confirming button.
- `String? cancelLabel`: The label of the button that cancels.
- `bool isDestructiveAction = false`: Whether it deletes something, which makes it red.
- `String? typedConfirmation`: `typedConfirmation` is a text that must be typed before yes can be chosen; null for none.
- `bool? sheet`: It is a sheet on a window less than 600 wide, unless you set `sheet`.

## `showTermDialog`

Opens a dialog of your own.

`showTermDialog<T>(…)` gives `Future<T?>`: Opens the dialog of `builder`.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: If `barrierDismissible` is true, Escape, the back button and a tap beside it close it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.

## `showTermSheet`

Opens a sheet at the bottom.

`showTermSheet<T>(…)` gives `Future<T?>`: Opens the sheet of `builder`.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool barrierDismissible = true`: If `barrierDismissible` is true, Escape, the back button and a tap beside it close it.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `double? dialogFrom = 600`: From `dialogFrom` wide it is in the middle of the window; null keeps it at the bottom.

## `showTermActionSheet`

A few actions for one thing.

`showTermActionSheet<T>(…)` gives `Future<T?>`: Shows a few actions at the bottom of the screen.

- `required BuildContext context`: A context inside the app.
- `required List<TermSheetAction<T>> actions`: The actions.
- `Widget? title`: The title.
- `Widget? message`: The text below the title.
- `String? cancelLabel`: The label of the button that cancels.
- `double? dialogFrom = 600`: From `dialogFrom` wide they are in the middle of the window; null keeps them at the bottom.

## `TermContextMenu`

A menu on a right click or a long press.

`TermContextMenu(…)`

- `required List<RawMenuEntry> menuChildren`: The entries.
- `required Widget child`: What it opens on.
- `String? semanticLabel`: The name of the menu for a screen reader.
- `String? regionLabel`: The name of `child` for a screen reader, if it has several texts; null reads them.
- `bool mergeSemantics = false`: Whether a screen reader reads `child` as one thing, with the menu as its action.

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

`TermSheetAction<T>(…)`: An action of `showTermActionSheet`.

- `required Widget label`: Its label.
- `required T value`: The result when it is chosen.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.
