## 5.2.1

- `PixelListTile.trailing` stands under the title, whole, where it leaves the title no room for its longest word: a long
  e-mail address on a phone, or a shorter value at a large text size. The value ran off the row, and the title was gone.
  A row with room for both looks as it did. Asks for ui_core ^3.12.0.

## 5.2.0

### Added

- `PixelPopoverWindow.side`: the side of its anchor the window stands on (an overlay's `info.side`). Above its anchor,
  it unrolls upward.

### Fixed

- `PixelPopover`, `PixelHoverCard` and the date pickers open above their anchor, at full size, where there is no room
  below. Near the bottom of the screen they shrank to the room left.
- `PixelReveal` shows the fraction of its child it is given. Where an art pixel is two logical pixels wide, menus, tips
  and lists unrolled to half of each step, then jumped open.
- `PixelDateRangePicker` writes a year both days share once, and leaves out the current year ("Sep 7 – Dec 18", "Mar 1 –
  Apr 2, 2027"), as Flutter's Material range picker does. In Arabic, two whole dates took two lines in a phone's field.
- A screen reader hears `PixelDatePicker` and `PixelDateRangePicker` once: the name, then the date in full. The shorter
  date drawn in the field was read as well.
- `PixelStepProgress` never breaks a name inside a word. Where equal shares of the row are too narrow, each step takes
  its name's width; where the row can't hold them all, the steps stand in a column.
- `PixelNavigationBar`, and the bar of a `PixelScaffold`, never breaks a name inside a word. Where equal shares are too
  narrow for the longest name, each destination takes its name's width.
- `PixelTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.1.0

- `PixelAppBar`'s title, and a side column's name level with it, stand 2 art pixels higher, so the capitals' middle is
  level with the back key's and the actions' glyphs; the arrow stood 2 art pixels over the title's capitals.
- PixelAppBar takes the room round its row from its style's `padding`, as other parts do, so its title and keys can
  stand on a page's own margins; by default it keeps 4 art pixels at the sides.
- PixelChatBubble writes a sent message's receipt as "15:41 · Read", as the other looks do; it was joined by commas
  ("15:41, Read"). A screen reader still hears the bubble's label.
- `PixelListTile`: a flat `PixelIconButton` at rest on a chosen row takes the row's words' ink, so its glyph reads on
  the fill (it kept its own ink: 1.3:1 by day, near-white on the light fill at night). Under a pointer or a press it
  shows its plate in its own ink as before.
- `PixelIcons.image` and `PixelIcons.document`: a picture (a frame round a sun over two hills) and a page of text, for a
  file that is a photo or a document where `PixelIcons.file` would say only "a file".
- `PixelTab.badge` (and `PixelTabSurface.badge`): a count or mark at the end of a tab's words, heard after its name, so
  it reads as that tab's rather than the whole bar's. The tab is no taller for it, so the bar keeps its height when the
  count goes.
- `PixelDescriptionList`: side by side, a term stands on its details' baseline; it sat 2 px above it, its caption type
  set from the row's top.
- `PixelChip`: 6 art pixels either side of its words (was 4 and 5) and 3 after its check or glyph (was 2), so its words
  keep clear of the frame and the check.
- `PixelFileUpload.dragging`: an app that takes drops sets it while a file is over the box, and it dithers, as under a
  pointer.
- `PixelFileUpload`: while a file is over it, its dotted line goes solid in the key's ink over the pointer's dither, so
  a file over the box shows plainly; the dither alone was as faint as a resting pointer's.
- `PixelListTile`: a chosen row (`selected`) is heard as selected, as it is drawn chosen. A screen reader heard it as
  any other row.
- `PixelListTile`: a control at the end of a row that presses (its menu key, a switch) keeps a node of its own, so a
  screen reader reaches it apart from the row and its press runs it, not the row. It was merged into the row's node.
- `PixelSwipeActions`: a row's swipe actions are offered on the row's own node, beside its name and its press, so a
  screen reader finds them on the row. They stood on a node of their own round it.
- `PixelNavigationRail`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the
  bar's title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding,
  out of line with the title.

## 5.0.0

Pixel joins the family's numbering: pixel_art_ui goes from 0.1.1 to 5.0.0, the major every look of the family takes, so
a Pixel app moves with the others from here on, and a change that breaks one waits for the family's next major.

### Moving from 0.1.x

Run `dart fix --apply` first: it renames `PixelSegmented` to `PixelSegmentedButton`. The old name stays, deprecated,
until the family's next major. Then:

- **Controls take a finger's reach, at Pixel's own size.** Pixel declares its tap targets round the app
  (`PixelTheme.tapTargets`): 32 by 32 for a finger, the height of its menu, navigation and menu bar rows, and 24 by 24
  for a pointer, unless the app puts its own `RawTapTargetScope` round it (`RawTapTargets.material` for Android's 48,
  `RawTapTargets.cupertino` for Apple's 44). A control drawn under that takes a tap over the whole of it, through
  ui_core's `RawTapTargetPadding`: the faces are drawn as before, and only the layout round them grows, where a control
  needs the room. On a phone a checkbox's, a radio's and a switch's box, a link, a field's key, a page key, a carousel's
  dots, a date and time segment and a wheel's column take 32, a file's remove key inside its row's own height; a control
  drawn at least that size keeps its size and spacing. A segment is at least as wide as the floor, and a radio or
  checkbox group spaces its rows by what their targets leave. A calendar's day is no narrower than the floor; above it,
  its square fits its column. A layout that counted on a control's old size (a row of fixed height, a stack placed by
  hand) may need the room now.

### Fixed

- A carousel's dots said "Slide 4 of 3" for the third slide: each says the slide it shows.
- Words keep 4.5:1 where they read less: by day the info and success tones are a step deeper (`#2779BC`, `#267F3D`),
  under their white words (an avatar's initials, a badge) and as words on the page; by night the muted ink is `#B4B8E2`,
  for muted words on a row under a pointer; and a key under a pointer lightens only as far as its words keep their
  contrast (a primary key's white words read 3.3:1 there).
- A time field's label is read once to a screen reader, where it was read twice.
- A carousel's keys and dots wrap in a width too narrow for them, where they overflowed at large text.
- A checkbox group's long labels wrap inside the group, where at large text they ran past its edge and out of a tap's
  reach.
- A calendar narrower than seven days' squares (a long weekday line, a large text size) draws each day to fit its
  column, where neighbouring days overlapped and a tap on a day's edge went to the next.
- A timeline entry's time goes under its title where the two do not fit on one line (a long time, large text, a phone),
  where it ran past the entry's edge.

## 0.1.1

- `PixelLocalizations`: Pixel's own words an app gives in its language: a carousel's play and pause keys and a data
  table's select-all box. With no words of the app's, the select-all box says ui_core's word in another language.
- `pixelLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load. Asks for ui_core ^3.7.0.

## 0.1.0

- First release: Pixel, controls drawn as pixel art on one grid snapped to the device's pixels, at every density.
- `PixelApp` on `WidgetsApp`, `PixelTheme` with Pixel's palette by day and by night, `PixelEffects` (full, quiet,
  plain) and a text ladder in pixel faces that follows the reader's text size in whole pixels.
- Pixel text, editable and not, set in device pixels: the caret, selection, an input method's composing range, copy
  and paste and right to left as Flutter's own; type too large for a glyph atlas is set smaller and shown in whole
  blocks. `PixelText(fit: true)` keeps a figure to one line by stepping down whole pixels, and gives one
  still too wide the lines it needs.
- Buttons, a text field, checkbox, radio, switch, chip, slider, select, tabs, card, list row, avatar, divider, dialog,
  toast, progress bar and spinner, on ui_core's behaviours; focus drawn as corner brackets; Reduce Motion lands every
  step at once.
- A value is never cut to another, at every text size: a gauge's and a dial's reading, a segmented control's choices,
  a stat's label, a heatmap's picked cell and a date and time field's value step down, share the width by need or take
  the lines they need. The choices of one control stand at one size, and a heatmap names its columns at one even step,
  inside its own box.
- Pixel Art 10 and 12 (from Fusion Pixel) for Latin, Greek, Cyrillic and Vietnamese, and Pixel Art Unifont 10 and 12
  (from GNU Unifont) for combining marks, Hebrew, Arabic and Thai, on the same grid; other scripts (Chinese, Japanese,
  Korean among them) fall back to the platform's fonts, or to an app's own faces through
  `PixelTextTheme.apply(fontFamilyFallback:)`. Pixelarticons' icons as 12 x 12 bitmaps.
- On the web, where the font for a script the package doesn't bundle (Chinese, Japanese, Korean) arrives after the first
  frame, every part that measures its words measures them again as it comes.
- Tabs too wide for their room scroll along their tray, the chosen one kept in view; tabs that share the tray's width
  (`PixelTabBar.expand`) share it by need before they scroll, so no name is cut short. A button group or a toolbar too
  wide for its room scrolls as well, with no scrollbar over its keys.
