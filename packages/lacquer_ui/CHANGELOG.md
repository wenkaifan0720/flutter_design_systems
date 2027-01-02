## 5.16.0

### Added

- `LacquerContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them.
  On a phone a button above the page opens the list.
- `LacquerDatePicker`, `LacquerDateRangePicker` and `LacquerCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `LacquerTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `LacquerSparkline` and `LacquerMeter` after the name, such as "Storage, 70%". It read the
  name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.
- The band behind a range of days has no darker lines between the days on a narrow phone.
- A long date in a `LacquerDatePicker` or a `LacquerDateRangePicker` goes on in a second line. Its end was cut.

## 5.15.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A row that is lifted out of a `LacquerReorderableList` leaves the line above it in the list. It took the line along.
- The page of `LacquerPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A screen reader says the hint of an empty `LacquerTextField` once. It said it twice.
- A `LacquerTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A screen reader hears the error of a `LacquerRadioGroup`, a `LacquerNumberField` and a `LacquerTimePicker` once as it
  comes, and stays in the field meanwhile. It needs ui_core 3.28.0.
- **A `LacquerNavigationDrawer` scrolls in a low window, such as that of a phone held sideways.** The last
  destinations ran out of it, where nobody could reach them.
- On a phone held sideways it and a `LacquerNavigationRail` keep clear of the notch. It lay over the icons.
- A screen reader finds the words of an `error` widget once, with its field. It read them a second time under it.

## 5.14.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `lacquer-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `LacquerMentions` opens and closes with a movement, as that of a `LacquerSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `LacquerPullToRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The arrow of a `LacquerCombobox` stands as far from the end as that of a `LacquerSelect` and the calendar of a date field. It was 2 px nearer, and 4 px in the compact density.
- The README's table names only components the package has. It also listed a floating action button.
- With `dialogFrom: null`, a drag beside a sheet of `showLacquerBottomSheet` or `showLacquerActionSheet` in a wide
  window doesn't move the sheet any more. It needs ui_core 3.26.0.

## 5.13.0

### Fixed

- The list of a `LacquerCombobox` and of a `LacquerTagInput` opens and closes with a movement, as that of a
  `LacquerSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.12.0

### Added

- The package exports `RawTapTargets` now, the class for the size of a tap area that `RawTapTargetScope` takes, so you
  don't have to import ui_core for it.
- A finger or a mouse can push the knob of a `LacquerSwitch` to the other side, also in a `LacquerSwitchListTile`.
  Letting go past the middle turns it, and so does a quick push. A tap turns it as before.
- `LacquerSwitchIndicator` has `onChanged`, so that a finger or a mouse can push the switch in a row of your own, and
  `LacquerStateSprings` has `thumb` for a switch that you draw yourself.
- `LacquerListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- Escape in a `LacquerSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `LacquerSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `LacquerSlider` or `LacquerRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `LacquerNavigationBar`, a `LacquerNavigationRail` and a `LacquerNavigationDrawer` once, at the selected
  destination, and the arrow keys, Home and End move between the destinations, as in a `LacquerScaffold`. It needs ui_core
  3.24.0.

### Fixed

- With a mouse the text in a `LacquerSelect`, a `LacquerDatePicker` and a `LacquerDateRangePicker` starts where that
  in a `LacquerTextField` does. It was 2 px further in.
- With a mouse the options in the lists of `LacquerSelect`, `LacquerCombobox` and `LacquerTagInput` start where the text
  in the field does. They were 2 px further in.
- In a menu and a select, letters typed quickly spell the start of an item.
- In a `LacquerToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it. Before,
  it left the toolbar.
- The `foregroundColor`, `textStyle` and `padding` in the theme's `switchStyle`, `checkboxStyle` and `toggleStyle`
  reach the row of a `LacquerSwitchListTile` and a `LacquerCheckboxListTile`. Only the control had them.
- The `side` in a `LacquerFileDrop`'s style, or in the theme's `textFieldStyle`, is its border in every state. It
  showed only while the file drop was disabled or had an error.
- A `LacquerSelect` and a `LacquerListTile` use the `backgroundColor` and `foregroundColor` in their style and in the
  theme's. They had no effect.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in a `LacquerTagInput` over 40 x 40 px, or 40 x 38 in one of several lines. It was 36
  x 36.
