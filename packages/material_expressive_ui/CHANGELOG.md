## 5.13.0

### Added

- `ExpressivePhoneField` takes a phone number of any country, written as people there write it. The country is a button at the start of the field,
  which opens all countries with a search field, and on a phone in a sheet. `countries` are those to choose from, if not all, and
  `topCountries` come first.
- `ExpressiveMoneyField` takes an amount with the sign of its currency, where the language has it. With several `currencies` the sign is a button
  that opens them.
- `ExpressivePhoneFormField` and `ExpressiveMoneyFormField` are both in a Flutter `Form`. All four need ui_core 3.30.0.
- `ExpressiveSearchField` takes `onEditingComplete`, called before `onSubmitted` in place of leaving the field.
- **`ExpressiveSchedule` shows events by days and hours**, as Google Calendar does: a day, a week, a month, an agenda, or people beside
  each other. The events are of any type of your app. For a finger each hour is a tile, and for a mouse there are lines as on the web. On
  a phone three days stand in place of the week, and a month has dots with the events of a day below. The title opens a calendar to go
  to a day. With `onCreate` people draw a new event over free time, and with `onMove` they drag one to another time or make it longer.
  `ExpressiveScheduleEvent` draws one in a tone or a colour of your own, paler when it is over and as an outline while it isn't
  certain.

### Fixed

- A data grid without rows opens no menu to copy nothing.
- A data grid whose server finds nothing says "No results". It said "No data".

## 5.12.0

### Added

- `ExpressiveContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a phone a button above
  the page opens the list.
- `ExpressiveDockedDatePicker`, `ExpressiveDatePicker`, `ExpressiveDateRangePicker`, their dialogs and `ExpressiveCalendar` take
  whole weeks, months, quarters or years with `unit`, such as the month of an invoice or the week of a timesheet.
  `showWeekNumbers` of the first and the last shows the number of each week.
- `initialMonth` of an `ExpressiveCalendar` is the month that it shows first.
- `ExpressiveTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.
- **`ExpressiveDataGrid` is a table of thousands of rows**, with cells that people select, copy and change, check boxes, groups with
  totals, trees, pinned columns and rows that a server loads. It is as tight as the theme's density.
- `ExpressiveFilterEditor` lets people put conditions together, such as "Due date: before Friday" or "Hours: more than 2", to
  see only the rows they ask for. Each condition is a chip that opens in a popover, or in a sheet on a phone.
  `ExpressiveFilterEditor.panel` shows them open below each other, with groups of which all or any count. Your app gets a
  `RawFilterGroup`, tests its rows with it or reads it for a query. It needs ui_core 3.29.0.

### Changed

- A press on the month's name over an `ExpressiveCalendar` leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `ExpressivePageDots`, `ExpressiveSparkline`, `ExpressiveScrollField`, `ExpressiveMeter`
  and `ExpressiveNumberField` after the name, such as "Storage, 70%". It read the name alone. A check box that is mixed says so.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.11.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `ExpressivePagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which
  then showed another number.
- A screen reader hears the error of an `ExpressiveFileUpload`, an `ExpressiveRadioGroup`, an `ExpressiveNumberField`,
  an `ExpressiveInputOtp` and the date and time pickers once as it comes, and stays in the field meanwhile. It needs
  ui_core 3.28.0.
- A screen reader hears the name of an `ExpressiveDialog`, a bottom sheet, a navigation drawer and the popover of an
  `ExpressiveMenu` as it opens, and on a computer the keyboard focus goes into it. It needs ui_core 3.28.0.
- An item of an `ExpressiveMenuBar` whose submenu opens has no check mark any more, and the menu stays as wide as it is.

## 5.10.0

### Added

- The skill `material-expressive-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of an `ExpressiveMentions` opens and closes with a movement, as a menu of an `ExpressiveMenuBar` does. It
  was there and gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The README's table names only components the package has. It also listed a keyboard key, a wheel picker, a command
  palette, a tree view, an action sheet and a hover card.

## 5.9.0

### Fixed

- The list of an `ExpressiveSelect` shows which option has the focus when a key opens it after a click. On a page
  without buttons it showed none until the next key.
- Enter or Escape in the list of an `ExpressiveCombobox` goes back to its field at once, with the caret where it was. The
  field lost its colour for a moment, and then all of its text was selected.
- A click takes all of the focus away that a control shows. The ring went, but the tint of the focus stayed until the
  focus moved on.
- The list of an `ExpressiveMultiSelect` opens and closes with a movement, as that of an `ExpressiveCombobox` does. It
  was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times. The plus and the minus of
  `ExpressiveNumberField` go on while the key is held.

## 5.8.0

### Added

- `onEscape` on `ExpressiveBackHandle` closes a part of your own on Escape, wherever the focus is.
- A quick push turns an `ExpressiveSwitch`, also when it ends before the middle. In an `ExpressiveSwitchRow` a finger or
  a mouse can push the switch too, and `ExpressiveSwitch.mark` has `onChanged` for a row of your own.
- `showExpressiveSnackBar` returns the message: `dismiss()` closes it, and `closed` completes when it is gone.
- An app can say one text of Material 3 Expressive in other words and keep all others in the user's language. Extend
  `ExpressiveLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same
  with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Material Expressive are now in the 30 languages of ui_core, such as "Quantity", "Selected date" and "Show
  suggestions". Some of them were in English in every language. An app needs nothing but
  `RawWidgetsLocalizations.delegates`, and texts you give yourself still come first. It needs ui_core 3.24.0.
- Tab closes an open `ExpressiveMenu` or an `ExpressiveSelect` and goes on to the next control, and Shift+Tab goes back
  to the button that opened it. Tab went round in the menu before.
- Escape in an `ExpressiveSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close
  a dialog for instance. It needs ui_core 3.24.0.
