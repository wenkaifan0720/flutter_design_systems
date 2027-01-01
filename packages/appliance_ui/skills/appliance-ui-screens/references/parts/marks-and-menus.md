# Marks and menus

## `ApplianceLamp`

A small lamp, lit or out, before the words it belongs to.

`ApplianceLamp(…)`

- `required bool lit`: Whether it is on.
- `double? size`: The diameter, or the height of a long one; null uses that of `style` and then that of the theme.
- `Color? color`: The colour; null uses the accent colour.

## `ApplianceContextMenu`

Commands on a right click or a long press.

`ApplianceContextMenu(…)`

- `required List<RawMenuEntry> entries`: The rows, in order.
- `required Widget child`: The widget that the menu is for.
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
