## 1.6.0

### Added

- `NothingDevice` says which device the components are made for: `desktop`, or `mobile` for a phone and a tablet. Set
  `device` on `NothingApp`, on a `NothingHost` or in `NothingThemeData`. `NothingDevice.adaptive(context)` asks the
  device. A `density` still sets the sizes whatever the device is.
- `NothingContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them.
  On a phone a button above the page opens the list.
- `NothingDatePicker`, `NothingDateRangePicker` and `NothingCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `NothingTimeRangePicker` takes a start and an end, such as opening hours, also over midnight. People type the times, or
  choose them on wheels behind the clock button.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a computer the controls no longer change their size as the window gets wider than 900. They have the sizes for a
  computer in a narrow window too. For the larger ones set `device: NothingDevice.mobile`.
- On a computer the words of an empty `NothingTagInput` and of the options under a `NothingCombobox` begin where those
  of a `NothingTextField` do, and all fields are as high as it with large text too.
- On a Mac, VoiceOver reads the value of `NothingStepProgress` and `NothingTimeline` after the name, such as "Payment, done". It
  read the name alone.

## 1.5.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `NothingTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- On a phone held sideways a `NothingNavigationRail` and the side of a `NothingScaffold` keep clear of the notch. It
  lay over the icons.

## 1.4.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `nothing-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `NothingMentions` opens and closes with a movement, as that of a `NothingSelect` does. It was there and
  gone at once.
- A press beside a sheet of `showNothingBottomSheet` or `showNothingActionSheet` in a wide window closes it. It did
  nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- A row that is chosen in a `NothingDataTable` goes straight to its colour, as does everything else that gets a ground
  where it had none. It went through a darker grey.

## 1.3.0

### Fixed

- Enter in a `NothingCombobox` or a `NothingTagInput` chooses an option and leaves the focus in the field, so that you
  can type the next one. The field lost the focus and the keyboard.
- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `NothingCombobox` and of a `NothingTagInput` opens and closes with a movement, as that of a
  `NothingSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 1.2.0

### Added

- A finger or a mouse can push the knob of a `NothingSwitch` to the other side, also in a `NothingListTile.toggle`.
  Letting go past the middle turns it, and so does a quick push. A tap turns it as before.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- Escape in a `NothingSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `NothingSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `NothingSlider` or `NothingRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `NothingNavigationBar` and a `NothingNavigationRail` once, at the selected destination, the arrow keys,
  Home and End move between the destinations, and a screen reader hears tabs with their position, as in a
  `NothingScaffold`. It needs ui_core 3.24.0.

### Deprecated

- `NothingColors.onPick`. No component uses it. It goes in 2.0.

### Fixed

- The options in the lists of `NothingCombobox`, while nothing is chosen, and `NothingTagInput` start where the text in
  the field does. On a phone they were 6 px further in.
- In a `NothingToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before,
  it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in a `NothingTagInput` over 40 x 36 px. It was 28 x 28.
- A `NothingTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a progress bar without a value rest while they are out of sight, which saves battery: scrolled away, in
  a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `NothingCombobox` or a `NothingTagInput` whether its list is open.
- A screen reader says whether a `NothingMenu` or a `NothingPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `NothingGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring past
  its own frame.

## 1.1.0

### Added

- `NothingStatGroup`: put it round `NothingStat`s that are beside each other, and their numbers have the same size.
- The skill `nothing-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawOtpController`, `RawOverlayAnchor`, `RawPopoverAlign`, `RawPopoverSide`, `RawSheetEdge` and
  `RawToastController` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar of every app shell, also one of `ui_core`. In a
  `NothingScaffold` they did so already.
- In a browser, pages scroll more smoothly on a phone, and the first visit to an app has shorter pauses. This doesn't
  change how your app looks.
- On a phone the bottom edge of the window has a soft shade under the floating bar, as in Nothing's own apps, so that
  less of the page shows round the bar.