- On a closed `ExpressiveSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that
  starts with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag an `ExpressiveSlider`, `ExpressiveVerticalSlider` or `ExpressiveRangeSlider` puts it back where
  the drag began. It needs ui_core 3.24.0.
- Tab reaches an `ExpressiveNavigationBar`, an `ExpressiveNavigationRail` and an `ExpressiveNavigationDrawer` once, at
  the selected destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs
  with their position, as in an `ExpressiveAppShell`. It needs ui_core 3.24.0.

### Fixed

- A screen reader outlines the text of an `ExpressiveInputGroup` over the whole height of the group, 56 px. The outline
  was 48 px high, and 24 px without a `semanticLabel`.
- Right to left, the options in the list of an `ExpressiveSelect` and an `ExpressiveCombobox` start where the text in the
  field does. They were 3 px nearer to the edge.
- Escape closes an `ExpressiveFabMenu` that a finger or a mouse opened. Before, it only did if a key had opened it.
- The same for the list of an `ExpressiveCombobox` that its arrow opened, an `ExpressiveMenu` with `modal: false` and an
  `ExpressiveCoachMark`.
- When Escape closes an `ExpressiveMenu` or an `ExpressivePopover` that a finger or a mouse opened, the button that
  opened it gets the focus, so that Tab goes on from there.
- A screen reader gets the actions of an `ExpressiveSwipeActions` and an `ExpressiveSwipeToDismiss` on the row itself.
- Down opens the menu of an `ExpressiveSplitButton`.
- In an `ExpressiveFloatingToolbar` the keyboard reaches the button after a search field, a slider or a segmented
  control: Tab goes on to it. Before, it left the toolbar.
- In `ExpressiveDatePicker` and `ExpressiveDateRangePicker` you typed the month first in every language, so a German
  04.05. became the 5th of April. Now a date is typed as the app's language writes it: TT.MM.JJJJ in German, DD/MM/YYYY
  in British English.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger no longer pulls an `ExpressiveReorderableListView` out of its place. In a box of its own height the list
  followed the finger and stayed where it was let go; there it scrolls now when its rows don't fit.
- The menu of an `ExpressiveSplitButton` opens and closes with the movement of an `ExpressiveMenu`. It came and went at
  once.
- No two slices of an `ExpressivePieChart` or parts of an `ExpressiveMeter` have the same colour, or nearly, in any
  scheme. In a quiet one all five could be nearly the same brown. One that is like another is darker or lighter now,
  also when there are more than the scheme has colours. It needs ui_core 3.24.0.
- The arrow keys and Enter choose in the menu of a text field that the Menu key opened, and the entry they are at has the
  focus ring.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- An `ExpressiveTooltip` stays while the mouse is on it, so its text can be read and a rich one used, and Escape closes
  it wherever the focus is. A plain one lets a click through to what is under it, and a button there shows its own
  tooltip in its place.
- A loading indicator, a progress bar or ring without a value and a skeleton rest while they are out of sight, which
  saves battery: scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where
  they would be.
- TalkBack says whether a button that opens something is open, and can open and close it.
- A screen reader says whether an `ExpressiveMenu` or an `ExpressivePopover` is open, on the button that opens it.
- The icon that an `ExpressiveMedia` shows in place of a small picture stands in the middle. It was two pixels too high.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- `showExpressiveTimePicker` lets go of its controller when the page goes away while the dialog is open. It kept it in
  memory.
- In another language than English, a screen reader says what a star of a rating does, as "Mit 3 von 5 bewerten". It
  said the same as for the rating, "3 von 5".

## 5.7.0

### Added

- `RawStatGroup`: put it round `ExpressiveStat`s that are beside each other, and their numbers have the same size.
- The skill `material-expressive-ui-screens` has a page on painting a widget of your own in this style, such as a chart
  or a dial.
- The package exports `RawTimeOfDay` now, so you don't have to import ui_core for it.

### Changed

- The first visit to an app in a browser has shorter pauses.

### Fixed

- Making the content of an `ExpressiveScaffold` shorter while the page was still scrolling threw "Build scheduled during
  frame." in a debug build, under a large app bar that stays.
- An `ExpressiveMultiSelect` is as high as an `ExpressiveTextField` with one line of chips: 56, or 48 with compact
  density. It was 8 px higher.
- At 200 % text size an `ExpressiveInputGroup` and an `ExpressiveMultiSelect` grow as an `ExpressiveTextField` does, to
  80. They stayed 56.
- In a browser the bottom of the "g" in "60 kg" was cut off in an `ExpressiveRulerPicker`.
- The gap round a picked point or cell in an area chart, a scatter chart and a heatmap had the page's colour, also on a
  card. Now it shows what is behind the chart.

## 5.6.3

### Fixed

- In an `ExpressiveBoard` the focus ring round a column's first card is whole; the cards' list cut a pixel of it. The
  place that opens for a card has the card's shape, also where a style gives it one.
- The focus ring keeps its distance along a cut corner, as it does round a round one.
- In a low window what an `ExpressiveDateTimePicker` opens stays whole, over its field where it has to. It shrank and
  scrolled, and Cancel and OK were cut off.
- A tap on an iPhone's status bar leads the page, or what is in an open sheet, to its top, as in the phone's own apps.
- The line a `listTileTheme` gives its rows is no longer drawn round an `ExpressiveSwitchRow`, `ExpressiveCheckboxRow` or
  `ExpressiveRadioRow` whose `contentPadding` is zero at a side: it touched the words and the switch. A row's own
  `style` still draws one.
- The weekdays over a month are the language's own one-letter names. In Chinese all seven read 周.

## 5.6.2

### Fixed

- A `listTileTheme` that fills the chosen rows of a list no longer fills every row whose switch or checkbox is on. Those
  are settings, not choices; a radio's row is one and keeps the fill. A row's own `style` still sees
  `WidgetState.selected`.
- A tooltip goes as a menu, a dialog or another page opens over its page, also when a screen reader pressed the button. A
  persistent one stays.
- With less motion a page fades in its place, within 100 ms, and the one under it stands still. With an iPhone's Reduce
  Motion both still slid.

## 5.6.1

### Added

- A skill for coding agents, `material-expressive-ui-screens`: which part to use for what, their names and parameters,
  what makes a screen Material 3 Expressive, and a checklist. `dart run skills@ get --skill
  material-expressive-ui-screens` puts it in your app.

### Fixed

- The knob of `ExpressiveSlideToConfirm`, held at the end, stays clear of the round track: its corners stood on the
  track's edge.
- `package:material_expressive_ui/material_expressive_ui.dart` exports ui_core's `RawCornerScale`, `RawPlatformScope`
  and `RawTextField`, which the README and the docs tell a page to use. It had to import ui_core for them.

## 5.6.0

### Added

- `namedRanges` on `ExpressiveDateRangePicker`, `showExpressiveDateRangePicker` and `ExpressiveCalendar.range`: ranges
  to choose by their names, "Last 7 days" or "This month", each a `RawNamedDateRange`. One press chooses both days,
  and the one with the days chosen is marked. They stand beside the calendar, and on a phone in a row over it.

### Fixed

- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- `ExpressiveCalendar` with two months shows them side by side where there is room. They stood one under the other
  however wide it was.
- A screen reader hears a control's name once where its tooltip says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A screen reader comes to the button of an `ExpressiveFabMenu` with a scrim inside an `ExpressiveTour`, or inside
  anything else that puts something over its page. It passed it by.
- An `ExpressiveTable` leaves out no cell that is a widget: a screen reader hears it under its column's name, a button in
  it can be reached, and on a narrow page all of them show. There only the first one did.
- A screen reader hears a row of a narrow `ExpressiveTable` once. It heard it twice.
- The words of `ExpressiveSlideToConfirm` and `ExpressiveHoldToConfirm` stand on the middle, as every button's do. They
  stood a little above it.
- A `ExpressiveTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone,
  at once.

