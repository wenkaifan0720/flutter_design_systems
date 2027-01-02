## 5.17.0

### Added

- **`Fluent2PhoneField` takes a phone number of any country.** It writes the number as its country does while people type, says whether it is
  too short or too long, and opens a list of the countries with a search. `countries` and `topCountries` are your app's own list.
- **`Fluent2MoneyField` takes an amount of money**, a `RawMoney`, with its currency before or after it as the reader's language has it. With
  several `currencies` the sign is a button that opens them. `min` and `max` are the smallest and the largest amount.
- `Fluent2PhoneFormField` and `Fluent2MoneyFormField` are both in a `Fluent2Form`, which checks them. They need ui_core 3.30.0.
- **`Fluent2Schedule` shows events by days and hours**, as the calendar of Outlook does: a day, a week, a month, an agenda, or people
  beside each other. The events are of any type of your app. On a phone three days stand in place of the week, and a month has dots
  with the events of a day below. The title opens a calendar to go to a day, a menu has the views, and `onCreate` makes an event from
  free time. `Fluent2ScheduleEvent` draws one in a tone or a colour of your own, with stripes while it isn't certain. Add
  `RawScheduleView.year()` to `views` for a year.

### Fixed

- A data grid without rows opens no menu to copy nothing.
- A data grid whose server finds nothing says "No results". It said "No data".
- A `Fluent2Scaffold` keeps what is in its page when the window gets wider or narrower than 1024, as when a tablet is turned. Typed text
  that the app didn't keep itself was lost.

## 5.16.0

### Added

- `Fluent2Calendar.unit` and `Fluent2DatePicker.unit` take a whole week, a month, a quarter or a year and not only a
  day. A `Fluent2DateRangePicker` does so with the `unit` of its controller. They need ui_core 3.29.0.
- `Fluent2Calendar.multiple` is a calendar for several days: a press adds one or takes it away.
- `showWeekNumbers` puts the number of each week beside it, `firstDayOfWeek` sets where a week begins, and `selectable`
  says which days can be picked.
- `Fluent2TimeRangePicker` takes a range of times, such as 9:00 to 17:30. The list of the end says how long each choice
  is, and an end before the start is on the next day.
