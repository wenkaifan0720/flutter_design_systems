## 5.14.0

### Added

- `HologramContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them.
  On a phone a button above the page opens the list.
- `HologramDatePicker`, `HologramDateRangePicker` and `HologramCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `HologramTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `HologramStat` and `HologramMeter` after the name, such as "Storage, 70%". It read the
  name alone.
- The band behind a range of days has no lines between the days on a narrow phone.

## 5.13.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A screen reader says the hint of an empty `HologramTextField` once. It said it twice.
- A `HologramTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- The button that shows the text of a password keeps its place and the keyboard focus as an error comes. The error's
  sign doesn't take its place any more.
- On a phone held sideways a `HologramNavigationRail` keeps clear of the notch. It lay over the icons.

## 5.12.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `hologram-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `HologramMentions` opens and closes with a movement, as that of a `HologramSelect` does. It was there
  and gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Enter goes through a `HologramTour` from step to step: the focus stays on Next. It was lost after the first step.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- With `dialogFrom: null`, a drag beside a sheet of `showHologramBottomSheet` or `showHologramActionSheet` in a wide
  window doesn't move the sheet any more. It needs ui_core 3.26.0.
- The frame that a `HologramTour` puts round a control follows its corners. It was nearly square round a rounder button. A
  `HologramSurface` has its `radius` also when it has a `light` of its own.
- The words of a `HologramSheet` in the middle of a wide window come once its panel is there and go before it, as in a dialog. They
  stood above the panel while it grew and shrank.
- On the web the light of a row stays in its place as the list of a `HologramCombobox` or a `HologramTagInput` closes. It stood 6 to the
  side for a moment.

## 5.11.0

### Deprecated

- `HologramThemeData.checkboxGroupStyle`. No component uses it: a `HologramCheckboxGroup` uses `checkboxStyle`. It goes
  in 6.0.

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `HologramCombobox` and of a `HologramTagInput` opens and closes with a movement, as that of a
  `HologramSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.10.0

### Added

- A finger or a mouse can push the knob of a `HologramSwitch` to the other side. Letting go past the middle turns it,
  and so does a quick push. A tap turns it as before.
- `HologramSwitchIndicator` has `onChanged`, so that a finger or a mouse can push the switch in a row of your own.
- `HologramListRow` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Hologram in other words and keep all others in the user's language. Extend
  `HologramLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same
  with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Hologram are now in the 30 languages of ui_core, such as "Play" and "Pause". Some of them were in English
  in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you give yourself still
  come first. It needs ui_core 3.24.0.
- Escape in a `HologramSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `HologramSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `HologramSlider` or `HologramRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `HologramNavigationBar` and a `HologramNavigationRail` once, at the selected destination, the arrow
  keys, Home and End move between the destinations, and a screen reader hears tabs with their position, as in a
  `HologramScaffold`. It needs ui_core 3.24.0.

### Fixed

- The text in a `HologramInputGroup`, in an empty `HologramTagInput` and in an empty `HologramMultiSelect` starts 14
  px from the edge, like the text in a `HologramTextField`. It was 12, 8 and 12.
- A widget test in a browser (`flutter test --platform chrome`) of an app with `HologramApp` ends without a pending timer. The
  app waited for its shader, which never comes in a test.
- The options in the lists of `HologramSelect`, `HologramCombobox`, `HologramTagInput` and `HologramMultiSelect` start
  where the text in the field does. They were 2 px further in.
- In a `HologramToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before,
  it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- A `HologramTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `HologramCombobox` whether its list is open.
- A screen reader says whether a `HologramMenu` or a `HologramPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.9.0

### Added

