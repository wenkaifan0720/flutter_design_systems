## 1.6.0

### Added

- `WeDevice` says which device the components are made for: `desktop`, with fields and rows 44 high, buttons 40 and text of 15, or `mobile` for a phone and a tablet.
  Set `device` on `WeApp`, on a `WeHost` or in `WeThemeData`. `WeDevice.adaptive(context)` asks the device.
  Without it nothing changes.
- `WeContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a
  phone a button above the page opens the list.
- `WeDatePicker`, `WeDateRangePicker` and `WeCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. On a phone a month or a year is chosen on
  wheels. `firstWeekday` sets the first day of the week, and `showWeekNumbers` shows the number of each week.
- `WeTimeRangePicker` takes a start and an end, such as opening hours, also over midnight. People type the times, or
  choose them on wheels behind the clock button.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `WeStepProgress` and `WeTimeline` after the name, such as "Payment, done". It read the
  name alone.
- `WeDateRangePicker` shows one month where its calendar is as wide as the field. It showed two, and the days ran into
  each other.

## 1.5.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `WeTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it showed
  the new ones.
- On a phone held sideways a `WeNavigationRail` and the side of a `WeScaffold` keep clear of the notch. It lay over
  the icons.

## 1.4.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `we-design-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `WeMentions` opens and closes with a movement, as that of a `WeSelect` does. It was there and gone at
  once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.

## 1.3.0

### Fixed

- Enter in a `WeCombobox` or a `WeTagInput` chooses an option and leaves the focus in the field, so that you can type
  the next one. The field lost the focus and the keyboard.
- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `WeCombobox` and of a `WeTagInput` opens and closes with a movement, as that of a `WeSelect` does. It
  was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 1.2.0

### Added

- A finger or a mouse can push the knob of a `WeSwitch` to the other side, also in a `WeListTile.toggle`. Letting go
  past the middle turns it, and so does a quick push. A tap turns it as before.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- Escape in a `WeSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a dialog
  for instance. It needs ui_core 3.24.0.
- On a closed `WeSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts with
  it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `WeSlider` or `WeRangeSlider` puts it back where the drag began. It needs ui_core 3.24.0.
- Tab reaches a `WeNavigationBar` and a `WeNavigationRail` once, at the selected destination, the arrow keys, Home and
  End move between the destinations, and a screen reader hears tabs with their position, as in a `WeScaffold`. It needs
  ui_core 3.24.0.

### Fixed

- A menu no longer fails to open while the widget with the focus is being removed.
- In a `WeToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before, it
  left the toolbar.
- The `foregroundColor` in a `WeTour`'s style colours its text, and the `textStyle` is its title's. Neither had an
  effect.
- The `backgroundColor`, `sideColor` and `borderRadius` in a `WeCommandPalette`'s style are used. They had no
  effect.
- A `WeTagInput` uses the background, border, corners, shadows and padding in its `tagStyle`. It left them out.
- A `WeFieldButton` uses the background, border, corners, shadows and `iconSize` in its style. It left them out.
- The `textStyle` in the style of a `WeCheckbox`, a `WeRadio` or a `WeSwitch` reaches its label in a row of a list too.
  Only the colour did.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in a `WeTagInput` over 44 x 44 px. It was 28 x 28.
- In a wide window an action sheet fades out when it closes. It was gone at once.
- On a phone the whole page of a command palette fades in and out. Only its text did.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. With a blue, an indigo or an orange accent two were the same. One that is like another is darker or lighter
  now, also when there are more than the theme has colours. It needs ui_core 3.24.0.
- A `WeTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is on
  it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `richMessage`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a progress bar without a value rest while they are out of sight, which saves battery: scrolled away, in
  a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `WeCombobox` or a `WeTagInput` whether its list is open.
- A screen reader says whether a `WeMenu` or a `WePopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `WeGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring past its own
  frame.

## 1.1.0

### Added

- `WeStatGroup`: put it round `WeStat`s that are beside each other, and their numbers have the same size.
- The skill `we-design-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawOtpController`, `RawOverlayAnchor`, `RawSheetEdge` and `RawToastController` now, so you don't
  have to import ui_core for them.

### Changed

- The first visit to an app in a browser has shorter pauses.

### Fixed

- The buttons of a `WeButtonGroup` had no highlight under the mouse. Now they have one.
- In dark mode the row that the arrow keys are on had the same grey as the row under the mouse. Now the two differ, as
  in light mode.
- The destinations of a slim `WeNavigationRail`, also in a `WeScaffold`, had no highlight under the mouse. Now they have
  one, as those of an extended one.
- A tap beside a short step of a `WeBreadcrumb` reaches it now, so it is easier to press.
- The highlight of the last row in a `WeCommandPalette` reached out of the round corners. Now it stays inside.
- In dark mode the marks of a `WeDialPicker` could hardly be seen. Now they are as strong as the long ones of a
  `WeRulerPicker`.
- In a browser the bottom of the "g" in "60 kg" was cut off in a `WeRulerPicker`.
- At 200 % text size a `WeDateField`, a `WeTimeField` and a `WeTagInput` grow as a `WeTextField` does, to 80. They were
  56 to 76.
