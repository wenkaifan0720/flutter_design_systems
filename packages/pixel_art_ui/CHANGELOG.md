## 5.13.0

### Added

- `PixelContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `PixelDatePicker`, `PixelDateRangePicker` and `PixelCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `PixelTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `PixelMeter` after the name, such as "Storage, 70%". It read the name alone.

## 5.12.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- In a wide window a sheet unrolls as a `PixelDialog` does, from a bar to the whole box, and goes the same way. It faded
  in from a little below.
- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A row that is lifted out of a `PixelReorderableList` leaves the dots under it in the list. They went along below its
  frame.
- Menus, selects, pop-ups, calendars, tooltips and the dots behind a dialog open in even steps. Two steps came at once
  and the last one late.
- In the dark the thumb of a switch and of a slider keeps its light colours while it is held or under the mouse. It
  turned navy.
- A screen reader says the hint of an empty `PixelTextField` once. It said it twice.
- A `PixelTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A screen reader hears the error of a `PixelRadioGroup` once as it comes, and stays in the field meanwhile. It needs
  ui_core 3.28.0.
- The button at the end of a `PixelTextField` keeps its place and the keyboard focus as an error comes. The error's sign
  doesn't take its place any more.
- On a phone held sideways a `PixelNavigationRail` keeps clear of the notch. It lay over the icons.

## 5.11.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `pixel-art-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `PixelMentions` opens and closes with a movement, as that of a `PixelSelect` does. It was there and gone
  at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Enter goes through a `PixelTour` from step to step: the focus stays on Next. It was lost after the first step.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The README's table names only components the package has. It also listed a floating action button.
- With `dialogFrom: null`, a drag beside a sheet of `showPixelBottomSheet` or `showPixelActionSheet` in a wide window
  doesn't move the sheet any more. It needs ui_core 3.26.0.

## 5.10.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `PixelCombobox` and of a `PixelTagInput` opens and closes with a movement, as that of a `PixelSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.9.0

### Added

- A finger or a mouse can push the thumb of a `PixelSwitch` to the other side. Letting go past the middle turns it, and
  so does a quick push. A tap turns it as before.
- `PixelFrames` has `heldAt`, for something under a finger: it shows the step for that place.
- `PixelListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Pixel in other words and keep all others in the user's language. Extend
  `PixelLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same with
  `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs ui_core
  3.24.0.

### Changed

- All texts of Pixel Art are now in the 30 languages of ui_core, such as "Play" and "Pause". Some of them were in
  English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you give yourself
  still come first. It needs ui_core 3.24.0.
- Escape in a `PixelSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `PixelSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `PixelSlider` or `PixelRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `PixelNavigationBar` and a `PixelNavigationRail` once, at the selected destination, the arrow keys, Home
  and End move between the destinations, and a screen reader hears tabs with their position, as in a `PixelScaffold`. It
  needs ui_core 3.24.0.

### Fixed

- The text in a `PixelTagInput` starts where that in a `PixelTextField` does. It was 4 px further out.
- The options in the lists of `PixelSelect`, `PixelCombobox` and `PixelTagInput` start where the text in the field does.
  They were 2 px further in.
- A screen reader says whether a `PixelIconButton` with `isSelected` is on.
- In a `PixelToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before, it
  left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in a `PixelTagInput` over 32 x 32 px. It was 24 x 24. A screen reader finds the
  action that removes a tag together with the tag's name.
- When a dialog or a command palette closes, the bar at the end stands as long as every other step. It stood more than
  twice as long.
- No two series of a `PixelBarChart` or slices of a `PixelDonutChart` look the same. With colours of one ink, as in the
  Handheld preset of the example, they were all alike: each has its own pattern of dots now, also in the legend. Two
  lines of a chart with nearly the same colour take another shade.
- A `PixelTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `richMessage`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `PixelCombobox` or a `PixelTagInput` whether its list is open.
- A screen reader says whether a `PixelMenu` or a `PixelPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.8.0

### Added

- `PixelStatGroup`: put it round `PixelStat`s that are beside each other, and their numbers have the same size.
- The skill `pixel-art-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawOtpController`, `RawPopoverAlign`, `RawToastController` and
  `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.

