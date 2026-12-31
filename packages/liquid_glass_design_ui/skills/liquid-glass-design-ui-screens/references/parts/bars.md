# Bars

## `GlassBarItem`

One button of a bar.

`GlassBarItem(…)`

- `Widget? icon`: Its icon.
- `Widget? label`: Its words, mostly a `Text`.
- `required VoidCallback? onPressed`: What a tap, Enter or Space does.
- `bool selected = false`: Whether what it turns on or off is on, such as a filter: it lies on the page's accent then, what is on it white, or on an iPhone or an iPad in dark mode dark where that reads better.
- `String? semanticLabel`: What a screen reader calls it; when null its words, or Back and Show Sidebar in the app's language.
- `Object? tag`: The same on two pages, or on one before and after it changes its bar, for what is one button on both, as Edit is that becomes Done: it changes at once.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `GlassBarItemPriority priority = GlassBarItemPriority.standard`: How long it stays in its bar where the bar is too narrow for every button of its group: the others go into a ··· menu at the group's end first, or into the group's own `GlassBarItem.menu`.

Has to be true: `icon != null || label != null`.

`GlassBarItem.back(…)`: The button that goes back: a chevron pointing to the start of the line. Without `icon`, `label`, `selected`, `tag`, `priority`.

`GlassBarItem.sidebar(…)`: The button that shows a hidden sidebar: a window with a narrow pane at its start. Without `icon`, `label`, `selected`, `tag`, `priority`.

`GlassBarItem.menu(…)`: A button that opens a menu of `menu` out of its group's glass, as More does where a bar's buttons have gone into it: the whole group grows into the menu and goes back into it, as on iPadOS. Also takes `required List<GlassMenuItem> menu`. Needs `icon`, `semanticLabel`. Without `label`, `onPressed`, `selected`, `priority`.

## `GlassToolbar`

The bar at the foot of an opened page.

`GlassToolbar(…)`

- `required List<Widget> children`: Its groups, words and spacers, in reading order.
- `String? semanticLabel`: The name for a screen reader.

## `GlassBarSpacer`

Pushes the groups of a bar apart.

`GlassBarSpacer()`

## Its pieces

`GlassBarItemPriority`: `low`, `standard`, `high`

`GlassMenuItem(…)`: One line of a menu: something to do, a submenu of more of them, or a line between groups of rows.

- `required String label`: What the row says, and what a screen reader says; null for a divider.
- `String? subtitle`: A second line under the `label`, smaller and grey, as an iOS menu's subtitle: what the row stands for now, such as how many filters are on.
- `Widget? icon`: Comes before the `label`.
- `required VoidCallback? onPressed`: Called when the row is chosen, once the menu has begun to close.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red in the iOS menu; a desktop's menu draws it as any row, as a Mac does.
- `bool? checked`: Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked.
- `MenuSerializableShortcut? shortcut`: Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac).

`GlassMenuItem.submenu(…)`: A row named `label` that opens `items`: over a phone's menu, under a heading of the same name; on a wider screen and on a desktop, beside the row. Also takes `required List<GlassMenuItem> items`. Without `onPressed`, `isDestructiveAction`, `checked`, `shortcut`.

`GlassMenuItem.divider(…)`: A line that sets the rows before it apart from the rows after it. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`.