- `Fluent2Contents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a phone a button above the
  page opens the list.
- `Fluent2FilterEditor` lets people put conditions together, such as "Due date: before Friday" or "Hours: more than 2",
  to see only the rows they ask for. Each condition is a tag that opens in a popover, or in a sheet on a phone.
  `Fluent2FilterEditor.panel` shows them open below each other, with groups of which all or any count. Your app gets a
  `RawFilterGroup`, tests its rows with it or reads it for a query. It needs ui_core 3.29.0.
- **`Fluent2TableView` is a table of thousands of rows**, with cells that people select, copy and change, check boxes, groups with
  totals, trees, pinned columns and rows that a server loads. With `Fluent2Device.windows` it has Windows' colours and lines. It needs
  ui_core 3.29.0. A `Fluent2DataGrid` is still the one for some dozens of rows.
- `Fluent2ColorPicker.showRgb` adds fields for red, green and blue, and for the opacity with `showAlpha`.

### Changed

- The name of the month over a calendar is now a button: it leads to the months of the year, and from there to other
  years.
- With `Fluent2Device.windows` the calendar looks as it does in Windows 11: today is filled, the selected day has a
  ring, and a day that can't be selected has a line through it.
- With `Fluent2Device.windows` a submenu opens once the mouse has rested on its entry for 400 milliseconds, as in
  Windows, and not at once.

### Fixed

- In the list of a `Fluent2Select`, the second text of an option is no longer cut while there is room, and the scroll
  bar no longer touches it.
- On a phone the label of a `Fluent2FormField` stands as close to a `Fluent2TimePicker` as to other fields.
- On a Mac, VoiceOver reads the value of `Fluent2Spinner`, `Fluent2StepProgress` and `Fluent2PageDots` after the name, such as
  "Payment, done". It read the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.
- The bar and the footer of a `Fluent2Scaffold` keep the space beside them when its `padding` is zero. The scroll bar of a
  body that scrolls by itself is then at the edge of the window, not on its text, and such a body is as wide as the window,
  where it ended at 1120.
- The hex field of a `Fluent2ColorPicker` shows the colour again when somebody leaves it with a text that is no colour.

## 5.15.0

### Added

- An entry of a `Fluent2Menu` can have `children`, a menu that opens beside it. `isRadio` marks it as one of several.
- `Fluent2MenuBar` is the row of an app's menus, such as File, Edit and View. The mouse opens a menu as it goes down and
  moves on to the next one, the arrow keys go through them all, and on Windows Alt and a letter opens one. The letters
  are shown while you hold Alt.
- A `Fluent2Toolbar` can be the command bar of an app. `moreEntries` are always in the menu of its More button,
  `Fluent2ToolbarItem.menu` is a button with a menu, and `shortcut` and `tooltip` say more about a button or a toggle.
- `Fluent2MenuButton.iconOnly` is a menu button that shows only its icon.
- `Fluent2TabView` shows the open documents of an app as tabs that close, move and scroll, with a button for a new one.
  `Fluent2TitleBar.tabs` puts them in the title bar of a window.
- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.
- `Fluent2Tree.selected` puts a check box on each item. That of an item with children checks all of them and shows when only
  some are checked.
- `Fluent2Tree.onLoad` gets the children of an item with `loadsChildren` as the user opens it. A spinner takes the place
  of its arrow meanwhile.
- A `Fluent2Tree` can be opened from code with `expanded` and `onExpansionChanged`, and with `selectsBranches` an item
  that has children can be selected.
- `Fluent2Combobox.onCreate` takes a value that isn't in the list, such as a font size of 11. It is called when the user
  presses Enter or leaves the field.
- `Fluent2SearchBox.suggestions` shows a list under the field while the user types: at once, or from a server. Enter
  searches for the text, or takes the suggestion that an arrow key has gone to.
- A `Fluent2SpinButton` can be empty: with a null `value` it shows its `hintText`, and `onClear` is called when the user
  deletes the number. On Windows a button in the field deletes it too.
- `Fluent2SplitButton.selected` is for a split button that turns something on and off, such as a list with the kinds of
  list in its menu. It needs ui_core 3.28.0.
- `Fluent2Slider` has an `axis`: with `Axis.vertical` it stands upright, with its largest value at the top.

### Changed

- On Windows a menu has the sizes of Windows 11: it is 96 to 456 wide, its words stand in columns after the mark and the
  icon, and a submenu covers the edge of its menu. An entry that is on has only its mark, a dot for one of several. It
  was filled, with a blue bar at its start.
- On Windows a `Fluent2Toolbar` has the sizes of the command bar of Windows 11: 48 tall, with buttons of 36. A toggle
  that is on is filled with the accent color.
- A button or toggle in a toolbar that shows only its icon has its label in a tooltip.
- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".
- The buttons of a `Fluent2TitleBar` are in plainer words, in all languages: "Restore", which was "Restore down".
- On Windows a `Fluent2Tree` has the sizes of Windows 11: 16 further in for each level, and a line at the start of the
  selected item in place of bold text. In the phone's design its rows are 48 tall.
- On Windows a password shows while you hold the button of a `Fluent2PasswordField`, or Alt+F8, and hides again as you let
  go. The button is there only for a password typed just now. One press showed it until the next. This is so for a
  `Fluent2TextField` with `password` too, and needs ui_core 3.28.0.
- On Windows an icon keeps its shape under the pointer, as in Windows 11. It was drawn filled there, as on the web. The
  icon of a toggle or a tab that is on is still filled.

### Fixed

- The page of `Fluent2Pagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A `Fluent2Tooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A context menu leaves room for icons only in the menu that has icons. A submenu without any was indented as well.
- The phone design's `Fluent2Switch` draws its shadow without a blur, as all other components do. In a browser the first
  switch held the page up.
- The signs on the window's buttons in a `Fluent2TitleBar`, and in high contrast the line round the arrow of a popover or a
  tooltip, are as dark on a sharp screen as on any other. They were a single pixel of the screen wide there.
- The back and menu buttons of a `Fluent2TitleBar` have the corners of the theme. They were always 4.
- A `Fluent2Tree` keeps its open items and the focus when it gets new `items`. Enter opens an item with children, and a
  screen reader hears which item is selected.
- A screen reader hears the name of a `Fluent2Dialog`, a `Fluent2Sheet`, a `Fluent2ActionSheet` and a `Fluent2Flyout` as
  it opens, and on a computer the keyboard focus goes into it. It needs ui_core 3.28.0.
- On a phone held sideways a `Fluent2NavigationRail`, a `Fluent2NavigationDrawer` and the side of a `Fluent2AppShell`
  keep clear of the notch. It lay over the icons.
- A button in a field or its label is pressed however long you hold it. After half a second the press went to the text.
- VoiceOver on a Mac comes to the button in a text field: the one that clears a `Fluent2SearchBox`, shows a password or is
  the `trailing` of a `Fluent2TextField`. This needs ui_core 3.28.0.
- A `Fluent2SearchBox` in a `Fluent2FormField` has the field's label for a screen reader also while it has text. It was
  "Search" then.
- An outline `Fluent2ToggleButton` or `Fluent2IconButton` that is on has a thicker line, as in Microsoft's Fluent 2. Without
  an icon it looked the same as one that is off.

## 5.14.0

### Added

- `Fluent2NavDestination` is a place in the navigation with more to it: a group of places that opens and closes, a
  heading or a line above it, and a badge. `Fluent2NavigationDrawer`, `Fluent2NavigationRail`, `Fluent2NavigationBar`
  and `Fluent2AppShell` take it in the same list as `Fluent2NavItem`. The arrow keys go through open groups, Right
  opens one and Left closes it. Indexes count the places and not the groups.
- `Fluent2Device.mobile` is Fluent's design for phones and tablets, with the sizes of Microsoft's Fluent UI Apple on iOS
  and of its Fluent UI Android on Android: larger text in the phone's own font, larger buttons and switches, text fields
  that are a line under their text. `device: Fluent2Device.adaptive(context)` takes it on phones and tablets, the Windows
  design in an app on Windows and the web's elsewhere.
- `Fluent2TitleBar` is the title bar of a window on Windows that draws its own: the app's icon and name, a back and a
  menu button, a search field or other controls, and the window's buttons. A plugin such as `window_manager` moves and
  closes the window; give its functions to the bar.
- `Fluent2NavigationDrawer` and `Fluent2AppShell` have a `footer`, for places that stay at the foot while the others
  scroll, and the drawer a `search` field at its head.

### Changed

- On Windows the navigation pane is 320 wide and its rows stand 40 apart, as in Windows 11. They were 260
  and 42. `sidebarWidth` of `Fluent2AppShell` sets another width. The icon of the selected row stays as it is; it was
  drawn filled.

### Deprecated

- `Fluent2Flavor` and `flavor` are now `Fluent2Device` and `device`, on `Fluent2App`, `Fluent2Host` and in the theme.
  `dart fix --apply` renames them. `adaptivePlatformFlavor` is now `Fluent2Device.adaptive(context)`, which also knows
  phones; change it by hand. The old names go in 6.0.

## 5.13.0

### Added

- The skill `fluent2-design-ui-screens` has a page on making a component of your own, with a whole example.

### Deprecated

- `fluent2BottomSheetPlace` in `fluent2_design_parts.dart`. Use the `constraints` of a `RawBottomSheetRoute`, with which
  a press beside the sheet closes it. It goes in 6.0.

### Fixed

- A press beside a sheet of `showFluent2BottomSheet` in a wide window closes it. It did nothing, and a drag there moved
  the sheet. The same goes for `showFluent2ActionSheet` with `dialogFrom: null`. It needs ui_core 3.26.0.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The first toast makes room for the second with a movement. It jumped.
- The mark of a `Fluent2RefreshIndicator` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The README's table no longer names a menu bar and a command palette, which the package doesn't have.
- The README's table names only components the package has. It also listed a menu bar, a command palette and a
  one-time code.

## 5.12.0

### Fixed

- The arrow keys in a `Fluent2SegmentedButton` move the focus with the choice, and Home and End go to the first and the
  last option. The ring stayed on the option before. Tab reaches the control once, at the chosen option.
- A switch, a segment, a row and everything else that changes between transparent and a colour goes straight from the
  one to the other. It was dark grey for a moment on the way.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.11.0

### Added

- A finger or a mouse can push the thumb of a `Fluent2Switch` to the other side. Letting go past the middle turns it,
  and so does a quick push. A tap turns it as before.
- An app can say one text of Fluent in other words and keep all others in the user's language. Extend
  `Fluent2LocalizationsEn` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same
  with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Fluent 2 are now in the 30 languages of ui_core, such as "Opens a menu", "Add people" and "Not started".
  Some of them were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and
  texts you give yourself still come first. It needs ui_core 3.24.0.
- Tab closes an open `Fluent2Menu` or a `Fluent2Select` and goes on to the next control, and Shift+Tab goes back to the
  button that opened it. Tab went round in the menu before.
- Escape in a `Fluent2SearchBox` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `Fluent2Select` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `Fluent2Slider` or `Fluent2RangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `Fluent2NavigationBar`, a `Fluent2NavigationRail` and a `Fluent2NavigationDrawer` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `Fluent2AppShell`. It needs ui_core 3.24.0.

### Fixed

- The text in a `Fluent2InputGroup` starts where that in a `Fluent2TextField` does. It was 2 px further out. In a
  theme with another `spacing` so does the text in a `Fluent2Select`, a `Fluent2Combobox` and a `Fluent2MultiSelect`.
- Escape closes the calendar of a `Fluent2DateTimePicker` on a desktop, and the text of a `Fluent2InfoLabel`. The button
  that opened it then gets the focus.
