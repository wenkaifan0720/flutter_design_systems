## 5.16.0

### Added

- `CarbonPhoneField` takes a phone number of any country, written as people there write it. The country is a button at the start of the field,
  which opens all countries with a search field, and on a phone in a sheet. `countries` are those to choose from, if not all, and
  `topCountries` come first.
- `CarbonMoneyField` takes an amount with the sign of its currency, where the language has it. With several `currencies` the sign is a button
  that opens them.
- `CarbonPhoneFormField` and `CarbonMoneyFormField` are both in a Flutter `Form`. All four need ui_core 3.30.0.

### Fixed

- A data grid without rows opens no menu to copy nothing.
- A data grid whose server finds nothing says "No results". It said "No data".

## 5.15.0

### Added

- `CarbonTableOfContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a phone a button above
  the page opens the list.
- `CarbonDatePicker`, `CarbonDateRangePicker` and `CarbonCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `CarbonTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.
- **`CarbonDataGrid` is a table of thousands of rows**, with cells that people select, copy and change, check boxes, groups with
  totals, trees, pinned columns and rows that a server loads. `size` and `zebra` are as in Carbon's data table.
- `CarbonFilterEditor` lets people put conditions together, such as "Due date: before Friday" or "Hours: more than 2", to
  see only the rows they ask for. Each condition is a block that opens in a popover, or in a sheet on a phone.
  `CarbonFilterEditor.panel` shows them open below each other, with groups of which all or any count. Your app gets a
  `RawFilterGroup`, tests its rows with it or reads it for a query. It needs ui_core 3.29.0.
- `CarbonTagInput` finds its options with `search`, such as on a server, and waits for a pause in the typing with
  `debounceDuration`. `semanticLabel` names it for a screen reader where it has no label.
- `CarbonDevice` says which device the components are made for. With `desktop` fields are 40 high and text is 14. With
  `mobile`, for a phone and a tablet, fields are 48 high and text is 16. Set `device` on `CarbonApp`, on a
  `CarbonHost` or in `CarbonThemeData`. Without it the device and the width of the window decide, as before. With `mobile` a mouse gets the room
  of a finger too, for a till or a screen on a wall. A `density` still sets the sizes whatever the device is.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `CarbonSparkline` and `CarbonMeter` after the name, such as "Storage, 70%". It read the
  name alone.
- A radio button of a `CarbonRadioGroup` can be pressed in the space around it too: at least 24 high, where it was 21.
- A screen reader hears the label of `CarbonDateTimePicker` once. It heard it twice.

## 5.14.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A row that is lifted out of a `CarbonReorderableList` leaves the line above it in the list. It took the line along.
- A screen reader reads a toggle button, such as Bold in a toolbar, as a button that is on or off. It read it as a
  switch.
- The page of `CarbonPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- The first arrow key in the list of a `CarbonCombobox` or a `CarbonTagInput` is heard by a screen reader. After a text
  was typed it goes to the next row at once, and Enter takes the marked row.
- A `CarbonTextField` with something at its end stays the same field for a screen reader as a warning comes.
- **A `CarbonNavigationRail` scrolls in a low window, such as that of a phone held sideways.** The last destinations
  ran out of it, where nobody could reach them.
- On a phone held sideways it and a `CarbonSideNavigation` keep clear of the notch. It lay over the icons.
- A screen reader finds the words of an `error` widget once, with its field. It read them a second time under it.

## 5.13.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotion`, `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the
  `motion` of the theme.
- The skill `carbon-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `CarbonMentions` opens and closes with a movement, as that of a `CarbonSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `CarbonPullToRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The README's table names only components the package has. It also listed a floating action button.
- With `dialogFrom: null`, a drag beside a sheet of `showCarbonBottomSheet` or `showCarbonActionSheet` in a wide window
  doesn't move the sheet any more. It needs ui_core 3.26.0.

## 5.12.0

### Added

- The skill `carbon-ui-screens` has a page on forms: how to say what is wrong, what shows while it is sent and when that
  fails, and a whole form to start from.

### Changed

- `CarbonMotion.page` also sets the duration and the curve of a `CarbonPageRoute` and a `CarbonPage`; with
  `CarbonMotion.off` a new page is there at once. A page took 300 ms to open and 260 ms to close whatever the theme
  said. It now takes 240 ms, Carbon's `duration-moderate-02`, unless the theme says otherwise.
- With Reduce Motion a `CarbonPage` fades within 100 ms, as a `CarbonPageRoute` does.
- A letter in an open `CarbonMenu` goes to the next item that begins with it, as in a `CarbonContextMenu` and a
  `CarbonMenuBar`.

### Fixed

- The focus border in a `CarbonCalendar` goes round the whole day, and in a `CarbonMenuBar` round the whole menu. It was
  drawn on the figures and the letters.
- The menu of a `CarbonSplitButton` marks the row that has the focus with Carbon's focus border, as a `CarbonMenu` does.
- The list of a `CarbonCombobox` and of a `CarbonTagInput` opens and closes with a movement, as that of a `CarbonSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.11.0