- A field's name is above the field if one of its words is too wide for the column of names. The word's last letter was
  on a second line before.

## 1.0.2

### Fixed

- A list, a menu, a calendar and a popover have a fine line round them. White over a white card, they had their shadow
  alone, and a list read as more rows of the card.
- A list opened with a press marks the chosen option with its tick alone, the same in a `WeSelect` and a `WeCombobox`.
  The combobox made it grey as well. The row under the pointer and the row Return takes are one, in a quiet grey, in
  `WeTagInput`, `WeMentions` and `WeCommandPalette` too; the darker grey comes with an arrow key.
- At a desk the month under a date's field is as wide as the field, up to 420. In a narrow window the month and the
  wheels of a time are of one width, under a field from edge to edge too.
- The arrow of a `WeCombobox` ends where the arrow of a `WeSelect` does.
- A chosen row is as grey as one that is held. It had nearly the grey of the page, and under a pointer that very grey.
- The first and the last row of a `WeTree`, a `WeDataTable`, a `WeAccordion` and `WeAnimatedRows` have the corners of
  the block they stand on, and the rows between them none. A chosen last row reached past the block's corners.
- In a `WeMenu` the row under the pointer and the row the arrow keys are at are one. In a `WeSelect` opened with a press
  the keys go on from the choice made. A `WeCommandPalette` in a narrow window shows the row the keys are at too, but
  not under a finger.
- The ring of the keyboard touches nothing beside it: in a `WePagination`, a `WeBreadcrumb`, a `WeDonutChart` and the
  legend of a `WeMeter`. Each half of a `WeSplitButton` has its own inside the button, and the one round the copy button
  of a `WeCodeBlock` keeps off its edge. On a dark shade of a `WeColorPicker` it is white, and round a square corner it
  is square. In a field with a button in it, a `WeTimeField`, it goes round one of them and no longer round both. In a
  row it is as round as the block, whose corner cut it away beside the words under a field. On a `WeWheelPicker` it
  stands as far in at the sides as at the top.
- A `WeTooltip` stands clear of that ring, and the list of a `WeBoard`'s column no longer cuts it off its first card.
- One's own message is on the light green in care mode too, `WeColors.careLight.lightGreen`. Black on the dark green was
  hard to read.
- The figures of a `WeTimeField` and a `WeDateField` stand as close as in a written time and date. With a finger there was
  wide room round each, and an hour of one figure stood away from its colon.
- The words of a `WeButton` in a bar stand on the line of its title. They hung 2 under it, and 6 with large text.
- The arrow after a short word in a `WeBreadcrumb` stands in the middle between two words, and the first word on the edge
  of what is above and below it.
- A field's name keeps 8 from what is beside it. A long name touched it.
- Where a `WeTextField`'s name stands over its line, a unit, an icon and a button at its end stand on that line. They
  were 6 lower.
- `showWeActionSheet` at a desk opens under the button and no longer over it.
- A letter in a `WeIconButton` takes the button's colour.
- What stands at the end of a `WeTextField` with several lines, a send button say, keeps to the last line. It stayed at
  the top while the field grew.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 1.0.1

### Fixed

- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Added

- `clearable` on `WeDateTimePicker`: the calendar has a button that takes the day and the time away.
- `WeThemeData.lerp`: a theme between two, for an animation from one to the other.

### Fixed

- A style's `side` and `shadows` are drawn round the box of a part, in place of its own line and shadow. They had no
  effect. A calendar, a table, a tab, a row and a link have no box and take neither; in a theme a button of words alone
  does not either.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `WeButton.wide` | `expand` |
| `WeSegmentedButton.expanded`, `WeToggleGroup.expanded`, `WeButtonGroup.expanded` | `expand` |
| `WePagination.count` | `pageCount` |
| `WeStepProgress.current` | `currentStep` |
| `WeRadioGroup.legendText`, `WeCheckboxGroup.legendText` | `labelText` |
| `WeListTile.arrow` | `showChevron` |
| `WeThemeData.stepStyle` | `stepProgressStyle` |
| `WeThemeData.toggleStyle` | `toggleGroupStyle` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `WeStatusView(icon: WeIcons.folder)` | `icon: const WeIcon(WeIcons.folder)`: any widget can be the icon |
| `WeDateTimePicker.onChanged` with a `DateTime` | with a `DateTime?`: null when the day and the time are cleared |
| `RenderWeSurface` | not in the library any more: it had no use outside |

## 0.1.1

### Added

- A skill for coding agents, `we-design-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen WeUI, and a checklist. `dart run skills@ get --skill we-design-ui-screens` puts it in your app.

### Fixed

- The description on pub.dev is short enough to be shown whole.
- New `colors` in `WeThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:we_design_ui/we_design_ui.dart` exports ui_core's `RawNavigationMode`, `RawTapTargetScope` and
  `RawTapTargets`, which the README and the docs tell a page to use. It had to import ui_core for them.
- A toast with an icon and an action has the action under its words, all of it in the middle. It stood beside the icon and
  the words, on the line of neither.

## 0.1.0

The first release: WeUI's parts in light, dark and care mode, for phones and wide windows.