## 5.5.0

### Added

- `ExpressiveSlideToConfirm` and `ExpressiveHoldToConfirm`, for a step that should not happen by accident. `onConfirm`
  may take its time and may fail: the part shows both.
- `ExpressiveMentions` round a text field: people after @, commands after /, each one piece of the text.
- `ExpressiveThumbnail` and `showExpressiveImageViewer`: a picture opens out of its small one. Page to the next, zoom
  in, or pull it away to close it.
- `ExpressiveBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `ExpressiveThemeData` takes a style for each of these four: `confirmTheme`, `mentionsTheme`, `imageViewerTheme` and
  `boardTheme`.
- `suggestion` on `ExpressiveTextField` and `ExpressiveTextArea`: how the text could go on, quieter than what is typed.
- `ExpressiveDataTable.detailBuilder`: rows that open to show more under them.
- `ExpressiveMeter.parts`: a meter of several parts, each in a colour of its own, picked by a pointer, a tap or the
  arrow keys.

### Changed

- The fifth part of a donut has a colour of its own, `inverseSurface`; it had the first part's.
- The documentation calls this design system Material 3 Expressive now. The package and its classes keep their names.

### Fixed

- A control keeps the state of what is inside it when it gets or loses the keyboard focus.
- A data table's words go on to the next line in large text and its numbers and headings stay whole; they were cut after
  a few letters.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A date typed into a picker may be in the reader's own digits, which are written as 0 to 9. They were dropped.
- `ExpressiveScaffold` stands over a phone's keyboard with its footer, so a field at the foot of the page stays in
  sight. An app that padded the page for the keyboard itself has the room twice until it takes that out.

## 5.4.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `ExpressiveSwap` (a word or an icon changes
  where it stands and its width follows), `ExpressiveAnimatedRows` (rows come, go and move over),
  `ExpressiveArrivingText` (text that arrives in pieces, without moving what is already there), `ExpressiveFollowEnd` (a
  list that stays at its newest row until the reader scrolls away, with a way back), `ExpressiveWorkMark` (waiting,
  working, needs you, paused, done, failed), `ExpressiveCodeBlock` (lines with numbers, additions, removals and copying)
  and `ExpressiveSoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed again
  midway without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the theme.
- The package includes Roboto Mono, a fixed-width typeface, for `ExpressiveCodeBlock`. On the web, Flutter has none of
  its own. Your app's own still wins, in the theme or on the block.

### Fixed

- The days over the calendar of `ExpressiveDatePicker` and `ExpressiveDateRangePicker` stand in the language's own
  order outside English: "2026年9月7日" in Chinese. They were written day first in every language.

## 5.3.0

### Added

- `ExpressiveThemeData.radioRowTheme`: the radio inside an `ExpressiveRadioRow`, over `radioTheme`, for a chosen row an
  app fills in the radio's own colour. Without it the radio in a row looks as it does alone.

### Fixed

- `ExpressiveNavigationDrawer`, beside a page or raised over it, always leaves a phone at least 56 of the page, to
  press on. Long labels, or larger text, made it as wide as the phone. An expanded `ExpressiveNavigationRail` does the
  same.
- The on-screen keyboard no longer covers part of a sheet, a side sheet or a popover. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog or a side sheet scroll
  together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- A destination's `iconColor` (`navigationItemTheme`, `ExpressiveNavItem.style`) colours its icon. It was named among
  the settings a destination reads and did nothing.
- In the example's Monochrome preset the chosen item can be seen: its icon in the navigation bar and the rail was a pale
  grey on grey in dark mode, and the radio of a chosen row was the row's own colour.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `ExpressiveSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.

## 5.2.6

- The date, date range and time dialogs show everything on phones narrower than 384: the seven days share the width, and
  the hour, the minute and the dial give way to AM and PM. They scrolled sideways: at 375 wide the Saturdays were out of
  view, at 360 part of the Fridays and of AM and PM too. A picker in a box that narrow does the same.
- The date range dialog's title stands as far under the dialog's edge as the date dialog's. It almost touched the edge.
- On a phone on its side the title and the date stand beside the calendar, and the title and the hour and minute beside
  the dial, as in Material's own dialogs: the whole month and the whole dial show at once. One week of the month showed,
  and five of the dial's numbers. Turning the phone keeps the month shown and a date half typed.
