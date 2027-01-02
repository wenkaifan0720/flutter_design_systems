## 1.8.0

### Added

- `SpectrumPhoneField` takes a phone number of any country, written as people there write it. The country is a button at the start of the field,
  which opens all countries with a search field, and on a phone in a sheet. `countries` are those to choose from, if not all, and
  `topCountries` come first.
- `SpectrumMoneyField` takes an amount with the sign of its currency, where the language has it. With several `currencies` the sign is a button
  with a menu.
- `SpectrumPhoneFormField` and `SpectrumMoneyFormField` are both in a Flutter `Form`. All four need ui_core 3.30.0.

### Fixed

- A data grid without rows opens no menu to copy nothing.
- A data grid whose server finds nothing says "No results". It said "No data".

## 1.7.0

### Added

- `SpectrumDevice` says which device the components have the size for: `desktop`, or `mobile` for a phone and a tablet.
  Set `device` on `SpectrumApp`, on a `SpectrumHost` or in `SpectrumThemeData`. `SpectrumDevice.adaptive(context)` asks
  the device. Without it the size fits the device as before. On a computer that is used with a finger, such as a till,
  `mobile` gives a mouse the same room to press.
- `SpectrumContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a phone a button above the
  page opens the list.
- `SpectrumDatePicker`, `SpectrumDateRangePicker` and `SpectrumCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `SpectrumTimeRangePicker` is a text field for a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.
- **`SpectrumDataGrid` is a table of thousands of rows**, with cells that people select, copy and change, check boxes, groups with
  totals, trees, pinned columns and rows that a server loads. `density` and `quiet` are as in `SpectrumTable`.
- `SpectrumFilterEditor` lets people put conditions together, such as "Due date: before Friday" or "Hours: more than 2", to
  see only the rows they ask for. Each condition is a tag that opens in a popover, or in a sheet on a phone.
  `SpectrumFilterEditor.panel` shows them open below each other, with groups of which all or any count. Your app gets a
  `RawFilterGroup`, tests its rows with it or reads it for a query. It needs ui_core 3.29.0.
- `semanticLabel` names a `SpectrumTagInput` for a screen reader where it has no label.

### Changed

- The `scale` of `SpectrumThemeData` is deprecated for `device`. It goes in 2.0. `SpectrumScale` stays: it is the size
  that a device has.
- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- The edge round the days of a range is as thick at its round ends as over and under the days.
- On a Mac, VoiceOver reads the value of `SpectrumStepProgress` and `SpectrumTimeline` after the name, such as "Payment, done". It
  read the name alone.
- The box that a screen reader outlines for a `SpectrumTag` with both a press and a cross ends where the cross begins.

## 1.6.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A submenu of a `SpectrumMenu` has its own width on a phone, and lies over its menu where there is no room beside it. It
  was squeezed into what was left there. It needs ui_core 3.28.0.
- On a phone held sideways a `SpectrumSideNavigation` and the side of a `SpectrumScaffold` keep clear of the notch. It
  lay over the icons.

## 1.5.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `spectrum-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `SpectrumMentions` opens and closes with a movement, as that of a `SpectrumPicker` does. It was there
  and gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- With larger text the count of a `SpectrumNotificationBadge` and the buttons in a field, such as the plus and the minus
  of a `SpectrumNumberField`, grow too. They kept their size and were hard to read.
- The number of the day or the page that you choose and the icon of a `SpectrumToggleButton` turn white together with
  their ground. For a moment they were white on white.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The check mark of a `SpectrumCheckbox` shrinks as it goes and grows as it comes, as in Spectrum's own components. It
  was there and gone at once.
- With `dialogFrom: null`, a press beside a sheet of `showSpectrumBottomSheet` or `showSpectrumActionSheet` in a wide
  window closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.

## 1.4.0

### Fixed

- Enter in a `SpectrumComboBox` or a `SpectrumTagInput` chooses an option and leaves the focus in the field, so that you
  can type the next one. The field lost the focus and the keyboard.
- The list of a `SpectrumComboBox` and of a `SpectrumTagInput` opens and closes with a movement, as that of a
  `SpectrumPicker` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 1.3.0

### Added

- A finger or a mouse can push the knob of a `SpectrumSwitch` to the other side. Letting go past the middle turns it,
  and so does a quick push. A tap turns it as before.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- On a closed `SpectrumPicker` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `SpectrumSlider` or `SpectrumRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `SpectrumNavigationBar` and a `SpectrumSideNavigation` once, at the selected destination, the arrow
  keys, Home and End move between the destinations, and a screen reader hears tabs with their position, as in a
  `SpectrumScaffold`. It needs ui_core 3.24.0.

### Fixed

- In a `SpectrumToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before,
  it left the toolbar.
