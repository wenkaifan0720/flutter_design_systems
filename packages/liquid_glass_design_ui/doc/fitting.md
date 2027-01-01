# Fitting widgets onto the glass

For whoever adds a part. The material is `Glass` and `GlassGroup`; the parts in `lib/src/` show how widgets sit on it.
Behaviour comes from ui_core, the look from this package; nothing here copies another package's widgets.

## What a part is made of

- **Behaviour from ui_core.** Buttons and switches on `RawButton` (`role` says what a screen reader hears), the slider on
  `RawValueHandle`, segments on `RawSegmentedButton`, tabs on `RawTabGroup` / `RawTabGroupTab`, menus, popovers and sheets on
  `RawPopover`. They give keys, focus, semantics and right to left; a part adds no key handling of its own unless ui_core lacks it.
- **Glass.** `Glass(kind, shape, brightness, tint, touch, shown)`. `touch: GlassTouch()` for something a finger presses,
  `GlassTouch.bar()` for a bar; `touch: null` for glass that only lies there. `GlassMotion.press` is told what
  pressed: where the parts have a Mac's sizes a mouse gets a Mac's answer (`MouseLaws`), except on a bar's glass; everything
  else gets the finger's. Glass doesn't answer a pointer over it: on a desktop a part on glass lays a `PointerShade` on itself, which knows
  the press, and any other part its own mark (`pointed` in `hover.dart`), both at once, from the `Hovers` mixin; on an iPad, as on an iPhone,
  nothing marks a part before a press.
  Where the chosen place is a pill that moves between the places (tab bars, segmented controls), nothing marks a place under a pointer on any
  platform: a mark there would lie beside the pill and look like a second choice.
- **The keyboard's ring.** `Ring(shown, shape, child)` draws it, in `GlassScope.accentOf`: inside the part's outline, or round it with a Mac's
  sizes. Show it from `RawFocusShown` (or a RawButton's `focused` state), so that it shows after a key and not after a finger; a Mac's field
  shows it after a click too. A part whose lens moves draws the ring on the lens (switch, slider, tabs), with `Ring.along` where the outline is
  not the child's own; a part that flies (the menu's button) draws it on the moving copy too. The ring round a part needs 3.5 points beside
  it: a clip that is nearer moves out, and only a part with nothing round it, such as a list's row, draws it inside (`lap`). An app's own
  parts have it as `GlassFocusRing`. `example/test/ring_walk_test.dart` goes through the gallery with Tab and looks at each one.
- **Tab's way.** `GlassTraversalPolicy` walks a scroll view or a group as a whole, after what lies over its top and before what lies over its
  foot. `GlassHost` gives it to its pages; what holds a page of its own (a column, a sheet, a popover) puts its content in a `PageOrder`.
- **Off.** `Faint(off, child)`: the whole part at half its strength, as measured on Apple's.
- **Room for a finger.** `Reach(child)` gives a low part the touch height of `RawTapTargets`, and a touch above or below it lands at its
  edge.
- **Sizes.** `Sizes.of(context)` has the shared numbers, a phone's or a Mac's as `GlassDevice` says; a part's own numbers stand beside each
  other for both. `MacScaled` draws a part smaller whose shape on a Mac is a phone's (a calendar, a wheel). A part that answers null for a
  size takes the one its place has.
- **Words.** `WholeWords` keeps words whole, making them smaller together (`WordGroup`, `WordRoom`) where the longest has no room.
  Words grow with the text size except where Apple's don't (tab bars, segments at 13 pt).
- **Colours that change with the glass.** `TonesChange` eases a part's colours from light to dark and to more contrast together with the
  glass; `Tones` holds the four.

## Things that are easy to get wrong

- The page under glass must be opaque: glass shows what was painted before it.
- An overlay may not open while widgets are built. `GlassUnfold` opens ui_core's popover at the tap; when the app opens it, the glass goes
  over a frame later, while its motion still waits to set off. A motion that waits for its first layout catches up on that frame
  (`SheetMotion`), so that it is where it would have been.
- Menus, popovers and sheets close their ui_core popover only once the glass has gone home; the keyboard goes back as the glass sets off,
  so the ring is there at once. A popover or sheet opened by a finger, or open from the start, holds the keyboard itself, so no ring shows
  before a key is pressed.
- Clear glass turns dark for everyone who asks for less transparency or more contrast. The ready-made parts switch their own words and
  icons to light then; content an app puts on clear glass (a popover's, a sheet's) has to do the same:
  `kind == GlassKind.clear && (GlassScope.reduceTransparencyOf(context) || GlassScope.highContrastOf(context))`.
- Semantics of a menu: `GlassRows` on opened glass are a menu (`SemanticsRole.menu`), each `GlassRow` a menu item; the button that opens
  it is a node of its own. Flutter checks that a menu is not empty and that a menu item lies in a menu.
- Every finger that a part takes can be taken away again (a pointer cancel): let go of every lens then (`LensPull`).

## Why the sheet is on RawPopover, not RawBottomSheetRoute

The route needs a `Navigator` and a push, and places and moves the panel itself. `GlassSheet` stays a widget with `open` and
`onOpenChanged` like the other parts, with its own measured motion, drag, a list's hand-over (`_SheetPhysics`, given to every list on it
through a `ScrollBehavior`) and several heights. From ui_core it takes Escape, the system's back, the keyboard kept inside and the page
hidden from a screen reader.

## Not public, on purpose

The curve between light and dark, a tint for `GlassUnfold`'s button and its opening rule stay inside the package until a part needs them.
`GlassChoice` (the lens engine of tabs and segments) is not exported: its laws are fitted to those two parts.

## Checking a part

- Tests read the frame as it was built for the screen (`test/scene.dart`): `see(t)`, `expectSteady` for one-frame flashes.
- Before changing a finished part, render it as it was and as it is under one test clock and compare every frame.
- Look at a picture of every state of a part (rest, hover, focus, press, off) in light, dark, regular, clear, Reduce Transparency, Increase
  Contrast, both, Reduce Motion, right to left and text at 200 %.

## Why a toast's button moves while the toast flows out of it

A toast grows out of the button that caused it, as a menu does out of its button, but the button stays: the user may
press it again. To flow, the two pieces must lie in one `GlassGroup`, and the toast floats over the page in the
toaster's layer. So while the glass is on its way, `GlassToastAnchor` hands its child, under its own key, to that
layer, as a `Hero` does; its state goes with it, so the press it is still finishing goes on. Its place keeps its
size meanwhile. The pieces part before the toast comes to rest (the melt eases away from .12 to .42 s), so the
toast's own glass can take over without a seam.
