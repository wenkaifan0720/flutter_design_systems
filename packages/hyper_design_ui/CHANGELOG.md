## 1.7.0

### Fixed

- A page in a `HyperScaffold` keeps what is typed in it when its window goes from a phone's width to a wider one or back, as when a tablet is
  turned. It began anew.

## 1.6.0

### Added

- `HyperDevice` says which device the components are made for: `desktop`, with fields 46 high and buttons 42, or `mobile` for a phone and a tablet.
  Set `device` on `HyperApp`, on a `HyperHost` or in `HyperThemeData`. `HyperDevice.adaptive(context)` asks the device.
  Without it nothing changes. A `density` still sets the sizes whatever the device is.
- `HyperContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `HyperDatePicker`, `HyperDateRangePicker` and `HyperCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `HyperTimeRangePicker` takes a start and an end, such as opening hours, also over midnight. People type the times, or
  choose them on wheels behind the clock button.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Fixed

- With a `density` fields and the rows of a menu lose as much height as buttons do. With `RawDensity.compact` a field is
  46 high and was 52. Nothing gets lower than 28 by it.
- On a Mac, VoiceOver reads the value of `HyperStepProgress` and `HyperTimeline` after the name, such as "Payment, done". It read
  the name alone.
- The band behind a range of days has no darker lines between the days on a narrow phone.

## 1.5.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `HyperTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- On a phone held sideways a `HyperNavigationRail` and the floating bar of a `HyperScaffold` keep clear of the notch.
  It lay over the icons.

## 1.4.0

### Added

- `RawButtonRole` comes with the package, so that a `RawButton` of your own can be a checkbox or a link for a screen
  reader.
- `HyperMotion` has the springs and durations of HyperOS's own parts, for a component of your own.
- `RawMotion`, `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by
  `HyperMotion`.
- The skill `hyper-design-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `HyperMentions` opens and closes with a movement, as that of a `HyperSelect` does. It was there and gone
  at once.
- A press beside a sheet of `showHyperBottomSheet` in a wide window closes it. It did nothing, and a drag there moved
  the sheet. The same goes for `showHyperActionSheet` with `dialogFrom: null`. It needs ui_core 3.26.0.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- An icon button or a chip that is turned on by a key, or under a pointer, goes straight from its one colour to the other. On a picture and in
  the dark theme it was dark for a moment in between.
- Enter goes through a `HyperTour` from step to step: the focus stays on Next. It was lost after the first step.
- The page number that you choose in a `HyperPagination` goes straight to its colour, as does everything else that gets
  a ground where it had none. It went through a dark grey.
- The page comes back behind a picture that closes in `showHyperImageViewer`. The ground turned black first.
- The focus ring of a row in a `HyperListGroup` is round from first to last. Its corners were square while it came and
  went.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- On the web the rows of a `HyperCombobox` or a `HyperTagInput` keep their look to the end as the list closes. Their shaders were disposed
  before. It needs ui_core 3.26.0.

## 1.3.0

### Fixed

- Enter in a `HyperCombobox` or a `HyperTagInput` chooses an option and leaves the focus in the field, so that you can
  type the next one. The field lost the focus and the keyboard.
- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `HyperCombobox` and of a `HyperTagInput` opens and closes with a movement, as that of a `HyperSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 1.2.0

### Added

- A quick push turns a `HyperSwitch`, also when it ends before the middle.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.
- `HyperChip.onPressed`, for a chip that is a button, and `onDeleted`, for one that can be removed. `deleteLabel` is the
  name of its remove button for a screen reader.

### Changed

- Escape in a `HyperSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `HyperSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `HyperSlider` or `HyperRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `HyperNavigationBar` and a `HyperNavigationRail` once, at the selected destination, the arrow keys, Home
  and End move between the destinations, and a screen reader hears tabs with their position, as in a `HyperScaffold`. It
  needs ui_core 3.24.0.
- The same goes for the small bar that a `HyperScaffold` shows at the top of a wide window without its list.

### Fixed

- In a `HyperToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before, it
  left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A push of a `HyperSwitch` can start anywhere on it. It did nothing when it started beside the knob.
- A finger hits the cross of a tag in a `HyperTagInput` over 44 x 44 px, or 44 x 40 in one of several lines. It was 28 x
  28.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- A `HyperTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `richMessage`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `HyperCombobox` or a `HyperTagInput` whether its list is open.
