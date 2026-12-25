# Over the page

## `FrostedSheet`

A sheet for a short form or a choice; it gives back what was chosen.

`FrostedSheet(…)`

- `required Widget title`: The head's title.
- `required List<Widget> children`: The body's parts, in order, 12 apart.
- `List<Widget> foot = const []`: The acts at the panel's foot: one takes the whole width, two share it.
- `RawSheetEdge edge = RawSheetEdge.end`: The screen edge the panel stands at, in reading terms: the end is the right in English and the left in Arabic.
- `VoidCallback? onClose`: What the close does; null pops the sheet's route.

`FrostedSheet.showSide<T>(context, …)` gives `Future<T?>`: Raises a side sheet at `edge` over the whole app (the root navigator, `FrostedHost.navigatorOf`): a `FrostedSheet` headed by `title`, holding `builder`'s parts and `foot`'s acts, `width` wide.

- `BuildContext context`
- `required String title`
- `required List<Widget> Function(BuildContext) builder`
- `List<Widget> Function(BuildContext)? foot`
- `RawSheetEdge edge = RawSheetEdge.end`
- `double width = FrostedChromeMetrics.sideSheetWidth`

`FrostedSheet.show<T>(context, …)` gives `Future<T?>`: Raises a transient sheet over the whole app (the app's root navigator, `FrostedHost.navigatorOf`): an `FrostedSheetShell` headed by `title`, holding `builder`'s parts and `foot`'s acts.

- `BuildContext context`
- `required String title`
- `required List<Widget> Function(BuildContext) builder`
- `List<Widget> Function(BuildContext)? foot`
- `bool close = true`

## `FrostedContextMenu`

Commands on a right click or a long press.

`FrostedContextMenu(…)`

- `required List<RawMenuEntry> items`: The menu's rows, in order: commands, submenus and dividers.
- `required Widget child`: The region that opens it.
- `String? semanticLabel`: What a screen reader calls the menu; null: none.

## `FrostedNudge`

One line of advice inside a pane, with a small button.

`FrostedNudge(text, …)`

- `Widget text`: The nudge's words.
- `Widget? icon`: The mark's glyph; null for the clock Frosted sets on its warning, or the check when `ok`.
- `bool ok = false`: Whether it is good news (the calm text colour, not the warm one).
- `Widget? action`: An act at its end.