- In a menu and a dropdown, letters that spell nothing start over from the last one.
- In a `RawToolbar` of ui_core the keyboard reaches the control after a `Fluent2Slider` or a `Fluent2SegmentedButton`:
  Tab goes on to it. Before, it left the toolbar.
- The arrow of a `Fluent2Combobox` and a `Fluent2MultiSelect` opens the list again after Escape closed it. It took the
  focus out of the field.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A mouse hits a tag in a `Fluent2MultiSelect` over 24 px of height. It was 20.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- A button or a row with a `Fluent2ProgressBar` in it is a button for a screen reader. It was a progress bar.
- A `Fluent2Tooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core
  3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- For a screen reader the button of a `Fluent2Popover` says itself whether the popover is open, not an element without a
  name round it.
- A screen reader says whether the calendar of a `Fluent2DateTimePicker` or the menu with the other buttons of a
  `Fluent2Toolbar` is open, on the button that opens it.
- Letters that a widget test types in an open `Fluent2Menu` or `Fluent2Select` spell an entry, however long the list has
  been open. After a second without a frame each letter started over.
- In a browser a screen reader finds a menu and the list of a select as a menu with its items, not as buttons.
- In another language than English, a back button names the page it goes back to, as "Zurück zu Projekte". It said only
  "Zurück".
- In another language than English, a screen reader says "Seite 4" for a page's button. It said only the number.

## 5.10.0

### Added

- `RawStatGroup`: put it round `Fluent2Stat`s that are beside each other, and their numbers have the same size.
- The skill `fluent2-design-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- The package exports `RawBranchBackBehavior` now, so you don't have to import ui_core for it.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- The first menu of a visit opens much faster in a browser.

### Fixed

- In dark mode `Fluent2Gauge` shows success and danger in lighter colours, as Fluent's own charts and
  `Fluent2ProgressBar` do. The dark ones were hard to see.
- A `Fluent2IconButton` in a `Fluent2TextField` or a `Fluent2InputGroup` takes the field's height, 32. It made the field
  34. With compact density a `Fluent2DateTimePicker` is as high as the other fields, too.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- With a single share, `Fluent2PieChart` showed the keyboard's focus as a small box at the top. Now it goes all round
  the ring.

## 5.9.2

### Fixed

- The list of a `Fluent2Combobox`, a `Fluent2MultiSelect` and a `Fluent2TagPicker` marks one row, as a `Fluent2Select`'s
  does: the pointer's row and the keys' look alike, and the focus ring comes with the first arrow key. It was there as
  soon as the list opened.
- The words in a `Fluent2Composer` stand on the middle of its buttons, at 200 % text too. They stood up to 7 px off.
- The focus ring on a half of a `Fluent2SplitButton` is square where the halves meet, as the half is; it was round at all
  four corners. In a control whose style has a `shape` its two lines keep their distance round the corners, and the
  place that opens for a card in a `Fluent2Board` has the card's shape.
- The round ends of a circular `Fluent2Button`, `Fluent2Tag` and `Fluent2Badge`, of circular tabs, of a
  `Fluent2FloatingActionButton`, of a `Fluent2SegmentedButton` under a finger and of a `Fluent2Calendar`'s days are at
  most the theme's corner scale's `fullMaxRadius`, and so is a part whose style names full corners. They were half the
  part's height, whatever the scale. The example's preset Square sets it to 0.
- In a low window the calendar of a `Fluent2DatePicker` and a `Fluent2DateTimePicker` stays whole, over its field where it
  has to. It shrank and scrolled, and the buttons at its foot were cut off.
- In a theme without shadows (`Fluent2Shadows.flat`) what floats over the page has a line round it in light mode: menus,
  lists, calendars, popovers, tooltips, toasts and a chart's card. Nothing showed where it ended. The arrow of a popover
  has the line of its popover.
- In a theme with wider spacing (`Fluent2SpacingRamp.scaled`) a `Fluent2BarChart` keeps to its height. Its names ran a few
  pixels out of it.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- A page scrolls with a growing message until the whole `Fluent2Composer` is in sight. From two lines on its send button
  stands under the words, and near a window's foot it was cut off.

## 5.9.1

### Fixed

- A `Fluent2Combobox` whose page builds its options anew each time it builds marks the chosen one, and the keys start on
  it. No row had a tick, and Enter on a list just opened took the first option. A `Fluent2MultiSelect` no longer offers
  what it already holds there. Two `Fluent2Option`s of the same value and label are equal now.
- A field's message comes, changes and goes without an error in the log where the theme has no motion
  (`Fluent2MotionTokens.none`).

## 5.9.0

### Added

- `Fluent2SharedColors.copyWith`, `toMap` and `Fluent2SharedColors.fromMap`: Fluent's shared palette with a colour of
  your own, without naming the other 149.
- High contrast. While the system asks for more contrast, an app draws in Fluent's high-contrast colours by itself:
  white words and lines on black, one bright blue for what is under the pointer or chosen, no shadows and no see-through
  panels, in both flavours. `Fluent2ThemeData.highContrast` is that theme, to offer as a choice of the app's own. An app
  that has its own puts a `MediaQuery` with `highContrast: false` above its `Fluent2App`.
- In high contrast the full colours of the shared palette (`paletteTealBorderActive` and the others) keep their hues,
  for the marks and the shares of a chart. A `Fluent2Avatar` with initials, a `Fluent2IconTile` and a `Fluent2DateBlock`
  have a line round them there.

### Changed

- The button in a `Fluent2Scaffold`'s footer is as wide as the page on a phone; from 600 wide it is as wide as its
  words, at the end of the page's column. It stood at the start, and on a phone it was as wide as its words. With
  `expand` it is up to 320 wide from 600, at the end too.

### Fixed

- A `Fluent2ContextMenu` shows `RawMenuEntry.checked`: the check in Fluent's own check column, which every row of a menu with
  choices keeps, as in `Fluent2Menu`. It was left out.
- An entry with a submenu has its arrow in a `Fluent2ContextMenu`. It had none, and it stood in the colour of one that
  is switched off.
- An unchosen tab of a `Fluent2TabList` has its line only under the pointer, as Fluent's. At rest it drew one in
  `transparentStroke`, seen in a theme that gives that token a colour.
- The words and icons of a chosen row, and of the one under the pointer, take the colours a theme gives those states
  (`neutralForeground1Selected`, `neutralForeground2Hover` and the others): in `Fluent2ListItem`,
  `Fluent2NavigationDrawer`, `Fluent2Table`, `Fluent2DataGrid` and `Fluent2Pagination`. They kept the colours they have
  at rest. In Fluent's own theme a row's second line and its icon are a step darker then, as in `Fluent2Tree`.
- A date field, a select and any field with a panel open it over themselves where it has no room under them and has room
  above, as Fluent turns one over. It opened under a low field, the last week out of sight. It keeps its side while it
  is open.
- A long label takes a second line before a `Fluent2Button`, a `Fluent2ToggleButton` or a `Fluent2MenuButton` cuts it,
  and a third in large text, and the button grows. It was cut after one. A label that fits looks as before, and a height
  the style sets keeps as many lines as it holds.