- `HologramStatGroup`: put it round `HologramStat`s that are beside each other, and their numbers have the same size.
- The skill `hologram-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawSortDirection`, `RawSwipeActionsController`, `RawToastController` and
  `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- The first page of an app comes sooner in a browser.
- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before. The page no longer shows
  through the Cancel button of an action sheet.

### Fixed

- On a phone the light and the text of a sheet moved apart while the sheet opened, closed or was dragged, and an action
  sheet lost its text. Now they stay together.
- The space between the steps of a `HologramBreadcrumb` is even now, also beside a short one.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- A number that is too long for a `HologramStat` gets smaller. It broke into two lines.
- A button in a `HologramInputGroup` takes the field's height, 40. It made the field 52. A `HologramTagInput` is 40 on a
  touch screen too, with a tag as without one.
- At 200 % text size a `HologramSelect`, a `HologramDatePicker` and a `HologramTimeField` grow as a `HologramTextField`
  does, to 62. They were 44 to 60.
- In light mode the text and the tick of a chosen row couldn't be read while the row was pressed. Now they can.

## 5.8.0

### Added

- `HologramThemeData.fullMaxRadius`: the most a round end's corner may be, on an icon button, a chip, a badge, a tag in a
  field and a slide to confirm. Null, as before, is half their height; with a small number they are as square as the rest.

### Changed

- With `HologramEffects.outline` under 1 what floats over the page, a menu, a popover, a list, a calendar, a dialog, keeps
  a thin quiet line between its brackets. With brackets alone the words under it were cut in the open. What stands in the
  page keeps its brackets alone.

### Fixed

- With several lines in a `HologramTextField` the `trailing` keeps to the last one, and the words stand in the middle of
  the field. The `trailing` stayed on the first. In large text one line of words stands in the middle too; it was 1 over
  it.
- The list of a `HologramCombobox` and a `HologramTagInput` that opens upwards is as far from its field as one that
  opens downwards. It touched the field.
- The value in the list of a `HologramCombobox` is marked as in a `HologramSelect`'s, and one row at most is lit. In a
  `HologramSelect` opened with a press the first arrow key goes on from the value; it went to the value.
- With square panels a dialog, a sheet, an action sheet, a command palette, a board's cards and a toolbar are square too.
  They kept corners of 2 to 6.
- A `HologramCheckbox` is no rounder than its own corner of 5 where `controlRadius` is over 10. With 26 it was a circle and
  read as a radio button.
- A `HologramStat` with a `history` stands in an `IntrinsicHeight` or an `IntrinsicWidth`, as in a row of tiles that are
  all as tall as the tallest. The layout failed there and nothing showed.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- `HologramDialPicker`: the notch stands clear of the value. At three o'clock it touched one as long as "26.5 °C".
- A picture before a menu's row keeps its shape. A person's round one was squeezed to the width of a sign.

## 5.7.0

### Added

- `HologramEffects.outline`: how much of a part's outline stands between its corners. 1 is the whole line, as before; 0
  leaves a bracket at each corner, as a head-up display marks a thing. Panels, menus, dialogs, buttons, fields and what
  is chosen in a bar have it; the main action, a chip, a tick box and a switch keep their whole line. What stands close
  inside another's frame, a segment that is chosen or a menu's row under the pointer, has its light and no brackets.

### Changed

- `HologramThemeData.controlRadius` reaches the small parts too: a menu's rows, tabs, the places of a bar, tick boxes, a
  field's keys and a message's bubble keep their corners in proportion to it. They kept their own, round among square
  controls. At the default of 10 everything is as it was.

### Fixed

- With less motion the tick of a `HologramCheckbox` and the point of a radio are there with the choice. They were drawn
  over the whole time of the move.
- With a `HologramEffects.rise` over 1 the light under a card, a panel or a dialog ends softly to either side. It was
  cut off in a line at each end.
- An app with corners under 4 (`controlRadius`, `panelRadius`) can use the segmented control, the file upload, a panel
  and the text menu: what stands inside them has no corner below none, which couldn't be drawn.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for 240 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.

## 5.6.0

### Added

- A skill for coding agents, `hologram-ui-screens`: which part to use for what, their names and parameters, what makes
  a screen Hologram, and a checklist. `dart run skills@ get --skill hologram-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showHologramBottomSheet` and `showHologramActionSheet` sets the width; null keeps them at the foot of every window.

### Fixed

- On the web with a screen reader on, a `HologramSearchField` keeps what is typed. Each letter was lost as the clear
  button came. The same goes for a `HologramTextField` with a `semanticLabel` and a `trailing` that comes and goes.
- A key with words at the end of a page's bar stands on the page's margin; it stood 8 outside it.
- New `colors` in `HologramThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:hologram_ui/hologram_ui.dart` exports ui_core's `RawTapTargetScope`, which the README and the docs tell a
  page to use. It had to import ui_core for it.

## 5.5.0

### Added

- `namedRanges` on `HologramCalendar.range` and `HologramDateRangePicker`: ranges to choose by their names, "Last 7
  days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `HologramChip.focusNode`.
- `HologramMenu.align` and `HologramPopover.align`: at the end of a page they can
  end where their button does. They always began with it, and ran on past the page's edge.

### Fixed

- Two months side by side keep both arrows: the one with no month to go to is dim. In `HologramCalendar` it went away,
  and came back as you turned.
- On a phone `HologramCalendar` is as wide as the page. It left room at one side.
- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- The keys of a segmented button, a toggle group and a button group never break inside a word: where the longest word is
  wider than its key, the key's words are set smaller.
- `HologramDisclosure`: a `trailing` too long to stand beside the title goes under it. In a narrow row or with large text
  it ran over the edge.
- `HologramSlider.semanticFormatterCallback`: what a screen reader says for a value. It heard “38%” of a week's 20 hours.
- `HologramDestination.semanticLabel`: what a screen reader says for a place whose icon has a badge. The badge was not heard.
- A screen reader hears a control's name once where its `HologramTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `HologramTagInput` shows its whole hint. It was cut after a few letters.
- A `HologramTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone,
  at once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action. Its action is as large as its words, too.
- Under a mouse the tabs of `HologramTabs`, the options of a `HologramSegmentedButton` and the places of a
  `HologramNavigationBar` and a `HologramNavigationRail` light nothing round a name; an option's words take full ink. A
  press shows as before.
- The names of a `HologramNavigationBar`, a `HologramNavigationRail` and a `HologramScaffold`'s places are one size.
  Where one was too long for its place, it alone was set smaller.
- So are the words of a `HologramSegmentedButton`, a `HologramToggleGroup` and a `HologramButtonGroup`. A key with a
  long word is wider than the others before any is set smaller.

## 5.4.0

### Added

- `HologramSlideToConfirm` and `HologramHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may
  take its time and may fail: the part shows both.