- The menu of a `LacquerSplitButton` opens and closes with the movement of a `LacquerMenu`. It opened at once, and stood
  there for a quarter of a second when you closed it.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `LacquerTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `LacquerMenu` or a `LacquerPopover` is open, on the button that opens it.
- A screen reader says whether the calendar of a `LacquerDateTimePicker` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.11.0

### Added

- `RawStatGroup`: put it round `LacquerStat`s that are beside each other, and their numbers have the same size.
- The skill `lacquer-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCorner`, `RawCornerScale`, `RawCorners`, `RawDataTableController`,
  `RawDensity`, `RawOtpController`, `RawSheetEdge`, `RawTapTargetScope`, `RawToastController` and
  `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- In a browser, pages scroll more smoothly on a phone, and the first visit to an app has shorter pauses. This doesn't
  change how your app looks.

### Fixed

- The space between the steps of a `LacquerBreadcrumb` is even now, also beside a short one.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- In light mode the text on something that turns to lacquer or brass couldn't be read for a moment: a calendar's day, a
  page number, a segment, a chip, the menu of a menu bar, the part of a date that you type in and the destinations of
  the navigation. Now it can be read all the time.
- The gap round the points of a line or area chart, between the slices of a pie chart and round a sparkline's end had
  the page's colour, also on a card. Now it shows what is behind the chart.

## 5.10.1

### Fixed

- With several lines in a `LacquerTextField` the `trailing` keeps to the last one, and the words stand in the middle of
  the field. The `trailing` stayed on the first.
- The list of a `LacquerCombobox` and a `LacquerTagInput` is as far from its field as a `LacquerSelect`'s, below it and
  above. It was 6 closer and touched the field from below.
- The value in the list of a `LacquerCombobox` is marked as in a `LacquerSelect`'s: lit only once the pointer or an
  arrow key is on it.
- The arrow of a `LacquerSelect` turns up while its list is open, as a `LacquerCombobox`'s does. With less motion both are
  there at once.
- The part of a `LacquerSplitButton` under the pointer lights up to the button's own outline. With a round `shape` it was a
  square that stood out past the end.
- A `LacquerTag`'s pointed ends are cut, and a `LacquerBadge` is round, at most as deep as the theme's corner scale's
  `fullMaxRadius`. They kept their own cut, whatever the scale.
- With smaller medium corners than the look's own a `LacquerWorkMark` is cut less, as a card is, and the tight corners of
  a `LacquerMessageBubble` in a run are never rounder than its others.
- `LacquerColors.from` and `LacquerThemeData.from` give the border of an empty control (`lineStrong`) the `metal` they are
  given. Fields and segments kept a gold line among an app's own.
- The inlaid line of a part that a style gives cut corners keeps its distance along the cut, where it came too near, and
  the place that opens for a card in a `LacquerBoard` has the outline of the card's style.
- The columns of a `LacquerBoard` have the small corner step of their cards. They had the medium one, round about cards
  that are nearly square.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 5.10.0

### Added

- `LacquerColors.shagreen` and `LacquerColors.focusOverlay` can be set, in the constructor and in `copyWith`: the colour of
  a switch that is on, and the polish of a field that is typed in. Both were the look's own green and gold in every
  lacquer.
- `LacquerCard` reads `shadows` from its style and from `LacquerThemeData.cardStyle`, a glow round a card for example. It
  has none unless given; a card inside another frame takes only its own. For one or two cards on a page, not for a list:
  a phone draws a blur along stepped corners anew in every frame.
- `LacquerMenuItem.checked`: the choice in force has heavier text and a brass check at the end of its row, as a select's
  chosen item, in `LacquerMenu`, `LacquerContextMenu` and `LacquerMenuBar`. The rows' texts keep one edge, and a screen
  reader says that it is chosen.

### Fixed

- In a round theme the box of a `LacquerCheckbox` keeps a square's corners, 5 at the most. It became a circle and read
  as a radio. Its own style still says otherwise.
- On a phone the button in a `LacquerScreen`'s footer is as wide as the page, as the buttons in a sheet's footer are. It was
  as wide as its words, in the middle.
- A `LacquerWorkMark` keeps its stepped corners with `LacquerStep.notch`. On so small a plate two corners cut square left a
  cross.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for as long as it
  otherwise moves, 300 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- In a `LacquerDataTable` with checkboxes the one over the rows stands over theirs, and a heading over its cells. They
  stood 2 and 4 further in. In a round theme what is under the pointer no longer covers the line at a corner.
- The agent skill's pagination example starts at the first page. It started at page 0, which is an error in a debug
  build, and marked no page.

## 5.9.0