### Added

- A finger or a mouse can push the knob of a `CarbonSwitch` to the other side, also in a `CarbonSwitchListTile`. Letting
  go past the middle turns it, and so does a quick push. A tap turns it as before.
- `CarbonSwitchIndicator` has `onChanged`, so that a finger or a mouse can push the switch in a row of your own.
- `CarbonListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- Escape in a `CarbonSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `CarbonSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `CarbonSlider` or `CarbonRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `CarbonNavigationBar`, a `CarbonNavigationRail` and a `CarbonSideNavigation` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `CarbonScaffold`. It needs ui_core 3.24.0.

### Deprecated

- `CarbonMetrics.tagHeight`, `labelInset` and `chipHeight`, and `CarbonMotion.release`, `releaseSpring`, `focusSpring`,
  `panelExit` and `sheetExit`. No component uses them. They go in 6.0.
- `carbonChoiceOverlay`. It is always null. It goes in 6.0.

### Fixed

- The text in a `CarbonInputGroup` starts and ends 16 px from the edge, like the text in a `CarbonTextField`. It was
  14.
- In a `CarbonToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab goes
  on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger or a mouse hits the cross of a tag in a `CarbonTagInput` over 32 x 32 px, the size of a small icon button. It
  was 30 x 30.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `CarbonTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `content`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a skeleton rest while they are out of sight, which saves battery: scrolled away, in a tab that doesn't
  show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `CarbonCombobox` or a `CarbonTagInput` whether its list is open.
- A screen reader says whether a `CarbonMenu` or a `CarbonPopover` is open, on the button that opens it.
- A screen reader says whether the calendar of a `CarbonDateTimePicker` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.10.0

### Added

- `RawStatGroup`: put it round `CarbonStat`s that are beside each other, and their numbers have the same size.
- The skill `carbon-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawDataTableController`, `RawOtpController`, `RawPopoverAlign`,
  `RawPopoverSide` and `RawToastController` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- The first visit to an app in a browser has shorter pauses.

### Fixed

- A press on the chevron of a `CarbonCombobox` opens its list. It did nothing.
- A `CarbonIconButton` in a `CarbonTextField`, or the cross of a `CarbonSearchField`, made a field of 40 one of 48. Now
  it has the field's height. A `CarbonDateTimePicker` and a `CarbonTagInput` are 40 high too.
- The gap round a picked point in a line or area chart, and between the slices of a pie chart, had the page's colour,
  also on a card. Now it shows what is behind the chart.
- At a large text size a `CarbonDateRangePicker` shows its whole range, on a second line where it needs one. The last
  date was cut off.

## 5.9.1

### Fixed

- The caret of a `CarbonPopover` and of a tooltip points at the middle of its button wherever the panel stands. It kept
  to the panel's own middle.
- An open list is as Carbon's own. It hangs from its field; a `CarbonSelect`'s stood 4 px off. The value has the focus
  outline as the list opens, the pointer's row is filled, and the outline goes with the arrow keys. A `CarbonCombobox`
  or a `CarbonTagInput` without a value marks no row until a key does, and Enter takes nothing before that.
- A command palette and `CarbonMentions` mark one row, the pointer's or the keys'. They were two.
- A date field and a select keep the focus outline while what they opened has the keys.
- The focus border of a `CarbonIconButton` with a dark fill has a line in the background's colour within it, as a filled
  `CarbonButton`'s has, so it is seen: on `CarbonFollowEnd`'s button, for one. It was blue on dark grey.