## 5.8.0

### Added

- A skill for coding agents, `fluent2-design-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Fluent, and a checklist. `dart run skills@ get --skill fluent2-design-ui-screens` puts it in your
  app.

### Changed

- In a window from 600 wide an action sheet stands in the middle. It stood at the foot, 140 beside the middle. On a
  phone it rises from the foot as before. `dialogFrom` on `showFluent2ActionSheet` sets the width; null keeps it at
  the foot of every window.
- What is typed in a bottom sheet stays when the window's width changes past 600.

### Fixed

- A screen reader hears the number of a `Fluent2SpinButton` once, on the field that has its name. It heard it twice, and
  the field to type in had no name. One with a `format` says that over the number, as before.
- The action of a toast stands on the line of its message, the first of several. It stood up to two pixels beside it.
- `package:fluent2_design_ui/fluent2_design_ui.dart` exports ui_core's `RawCarouselController`, `RawFormField`,
  `RawNamedPalette`, `RawRadioGroupTraversal`, `RawTapTargetScope`, `RawTapTargets`, `RawTextField` and
  `RawWidgetsLocalizations`, which the README and the docs tell a page to use. It had to import ui_core for them.
- With larger text a toast's glyph still stands in the middle of the first line. It stood at its top.

## 5.7.0

### Added

- `namedRanges` on `Fluent2DateRangePicker`: ranges to choose by their names, "Last 7 days" or "This month", each a
  `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked. They stand beside the
  calendar, and on a phone in a row over it.
- `showFluent2DateRangePicker` takes `namedRanges` too, and `currentDate`, the day marked as today.
- `showFluent2Menu` and `Fluent2Menu.show` take an `align`: the menu of a control at the end of a page may end where
  the control does. It ran past the page's edge.

### Fixed

- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears the name of any control once where its `Fluent2Tooltip` says the same, not only an icon
  button's.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- `showFluent2Toast` stands over a `Fluent2NavigationBar` that an app places itself. It covered the bar.
- The names of a phone's bar have their size where a `labelWidget` shows less than the `label` says, such as "Today"
  for "Today, 3 questions". They shrank until the longer words would have fitted.
- A `Fluent2SegmentedButton` keeps its width when another segment is chosen. It grew and shrank with the bold name, and
  what stood beside it moved.
- A long `Fluent2TextArea` hint in large text ends in an ellipsis inside its box. It ran on below.
- A `Fluent2Tour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- On a tablet and a computer a toast is as wide as its words and its action need, at most 292, at the window's bottom
  end. A short one was as wide as a long one, with a hole before its action, and on a tablet one ran across the window.

## 5.6.0

### Added

- `Fluent2SlideToConfirm` and `Fluent2HoldToConfirm`, for a step that should not happen by accident. `onConfirm` may
  take its time and may fail: the part shows both.
- `Fluent2Mentions` round a text field: people after @, commands after /, each one piece of the text.
- `Fluent2Thumbnail` and `showFluent2ImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `Fluent2Board`: columns of cards that move with a mouse, a finger or the keyboard.
- `Fluent2ComponentThemes` takes a style for each of these four: `confirm`, `mentions`, `imageViewer` and `board`.
- `suggestion` on `Fluent2TextField`, `Fluent2TextArea` and `Fluent2Composer`: how the text could go on, quieter than
  what is typed.
- `Fluent2DataGrid.detailBuilder`: rows that open to show more under them.
- The parts of a `Fluent2SegmentBar` can be picked by a pointer, a tap or the arrow keys, and the others fade;
  `onActivePartChanged` hears which. `freeLabel` names what is left, `formatValue` writes the values.

### Changed

- `Fluent2Composer`: Enter on a computer's keyboard sends in a narrow window too, and on a phone's own keyboard it
  starts a line at every width. `sendOnEnter: false` has Enter start a line for long texts.
- The documentation calls this design system Fluent now. The package and its classes keep their names.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284.
- `Fluent2Scaffold` stands over a phone's keyboard with its footer, so a field at the foot of the page stays in sight.
  An app that padded the page for the keyboard itself has the room twice until it takes that out.
- A bottom sheet with a long content, over the keyboard, keeps clear of a phone's status bar. Its title went behind the
  clock.

## 5.5.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `Fluent2Swap` (a word or an icon changes where
  it stands and its width follows), `Fluent2AnimatedRows` (rows come, go and move over), `Fluent2ArrivingText` (text
  that arrives in pieces, without moving what is already there), `Fluent2FollowEnd` (a list that stays at its newest row
  until the reader scrolls away, with a way back), `Fluent2CodeBlock` (lines with numbers, additions, removals and
  copying) and `Fluent2SoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed
  again midway without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the
  theme.
- `Fluent2StatusGlyph.work` marks work that goes on by itself in six states: waiting, working, needs you, paused, done
  and failed. It fades from one into the next.
- `Fluent2TimelineEntry.mark` puts a mark of your own in the disc's place, such as a `Fluent2StatusGlyph.work`.
- The package includes Cascadia Mono, a fixed-width typeface, for `Fluent2CodeBlock`. On the web, Flutter has none of
  its own. `Fluent2ThemeData.code` is that text style, for a name of code in a sentence too. Your app's own typeface
  still wins, in the theme or on the block.

### Fixed

- `Fluent2StatusGlyph` grows with the reader's text, as the words beside it do.
- The faces of a `Fluent2AvatarGroup` overlap less where one would cover its neighbour's initials, at any text size.
  The group is as large as its faces at a larger text size; they ran over its edge. The count at its end reads "+2"
  from right to left too; it read "2+".

## 5.4.1

- The on-screen keyboard no longer covers part of a dialog or a side sheet. Where the window is too short, as on a phone
  on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side sheet scroll
  together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Fluent 2: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`,
  a part's `textStyle` or a part's theme. They were looked for in `fluent2_design_ui` and drawn in another font.
- Typed text falls back to the theme's `fontFamilyFallback`, and figures are set in its `monoTypeface`: both names
  were looked for in Fluent 2's own package.
- `Fluent2Skeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.
- `Fluent2ProgressBar` is 160 wide in a `Row`, which gives it no width. The app stopped responding.
- `Fluent2Divider` shows in a `Column` that lines its children up at the start. It drew nothing.

## 5.4.0

### Changed

- The bundled typeface is Fluent2 Text, and the family's name with it: Selawik 1.01 with its "…" and "„" mended. An app
  that names the family itself writes `'Fluent2 Text'` for `'Selawik'`: in `Fluent2Typeface(family: 'Selawik')`, in
  `fluent2FontFamily('Selawik')`, and `packages/fluent2_design_ui/Fluent2 Text` in a `TextStyle.fontFamily`. An app that
  takes the typeface from the theme or `Fluent2ThemeData.face` changes nothing. The licence is the same, SIL Open Font
  License 1.1.

### Fixed

- Text cut short ends in three dots. The font file gave its "…" the width of one dot, and the other two were cut away; a
  low double quote („) lost one of its two marks the same way. Every letter's shape and width is as it was.

## 5.3.2

- `Fluent2FloatingActionButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.3.1