### Added

- A skill for coding agents, `lacquer-ui-screens`: which part to use for what, their names and parameters, what makes
  a screen Art Deco, and a checklist. `dart run skills@ get --skill lacquer-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, with no grip. The bottom sheet did
  so from 1024, as a dialog of its own; the action sheet stood at the foot. What is typed in one stays when the
  window's width changes. On a phone they rise from the foot as before. `dialogFrom` on `showLacquerBottomSheet` and
  `showLacquerActionSheet` sets the width; null keeps them at the foot of every window.
- A `LacquerScreen` stands in the middle of a wide window, with its bar and its footer. It stood at the start.
  `alignment` stands it elsewhere: `AlignmentDirectional.topStart` where it was.

### Fixed

- A screen reader hears the number of a `LacquerNumberField` once, on the field that has its name. It heard it twice, and the
  field to type in had no name.
- `LacquerSlideToConfirm` fills its track to the far side of the knob, and all of it once the knob is at the end. The
  fill stopped half-way under the knob.
- The action of a toast stands on the line of its message. It stood up to two pixels beside it. Beside several lines it
  stands in their middle, as before.
- New `colors` in `LacquerThemeData.copyWith` change the text's colours alone. The sizes and weights you had set in the
  `textTheme` went back to Lacquer's own.
- A key with words at the end of a page's bar stands on the page's margin; it stood 8 outside it.
- `package:lacquer_ui/lacquer_ui.dart` exports ui_core's `RawCarouselController`, `RawForm`, `RawGlyph`, `RawGlyphs`,
  `RawMotion`, `RawNamedPalette`, `RawStyle`, `RawTextField`, `RawThemeExtension`, `RawThemeExtensions` and
  `RawTypeface`, which the README and the docs tell a page to use. It had to import ui_core for them.
- The line inlaid in the chosen place of a `LacquerNavigationBar`, a rail and a side column goes all the way round. It was
  open at the foot, as on a tab, which stands on a line of its own, and the tile looked cut off. In the bar and the rail
  it runs along an outline of your own, as it does in the side column.
- Keyboard focus on the chosen place of a side column can be seen: its two lines stand further in. They lay on the line
  inlaid in the tile.
- An iPhone's Reduce Motion reaches the page change, the spinner, the skeleton and a tree's arrows. They moved on; only
  Android's setting and the web's reached them.

## 5.8.0

### Added

- `namedRanges` on `LacquerCalendar.range` and `LacquerDateRangePicker`: ranges to choose by their names, "Last 7
  days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `LacquerChip.focusNode`.
- `LacquerPopover.alignEnd`: a popover whose key stands at the end of a page ends where the key does. It ran on past the
  page's edge.

### Fixed

- On a phone wider than 432 a calendar is as wide as the page. It left room at one side.
- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `LacquerTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A `LacquerTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- The frame of a `LacquerToggleGroup` shows at its top and foot too. Its toggles lay over it.
- A long `LacquerTextField` hint ends in an ellipsis inside its box. In a field that grows with its text it ran on
  below.
- Under a mouse a tab of `LacquerTabBar` shows its words in full ink, and nothing is laid under them. A
  `LacquerSegmentedButton` stays as it is.
- On the web without WebAssembly a page with cards scrolls as smoothly as one without. For each step of a scroll the
  browser drew every card's stepped outline again on the processor, about 25 pictures; now it draws none.
- Fields, selects, date and time pickers, number fields and tag fields are as high as `metrics.controlHeight`, as its
  documentation says: 44, like a button beside them. They were 48, whatever you set.
- `LacquerSegmentedButton` keeps its segments on one line in a row. Where their words measured a fraction of a pixel, it
  put them under each other.

## 5.7.0

### Added

- `LacquerSlideToConfirm` and `LacquerHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may
  take its time and may fail: the part shows both.
- `LacquerMentions` round a text field: people after @, commands after /, each one piece of the text.
- `LacquerThumbnail` and `showLacquerImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `LacquerBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `LacquerThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `LacquerTextField` and `LacquerTextArea`: how the text could go on, quieter than what is typed.
- `LacquerDataTable.detailBuilder`: rows that open to show more under them.
- `LacquerMeter.parts`: a meter of several parts, each a lacquer of its own, picked by a pointer, a tap or the arrow
  keys.

### Changed

- The documentation calls this design system Art Deco now. The package and its classes keep their names.

### Fixed

- The chosen part of a `LacquerSegmentedButton` or a `LacquerToggleGroup` keeps its look under the pointer.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `LacquerPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in
  a preview. It asked the device alone.
