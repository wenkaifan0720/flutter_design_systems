# Over the page

## `showMacOs9Dialog`

Opens a dialog and returns what it was closed with.

`showMacOs9Dialog<T>(…)` gives `Future<T?>`: Opens a `MacOs9Dialog` or a `MacOs9Alert` and returns what it is closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `MacOs9Alert`

A question with a sign and its buttons.

`MacOs9Alert(…)`

- `Widget? title`: The title, usually a `Text`; most alerts have none.
- `Widget? icon`: A picture before the message, 32 pixels large.
- `required Widget message`: What it says, usually a `Text`.
- `Widget? detail`: More about it in small letters, usually a `Text`.
- `required List<Widget> actions`: The buttons, usually `MacOs9Button`s, the default one last.

## `MacOs9ContextMenu`

Commands with the right button or a long press.

`MacOs9ContextMenu(…)`

- `required List<MacOs9MenuEntry> entries`: The rows, in order.
- `String? semanticLabel`: The name for a screen reader.
- `String? regionLabel`: The name of `child` for a screen reader, such as "Files"; null uses the text in it.
- `required Widget child`: The widget that the menu is for.

## Its pieces

`MacOs9MenuEntry(…)`: A row of a menu: a command, a submenu or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `Widget? icon`: The picture before the label, 16 pixels large; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `String? detail`: A short note at the end of the row, such as how many there are; null for none.
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.

`MacOs9MenuEntry.divider(…)`: A line between two groups of commands. Without `label`, `icon`, `shortcut`, `detail`, `checked`, `isRadio`, `children`, `onPressed`.
