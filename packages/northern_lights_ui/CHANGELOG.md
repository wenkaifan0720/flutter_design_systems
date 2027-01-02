## 1.6.0

### Added

- `AuroraDevice` says which device the components are made for. With `desktop` buttons are 38 high and fields 42. With
  `mobile`, for a phone and a tablet, buttons are 44 high and fields 46. Set `device` on `AuroraApp`, on an
  `AuroraHost` or in `AuroraThemeData`. Without it the device decides, as before. With `mobile` a mouse gets the room
  of a finger too, for a till or a screen on a wall.
- `AuroraContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `AuroraDatePicker`, `AuroraDateRangePicker` and `AuroraCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `AuroraTimeRangePicker` takes a start and an end, such as opening hours, also over midnight. People type the times, or
  choose them on wheels behind the clock button.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `AuroraStepProgress` and `AuroraTimeline` after the name, such as "Payment, done". It
  read the name alone.

## 1.5.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- An `AuroraBadge` with one figure is round in large text too. It was higher than it was wide.
- An `AuroraTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- On a phone held sideways an `AuroraNavigationRail` and the side of an `AuroraScaffold` keep clear of the notch. It
  lay over the icons.

## 1.4.0

### Added

- `RawButtonRole` comes with the package, so that a `RawButton` of your own can be a checkbox or a link for a screen
  reader.
- The skill `northern-lights-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of an `AuroraMentions` opens and closes with a movement, as that of an `AuroraSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- With `dialogFrom: null`, a press beside a sheet of `showAuroraBottomSheet` or `showAuroraActionSheet` in a wide window
  closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.
- On the web the rows of a `AuroraCombobox` or a `AuroraTagInput` keep their look to the end as the list closes. Their shaders were disposed
  before. It needs ui_core 3.26.0.

## 1.3.0

### Fixed

- Enter in an `AuroraCombobox` or an `AuroraTagInput` chooses an option and leaves the focus in the field, so that you
  can type the next one. The field lost the focus and the keyboard.
- The list of an `AuroraCombobox` and of an `AuroraTagInput` opens and closes with a movement, as that of an
  `AuroraSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 1.2.0

### Added

- A finger or a mouse can push the knob of an `AuroraSwitch` to the other side. Letting go past the middle turns it, and
  so does a quick push. A tap turns it as before.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- Escape in an `AuroraSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `AuroraSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag an `AuroraSlider` or `AuroraRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches an `AuroraNavigationBar` and an `AuroraNavigationRail` once, at the selected destination, the arrow keys,
  Home and End move between the destinations, and a screen reader hears tabs with their position, as in an
  `AuroraScaffold`. It needs ui_core 3.24.0.

### Fixed

- A widget test in a browser (`flutter test --platform chrome`) of an app with `AuroraApp` ends without a pending timer. The
  app waited for its shader, which never comes in a test.
- The options in the lists of `AuroraSelect`, `AuroraCombobox` and `AuroraTagInput` start where the text in the field
  does. They were 3 px further in.
- In an `AuroraToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before,
  it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in an `AuroraTagInput` over 44 x 44 px, or 44 x 40 in one of several lines. It was 28
  x 28.
- An `AuroraTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a progress bar without a value rest while they are out of sight, which saves battery: scrolled away, in
  a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of an `AuroraCombobox` or an `AuroraTagInput` whether its list is open.
- A screen reader says whether an `AuroraMenu` or an `AuroraPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `AuroraGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring past its
  own frame.

## 1.1.0

### Added

- `AuroraStatGroup`: put it round `AuroraStat`s that are beside each other, and their numbers have the same size.
- The skill `northern-lights-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- The package exports `RawOtpController`, `RawOverlayAnchor`, `RawPopoverSide`, `RawSheetEdge` and `RawToastController`
  now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before. A sheet is as wide as the
  phone and round only at its top.
- The first visit to an app in a browser has shorter pauses.

### Fixed

- The space between the steps of an `AuroraBreadcrumb` is even now, also beside a short one.
- On a touch screen a time and a date have no gaps between their digits any more: 8:30, 8/20/2026. A press beside the
  digits goes to the nearest part.
