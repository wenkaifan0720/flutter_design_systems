## 1.6.0

### Added

- `OneDevice` says which device the components are made for: `desktop`, with rows 44 high and buttons 32, or `mobile` for a phone and a tablet.
  Set `device` on `OneApp`, on a `OneHost` or in `OneThemeData`. `OneDevice.adaptive(context)` asks the device.
  Without it nothing changes. A `density` still sets the sizes whatever the device is.
- `RawDensity` comes with the package, for the `density` of a theme.
- `OneContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a
  phone a button above the page opens the list.
- `OneDatePicker`, `OneDateRangePicker` and `OneCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `OneTimeRangePicker` takes a start and an end, such as opening hours, also over midnight. People type the times, or
  choose them on wheels behind the clock button.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Fixed

- With a `density` the rows of a list and of a `OneTable` and the search field lose as much height as buttons do. Nothing
  gets lower than 28 by it.
- On a Mac, VoiceOver reads the value of `OneStepProgress` and `OneTimeline` after the name, such as "Payment, done". It read the
  name alone.
- The band behind a range of days reaches the disc of the last day. It ended one day before. On a narrow phone it has no
  darker lines between the days.

## 1.5.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `OneTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- On a phone held sideways a `OneNavigationRail` keeps clear of the notch, which lay over its icons, and the side of a
  `OneScaffold` has no second gap as wide as the notch beside the page.

## 1.4.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `OneMotion` has the springs, curves and durations of One UI's own parts, for a component of your own.
- `RawMotion`, `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by
  `OneMotion`.
- The skill `one-design-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `OneMentions` opens and closes with a movement, as that of a `OneSelect` does. It was there and gone at
  once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Enter goes through a `OneTour` from step to step: the focus stays on Next. It was lost after the first step.
- The page number that you choose in a `OnePagination` goes straight to its colour, as does everything else that gets a
  ground where it had none. It went through a dark grey.
- The page comes back behind a picture that closes in `showOneImageViewer`. The ground turned black first.
- The focus ring of a row in a `OneListGroup` is round from first to last. Its corners were square while it came and
  went.
- With larger text a `OneIconButton` grows with its icon, which reached the edge of the button. The arrow of a
  `OneSelect` grows too, and the count on a place in the bar keeps off its icon.
- The number of the day that you choose in a date picker turns white together with its ground. For a moment it was white
  on white.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- With `dialogFrom: null`, a press beside a sheet of `showOneBottomSheet` or `showOneActionSheet` in a wide window
  closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.

## 1.3.0

### Added

- The skill `one-design-ui-screens` has a page on forms: how to say what is wrong, what shows while it is sent and when that
  fails, and a whole form to start from.

### Fixed

- Enter in a `OneCombobox` or a `OneTagInput` chooses an option and leaves the focus in the field, so that you can type
  the next one. The field lost the focus and the keyboard.
- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `OneCombobox` and of a `OneTagInput` opens and closes with a movement, as that of a `OneSelect` does. It
  was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 1.2.0

### Added

- A quick push turns a `OneSwitch`, also when it ends before the middle.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.
- `OneChip.onPressed`, for a chip that is a button, and `onDeleted`, for one that can be removed. `deleteLabel` is the
  name of its remove button for a screen reader.

### Changed

- Escape in an `OneSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `OneSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts with
  it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `OneSlider` or `OneRangeSlider` puts it back where the drag began. It needs ui_core 3.24.0.
- Tab reaches an `OneNavigationBar` and an `OneNavigationRail` once, at the selected destination, the arrow keys, Home
  and End move between the destinations, and a screen reader hears tabs with their position, as in an `OneScaffold`. It
  needs ui_core 3.24.0.

### Fixed

- `showOneDialog` no longer fails while the widget with the focus is being removed.
- In a `OneToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before, it
  left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in a `OneTagInput` over 44 x 44 px, or 44 x 38 in one of several lines. It was 28 x
  28.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- An `OneTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `richMessage`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `OneCombobox` or a `OneTagInput` whether its list is open.
