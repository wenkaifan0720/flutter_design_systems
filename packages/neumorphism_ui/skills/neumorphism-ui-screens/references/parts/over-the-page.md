# Over the page

## `showNeumorphicDialog`

Opens a dialog and waits for its answer.

`showNeumorphicDialog<T>(context, …)` gives `Future<T?>`: Shows a dialog over the page and completes with the value it is closed with.

- `BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: `builder` usually returns a `NeumorphicDialog`.
- `bool barrierDismissible = true`: Escape and going back close it, and a press outside does too, unless `barrierDismissible` is false.
- `bool useRootNavigator = true`: Whether it is over the whole app, not only over the nearest navigator.
- `String? closeLabel`: `closeLabel` is what a screen reader calls the place beside it, where a press closes it; null takes a text in the app's language.

## `NeumorphicActionSheet`

What can be done to one thing, from the foot of a phone.

`NeumorphicActionSheet<T>(…)`

- `required List<NeumorphicActionSheetAction<T>> actions`: The actions, in order.
- `required ValueChanged<T> onSelected`: Called with the value of the chosen action.
- `Widget? title`: The title, such as what the actions are for.
- `Widget? message`: The text below the title.
- `VoidCallback? onCancel`: Called when Cancel is pressed; null shows no such button.
- `Widget? cancelLabel`: The label of that button; null says "Cancel" in the user's language.

## `NeumorphicSheet`

A panel at one side of the page.

`NeumorphicSheet(…)`

- `required Widget title`: The title, usually a `Text`.
- `required Widget child`: The content.
- `List<Widget> actions = const []`: The buttons at the bottom.
- `VoidCallback? onClose`: Called by the close button; null shows no close button.

## `NeumorphicContextMenu`

Commands on a right click or a long press.

`NeumorphicContextMenu(…)`

- `required List<RawMenuEntry> menuChildren`: The menu's items.
- `required Widget child`: The widget the menu is for.
- `String? semanticLabel`: The name for a screen reader.
- `String? regionLabel`: The name for a screen reader of a `child` that holds several things; null uses the text in it.
- `bool mergeSemantics = false`: Whether a screen reader gets `child` and its menu as one item.
- `MenuController? controller`: Opens the menu at a point of `child` with `open(position:)`, and closes it.
- `ValueChanged<bool>? onOpenChanged`: Called with true when it opens and false when it closes.

## Its pieces

`NeumorphicActionSheetAction<T>(value, …)`: An action of a `NeumorphicActionSheet`.

- `T value`: The value that `showNeumorphicActionSheet` returns for it.
- `required Widget label`: The label.
- `Widget? icon`: An icon before the label.
- `bool destructive = false`: Whether it destroys something, such as deleting.
- `bool enabled = true`: Whether it can be chosen.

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