- A time typed on a phone on its side stands over the on-screen keyboard, Cancel and OK beside it. The dialog left the
  digits no room.
- `ExpressiveListTile`: a trailing part stands under the words, whole, where it leaves the title no room for its longest
  word: a long e-mail address on a phone, or a shorter value at a large text size. The title broke inside its word
  beside it. A row with room for both looks as it did. Asks for ui_core ^3.12.0.

## 5.2.5

- `ExpressiveScaffold` keeps its body as its `footer`, `bottomNav` or `floating` button comes or goes. The page was
  built anew: it jumped to its top, a field lost the keyboard, and tabs jumped to the tab chosen instead of sliding to
  it.

## 5.2.4

- A screen reader hears `ExpressiveInputGroup`'s name before the words of its add-ons. In a labelled
  `ExpressiveFormField` it read the unit first ("h, Budget").

## 5.2.3

- `ExpressiveBreadcrumb`: a trail that fits stands at the start of its space. It scrolls from its end so a trail too
  wide keeps the current page in view, and that pushed a narrow trail to the end of its space.
- `ExpressiveDialog`: a dialog without actions ends its content on its own 24 padding. The 24 gap that stands above
  actions no longer adds a blank band under the content.
- `ExpressiveListTile.toggleable` with an `ExpressiveSwitch.mark` at its end is heard as a switch, on or off, as
  `ExpressiveSwitchRow` is. `ExpressiveListSection`'s docs say a control row draws no segment: in a segmented section a
  setting is a toggleable item with the control's mark at its end.
- `ExpressiveFileUpload`: while files are over it, the browse key takes the primary fill; its tonal container all but
  vanished into the drag's primary container.
- `ExpressiveMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.2.2

- An `ExpressiveSelect` or `ExpressiveCombobox` in a popover (a filter popover's select), or any
  `ExpressiveMenu` there, leaves the popover open under its menu, and the choice holds. Picking an option closed the
  popover. Asks for ui_core ^3.8.0.
- A screen reader can open an `ExpressiveSelect`'s menu, or an `ExpressiveDockedDatePicker`'s calendar, from its
  labelled node: the node takes a tap, which opens it as a tap on the field does. It had only the focus action, so a
  reader opened it by tapping at its place.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents. `ExpressiveAvatar.initialsOf` takes an optional `locale` for it. Asks for ui_core ^3.7.0.
- `ExpressiveLocalizations` carries the words Expressive's parts still said in English: a calendar's weekday heads
  (`weekdayName`), a chart's band and paired series (`chartBand`, `chartSeries`, `chartSeriesEmpty`) and an amount
  that was another (`amountWas`). With none of the app's, another language hears its short weekday names and a band's
  range in ui_core's words. A docked date field in a language other than English prints that language's short date
  even where it is written as English's (Filipino), not the English month.
- With no Expressive words of the app's (`ExpressiveLocalizations.delegate` or none), another language hears ui_core's
  words for more of Expressive's own: a drag handle, a toast's Dismiss, Try again, a chat bubble's status and sender,
  Remove, a step's and a page's place and a select-all box. An app's own words still win; English is unchanged.
- A message that was not sent has one "Try again" for a screen reader, the message's own button, on every platform. On
  the web there was none.
- On the web a screen reader gets a button for what it could not do there: a swipe row's actions, dismissing a row by a
  swipe (Delete), and folding an expanded sheet back to its partial height.
- `expressiveLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.
- An `ExpressiveCalendar`'s month that is too long for its line at large text grows the header: at 200% text on a phone
  "septiembre de 2026" lost its year behind the weekdays.

## 5.2.0

- New `ExpressiveAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up
  and Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `ExpressiveDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader
  hears its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `ExpressiveFieldset` and `ExpressiveCheckboxGroup<T>`: controls that answer one question share one legend, one
  note and one error, and a screen reader hears the legend as the group's name and the group invalid while it has an
  error. With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- `ExpressiveFloatingToolbar` and `ExpressiveDockedToolbar` are one Tab stop, built on ui_core's `RawToolbar`: Tab
  lands on the control used last and the next Tab leaves, Left and Right (mirrored right to left) move between the
  controls, Home and End go to the ends. Before, Tab stopped on every control.
- An open `ExpressiveDisclosure`'s answer container spans the heading's width. Before, it shrank to its words.
- The lines of an `ExpressiveCheckboxGroup` take a list item's 16 dp padding: the state layer and the focus ring reach
  16 past the box and the words on each side, the box staying on the column's keyline. The box touched the state layer's
  start.
- `ExpressiveStat` is built on ui_core's `RawStat` and takes `unit`, `change`, `increaseIsPositive`,
  `footnote`, `history` and `historySummary`. A screen reader now hears the label as the node's name and the
  figure with its change and supporting line as its value (before, one merged label).