- The words in a field stand in its middle with what is beside them, at 200 % text too. With several lines the button at
  the end stays on the first one, as in Carbon's own chat field, and stands in the middle of that line.
- The focus border and an error's have the corners of what they lie on, also where a style gives a part its own `shape`,
  and so has the place that opens for a card in a `CarbonBoard`. They were square in a round field, and round a square
  switch the ring was a pill. `CarbonFocusBorder` and `CarbonChoiceFocus` take the corners of a `CarbonFrame` they
  hold, or of the `decoration` you give.
- In a low window the calendar of a date field, and of a `CarbonDateTimePicker`, stays whole, over its field where it
  has to. It shrank and scrolled, and the keys at its foot were cut off.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- The arrow of a `CarbonSelect` and a `CarbonCombobox` points up while its list is open, as IBM's do. It stayed down.

## 5.9.0

### Added

- `CarbonMenuItem.checked`: the choice in force has a checkmark at the start of its row, in `CarbonMenu`,
  `CarbonContextMenu` and `CarbonMenuBar`. As in Carbon's own menu, every row of a menu with choices keeps a column for it,
  so the rows' texts keep one edge; a menu without choices is as it was. A screen reader says which is chosen.
  `CarbonMenuRow.checked` draws the same in a menu of your own.

### Fixed

- In a round theme the box of a `CarbonCheckbox` keeps a square's corners, 5 at the most. It became a circle and read as
  a radio button. Its own style still says otherwise.
- On a phone the one key in a `CarbonScreen`'s footer is as wide as the page, as the keys in a sheet's footer are. It was as
  wide as its words. Two keys in a `Wrap` stand at the end as before.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 5.8.0

### Added

- A skill for coding agents, `carbon-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen IBM Carbon, and a checklist. `dart run skills@ get --skill carbon-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, with no grip. The bottom sheet did
  so from 1024, as a dialog of its own; the action sheet stood at the foot. What is typed in one stays when the
  window's width changes. On a phone they rise from the foot as before. `dialogFrom` on `showCarbonBottomSheet` and
  `showCarbonActionSheet` sets the width; null keeps them at the foot of every window.

### Deprecated

- `dialogOnDesk` on `showCarbonBottomSheet`: use `dialogFrom: null`.

### Fixed

- `CarbonApp` and `CarbonHost` paint Carbon's background under every page, also where the device asks for less motion.
  There an app's page without a `CarbonScreen` had none, and on the web the light words of dark mode stood on white.
- New `colors` in `CarbonThemeData.copyWith` change the text's colours alone, on a phone too. The typefaces, sizes and
  weights you had set in the `textTheme` went back to Carbon's own.
- A `CarbonNumberField` takes a tap over its whole height. A tap over or under the number did nothing.
- `package:carbon_ui/carbon_ui.dart` exports ui_core's `RawCarouselController`, `RawForm`, `RawGlyph`, `RawGlyphs`,
  `RawNamedPalette`, `RawRangeValues`, `RawStyle`, `RawTapTargetScope`, `RawTapTargets`, `RawTextField`, `RawTypeface`
  and `RawWidgetsLocalizations`, which the README and the docs tell a page to use. It had to import ui_core for them.
- `CarbonDataTable` scrolls sideways only when its words need the room. Two short columns were wider than a phone, and
  the last one was cut.
- An iPhone's Reduce Motion reaches the page change, the spinner and the skeleton. They moved on; only Android's setting
  and the web's reached them.

## 5.7.0

### Added

- `namedRanges` on `CarbonCalendar.range` and `CarbonDateRangePicker`: ranges to choose by their names, "Last 7 days"
  or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `CarbonChip.focusNode`.

### Fixed

- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- On a phone `CarbonCalendar` is as wide as the page. It left room at one side.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears the name of any control once where its `CarbonTooltip` says the same, not only an icon button's.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `CarbonTagInput` shows its whole hint. It was cut after a few letters.
- A `CarbonTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast stands in the middle over the foot of the page. In a window narrower than 1584 it stood 32 to the side.
- `CarbonPopover.align`: a panel ends where its button does. At the end of a page it ran past the page.
- A count on a place's icon can be heard: `CarbonDestination.semanticLabel`. A screen reader heard the place's name alone.
- A long `CarbonTextField` hint ends in an ellipsis inside its box. In a field that grows with its text it ran on below.
- The key at the end of a `CarbonTextField` that grows stands in the middle of its line in large text. It stood at the
  top.
- The current place of a `CarbonNavigationRail` lies on Carbon's selected ground with a 3 px rule at its start, as in
  its side navigation. It had a tab's rule along its top.
- A `CarbonSwitchListTile`'s switch ends where what stands at the end of a `CarbonListTile` does. It stood 4 further
  out.
- The hint and the first tag of a `CarbonTagInput` begin where the words of a `CarbonTextField` do. They began 8 before.
- `CarbonTabBar`: a tab keeps its width as it is chosen. Its stronger name pushed the others by a few points.
- `CarbonIcons` has Carbon's `pin` and `printer`.

## 5.6.0

### Added

- `CarbonSlideToConfirm` and `CarbonHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `CarbonMentions` round a text field: people after @, commands after /, each one piece of the text.
- `CarbonThumbnail` and `showCarbonImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `CarbonBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `CarbonThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `CarbonTextField`: how the text could go on, quieter than what is typed.
- `CarbonDataTable.detailBuilder`: rows that open to show more under them.
- `CarbonMeter.parts`: a meter of several parts, each in a colour of its own, picked by a pointer, a tap or the arrow
  keys.

### Changed

- `CarbonDataTable` scrolls sideways later where its columns have different `flex`: only once a column of words has less
  than 160 or a column of numbers less than 88. In large text a number gets smaller before it goes on two lines.
- The documentation calls this design system IBM Carbon now. The package and its classes keep their names.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- The number field beside a `CarbonSlider` takes the reader's digits.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- The keys along a dialog's or a sheet's foot stand one under the other, the confirming one on top, where a share of its
  width would break a word: three keys on a phone, or large text.
- A `CarbonPage` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in a
  preview. It asked the device alone.

## 5.5.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `CarbonSwap` (a word or an icon changes where
  it stands and its width follows), `CarbonAnimatedRows` (rows come, go and move over), `CarbonCounter` (a number rolls
  digit by digit), `CarbonArrivingText` (text that arrives in pieces, without moving what is already there),
  `CarbonFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `CarbonWorkMark` (waiting, working, needs you, paused, done, failed), `CarbonCodeBlock` (lines with numbers,
  additions, removals and copying) and `CarbonSoundBars` (a recording drawn as bars, to move through or as it is made).
  Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's language
  and a slot in the theme.
- `CarbonTimelineEntry.mark` puts a mark of your own on the line, such as a `CarbonWorkMark`.
- `CarbonSegment.badge` puts a small count after the text of a segment or a tab, such as a `CarbonBadge`. Say what it
  counts in `semanticLabel`.

### Fixed

- The tiles of a `CarbonAvatarGroup` stand side by side, two pixels apart; they covered the end of a neighbour's
  initials. The count at its end reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.4.2

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. A field in a popover keeps its text and its focus
  when the popover changes sides for the keyboard. Asks for ui_core ^3.14.0.
- A button may be wider the larger the reader's text is, 320 at 100 % and 640 at 200 %, as Carbon's own, whose widths are
  in rem, and its words go on to the next line where the row has no more room. They were cut at 320 even with room
  beside them. `CarbonSplitButton`, `CarbonTag`, `CarbonChip`, the menus, the steps' names, a definition's note and
  `CarbonFileUpload`'s rows grow the same way.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `CarbonSkeleton` and `CarbonSparkline` without a `width` fill the width they are given (160 in a `Row`, which gives
  them none). They drew nothing in a `Column` that lines its children up at the start, and in a `Row`.

## 5.4.1

- `CarbonListTile.value` stands under the title, whole, where it leaves the title no room for its longest word: a long
  e-mail address on a phone. The title broke inside its word beside it. A row with room for both looks as it did. Asks
  for ui_core ^3.12.0.

## 5.4.0

### Added

- `CarbonStepProgress.vertical` stands the steps in a column, as Carbon's vertical progress indicator does, with each
  name whole beside its icon. Use it on a page too narrow for the names side by side.

### Fixed

- `CarbonMeter` puts its figure under its label where the two don't fit side by side. A long figure (German at 1.5 times
  the text size) overflowed the line.
