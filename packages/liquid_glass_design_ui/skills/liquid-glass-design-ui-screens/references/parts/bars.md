# Bars

## `GlassBarItem`

One button of a bar.

`GlassBarItem(…)`

- `Widget? icon`: Its icon.
- `Widget? label`: Its words, mostly a `Text`.
- `required VoidCallback? onPressed`: What a tap, Enter or Space does.
- `bool selected = false`: Whether what it turns on or off is on, such as a filter: it lies on the page's accent then, what is on it white, or on an iPhone or an iPad in dark mode dark where that reads better.
- `String? semanticLabel`: What a screen reader calls it; when null its words, or Show Sidebar in the app's language, and for Back the title of the page it goes to and the word: "Letters, Back".
- `Object? tag`: The same on two pages, or on one before and after it changes its bar, for what is one button on both, as Edit is that becomes Done: it changes at once.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool isDefaultAction = false`: Whether Return presses it wherever the keyboard is in the `GlassSheet` or `GlassPopover` its bar lies in, as a sheet's Done on a Mac and on an iPad with a keyboard, also while it is in the ··· menu.
- `GlassBarItemPriority priority = GlassBarItemPriority.standard`: How long it stays in its bar where the bar is too narrow for every button of its group: the others go into a ··· menu at the group's end first, or into the group's own `GlassBarItem.menu`.

Has to be true: `icon != null || label != null`.

`GlassBarItem.back(…)`: The button that goes back: a chevron pointing to the start of the line. Also takes `bool pagesBefore = true`. Without `icon`, `label`, `selected`, `tag`, `isDefaultAction`, `priority`.

`GlassBarItem.sidebar(…)`: The button that shows a hidden sidebar: a window with a narrow pane at its start. Without `icon`, `label`, `selected`, `tag`, `isDefaultAction`, `priority`.

`GlassBarItem.menu(…)`: A button that opens a menu of `menu` out of its group's glass, as More does where a bar's buttons have gone into it: the whole group grows into the menu and goes back into it, as on iPadOS. Also takes `required List<GlassMenuItem> menu`. Needs `icon`, `semanticLabel`. Without `label`, `selected`, `isDefaultAction`, `priority`.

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

Used with it: [`GlassMenuItem`](over-the-page.md).
