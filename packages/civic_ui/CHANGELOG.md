## 5.16.0

### Added

- **`CivicDataGrid`**: a table of thousands of rows whose cells people select, copy and change as in a spreadsheet, with sorting, groups and totals,
  rows that hold others, and rows from a server. `CivicDataTable` stays for some dozens of rows.

## 5.15.0

### Added

- `CivicInPageNavigation` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a phone a button above
  the page opens the list.
- `CivicLinkText` has `isCurrent` for the link to the place where one is.
- `CivicDatePicker` and `CivicDateRangePicker` take whole weeks, months, quarters or years with `unit`, such as the month of an
  invoice or the week of a timesheet. So does `CivicCalendar` with the `unit` of its controller. `firstWeekday` sets the
  first day of the week, and `showWeekNumbers` shows the number of each week.
- `CivicDatePicker` has `currentDate` for the day marked as today.
- `CivicTimeRangePicker` has two fields to type a start and an end, such as opening hours, also over midnight. Under them
  stands how long it is.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `CivicMeter` after the name, such as "Storage, 70%". It read the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.14.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `CivicPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A `CivicTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- On Android a screen reader no longer hears the error of a field twice. It needs ui_core 3.28.0.
- On a phone held sideways the rail and the side of a `CivicAppShell` keep clear of the notch. It lay over the icons.
- A screen reader reads an `error` of your own that isn't a `Text` on a field without an `errorText`. It said nothing of it.

## 5.13.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotion`, `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the
  `motion` of the theme.
- The skill `civic-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `CivicMentions` opens and closes with a movement, as that of a `CivicSelect` does. It was there and gone
  at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The README's table names only components the package has. It also listed a floating action button, a menu bar and a
  hover card.
- With `dialogFrom: null`, a press beside a sheet of `showCivicBottomSheet` or `showCivicActionSheet` in a wide window
  closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.

## 5.12.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `CivicCombobox` and of a `CivicMultiSelect` opens and closes with a movement, as that of a `CivicSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.11.0

### Added

- A finger or a mouse can push the knob of a `CivicSwitch` to the other side. Letting go past the middle turns it, and
  so does a quick push. A tap turns it as before.
- `CivicToast.show` returns the toast: `dismiss()` closes it, and `closed` completes when it is gone.
- An app can say one text of Civic in other words and keep all others in the user's language. Extend
  `CivicLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same with
  `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs ui_core
  3.24.0.

### Changed

- All texts of Civic are now in the 30 languages of ui_core, such as "Show all sections" and "You have 12 characters
  remaining". Some of them were in English in every language. An app needs nothing but
  `RawWidgetsLocalizations.delegates`, and texts you give yourself still come first. It needs ui_core 3.24.0.
- Escape in a `CivicSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `CivicSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `CivicSlider` or `CivicRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `CivicNavigationBar` and a `CivicSideNavigation` once, at the selected destination, the arrow keys, Home
  and End move between the destinations, and a screen reader hears tabs, as in a `CivicAppShell`. It needs ui_core 3.24.0.

### Fixed

- In a theme with another border width the text in a `CivicSelect` starts where that in a `CivicTextField` does.
- The options in the lists of `CivicSelect`, `CivicCombobox` and `CivicMultiSelect` start where the text in the field
  does. They were 1 px further out.
- A heading keeps the `semanticsLabel` of its `Text`.
- In a `CivicToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab goes
  on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A screen reader finds the action that removes a tag in a `CivicMultiSelect` together with the tag's name.
- A dialog is gone as soon as you close it, as it opens. It stood there for almost half a second.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. The fifth slice of a pie had the colour and the pattern of the first; it has another pattern now. One that is
  like another is darker or lighter now, also when there are more than the theme has colours. It needs ui_core 3.24.0.