- `Fluent2TextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `Fluent2Composer`: Enter on a word still being composed (as Japanese is typed) ends the word, as the input method
  does, and sends nothing. It sent the unfinished word.
- `Fluent2SpinButton` keeps its editor as it takes the focus. With a `format`, the editor was built anew as the field
  took the focus, with a new node, and on the web the browser's focus left the field for the page.
- A chosen filled or brand tag (`Fluent2Tag`, `Fluent2TagGroup`, `Fluent2InteractionTag`) is the brand fill alone, as a
  chosen segment is; its brand stroke drew a lighter ring round it by night. An outline tag keeps its stroke.
- On Fluent's own light page, where its `neutralBackground3` well is the page's grey (#F5F5F5 on #F5F5F5), a segmented
  control's track, a filled tag and an unchosen circular tab are outlined in `neutralStroke1` (its hover and pressed
  steps on a tag and a tab), the stroke of Fluent's outline tag and default button, so they read as parts, not loose
  words. The track's outline takes no room. In dark mode and on a tinted page they draw as before.
- `Fluent2FileUpload.dragging`: an app that takes drops sets it while a file is over the zone, and the plane takes its
  hover shade and the hairline Fluent's brand stroke.

## 5.2.2

- A `Fluent2Select` in a popover (a filter popover's select) leaves the popover open under its list, and under its
  sheet on a phone, and the choice holds; so does a menu `Fluent2Menu.show` opens there, and a date or date-time
  picker's calendar. Picking an option closed the popover. Asks for ui_core ^3.8.0.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0. `fluent2Initials` takes an optional `locale` for it.
- A navigation drawer's account, a calendar's marked day, a chart's span, a required label, a tag's remove key and a
  breadcrumb's current page take their words from `Fluent2Localizations` (`accountSettings`, `markedDay`, `fromTo`,
  `requiredLabel`, `removeLabel`, `currentPage`), so an app words them in its language. With no words of the app's,
  another language gets ui_core's where it has them (3 bis 9, erforderlich, Entfernen).
- With no Fluent 2 words of the app's (`Fluent2Localizations.delegate` or none), another language hears ui_core's words
  for Fluent 2's own that ui_core has too: Back, Dismiss, Try again, More options, Remove, Select all, Notifications, a
  page's place, the pickers' titles, Previous and Next slide, the text menu (Cut, Copy, Paste, Select all, Look up,
  Search the web, Share, Scan text), a menu's name, the months and whole dates. An app's own words still win; English is
  unchanged.
- `fluent2LoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.
- Right to left, a calendar or a list wider than its field opens whole in the window. At 200% text in a narrow window
  an Arabic date field's calendar ran off the right edge.
- A message bar's error mark says ui_core's word for it in another language ("Fehler").
- `Fluent2NavigationRail`: a screen reader says a destination's name once, not again as its tooltip.

## 5.2.0

- New `Fluent2Gauge`, `Fluent2Heatmap` and `Fluent2Scatter` on ui_core's `RawGauge`, `RawHeatmap` and `RawChart`
  (nearest picking), drawn as Fluent's gauge, heatmap and scatter charts. The gauge lays the brand's fill (with `low`,
  `high`, `optimum`: success, warning, danger by zone) over a flat neutral track, the reading in figures of one width,
  the scale's ends under the arc; one screen-reader node, no focus. The heatmap sets each value as a cell with 2 corners
  in a step of the brand (pumpkin through pale to the brand when the scale runs either side of zero), an empty cell as
  the neutral background in a fine stroke, a legend of five steps; the arrows move a cell at a time past empty ones, Home
  and End to a row's ends (with Control the grid's), the picked cell is outlined in the foreground and read on Fluent's
  card. The scatter sets each point as a marker in its series' data hue ringed in the surface, each series its own shape
  so colour is not the only channel; the nearest point is picked, Up and Down go between series; its series are ui_core's
  `RawChartSeries` (exported). Both take Fluent's focus ring after a key, `interaction` (`dragOnly` leaves a tap to a
  card) and `onShowTable`.
- New `Fluent2Tour` and `Fluent2TourStep` on ui_core's `RawTour`: a tour walks a screen a step at a time in Fluent's
  teaching popover on the brand fill, beside each part it points at, lit in a hole in the dialog's smoke (no arrow: the
  spotlight points). The dismiss at the title's end skips, Back and Next or Done stand at the end, and the step's place
  at the start; Next takes the first focus. `Fluent2TeachingPopover` keeps its look.
- New `Fluent2RulerPicker`, `Fluent2DialPicker` and `Fluent2DateTimePicker` on ui_core's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimePicker` and `RawDateTimeField`. The ruler slides a scale along an outline input's
  frame under the brand's selection pill: hairline ticks in the neutral strokes, a figure in Caption 1 under each long
  one, the value over it in Title 3 figures; a fling settles on a step. The dial is the slider bent into the gauge's
  open arc, its thumb on the rail, the value in the middle in Title 2 figures and the scale's ends under the arc's. Both
  take Fluent's focus ring after a key (the ruler round its frame, the dial round its thumb) and, in a field in error,
  the danger red. The date-time picker types a day and a time in one input, its calendar button opening the date
  picker's popover (a sheet on a phone) with the month, the time and Cancel and OK; a draft is committed once, and in a
  `Fluent2FormField` the field's label and error are its own.
- `Fluent2Accordion`'s headers move with Down and Up, round the ends, and Home and End, as Fluent's accordion
  navigates; they are headings (new `headingLevel`), and an open panel is a region named by its header.
- New `Fluent2CheckboxGroup<T>`: a box per option in a `Fluent2FormField`, the label over them and the validation line
  under; `selectAllLabel` adds Fluent's parent checkbox, mixed while only some are checked, the options 24 in.
  `direction: Axis.horizontal` lays them along a row. In error the group and each box are invalid.
- `Fluent2Toolbar` is one Tab stop: the arrows move within (mirrored right to left), Home and End go to the ends, and
  commands that don't fit fold into More, measured at their own size.
- New `Fluent2Icons.textBold`, `textItalic`, `textUnderline` and `textClearFormatting`, each with its filled form.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- `Fluent2Stat` stands on ui_core 3.5.0's `RawStat` where its label and value are `Text`s: a screen reader hears one
  node, the label as its name and the figure, the change (up or down, in words) and the caption as its value; it read
  one label of all of them. With `onPressed` the card is a button that says the same. Its figure shrinks to fit with
  its baseline, so tiles in a baseline row line up. A label or value of another widget reads as before.
- New `Fluent2MessageBubble`: a message as Fluent's chat sets it, theirs on the first layer, yours on the brand's
  second background, 4 round, `shadow2` in light; the sender over a run, the time and status (glyph and words) under
  it; a message that failed is edged in the danger stroke, says so and offers Try again. One sentence to a screen
  reader. On ui_core's `RawChatMessage`.