- `HologramMentions` round a text field: people after @, commands after /, each one piece of the text.
- `HologramThumbnail` and `showHologramImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `HologramBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `HologramThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `HologramTextField`: how the text could go on, quieter than what is typed.
- `HologramDataTable.detailBuilder`: rows that open to show more under them.
- `HologramMeter.parts`: a meter of several parts, each in light of its own colour, picked by a pointer, a tap or the
  arrow keys.

### Fixed

- The chosen part of a `HologramSegmentedButton` keeps its look under the pointer.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `HologramScaffold` ends at the top of a phone's keyboard, so a field at its foot stays in sight. An app that
  padded the page for the keyboard itself has the room twice until it takes that out.
- An iPhone's swipe from the screen's start edge goes back from a `HologramPageRoute`.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `showHologramActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen,
  with Cancel out of reach.
- A `HologramTooltip` with only a `richMessage` shows; it never came up.

## 5.3.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `HologramSwap` (a word or an icon changes where
  it stands and its width follows), `HologramAnimatedRows` (rows come, go and move over), `HologramCounter` (a number
  that moves on digit by digit), `HologramArrivingText` (text that arrives in pieces, without moving what is already
  there), `HologramFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `HologramWorkMark` (waiting, working, needs you, paused, done, failed), `HologramCodeBlock` (lines with numbers,
  additions, removals and copying) and `HologramSoundBars` (a recording drawn as bars, to move through or as it is
  made). Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's
  language and a slot in the theme.
- A timeline's entry takes a `mark`, a `HologramWorkMark` for one, in place of its dot. The line makes room for it, at
  any text size.
- The package includes Azeret Mono, a fixed-width typeface, for `HologramCodeBlock`. On the web, Flutter has none of its
  own. Your app's own still wins, in the theme or on the block.

### Fixed

- A destination's name that is too long for its place in a bar or a rail is set a little smaller instead of being cut.
- The count at the end of a `HologramAvatarGroup` reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.
- The arrow beside a `HologramStat`'s change is an icon. It was a letter the look's typeface does not have, so a
  browser showed an empty box until it had fetched another typeface, and went on showing it without a connection.

## 5.2.0

### Added

- `HologramEffects.pitch`: how far apart the scan lines stand, 3 by default; 6 is a coarse raster. The lines are whole
  device pixels on every screen.
- `HologramEffects.fill`: how much of its plane a part shows at rest. At 0 a part is its outline alone; the main action,
  a hover, a press and a choice keep their light.
- `HologramEffects.asStyle` and `HologramEffects.slot` give one kind of part, or one part, effects of its own.
- `HologramSparkline.style`, over the theme's `chartStyle`.
- `HologramThemeData.density`: how compact controls and rows stand, as in the other looks.

### Deprecated

- `HologramThemeData.night` and `.day`, and `HologramColors.night` and `.day`, are `.dark` and `.light`, as in the
  other looks; `isNight` is `isDark`; `HologramLight.night` is `dark`; `inkByDay` is `inkInLightMode`;
  `HologramDayStyle`, `dayStyle` and `defaultDayStyle` are `HologramLightModeStyle`, `lightModeStyle` and
  `defaultLightModeStyle`. The old names still work, and `dart fix --apply` renames them.

### Fixed

- An extended `HologramNavigationRail` always leaves a phone at least 56 of the page beside it, to press on. In larger
  text it grew to 372: on a phone 360 wide it covered the page, and at 320 it ran off the screen.
- The on-screen keyboard no longer covers part of a dialog, a side sheet or the command palette. Where the window is too
  short, as on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or
  a side sheet scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- LICENSE lists the files this package ships. It listed Pixel's.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Hologram: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`,
  a part's `textStyle` or a part's theme. They were looked for in `hologram_ui` and drawn in another font.