### Fixed

- The steps of a `PixelBreadcrumb` have even spaces between them now, also beside a short one, and the arrows are
  vertically centred on the text. They were one art pixel too high.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- On a phone a `PixelTimeField` is as high as a `PixelTextField`. It was two pixels higher.
- In the list of a `PixelSelect` that a click opened, the first press of an arrow key seemed to do nothing. Now it moves
  on from the selected row.
- The lists of a `PixelCombobox` and a `PixelTagInput` mark their rows as that of a `PixelSelect` does: one row at a
  time. Before, the selected row and the row under the mouse were both highlighted.
- The list of a `PixelSelect` covered the brackets round a select that has the focus. Now there is a gap, also for a
  list that opens upwards.
- A `PixelIconButton` or a `PixelButton` in a `PixelTextField` leaves the field's lines free now, with 2 art pixels
  after it. An icon button touched them, a button with a text filled the field, and the space after both was larger.
- A screen reader now reads the `semanticLabel` or the title of a `PixelDialog` as it opens.
- `PixelIcons.sliders` showed a clock. Now it shows sliders.
- An `IntrinsicHeight` round a row of `PixelStat`s threw an error, and so did a `PixelText` with `fit` in one. Now both
  work.
- What a `PixelDisclosure` shows, in a `PixelAccordion` too, begins under its heading in every density. In a compact one
  it began 4 px further in.

## 5.7.2

### Fixed

- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- What stands at the end of a `PixelTextField` with several lines, a send button say, keeps to the last line. It stayed at
  the top while the field grew.
- `PixelDialPicker`: the pointer stands out from the knob's rim. Inside it, it lay on the figures of a value on two
  lines, such as "26.5 °C".
- A date's window at larger pixels (`pixelSize: 3`) is as wide as a phone allows. Its month was cut, its weekdays ran
  into each other and the chosen day was wider than its tile.
- In Chinese a calendar's weekdays are one sign each. With two they ran into each other.
- A `PixelSegmentedButton` with too little room for its names in Chinese stacks them. It broke them in the middle.

## 5.7.1

### Fixed

- Avatars of one size have as many letters, whoever they are. A small one had one letter for most and kept two for a
  narrow pair: M, S, N and IP in one list.
- With less motion a page that closes is gone within 100 ms. With an iPhone's Reduce Motion it stood there unchanged for
  all four of its frames, a third of a second.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- The parts of a `PixelMeter.parts` are told apart where the palette has fewer inks than the meter has parts: the second
  of an ink and those after it are drawn in a dither each, in the bar and in the legend. In one ink five parts looked
  the same. Where every part has an ink of its own nothing changes.

## 5.7.0

### Added

