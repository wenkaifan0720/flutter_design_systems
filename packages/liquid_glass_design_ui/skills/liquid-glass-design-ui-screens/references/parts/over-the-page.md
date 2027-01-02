# Over the page

## `showGlassAlert`

Asks a question in the middle of the screen.

`showGlassAlert(context, …)` gives `Future<Object?>`: Shows an alert over the page, in the middle of the screen; an answer puts it away and runs as it goes.

- `BuildContext context`: It is laid in the `Navigator` of `context`, or in the outermost one where that is in a `Navigator` under a tab bar or the like; the future ends as the alert starts to go, with the chosen answer's `GlassAlertAction.value`, or null where it closed without one.
- `required String title`: A screen reader hears an alert called by `title`.
- `String? message`: The text below the title.
- `Widget? content`: `content` lies under the message, such as a field to type a name in.
- `ValueChanged<bool>? onDontAskAgainChanged`
- `String? dontAskAgainLabel`
- `VoidCallback? onHelp`
- `required List<GlassAlertAction> actions`: The actions.
- `Brightness? brightness`: `brightness` is light or dark glass; the platform's when null.

## `GlassAlertAction`

One answer of an alert.

`GlassAlertAction(…)`

- `required String label`: Its words, and what a screen reader calls it.
- `required VoidCallback? onPressed`: What it does; off when null.
- `bool isDestructiveAction = false`: Whether it destroys or removes something: its words are red.
- `bool cancel = false`: Whether it puts the question away without doing anything.
- `bool isDefaultAction = false`: Whether it is the answer an alert suggests, as Save once a name is typed: filled with the accent, its words white, and Return chooses it wherever the keyboard is in the alert.
- `Object? value`: What `showGlassAlert` hands back when it is chosen, for an app that would rather wait for the answer than give each something to do:

## `showGlassSheet`

Brings a sheet up from code and hands back its answer.

`showGlassSheet<T>(context, …)` gives `Future<T?>`: Brings a `GlassSheet` up over the page, with what `builder` makes on it, and hands back what it was closed with.

- `BuildContext context`: It is laid in the `Navigator` of `context`, or in the outermost one where that is in a `Navigator` under a tab bar or the like.
- `required WidgetBuilder builder`: Builds what it shows.
- `Key? from`: `from` is the key of what it grows out of: a `GlassButton`, a `GlassButtonGroup` or a `GlassSource`.
- `List<double>? heights`: `heights` are the heights it can rest at, counted as in `GlassSheet.heights`; null makes it as high as what lies on it.
- `Size cardSize = const Size(580, 660)`: `cardSize` is its size in the middle of a wide screen.
- `double margin = 8`: `margin` is how far it stays away from the sides.
- `Color? barrierColor`: `barrierColor` lies over the page under it; null takes a black.
- `Offset? anchorPoint`: `anchorPoint` chooses the half of a folding screen it stands in (`GlassSheet.anchorPoint`).
- `bool? dismissible`: A tap beside it, a pull, Escape and the system's back close it with null, unless `dismissible` is false: then only a pop does.
- `bool? grabber`: `grabber` is whether a grabber shows at its top; null shows one when it has several heights.
- `bool? opaque`: `opaque` makes it opaque or glass at every height (`GlassSheet.opaque`).
- `bool grouped = false`: `grouped` is whether what lies on it is an inset grouped list.
- `String? semanticLabel`: The name for a screen reader.
- `Brightness? brightness`: `brightness` is light or dark glass; the platform's when null.

## `GlassSheet`

What rises from the foot of a phone, and stands in the middle of a computer's window.

`GlassSheet(…)`