- A button or a row with a `CivicProgressBar` in it is a button for a screen reader. It was a progress bar.
- A `CivicTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `CivicMenu` or a `CivicPopover` is open, on the button that opens it.
- A screen reader says whether the calendar of a `CivicDateRangePicker` or a `CivicDateTimePicker` is open, on the
  button that opens it.
- In a browser a screen reader finds a menu and the list of a select as a menu with its items, not as buttons.
- The line of a selected `CivicListRow` outside a `CivicListGroup` no longer covers the first letter. The background now
  goes 8 past the text at both sides, as the focus does, with the line at its start.

## 5.10.0

### Added

- `RawStatGroup`: put it round `CivicKeyFigure`s that are beside each other, and their numbers have the same size.
- The skill `civic-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCorner`, `RawCornerScale`, `RawCorners`, `RawOverlayAnchor`,
  `RawPopoverAlign`, `RawPopoverSide`, `RawSheetEdge`, `RawTapTargetScope` and `RawTapTargets` now, so you don't have to
  import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- The first menu of a visit opens much faster in a browser.

### Fixed

- The steps of `CivicBreadcrumbs` have even spaces between them now, also beside a short one, and all are on one line,
  with the arrows vertically centred on the text. The page you are on was 2 px lower.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- A chosen `CivicIconButton` lost its blue under the mouse and while it was pressed, and in dark mode its icon couldn't
  be seen. Now it stays blue.
- In dark mode the part of a date or a time that you type in can be read all the time while it turns yellow.
- Taking tabs out of a `CivicTabBar` while it was still scrolling threw "Build scheduled during frame." in a debug
  build.
- The gap round the marks of a line, area or scatter chart and of a sparkline, between the slices of a pie chart and in
  the stripes of a pattern had the page's colour, also on a card. Now it shows what is behind the chart.
- A `CivicCard` with only a `url` looks like a link now, also under the mouse and with the focus.
- A screen reader now says that a `CivicCheckbox` in a form field with an error is invalid.

## 5.9.1

### Fixed

- A palette of three colours or more colours what lies between the page and its words too: an open list, another
  person's message, a rule, quiet words. On a brown page they stayed Civic's grey (`CivicThemeData.fromPalette`).
- The list of a `CivicCombobox`, a `CivicMultiSelect` and a `CivicMentions`, and a command palette, mark one row. The
  pointer's row and the keys' were two, and the focus edge was there as soon as the list opened.
- A list that opens upwards keeps as far from its field as one that opens downwards. It touched it.
- The list of a `CivicSelect`, a `CivicCombobox` and a `CivicMultiSelect`, and the calendar of a date picker, are as
  round as the field they open from, where an app gives its fields a rounder corner than its controls have. They kept a
  control's.
- A `CivicSwitch` has the corners of a check's box: square, and rounded in a theme whose corners are rounder than Civic's.
  It was square in every theme.
- A `CivicCheckbox` whose style names a step of the corner scale stays a box where that step is large: its corners are a
  third of the box at the most. On a scale rounder than the box it was a circle and read as a radio button.
- The focus ring of a card and a code block is square round a square corner; it was rounded there. Round a field, a
  select and a box with a `shape` of their own it reaches as far out at the corners as along the sides.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- The rows of a palette `showCivicCommandPalette` opens draw a command's `leading` and its `labelWidget`. They were left
  out; an icon given as `data` shows as before.

## 5.9.0

### Added

- `CivicMenuItem.checked`: the choice in force has bold words and a tick at the end of its row, as a select's chosen
  answer. The rows' words keep one edge, and a screen reader says that it is chosen.

### Fixed

- `CivicContextMenu` shows which entry is `checked`; only a screen reader told.
- A boxed tab (`CivicTabForm.boxed`) has its name in the middle of its box; it stood high where the lettering is lower
  than the tab.
- A `CivicTabBar` that is taken away before it was ever laid out, on a page that is gone in the next frame, goes without an
  error.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for 240 ms.
- With less motion the help in a `CivicDetails` has its height at once and fades in; shut, it is gone at once. It slid
  open, and its words were cut on the way.
- With less motion a `CivicActionBar` has its height at once and fades in, and the two panes of a `CivicSplitView` on a
  phone fade in their place. The bar grew and the panes slid.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- With less motion the arrow of a `CivicAccordion` points the other way at once. It turned.
- In a theme with rounder corners the line round a `CivicMenu`, a `CivicContextMenu` and the list of a `CivicSelect`, a
  `CivicCombobox` or a `CivicMultiSelect` is whole. Their rows covered it at the four corners.
- Under a pointer the thick line of a link stands clear of the letters' feet. It covered them, and "pay" read as "pav".
  The same goes for a `CivicAccordion`, a `CivicDetails` and the title of a `CivicTopBar`. The thin line at rest is as
  it was.

## 5.8.0

### Added

- A skill for coding agents, `civic-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Civic, and a checklist. `dart run skills@ get --skill civic-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showCivicBottomSheet` and `showCivicActionSheet` sets the width; null keeps them at the foot of every window.

### Fixed

- A screen reader hears the number of a `CivicNumberField` once, with its name. It heard it twice, and in a browser a
  number typed into an emptied one was lost.
- `CivicSlideToConfirm` fills its track to the far side of the knob, and all of it once the knob is at the end. The
  fill stopped half-way under the knob.