- A `showLacquerActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen,
  with Cancel out of reach.

## 5.6.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `LacquerSwap` (a word or an icon changes where
  it stands and its width follows), `LacquerAnimatedRows` (rows come, go and move over), `LacquerCounter` (a number that
  moves on digit by digit), `LacquerArrivingText` (text that arrives in pieces, without moving what is already there),
  `LacquerFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `LacquerWorkMark` (waiting, working, needs you, paused, done, failed), `LacquerCodeBlock` (lines with numbers,
  additions, removals and copying) and `LacquerSoundBars` (a recording drawn as bars, to move through or as it is made).
  Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's language
  and a slot in the theme.
- A timeline's entry takes a `mark`, a `LacquerWorkMark` for one, in place of its dot. The line makes room for it, at
  any text size.
- The package includes Courier Prime, a fixed-width typeface, for `LacquerCodeBlock`. On the web, Flutter has none of
  its own. Your app's own still wins, in the theme or on the block.

### Fixed

- The faces of a `LacquerAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size.
  The count at its end reads "+2" from right to left too; it read "2+".
- `LacquerDateRangePicker` writes a range outside this year in the language's own order, as the date field does: "Sep
  7 – Dec 18, 2027", "2027年9月7日" in Chinese. It put the year after the day in every language.
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.5.3

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The example's Silver preset (`example/lib/presets/lacquer_presets.dart`): silver in place of brass, on a neutral
  black in dark mode; in light mode a cool paper and black lacquer for the main button.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Lacquer: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`, a
  part's `textStyle` or a part's theme. They were looked for in `lacquer_ui` and drawn in another font. To name one of
  Lacquer's own fonts, write it in full: `packages/lacquer_ui/Marcellus`.
- `LacquerSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.

## 5.5.2

- `LacquerAppBar`: a title too long for its two lines keeps the feet of its letters. Its line cut them off. Asks for
  ui_core ^3.12.0.

## 5.5.1

- `LacquerAvatarGroup` keeps every face's initials whole. The faces overlap by 30%, as before, but less where the next
  one would cover a face's initials.
- `LacquerMeter` puts its figure under its label where the two don't fit side by side. A long figure (German at twice
  the text size) overflowed the line.
- `LacquerTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.5.0

- `LacquerTabBar`'s chosen plaque stands on the bar's rule, as its arch trim (open at its foot) means; it floated 7
  above it.
- `LacquerSegmentedButton` draws a hairline between two plain segments side by side; without it two labels read as one
  ("Low Normal"). The chosen plaque is its own edge, so none stands beside it.
- `LacquerMessageBubble` sets the sender's name on the bubble's edge, as the time under the run, rather than in line
  with the text.
- A `LacquerScreen` whose body holds its own scroll view (`scroll: false`) runs it down to the page's foot; 24 of page
  under it cut its last row off above a blank band.
- `LacquerBreadcrumb`: the current place stands in the room a link's plate takes round its words, so the lozenges stand
  evenly between the places. The current place stood 8 nearer its lozenge than the links did.
- `LacquerNumberField`: the − and + plates stand as tall as the well between them (48, taller as its figures grow). They
  stood at the control height, 4 short of the well.
- `LacquerFileDrop.dragging`: an app that takes drops sets it while a file is over the well, and its dashed brass rule
  comes up to full strength and half again as heavy.
- A `LacquerListTile` with a `value` and `onTap` is a setting pressed to change: its title stays in the body, not a fact
  row's quiet key, and it stands 56 tall, as the switch and checkbox list tiles do.
- `LacquerListTile`: a control at the end of a row that presses (its menu key, a switch) keeps a node of its own, so a
  screen reader reaches it apart from the row and its press runs it, not the row. It was merged into the row's node.