- `CarbonTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `CarbonCombobox` stands its chevron's middle 24 from the field's end, a 16 glyph 16 in, on a date field's calendar's
  line; it stood at 19.
- `CarbonScreen(scroll: false)` runs its body down to the page's foot: a list that scrolls itself no longer stops 24
  short of it, cutting its last row off above a blank band.
- `CarbonCombobox`'s value starts 16 in, as a text field's does (Carbon's `.cds--list-box__field`): it stood 2 px left
  of the other values in a form.
- `CarbonBadge` is Red 60 in every theme, the danger button's fill: Carbon's badge indicator takes `support-error`, Red
  50 in Gray 90 and Gray 100, where the white figure read 3.4:1. A count is text and now reads 5.0:1. The README notes
  the departure.
- `CarbonFileUpload.dragging`: an app that takes drops sets it while a file is over the box, and it draws Carbon's 2 px
  focus border inside its edge, as Carbon's drop container does on a drag.
- A high-contrast toast's action takes the toast's ink (`text-inverse`, filled with it under a pointer, the inverse
  focus) in both themes; the page's tertiary ink all but vanished on the inverse plane. Low-contrast toasts are
  unchanged.

## 5.2.2

- A `CarbonPopover` with a caret taller than the room beside its key (long words, large text) fits the room and
  scrolls what it holds. Its card stood beside the caret at full height and overflowed (Arabic at twice the text).

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0.
- A tag's close key, left at Dismiss, says ui_core's word for it in another language, with the tag's words after it
  (Schließen, Design in German).
- `carbonLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- `CarbonAccordion` takes `expanded`, `initiallyExpanded`, `onExpansionChanged`, `multiple` and `collapsible`: a
  `CarbonDisclosure` given a `value` is one of its sections. Down and Up move between the headings, round the ends,
  Home and End to the first and the last. A disclosure without a value keeps its own state, as before.
- New `CarbonTour` and `CarbonTourStep` on ui_core's `RawTour`: a step at a time, each part cut out of Carbon's
  `overlay` in a square spotlight and the popover's plane beside it (flipping when its side lacks room, mirrored right
  to left), holding the step's place in `label-01`, its title and words, and Skip, Back and Next or Done as small
  ghost, secondary and primary buttons. Next takes the first focus, Tab stays in the plane, Escape skips and the focus
  returns; each step is announced with its place.
- New `CarbonRulerPicker`, `CarbonDialPicker` and `CarbonDateTimePicker` on ui_core 3.5.0's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`; Carbon has none of them, so each is drawn from its
  slider and its fields. The ruler slides hairline ticks in a field under a 2 px mark in the slider's ink, the value
  in `heading-04` figures over it; a fling settles on a step. The dial bends the slider round an arc: a 4 px track, the
  stretch to the value, the slider's thumb (14, 20 under a pointer or the keyboard's focus). Both are sliders to a
  screen reader and step with the arrows, Page Up and Page Down, Home and End; inside a field in error they take
  `support-error`. The date-time picker types a day and a time in one field (the time moves under the day where both do
  not fit) and opens the calendar and Carbon's time input on one plane with Cancel and OK: OK, or Enter in the time,
  commits both at once; Escape drops them.
- New `value` and `headingLevel` on `CarbonDisclosure`.
- New `CarbonCheckboxOptions<T>`: a box per option under one legend, with Carbon's indeterminate parent box over them
  (`selectAllLabel`), the options 24 in under it. `CarbonCheckboxGroup` still holds boxes you build; its legend names
  the group, its error is the hint, and in error the group and its boxes are invalid.
- New `CarbonToolbar`: controls side by side on `layer-01` with no gaps (or down a column), one Tab stop, the arrows
  moving within (mirrored right to left), Home and End to the ends.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- `CarbonStat` builds on ui_core 3.5.0's `RawStat`; its API stays and gains `change`, `trend`,
  `increaseIsPositive`, `comparison`, `history` (a sparkline), `historySummary`, `onPressed` (a clickable tile) and
  `semanticLabel`/`semanticValue`. The change is Carbon's `arrow--up`/`arrow--down` in `support-success` or
  `support-error` (whichever way a rise counts) beside the signed change; a figure too long for its card shrinks with
  its baseline, so cards in a baseline row line up on their figures. Screen readers: a stat whose `label` and `value`
  are `Text`s is now one node, its label the name and its value the figure, change and comparison as one sentence
  ("Revenue", "$12,400, up 12%, vs last month"), where it read its texts merged before; a stat whose label or value is
  another widget, without `semanticLabel`/`semanticValue`, reads as before. The figure is no longer cap-centred in
  its line (by 1 px or so) so that its drawn baseline is the one the row lines up on.