- A key with words at the end of a page's bar stands on the page's margin; it stood 12 outside it.
- `package:civic_ui/civic_ui.dart` exports ui_core's `RawCarouselController`, `RawDensity`, `RawGlyph`, `RawGlyphs`,
  `RawNamedPalette`, `RawPlatformScope`, `RawTextField`, `RawTypeface` and `RawWidgetsLocalizations`, which the README
  and the docs tell a page to use. It had to import ui_core for them.

## 5.7.0

### Added

- `namedRanges` on `CivicCalendar` and `CivicDateRangePicker`: ranges to choose by their names, "Last 7 days" or "This
  month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked. They
  stand beside the calendar, and on a phone in a row over it.
- `CivicDateRangePicker.currentDate`.

### Fixed

- On a phone `CivicCalendar` is as wide as the page. It left room at one side.
- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- A screen reader hears a control's name once where its `CivicTooltip` says the same, also without
  `excludeFromSemantics`.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- `CivicAppShell` shows a place's `labelWidget` in place of its `label`, as `CivicNavigationBar` and
  `CivicSideNavigation` do. It showed the `label`.
- A toast's action stands on the line of its words. It stood a little over it.
- A `CivicTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- Under a mouse a tab of a `CivicTabBar`, a choice of a `CivicSegmentedControl` and a place of a `CivicNavigationBar`
  take no grey ground. A press shows as before.
- The name of a `CivicTable`'s column of figures that takes two lines ends on the figures' edge. Its lines began in
  the middle of the column.

## 5.6.0

### Added

- `CivicSlideToConfirm` and `CivicHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `CivicMentions` round a text field: people after @, commands after /, each one piece of the text.
- `CivicThumbnail` and `showCivicImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull
  it away to close it.
- `CivicBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `CivicThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `CivicTextField` and `CivicTextArea`: how the text could go on, quieter than what is typed.
- `CivicTable.detailBuilder`: rows that open to show more under them.
- `CivicMeter.parts`: a meter of several parts, each in a colour and a hatching of its own, picked by a pointer, a tap
  or the arrow keys.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- `CivicDateInput` takes a date in the reader's own digits and writes them as 0 to 9. They were dropped.
- `CivicScaffold` keeps its page as a phone's keyboard comes and goes. The page was built anew, so a field in it lost
  the focus and nobody could type.
- `CivicScaffold` asks for light status bar signs over its top bar, whose band is dark in both modes. Only `CivicScreen`
  did.

## 5.5.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `CivicSwap` (a word or an icon changes where it
  stands and its width follows), `CivicAnimatedRows` (rows come, go and move over), `CivicCounter` (a number rolls digit
  by digit), `CivicArrivingText` (text that arrives in pieces, without moving what is already there), `CivicFollowEnd`
  (a list that stays at its newest row until the reader scrolls away, with a way back), `CivicWorkMark` (waiting,
  working, needs you, paused, done, failed), `CivicCodeBlock` (lines with numbers, additions, removals and copying) and
  `CivicSoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed again midway
  without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the theme.
- `CivicTimelineEntry.mark` puts a mark of your own on the line, such as a `CivicWorkMark`.

### Changed