- `LacquerMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.4.1

- `lacquerLoadFonts` loads the Lucide icon font Lacquer's parts draw their glyphs in, as well as its faces, as
  `comicLoadFonts` does. A test that loads the faces drew each glyph as an empty box.

## 5.4.0

- A frame tells the parts in it where they stand: `LacquerGroundScope.maybeOf(context)` gives the ground (a card, a
  dialog and a sheet are `LacquerGround.framed`), null on the page, and `LacquerNest.maybeOf(context)` says a part
  stands inside a frame's outline, as a row in a group whose rows the theme outlines. `LacquerNest` is on the main
  library. An app that draws a frame of its own wraps its content in a `LacquerGroundScope` (and its rows in a
  `LacquerNest`), and the parts inside step down as in the look's own.
- Stepping down (a button keeps its filet and leaves the corner hardware to the frame, a card takes one string, a row in
  a nest draws no outline of its own) is a choice, `LacquerMerge`: `separate` wears the part's ornament and outline
  whole, as on the page. Choose it with a `LacquerMergeScope` over a subtree or one part, or by kind in
  `LacquerThemeData.merges` (`LacquerMerges`: `LacquerButton`, `LacquerCard`, `LacquerListTile`). The nearest choice
  wins. Every default is as in 5.3.1, and nothing draws differently.

## 5.3.1

- Legends and initials printed in capitals follow the language in force: a Turkish or Azerbaijani i keeps its dot (İ),
  and Greek capitals drop their accents. `lacquerCaps` reads it there (a Text's own locale first), and
  `LacquerAvatar.initialsOf` takes an optional `locale`. A screen reader hears the words as written. Asks for ui_core
  ^3.7.0.
- `lacquerLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.3.0

- Five optional frames, metal set into the lacquer of cards, dialogs, sheets and the band under an app bar. The frame
  as drawn (ribbed, a double setback, brass) is unchanged.
  - Two inlay bands: `LacquerFrame.diamondChain` and `LacquerFrame.cloudScroll`, laid in a band 12.5 deep from a
    keystone at each edge's middle, open or dense (new `LacquerPitch`, on `LacquerOrnament.pitch`). Under an app bar
    their band stands 14.
  - Two corner mounts on new `LacquerOrnament.mount`: `LacquerMount.palmette` and `LacquerMount.mitredCap`, alike at
    every corner and lit from the reading start, so they mirror right to left. A card and a dialog make room for one
    inside; a card in a list, a card inside another and a surface too small for it go without.
  - A split rail on new `LacquerOrnament.structure`: `LacquerStructure.splitRail` breaks the inner string at the
    middle of each side, with a diamond at each end and two bars across the break; under an app bar it breaks the
    lower string. A sheet's open foot keeps both lower rails.
  - The mounts and the split rail compose with every frame, the older frets too.
- New `LacquerFrameSlots`: a card, a panel, a dialog, a sheet or an app bar's band picks its own frame, pitch, mount
  and structure on its style, over the theme's.
- `LacquerOrnament.quiet` and `.plain` carry no mount and an unbroken string, as before.
- For parts built on the package (`lacquer_parts.dart`): `LacquerFrameChoice`, `lacquerOutlineCut`,
  `lacquerFrameBandHeight` and `LacquerFrameMetrics.mountRoom`, and `lacquerPaintFrame`, `lacquerPaintOutlineFrame`
  and `lacquerPaintFrameBand` take the new options.
- On Flutter 3.50, Escape closes a menu or a popover at once again when the pointer rests on the key that opened it:
  the key's hidden tip no longer takes the Escape first.
- The gallery has a Frames page: compose a band, a mount and a structure on the parts that wear a frame.

## 5.2.0

- In dark mode the brass main key is inlaid flush: a flat polished field level with the lacquer inside the frames'
  brass hairline, in place of a raised plate with a lit top and a shaded foot. New `LacquerPlate.flush`.
- Inside a frame the ornament steps down: a `LacquerCard` in a card, a dialog or a sheet draws one string for its frame (new `LacquerCardOrnament.single` asks for it on the page, for a tile beside a showpiece card), and a
  button there keeps its border and filet and leaves the corner hardware to the frame. New `LacquerGroundScope` and
  `LacquerGround` say what the parts under them stand on; the card, the dialog and the sheet set it, and an app's own
  frame can. With no scope a part is on the page, as before.