- New `Fluent2ContextMenu`: `RawMenuEntry` rows on Fluent's menu surface, opened at the pointer on a long press, a
  right click, Shift+F10 or the Menu key.
- Columns round all four corners (radiusSmall, at most half the height); nought draws a 2 stub.
- Fluent's focus indicator moves from round the chart to round the point, slice or bar the keys are on (the first
  before an arrow).
- `Fluent2BarChart` without `onHighlight` now picks: a pointer, a finger or the arrow keys pick a bar, drawn full as a
  highlighted one. A screen reader hears the chart's name, then each bar and its value.
- New `showTableToggle` and `labelHeader` on `Fluent2LineChart`, `Fluent2AreaChart`, `Fluent2BarChart` and
  `Fluent2PieChart`: a "Show data table" accordion under the chart opens its values as a table drawn in the look's
  table style, with `labelHeader` over the first column. A screen reader's "Show data table" action opens the same
  table whether or not the toggle is on.
- A long series name takes a second line in a line or area chart's key; it ran past the chart. `Fluent2Heatmap` names
  every second or third row where the reader's text is too large for them all, never one name over the next.
- `Fluent2BarChart`'s bars stand on one base line in every script.
- `Fluent2Badge` and the notifications bell write their counts in the reader's digits (١٢ in Arabic).
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- The last point's ring in a line or area chart stays inside the chart.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's lit row.
- `Fluent2RulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `Fluent2Gauge` and a `Fluent2DialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- In a right-to-left language the padding of an assistant's `Fluent2Composer` mirrors.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `Fluent2TabList` longer than its room draws no scrollbar over its labels.
- In light mode a chosen list row, tree item, table row, destination, page number, subtle toggle button or subtle card
  is darker than one under the pointer on the page too, where the two had the same fill. On a white card it is Fluent's
  `subtleBackgroundSelected`, as before.
- A `Fluent2TabList` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower.
  Choosing a tab scrolls the row alone; it scrolled the page round it too.
- Buttons (toggle, menu and split ones too), segmented controls and the frame every field stands in grow with the
  reader's text. They kept close to their own height while the text doubled, so at 200% a tall letter lost its top or
  its tail, and an Arabic one the dots that tell it from another. Each takes the room its line gains, so the controls
  of a row stay one height, and at the normal text size each is as tall as it was. A button of an icon alone keeps its
  size.
- A `Fluent2Tour` step with more words than the window has room for scrolls them in its card, with Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- Where the labels along the foot of a `Fluent2Scatter` don't all fit, every second or every third stands, one step
  all along; they were left out unevenly.

## 5.1.0

- New `invalid` on `Fluent2Checkbox`, `Fluent2RadioGroup` and `Fluent2DateRangePicker`, as the other parts have: the
  box's and each radio's stroke turn the invalid input's red, and a red stroke rounds the range picker's months. A
  `Fluent2FormField` whose validation is an error does the same to them, to the search box and to the file upload.
- The node the keyboard reaches says it is invalid: the editor of a text field, text area, search box, input group,
  combobox, multi-select and spin button, the button of a select, date picker and time picker, the checkbox and each
  radio. `Fluent2FieldEditor` and `Fluent2FieldButton` take `isError` for this.
- Right to left, the pager's and a submenu row's chevrons point the right way; they pointed inward.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- A subtle part shows the pointer on the page. A table's row and heading, a page's number, a list's row, a tree's
  row, a tab, a subtle button and the rest take Fluent's `subtleBackgroundHover` and `subtleBackgroundPressed` as
  the steps they are from white, laid over what stands under them: Fluent's grey on a card, as before, and the same
  step darker on the page. Before, the hover grey was the web page's own #F5F5F5 and did not show there. A chosen
  row, tab or page number draws as before: Fluent's own tokens, lighter under the pointer.
- A calendar's day takes Fluent's calendar tints: `brandBackgroundInvertedHover` under the pointer,
  `brandBackgroundInvertedPressed` pressed, and the chosen day `brandBackgroundInvertedSelected`, a step deeper,
  each with the static ink, as Fluent's CalendarDayGrid draws them. A date range's days take the same under the
  pointer and a press. Before, a day showed nothing under the pointer on the page.
- A table's row is under the pointer on its select cell too, as Fluent's TableRow is anywhere in it.
- A button, a text field, a dropdown's and a date's field, a spin button's stepper, a tab, a menu's row and a page's
  number out of use show the not-allowed cursor, as Fluent's do. A checkbox, a radio, a switch and a slider out of
  use keep the arrow.
- A switch's thumb turns colour with its track, on the same curve. Before, the thumb turned white at once and
  stood on a track still pale for the first third of the move.
- The grip of a reorderable list's row takes Fluent's focus indicator while the keyboard holds it. The row's Tab stop
  showed nothing.
- A resizable's divider shows its grip, and the focus indicator round it while the keyboard holds it. Both were laid
  out as thin as the divider's hairline, and neither showed.
- A slider is one Tab stop on the web. Its node says it takes the focus and takes it when the browser's Tab or a
  screen reader gives it: before, the browser stopped on the slider twice, once with no focus indicator.
- A slider alone on a web page shows its hand and its grab cursor from the start. It showed the arrow until some
  control had taken the focus.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Fluent 2 on ui_core alone, without Material: fluent2_design_ui no longer depends on material_ui or cupertino_ui,