- **A checkbox and a radio are 24 instead of 40**, GOV.UK's smaller size for screens people come back to. The whole row
  still takes the press, 48 high, and a box alone 40 around it. For GOV.UK's bigger one, as on a form that asks one
  question a page, give `checkboxStyle` and `radioStyle` (or one part's `style:`)
  `CivicStyle.from(fixedSize: const Size.square(40))`. `CivicThemeData.density` takes the box 4 smaller or bigger a
  step, 16 at the least.
- The Portal preset's boxes are 20.
- A row of `CivicReorderableList` is its words and a grip at its end. The links "Move up" and "Move down" that stood in
  every row are now a menu that a press on the grip opens, or Enter or Space. Dragging the grip and Alt with an arrow key
  work as before.

### Fixed

- One line of words beside a checkbox or a radio stands on the middle of its row, where the row is higher than the box.
- The word between two radios (`CivicRadioDivider`) stands under the circles whatever their size, and a longer one
  keeps to one line where there is room.
- The faces of a `CivicAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size. The
  count at its end reads "+2" from right to left too; it read "2+".

## 5.4.2

- `showCivicSideSheet` leaves a phone a strip of the page 56 wide, to press on to close it, as the other sheets do. It
  covered the whole screen. At twice the text a title may take one line more.
- The on-screen keyboard no longer covers part of a dialog, a side sheet or the command palette. Where the window is too
  short, as on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or
  a side sheet scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `CivicSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.

## 5.4.1

### Fixed

- `CivicThemeData.shapeScheme` reaches text fields, search, selects, date and code fields and checkboxes. They stayed
  square whatever it said. **An app that sets rounder corners sees its fields change:** they start to round where the
  small step passes Civic's own 4, and from 8 are as round as a button. On Civic's own corners, or squarer ones, nothing
  changes. To keep them square, give `textFieldStyle`, `selectStyle` and `checkboxStyle` the corners
  `RawCorners.all(RawCorner.none)`.
- `CivicCodeField` takes its style's `shape`, `borderRadius` and `corners`, as the other fields do.

## 5.4.0

### Added

- `CivicDateRangePicker.isQuestion` sets the picker's legend at a question's size, as it does on Civic's other fields.

### Fixed

- `CivicDateRangePicker`'s legend matches the labels of the fields beside it in a form. It always stood at a question's
  size; set `isQuestion` to keep that.
- `CivicDateRangePicker` puts From above To, as USWDS does. Each field is as wide as the column, with a calendar button
  joined at its end. The two fields were as narrow as their figures, with a Choose dates button on a line of its own.
- `CivicDateRangePicker.chooseLabel` is now the calendar buttons' tooltip and the name a screen reader hears, since the
  buttons show only an icon.

## 5.3.0

- `CivicDateInput` stands its day, month and year boxes in the order the reader writes a date, as
  `RawWidgetsLocalizations.dateFieldPattern` gives it (`CivicDateInput.partsOf`): month first in American English, as
  USWDS's memorable date, day first in British. They stood day, month, year for everyone, so an American page wrote a
  day two ways.
- `CivicPageDots`: a mark that isn't the page shown stands in the secondary text colour, 3:1 or more on either ground;
  on the rule's grey it read 2.0:1 by day and 1.6:1 by night. A pointer over it darkens it toward the shown one.
- `CivicSummaryList` on a card rules its rows from the words' start to the card's end edge, as a `CivicListGroup` does,
  so two cards on a page rule alike; its hairlines stopped 16 short of the end.
- `CivicFileUpload.dragging`: an app that takes drops sets it while a file is over the row, and a doubled edge in the
  link colour stands a step out round it, taking no room.
- `CivicListRow.opensInPlace`: a row whose `onTap` opens something on the page (a dialog, a viewer) is heard as a
  button, not a link.
- `CivicScaffold.pageWidth`: how wide the frame the top bar's words and the page's column share stands. A service whose
  pages stand side by side sets it wider, so its masthead spans them too. `CivicFrameScope.pageWidthOf`,
  `CivicLayout.frameInset` and `CivicLayout.navigationOffset` take the frame.

## 5.2.2

- `CivicReorderableList` from 480 wide: "Move up" and "Move down" stand beside an item's words while the words keep
  room there for their longest word, and go under them, as on a phone, when they don't (German at 150%, Arabic at
  200%). They stood beside the words at their own width and ran up to 800 px past the row.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0. `CivicAvatar.initialsOf` takes an optional `locale`
  for it.
- Page dots, a step indicator and an avatar group take their words from `CivicLocalizations` (`pageOf`, `stepOf`,
  `avatarsLabel`), so an app words them in its language. With no words of the app's, another language gets ui_core's
  where it has them (2 von 4, Schritt 2 von 5, the names as a list), and an amount in euros, pounds or dollars is read
  as the page shows it (€62,50), which a screen reader says in its own language.
- `CivicDateRangePicker` on a wide window, and a `CivicCalendar` of several months: the months stand side by side where
  each has room for its days. They stood one under the other in a panel wide enough for both. Only the arrows at the
  outer ends show.