- `required bool open`: Whether it is there.
- `ValueChanged<bool>? onOpenChanged`: Asks to close it, after a tap beside it, when a finger has pulled it away, after Escape or the system's back.
- `Key? from`: The key of what it comes out of on the page: a `GlassButton` or a `GlassButtonGroup`, or a `GlassSource` round a card, a picture or a row.
- `GlassKind kind = GlassKind.regular`: What it is made of.
- `GlassShape? shape`: Its outline.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `GlassTouch? touch = const GlassTouch()`: How the glass answers a finger.
- `double margin = 8`: How far it stays away from the sides of the overlay.
- `Size cardSize = const Size(580, 660)`: The room it has in the middle of a screen that is wider.
- `Color? barrierColor`: What lies over the page under it.
- `Offset? anchorPoint`: On a folding screen held like a book, the sheet stands in the half nearest to this point; null uses the half where reading starts, as Apple's does.
- `String? semanticLabel`: The name for a screen reader.
- `List<double>? heights`: The heights it can rest at: up to 1 each is a share of the room above the safe area at the foot of the screen, as SwiftUI's `.fraction`, and from 40 it is that many points above it, as its `.height`; the safe area lies under them.
- `double? height`: The one of `heights` it is at.
- `ValueChanged<double>? onHeightChanged`: Asks for another of `heights`, after a finger has let the sheet go near that, or its grabber was pressed.
- `double? undimmedUpTo`: Up to which of `heights` the page keeps its light and answers: it can be scrolled and pressed beside the sheet, the keyboard and a screen reader reach it, and only a pull or the app closes the sheet, not a tap beside it.
- `bool? dismissible`: Whether a tap beside it, a pull, Escape and the system's back ask to close it.
- `bool? grabber`: Whether a grabber shows at its top: a button that takes it to its next height, from the highest back to the lowest, and closes one of a single height.
- `bool? opaque`: Whether it is opaque at every height, or glass at every one.
- `bool grouped = false`: Whether what lies on it is an inset grouped list, `GlassListSection`s as a SwiftUI Form's: where it is opaque, it is then the grouped page colour under the cards rather than white, as Apple's sheet is under a Form.
- `required WidgetBuilder content`: What lies on it.
- `required Widget child`: What is there before.

Has to be true: `undimmedUpTo == null || heights != null`; `height == null || heights != null`.

## `showGlassMenu`

Opens a menu out of the widget that asks, as from a row's own key.

`showGlassMenu(context, …)` gives `Future<void>`: Opens a menu of `items`, or of what `itemBuilder` gives, out of the widget at `context`, and ends once the menu closes: after the item that was chosen has been called, or after a tap beside it, Escape or the system's back.

- `BuildContext context`: That is so where the widget at `context` is a button of glass, a `GlassButton.plain` or a `GlassSource`, with nothing beside it.
- `List<GlassMenuItem>? items`: With `items` they stay as they are.
- `List<GlassMenuItem> Function(BuildContext)? itemBuilder`: With `itemBuilder` the menu asks for its rows again after one of them was chosen that leaves it open (`GlassMenuItem.closeOnActivate`), and shows what they are now, as which of them is checked.
- `bool fixedOrder = false`: With `fixedOrder` the rows keep their order from the top down, also where the menu opens upwards.
- `String? semanticLabel`: `semanticLabel` is what a screen reader calls it.
- `Brightness? brightness`: `brightness` is light or dark glass; the platform's when null.

Has to be true: `(items == null) != (itemBuilder == null)`.

## `GlassMenuItem`

One row of a menu, a submenu, a heading, a line between groups, or a few acts side by side.

`GlassMenuItem(…)`

- `required String label`: What the row says, and what a screen reader says; null for a divider and for `GlassMenuItem.icons`.
- `String? subtitle`: A second line under the `label`, smaller and grey, as an iOS menu's subtitle: what the row stands for now, such as how many filters are on.
- `Widget? icon`: Comes before the `label`.
- `required VoidCallback? onPressed`: Called when the row is chosen, once the menu has begun to close; see `closeOnActivate`.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red in the iOS menu; a desktop's menu draws it as any row, as a Mac does.
- `bool? checked`: Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked.
- `bool mixed = false`: Whether it stands for several that are not all the same, as Bold does for words of which some are: a short line in the place of the check, and a screen reader hears it mixed.
- `MenuSerializableShortcut? shortcut`: Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac).
- `bool closeOnActivate = true`: Whether the menu closes as the row is chosen.
- `GlassMenuItem? alternate`: What the row is instead while Option is held, Alt on other systems, as Close Window is Close All Windows in a Mac's menus: its name, its icon, its shortcut and what it does change together, in the same place, and back as the key is let go.

Has to be true: `!mixed || checked != true`.

`GlassMenuItem.submenu(…)`: A row named `label` that opens `items`: over a phone's menu, under a heading of the same name; on a wider screen and on a desktop, beside the row. Also takes `required List<GlassMenuItem> items`. Without `onPressed`, `isDestructiveAction`, `checked`, `mixed`, `shortcut`, `closeOnActivate`, `alternate`.