- A screen reader says whether a `OneMenu` or a `OnePopover` is open, on the button that opens it.
- `showOneDialog` forgets the last press once the app it was in is gone. In widget tests a dialog could open beside a
  button of the test before.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `OneGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring past its
  own frame.

## 1.1.0

### Added

- `OneStatGroup`: put it round `OneStat`s that are beside each other, and their numbers have the same size.
- `OneSurface.builder` builds the content with the current foreground colour. Use it for text on a surface that changes
  from light to dark, so that the text can be read all the time.
- The skill `one-design-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- The package exports `RawOtpController`, `RawOverlayAnchor`, `RawPopoverAlign`, `RawPopoverSide`, `RawSheetEdge` and
  `RawToastController` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar of every app shell, also one of `ui_core`. In a
  `OneScaffold` they did so already.
- In a browser, pages scroll more smoothly on a phone, and the first visit to an app has shorter pauses. This doesn't
  change how your app looks.

### Fixed

- On a page without a navigation bar, a pale shade still covered what is at the bottom, such as a message field. Now it
  is gone.
- The space between the steps of a `OneBreadcrumb` is even now, also beside a short one.
- The spaces beside the slashes of a date and the colon of a time are even now, also after one digit, and the first
  digit of a date starts where the text of a `OneTextField` does. A press beside the digits goes to the nearest part.
- In a browser the bottom of the "g" in "60 kg" was cut off in a `OneRulerPicker`.
- In light mode the number of a step in a `OneStepProgress` and the icon of a `OneIconButton` couldn't be seen for a
  moment while they turned blue. Now they can be read all the time.
- With a mouse a `OneIconButton` in a `OneTextField` and a tag in a `OneTagInput` made the field 40 high. Now the field
  stays 36.
- With a mouse a `OneIconButton` or a `OneButton` in a `OneTextField` was as high as the field. Now it has 4 px above
  and below it.
- At 200 % text size a `OneNumberField` and a `OneTagInput` are as high as a `OneTextField`, 60. They were 48 to 68.
- In dark mode the part of a `OneSlider` past `warnFrom` was a pale pink, the brightest thing on the slider. Now it is a
  darker red. It also fades when the slider is disabled.

## 1.0.2

### Fixed

- An open list marks one row besides the chosen one: the one under the pointer or the finger, or the one the arrow keys
  are on, which alone has a line round it. The chosen row has a tick, the same in a select and in a combobox. Two rows
  could be grey at once.
- The grey of a row ends at the round corners of its list, and in an action sheet it goes from side to side.
- What opens over a field, a list, a calendar or a clock, leaves the field's name whole. It covered half of it.
- A field's name is blue only while you write in the field, not when a list opens from it or a button in it has the
  focus.
- One line of words stands in the middle of a field for several, with the button beside it, and a button keeps to the
  last of more lines, as does anything else at the end. The words stood up to 9 too low.
- The words in a floating field are regular, as in any other field. They were semibold.
- The time under a message is grey. It was as dark as the message.
- Every field of one line is one height. With a finger one with a button at its end was higher.
- The name that a `OneField` gives to segments, chips or a slider stands clear of them. It lay on their edge.
- A field with neither a line nor a ground of its own has no frame in any state.
- A button at the end of a field has the line of focus alone. The one under the field got thicker too.
- A press on the words of a `OneTagInput` reaches them once. It came twice, which Flutter reports as an error while you
  develop.
- An hour of one figure stands at its colon on a phone too.
- The line of focus is whole and black on every part, or white in dark mode: on a board's first card, whose column cut
  it, clear of a pie chart, and inside pieces that stand side by side, where it lay over the next. A colour picker has
  it round its knob, a dial has one instead of two, and a picked cell of a heat map is the only one in its map to have
  it.