- `showCivicActionSheet`: on a wide window the actions' words start in line with the title. They stood 7 to its left.
- `civicLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- `CivicCarousel`: with the keys on the slides their ground turns the standard's yellow and a dark bar runs along
  their foot, as the standard marks a focused block; no ring round them. The slides are built under a theme whose
  `surface` is that yellow and whose ink is the dark on it, so a slide drawn on `context.civicTheme.surface` takes it.
- New `CivicGauge`, `CivicHeatmap` and `CivicScatter` on ui_core's `RawGauge`, `RawHeatmap` and `RawChart` (nearest
  picking), set as plainly as Civic's meter and charts. The gauge is a band square at its ends on the action's tint in a
  hairline, filled to the reading; with `low` or `high` a text-coloured mark stands across it at each and the fill takes
  the zone's colour (action, text, error), so the colour is never alone; one screen-reader node, no focus. The heatmap
  sets each amount as a square cell in a step of the action colour with its figure printed in it where there is room,
  a legend of five steps under it; the arrows move a cell at a time past empty ones, Home and End to a row's ends (with
  Control the grid's). The scatter marks each point in its series' look (`CivicSeriesLook`: a colour and a shape) on a
  light grid over a 2-pixel rule. The picked cell takes a 4-pixel rule in the text colour, the picked mark a ring of it,
  and Civic's card reads it; with the keys on it the chart stands in Civic's yellow focus. Both take `interaction`
  (`dragOnly` leaves a tap to a card) and `onShowTable`.
- New `CivicTour` and `CivicTourStep` on ui_core's `RawTour`: a step at a time, each part lifted out of the dialog's
  scrim in a spotlight with a panel's corners and the popover's floating panel beside it (flipping when its side lacks
  room, mirrored right to left), holding the step's place, its title and words, and Skip as a link, Back as a
  secondary button and Next or Done as the button. Next takes the first focus, Tab stays in the panel, Escape skips
  and the focus returns; each step is announced with its place.
- New `CivicRulerPicker`, `CivicDialPicker` and `CivicDateTimePicker` on ui_core 3.5.0's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`; GOV.UK has none of them, so each is drawn from its
  text field and its slider. The ruler slides the scale in the text field's square well under a 4 px mark in the
  action colour, the value written over it in words; a fling settles on a step. The dial bends the slider round an
  arc: its well-edged track, the fill to the value and its thumb standing across the track, flooded yellow under the
  keyboard's focus. Both are sliders to a screen reader and step with the arrows, Page Up and Page Down, Home and End;
  inside a field in error they take the error colour. The date-time picker types a day and a time in one well beside a
  Choose date and time button, which opens the calendar with an Enter time field, OK and Cancel: OK, or Enter in the
  time, commits both at once; Escape drops them.
- `CivicAccordion`'s sections move between their headings with Down and Up, round the ends, and Home and End; Show all
  sections stays apart. New `headingLevel`.
- New `CivicCheckboxGroup<T>`: GOV.UK checkboxes in a `CivicFieldset`, the legend over them and the error on the group
  with its red bar, as GOV.UK keeps it; `selectAllLabel` adds a box over the options that shows the bar while only some
  are ticked.
- New `CivicToolbar`: one Tab stop, the arrows move within (mirrored right to left), Home and End go to the ends, a
  long row wraps. Each control keeps Civic's yellow focus.
- On an app's option card (radios, checkboxes) the hairlines a lit row meets stand aside while a pointer or a finger is
  on it, so the row's fill has even edges: a hairline ran across them from the words only.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- `CivicKeyFigure` builds on ui_core 3.5.0's `RawStat`; its API stays and gains `change`, `trend`,
  `increaseIsPositive`, `comparison`, `history` (a line under the change), `historySummary`, `onPressed` (the figure on a
  card that is a button) and `semanticLabel`. The change is an arrow and the signed change in bold, in the success
  colour for good news and the danger colour for bad (whichever way a rise counts); a figure too long for its column
  shrinks with its baseline, so figures in a baseline row line up. Screen readers: a key figure whose label and value
  are `Text`s is now one node named by its label, its value the figure, change, comparison and detail as one sentence,
  where it was one label of all its words before.
- New `CivicMessageBubble`: a message on a card's rounded plate, theirs on the white surface, yours in the action
  blue, close together within a run; the sender over a run, the time and status (glyph and words) under it; a message
  that failed is edged in the danger colour, says so and offers a Try again link. One sentence to a screen reader. On
  ui_core's `RawChatMessage`.
- New `CivicContextMenu`: `RawMenuEntry` rows on the menu's panel at the pointer, on a long press, a right click,
  Shift+F10 or the Menu key; on ui_core's `RawContextMenu`.
- Charts stand on a 2 base line; nought draws a 2 stub; the picked bar carries a 4 ink cap.
- The ink edge and yellow focus ring go round the group, point or slice the keys are on (the first before an arrow),
  with its readout, instead of round the whole chart. A screen reader's "Show data table" still opens the chart's own
  fold.
- New `civicChartFocusRing` in `civic_parts.dart`: a custom chart's painter edges the focused mark in ink with the
  yellow ring outside it, as the look's charts do.
- `CivicHeatmap` names every second or third row where the reader's text is too large for them all, and
  `CivicScatter`'s lowest value stays clear of the names under it at large text.
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `CivicHeatmap`: the figures in its cells read at 4.5 to 1 or better on every step; by night the middle steps held
  dark figures on mid blue.
- `CivicRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `CivicGauge` and a `CivicDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- In `CivicTour`'s panel Skip stands on Next's centre line, and on a phone, where Next spans the panel, over its
  middle.
