# Overlays and routes

ui_core has two kinds of overlay. A popover stands over the page beside the widget that opened it and leaves the
page working; a route is pushed on a navigator and blocks the page under it until it closes. Both handle focus, the
keyboard, a screen reader and their motion, and paint nothing: your builders draw the surface.

## Popovers

| What it is | Class | Flutter's nearest |
|---|---|---|
| A surface anchored to a widget: a menu, a picker, a card that opens on a press, a hover or focus | `RawPopover` | `RawMenuAnchor` |
| A menu opened by a secondary click or a long press | `RawContextMenu` | `ContextMenuController` |
| A select's options in a popover, a sheet or a wheel | `RawSelect`, `RawSelectPresentation` | `DropdownMenu` |
| A searchable list of commands | `RawCommandPalette`, `showRawCommandPalette` | |
| A tooltip opened by focus as well as hover, heard once with its control, that leaves the button under it its click and keeps its words while it goes | `RawTooltipFocusTrigger`, `RawTooltipPlacement`, `RawTooltipContent`, `RawTooltipSemantics` with Flutter's `RawTooltip` | `Tooltip` |

`RawPopover` takes an `anchorBuilder` for the widget it hangs from and an `overlayBuilder` for the surface;
`trigger` says what opens it (a press on the anchor, or for a hover card a pointer resting on it, keyboard focus, a
long press or a screen reader's action "Show more") and `placement` where it stands. `RawPopoverPadding` keeps every
popover under it clear of a design system's own chrome, such as a top bar. On a folding phone a popover, a menu and a
tooltip stand in the half that their anchor is in. A popover takes focus when it opens
(`focusOnOpen`), Escape and a tap outside close it, and focus goes back to the anchor. Tab closes a menu
(`arrowKeyNavigation`) and goes on to the control after its anchor. In another popover it goes round, unless `tabCloses`
is true.

A list opened from inside a popover, such as a select in a filter popover, leaves the popover open, and a pick in it
is not a tap outside. A `RawPopover` opened from inside another, `RawSelect`, `RawCombobox`, `RawTagInput` and a
`RawTextField`'s selection menu do this already. A tap in the outer popover, beside a `RawPopover` opened from inside
it, closes the inner one alone. A list your design shows in an overlay of its own (an `OverlayPortal`'s child, drawn
outside the surface) goes in a `RawPopoverTapRegion`. A route pushed from the surface (a select's sheet, a picker)
covers the popover rather than closing it when it is pushed through `RawPopover.stayOpenWhile`
(`await RawPopover.stayOpenWhile(context, Navigator.of(context).push(route))`), and the popover is there again, focus
and all, when the route goes.

## Routes

| What it is | Class | Flutter's nearest |
|---|---|---|
| A dialog, and an alert's title, content and actions | `RawModalDialogRoute`, `RawAlertDialog` | `DialogRoute`, `AlertDialog` |
| A modal route with a surface of your own | `RawModalRoute` | `PopupRoute` |
| A bottom sheet, its snap sizes and drag handle | `RawBottomSheetRoute`, `RawBottomSheetController`, `RawBottomSheetDragHandle` | `ModalBottomSheetRoute` |
| A bottom sheet as a page of a `Navigator.pages` list | `RawBottomSheetPage` | |
| A sheet from the start or the end edge | `RawSideSheetRoute` | |
| A sheet that covers the screen | `RawSheetRoute` | `PageRoute` |
| A route's surface kept above the on-screen keyboard | `RawAboveKeyboard` | |
| A route's surface whose top stays where it opened as it gets shorter (a command palette's) | `RawSteadyAlign` | `Align` |
| A title, content that scrolls and buttons, in a dialog, a sheet or a popover | `RawScrollingBody` | `AlertDialog.scrollable` |
| A row of dialog or sheet actions that stacks when it runs out of room | `RawActionBar` | `OverflowBar` |

A bottom sheet suits a phone. In a wide window its foot is far from what opened it: `dialogFrom: 600` on
`RawBottomSheetRoute` has the sheet stand in the middle there, as a dialog, and go to the foot when the window becomes
narrower. `RawBottomSheetDetails.isDialog` tells your panel to draw all its corners, and `transitionBuilder` draws how
it comes and goes there, when it isn't to fade. A sheet that stays at the foot is as wide as the window, unless
`constraints` such as `BoxConstraints(maxWidth: 560)` limit it: then it stands in the middle, and a press beside it
closes it.

On a folding phone held like a book, dialogs and sheets stand in one half of the screen: a side sheet at its own edge, the
others where reading starts, or in the half nearest to their `anchorPoint`. Half open on a table, a dialog is in the
upper half, and a sheet lies over the fold and its content scrolls across. An Android phone and an iPhone follow the
same rule. On a device with two screens, whose hinge hides a strip, a sheet keeps to one of them on a table too.

Each route traps focus while it stands, gives it back to what had it when it closes, and tells a screen reader it
is modal. A tap on the barrier closes it unless `barrierDismissible` is false.

## Asking before opening or closing

Every popover and route takes `onOpenChangeRequested`. It hears each attempt to open or close and why
(`RawOpenChangeReason`: a press on the anchor, a hover, a press outside, Escape, the system back, a drag, the
overlay's own close), and may refuse it, as Flutter's
`PopScope` does for a page. A sheet holding an unsaved draft refuses a drag down and asks first.

## Motion

Each overlay opens on a spring. Pass a `RawMotion` token as `motion` (and, for routes, `closeMotion`) to change
it: `RawMotion.spring`, `RawMotion.timed` or `RawMotion.none`. Reduce Motion is honoured for you
([Motion and haptics](motion.md)).

Move what your builder draws by the animation that it gets, for both ways. A popover that you draw without it stands
there until its motion has ended, so give it `RawMotion.none`. The lists of `RawCombobox`, `RawTagInput` and
`RawMentions` open and close at once unless you set their `motion`.

## Toasts

`RawToaster` above the app's navigator shows `RawToast`s raised from anywhere under it. Toasts keep clear of an app
shell's bar and step aside while a modal route stands over the page; [App shell](shell.md) says how. A toast is as wide
as what it holds, up to the greatest width of `constraints`, which also say when all are to be one width.