- In a one-time code that is wrong the box you write in has the black line. All were red.
- The line of focus round the "Cancel" beside a `OneSearchField` is whole. Its right side was cut.
- A row or a card under the pointer has neither the page's colour nor its column's, and is paler than a chosen one
  beside it. In dark mode a chosen row of a table or a tree is as grey as any other chosen row.
- Of a split button only the half under the pointer gets darker.
- An open question at the end of a group has no round corners over its answer. One alone is as round under the pointer
  as with the keyboard.
- A picture under the pointer or a finger gets a little darker, not nearly black.
- A letter in place of an icon takes the icon's colour in a button that is on. It was black on blue.
- The value of a dial stands clear of the figures inside the ring. It lay against two of them.
- The short line between two buttons of a dialog is clear of the grey of either. It touched it.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- The title of a sheet stands over the sheet's words from right to left too. In Arabic it stood 10 too far out.

## 1.0.1

### Fixed

- With less motion a page is there, and gone, within 100 ms, one of `OnePageRoute.fade` too. With an iPhone's Reduce
  Motion it faded for as long as it otherwise slides.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- `OneScaffold`'s bar and the action beside it blur the page behind them once between them. Each blurred it for itself,
  in every frame.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `clearable` on `OneDateTimePicker`: the calendar has a button that takes the day and the time away.
- `OneScaffold.branches` keeps a navigator for each place: a page opened in one is still there when you come back. A
  press on the open place goes back to its first page.
- `OneHost` gives a `MaterialApp`, a `CupertinoApp` or a `WidgetsApp` the theme, the toasts and the page's colour, in its
  `builder`.
- `OnePage` is a page in a router's list. It comes and goes as a `OnePageRoute` does.
- `OneApp` takes `onGenerateTitle`, `color`, `onGenerateInitialRoutes`, `onNavigationNotification`,
  `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay` and `showSemanticsDebugger`.
  `OneApp.router` also takes the parts of a router one by one.
- `headingLevel` on `OneDisclosure`, `focusNode` and `autofocus` on `OneDialPicker` and `OneRulerPicker`.
- `OneThemeData.lerp`: a theme between two, for an animation from one to the other.

### Fixed

- A style's `side`, `sideColor` and `shadows` are drawn round the box of a part, in place of its own line and shadow.
  They had no effect. A calendar, a table, a row and a link have no box and take none of them; in a theme a button of
  words alone does not either. A field gets a box, in place of the line under it, and room
  at its sides.
- A style's `foregroundColor` colours the names in `OneStepProgress` and the large title of `OneSliverAppBar`, and its
  `iconColor` the arrow of `OneDisclosure`. They kept the look's own colour.
- The sign at the end of a time, date, password or number field ends where its line does. It ended up to 12 before it.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `OneSegmentedButton.expanded`, `OneToggleGroup.expanded`, `OneButtonGroup.expanded` | `expand` |
| `OnePagination.count` | `pageCount` |
| `OneStepProgress.current` | `currentStep` |
| `OneRadioGroup.legendText`, `OneCheckboxGroup.legendText` | `labelText` |
| `OneBadge(active: true)`, `OneTag(active: true)` | `tone: OneTone.accent` |
| `OneTextField.floats`, `OneSearchField.floats` | `isFloating` |
| `OneCorners` | `OneRoundedCorners` |
| `OneThemeData.stepStyle` | `stepProgressStyle` |
| `OneThemeData.toggleStyle` | `toggleGroupStyle` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `OnePage`, the widget | `OneScreen` |
| `OneStatusView(icon: OneIcons.folder)` | `icon: const OneIcon(OneIcons.folder)`: any widget can be the icon |
| `OneDateTimePicker.onChanged` with a `DateTime` | with a `DateTime?`: null when the day and the time are cleared |
| `RenderOneSurface` | not in the library any more: it had no use outside |

## 0.4.0

### Added