- New `CarbonMessageBubble`: a message as Carbon's AI chat sets one, square, theirs on `layer-01` edged in
  `border-subtle-01`, yours on `layer-accent-01`, close together within a run; the sender in `label-01` over a run, the
  time and status (Carbon's glyph and words) under it; a message that failed is edged in `support-error`, says "Not
  sent" in `text-error` and offers a ghost Try again. One sentence to a screen reader. On ui_core's `RawChatMessage`.
- New `CarbonGauge`: Carbon Charts' semi gauge. A flat arc on `layer-accent-01`, square at its ends, filled to the
  reading in the first categorical colour, the reading in `heading-05` tabular figures inside; with an HTML meter's
  `low`/`high`/`optimum` the fill takes `support-success`, `support-warning` or `support-error`. One node to a
  screen reader. On ui_core's `RawGauge`.
- New `CarbonHeatmap`: Carbon Charts' heatmap. Square cells a hairline apart in steps of the first categorical colour
  (toward the second under zero), an empty cell on `layer-accent-01`, a five-step legend; the picked cell takes a
  2-pixel `text-primary` outline and Carbon's tooltip reads it. One tab stop, the arrows between cells, Carbon's focus
  line round the chart while the keys are on it. On ui_core's `RawHeatmap`.
- New `CarbonScatter`: Carbon Charts' scatter. Filled dots in the categorical palette on the `border-subtle-01`
  grid with `border-strong-01` axes; the picked dot grows on a dashed ruler, the other series fade to 30%, and
  Carbon's tooltip reads it. Nearest-point picking, Up and Down between series. On ui_core's `RawChart`.
- Bars stand at most 16 wide, as Carbon Charts draws them.
- Tab shows Carbon's 2 px focus line round the band, the marker or the slice the keys are on (the first before an
  arrow), with its reading. Before, the chart's focus did not show.
- New `showTableToggle` and `labelHeader` on `CarbonLineChart`, `CarbonAreaChart`, `CarbonBarChart` and
  `CarbonPieChart`: a "Show data table" `CarbonDisclosure` under the chart opens its values as a table drawn in the
  look's table style, with `labelHeader` over the first column. A screen reader's "Show data table" action opens the
  same table whether or not the toggle is on.
- The room beside a chart's scale grows with its values ("2 h 40 min", large text), which ran past the chart's edge,
  and a long series name takes a second line in the key.
- `CarbonHeatmap` names every second or third row where the reader's text is too large for them all, never one name
  over the next.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `CarbonRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `CarbonGauge` and a `CarbonDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- A chosen `CarbonListTile`, menu or list-box option, or `CarbonDataTable` row takes Carbon's `layer-selected-hover`
  (`background-selected-hover` in a table) under a pointer, the keys or a press. A list row and an option
  took the plain hover wash, so the chosen one looked like any other, and a chosen table row did not answer the pointer.
- A `CarbonToolbar` longer than its room scrolls along it, with no scrollbar, instead of overflowing; the control a key
  lands on comes into view. One with an `Expanded` or a `Spacer` keeps to its room, as before.
- A `CarbonTabBar` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower; it
  opened on the first tabs, the chosen one out of sight.
- A tab's name in a `CarbonTabBar` is whole wherever the row has room for it: at large text a chosen name in bold
  ended in an ellipsis beside free room.
- Buttons, split buttons, button groups, segmented controls, text, search and number fields, input groups and the
  boxes of the other fields grow with the reader's text. They kept close to their own height while the text doubled,
  so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it from another. Each takes
  the room its line gains, so the controls of a row stay one height, and at the normal text size each is as tall as it
  was.