- A screen reader says whether a `HyperMenu` or a `HyperPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `HyperGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring past its
  own frame.

## 1.1.0

### Added

- `HyperStatGroup`: put it round `HyperStat`s that are beside each other, and their numbers have the same size.
- `HyperSurface.builder` builds the content with the current foreground colour. Use it for text on a surface that
  changes from light to dark, so that the text can be read all the time.
- The skill `hyper-design-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- The package exports `RawDensity`, `RawOtpController`, `RawOverlayAnchor`, `RawPopoverAlign`, `RawPopoverSide`,
  `RawSheetEdge` and `RawToastController` now, so you don't have to import ui_core for them.

### Changed

- In a browser, pages scroll more smoothly on a phone, and the first visit to an app has shorter pauses. This doesn't
  change how your app looks.

### Fixed

- A page that hides the navigation bar still showed the bar's shadow at its bottom edge, and in the compact style the
  blue glow of the button beside it. Now neither is left.
- In dark mode the highlight under the mouse couldn't be seen on the black page: on the numbers of a `HyperPagination`,
  a destination of a navigation drawer and a row outside a card. Now it can.
- The destinations of a slim `HyperNavigationRail`, also in a `HyperScaffold`, have a highlight under the mouse, as
  those of an extended one have.
- The focus ring round a number of a `HyperPagination` touched the number beside it. Now it is inside its own.
- The chosen text of a `HyperToggleGroup` was hard to read under the mouse and with the focus: grey behind blue. Now it
  can be read.
- In a browser the bottom of the "g" in "60 kg" was cut off in a `HyperRulerPicker`.
- A tap beside a short step of a `HyperBreadcrumb` reaches it now, so it is easier to press.
- The space beside the slashes of a date is even now, also after a day or a month of one digit. A press beside the
  digits goes to the nearest part.
- With a mouse a `HyperTimeField` and a `HyperDateField` are as high as a `HyperTextField`. They were 2 px higher.
- In light mode the text on something that turns blue as it is chosen couldn't be read for a moment: a day of a
  `HyperCalendar`, a `HyperChip` and the number of a step in a `HyperStepProgress`. Now it can be read all the time.
- At 200 % text size a `HyperTagInput` and a `HyperNumberField` are as high as a `HyperTextField`, 74. They were 64 and
  76.

## 1.0.2

### Fixed

- A list opened with a press marks the chosen option alone, the same in a `HyperSelect` and a `HyperCombobox`: blue
  words and a tick. The combobox put a blue ring and a grey ground round it. The row under the pointer and the row
  Return takes are one, in a quiet grey, in `HyperTagInput`, `HyperMentions` and `HyperCommandPalette` too; the ring
  comes with an arrow key.
- The words of a list stand under the words of its field.
- In a `HyperSelect` opened with a press the arrow keys go on from the choice made.
- What opens over a page has a fine edge in dark mode. A menu's colour was close to a card's, and in a theme of your own
  it could be the same.
- In a theme without shadows, `HyperFeel(lift: 0)`, what floats has a fine line round it: a list, a menu, a calendar, a
  popover, a tooltip, a toast, a floating bar. White over a white page, they had no edge at all.
- A card on a `HyperBoard` is lighter than its column in a light theme whose cards are darker than its page, too. It had
  almost the column's own colour.
- At a desk the month under a date's field ends where the field does, and in a narrow window the wheels of a time do
  too.
- A `HyperCombobox` has the sign of a `HyperSelect`, the two arrows, as both open a list. It had one arrow.
- A `HyperSwitch` keeps its round ends in a theme with smaller corners.
- Two people of one colour in a `HyperAvatarGroup` have a thin gap between them. They ran into one shape.
- The heading of a column in a `HyperDataTable` is as dark with the keyboard's focus as under a pointer. It stayed pale
  on a darker grey.
- The parts of a time and a date stand as close with a finger as in a written one. There was wide room round each, and an
  hour of one figure stood away from its colon.
- The arrow after a short word in a `HyperBreadcrumb` stands in the middle between two words on a phone, too.
- The arrow, the calendar, the clock and the button at the ends of fields end in one line. They were up to 6 apart.
- A field whose style takes the line away (`side: BorderSide.none`) has none with the focus or an error either, for a
  field in a box of your own that has the one line.
- The time under a message is quieter than the name over it.
- What is white on the page stays whiter than the page under a pointer: a tab, a chip, a row. They went grey and away.
- What is chosen shows more than what is under a pointer: a row, a page's number, a choice of several, a place at the
  side. The two were the same grey.
- The ring of the keyboard, and the frame of a field with the caret, are a touch darker in the light look: 3 to 1 on
  every grey, whatever accent you set. On a `HyperRangeSlider`, a `HyperColorPicker` and the main half of a
  `HyperSplitButton` the accent hid it, and it was cut off beside the other half.
- The ring of the keyboard stands apart from what it goes round and from what is beside it: in a bar of tools, a list, a
  table, a pie chart, a message that was not sent. In a `HyperSegmentedButton` and in the small bar of a wide window it
  lies on the piece's own edge. In a field with a button in it, it goes round one of them and no longer round both.
- The ring round the first card of a `HyperBoard`'s column is whole. The list cut its top.
- A letter in a round `HyperIconButton` takes the button's colour, and one that is on in a `HyperToolbar` is as round as
  its bar.
- The words of a field for several lines, and what is at its end, stand in the middle while there is one line. With
  more, a button keeps to the last one, at every text size: a `HyperIconButton` or a widget of your own, too. It stayed at
  the top and made the field higher.
- The rows of a long list of choices scroll under the edge of the list, and no longer end short of it.
- A row of `HyperAnimatedRows` in a group, and the head of an open `HyperDisclosure`, have the corners of their block
  and no others.
- The words of a toast without a button stand in its middle. They stood 2 to the right.
- The names of a `HyperNavigationRail` stand clear of the edge of their piece.
- A press on the empty line of a `HyperTagInput` no longer fails an assertion in a debug build.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 1.0.1

### Fixed

- The places in the floating bar at a phone's foot are read over whatever goes under them. The page gets fainter towards
  the foot, on a picture too, and the glass of the bar and of the round button beside it covers more, in a clearer
  colour. A white button under the bar took the contrast from its words. Your own `HyperColors.bar` and
  `HyperGlass.tint` count as before.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for as long as it
  otherwise slides, 500 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- The hair of shadow round a raised piece, a menu or a slider's knob, takes a phone less time to draw. It was so
  slightly blurred that Flutter's renderer took the long way for it, anew for every frame. It looks the same.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `clearable` on `HyperDateTimePicker`: the calendar has a button that takes the day and the time away.
- `HyperScaffold.branches` keeps a navigator for each place: a page opened in one is still there when you come back. A
  press on the open place goes back to its first page. On a phone the pages of two places go past side by side.
- `HyperHost` gives a `MaterialApp`, a `CupertinoApp` or a `WidgetsApp` the theme, the toasts and the page's colour, in its
  `builder`.
- `HyperPage` is a page in a router's list. It comes and goes as a `HyperPageRoute` does.
- `HyperApp` takes `onGenerateTitle`, `color`, `onGenerateInitialRoutes`, `onNavigationNotification`,
  `localeListResolutionCallback`, `localeResolutionCallback`, `showPerformanceOverlay` and `showSemanticsDebugger`.
  `HyperApp.router` also takes the parts of a router one by one.
- `headingLevel` on `HyperDisclosure`, `focusNode` and `autofocus` on `HyperDialPicker` and `HyperRulerPicker`.
- `HyperThemeData.lerp`: a theme between two, for an animation from one to the other.

### Fixed

- A style's `side`, `sideColor` and `shadows` are drawn round the box of a part, in place of its own line and shadow.
  They had no effect. A calendar, a table, a row and a link have no box and take none of them; in a theme a button of
  words alone does not either.
- A style's `foregroundColor` colours the names in `HyperStepProgress`, the words of `HyperWheelPicker` and the large
  title of `HyperSliverAppBar`, and its `iconColor` the arrow of `HyperDisclosure`. They kept the look's own colour.
- With less motion a light stands still under a finger that holds a place of the bar, or other glass. Nothing showed that
  it was held.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `HyperSegmentedButton.expanded`, `HyperToggleGroup.expanded`, `HyperButtonGroup.expanded` | `expand` |
| `HyperPagination.count` | `pageCount` |
| `HyperStepProgress.current` | `currentStep` |
| `HyperRadioGroup.legendText`, `HyperCheckboxGroup.legendText` | `labelText` |
| `HyperListTile.showArrow` | `showChevron` |
| `HyperBadge(active: true)`, `HyperTag(active: true)` | `tone: HyperTone.accent` |
| `HyperCorners` | `HyperRoundedCorners` |
| `HyperThemeData.stepStyle` | `stepProgressStyle` |
| `HyperThemeData.toggleStyle` | `toggleGroupStyle` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `HyperStatusView(icon: HyperIcons.folder)` | `icon: const HyperIcon(HyperIcons.folder)`: any widget can be the icon |
| `HyperDateTimePicker.onChanged` with a `DateTime` | with a `DateTime?`: null when the day and the time are cleared |
| `RenderHyperSurface` | not in the library any more: it had no use outside |

## 0.4.0

### Added

- A skill for coding agents, `hyper-design-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen HyperOS, and a checklist. `dart run skills@ get --skill hyper-design-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide an action sheet stands in the middle, as HyperOS's dialogs do on a large screen. On a
  phone it rises from the foot as before. `dialogFrom` on `showHyperActionSheet` sets the width; null keeps it at the
  foot of every window.

### Fixed

- A toast leaves as much room after its action as before its message. It left 4 more.
- New `colors` in `HyperThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:hyper_design_ui/hyper_design_ui.dart` exports ui_core's `RawButton`, `RawTapTargetScope` and `RawTapTargets`,
  which the README and the docs tell a page to use. It had to import ui_core for them.

## 0.3.0

- `namedRanges` on `HyperCalendar.range` and `HyperDateRangePicker`: ranges to choose by their names, "Last 7 days" or
  "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked.
  They stand beside the calendar, and on a phone in a row over it.
- A screen reader hears the name of any control once where its `HyperTooltip` says the same, not only an icon button's.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A screen reader hears the count on a place in a `HyperScaffold`: "Today, 3". It heard the name alone.
  `HyperDestination.badgeLabel` says the count in words.
- `HyperSlider.semanticFormatterCallback` says a slider's value in your words: "20 h". A screen reader heard its share
  of the whole alone.
- The words of a field on a `HyperDialog` begin at its edge. A hint, a date and a choice stood in the middle, and what
  was typed at the edge.
- A `HyperTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action. The action is as large as the words, not smaller.
- On a phone `HyperCalendar` is as wide as the page. It left room at one side.
- A toast stands in the middle of a wide `HyperScaffold` whose list is away. It stood aside, as if the list were there.
- `HyperPopover.align`: a panel ends where its button does. At the end of a page it ran past the page.
- On a phone a place of a `HyperScaffold` stands still while a page opens over it or goes (`showNavigation`). It slid in
  behind that page.