- `HologramSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. The app stopped responding.
- `HologramMeter` and `HologramProgress` are 160 wide in a `Row`, which gives them no width. With a meter the app
  stopped responding; the bar drew nothing.

## 5.1.3

- `HologramListRow.trailing` stands under the words, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter value at a large text size. The value ran off the row, and the title was
  gone. A row with room for both looks as it did. Asks for ui_core ^3.12.0.
- The name at the head of an extended `HologramNavigationRail` is whole in larger text: its band grows with it. The feet
  of its letters were cut off.

## 5.1.2

- `HologramFloatingButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.1.1

- A screen reader hears `HologramDatePicker` and `HologramDateRangePicker` once: the name, then the date in full. The
  shorter date drawn in the field was read as well.
- `HologramAvatarGroup` keeps every face's initials whole. `overlap` is now the most the faces overlap: they overlap
  less where the next one's initials would be covered.

## 5.1.0

- `HologramChatBubble` sets its sender's name on the bubble's edge, as the time under the run, rather than 14 in.
- HologramChatBubble writes a sent message's receipt as "15:41 · Read", as the other looks do; it was joined by commas
  ("15:41, Read"). A screen reader still hears the bubble's label.
- HologramPageDots keep one even gap round every dot: where the dots take a tap, the current page's longer dot had less
  room either side than the others, and the row stood off its centre.
- `HologramFileUpload.dragging`: an app that takes drops sets it while a file is over the frame, and its plane and
  dashes light as under a pointer.
- `HologramListRow`: a checkbox, radio or switch in the trailing slot stands its box on the row's end edge, where a
  switch's track ends, its tap target growing toward the words; it stood 6 px short of that edge in its target's middle.
- `HologramNavigationRail`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the
  bar's title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding,
  out of line with the title.