### Fixed

- The space between the steps of a `NothingBreadcrumb` is even now, also beside a short one.
- The space beside the slashes of a date is even now, also after a day or a month of one digit. A press beside the
  digits goes to the nearest part.
- The number of a step in a `NothingStepProgress` can be read all the time while its circle fills.
- At 200 % text size a `NothingNumberField`, a `NothingDateField`, a `NothingTimeField` and a `NothingTagInput` are as
  high as a `NothingTextField`, 63. They were 56 to 80.

## 1.0.2

### Fixed

- An open list marks one row besides the chosen one: the one under the pointer or the finger, or the one the arrow keys
  are on, which alone has a ring. The chosen row has a tick, the same in a select and in a combobox. A select had a
  heavy dark bar on it and a second grey row.
- In dark mode an open list is lighter than the page, with an edge. It was darker and looked like a hole.
- What opens over a field, a list, a calendar or a clock, leaves the field's name whole.
- A field with neither a line nor a ground of its own has no frame in any state: one inside your own box drew a second
  frame while you wrote in it.
- A button at the end of a field has the ring of focus alone. The field turned black round it too.
- With a finger, one line of words stands in the middle of a field for several that ends in a button. It stood 2.5 too
  low.
- What is at the end of a field for several lines keeps to the last line, a `NothingIconButton` or a widget of your own,
  too, and one line of words has its middle beside it. It stayed at the top, and the words stood 8.5 too high.
- An hour of one figure stands at its colon on a phone too, and a date's parts as close as in a written one.
- The ring of focus is whole and seen on every part: on a chosen row, which is as dark as it was, on a board's first
  card, whose column cut it, round a pie chart, where it lay on the edge, and on pieces side by side, where it lay over
  the next. A slider has it round the handle that moves, a colour picker round its knob, and a picked cell of a heat
  map is the only one in its map to have it.
- In a one-time code that is wrong the box you write in is black. All were red.
- A ring round a square corner is square.
- The ring round a tab is clear of the line under it, and round a table's heading of its name and the line under that.
  It touched them.
- A row under the pointer is darker than its card and than the page. It had the page's colour and seemed to go away.
- A question under the pointer keeps the round corners of its group, and a row of an action sheet stays within the
  sheet's.
- In a theme with smaller corners every part follows them, small pieces too: the chosen row of a short list, a day, a
  tip, a message, a picture. They stayed round in a square theme.
- A letter in place of an icon takes the icon's colour in a button that is on. It was black on black.
- The red cross of failed work is seen in dark mode. It was dim on its grey disc.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 1.0.1

### Fixed

- The words on a part that turns dark when it is chosen, or white in the dark, can be read while it turns: a tree's and a
  list's row, a chip, a day, a page number, a place in a side bar, a toggle, a round button, a tag. For a moment they were
  white on pale grey.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `clearable` on `NothingDateTimePicker`: the calendar has a button that takes the day and the time away.
- `NothingThemeData.lerp`: a theme between two, for an animation from one to the other.
- `NothingColors.dangerText`: the red of words and signs. Without it they take `danger`, as before.

### Fixed

- A style's `side` and `shadows` are drawn round the box of a part, in place of its own line and shadow. They had no
  effect. A calendar, a table, a row and a link have no box and take neither; in a theme a button of words alone does
  not either.
- A style's `foregroundColor` colours the names in `NothingStepProgress`. They kept the look's own colour.
- Red words can be read in the dark: a field's error, a destructive action, a reading that is too high. They were at 3:1
  on a card.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `NothingButton.wide` | `expand` |