- `ExpressiveStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- `ExpressiveMessageBubble` takes `semanticText`, `time` and `onRetry`. With `semanticText` it is built on
  ui_core's `RawChatMessage`: one sentence per message (who, the words, the time, what became of it) and Try again
  as an action when it was not sent. Without it, it reads as before.
- New `ExpressiveGauge`: a reading as Material 3 draws a circular indicator: a thick round-capped arc, the reading in
  the primary along the track with a 4 dp gap, the figure in the middle. `low`, `high` and `optimum` split the scale
  into zones as an HTML meter's do, and `valueFormat` writes the reading and the scale's ends with their unit (else a
  whole percentage of the scale). A screen reader hears one node: `semanticLabel` (else `label`) and the reading.
  Built on ui_core's `RawGauge`.
- New `ExpressiveHeatmap`: a grid of values as rounded squares in a tonal ramp of the primary; the picked cell
  outlined in the on-surface, its value in a rich tooltip. A mouse shows the cell under it, a tap holds one, a finger
  scrubs along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends (with
  Control or Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about the
  data, or the picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own cell.
  Built on ui_core's `RawHeatmap`.
- New `ExpressiveScatterChart`: points against two scales as circles, squares and triangles in each series' colour;
  the picked one in full colour and larger, its values in a rich tooltip. Each series has its own mark as well as its
  own ink. A mouse shows the nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left and Right step
  through a series' points and Up and Down move between series. A screen reader hears `semanticLabel` and a sentence
  about the data, or the picked point, and Show data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `ExpressiveRulerPicker`: a value picked on a ruler, rounded stops, the value over the scale in the emphasized
  headline and the slider's handle in the primary over the middle. A drag moves the scale and a fling coasts onto a
  step. It is one Tab stop: the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home
  and End go to the ends, and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `ExpressiveDialPicker`: a value picked round the gauge's track, as `ExpressiveGauge` reads one, the track in the
  primary up to the value and the slider's handle across it at the value, narrower while held. A press or a drag points
  it at the pointer; the arrows, Page Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on
  ui_core's `RawDialPicker`.
- New `ExpressiveDateTimePicker`: a day and a time typed in one outlined field (M3's date input and time input in one
  frame), the figure the keys are on in `primaryContainer`; the calendar button docks the month and the time under the
  field. Each figure is a stop the arrows step and digits type; OK sets the day and the time at once, Cancel or Escape
  leaves the value as it was. Built on ui_core's `RawDateTimeField` and `RawDateTimePicker`. Where the day and the
  time do not fit on one line (large text, a narrow phone), the time goes under the day, and a day wider than the
  field breaks after a separator.
- New `ExpressiveTour` and `ExpressiveTourStep`: a short look round a screen, one part at a time. The page dims but
  for the part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last
  step) and Skip; it goes above a part at the foot of the screen. The card is Material 3's popover surface, Next a
  filled button and Back and Skip text buttons. Next takes the focus, Tab stays in the card, Escape skips, and the
  focus goes back where it was when the tour ends; a screen reader hears the card as a dialog named by its title and
  step ("Search, Step 1 of 3") and nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's
  `RawTour`; `RawPopoverSide` is exported with the parts.
- `ExpressiveScatterChart` and `ExpressiveHeatmap` name as many ticks, columns and rows as fit with space between
  them, evenly, at any text size and in either reading direction, and a long series name takes a second line in the
  key.
- The names under an area, bar or line chart thin out evenly where they don't all fit, the highlighted one always
  kept, and a paired chart's scale names every second value at large text; they stood over each other.
- `ExpressiveBadge.count` writes its count in the reader's digits (١٢ in Arabic).
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- A chart's own figures (its value axis, its tooltip, its table and what a screen reader hears) stand in the reader's
  digits and separators; `ExpressiveChartAxis.format` takes the reader's `RawWidgetsLocalizations` to write them. A
  line at its peak stays inside the chart.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's lit row, a FAB menu's item, a
  carousel's hovered page and the split button's menu.
- `ExpressiveRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no
  two numbers meet, and draws each one whole.
- The label in an `ExpressiveGauge` and an `ExpressiveDialPicker` keeps its own size however long it is: it wraps onto
  a second line or ends in an ellipsis, and the two ends of the scale are written at one size.

- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- An `ExpressiveTabBar` that scrolls centres its selected tab again in a window made narrower or wider.
- The search bar and the split button grow with the reader's text, as the other controls do. They kept close to their
  own height while the text doubled, so at 200% the search bar cut the dots of an Arabic hint. Both halves of a split
  button stay one height, and at the normal text size each is as tall as it was.
- Each step of an `ExpressiveTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of an `ExpressiveRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- A control inside an `ExpressiveFormField` in error shows it: a checkbox's box and a radio's ring take the error
  colour, a text field, select, docked date picker, input group, multi-select, code input and file input draw their
  own error, a number field's number and circles take the error colours, and a date or time picker's chosen date or
  time does. Each is heard as invalid. Before, only the field's label and message showed the error.
- Parts that take a value and had no error of their own now take one: `ExpressiveRadio.isError`, and `errorText`
  on `ExpressiveRadioGroup`, `ExpressiveNumberField`, `ExpressiveDatePicker`, `ExpressiveDateRangePicker`,
  `ExpressiveDockedDatePicker` and `ExpressiveTimePicker`. The message sits under the part as a form field writes
  it, the part draws the error and a screen reader hears it as invalid, with the message as its hint.
- An `ExpressiveCheckbox` with `isError` is heard as invalid; it was only drawn in the error colour.
- An `ExpressiveTimePicker` with no `layout` of its own, in a landscape window, sets its dial beside the time fields
  only when the box it is given holds both; in a narrower box the dial stands under them, as in portrait. It was set
  beside them whatever the box and panned, so a narrow column cut the dial, and in a right-to-left app the cut hid the
  chosen hour.

## 5.0.2

- A segment's label stays on one line while `ExpressiveSegmentedButton` or a connected `ExpressiveButtonGroup`
  settles after a press. The press spring's rebound narrowed the pressed segment under its label's width, so the
  label wrapped and the group stood twice as tall for a few frames.
- An `ExpressivePageDots` that takes taps answers the pointer and the keyboard. The dot under the pointer wears
  the hover state layer, deeper while held; Tab stops on the dots with the focus ring round them, and the arrow keys
  step a page (Home and End go to the ends). On the web the dots were already a Tab stop, one that showed nothing.
- An `ExpressiveScrollField` shows the focus its first Tab brings, and an `ExpressiveTooltip` opens for it,
  whatever came before. After a pointer's press on a page since left, on a page with no other control, each missed
  the key that brought the focus: the wheel drew no ring and the tooltip stayed shut until the next key.

## 5.0.1

- `ExpressiveSearchField`'s input is a node of its own for a screen reader inside a box an app labels, named by
  its own words. The box's node took it in, with the box's words as its name.

## 5.0.0