`Fluent2App` and `Fluent2Theme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are
gone. Nothing Fluent 2 draws changes. Fluent 2 joins the family's 5.0, its one planned major: every breaking change is
here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `Fluent2App` and `Fluent2Theme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `Fluent2App` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const Fluent2App(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: InboxPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** fluent2_design_ui depends on ui_core and lucide_icons_flutter; an app that
  used material_ui or cupertino_ui through fluent2_design_ui names them in its own pubspec.
- **`Fluent2Scaffold`, `Fluent2Dialog`, `Fluent2SheetCard`, the menus and `Fluent2Toast` lay no Material under what they
  hold.** 4.x put a transparent Material round it, so a Material widget there (an `InkWell`, a `ListTile`) found one;
  5.0 gives it the same text style and nothing else. Put a `Material(type: MaterialType.transparency)` round such
  widgets.
- **`Fluent2Host(platform:)` and `Fluent2App(platform:)` are Fluent 2's own.** 4.x put a Material `Theme` with the
  platform round the app, and Fluent 2's parts read Material's `ThemeData.platform`, so an app's `MaterialApp(theme:
  ThemeData(platform: ...))` moved them too; 5.0 puts ui_core's `RawPlatformScope`, and Fluent 2's parts follow it
  alone: a control's tap target (padded for a touch), the page motion of `Fluent2PageRoute` and `Fluent2Page` and their
  swipe back on iOS, the scroll physics and a desktop's scroll bar, and a field's selection handles. An app that names
  its platform in its `ThemeData` gives it to `Fluent2Host(platform:)` or `Fluent2App(platform:)` too. What the device
  does itself does not follow it: the system back gesture, the soft keyboard and Flutter's text-editing shortcuts stay
  the device's. The app's own Material widgets follow their `ThemeData.platform`.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `Fluent2ButtonFace`,
  `Fluent2BadgeFace`, `Fluent2TagFace` and `Fluent2FieldFace` are `Fluent2ButtonColors`, `Fluent2BadgeColors`,
  `Fluent2TagColors` and `Fluent2FieldColors`, and `face` on `Fluent2ButtonLook` and `Fluent2ButtonBox` is `colors`;
  `fluent2FieldFace` and `fluent2FlyoutFace` are `fluent2FieldColors` and `fluent2FlyoutColors`; `Fluent2OptionFace`,
  `Fluent2MenuRowFace`, `Fluent2TabFace` and `Fluent2PaneItemFace` end in `Surface`; `Fluent2PressFace` is
  `Fluent2PressTarget`, `Fluent2ChoiceFace` is `Fluent2ChoiceFocusRing`, `faceAlignment` is `childAlignment`,
  `Fluent2Layout.touchFace` is `controlExtent` and `fluent2FaceSize` is `fluent2IndicatorSize`; the `ink` of
  `Fluent2ToneColors` and of the button, badge and tag colours is `foreground`; `Fluent2PartInk` is
  `Fluent2PartContentStyle` (its `words` is `textStyle`); `fluent2PlaceholderInk`, `fluent2ChosenInk` and
  `fluent2EasedInks` are `fluent2PlaceholderColor`, `fluent2ChosenColor` and `fluent2EasedColors`; `Fluent2MediaGround`
  is `Fluent2MediaBackground`, `Fluent2ThemeData.tintedGround` is `tintedBackground`, `Fluent2Layer.groundOf` is
  `backgroundOf`, the charts' `ground` is `background`, and `fluent2OnTintedGround` and `fluent2SolidGround` end in
  `Background`; `fluent2Rim`, `fluent2StateRim` and `fluent2KeepsRim` are `fluent2Border`, `fluent2StateBorder` and
  `fluent2KeepsBorder`; `Fluent2WinRim`, `Fluent2WinRimPainter` and `Fluent2ButtonBox.rim` are
  `Fluent2WinElevationBorder`, `Fluent2WinElevationBorderPainter` and `elevationBorder`; `sideRoom` and `glyphRoom` are
  `sidePadding` and `iconOnlyPadding`, `Fluent2HangRoom` is `Fluent2HangingIndent`, and `touchFloor` and `tapFloorOf`
  are `minTapTargetSize` and `minTapTargetOf`; `fluent2Words`, `fluent2OwnWords`, `fluent2WordsWidth`,
  `fluent2TouchWordsLine` and `fluent2OwnWord` are `fluent2Text`, `fluent2OwnTextStyle`, `fluent2TextWidth`,
  `fluent2TouchTextLine` and `fluent2LocalizedString`, `menuItemWordsInset` is `menuItemTextInset`, and
  `fluent2WellWash` is `fluent2WellOverlay`. The renamed classes are classes now, no longer typedefs.
- **`fluent2MaterialWords` and `fluent2CupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the
  delegates above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x's `Fluent2App` gave them in English, read right
  to left in Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu; a reorderable list's actions, say, are now read in the
  reader's language. `Fluent2App` gives ui_core's `RawWidgetsLocalizations.delegates`; an app on a `WidgetsApp` with
  `Fluent2Host` adds them to its `localizationsDelegates`.
- **Required again.** `Fluent2ButtonBox(colors:)`, `Fluent2ButtonLook.box(colors:)` and `foreground:` of
  `Fluent2ToneColors`, `Fluent2ButtonColors`, `Fluent2TagColors` and `Fluent2BadgeColors` are required, as their old
  names were in 4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view it ran past the bottom.

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one. `lib/fix_data.yaml` lists every rename.

- **face is colors, surface or target:** `Fluent2ButtonFace`, `Fluent2BadgeFace`, `Fluent2TagFace` and
  `Fluent2FieldFace` are `Fluent2ButtonColors`, `Fluent2BadgeColors`, `Fluent2TagColors` and `Fluent2FieldColors`
  (`Fluent2ButtonLook.face` and `Fluent2ButtonBox.face` are `colors`; `fluent2FieldFace` and `fluent2FlyoutFace` are
  `fluent2FieldColors` and `fluent2FlyoutColors`); `Fluent2OptionFace`, `Fluent2MenuRowFace`, `Fluent2TabFace` and
  `Fluent2PaneItemFace` end in `Surface`; `Fluent2PressFace` is `Fluent2PressTarget`, `Fluent2ChoiceFace` is
  `Fluent2ChoiceFocusRing`, `faceAlignment` is `childAlignment`, `Fluent2Layout.touchFace` is `controlExtent` and
  `fluent2FaceSize` is `fluent2IndicatorSize`.
- **ink is foreground or colour:** the `ink` of `Fluent2ToneColors` and of the button, badge and tag colours is
  `foreground`; `Fluent2PartInk` is `Fluent2PartContentStyle` (its `words` is `textStyle`); `fluent2PlaceholderInk`,
  `fluent2ChosenInk` and `fluent2EasedInks` are `fluent2PlaceholderColor`, `fluent2ChosenColor` and
  `fluent2EasedColors`.
- **ground is background:** `Fluent2MediaGround` is `Fluent2MediaBackground`, `Fluent2ThemeData.tintedGround` is
  `tintedBackground`, `Fluent2Layer.groundOf` is `backgroundOf`, the charts' `ground` is `background`, and
  `fluent2OnTintedGround` and `fluent2SolidGround` end in `Background`.
- **rim is border:** `fluent2Rim`, `fluent2StateRim` and `fluent2KeepsRim` are `fluent2Border`, `fluent2StateBorder`
  and `fluent2KeepsBorder`; Windows' `Fluent2WinRim`, `Fluent2WinRimPainter` and `Fluent2ButtonBox.rim` take WinUI's
  name, the elevation border.
- **room, floor and words:** `sideRoom` and `glyphRoom` are `sidePadding` and `iconOnlyPadding`, `Fluent2HangRoom` is
  `Fluent2HangingIndent`, `touchFloor` and `tapFloorOf` are `minTapTargetSize` and `minTapTargetOf`, `fluent2Words`,
  `fluent2OwnWords`, `fluent2WordsWidth`, `fluent2TouchWordsLine` and `fluent2OwnWord` are `fluent2Text`,
  `fluent2OwnTextStyle`, `fluent2TextWidth`, `fluent2TouchTextLine` and `fluent2LocalizedString`, `menuItemWordsInset`
  is `menuItemTextInset`, and `fluent2WellWash` is `fluent2WellOverlay`.
- **Text fields on ui_core's `RawTextField`**, with Fluent 2's own selection handles (`Fluent2TextSelectionControls`)
  and lens (`Fluent2TextMagnifier`), where 4.0.0 showed Material's and Cupertino's. `Fluent2FieldContextMenu` takes
  ui_core's words in a language Fluent 2 has none of its own for.