- The background, border, corners and shadows in the style of a `SpectrumReorderableList` are only for the row that is
  moved. The handles had them too, at all times.
- The `borderRadius` in a `SpectrumSplitButton`'s style is that of its outer corners, and its `mouseCursor` is used.
  Neither had an effect.
- The `foregroundColor` in a `SpectrumTour`'s style colours its text, and the `textStyle` is its title's. Neither had
  an effect.
- With a `backgroundColor` in its style a selected `SpectrumRadio` keeps its middle, in a `SpectrumRadioGroup` too. It
  was a plain disc.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in a `SpectrumTagInput` over 40 x 40 px, or 40 x 37 in one of several lines. It was
  30 x 30.
- Escape held down in a `SpectrumSearchField` clears it and no more. It also closed the dialog round it.
- A `SpectrumTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A progress circle, a progress bar without a value, a skeleton and a pixel loader rest while they are out of sight,
  which saves battery: scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are
  where they would be.
- A screen reader says on the text field of a `SpectrumComboBox` or a `SpectrumTagInput` whether its list is open.
- A screen reader says whether a `SpectrumMenu` or a `SpectrumPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `SpectrumGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring past
  its own frame.

## 1.2.0

### Added

- `SpectrumStatGroup`: put it round `SpectrumStat`s that are beside each other, and their numbers have the same size.
- The skill `spectrum-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawMenuEntry`, `RawOtpController`, `RawOverlayAnchor`, `RawSheetEdge` and `RawToastController`
  now, so you don't have to import ui_core for them.

### Changed

- Pages scroll more smoothly in a phone's browser. They look the same.

### Fixed

- The space between the steps of a `SpectrumBreadcrumbs` is even now, also beside a short one.
- On a phone a `SpectrumSliverAppBar` without a back button or actions showed its title twice at the top of the page.
  Now the small title comes when the large one has gone.
- The inside of the ring round a picked point in a line or area chart had the page's colour, also on a card. Now it
  shows what is behind the chart.
- A screen reader read text beside a `SpectrumPromptField`, such as the title of a chat, as part of the field's name.
  Now it reads the field on its own.
- A `SpectrumTextField` that grows with its lines and a `SpectrumTagInput` are as high as the other fields, also at
  200 % text size. They were 2 to 6 px higher.
- A `SpectrumActionButton` in a `SpectrumTextField` has 4 px above, below and after it now. It was too near the field's
  edge, with a larger space after it, and a button with a text filled the field at 200 % text size.
- A screen reader now reads the `semanticLabel` of a `SpectrumDateRangePicker`.

## 1.1.1

### Fixed

- An open list of a `SpectrumComboBox` marks its rows as Adobe's own does, and as a `SpectrumPicker`: the chosen row is
  filled as the list opens, and the blue ring comes with an arrow key. It stood round the chosen row of every list, beside a
  second row under the pointer. So does the list of a `SpectrumTagInput`, a `SpectrumMentions` and a
  `SpectrumCommandPalette`.
- In an open list or menu one row at most is filled or ringed, the last one the pointer or an arrow key went to. After an
  arrow key the row under a resting pointer stayed filled.
- The arrow of a `SpectrumTooltip` points at its control where the edge of the screen moved the box aside. It stood in the
  middle of the box.
- What is clear is as even with a shadow as without: on a `SpectrumSurface` whose `fill` lets the page through, the shadow
  of its elevation showed inside the box.
- A press in a `SpectrumOtpField` puts the strong edge round the character's box alone, as in a `SpectrumTextField`; the
  blue ring comes with a key.
- In a `SpectrumNavigationBar` the place under the pointer has a paler ground than the open one. Both had the same.
- The line between two steps of a `SpectrumStepProgress` is one line. It was two halves, and in some widths a seam showed
  between them.
- The words of a `SpectrumTextField`, a `SpectrumPicker`, a `SpectrumSearchField` and a `SpectrumComboBox` stand in the
  middle of their field, by their capitals. They stood 0.7 px over it at the usual text size.
- Round a square piece the ring of the focus is square. Its corners were round.
- The arrow of a `SpectrumPagination` that leads past the first or the last page is pale, and so is a whole one without an
  `onChanged`. They looked as if they worked.
- The numbers of a `SpectrumPagination` stand 8 apart, as Adobe's own buttons in a row, so that the ring round one keeps
  off the next. They stood 2 apart, and it lay on the open page. Round a star of a `SpectrumRating` it is closer, and
  keeps off the stars beside it.
- The ring round one of the joined buttons of a `SpectrumActionButtonGroup`, a `SpectrumToggleButtonGroup` or a
  `SpectrumSplitButton` is whole. Its end lay under the next button.
- The ring round a button, a tool, a link or a cross with a `staticColor` has that colour, as Adobe's own, and so has the
  one round the cross of a filled `SpectrumInlineAlert`. It was blue on every ground.
- What a `SpectrumDatePicker` with `showTime` opens is as wide as its month. It was as wide as the window.
- The focus ring round the first card of a `SpectrumBoard`'s column is whole while the column scrolls. Its top was cut.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- A page scrolls with a growing message until the whole `SpectrumPromptField` is in sight. Near a window's foot its send
  button stayed out of sight under the words.

## 1.1.0

### Added

- `SpectrumThemeData.outlinedButtons`: the variants of a `SpectrumButton` and a `SpectrumSplitButton` that have an edge
  alone where a button doesn't say, as the main, the secondary and the negative one had in the first Spectrum. A
  button's own `fillStyle` goes before it; it is null now where none is given.

### Fixed

- A `SpectrumPromptField` takes its corner from `SpectrumCorners.panel`, and the ring round it and its glow follow. Its
  corners were fixed. In the usual theme it looks as before.
- A `SpectrumSplitButton` takes its corners from `SpectrumCorners.button`. It had round ends whatever the theme said.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- The finest shadow round a card, a select box and a toolbar takes a phone less time to draw. It was so slightly blurred
  that Flutter's renderer took the long way for it, anew for every frame. It looks the same.

## 1.0.0

The names stay as they are until 2.0. Some change once more before that, so that a part, a parameter or a style is called
the same in every look.

### Fixed

- In `SpectrumBreadcrumbs` the button of the steps left out works over its whole width. At its outer edge a press did
  nothing.

### Moving from 0.x

Set the constraint to `^1.0.0` and run `dart fix --apply`. It makes these changes:

| 0.x | 1.0 |
| --- | --- |
| `SpectrumPagination.count` | `pageCount` |
| `SpectrumStepProgress.current` | `currentStep` |
| `SpectrumSegment.showsLabel` | `showLabel` |
| `SpectrumPopover.showsArrow` | `showArrow` |
| `SpectrumDatePicker.showsTime` | `showTime` |
| `SpectrumNumberField.showsStepper` | `showStepper` |
| `SpectrumKbd(label: '⌘K')` | `SpectrumKbd('⌘K')` |

These are yours to make; the analyzer names each place:

| 0.x | 1.0 |
| --- | --- |
| `RenderSpectrumSurface`, `SpectrumRunsInSight`, `spectrumPageMargin` | not in the library any more: they had no use outside |

## 0.2.0

### Added

- A skill for coding agents, `spectrum-ui-screens`: which part to use for what, their names and parameters, what makes
  a screen Adobe Spectrum, and a checklist. `dart run skills@ get --skill spectrum-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet are a modal in the middle: Adobe keeps a tray for small
  screens. On a phone they rise from the foot as before. `dialogFrom` on `showSpectrumBottomSheet` and
  `showSpectrumActionSheet` sets the width; null keeps them at the foot of every window.