- In a browser the bottom of the "g" in "60 kg" was cut off in an `AuroraRulerPicker`.
- A page that was built before it was shown, such as a tab's page while the app starts, could stay grey until somebody
  touched it. Now it has its light when it is shown.
- Any button at the end of an `AuroraTextField` with several lines takes the height of one line, as an
  `AuroraFieldButton` does. An `AuroraIconButton` made a field of 46 one of 66.
- An `AuroraIconButton` or an `AuroraButton` in an `AuroraTextField` was too near the field's edge, with a larger space
  after it. Now it has the same space above, below and after it: 5 px on a touch screen and 4 with a mouse.
- At 200 % text size an `AuroraNumberField`, an `AuroraDateField`, an `AuroraTimeField` and an `AuroraTagInput` grow as
  an `AuroraTextField` does, to 62. They were 46 to 56.

## 1.0.2

### Fixed

- The open list of an `AuroraCombobox` marks its rows as an `AuroraSelect` does: the chosen one has its tick and nothing
  else. It had the line of keyboard focus too, however the list was opened. The line comes with an arrow key, here and in
  the lists of an `AuroraTagInput`, an `AuroraMentions` and an `AuroraCommandPalette`.
- In an open list or menu one row at most is lit, the last one the pointer or an arrow key went to.
- The place of the keyboard shows wherever it is: an `AuroraSurface` that is told it has the focus draws its line, and a
  piece whose edge is a line already, as the chosen part of an `AuroraSegmentedButton` without the light, has it round it.
  There was nothing to see on some of them.
- The arrow of an open `AuroraSelect` points up, as an `AuroraCombobox`'s does.
- What is clear is as even over the page as on it: on an `AuroraSurface` whose `fill` lets the page through, the shadow of
  its `lift` showed inside the box.
- With the keyboard on a button in an `AuroraFileUpload`, an `AuroraTimeField` or an `AuroraDateField` the button alone has
  the line. The box round it had it too, and its light.
- With the keyboard on an `AuroraSlideToConfirm` its track alone has the line. The knob in it had one too.
- The handles of an `AuroraColorPicker` have a dark line inside their white one while the keyboard is on them. They only
  grew a little.
- The line round the first word of an `AuroraBreadcrumb` keeps clear of it. It touched the first letter.
- In an `AuroraActionSheet` the choices stand on an even ground. The shadow of Cancel fell on the last ones.
- The words of an `AuroraTextField` stay where they are as the button at its end comes. On a phone they went 2 px down
  with the first letter in an `AuroraSearchField`, and 1 px in a message field with a send button.
- A radio of an `AuroraRadioGroup` lights under the pointer as an `AuroraCheckbox` does, also under a mouse that is there
  before the first touch or key.
- The line between two steps of an `AuroraStepProgress` is one line. It was two halves, and in some widths a seam showed
  between them.
- The first arrow key in the open list of an `AuroraSelect` goes to the row beside the chosen one. It went to the chosen
  one, where nothing moved.
- The line of the focus round a square piece is square. Its corners were round.
- The line of the focus is stronger, and as thin as before: in 3 to 1 against the plain edge that it takes the place of, on
  an empty `AuroraCheckbox` say. The lit dot of an `AuroraPageDots` has it round it, as the others.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 1.0.1

### Fixed

- The strokes of a date in `AuroraDateField` stand in the middle between its parts. On a phone the last one touched the
  year.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `clearable` on `AuroraDateTimePicker`: the calendar has a button that takes the day and the time away.
- `AuroraThemeData.lerp`: a theme between two, for an animation from one to the other.

### Fixed

- A style's `side`, `sideColor` and `shadows` are drawn round the box of a part, under its light and in place of its own
  line and shadow. They had no effect. A calendar, a table, a row and a link have no box and take none of them; in a
  theme a button of words alone does not either.
- A style's `foregroundColor` colours the names in `AuroraStepProgress`. They kept the look's own colour.
- In the dark, light that lies on a picture or on a page, as in `AuroraImageViewer` and under an `AuroraLink`, leaves no
  hole where it ends. It could where the page is drawn without a graphics chip, as in a test's picture.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `AuroraSegmentedButton.expanded`, `AuroraToggleGroup.expanded`, `AuroraButtonGroup.expanded` | `expand` |