- `HologramChatBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.0.0

Hologram joins the family's numbering: hologram_ui goes from 0.2.0 to 5.0.0, the major every look of the family takes,
so a Hologram app moves with the others from here on, and a change that breaks one waits for the family's next major.

### Moving from 0.2.x

Run `dart fix --apply` first: it renames `HologramSegmented` to `HologramSegmentedButton` and `loadHologramFonts` to
`hologramLoadFonts`, the family's word order. The old names stay, deprecated, until the family's next major. Then:

- **Controls take a finger's reach, at Hologram's own size.** `HologramThemeData.tapTargets` is 32 by 32 for a finger by
  default (`HologramThemeData.defaultTapTargets`, the height of Hologram's menu bar), where it was ui_core's 40, and 24
  by 24 for a pointer; `HologramTheme` declares it round the app unless the app puts its own `RawTapTargetScope` round
  it (`RawTapTargets.material` for Android's 48, `RawTapTargets.cupertino` for Apple's 44). A control drawn under that
  takes a tap over the whole of it, through ui_core's `RawTapTargetPadding`: the faces are drawn as before, and only the
  layout round them grows, where a control needs the room. A checkbox's box, a chip and its cross, a field's key, a
  link, a switch and a page dot take 32 on a phone, where they took 40; a control drawn at least that size keeps its
  size and spacing. A toolbar's and a segmented control's parts take a tap over the frame's room above and below them. A
  layout that counted on a control's old size (a row of fixed height, a stack placed by hand) may need the room now.
- **Info keeps apart from the statuses.** Info is the hologram's own hue unless that hue lies near success, warning or
  danger: then info is blue, so a note never reads as a warning or a fault (at a hue of 75, info and warning were all
  but one colour). An app on the default hue sees no change.

### Fixed

- A time field's label is read once to a screen reader, where it was read twice.
- A multi-select's label is read once: its key is named as its field, and what is chosen is its value, where the label
  was read twice.
- A timeline entry's time goes under its title where the two do not fit on one line (a long time, large text, a phone),
  where it ran past the entry's edge.
- `hologramLoadFonts` loads the Lucide icon font Hologram's parts draw their glyphs from, as well as Sora, so a widget
  test, or an app that loads its fonts on demand, draws each glyph where it drew an empty box.

## 0.2.0

- A dialog's or a command palette's route materialises the piece of light it opens:
  `HologramMaterialize.maybeOf(context)` gives how far it has built, null outside one. An app's own route wraps what it
  shows in a `HologramMaterialize` of its animation, and a dialog inside builds with it.
- Building with the route is a choice, `HologramMerge`: `separate` stands the part whole from its first frame. Choose it
  with a `HologramMergeScope` over a subtree or one part, or by kind in `HologramThemeData.merges` (`HologramMerges`:
  `HologramDialog`, `HologramCommandPalette`). The nearest choice wins. Every default is as in 0.1.2, and nothing draws
  differently.

## 0.1.2

- `HologramLocalizations`: Hologram's own words an app gives in its language, for now a carousel's play and pause keys,
  which a carousel left at its default names reads.
- `loadHologramFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load. Asks for ui_core ^3.7.0.
- The weeks of two months side by side stand level when one of them has no key to turn by (the first and last months).

## 0.1.1

- A part's emitter is its own bottom edge. Nothing is drawn under a card, a field or a key but a few pixels of light
  pooled there, so cards stacked on cards show no line between them, and keyboard focus burns the bottom edge into a
  bar across its straight width (it was a shorter bar a few pixels under the part).
- By day a part's light stays in its shape but for its lit rim: an error's red haze no longer lies over the field's
  label, nor shows square corners where a scroll view clips it.
- Before the shader has loaded (and in widget tests) the plain stand-in paint draws the focus bar too.

## 0.1.0

- First release: Hologram, controls drawn as projected light from one fragment shader (Impeller, Skwasm and CanvasKit),
  compiled before the first frame.
- `HologramApp` on `WidgetsApp`, `HologramTheme` with one palette by night and by day (or a hue and chroma of your own,
  and by day a vivid or a Classic deep-ink drawing of dense light: `HologramDayStyle`), `HologramEffects` (full
  projection, calm, plain) with five dials, and Sora for every word.
- Buttons, icon button, text field, checkbox, radio group, switch, slider, select, menu, tabs, chip, card, list row,
  dialog, toast and progress bar on ui_core's behaviours. States draw in the light: hover lifts the edge, a press
  pulses, focus lights a beam under the control, an error turns the light red.
- Dialogs, menus and toasts build up from their emitter line and lean with the pointer (depth). Reduce Motion stops
  every motion; at rest nothing draws a frame.