`GlassMenuItem.icons(…)`: The `items` side by side, by their icons, as the few that a menu is opened for most. Also takes `List<GlassMenuItem> items`. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `mixed`, `shortcut`, `closeOnActivate`, `alternate`.

`GlassMenuItem.heading(…)`: What the rows after it have in common, small and grey over them, up to the next heading or divider. Without `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `mixed`, `shortcut`, `closeOnActivate`, `alternate`.

`GlassMenuItem.divider(…)`: A line that sets the rows before it apart from the rows after it. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `mixed`, `shortcut`, `closeOnActivate`, `alternate`.

## `GlassToastAnchor`

The button a toast comes out of.

`GlassToastAnchor(…)`

- `required Object tag`: What `GlassToaster.show` names it by.
- `required Widget child`: Usually a `GlassButton`.

## `GlassContextMenu`

Commands on a right click or a long press.

`GlassContextMenu(…)`

- `required List<GlassMenuItem> items`: The rows of the menu, in order.
- `Widget? preview`: What comes out of `child`, centred where `child` is; `child` itself, a little larger, when null.
- `ShapeBorder previewShape`: The outline of what is lifted: it is clipped to it, and its shadow follows it.
- `VoidCallback? onPreviewTap`: Called on a tap of what is lifted, once the menu has begun to close; a tap there only closes it when null.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `String? semanticLabel`: The name for a screen reader.
- `required Widget child`: What is held.

`GlassContextMenu.showBelow(context)` gives `void`: Shows the menu of the `GlassContextMenu` around `context` alone, hanging from the foot of `context`'s box at its leading side, as a pull-down menu does: for a button inside `child` that opens the menu with a tap.

- `BuildContext context`: A context inside the app.

## `GlassSelectionArea`

Words on a page that can be marked and copied, across several texts.

`GlassSelectionArea(…)`

- `ValueChanged<SelectedContent?>? onSelectionChanged`: Called with what is marked, and with null once nothing is.
- `FocusNode? focusNode`: The focus node; null creates one.
- `Brightness? brightness`: Light or dark glass for the menu and the magnifier; null: the platform's.
- `required Widget child`: The page's words, and what else is among them.

## `GlassDraggable`

A thing a finger holds and carries off, by itself or out of its GlassContextMenu.

`GlassDraggable<T>(…)`

- `required T data`: What a `DragTarget` gets.
- `Axis? axis`: The way it can go, as `Draggable.axis`; any when null.
- `Widget? feedback`: What goes with the finger; `child` in its own size, with a shadow round `shape`, when null.
- `Widget? childWhenDragging`: What stands in the place of `child` meanwhile; nothing, and the place stays as large as it is, when null.
- `Offset feedbackOffset = Offset.zero`: Where a target finds it, from the finger, as `Draggable.feedbackOffset`.
- `ShapeBorder shape`: The outline of the shadow under `child` on its way.
- `DragAnchorStrategy dragAnchorStrategy = childDragAnchorStrategy`: Where the finger has it, as `Draggable.dragAnchorStrategy`.
- `bool enabled = true`: Whether it can be carried off now: not while a list is edited, for one.
- `VoidCallback? onDragStarted`: Called as it comes off the page.
- `DragUpdateCallback? onDragUpdate`: Called as it moves.
- `DragEndCallback? onDragEnd`: Called as it is let go.
- `VoidCallback? onDragCompleted`: Called when a target has taken it.
- `DraggableCanceledCallback? onDraggableCanceled`: Called when it was let go where nothing takes it, or given up with Escape, as it sets off back to its place.
- `required Widget child`: What can be carried off.

## Its pieces

`GlassKind`: `regular`, `clear`

`GlassShape.capsule()`: The outline of a `Glass`.

`GlassShape.rounded(…)`: A rectangle with corners of `radius` that ease into its sides. Also takes `double radius`, `double? bottom`.

`GlassShape.concentric(…)`: Corners that follow those of what holds the part, as a button in the corner of a card has them: each is as round as the container's there less the distance to the container's sides, the larger of the two. Also takes `double? minimum`, `bool uniform = false`.

`GlassTouch(…)`: How glass answers a finger.

- `double growth = 1`: How much the glass, with what is on it, grows under a finger.
- `double stretch = 1`: How far it stretches after a finger that pulls at it.
- `double light = 1`: How brightly it lights up around the finger.

`GlassTouch.bar(…)`: Answers as a bar does that has controls on it.