- A `Fluent2Page` moves Fluent 2's way whatever the app's `ThemeData` names, as a `Fluent2PageRoute` does.
- **`Fluent2Theme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Fluent 2's colours and
  a `PageTransitionsTheme(builders: fluent2PageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `fluent2MaterialWords` and `fluent2CupertinoWords`. `Fluent2App` and `Fluent2Theme`
  still install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- A full-screen `Fluent2SheetPage` pushes a `Fluent2PageRoute`, the route `Fluent2App` pushes for every page, in place
  of a `MaterialPageRoute`.
- The keyboard focus ring follows ui_core's `RawFocusShown`, as the other parts' rings do.
- The API docs use plain Flutter words: background, foreground, text colour, padding, border, overlay.

## 4.0.0

Fluent 2 on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await fluent2LoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** fluent2_design_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing fluent2_design_ui draws or does changes. Take `fluent2_design_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no fluent2_design_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`fluent2_design_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:fluent2_design_ui/fluent2_design_parts.dart`. `Fluent2ChromeMetrics`, `Fluent2Account`, `Fluent2AccountScope`, `Fluent2Bell`, `Fluent2Page`, `Fluent2SheetPage` and `Fluent2ShellInsets` keep their names and come from `package:fluent2_design_ui/fluent2_design_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `fluent2_design_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`fluent2InventoryHeights`, `fluent2Inventory`, `Fluent2InventoryGallery`, `Fluent2Presentation`, `Fluent2Preview`, `fluent2ActionOf`, `Fluent2ShellTab` and `fluent2OnMedia` are gone.** An app's navigation is `Fluent2AppShell`; the preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `Fluent2Host(platform:)` and `Fluent2App(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the ambient `Theme`'s, which is the device's unless the app's theme names one. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
- **A `Fluent2Pressable` in a group (`inGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

## 2.2.0

- Drive the carousel from your own pager; a swiped row opens as Fluent's does.

## 2.1.0

- Fluent's own ground by default; Fluent's danger ink by night; a check box, a radio and a switch lay out as Fluent
  React's; a row of tabs keeps its first tab's inset; a chosen option and a checked menu item wear Fluent's check
  alone; Fluent's sizes under a finger; the floor is yours; an accordion's header is Fluent's 44 tall.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- 2.0: make Fluent 2 yours; the look's signature, as options on the theme; a theme slot and a style for every part;
  words and glyphs as widgets; nothing is held to a band; every part reads its style's sizes, shapes and edge; a state
  keeps its colour on your side; five presets as code.

## 1.0.0

- The app; one scroll bar, Fluent's; a palette swatch; the text input types come with the main library; a one-choice
  set reads as one; at `Fluent2Density.compact` a text field's words start where a select's and a date field's do;
  breaking: one palette in the package; breaking (parts library).

## 0.11.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a select or a date picker in a labelled `Fluent2FormField`
  is heard once.

## 0.10.0

- A Windows 11 flavour.

## 0.9.1

- A part's own corners; the host; a page's acts on a desk; a control's name heard once.

## 0.9.0

- Requires ui_core 0.8.4; corners on the theme; `Fluent2Pressable.radius`, `Fluent2PressFace.radius`,
  `Fluent2FocusRing.radius` and `Fluent2Flyout.radius` are nullable; deprecated `Fluent2Radius.small`, `.medium`,
  `.large`, `.xLarge` and `.x2Large`, `Fluent2ChromeMetrics.layerRadius` and `.sheetRadius`.

## 0.8.0

- Requires ui_core 0.8.3; the host; list rows; text size; the example; the README; radio groups; messages under
  fields.

## 0.7.0

- Requires ui_core 0.7.2; removed `Fluent2Layout.touchHitTarget`, `Fluent2Layout.minHitTarget` and
  `Fluent2ChromeMetrics.menuItemTouch`; new `Fluent2ThemeData.fontFamilyFallback` (`from`, `copyWith`);
  `showFluent2DateRangePicker` lets go of its calendar controller when its dialog closes; six palettes.

## 0.6.2

- Requires ui_core 0.6.1.

## 0.6.1

- `Fluent2DateBlock` and `Fluent2WeekStrip` say their weekdays and months in the app's words and digits.

## 0.6.0

- Requires ui_core 0.6.0.

## 0.5.0

- Needs ui_core 0.5.1; a field's words take Flutter's names; a dialog from 480 wide and a sheet's foot lay their
  buttons out with ui_core's `RawActionBar`; `Fluent2Combobox` and `Fluent2MultiSelect` say on their input whether
  their list is expanded.

## 0.4.1

- Needs ui_core 0.4.1; adds `Fluent2ListItem.action`, a control after the row's end; `Fluent2Combobox` and
  `Fluent2MultiSelect` ring an option only after a key, as `Fluent2Select` does; adds `Fluent2Button.danger`, for an
  act that loses something (Delete, Discard), and `danger` on `Fluent2Dialog.confirm`.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; an on/off `Fluent2IconButton` (`selected` set) and a
  `Fluent2ToggleButton` read as Flutter's `IconButton(isSelected:)` does.

## 0.3.4

- Stands on ui_core 0.3.4; labelled switches, checkboxes, and radio buttons draw their keyboard focus ring around
  the label and indicator; tab enters radio and single-choice toolbar groups once; checkboxes, switches, and
  selectable table rows each announce a single control role.

## 0.3.3

- `Fluent2FormField` builds on ui_core 0.3.2's `DesignField` (this release needs ui_core 0.3.2); a form field's info
  label no longer reads the label a second time.

## 0.3.2

- The password visibility button now responds to Tab, Space and Enter; line and area chart callouts size to their
  series names and values; data grid cells wrap long values; the disabled composer wraps its placeholder and uses a
  higher-contrast text color.

## 0.3.1

- Touch menu and list rows fill their 48 px targets. Selected rows have a
  consistent 4 px inset on all sides.
- Actions in a single-line message bar have 12 px of padding on touch devices.

## 0.3.0

- Requires ui_core 0.3.0 for keyboard navigation, screen reader support, focus handling, and route transitions;
  `showFluent2Sheet` no longer takes `transitionDuration`; `Fluent2WindowClass` is gone; `Fluent2Tooltip` and
  `Fluent2Rating` are now `StatelessWidget`s (each builds ui_core's part); dialogs and sheets.

## 0.2.1

- Reduce Motion on iPhone and iPad; counts in any language; from ui_core 0.2.1.

## 0.2.0

- Breaking: tap targets take room; any language; `Fluent2Theme.of` falls back; a `style:` on the themed parts; the
  menu theme reaches every menu; page motion of its own; heard once, with their state; deprecated: a free acrylic and
  free elevations; `Fluent2Colors.fromMap` is an expert's escape; thirty languages; toolbar groups; hover cards.

## 0.1.0

- First release; seven presets; navigation and pages; fonts and glyphs.