- In a right-to-left language the padding of `CivicColorPicker`'s swatches mirrors.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- Text fields, selects and segmented controls grow with the reader's text. They kept close to their own height while
  the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it from
  another. Each takes the room its line gains, so the controls of a row stay one height, and at the normal text size
  each is as tall as it was. The parts' new `civicGrownControlHeightOf(context, style)` gives that height;
  `civicControlHeightOf(theme, style)` still gives the height at the theme's own text size.
- A `CivicTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- The mark of a `CivicRulerPicker` ends a little above its numbers at every text size; it all but touched the number
  it picked.
- Where the labels along the foot of a `CivicScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- Every part that takes input shows an error: in a field an app builds on ui_core's `RawInputDecorator`, a part in
  error draws its error border itself, as a GOV.UK input in a form group in error does (text, password, search,
  select, combobox, multi-select, date input and range, time input, number, code, colour picker and file upload), and
  its control says it is invalid. A radio group in such a field stands on the error rule.
- A `CivicFieldset`'s error stops at the fieldset, as on GOV.UK: the group stands on the error rule, a date input inside
  marks only the boxes its own `errorParts` name, and checkboxes and radios keep their plain marks.
- Each radio of a group in error says it is invalid, and the rule between a text field's prefix or suffix and its words
  turns red with the rest of its edge.
- A selectable table row greys while a finger holds it, as a list row does. Popup option rows, menu rows, list rows
  and swipe rows lean to the floating hairline by night, so their wash shows on a dark panel.
- After a tap on the web, the file upload's button returns to rest; it kept its hover tint.
- The file upload keeps the keyboard's focus as its error comes.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- A pagination's page number answers a mouse pointer as a link does: its line thickens and its colour deepens, and a
  press takes it to the text colour. It answered a press alone before.
- A place of the navigation bar and of the rail greys under a pointer, half as far as under a press, as a list's row
  does. The side navigation's places already answered.
- A file upload's button answers the pointer and a press anywhere on its row. The whole row chose a file, but the
  button moved only when the press was on the button itself.
- A select held down takes its focus ring as the pointer goes down, as a text field does. It showed nothing until its
  list opened.
- A switch's knob turns over half way: black with its cross, then white with its tick. It no longer fades through a
  grey with no mark on it.
- An error summary the keyboard reaches first shows its focus ring, whatever came before. After a pointer's press on
  a page with nothing else to hear it, a summary with no links missed the key that brought the focus and showed
  nothing.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Civic on ui_core alone, without Material: civic_ui no longer depends on material_ui or cupertino_ui, `CivicApp` and
`CivicTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing
Civic draws changes. Civic joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `CivicApp` and `CivicTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `CivicApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const CivicApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: BooksPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** civic_ui depends on ui_core, lucide_icons_flutter and url_launcher; an app
  that used material_ui or cupertino_ui through civic_ui names them in its own pubspec.
- **`CivicHost(platform:)` and `CivicApp(platform:)` are Civic's own.** 4.x put a Material `Theme` with the platform
  round the app, which only Material's widgets read; 5.0 puts ui_core's `RawPlatformScope`, and Civic's own parts follow
  it as Material's follow `ThemeData.platform`: the scroll physics and a desktop's scroll bar, a field's selection
  handles, menu and magnifier, and `CivicPageRoute`'s swipe back on iOS. In 4.x these followed the device. What the
  device does itself does not follow it: the system back gesture, the soft keyboard and Flutter's text-editing
  shortcuts stay the device's. The app's own Material widgets follow their `ThemeData.platform`; give it there too.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `CivicFace`,
  `CivicButtonFace`, `CivicChoiceFace`, `CivicOptionFace`, `CivicLinkFace`, `CivicFacePainter` and `CivicFitWords` are
  `CivicSurface`, `CivicButtonSurface`, `CivicChoiceSurface`, `CivicOptionContent`, `CivicLinkText`,
  `CivicSurfacePainter` and `CivicFitText` (classes now, no longer typedefs); `CivicThemeData.ground` and
  `ground:` are `scaffoldBackground`; `CivicChoiceSurface.tickRoom` is `reserveTickSpace`; `CivicAmount.show(words:)`
  is `localizations:`; `civicFloating(face:)` and `CivicTextTheme.standard(ink:)` are `color:`; `civicChartWords`,
  `civicWordsOf`, `civicFieldWords`, `civicWord`, `civicRuleInk` and `civicWidgetsWords` are
  `civicChartTextPainter`, `civicTextOf`, `civicFieldText`, `civicLocalizedText`, `civicDividerColor` and
  ui_core's `RawWidgetsLocalizations.widgetsDelegate` (below).
- **`civicMaterialWords` and `civicCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the delegates
  above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew and Urdu; a reorderable list's actions, say, are now read in the reader's language.
  `civicWidgetsLocalizationsDelegate` is now ui_core's `RawWidgetsLocalizations.widgetsDelegate` and is deprecated
  for it (`dart fix --apply` moves it); it goes in 6.0.