Material Expressive stands on ui_core and material_color_utilities alone: no material_ui or cupertino_ui in the
package, and none of their words under its parts. Its ripple, its iOS page slide and Android's predictive back are
Material's and Cupertino's own code, copied into the look. Every name deprecated in 4.x is gone; `dart fix --apply` on
4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on material_expressive_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take
`material_expressive_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** material_expressive_ui depends on ui_core and material_color_utilities alone. An
  app that uses Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`ExpressiveApp` and `ExpressiveTheme` no longer install Material's and Cupertino's words.** Expressive's parts
  need none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  ExpressiveApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const BooksPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
  `expressiveWithPlatformWords` (in `material_expressive_parts.dart`), which gave them, is gone with them. With them
  goes the English and left-to-right a host outside any app got from them: an `ExpressiveHost` goes under an app (a
  `WidgetsApp` or `ExpressiveApp`), or under a `Directionality` and `Localizations` of your own, for its snackbars
  and its parts' direction.
- **The `platform` of `ExpressiveApp` and `ExpressiveHost` is ui_core's `RawPlatformScope`.** Given one, the app or
  the host puts it in force below it, and Expressive's platform behaviour follows it: a page's motion and back gesture,
  a sheet's swipe, a ripple, the scrolling, and now a text field's handles, lens and menu too (4.x gave those the
  device's). Without one, the platform above it, else the device's. Parts outside a host no longer read the scroll
  behaviour's platform, which a `MaterialApp`'s `ThemeData(platform:)` set: a preview that set it gives the host its
  `platform` instead. Gestures (scroll physics, a drag's slop) stay the device's.
- **`expressivePageTransitions` holds none of Material's or Cupertino's builders.** It is the same map of widgets-level
  `PageTransitionsBuilder`s. On Android a `MaterialPageRoute` under it now pushes with the look's fade-forwards (96dp
  of travel, what an `ExpressivePage` plays), with Android's predictive back as before; 4.x's entry was Material's
  predictive back builder, whose push was Flutter's fade-forwards (a quarter of the screen). On iOS it is the Cupertino
  slide with ui_core's edge swipe; elsewhere the look's fade-forwards, as before.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each): `ExpressiveMenu.wordsStart`
  (`textStart`), and in `material_expressive_parts.dart` `expressiveContextMenu`
  (`ExpressiveTextContextMenu.editable`).

### Also in 5.0.0

- The ripple (Material's `InkResponse`, `InkRipple` and `InkSparkle` with its shader), iOS's page slide
  (`CupertinoPageTransition`) and Android's predictive back (Material's shared element transition) are Flutter's code in
  the look, under Flutter's license (`LICENSE` carries its notice), drawn as before. A pressable's ripple draws on an ink
  layer of its own, where it stood in a transparent `Material`.
- `ExpressiveThemeData.from` builds its scheme with material_color_utilities, as Material's `ColorScheme.fromSeed`
  does: the same colours from the same seed.
- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages; `ExpressiveApp` lists ui_core's delegates where it listed Material's.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The first tap into a filled field places the caret, as Material's does; in a phone's browser it selected all the
  text.

## 4.1.0

Plain names, plain docs, a tidier runtime, less Material. Nothing breaks: every old name still works, marked deprecated,
and `dart fix --apply` moves your code to the new one.

- **Renamed** (the old name is deprecated): `ExpressiveMenu.wordsStart` is `textStart`.
- **Deprecated:** in `material_expressive_parts.dart`, `expressiveContextMenu` is `ExpressiveTextContextMenu.editable`
  (`dart fix` moves it). Going in 5.0: `expressiveWithPlatformWords`: the look's parts no longer read Material's or
  Cupertino's words. Until 5.0 the theme still gives them to your own Material or Cupertino widgets; from 5.0 those take
  flutter_localizations' delegates.
- Buttons, chips and the other pressables, the slider's handle, the scroll field and the tooltip show the keyboard's
  focus as ui_core's parts do (`RawFocusShown`): after a key, not after a click, and a mouse that connects before any
  input no longer keeps the ring away.
- The API docs use plain Flutter words: text, space, action, highlighted, light and dark mode.
- **Text fields on ui_core.** `ExpressiveTextField` and the fields built on it (search bar, selects, date and time
  inputs) stand on ui_core's `RawTextField`, with Expressive's own copy and paste menu (`ExpressiveTextContextMenu`),
  selection handles (`ExpressiveTextSelectionControls`) and lens (`ExpressiveTextMagnifier`), drawn as Material 3 draws
  them. The menu is Expressive's on every platform: on iOS and macOS it was Cupertino's, and the iOS system menu is no
  longer used. On a phone it is one line that pages what doesn't fit, turned by a chevron at either end, where
  Material's opened a list. The text, the caret and the box are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Expressive.** `ExpressiveHost` and `ExpressiveMediaTheme` no longer put a Material `Theme` under
  the app: a field's caret and selection take the theme's colours from `DefaultSelectionStyle`, and the parts' words
  (back, close, search, dismiss, the drawer's, the sheet's and a pop-up menu's names, and the pickers' titles,
  modes and fields that Material's pickers say too) come from ui_core's `RawWidgetsLocalizations`. An
  app's own Material widgets under the host draw in Material's default colours, no longer the Expressive scheme; an app
  on `MaterialApp` whose `MaterialPageRoute`s should move as Expressive's pages do gives its `ThemeData` a
  `PageTransitionsTheme(builders: expressivePageTransitions)`.
- **Scrolling.** `ExpressiveApp` scrolls as Material does, on the host's platform, with no Material theme: a stretch
  past the end on Android, a scrollbar on a desktop in the theme's `onSurface`.
- **Platforms.** A page's motion and back swipe, a sheet's swipe and a ripple follow the host's platform
  (`ExpressiveHost.platform`, else the app's scrolling platform, which a `MaterialApp`'s theme sets), as before. A text
  field's gestures, handles and lens follow the device's platform, as ui_core's `RawTextField` does.
- **`ExpressiveApp` and `ExpressiveTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app
  gives none, they give an app's own Material or Cupertino widgets Material's and Cupertino's words, in the app's
  language where material_ui and cupertino_ui translate it. 5.0 stops giving them: an app that uses Material or
  Cupertino widgets adds their delegates itself.