- A skill for coding agents, `pixel-art-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Pixel, and a checklist. `dart run skills@ get --skill pixel-art-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showPixelBottomSheet` and `showPixelActionSheet` sets the width; null keeps them at the foot of every window.

### Fixed

- On the web with a screen reader on, a `PixelSearchField` keeps what is typed. Each letter was lost as the clear button
  came. The same goes for a `PixelTextField` with a `semanticLabel` and a `trailing` that comes and goes.
- `PixelSlideToConfirm` fills its track to the far side of the knob, and all of it once the knob is at the end. The
  fill stopped half-way under the knob.
- The action of a toast stands on the line of its message. It stood one dot over it. Beside several lines it stands in
  their middle, as before.
- `package:pixel_art_ui/pixel_art_ui.dart` exports ui_core's `RawForm`, `RawTapTargetScope`, `RawTapTargets` and
  `RawTextField`, which the README and the docs tell a page to use. It had to import ui_core for them.

## 5.6.0

### Added

- `namedRanges` on `PixelCalendar.range` and `PixelDateRangePicker`: ranges to choose by their names, "Last 7 days" or
  "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked.
  They stand beside the calendar, and on a phone in a row over it.
- `PixelMenu.align` and `PixelPopover.align`: what a key at the end of a page opens may end where the key does. It ran
  past the page's edge.

### Changed

- Under a mouse a tab of a `PixelTabBar` shows its name in full ink, and nothing is laid under it. A
  `PixelSegmentedButton`, a `PixelNavigationBar` and a `PixelNavigationRail` stay as they are.

### Fixed

- On a phone `PixelCalendar` is as wide as the page. It left room at one side.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `PixelTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- A `PixelAvatarGroup` in an `IntrinsicWidth` or a column as wide as its content takes the width it draws. It asked for
  more, as if its avatars did not overlap.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A `PixelTour`'s card unrolls in three frames as it comes, and back as it goes, as a popover does. It was there, and
  gone, at once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- On the web a page scrolls with less work: the graphics card draws the dither of a part with stepped corners. The
  browser drew it anew for every place it scrolled to.
- On a sharp screen, as every phone has, the value of a `PixelListTile` stands beside its title while there is room. It
  went under it too soon.
- Tabs that share their row by need, as four do on a narrow phone, have the same room round each name. Two long names
  stood close together between short ones with room to spare.
- A `PixelTabBar` whose tabs scroll is still heard as one bar of tabs. It lost its role, and its name with it.
- `PixelTabBar.expand` may change while the bar shows, as a window is resized: its tabs keep their place. It failed an
  assertion.
- `PixelSlider.semanticFormatterCallback`: a slider says its value in your words, as `PixelRangeSlider` does. It could
  only say a percentage.

## 5.5.0

### Added

- `PixelSlideToConfirm` and `PixelHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `PixelMentions` round a text field: people after @, commands after /, each one piece of the text.
- `PixelThumbnail` and `showPixelImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull
  it away to close it. The pictures stay sharp; only what stands round them is drawn in pixels.
- `PixelBoard`: columns of cards that move with a mouse, a finger or the keyboard, a few whole pixels at a time.
- `PixelThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `PixelTextField`: how the text could go on, quieter than what is typed.
- `PixelDataTable.detailBuilder`: rows that open to show more under them.
- `PixelMeter.parts`: a meter of several parts, its blocks lit in each part's colour, picked by a pointer, a tap or the
  arrow keys.

### Fixed

- The chosen key of a `PixelSegmentedButton` keeps its look under a pointer.
- A `PixelDataTable` in large text or on a narrow screen gives a column of numbers what its heading needs and the words
  the rest, in place of equal columns that break a word. Where that is wider than its place it scrolls sideways.
- In dark mode a dangerous action's words are red; they were nearly white.
- An arrow taken from the theme's glyphs points the right way in a right-to-left layout: it was mirrored twice.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `PixelScaffold` ends at the top of a phone's keyboard, so a field at its foot stays in sight. An app that
  padded the page for the keyboard itself has the room twice until it takes that out.
- An iPhone's swipe from the screen's start edge goes back from a `PixelPageRoute`.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A page of a `PixelPageRoute` stands on the app's ground: the page under it no longer shows through while one comes or
  goes.
- A `showPixelActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen, with
  Cancel out of reach.
- A `PixelTooltip` with only a `richMessage` shows; it never came up.

## 5.4.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `PixelSwap` (a word or an icon changes where it
  stands and its width follows), `PixelAnimatedRows` (rows come, go and move over), `PixelCounter` (a number that moves
  on digit by digit), `PixelArrivingText` (text that arrives in pieces, without moving what is already there),
  `PixelFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back), `PixelWorkMark`
  (waiting, working, needs you, paused, done, failed), `PixelCodeBlock` (lines with numbers, additions, removals and
  copying) and `PixelSoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed again
  midway without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the theme.
