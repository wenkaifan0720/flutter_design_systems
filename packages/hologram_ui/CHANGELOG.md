## 5.1.3

- `HologramListRow.trailing` stands under the words, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter value at a large text size. The value ran off the row, and the title was
  gone. A row with room for both looks as it did. Asks for ui_core ^3.12.0.
- The name at the head of an extended `HologramNavigationRail` is whole in larger text: its band grows with it. The feet
  of its letters were cut off.

## 5.1.2

- `HologramFloatingButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.1.1

- A screen reader hears `HologramDatePicker` and `HologramDateRangePicker` once: the name, then the date in full. The
  shorter date drawn in the field was read as well.
- `HologramAvatarGroup` keeps every face's initials whole. `overlap` is now the most the faces overlap: they overlap
  less where the next one's initials would be covered.

## 5.1.0

- `HologramChatBubble` sets its sender's name on the bubble's edge, as the time under the run, rather than 14 in.
- HologramChatBubble writes a sent message's receipt as "15:41 · Read", as the other looks do; it was joined by commas
  ("15:41, Read"). A screen reader still hears the bubble's label.
- HologramPageDots keep one even gap round every dot: where the dots take a tap, the current page's longer dot had less
  room either side than the others, and the row stood off its centre.
- `HologramFileUpload.dragging`: an app that takes drops sets it while a file is over the frame, and its plane and
  dashes light as under a pointer.
- `HologramListRow`: a checkbox, radio or switch in the trailing slot stands its box on the row's end edge, where a
  switch's track ends, its tap target growing toward the words; it stood 6 px short of that edge in its target's middle.
- `HologramNavigationRail`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the
  bar's title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding,
  out of line with the title.
- `HologramChatBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.0.0

Hologram joins the family's numbering: hologram_ui goes from 0.2.0 to 5.0.0, the major every look of the family takes,
so a Hologram app moves with the others from here on, and a change that breaks one waits for the family's next major.

### Moving from 0.2.x

Run `dart fix --apply` first: it renames `HologramSegmented` to `HologramSegmentedButton` and `loadHologramFonts` to
`hologramLoadFonts`, the family's word order. The old names stay, deprecated, until the family's next major. Then:

- **Controls take a finger's reach, at Hologram's own size.** `HologramThemeData.tapTargets` is 32 by 32 for a finger by
  default (`HologramThemeData.defaultTapTargets`, the height of Hologram's menu bar), where it was ui_core's 40, and 24
  by 24 for a pointer; `HologramTheme` declares it round the app unless the app puts its own `RawTapTargetScope` round
  it (`RawTapTargets.material` for Android's 48, `RawTapTargets.cupertino` for Apple's 44). A control drawn under that
  takes a tap over the whole of it, through ui_core's `RawTapTargetPadding`: the faces are drawn as before, and only the
  layout round them grows, where a control needs the room. A checkbox's box, a chip and its cross, a field's key, a
  link, a switch and a page dot take 32 on a phone, where they took 40; a control drawn at least that size keeps its
  size and spacing. A toolbar's and a segmented control's parts take a tap over the frame's room above and below them. A
  layout that counted on a control's old size (a row of fixed height, a stack placed by hand) may need the room now.
- **Info keeps apart from the statuses.** Info is the hologram's own hue unless that hue lies near success, warning or
  danger: then info is blue, so a note never reads as a warning or a fault (at a hue of 75, info and warning were all
  but one colour). An app on the default hue sees no change.

### Fixed

- A time field's label is read once to a screen reader, where it was read twice.
- A multi-select's label is read once: its key is named as its field, and what is chosen is its value, where the label
  was read twice.
- A timeline entry's time goes under its title where the two do not fit on one line (a long time, large text, a phone),
  where it ran past the entry's edge.
- `hologramLoadFonts` loads the Lucide icon font Hologram's parts draw their glyphs from, as well as Sora, so a widget
  test, or an app that loads its fonts on demand, draws each glyph where it drew an empty box.

## 0.2.0

- A dialog's or a command palette's route materialises the piece of light it opens:
  `HologramMaterialize.maybeOf(context)` gives how far it has built, null outside one. An app's own route wraps what it
  shows in a `HologramMaterialize` of its animation, and a dialog inside builds with it.
- Building with the route is a choice, `HologramMerge`: `separate` stands the part whole from its first frame. Choose it
  with a `HologramMergeScope` over a subtree or one part, or by kind in `HologramThemeData.merges` (`HologramMerges`:
  `HologramDialog`, `HologramCommandPalette`). The nearest choice wins. Every default is as in 0.1.2, and nothing draws
  differently.

## 0.1.2

- `HologramLocalizations`: Hologram's own words an app gives in its language, for now a carousel's play and pause keys,
  which a carousel left at its default names reads.
- `loadHologramFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load. Asks for ui_core ^3.7.0.
- The weeks of two months side by side stand level when one of them has no key to turn by (the first and last months).

## 0.1.1

- A part's emitter is its own bottom edge. Nothing is drawn under a card, a field or a key but a few pixels of light
  pooled there, so cards stacked on cards show no line between them, and keyboard focus burns the bottom edge into a
  bar across its straight width (it was a shorter bar a few pixels under the part).
- By day a part's light stays in its shape but for its lit rim: an error's red haze no longer lies over the field's
  label, nor shows square corners where a scroll view clips it.
- Before the shader has loaded (and in widget tests) the plain stand-in paint draws the focus bar too.

## 0.1.0

- First release: Hologram, controls drawn as projected light from one fragment shader (Impeller, Skwasm and CanvasKit),
  compiled before the first frame.
- `HologramApp` on `WidgetsApp`, `HologramTheme` with one palette by night and by day (or a hue and chroma of your own,
  and by day a vivid or a Classic deep-ink drawing of dense light: `HologramDayStyle`), `HologramEffects` (full
  projection, calm, plain) with five dials, and Sora for every word.
- Buttons, icon button, text field, checkbox, radio group, switch, slider, select, menu, tabs, chip, card, list row,
  dialog, toast and progress bar on ui_core's behaviours. States draw in the light: hover lifts the edge, a press
  pulses, focus lights a beam under the control, an error turns the light red.
- Dialogs, menus and toasts build up from their emitter line and lean with the pointer (depth). Reduce Motion stops
  every motion; at rest nothing draws a frame.