- In light mode a menu's and a suggestion list's shadow lies closer to the page (blur 10, 4 down; was 18 and 8).
- New `LacquerAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `LacquerDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader
  hears its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `LacquerFieldset` and `LacquerCheckboxGroup<T>`: controls that answer one question share one legend, one note
  and one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `LacquerToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right
  to left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text
  field keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- `LacquerDisclosureGroup` keeps one section open through ui_core's `RawAccordion`, and its headings take Up, Down,
  Home and End.
- `LacquerCheckboxListTile` takes `mixed` and `isError`.
- A `LacquerIconButton` given a letter for a glyph ("B") shows it in brass while `selected`, as it shows an icon.
- New `LacquerStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
- `LacquerStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `LacquerMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `LacquerGauge`: a reading on an inlaid arc: a band of the sunk ground edged in gilt hairlines, the reading in
  lacquer along it to a gilt lozenge. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do,
  and `valueFormat` writes the reading and the scale's ends with their unit (else a whole percentage of the scale). A
  screen reader hears one node: `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `LacquerHeatmap`: a grid of values as square lacquer tiles inlaid with a gilt hairline, four steps from the sunk
  ground to the lacquer; the picked cell framed in a stepped gilt rule. A mouse shows the cell under it, a tap holds
  one, a finger scrubs along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's
  ends (with Control or Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence
  about the data, or the picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own
  cell. Built on ui_core's `RawHeatmap`.
- New `LacquerScatterChart`: points against two scales as gilt-edged lozenges, discs, squares and triangles over the
  deco frame's double gilt rule; the picked one ringed by a second gilt rule. Each series has its own mark as well as
  its own ink. A mouse shows the nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left and Right
  step through a series' points and Up and Down move between series. A screen reader hears `semanticLabel` and a
  sentence about the data, or the picked point, and Show data table when `onShowTable` is given. Built on ui_core's
  `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `LacquerRulerPicker`: a value picked on a ruler, gilt ticks where a number stands and inlaid hairlines between,
  the value over the scale and a slim lacquer bar edged in gilt over the middle. A drag moves the scale and a fling
  coasts onto a step. It is one Tab stop: the arrows step it (mirrored right to left), Page Up and Page Down
  `majorEvery` steps, Home and End go to the ends, and a screen reader hears a slider. Built on ui_core's
  `RawRulerPicker`.
- New `LacquerDialPicker`: a value picked round the gauge's gilt-edged band, as `LacquerGauge` reads one, the band in
  the tone up to the value and a gilt lozenge at the value. A press or a drag points it at the pointer; the arrows, Page
  Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's `RawDialPicker`.
- New `LacquerDateTimePicker`: a day and a time typed in one lacquer well, each figure on a plaque as the keys reach
  it, a calendar button at its end that opens the month and the time in a lacquer panel. Each figure is a stop the
  arrows step and digits type; OK sets the day and the time at once, Cancel or Escape leaves the value as it was.
  Built on ui_core's `RawDateTimeField` and `RawDateTimePicker`. Where the day and the time do not fit on one line
  (large text, a narrow phone), the time goes under the day, and a day wider than the field breaks after a separator.
- New `LacquerTour` and `LacquerTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is a lacquer panel, Next the primary button. Next
  takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when the tour ends; a
  screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and nothing under it.
  With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is exported with the
  parts.
- `LacquerContextMenu` takes `mergeSemantics`: what it holds and its Show menu are heard as one node, for a child that
  is one thing (a message, a file's tile); a `LacquerMessageBubble` in one reads as one sentence with Show menu as its
  action. `regionLabel` names the region a child of several parts stands in.
- `LacquerScatterChart` and `LacquerHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- The room beside a chart's scale grows with its values ("2 h 40 min"), and a long series name takes a second line in
  every chart's key; both ran past the chart.
- `LacquerBadge` writes its count in the reader's digits (١٢ in Arabic).
- On the web (CanvasKit and skwasm), a plate with a rim round a see-through face (a list tile given a `shape` with a
  side, a plaque fading in as it is chosen) filled that face with the rim's colour: the ring came back without its hole.
  The ring is now one even-odd path, cut on every renderer. Every release since 2.0.0 had this fault.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `LacquerRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `LacquerGauge` and a `LacquerDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis, and the two ends of the scale are written at one size.
- `LacquerTour`'s card has its edge all the way round.
- In a right-to-left language `LacquerBanner`'s padding mirrors.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `LacquerButtonGroup`, `LacquerToggleGroup`, `LacquerToolbar` or `LacquerPagination` longer than its
  room scrolls with no scrollbar over its buttons.
- A `LacquerTabBar` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower; it
  opened on the first tabs, the chosen one out of sight.
- Buttons, split buttons, button and toggle groups, segmented controls, chips, text and number fields, selects, tag
  inputs and the date and time fields grow with the reader's text. They kept close to their own height while the text
  doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it from another.
  Each takes the room its line gains, so the controls of a row stay one height, and at the normal text size each is as
  tall as it was.