| `AuroraPagination.count` | `pageCount` |
| `AuroraStepProgress.current` | `currentStep` |
| `AuroraRadioGroup.legendText`, `AuroraCheckboxGroup.legendText` | `labelText` |
| `AuroraThemeData.stepStyle` | `stepProgressStyle` |
| `AuroraThemeData.toggleStyle` | `toggleGroupStyle` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `AuroraStatusView(icon: AuroraIcons.folder)` | `icon: const AuroraIcon(AuroraIcons.folder)`: any widget can be the icon |
| `AuroraDateTimePicker.onChanged` with a `DateTime` | with a `DateTime?`: null when the day and the time are cleared |
| `RenderAuroraSurface`, `auroraLinear` | not in the library any more: they had no use outside |

## 0.4.0

### Added

- A skill for coding agents, `northern-lights-ui-screens`: which part to use for what, their names and parameters,
  what makes a screen Northern Lights, and a checklist. `dart run skills@ get --skill northern-lights-ui-screens` puts
  it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showAuroraBottomSheet` and `showAuroraActionSheet` sets the width; null keeps them at the foot of every window.

### Fixed

- An `AuroraNumberField` takes a tap over its whole height. A tap over or under the number did nothing.
- A key with words at the end of a page's bar stands on the page's margin; it stood 10 outside it.
- New `colors` in `AuroraThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:northern_lights_ui/northern_lights_ui.dart` exports ui_core's `RawButton`, `RawTapTargetScope` and
  `RawTapTargets`, which the README and the docs tell a page to use. It had to import ui_core for them.

## 0.3.0

- `namedRanges` on `AuroraCalendar.range` and `AuroraDateRangePicker`: ranges to choose by their names, "Last 7 days"
  or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- A screen reader hears a control's name once where its `AuroraTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `AuroraTagInput` shows its whole hint. It was cut after a few letters.
- An `AuroraTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- On a phone `AuroraCalendar` is as wide as the page. It left room at one side.
- `AuroraMenu.align` and `AuroraPopover.align`: at the end of a page they can
  end where their button does. They always began with it, and ran on past the page's edge.
- Under a mouse a tab of an `AuroraTabBar` and a place of an `AuroraNavigationBar` or an `AuroraNavigationRail` shows its
  name in full ink, and no piece comes under it. A segment of an `AuroraSegmentedButton` answers a press.
- `AuroraTable` stays as wide as its place while its words fit. With little room to spare, its last column was cut.

## 0.2.0

- `AuroraSlideToConfirm` and `AuroraHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `AuroraMentions` round a text field: people after @, commands after /, each one piece of the text, lit from below.
- `AuroraThumbnail` and `showAuroraImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `AuroraBoard`: columns of cards that move with a mouse, a finger or the keyboard. The card in the hand is lit.
- `AuroraThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `AuroraTextField`: how the text could go on, quieter than what is typed.
- `AuroraDataTable.detailBuilder`: rows that open to show more under them.
- `AuroraMeter.parts`: a meter of several parts, each in its own grey, the one picked lit.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `AuroraScaffold` ends at the top of a phone's keyboard, so a field at its foot stays in sight. An app that
  padded the page for the keyboard itself has the room twice until it takes that out.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- An `AuroraTooltip` with only a `richMessage` shows; it never came up.

## 0.1.0

The first release of Northern Lights: controls in neutral greys, with coloured light where something happens.

- `AuroraApp` and `AuroraThemeData`, light and dark, with Albert Sans for every word and Geist Mono for code.
- Light that follows the pointer, spreads under a press and rises in what is chosen, running or in use. A running panel
  has a drifting curtain of it.
- `AuroraEffects` turns the light down, or off, for the app, for one kind of part or for one part. `AuroraLights` holds
  its colours: six sets, or your own.
- `AuroraHost` for an app that stands on another app widget, `AuroraPageRoute` and `AuroraPage` for its pages, and
  `AuroraScaffold.branches` for places that keep their own pages.
- 109 parts on ui_core's behaviours, among them charts, date and time pickers, a command palette, and the small parts for
  chats and agents. The README lists them; each has a page with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