- A skill for coding agents, `one-design-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen One UI, and a checklist. `dart run skills@ get --skill one-design-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle: on a large screen One UI's pop-ups
  stand free of the foot. The sheet has no grip there and a button to close. On a phone they rise from the foot as
  before. `dialogFrom` on `showOneBottomSheet` and `showOneActionSheet` sets the width; null keeps them at the foot of
  every window.
- A side sheet comes in at the end, as One UI's do on a tablet; it came at the start. `edge: RawSheetEdge.start` puts
  it back.

### Fixed

- A page that comes back as far down as it was left, on the page of a tab for example, has its bar right from the first
  frame. For one frame the end of the large title lay over the page, and the face behind the buttons came in after it.
- New `colors` in `OneThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:one_design_ui/one_design_ui.dart` exports ui_core's `RawTapTargetScope` and `RawTapTargets`, which the README
  and the docs tell a page to use. It had to import ui_core for them.
- Several lines of a toast with an action are as clear of its edge as those of one without. They touched it.

## 0.3.0

- `namedRanges` on `OneCalendar.range` and `OneDateRangePicker`: ranges to choose by their names, "Last 7 days" or
  "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked.
  They stand beside the calendar, and on a phone in a row over it.
- A screen reader hears a control's name once where its `OneTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- Under Reduce Motion a dialog, a sheet and a command list fade in and out as a whole. Their words faded, but the panel
  was there only at the end, and gone at once on the way out. A dialog fades evenly.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A menu, a popover and a command list open and close in One UI's own time: 230 ms and 140 ms. They were there sooner,
  and took as long to go as to come.
- A screen reader hears the count on a place in an `OneScaffold`: "Today, 3". It heard the name alone.
  `OneDestination.badgeLabel` says the count in words.
- An `OneSegmentedButton` keeps its width as the choice changes. It grew and shrank with the chosen, bolder word.
- A menu opens where all of its rows have room. With a little too little under it, its last row was cut.
- `OneSlider.semanticFormatterCallback` says a slider's value in your words: "20 h". A screen reader heard its share of
  the whole alone.
- A `OneTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- On a phone `OneCalendar` is as wide as the page. It left room at one side.
- `OnePopover.align`: a panel ends where its button does. At the end of a page it ran past the page.
- `OneTable` stays as wide as its place while its words fit. With little room to spare, its last column was cut.

## 0.2.0

- `OneSlideToConfirm` and `OneHoldToConfirm`, for a step that should not happen by accident. A blue disc goes into the
  ring at the track's end. `onConfirm` may take its time and may fail: the part shows both.
- `OneMentions` round a text field: people after @, commands after /, each one piece of the text on a pale tint.
- `OneThumbnail` and `showOneImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull it
  away to close it. Round buttons and a floating bar stand over it; a tap hides them.
- `OneBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `OneThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `OneTextField`: how the text could go on, fainter than what is typed.
- `OneDataTable.detailBuilder`: rows that open to show more under them.
- `OneMeter.parts`: a meter of several parts, each in its own colour.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- An `OnePage` stands over a phone's keyboard, with the bar under it and without, and its foot no longer covers the line
  being typed on.
- On an iPhone the swipe back takes the page with the finger, from the edge it came in at. On Android it is as it was.
- A long `OneActionSheet` ends under the status bar and scrolls.
- A `OneTooltip` with only a `richMessage` shows; it never came up.

## 0.1.0

The first release of the One UI look: white groups on pale grey, one blue, and pages that begin in the middle of the screen.

- `OneApp` and `OneThemeData`, light and dark, with Figtree for every word and Geist Mono for code.
- `OneFeel` changes the accent, the corners, the lines between rows, the empty part over a page, the floating bars, a
  slider's thickness, the press and the shadows: for the app, for one kind of part or for one part.
- `OneColors.from` makes a set of colours from one.
- A page's name in an empty upper third that goes as the page scrolls, round buttons that stay, a floating bar with
  the main action beside it, a list at a wide window's side, dialogs that open near what was pressed, pages that follow
  the finger back, and lists that stretch at their ends.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