- A timeline's entry takes a `mark`, a `PixelWorkMark` for one, in place of its dot. The line makes room for it, at
  any text size.
- The package includes Pixel Art Mono 10, the look's small letters at a fixed width, for `PixelCodeBlock`. On the web,
  Flutter has none of its own. Your app's own still wins, in the theme or on the block.
- `PixelTheme.textScaleOf`: the reader's text size, for what an app draws itself and wants to grow with the text.
- `PixelHeatmap` shows its scale's key under the cells: the steps, with the least and the greatest value at their
  ends. `showLegend: false` leaves it out.

### Fixed

- The names in a `PixelNavigationBar` keep clear of each other on a narrow phone in large text, where they ran
  together: the longest are cut with three dots, and a screen reader still says them whole.
- Avatars of one `size` are one size, whatever their letters: wide ones as in "MR" made theirs a little bigger than its
  neighbours. The count at the end of a `PixelAvatarGroup` and a picture grow with the reader's text size as they do.
- The faces of a `PixelAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size. The
  count at its end reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.3.0

### Added

- `PixelThemeData.pixelSize`: how large a pixel is, 2 by default. Lines, corners, bands, dither, icons, letters, gaps
  and heights all follow it, so the look stays on one grid: 1.5 is fine, 3 is chunky, 4 is for a title screen or a
  kiosk.
- `PixelRelief` and `PixelThemeData.relief`: the band under a key, the bevels, the light in a window and the drop under
  it, each on its own. `PixelEffects`' three strengths are reliefs too.
- `PixelRelief.asStyle` and `PixelStyleSlots.relief` set a relief for one kind of part or for one part.
- `PixelThemeData.density`: more or less room round the words in a control, in whole pixels.
- The example's presets (`example/lib/presets/pixel_presets.dart`), as code to copy: Quiet, Plain, Chunky and Handheld.
- In a scatter and a line chart each series has a mark of its own (a square, a hollow square, a plus, a cross, a
  diamond), and in an area chart a dither of its own; the legend shows it. Series read apart in a palette of a few
  colours too.
- `PixelFocusMark.color`: the colour of the focus brackets where they lie on a part's own fill. They are drawn longer
  there and without a shadow.

### Deprecated

- `PixelThemeData.day` and `.night`, and `PixelColors.day` and `.night`, are `.light` and `.dark`, as in the other
  looks. The old names still work, and `dart fix --apply` renames them.

### Fixed

- An extended `PixelNavigationRail` always leaves a phone at least 56 of the page beside it, to press on. In larger
  text it ran off the screen.
- The on-screen keyboard no longer covers part of a dialog, a side sheet or the command palette. Where the window is too
  short, as on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or
  a side sheet scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- `PixelCalendar` shows every weekday where its columns are a pixel short of the names.
- `PixelNavigationBar` never breaks a name inside a word: where the places are too narrow for that, its glyphs stand
  alone, and a screen reader still hears the names.
- `PixelColors.from`: a status colour the app gives has words that read on it. A dark `warning` kept its dark words, and
  a pale `danger` its white ones.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- Words marked in a field, and the chosen part of a time field, read in dark mode: they were pale on amber. A
  `PixelColors.selection` of your own is used as you give it.
- An app's own font keeps its name under `PixelTextTheme.plain(…, package: …)`: a `Text` or a part's `textStyle` that
  named another family (`fontFamily: 'Inter'`) was looked for in the plain typeface's package, where it isn't, and was
  drawn in another font. The plain styles now name their registered family and carry no `package`.
- `PixelSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. The app stopped responding.
- `PixelDivider` shows in a `Column` that lines its children up at the start. It drew nothing.
- Keyboard focus shows on a chosen list row and a chosen segment: its corner brackets take the colour of the words
  there. The theme's focus colour was lost on the fill.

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