- **Required again.** `CivicThemeData(scaffoldBackground:)`, `CivicTextTheme.standard(color:)`,
  `CivicAmount.show(localizations:)` and `civicFloating(color:)` are required, as their old names were in 4.0.

### Also

- The example's parking permits service runs on `CivicApp`, as Shelf does.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view at a large text size it ran past the bottom.

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `CivicThemeData.ground` is `scaffoldBackground`,
  `CivicChoiceFace.tickRoom` is `reserveTickSpace`, `CivicAmount.show(words:)` is `localizations:`, `civicChartWords`
  is `civicChartTextPainter`, `civicWordsOf` is `civicTextOf`, `civicFieldWords` is `civicFieldText`,
  `civicFloating(face:)` is `color:`, `civicWord` is `civicLocalizedText`, `civicRuleInk` is `civicDividerColor`,
  `civicWidgetsWords` is `civicWidgetsLocalizationsDelegate`, `CivicFace` is `CivicSurface`, `CivicButtonFace` is
  `CivicButtonSurface`, `CivicChoiceFace` is `CivicChoiceSurface`, `CivicOptionFace` is `CivicOptionContent`,
  `CivicLinkFace` is `CivicLinkText`, `CivicFacePainter` is `CivicSurfacePainter`, `CivicFitWords` is `CivicFitText`
  and `CivicTextTheme.standard(ink:)` is `color:`.
