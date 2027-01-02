# Over the page

## `showWin95Dialog`

Opens a dialog and returns what it was closed with.

`showWin95Dialog<T>(…)` gives `Future<T?>`: Opens a `Win95Dialog` or a `Win95MessageBox` and returns what it is closed with.

- `required BuildContext context`: A context inside the app.
- `required WidgetBuilder builder`: Builds what it shows.
- `bool isAlert = false`: Whether a screen reader reads it as a warning.
- `String? semanticLabel`: The name for a screen reader.

## `Win95MessageBox`

A question with a picture and its buttons.

`Win95MessageBox(…)`

- `required Widget title`: The title, usually the name of the app in a `Text`.
- `Widget? icon`: A picture before the message, 32 pixels large, usually a `Win95Picture`.
- `required Widget message`: What it says, usually a `Text`.
- `required List<Widget> actions`: The buttons, usually `Win95Button`s.

## `Win95Dialog`

A window with a form and its buttons.

`Win95Dialog(…)`

- `required Widget title`: The title, usually a `Text`.
- `Widget? icon`: A picture before the title, 16 pixels large.
- `VoidCallback? onHelp`: Called when the button with the question mark is pressed; null for no such button.
- `List<Widget> actions = const []`: The buttons below the content, usually `Win95Button`s.
- `double? width`: The width, in pixels as large as those of the letters (see `Win95Grid`); null is as wide as the content.
- `double? height`: The height in the same pixels, which `child` fills; null is as high as the content, which scrolls when it doesn't fit on the screen.
- `required Widget child`: The content.

## `Win95ContextMenu`

Commands with the right button or a long press.

`Win95ContextMenu(…)`

- `required List<Win95MenuEntry> entries`: The rows, in order.
- `String? semanticLabel`: The name of the menu for a screen reader.
- `String? regionLabel`: The name of `child` for a screen reader, such as "Files"; null uses the text in it.
- `required Widget child`: The widget that the menu is for.

## Its pieces

`Win95MenuEntry(…)`: A row of a menu: a command, a submenu or a line.

- `required String label`: The item's text, also its name for a screen reader and for typed letters.
- `Widget? icon`: The picture before the label, 16 pixels large; null for none.
- `String? shortcut`: Its keyboard shortcut as text, such as "Ctrl+S".
- `bool? checked`: Whether it has a check mark, for an item that is switched on and off; null for an item that isn't.
- `bool isRadio = false`: Whether it is one of several of which one is `checked`, such as the way a list is sorted.
- `List<RawMenuEntry>? children`: The items of its submenu; null for a command.
- `VoidCallback? onPressed`: Called when it is selected, after the menu has started to close.

`Win95MenuEntry.divider(…)`: A line between two groups of commands. Without `label`, `icon`, `shortcut`, `checked`, `isRadio`, `children`, `onPressed`.