- `HyperTable` stays as wide as its place while its words fit. With little room to spare, its last column was cut.

## 0.2.0

- `HyperSlideToConfirm` and `HyperHoldToConfirm`, for a step that should not happen by accident. The slide's knob grows
  as high as its track while it is held. `onConfirm` may take its time and may fail: the part shows both.
- `HyperMentions` round a text field: people after @, commands after /, each one piece of the text on a pale tint.
- `HyperThumbnail` and `showHyperImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull
  it away to close it. A tap hides the bars.
- `HyperBoard`: columns of cards that move with a mouse, a finger or the keyboard. The card in the hand is glass.
- `HyperThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `HyperTextField`: how the text could go on, fainter than what is typed.
- `HyperDataTable.detailBuilder`: rows that open to show more under them.
- `HyperMeter.parts`: a meter of several parts, each in its own colour.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A field at the foot of a page stands over a phone's keyboard, with the bar under the page and without.
- A long `HyperActionSheet` ends under the status bar and scrolls.
- A `HyperTooltip` shows also where it says its `HyperIconButton`'s own name, and where it has only a `richMessage`.
  Neither came up.

## 0.1.0

The first release of the HyperOS look: controls in white groups on pale grey, with one blue and large, quiet titles.

- `HyperApp` and `HyperThemeData`, light and dark, with Reddit Sans for every word and Geist Mono for code.
- `HyperFeel` changes the accent, the corners, how a card gives way, the press, the shadows and the glass: for the app,
  for one kind of component or for a single one.
- A large title that shrinks into its bar, a floating bar with a pill to carry, a list at a wide window's side, menus
  that grow out of their button, and pages that follow the finger back.
- `HyperScene` puts a picture behind a page: cards, buttons and bars on it are glass.
- Every component works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and
  follows Reduce Motion and Increase Contrast.
- It is built on ui_core 3.16.0.