- **Text fields on ui_core's `RawTextField`**, with Civic's own selection menu (`CivicTextSelectionMenu`), handles
  (`CivicTextSelectionControls`) and lens (`CivicTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`CivicTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Civic's colours and a
  `PageTransitionsTheme(builders: civicPageTransitions)` if you want them. `CivicHost` no longer puts Civic's page
  change in the app's theme, and its `platform` now reaches the app's own Material widgets only: Civic's fields follow
  the device's platform.
- **Deprecated, going in 5.0:** `civicMaterialWords` and `civicCupertinoWords`. `CivicApp` and `CivicTheme` still
  install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- The error summary and the keyboard-focus builder show their focus as the last input decides (ui_core's
  `RawFocusShown`) instead of reading `FocusManager.highlightMode` themselves.
- The API docs use plain Flutter words: surface, scaffold background, text, colour.

## 4.0.0

Civic on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await civicLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** civic_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing civic_ui draws or does changes. Take `civic_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no civic_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`civic_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:civic_ui/civic_parts.dart`. Nothing else it carried has a replacement. `civic_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`civicInventoryHeights`, `civicInventory`, `CivicPresentation` and `CivicPreview` are gone.** The preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `CivicHost(platform:)` and `CivicApp(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the ambient `Theme`'s, which is the device's unless the app's theme names one. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- The tab strip uses the space between short names before scrolling and keeps long names visible beside the scroll hints with an ellipsis.

## 2.1.1

- Fields in error keep the danger outline at the width supplied by the app, including while focused. The separate left error bar stays visible.
- Disabled controls fade a plain app outline. An explicitly state-specific outline keeps its own colour and width.

## 2.1.0

- 2.1: every style slot, and presets with range; every part reads every slot that applies; checks and radios, any
  size and shape; accordion triggers take a size; control height and field edge; notices take a shape; nested corners
  stay concentric; presets with range.

## 2.0.0

- 2.0: make it yours; a style on every part; every style is read where its doc says; content is widgets; signature
  options; presets as code; no clamps, no contrast walk; on ui_core 2.0; none of 2.0's moves is a rename, so `dart
  fix` has none to make; a text slot takes a Widget.

## 1.0.0

- `CivicApp`: Civic's own app widget; one scroll bar, Civic's; one palette and your own; icons are widgets; the
  shell takes destinations; `CivicColorPicker` takes `value` and `onChanged`; lit and chosen rows keep their words at
  4.5:1; a tap reaches what a screen reader outlines; spacing from tokens; a palette swatch.

## 0.10.0

- Requires ui_core 0.9.0; a desktop's narrow list keeps each status beside its title; a heading never breaks a word;
  one import draws an app; `civic_parts.dart` and `civic_host.dart` follow semantic versioning.

## 0.9.1

- Needs ui_core 0.8.7; three short answers stay one row on a phone; dates in the app's locale; a failed send shows
  the page's heading whole; a secondary button under a pointer keeps its words at 4.5:1; a control before a row's
  words is heard; what a dialog holds sits on the dialog.

## 0.9.0

- Needs ui_core 0.8.5; shapes an app can change, within Civic's laws; a part's own corners; every part with an
  outline of its own reads them; `CivicSegmentedControl` and `CivicToggleGroup` stand the same whatever is chosen; the
  gallery's Overview shows a card and a button with corners of their own.

## 0.8.0

- Requires ui_core 0.8.1; `CivicShellFrame` is `CivicAppShell`, the name every look's shell takes; new
  `CivicAppShell.branches`; `CivicShellAction` is a class of its own (it was a `ShellAction`), with the same fields;
  `CivicPreview` and `CivicPresentation` move to `package:civic_ui/civic_host.dart`, the host layer (outside semver).

## 0.7.1

- A stacked summary list keeps a row's padding whole when the row has no Change link.

## 0.7.0

- Requires ui_core 0.7.2; six palettes; new `fontFamilyFallback` on `CivicThemeData.from` and
  `CivicTextTheme.standard`; an app's own face (`fontFamily` with no `fontPackage`) keeps Civic's bundled Noto Sans
  Arabic behind it; `CivicTheme` sets the text under it in its own theme's ramp.

## 0.6.1

- Requires ui_core 0.6.1.

## 0.6.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests); types take ui_core 0.6.0's names.

## 0.5.1

- By night toasts, popovers, calendars, menus, lists and dialogs stand on the raised band inside a 3:1 edge.
- A date picker's button and its field stand one height; a calendar's header centres the month's name.

## 0.5.0

- Needs ui_core 0.5.1; `CivicHost` and `CivicPreview`; `CivicStepIndicator.current` is `currentStep` (`Stepper`),
  `CivicIconButton.selected` is `isSelected` (`IconButton`), and `CivicBadge.max` is `maxCount` (`Badge.count`); on a
  wider screen a `CivicDialog`'s and a `CivicSheet`'s actions are laid out by ui_core's `RawActionBar`.

## 0.4.1

- Needs ui_core 0.4.1; by night a solid `CivicButton` (and a destructive one) keeps its weight; on a phone the
  current place's bar stands at the place's foot, under its name.

## 0.4.0

- `CivicRadioGroup` is built on Flutter's `RadioGroup`, with a `RawRadio` for each `CivicRadio`; `CivicTooltip` is
  built on Flutter's `RawTooltip`.

## 0.3.2

- Stands on ui_core 0.3.4; the yellow focus plate keeps its dark ink bar in light and dark themes; switches and tabs
  tint their surface on hover and deepen the tint while pressed.

## 0.3.1

- A field's question is read once (ui_core 0.3.2); the inventory's wheel of hours and minutes names its columns in
  the app's language; a `CivicRadioGroup` is one stop for Tab, as Flutter's `RadioGroup` and a browser's radios are.

## 0.3.0

- Civic now has its own version of every common part, in the same look; dates and times; menus and overlays;
  containers and layout; people and figures; progress and data; `CivicButton` can show that it is working (`busy`,
  `busyLabel`); toasts taller than the screen scroll, with the newest in view; screen readers.

## 0.2.2

- Tabs keep a solid selection marker up to the ends of a scrolling strip; the top bar grows with the title; bottom
  navigation and rail destinations use the system text size; long attachment names wrap so readers can see the
  extension; select and combobox highlights follow the inside corners of the menu.

## 0.2.1

- Fixes for what a reader sees, from a look at 0.2.0 in the gallery; more tabs than fit (a phone at twice the text)
  say so; right to left, a tab's words no longer settle as it is chosen; a keyboard focus reads by night; the
  gallery's app frame names its service one way.

## 0.2.0

- Needs ui_core 0.3.0; the dialog is ui_core's `DesignDialogRoute` under Civic's painting; `CivicTabBar` is
  ui_core's `DesignTabBar` under Civic's painting; the pub.dev page; `dart doc` documents the package with no
  warnings.

## 0.1.1

- Needs ui_core 0.2.1; reduce Motion on iOS calms Civic too; from ui_core 0.2.1; the tests run in tiers.

## 0.1.0

- First release; an app below 1024 wide, the service's site from it (`CivicLayout.isApp`); an app's frame; a wide
  window keeps a service's pages in one centred frame; `CivicFormat` writes dates, times and counts in plain words ("3
  November 2026", "5:30pm", "today"); make it yours.