- A `CarbonTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- The mark of a `CarbonRulerPicker` ends a little above its numbers at every text size; it all but touched the number
  it picked.
- Where the labels along the foot of a `CarbonScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- Every part that takes input shows a field's error: a part in a `CarbonField` in error draws Carbon's invalid state
  (the support-error outline and warning icon, a radio's ring, the checkbox's frame, the file box's dashed rule), as
  with its own `errorText`. The radio group's radios, the time field and the file box say they are invalid.
- A part that is off drops its error, as Carbon does. The number field, combobox and tag input carry the WarningFilled
  mark, and a radio group in error turns its circles red with the mark before its message.
- Held under a finger, page keys and the disclosure header take Carbon's active layer, a tag's delete key its wash, and
  the select and date fields Carbon's 2 px focus outline. They drew nothing while held.
- The carousel frame and the split view's handle draw focus in the theme's focus token, 2 px (white at night).
- A radio group keeps the keyboard's focus as its error comes.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- A combo box's and a multiselect's field take `field-hover` under a pointer, as a dropdown's and a text field's did.
- A toggle held down shows its focus ring, as Carbon's does (`.cds--toggle:active`). It showed nothing before.
- A page's dot answers a pointer and a press as a ghost button does: `background-hover`, then `background-active`.
- A disabled part shows Carbon's not-allowed cursor: buttons, icon buttons, checkboxes, radio buttons, toggles, tabs,
  segments, tiles, rows, menu rows, pagination's and a calendar's keys, sliders and fields. They showed the arrow.
- The grip of a reorderable list's row takes the focus border while the keyboard holds it. The row's Tab stop showed
  nothing.
- A colour picker's thumbs take the focus outline (2 px of `focus`) while the keyboard holds them, and wear their dark
  hairline at rest. A shadow's spread was not drawn, so neither showed.
- A field hears the keyboard and the pointer from the moment it is built, not from its first focus: a text or number
  field, a combo box, a tag field, a field with add-ons and a command palette's. On a page with a field alone, a
  press before the field was first focused went unheard, and what that press opened could show a keyboard's focus.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Carbon joins the family's numbering: carbon_ui goes from 0.2.2 to 5.0.0, the major every look of the family takes
together, so a Carbon app moves with the others from here on. It is the family's one planned major: carbon_ui no longer
depends on material_ui or cupertino_ui, `CarbonApp` and `CarbonTheme` no longer install Material's and Cupertino's
words, and the names 0.2.1 deprecated are gone. Nothing Carbon draws changes.

### Moving from 0.2.x

Run `dart fix --apply` first, on 0.2 code: it moves every name 0.2.1 renamed to its 5.0 name. Run it while the app is
still on 0.2.2: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 0.2.x's `CarbonApp` and `CarbonTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `CarbonApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const CarbonApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: NotesPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** carbon_ui depends on ui_core alone; an app that used material_ui or
  cupertino_ui through carbon_ui names them in its own pubspec.
- **The names 0.2.1 deprecated are gone** (`dart fix --apply` moves 0.2 code to the new ones): `CarbonInk`,
  `CarbonInkPainter`, `CarbonInkClipper`, `CarbonWash`, `CarbonStateWash`, `CarbonRadioFace` and `CarbonSwitchFace` are
  `CarbonDecoration`, `CarbonDecorationPainter`, `CarbonDecorationClipper`, `CarbonBackground`, `CarbonStateLayer`,
  `CarbonRadioIndicator` and `CarbonSwitchIndicator` (classes now, no longer typedefs), and `CarbonNotificationInk` is
  `CarbonNotificationColors`; `CarbonDecoration.wash` and `wash:` are `overlayColor`; `CarbonWallFrame.ink`,
  `CarbonFrame.ink`, `CarbonDecorationPainter.ink` and `CarbonDecorationClipper.ink`, and `ink:`, are `decoration`;
  `CarbonStateLayer.wash` and `wash:` are `color`; `CarbonMetrics.stateWash` is `stateLayerSize`; `CarbonMenuRow.lit` is
  `highlighted`; `CarbonPageTransitionsBuilder.groundShare` is `backgroundShare`; `carbonSurface(wash:)` is
  `overlayColor:`; `carbonChoiceWash`, `carbonFieldInk`, `carbonNotificationInk`, `carbonFaceSize`, `carbonInk`,
  `carbonWords`, `carbonWordsOf`, `carbonWordsDirection` and `carbonInkOutline` are `carbonChoiceOverlay`,
  `carbonFieldDecoration`, `carbonNotificationColors`, `carbonIndicatorSize`, `carbonStyledDecoration`, `carbonText`,
  `carbonTextOf`, `carbonTextDirection` and `carbonDecorationOutline`.
- **Flutter's widget words come from ui_core, in its 30 languages.** 0.2.x gave them in English, read right to left in
  the languages written so; a reorderable list's actions, say, are now read in the reader's language.
- **Required again.** `CarbonStateLayer(color:)`, `CarbonFrame(decoration:)`, `CarbonWallFrame(decoration:)` and
  `CarbonDecorationPainter(decoration:)` are required, as their old names were in 0.2.0.

### Also

- Shelf, the example, has the family's scene and books: from 720 wide (a desktop beside its side nav) the open book
  stands beside the list, the first until a row is chosen, and on a phone a row still pushes the book's page.

## 0.2.2

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 0.2.1

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `CarbonInk.wash` is `overlayColor`, `CarbonWallFrame.ink` is
  `decoration`, `CarbonFrame.ink` is `decoration`, `CarbonInkPainter.ink` is `decoration`, `CarbonInkClipper.ink` is
  `decoration`, `CarbonStateWash.wash` is `color`, `CarbonMetrics.stateWash` is `stateLayerSize`, `CarbonMenuRow.lit`
  is `highlighted`, `CarbonPageTransitionsBuilder.groundShare` is `backgroundShare`, `carbonChoiceWash` is
  `carbonChoiceOverlay`, `carbonFieldInk` is `carbonFieldDecoration`, `carbonNotificationInk` is
  `carbonNotificationColors`, `carbonFaceSize` is `carbonIndicatorSize`, `carbonInk` is `carbonStyledDecoration`,
  `carbonWords` is `carbonText`, `carbonWordsOf` is `carbonTextOf`, `carbonWordsDirection` is `carbonTextDirection`,
  `carbonInkOutline` is `carbonDecorationOutline`, `carbonSurface(wash:)` is `overlayColor:`, `CarbonRadioFace` is
  `CarbonRadioIndicator`, `CarbonSwitchFace` is `CarbonSwitchIndicator`, `CarbonWash` is `CarbonBackground`,
  `CarbonStateWash` is `CarbonStateLayer`, `CarbonInkClipper` is `CarbonDecorationClipper`, `CarbonInkPainter` is
  `CarbonDecorationPainter`, `CarbonInk` is `CarbonDecoration` and `CarbonNotificationInk` is
  `CarbonNotificationColors`.
- **Text fields on ui_core's `RawTextField`**, with Carbon's own selection menu (`CarbonTextSelectionMenu`), handles
  (`CarbonTextSelectionControls`) and lens (`CarbonTextMagnifier`), where 0.2.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`CarbonTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Carbon's colours and a
  `PageTransitionsTheme(builders: carbonPageTransitions)` if you want them.
- `CarbonApp` and `CarbonTheme` still install Material's and Cupertino's words for your own Material and Cupertino
  widgets; 0.3.0 stops, and an app with them adds flutter_localizations' delegates itself.
- The API docs use plain Flutter words: decoration, overlay, background, text, indicator.

## 0.2.0

Carbon on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await carbonLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 0.1.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** carbon_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing carbon_ui draws or does changes. Take `carbon_ui: ^0.2.0`, and `ui_core: ^3.1.0` if your app names ui_core itself.
- **`carbon_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:carbon_ui/carbon_parts.dart`. Nothing else it carried has a replacement. `carbon_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`CarbonInventory` is gone.** The component checklist has no replacement.

- **IBM Plex Sans JP is no longer bundled**, nor `carbonJapaneseFamily`: Japanese, like Chinese and Korean, is set in
  the platform's font. An app that wants Plex in Japanese bundles IBM Plex Sans JP and names it in
  `RawTypeface(fallback:)`.

## 0.1.2

- The current page takes a click, as its neighbours do.

## 0.1.1

- Drive the carousel from your own pager; a date field's calendar keeps inside its sheet; the example names Carbon's
  own ink Blue; three doc links reach their pages.

## 0.1.0

- First release; Carbon's icons (@carbon/icons) as `CarbonIcons`, drawn by `CarbonIcon` at Carbon's sizes; Carbon's
  spacing scale (`CarbonSpacing`), component sizes, focus border (keyboard only, text fields always) and productive
  motion; no tap floor beyond Carbon's own sizes.