| `NothingSegmentedButton.expanded`, `NothingToggleGroup.expanded`, `NothingButtonGroup.expanded` | `expand` |
| `NothingPagination.count` | `pageCount` |
| `NothingStepProgress.current` | `currentStep` |
| `NothingRadioGroup.legendText`, `NothingCheckboxGroup.legendText` | `labelText` |
| `NothingThemeData.stepStyle` | `stepProgressStyle` |
| `NothingThemeData.toggleStyle` | `toggleGroupStyle` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `NothingDensity.comfortable` | `NothingDensity.standard` |
| `NothingStatusView(icon: NothingIcons.folder)` | `icon: const NothingIcon(NothingIcons.folder)`: any widget can be the icon |
| `NothingDateTimePicker.onChanged` with a `DateTime` | with a `DateTime?`: null when the day and the time are cleared |
| `RenderNothingSurface` | not in the library any more: it had no use outside |

## 0.3.1

### Added

- A skill for coding agents, `nothing-ui-screens`: which part to use for what, their names and parameters, what makes
  a screen Nothing OS, and a checklist. `dart run skills@ get --skill nothing-ui-screens` puts it in your app.

### Fixed

- A toast leaves as much room after its action as before its message. It left 10 more.
- New `colors` in `NothingThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:nothing_ui/nothing_ui.dart` exports ui_core's `RawTapTargetScope`, `RawTapTargets` and `RawTypeface`, which
  the README and the docs tell a page to use. It had to import ui_core for them.

## 0.3.0

- `namedRanges` on `NothingCalendar.range` and `NothingDateRangePicker`: ranges to choose by their names, "Last 7
  days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- A screen reader hears a control's name once where its `NothingTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `NothingTagInput` shows its whole hint. It was cut after a few letters.
- A screen reader hears the name of a `NothingSelect.pill` before the choice. It heard the choice alone.
- `NothingWorkMark`: work that waits or is paused has its ring on a card too, where nothing was to be seen of it.
- A `NothingTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast's action stands farther from its words. The two read as one sentence.
- On a phone `NothingCalendar` is as wide as the page. It left room at one side.
- `NothingSegmentedButton` and `NothingToggleGroup` are as high as `NothingStyle.minimumSize` says, so that they can
  stand in a row with buttons and a search field. It was passed over.
- `NothingPopover.align` and `NothingMenu.align`: what opens ends where its button does. At the end of a page it ran past
  the page.
- `NothingTable` stays as wide as its place while its words fit. With little room to spare, its last column was cut.

## 0.2.0

- `NothingSlideToConfirm` and `NothingHoldToConfirm`, for a step that should not happen by accident. The slide's disc
  draws out into a pill, as a thick slider does. `onConfirm` may take its time and may fail: the part shows both.
- `NothingMentions` round a text field: people after @, commands after /, each one piece of the text on a grey of its
  own.
- `NothingThumbnail` and `showNothingImageViewer`: a picture opens out of its small one, on black, with a row of all the
  pictures at the foot. Page to the next, zoom in, or pull it away to close it. A tap hides the words.
- `NothingBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `NothingThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `NothingTextField`: how the text could go on, fainter than what is typed.
- `NothingDataTable.detailBuilder`: rows that open to show more under them.
- `NothingMeter.parts`: a meter of several parts in greys. The one picked takes the accent.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A field at the foot of a page stands over a phone's keyboard, with the bar under the page and without.
- A sheet and an action sheet with much on them end under the status bar.
- A `NothingTooltip` with only a `richMessage` shows; it never came up.

## 0.1.0

The first release of the Nothing OS look: controls in black, white and grey, with round shapes, figures made of dots and
page names in a slab serif.

- `NothingApp` and `NothingThemeData`, light and dark, with Geist, Geist Mono and the two faces for figures and names.
- `NothingApp.router` for a router, `NothingScaffold.branches` with a navigator for each place, and `NothingHost` for an
  app that stands on another app widget.
- The theme takes your accent, corners, density and typeface, and sets figures and titles with or without their own faces.
  A `NothingStyle` changes one kind of part, or one part.
- 109 parts on ui_core's behaviours, among them charts, date and time pickers, a command palette, and the small parts for
  chats and agents. The README lists them; each has a page with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