- Each step of a `LacquerTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `LacquerRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- A `LacquerListTile` stands as tall as its lines in a loose box, and so does a `LacquerSwipeRow` round it: a swipe
  uncovers an action as tall as the row. In a box with room to spare (a page's middle, a preview) the row took all of
  it, and a swipe slid in a page-tall action.
- A select and a date field answer a finger as soon as it is down: the wash a pointer brings lies over the well while
  it is held. They showed nothing until the menu or the calendar opened.
- `LacquerCheckbox` and `LacquerRadio` take `isError`; `LacquerRadioGroup`, `LacquerNumberField` and
  `LacquerTimePicker` take `errorText`, written under them as a `LacquerField` writes it. In error a checkbox's or a
  radio's bezel and a drum well's border take the danger lacquer, a number field sets the seal at its well's end as a
  text field does, and a screen reader hears the part as invalid.
- A `LacquerField` in error now marks the part inside it: a checkbox, a radio, a number field, a text field, a select,
  the date and time fields, a code field, a combobox, a tag field and the drums each show the error and are heard as
  invalid. Before, only the label and the message showed it.
- A file drop in error draws its dashes in the danger lacquer; before, only the message under it showed the error.

## 5.0.1

- A switch answers the pointer: its ebony track lifts and its brass knob polishes. By day the track's lift did not
  show.
- A checkbox's and a radio's well lifts further under the pointer, enough to read on so small a part.
- A tab off the plaque takes a faint polish under the pointer, and its words sink a pixel under a press, as a key's do.
- A page's lozenge in `LacquerPageDots`, a carousel's too, takes a faint polish of brass under the pointer and more
  of it, a size smaller, while held. It answered neither. The shown page's lozenge stays as it is.
- While the plaque slides to another tab, each word is light where the plaque is under it and dark where the page is:
  the words no longer fade to a pale tone on the page half way.
- Keyboard focus on a wide part (a list's row, a disclosure, a table's and a tree's row, a carousel): the two brass
  lines at its ends run most of its height and are 2 px wide, so they read across the row's width.
- A reorderable row's grip shows the keyboard's focus: the brass lines either side of it. Tab reached the grip
  before and nothing showed.
- The radio the first Tab reaches shows its focus, whatever came before. After a pointer's press on a page since
  left, on a page with no other control, a radio group missed the key that brought the focus and showed nothing
  until the next key.

## 5.0.0

Lacquer stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on lacquer_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `lacquer_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** lacquer_ui depends on ui_core and lucide_icons_flutter alone. An app that uses
  Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`LacquerApp` and `LacquerTheme` no longer install Material's and Cupertino's words.** Lacquer's parts need none.
  An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  LacquerApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const NotesPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `LacquerColors`: `ground`, `ink`, `inkMuted`, `inkDisabled`, `inkOutside` and `wash` (`background`, `text`,
    `textMuted`, `textDisabled`, `textOutsideMonth` and `focusOverlay`); `ground:` on `LacquerColors.from` and
    `LacquerThemeData.from` (`background:`). The `LacquerColors` constructor takes `background`, `text`, `textMuted` and
    `textDisabled` as required, as 4.1 asserted one of each pair.
  - `LacquerCheckFace`, `LacquerRadioFace`, `LacquerSwitchFace` and `LacquerGroupRadioFace` (`LacquerCheckIndicator`,
    `LacquerRadioIndicator`, `LacquerSwitchIndicator` and `LacquerGroupRadioBuilder`).
  - `LacquerEntryText.words` (`style`, now required) and `LacquerMenuRow.lit` (`highlighted`).
  - `LacquerWashShape` and `lacquerPaintWash` (`LacquerOverlayShape` and `lacquerPaintOverlay`).
  - In `lacquer_parts.dart`: `lacquerMonogramFace`, `lacquerMonogramInk`, `lacquerWords` and `lacquerWordsOf`
    (`lacquerMonogramBackground`, `lacquerMonogramForeground`, `lacquerText` and `lacquerTextOf`);
    `lacquerPaintCheck(night:)`, `lacquerSelectionPlate(rim:)` and `lacquerPlaque(ink:)` (`dark:`, `bordered:` and
    `foregroundColor:`, now required).

### Also in 5.0.0

- A `LacquerPage`'s and a `LacquerPageRoute`'s page is a new screen to a screen reader: the route scopes its semantics,
  as a `MaterialPageRoute` does. In 4.x a push or a pop was not heard as a move to another screen.
- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view at a large text size it ran past the bottom.

## 4.1.0

Plain names and plain docs. Nothing breaks: every old name still works, marked deprecated, and `dart fix --apply`
moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `LacquerColors`: `ground` is `background`; `ink`, `inkMuted`, `inkDisabled` and `inkOutside` are `text`,
    `textMuted`, `textDisabled` and `textOutsideMonth`; `wash` is `focusOverlay`. `ground:` is `background:` on
    `LacquerColors.from` and `LacquerThemeData.from`.
  - `LacquerCheckFace`, `LacquerRadioFace` and `LacquerSwitchFace` are `LacquerCheckIndicator`,
    `LacquerRadioIndicator` and `LacquerSwitchIndicator`; `LacquerGroupRadioFace` is `LacquerGroupRadioBuilder`.
  - `LacquerEntryText.words` is `style`; `LacquerMenuRow.lit` is `highlighted`.
  - `LacquerWashShape` and `lacquerPaintWash` are `LacquerOverlayShape` and `lacquerPaintOverlay`.
  - The helpers `lacquerMonogramFace`, `lacquerMonogramInk`, `lacquerWords` and `lacquerWordsOf` are
    `lacquerMonogramBackground`, `lacquerMonogramForeground`, `lacquerText` and `lacquerTextOf`;
    `lacquerPaintCheck(night:)` is `dark:`, `lacquerSelectionPlate(rim:)` is `bordered:` and `lacquerPlaque(ink:)`
    is `foregroundColor:`.
- The API docs use plain Flutter words: typeface, surface, indicator, overlay, text colour, light and dark mode.
- **Text fields on ui_core.** `LacquerTextField` and every Lacquer part that takes typing are ui_core's
  `RawTextField`, with Lacquer's own copy and paste menu (`LacquerTextContextMenu`: menu rows on a raised lacquer
  panel with a brass hairline, one line on a phone that pages what doesn't fit, a list on a desktop), selection
  handles (`LacquerTextSelectionControls`: a brass lozenge on a stem) and lens (`LacquerTextMagnifier`), light and
  dark. The text, the caret and the well are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Lacquer.** `LacquerTheme` no longer puts a Material `Theme` under its parts: the menu's words come
  from ui_core's `RawWidgetsLocalizations`. Lacquer's own routes (`LacquerApp`, `LacquerPageRoute`) change pages as
  before; an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: lacquerPageTransitions)`.
- **`LacquerApp` and `LacquerTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app gives
  none, they give an app's own Material or Cupertino widgets Material's and Cupertino's English words. 5.0 stops giving
  them: an app that uses Material or Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** lacquer_ui depends on ui_core ^3.2.0 and lucide_icons_flutter, and on
  material_ui and cupertino_ui only for the words `LacquerApp` and `LacquerTheme` give.

## 4.0.0

Lacquer on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await lacquerLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** lacquer_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing lacquer_ui draws or does changes. Take `lacquer_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no lacquer_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`lacquer_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:lacquer_ui/lacquer_parts.dart`. Nothing else it carried has a replacement. `lacquer_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`LacquerInventory` is gone.** The component checklist has no replacement.

## 2.1.1

- The current page takes a click, as its neighbours do.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.2

- A screen reader hears an icon button that is on (`LacquerIconButton(selected: true)`) and a list's chosen row
  (`LacquerListTile(selected: true)` with `onTap`) as selected buttons, as the other looks' toggled tools and chosen
  rows read. Off, or not chosen, they read as plain buttons, as before.

## 2.0.1

- A plain app rim keeps its requested width. Errors use the danger colour, and disabled
  controls fade the app colour into the page. An explicit state colour still takes precedence.

## 2.0.0

- 2.0: make Lacquer yours; the signature as values; a style for every part; nothing is held to a band or moved to
  meet a ratio; words as widgets; every part honours its style; a dialog's alignment; five presets as code; requires
  ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).

## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's; the
  census of choices; breaking, `lacquer_parts.dart` only; a part's look comes from, first to last; four frames;
  `LacquerTextTheme.copyWith` and `merge`.

## 0.2.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps; the main library exports
  Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do; `LacquerCommandPalette`
  lights one row, the keys'; `LacquerDialog`'s actions follow its words from 600 wide.

## 0.1.0

- First release of Lacquer; `LacquerInventory.registry` (`package:lacquer_ui/lacquer_parts.dart`); six lacquers
  (Laque noire, Laque rouge, Coquille, Galuchat, Macassar, Lapis), each by night and by day; a brand's Lacquer;
  `LacquerOrnament` tunes the effects; corners on ui_core's `RawStyle.corners`.