- **Dependencies.** material_expressive_ui depends on ui_core ^3.2.0, material_color_utilities, material_ui and
  cupertino_ui. material_ui stays for `ExpressiveThemeData.from`'s seed scheme (Material's `ColorScheme.fromSeed`),
  `expressivePageTransitions` (a map of Material `PageTransitionsBuilder`s), the ripple, and the words the app and the theme give until 5.0; cupertino_ui for the iOS page transition
  and back swipe and those words.

## 4.0.0

Material Expressive on ui_core alone, in plain Flutter terms: pictures from an `ImageProvider`, themes built in
Dart, and nothing of the preview, the shell, the inventory or the layout review in the package.

A snackbar now stands above an `ExpressiveScaffold`'s floating button, as Material's `Scaffold` raises one above
its floating action button; it used to cover the button.

An app needs no `await expressiveLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app
starts, on the web before the first frame. The function stays for widget tests, which draw text in a test font until
they load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes every rename in the table at the end. Then:

- **One import, ui_core only.** The package depends on `ui_core` ^3.1.0 alone. `material_expressive_host.dart` is
  gone: `ExpressiveHost`, `ExpressivePage`, `ExpressivePageRoute`, `ExpressivePageTransitionsBuilder`,
  `ExpressivePredictiveBackRoute`, `ExpressivePredictiveBackTransition`, `expressivePredictiveBackGeometry`,
  `ExpressiveSheetPage`, `ExpressiveFullScreenDialogPage`, `ExpressiveShellInsets` and `ExpressiveChromeMetrics` come
  from `package:material_expressive_ui/material_expressive_ui.dart`.
- **The main library exports the ui_core types the look's API takes** (`RawForm`, `RawGlyph`, `RawMotion`,
  `RawNamedPalette`, `RawShapeScheme`, `RawTapTargetScope`, `RawThemeExtensions`, `RawTypeface` and their kin), not
  all of ui_core. For another `Raw*` name, add `ui_core` to your dependencies and import it. A copied component
  imports `material_expressive_parts.dart`, which exports all of ui_core and the token tables the components read.
- **Pictures from an `ImageProvider`.** `ExpressiveMedia`, `ExpressiveMedia.shaped` and `ExpressiveAvatar` take
  `image:` (an `AssetImage` or `NetworkImage`, say), and `placeholder:` stands in while it loads, when it fails or
  when it is null. `slotId:` and `MediaSlotImage` are gone.
- **Themes are built in Dart.** `ExpressiveThemeSpec`, `ExpressiveThemeData.fromBaked` and `forApp`, the
  `ExpressiveBaked*` types, `ExpressiveCustomColors`, `ExpressiveCustomColorSet`, `ExpressiveStatusColors.fromMap`,
  `expressiveComposeDefaultShapes` and the `expressiveResolve*`, `expressiveColorsFromArgb`,
  `expressiveBakedAtContrast`, `expressiveSpringTokenOf` and `expressiveIsSpatialKey` functions are gone: start from
  `ExpressiveThemeData.baseline` or `ExpressiveThemeData.from(seed:)` and change it with `copyWith`.
  `ExpressiveCustomColor` takes `Color`s instead of ints, and `expressiveFontPackage` is a non-null `String`.
- **Showcase and review helpers are gone.** `ExpressiveHeroMoment`, `ExpressiveHeroMomentScope`,
  `ExpressiveExpression` and the theme's `expression`, the `isHero` getters of the button, icon button and split
  button sizes, `ExpressiveFabMenu.countOn` and `ExpressivePressable(markFace:)` drew nothing an app sees. The
  illustration colours `ExpressiveArtwork` and `ExpressiveArtworkScheme` served only the gallery's drawings.
- **`ExpressivePreview`, `ExpressiveShellScaffold`, `ExpressiveShellAction`, `ExpressiveNavigationMode`,
  `ExpressiveInventoryGallery` and `expressiveInventory` are gone.** An app's navigation is `ExpressiveAppShell`; the
  preview and the component checklist have no replacement.
- **A page on media.** `ExpressiveScaffold` no longer reads the shell's media state: wrap a page that stands on media
  (a feed's root, a player) in `ExpressiveMediaTheme`, which draws it, its app bar and its back arrow in the host's dark
  theme.

| 3.x | 4.0.0 |
|---|---|
| `ExpressiveFace`, `ExpressiveAvatarGroup(faces:)` | `ExpressiveAvatarGroupMember`, `ExpressiveAvatarGroup(members:)` |
| `ExpressiveMediaGround` | `ExpressiveMediaTheme` |
| `ExpressiveSplashScreenGround` | `ExpressiveSplashScreenBackground` |
| `ExpressiveSplashScreenMark` `ground`, `groundColor` | `background`, `backgroundColor` |
| `ExpressiveGroupRadioFace`, `ExpressiveGroupRadio.face` | `ExpressiveGroupRadioBuilder`, `ExpressiveGroupRadio.builder` |
| `ExpressiveDestinationFaces` | `ExpressiveDestinationStyle` |
| `ExpressiveShellFace` | `ExpressiveShellDestination` |
| `ExpressiveSqueezeFloorScope`, `ExpressiveSqueezeFloor`, `expressiveSqueezeFloorOf` | `ExpressiveSqueezeLimitScope`, `ExpressiveSqueezeLimit`, `expressiveSqueezeLimitOf` |
| `ExpressiveStateFace` | `ExpressiveStateContainer` |
| `expressiveFaceLabel`, `expressiveFaceBounds` | `expressiveCapLabel`, `expressiveStyleBounds` |
| `expressiveSlotText`, `expressiveTextSlot`, `expressiveIconSlot`, `expressivePlainIconSlot` | `expressiveChildText`, `expressiveTextChild`, `expressiveIconChild`, `expressivePlainIconChild` |
| `ExpressiveValueStart.valueFace` | `valueField` |
| `ExpressivePressable(inkRect:)` | `rippleRect` |
| `ExpressiveMinimumInteractiveSize.floorAt` | `minimumSizeAt` |
| `ExpressiveFocusRingBox(faceHeight:)` | `containerHeight` |
| `ExpressivePartStyle.slots` | `layered` |
| `ExpressiveDensity.width(floor:)`, `height(floor:)` | `minimum:` |
| `DisplayFormat` | `ExpressiveDisplayFormat` |
| `ShapeTokens` | `ExpressiveShapeTokens` |
| `withPlatformWords` | `expressiveWithPlatformWords` |
| `predictiveBackGeometry` | `expressivePredictiveBackGeometry` |
| `insetOuterWidth`, `insetInnerInset`, `insetInnerWidth` | `expressiveInsetRingOuterWidth`, `expressiveInsetRingInnerInset`, `expressiveInsetRingInnerWidth` |

### Also in 4.0.0

- `ExpressiveHost(platform:)` and `ExpressiveApp(platform:)` take the `TargetPlatform` whose behaviour the app
  follows; null follows the device's.
- `ExpressiveTextField`'s doc says what a `Form` does with it: with a `validator`, `onSaved` or
  `autovalidateMode` it is one of the Form's fields; without them the Form passes it by.
- The docs use plain Flutter words, and the README is rewritten. The example is three apps: `lib/main.dart`, the
  smallest; `lib/shelf.dart`, the reading list in the pictures; `lib/gallery.dart`, every part.

## 3.0.0

- On ui_core 3: the shared types come from ui_core 3.0.0, and the imports an app changes are listed in that release.

## 2.2.0

- Pinned to Compose material3 1.5.0 stable; touch targets are 48 by 48; Reduce Motion cuts motion.
- A drag handle shows Compose's state layer, a combobox with no match closes its menu, and the inset focus ring
  matches Compose's.

## 2.1.1

- A slider's and a switch's cursor follow their state on every platform, and drags hold their cursor.

## 2.1.0

- Every part reads every style property it draws; circles take corners; a plain side keeps the error colour and fades
  when disabled.
- Presets stand apart from palettes, and helpers for an app's own parts come with the parts library.

## 2.0.0

- Widgets in every child position, fields as Flutter's, a theme for every part and a `style` on every part.
- Material's colour options, chart colours on the theme, `ExpressiveApp`, and Baseline in the package.
- Breaking: ui_core 2.0's shared types and Flutter's style property names; `dart fix --apply` makes the renames.

## 0.10.0

- One import draws an app: the main library re-exports `package:flutter/widgets.dart`.
- The host and parts libraries follow semver with the main library; needs ui_core 0.9.0.

## 0.9.1

- On a tablet and a desktop, `ExpressiveScaffold`'s `footer` stands at the start of the page's column, as wide as
  its keys; `ExpressiveHost.density` sets how tight the controls stand.

## 0.9.0

- Shapes an app can change within Expressive's ranges, and a part's own corners through a style's `corners`.
- Expanded buttons, button groups and segmented buttons fill their column at every width; needs ui_core 0.8.7.

## 0.8.0

- New `ExpressiveAppShell` on ui_core's adaptive shell, and `ExpressiveThemeData.palettes` as `RawNamedPalette`s.
- Breaking: `ExpressiveNavItem.fromTab` and `expressiveContrastRatio` are gone; selects take their column's width.

## 0.7.1

- `ExpressiveTextTheme.fontFamilyFallback` names the families that draw scripts the bundled typefaces lack.

## 0.7.0

- Breaking: touch targets follow ui_core's minimum, and `ExpressiveMinimumInteractiveSize.size` is nullable.
- Chips and tags wrap in ui_core's layout; a sixth preset, Tide.

## 0.6.2

- The time pickers write their figures in the app's digits; needs ui_core 0.6.1.

## 0.6.1

- `ExpressiveHost` comes from the main library; the date and time pickers speak the app's language.

## 0.6.0

- Needs ui_core 0.6.0, whose remaining `Design*` names take `Raw*` names; `dart fix --apply` renames them.

## 0.5.0

- Parameters take Flutter's names (`labelText`, `hintText`, `helperText`, `errorText`, `theme`, `darkTheme`);
  `dart fix --apply` makes the renames. Needs ui_core 0.5.1.

## 0.4.1

- `ExpressiveMenuBarEntry` takes a destructive flag; field menus take Compose's exposed dropdown shape and keep their
  focus while open. Needs ui_core 0.4.1.

## 0.4.0

- Needs ui_core 0.4.0 and Flutter 3.47; ui_core's types take `Raw*` names, and `dart fix --apply` renames them.
- Radio groups, one-choice segmented buttons and toggle groups use Flutter's radio semantics.

## 0.3.4

- Radio rows and single-choice segments select with all four arrow keys, one Tab stop per group.

## 0.3.3

- A radio group is one Tab stop, as Flutter's `RadioGroup`; text fields take `decorate`; pickers speak the app's
  language and digits.

## 0.3.2

- A select no longer rebuilds every frame after its window widens past 600 px.

## 0.3.1

- Switches keep Material's 52 × 32 dp track; menus light one row at a time; keyboard users reach every control.

## 0.3.0

- Breaking: `ExpressiveWindowSizeClass` is gone (use ui_core's); dialogs raise ui_core's dialog route; multi-selects
  search.

## 0.2.1

- Reduce Motion includes iOS's; counted words take their plural form.

## 0.2.0

- Fields, sheets and menus no longer crash in languages other than English; every preset comes at standard and high
  contrast.
- Breaking: `ExpressiveComponentThemeData.merge` keeps its own values and fills the rest from the other style.

## 0.1.1

- Sliders, text fields, time pickers, page dots and chips show the right mouse cursor.

## 0.1.0

- First release: an independent Flutter implementation of Material 3 Expressive, ported from Jetpack Compose material3.