### Fixed

- A style's `side` and `shadows` are drawn: the width of the line round a button, a field, a card, a menu or a dialog,
  and shadows of your own. Both had no effect. In a theme they leave out quiet buttons and quiet pickers.
- The words of a toast stand in the middle of the sign before them, and on the line of the action beside them. They
  stood 1.5 over it.
- New `colors` in `SpectrumThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:spectrum_ui/spectrum_ui.dart` exports ui_core's `RawTapTargetScope`, `RawTapTargets` and `RawTypeface`, which
  the README and the docs tell a page to use. It had to import ui_core for them.

## 0.1.0

The first release of the Adobe Spectrum look: grey frames round white panels, black headings, pills that decide and boxes
that work.

- `SpectrumApp` and `SpectrumThemeData`, light and dark, with Spectrum's colours, its two sizes for pointer and finger,
  and the typefaces Frame Sans and Frame Code.
- `SpectrumApp.router` for a router, `SpectrumScaffold.branches` with a navigator for each place, and `SpectrumHost` for
  an app that stands on another app widget.
- The theme takes your accent, corners, scale and typeface. A `SpectrumStyle` changes one kind of part, or one part.
- The parts of Spectrum 2 on ui_core's behaviours, the prompt field with its light and the charts among them, and the
  parts an app needs beside them, such as a board, mentions and an image viewer. The README lists them; each has a page
  with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
