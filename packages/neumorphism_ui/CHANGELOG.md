## 5.16.0

### Added

- `NeumorphicDevice` says which device the components are made for. With `desktop` controls are 40 high. With
  `mobile`, for a phone and a tablet, they are 48 high. Set `device` on `NeumorphicApp`, on a `NeumorphicHost` or in
  `NeumorphicThemeData`. Without it the device decides, as before. With `mobile` a mouse gets the room of a finger
  too, for a till or a screen on a wall. A `density` still sets the sizes whatever the device is.
  With a device the rows of a menu are as high as the controls. Without one they are 48 everywhere.
- `NeumorphicContents` lists the headings of a long page beside it, marks the one that is read and goes to any of
  them. On a phone a button above the page opens the list.
- `NeumorphicDatePicker`, `NeumorphicDateField`, `NeumorphicDateRangePicker` and `NeumorphicCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `NeumorphicTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens a sheet.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `NeumorphicSparkline`, `NeumorphicPageDots`, `NeumorphicStepProgress`,
  `NeumorphicTimeline` and `NeumorphicMeter` after the name, such as "Storage, 70%". It read the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.15.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `NeumorphicTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin",
  it showed the new ones.
- A screen reader hears the error of a `NeumorphicTextField`, a one-time code, a `NeumorphicRadioGroup`, a
  `NeumorphicNumberField`, a `NeumorphicFileUpload` and the date and time pickers once as it comes, and stays in the
  field meanwhile. It needs ui_core 3.28.0.
- A screen reader hears the name of a `NeumorphicDialog`, a `NeumorphicSheet` and a `NeumorphicBottomSheet` as it opens,
  and on a computer the keyboard focus goes into it. It needs ui_core 3.28.0.
- On a phone held sideways a `NeumorphicNavigationRail`, a `NeumorphicNavigationDrawer`, a `NeumorphicNavigationBar`
  and the side of a `NeumorphicAppShell` keep clear of the notch. It lay over the icons.
- A screen reader finds the words of an `error` widget once, with its field. It read them a second time under it.

## 5.14.0

### Added

- The skill `neumorphism-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `NeumorphicMentions` opens and closes with a movement, as that of a `NeumorphicSelect` does. It was
  there and gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The first toast makes room for the second with a movement. It jumped.
- The README's table names only components the package has. It also listed a floating action button and pull to
  refresh.
- A knob of a `NeumorphicRangeSlider` and of a `NeumorphicColorPicker` stays visible while you hold it. It lay flush
  with the ground, so that the line had a gap where it was.
- A sheet that you open with a key in a window of 1024 or wider has the focus on its first control, as on a phone.
  Nothing in it had the focus.
- With the keyboard focus on the menu of a `NeumorphicSplitButton` no light falls on its first button. A white bar lay
  over its end.
- A `NeumorphicCombobox` and a `NeumorphicMultiSelect` show the focus again as soon as their list closes. They waited
  until it had faded.
- A screen reader hears which page of a `NeumorphicPagination` is the current one. It heard of each page that it is not
  chosen.
- Between two rows of a `NeumorphicReorderableListView` is one line, also when the rows are `NeumorphicListTile`s, and a
  lifted row has none. Each tile drew a second one.

## 5.13.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `NeumorphicCombobox` and of a `NeumorphicMultiSelect` opens and closes with a movement, as that of a
  `NeumorphicSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.12.0

### Added

- A finger or a mouse can push the thumb of a `NeumorphicSwitch` to the other side, also in a `NeumorphicSwitchRow`.
  Letting go past the middle turns it, and so does a quick push. A tap turns it as before.
- An app can say one text of Neumorphism in other words and keep all others in the user's language. Extend
  `NeumorphicLocalizationsEn` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same
  with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Neumorphism are now in the 30 languages of ui_core, such as "Drop files here", "Forecast" and "4 nights".
  Some of them were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and
  texts you give yourself still come first. It needs ui_core 3.24.0.
- Tab closes an open `NeumorphicSelect` or a menu of `showNeumorphicMenu` and goes on to the next control, and Shift+Tab
  goes back to the button that opened it. Tab went round in the menu before.
- Escape in a `NeumorphicSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `NeumorphicSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that
  starts with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `NeumorphicSlider` or `NeumorphicRangeSlider` puts it back where the drag began. It needs
  ui_core 3.24.0.
- Tab reaches a `NeumorphicNavigationDrawer`, a `NeumorphicNavigationRail` and a `NeumorphicNavigationBar` once, at the
  selected destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with
  their position, as in a `NeumorphicAppShell`. It needs ui_core 3.24.0.

### Deprecated

- 18 texts of `NeumorphicLocalizations` that no component shows: `create`, `pullToRefresh`, `releaseToRefresh`,
  `refreshing`, `refreshed`, `reorder`, `moveUp`, `moveDown`, `play`, `pause`, `typeCommand`, `colour`, `hue`, `opacity`,
  `hex`, `sortedAscending`, `sortedDescending` and `average`.

### Fixed

- With a mouse the text in a `NeumorphicInputGroup` starts where that in a `NeumorphicTextField` does. It was 4 px
  further in.
- An icon at the start of a `NeumorphicInputGroup` and the text after it are where they are in a `NeumorphicTextField`.
  With a mouse the text was 6 px further in.
- Page Up and Page Down move a `NeumorphicSlider` by a tenth of its range.
- A screen reader gets the actions of a `NeumorphicSwipeActions` on the row itself.
- In a menu the same letter typed again goes to the next item that starts with it.
- In a `NeumorphicToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab
  goes on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- The fifth and the sixth slice of a `NeumorphicPieChart` are filled a little inside their outline. Before, the last
  three looked nearly the same.
- A button or a row with a `NeumorphicLinearProgressIndicator` or a `NeumorphicCircularProgressIndicator` in it is a
  button for a screen reader. It was a progress bar.
- A `NeumorphicTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the
  mouse is on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core
  3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- For a screen reader the button of a `NeumorphicPopover` says itself whether the popover is open, not an element
  without a name round it.
- A screen reader no longer says "not selected" on every row of a menu that has no choice.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- `showNeumorphicDateRangePicker` lets go of its controller when the page goes away while the dialog is open. It kept
  it in memory.
- In an app without `NeumorphicLocalizations.delegate`, `NeumorphicLocalizations.of(context).localeName` is the language
  of the app. It was always "en_US".

## 5.11.0

### Added

- `RawStatGroup`: put it round `NeumorphicStatTile`s that are beside each other, and their numbers have the same size.
- The skill `neumorphism-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- The package exports `RawTimeOfDay` now, so you don't have to import ui_core for it.
- `NeumorphicSurface.extendBelow`: for a panel of your own at the bottom of the screen, so that no edge shows there.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before. What scrolls in a sheet
  without actions goes down to the bottom of the screen.
- In a browser, pages scroll more smoothly on a phone, and the first visit to an app has shorter pauses. This doesn't
  change how your app looks.

### Fixed

- On a phone the page's text showed through a sheet and an action sheet while they opened, closed or were dragged. Now
  they stay solid.
- The space between the steps of a `NeumorphicBreadcrumb` is even now, also beside a short one.
- A button at the end of a `NeumorphicAppBar` or a `NeumorphicPageHead` with only a title was 7 px above the middle of
  the title. Now it is in line with it.
- A `NeumorphicMultiSelect` is as high as a `NeumorphicTextField`, with a chip as without one: 48 on a touch screen, 40
  with a mouse. It was 8 to 14 px higher.
- A `NeumorphicChip` with a `shape` of an app's own is as high as one without. It was up to 9 px shorter.
- A `NeumorphicIconButton` or a `NeumorphicButton` in a `NeumorphicTextField` or a `NeumorphicInputGroup` has 4 px
  above, below and after it now. A button with a text filled the field from edge to edge, and the space after both was
  larger.
- At 200 % text size a `NeumorphicNumberField`, a `NeumorphicMultiSelect` and a `NeumorphicSelect` are as high as a
  `NeumorphicTextField`, 60. They were 44 to 64.
- The count on a destination of a `NeumorphicNavigationBar` or a `NeumorphicNavigationRail` covered half of the icon.
  Now it is at the icon's corner.
- The number in a `NeumorphicNumberField` was 1.25 px left of the middle. Now it is in the middle.
- The lists of a `NeumorphicCombobox` and a `NeumorphicMultiSelect` look and work like the list of a `NeumorphicSelect`:
  rows as high, the check as large, and the selected row pressed no deeper as the list opens.
- A `NeumorphicPieChart` with a single share shows it, as a whole ring. The ring stayed empty.

## 5.10.1

### Changed

- A page with a `NeumorphicHeatmap` scrolls more smoothly on a phone: on a Pixel 10 at 119 frames a second, up from 81.
  Each kind of light and shade in its cells is blurred once and kept as a picture; they were all blurred anew for every
  frame. On the web it is drawn as before.

### Deprecated

- `shape` and `corners` of a `NeumorphicCellBank`, in `neumorphism_parts.dart`: `look` takes a style that says both.

### Fixed

- A `NeumorphicRoundButton` is drawn as large as its style's `fixedSize` says, filled or not. The style gave it the room,
  and the disc stood in its corner, 44 across.
- A corner scale's `fullMaxRadius` under 24 holds round keys too: a `NeumorphicRoundButton`, filled or not, a composer's
  send button, a round check, the knob of a `NeumorphicSlideToConfirm`, and the figure's groove in a
  `NeumorphicNumberField`. They stayed round beside chips and tags that followed it. The groove of a switch, a slider, a
  meter and a progress bar keeps its round ends, and is square only where `fullMaxRadius` is 0.
- The bubbles of a chat, the keys of a `NeumorphicKbd`, a mention, the outline round a link and the panel of a sheet take
  their corners from the theme's scale. Their corners were the same in every theme.
- A style's `shape`, `borderRadius` and `corners` hold for the whole of a `NeumorphicSplitButton`, a
  `NeumorphicToggleGroup`, a `NeumorphicButtonGroup`, a `NeumorphicLatchGroup` and a `NeumorphicTabBar`, and the lift
  under the focus and a pointer nests in it. In most of them the lift alone took the shape, and the body kept the look's.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- The `trailing` of a `NeumorphicTextField` with several lines, a send button say, keeps to the last line. It stayed at
  the top while the field grew.
- The options in the open list of a `NeumorphicSelect`, a `NeumorphicCombobox` and a `NeumorphicMultiSelect` start under
  the field's value whatever the field's shape and padding are, and the chosen one's words stand clear of its well's rim:
  the list keeps 3 round its rows. In a field with round ends they began at the rim.
- A `NeumorphicSelect` in a roomier density starts its value where every other field does. It stood 2 further in.
- The rows of a `NeumorphicCommand` draw a command's `leading`. It was left out, its room kept empty; an icon given as
  `data` shows as before.

## 5.10.0

### Fixed

- The button in a `NeumorphicScaffold`'s footer is as wide as the page on a phone; from 600 wide it is as wide as its
  words, at the end of the page's column. It needs no `wide` for that. Without it the button stood at
  the start, and with it a tablet's was as wide as the page.
- A menu is as wide as its words, from 180: `showNeumorphicMenu`, a `NeumorphicMenu` in place, a `NeumorphicContextMenu`
  and a `NeumorphicMenuBar`. It was about 290 whatever stood in it, twice as wide as "Delete chat". A `width` given is
  kept.
- A rounder scale, `corners.scaled(1.6)` or a `fullMaxRadius` over 24, makes no badge, chip or tag bigger: they kept room
  for ends that one line never has, and a "3" stood in a bead of 42.
- An entry that destroys something is in the danger colour, its words and its glyph: in a menu, a field's list, a menu of
  commands and on an action sheet. Its words had the ink of all the others.
- A `RawMenuEntry` is drawn as given in a `NeumorphicContextMenu` and a `NeumorphicMenuBar`: its `leading` stands before
  its words. It was left out. So was the `labelWidget` of a title in the bar.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- With less motion a `NeumorphicPageRoute` that closes is gone within 100 ms. With an iPhone's Reduce Motion it stood
  there unchanged for 120 ms.

## 5.9.1

### Added

- A skill for coding agents, `neumorphism-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Neumorphism, and a checklist. `dart run skills@ get --skill neumorphism-ui-screens` puts it in your
  app.

### Fixed

- Under a `segmentedButtonStyle` that speaks of the chosen segment alone, or only of words, the places at rest in a
  `NeumorphicNavigationBar`, a `NeumorphicNavigationRail` and a `NeumorphicNavigationDrawer` stay flat. A raised plate stood
  under each. A style that gives them a fill, an edge, a shape or a depth draws it as before.
- `package:neumorphism_ui/neumorphism_ui.dart` exports ui_core's `RawCarouselController`, `RawTapTargetScope`,
  `RawTapTargets` and `RawTextField`, which the README and the docs tell a page to use. It had to import ui_core for
  them.
- A key with words in a page's bar stays on the page where text is large. At 360 wide with text at 200 % it ran over
  the end.

## 5.9.0

### Added

- `namedRanges` on `NeumorphicDateRangePicker` and `showNeumorphicDateRangePicker`: ranges to choose by their names,
  "Last 7 days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days
  chosen is marked. They stand beside the calendar, and on a phone in a row over it.
- `currentDate` on `showNeumorphicDateRangePicker`.
- `NeumorphicTap.mergeSemantics`: false lets a control inside a press keep a place of its own for a screen reader, such as
  a button in a row.
- `showNeumorphicMenu(align:)`: a menu can end where its key does, at the end of a page. It always began with it.

### Fixed

- A `NeumorphicNavigationBar` is one row on the smallest phone and in large text, too. With five places and an action it
  broke in two on a narrow phone, and the last place stood alone. The bar of a `NeumorphicAppShell` no longer breaks a
  name, either.
- A `NeumorphicNavigationRail` is at least as wide as the longest word of its names. “Proyectos” was broken in two, and
  at large text “Projects” was.
- Buttons of one size are one height: a filled, a plain and a text one. With a shape of your own in the theme (a capsule)
  a plain or text button was taller than the filled one, in a roomy density the filled one was taller, and a fixed height
  was not kept by a large plain button. A filled one out of use in a row keeps its words on one line, as it does in use.
- The figure of a `NeumorphicStatTile` stands alone, so it no longer has the even widths of a column, which left a gap
  round every 1.
- A screen reader hears a control's name once where its `NeumorphicTooltip` says the same. On the web it heard it twice.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A `NeumorphicTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone,
  at once.
- A snack bar is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action. Its action is as large as its words, too.
- A screen reader hears every cell of a `NeumorphicTable`'s row that can be pressed. It passed by a cell that is a widget,
  and a button in one could not be reached.
- Under a mouse the tabs of a `NeumorphicTabBar`, the choices of a `NeumorphicSegmentedButton` and the places of a
  `NeumorphicNavigationBar` and a `NeumorphicNavigationRail` lie still: the wall no longer swells round a name. A press
  shows as before. `NeumorphicTap.hoverRelief: false` does so for a control of your own.
- On the web a page scrolls without a picture drawn in every frame for a dial, its arc, and what the pointer or the
  keyboard's focus is on.

## 5.8.0

### Added

- `NeumorphicSlideToConfirm` and `NeumorphicHoldToConfirm`, for a step that should not happen by accident. `onConfirm`
  may take its time and may fail: the part shows both.
- `NeumorphicMentions` round a text field: people after @, commands after /, each one piece of the text.
- `NeumorphicThumbnail` and `showNeumorphicImageViewer`: a picture opens out of its small one. Page to the next, zoom
  in, or pull it away to close it.
- `NeumorphicBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `NeumorphicThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `NeumorphicTextField` and `NeumorphicTextArea`: how the text could go on, quieter than what is typed.
- `NeumorphicDataTable.detailBuilder`: rows that open to show more under them.
- `NeumorphicMeter.parts`: a meter of several parts, each in a tone of the pigment, picked by a pointer, a tap or the
  arrow keys.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- `NeumorphicScaffold` stands over a phone's keyboard with its footer, so a field at the foot of the page stays in
  sight. An app that padded the page for the keyboard itself has the room twice until it takes that out.
- A page of `NeumorphicScaffold` with no bar above it (a place's first page with its title, a page with none) keeps
  clear of a phone's status bar and goes out under it as it scrolls. Its title stood behind the clock.
- A `NeumorphicPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as
  in a preview. It asked the device alone.

## 5.7.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `NeumorphicSwap` (a word or an icon changes
  where it stands and its width follows), `NeumorphicAnimatedRows` (rows come, go and move over), `NeumorphicCounter` (a
  number that moves on digit by digit), `NeumorphicArrivingText` (text that arrives in pieces, without moving what is
  already there), `NeumorphicFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way
  back), `NeumorphicWorkMark` (waiting, working, needs you, paused, done, failed), `NeumorphicCodeBlock` (lines with
  numbers, additions, removals and copying) and `NeumorphicSoundBars` (a recording drawn as bars, to move through or as
  it is made). Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the
  app's language and a slot in the theme.
- A timeline's entry takes a `mark`, a `NeumorphicWorkMark` for one, in place of its dot. The line makes room for it,
  at any text size.
- `NeumorphicTextField.minLines`: a field of several lines starts at as many and grows to `maxLines` as it is written,
  as a chat's does.
- The package includes Red Hat Mono, a fixed-width typeface, for `NeumorphicCodeBlock`. On the web, Flutter has none of
  its own. Your app's own still wins, in the theme or on the block.

### Fixed

- The date range dialog is as wide as its months, two side by side where the window has the room for them. On a tablet
  and a computer one month stood at the start of a wider dialog, with empty room beside it. A `NeumorphicDialog` whose
  style asks for more than 520 with `maximumSize` gets it.
- Avatars of one `size` are one size, whatever their letters, alone, in a group and with larger text: broad letters made
  a small one grow.
- A `NeumorphicDisclosure` whose title is a row or another widget that is no plain text is heard by it. It was a button
  without a name.
- The initials in a small `NeumorphicAvatarGroup` keep clear of the neck between two faces at 200 % text.
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.
- The names in a `NeumorphicTabBar` keep more room to the ends of their tabs where the row has it.

## 5.6.0

### Added

- `NeumorphicLocalizations.chooseDates`: the date range dialog's title. It comes in every language ui_core speaks; words
  of your own say their `chooseDate` until they give it.
- Where `NeumorphicThemeData.relief` is turned below a fifth, a fine outline takes its place on buttons, fields,
  switches, cards and the rest, and at 0 still shows where each one is. They disappeared into the page before.
  `NeumorphicReliefDepth.outline` carries it for a part of your own.
- `NeumorphicColors.accentMark`, set with `copyWith(pigmentMark:)`: the accent where it is a mark of its own on the
  material, with no words on it (a chosen icon, a switch's slot, a slider's fill, a radio's dot, a dial's scale and
  point, a rating, a progress bar, a chart's series). For an accent that sinks into the wall there. Without it they are
  drawn in the accent, as before.
- The example's Hairline preset: a tenth of the relief, and a fine line round every part in its place.

### Fixed

- `NeumorphicNavigationDrawer` always leaves a phone at least 56 of the page beside it, to press on. On a phone 320
  wide it left 40.
- The date and date range pickers show the whole week on narrow phones. At 320 wide Friday was cut and Saturday out of
  view, at 360 the range dialog hid Saturday, and on phones up to 395 wide it cut the arrow to the next month. The seven
  days now share the width, and the range dialog's sides give way first. A `NeumorphicCalendar` or
  `NeumorphicDatePicker` in a narrow box does the same.
- A chosen range is one smooth channel at every width. A faint light line stood between its days on many phones.
- The date range dialog is titled "Choose dates" and says "Start – End" until a day is chosen. It said "Choose a date"
  twice.
- The on-screen keyboard no longer covers part of a side sheet, a popover or the command palette. Where the window is
  too short, as on a phone on its side with the keyboard up, the title, the content and the buttons of a side sheet
  scroll together, and the field being typed in stays in view. A popover's content scrolls where it has no room. Asks
  for ui_core ^3.14.0.
- The dials, the knobs, the day's rail, the wall (`NeumorphicRelief`), the charts' bars, rings and picked marks, the
  navigation bar, the rail and the drawer follow `NeumorphicThemeData.relief` and `shapeScheme`'s depth. They were
  always drawn at full relief. A chart's thin marks fade more slowly than its well, so they still show in a low relief.
- In the example's Linen and Pebble presets the chosen item can be seen in dark mode: its icon, a radio's dot, a dial's
  and a slider's marks sank into the wall.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- The last name under a chart moves in from the chart's side where it has no room there. It broke onto a second line while
  the others stood on one.
- The last line of a `NeumorphicSkeleton` is 60% wide, as in the other design systems here; it was 65%.
- `NeumorphicDivider` shows in a `Column` that lines its children up at the start. It drew nothing.
- A checked box sinks visibly deeper under the keyboard, as an empty one does, in deep and pale tones of its own colour.
  The colour hid the change.

## 5.5.2

- The API reference on pub.dev is whole again. It broke off in 5.5.0 and 5.5.1, and most classes had no page.

## 5.5.1

### Fixed

- A page takes far less graphics memory in a web build without WebAssembly. The light and the shade inside a sunken edge
  (a field, a well, a chosen segment) are drawn another way and look the same.

## 5.5.0

### Added

- `showNeumorphicDateRangePicker` takes `nightsLabel`, as `NeumorphicDateRangePicker` does: the app's words for the
  length of the range. The dialog always counted it in nights.

### Fixed

- `NeumorphicInputGroup` is as tall as a text field beside it. It stood 7 taller.
- `NeumorphicTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`),
  not the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none.
  Asks for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.4.0

- NeumorphicPageDots keep one even gap round every dot: where the dots take a tap, the current page's longer dot had
  less room either side than the others, and the row stood off its centre.
- `NeumorphicPageDots`: an idle dot's well is shaded far enough toward the quiet ink to read at 3:1 on the ground by day
  and by night (it stood at 1.7:1 and 1.5:1).
- `NeumorphicCarouselView.stepsBesideDots`: stands the step back and on either side of the dots, at any width, for a
  strip a pointer turns where it is narrow, such as a viewer in a dialog on a desktop.
- `NeumorphicTabBar.badges`: a count after a tab's name, beside it, the tabs measured with it and a screen reader
  hearing it after the name. `NeumorphicBadge.plateSize` gives the room a part keeps for a badge.
- A carousel's steps back and on say ui_core's page words in the reader's language ("Previous" and "Next" stay in
  English).
- `NeumorphicFileUpload.acceptsDrops`: an app that takes no drops there (on a phone, say) sets it false, and the well
  leaves out its default 'Drop files here' title; a title the app gives still shows.
- `NeumorphicSwitchRow.check`: the switch row with the checkbox's box in the switch's place: its words in the title
  type, its box on the row's end edge where a switch's slot ends, the whole row one target heard as one checkbox. A
  thing ticked off stands among switch rows as one more row of the same form.
- `NeumorphicMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.3.1

- A `NeumorphicSelect`, or any menu `showNeumorphicMenu` opens, in a popover (a filter popover's select) leaves the
  popover open under it, and the choice holds. Picking closed the popover and the select with it, so the choice was
  lost. Asks for ui_core ^3.8.0.

## 5.3.0

- Every surface tells the parts inside it what it is: `NeumorphicHolder.maybeOf(context)` gives what it draws (`drawn`,
  a `NeumorphicDraw`: raised, sunken or flush, and how deep), its outline (`shape`), its inset (`padding`) and its
  `rim`, null on the wall. `NeumorphicDraw` is on the main library. An app's own container wraps its content in a
  `NeumorphicHolder`, and the look's parts inside mould themselves from it as from a card or a well of the look's.
- A part moulded from what holds it (a step on a part, a floor in a well, a card on a card with no second shadow) is a
  choice, `NeumorphicMerge`: `separate` moulds it as on the wall, so a well in a well stays a second well. Choose it
  with `merge` on `NeumorphicSurface`, `NeumorphicSlab`, `NeumorphicWell` and `NeumorphicCard`, with a
  `NeumorphicMergeScope` over a subtree or one part, or by level in `NeumorphicThemeData.merges` (`NeumorphicMerges`).
  The nearest choice wins. Every default is as in 5.2.1, and nothing draws differently.

## 5.2.1

- A notice's "Error", when it has no title, is ui_core's word for it in another language.
- A date picker's and a day strip's weekday heads follow the app's language where `NeumorphicLocalizations` has no words
  of the app's, as the calendar's do ("Mo Di Mi"); they were English. Asks for ui_core ^3.7.0.
- `neumorphicLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- New `NeumorphicAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up
  and Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `NeumorphicDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader
  hears its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `NeumorphicFieldset` and `NeumorphicCheckboxGroup<T>`: controls that answer one question share one legend, one
  note and one error, and a screen reader hears the legend as the group's name and the group invalid while it has an
  error. With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `NeumorphicToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored
  right to left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a
  text field keeps its own arrows. `overflowBuilder` folds what does not fit into a More control, and a button's label
  stands on one line where the line has room for it. Built on ui_core's
  `RawToolbar`.
- A `NeumorphicDisclosure` head's raised slab (hover, focus, press) stands 14 past the title and the chevron on each
  side, as far as above and below them; the title and the chevron stay on the column's keylines and the rule over the
  head keeps its length. The title touched the slab's start.
- New `NeumorphicStatTile`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
  (`NeumorphicStat` stays the figure of a `NeumorphicStats` row.)
- `NeumorphicStatTile`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `NeumorphicMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- `NeumorphicGauge` is built on ui_core's `RawGauge`: a screen reader hears one node, its name and the figure with its
  note. Its API and drawing are unchanged.
- New `NeumorphicHeatmap`: a grid of values pressed into the surface: each cell a dimple with a raised chip as large
  as its value; the picked cell lifts out of the grid, and keyboard focus lifts the grid's well, with no line round
  either. A mouse shows the cell under it, a tap holds one, a finger scrubs along a row; it is one Tab stop, the
  arrows move a cell at a time, Home and End go to a row's ends (with Control or Command, the grid's) and Escape lets
  go. A screen reader hears `semanticLabel` and a sentence about the data, or the picked cell, and Show data table
  when `onShowTable` is given; `highlight` marks the app's own cell. Built on ui_core's `RawHeatmap`.
- New `NeumorphicScatterChart`: points against two scales in the look's well: a raised knob per point; the picked one
  stands higher, and keyboard focus lifts the plot. Each series has its own mark as well as its own ink. A mouse shows
  the nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series'
  points and Up and Down move between series. A screen reader hears `semanticLabel` and a sentence about the data, or
  the picked point, and Show data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `NeumorphicRulerPicker`: a value picked on a ruler in a sunk well, creased ticks, the value over the scale and a
  raised pill in the pigment over the middle. A drag moves the scale and a fling coasts onto a step. It is one Tab stop:
  the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go to the ends,
  and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- `NeumorphicKnob` turns: given `onChanged`, a press or a drag points it at the pointer, the arrows step it (Page Up and
  Page Down a tenth, Home and End the ends), focus lifts its cap and a screen reader hears a slider. New `divisions`,
  `semanticLabel`, `semanticFormatter`, `onChangeStart`, `onChangeEnd`, `focusNode` and `autofocus`. Built on ui_core's
  `RawDialPicker`.
- New `NeumorphicDateTimePicker`: a day and a time typed in a field's groove, the figure the keys are on lifted in the
  quiet tint; the calendar key at the groove's end raises the month and the time in a sheet, where the filled OK sets
  both. Each figure is a stop the arrows step and digits type; OK sets the day and the time at once, Cancel or Escape
  leaves the value as it was. Built on ui_core's `RawDateTimeField` and `RawDateTimePicker`. Where the day and the
  time do not fit on one line (large text, a narrow phone), the time goes under the day, and a day wider than the
  field breaks after a separator.
- New `NeumorphicTour` and `NeumorphicTourStep`: a short look round a screen, one part at a time. The page dims but
  for the part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last
  step) and Skip; it goes above a part at the foot of the screen. The card is a raised panel on the veiled page, Next
  the filled button. Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was
  when the tour ends; a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3")
  and nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is
  exported with the parts.
- `NeumorphicContextMenu` takes `mergeSemantics`: what it holds and its Show menu are heard as one node, for a child
  that is one thing (a message, a file's tile); a `NeumorphicMessageBubble` in one reads as one sentence with Show
  menu as its action. `regionLabel` names the region a child of several parts stands in.
- `NeumorphicScatterChart` and `NeumorphicHeatmap` name as many ticks, columns and rows as fit with space between
  them, evenly, at any text size and in either reading direction, and a long series name takes a second line in the
  key.
- A name under a line, area or bar chart or `NeumorphicColumnBars` never breaks inside a word; the names thin out
  evenly where they need more than two lines.
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- A chart in a row gives itself a width instead of throwing, a pie's key keeps its figures inside the chart at large
  text, and the sparkline's last mark stays inside its box.
- `NeumorphicHeatmap` and `NeumorphicScatterChart`: the well round the plot ends at the chart's own edge, where it
  reached 14 px past it, into a card's padding and the heading over it.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's raised row, the menu's pointer mode
  and a date picker's pointer mode.
- `NeumorphicRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no
  two numbers meet, and draws each one whole.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `NeumorphicTabBar` or another row of cells longer than its room draws no scrollbar over its labels;
  the fade at its ends says it scrolls.
- On a desktop, a `NeumorphicToolbar` longer than its room scrolls with no scrollbar over its controls.
- A `NeumorphicTabBar` that scrolls opens with the chosen cell in view, clear of the row's faded ends, and keeps it
  there as the choice moves and in a window made narrower.
- A `NeumorphicTabBar` as wide as its labels need shows each whole where the window has room; at large text a long one
  ended in an ellipsis beside free room.
- Buttons and `NeumorphicSplitButton` grow with the reader's text. At 200% an Arabic letter's tail ran out of them; at
  the normal text size each is as tall as it was.
- The dial of a `NeumorphicGauge` and a `NeumorphicMiniDial` keeps its size as the text grows. A figure too wide for
  the dial stands under it, and at 200% text that figure shrank a 104 px dial to about 58.
- Each step of a `NeumorphicTour` opens at the top of its words. After a long step that had been scrolled, the next
  one opened scrolled as far.
- The mark of a `NeumorphicRulerPicker` ends a little above its numbers at every text size; it all but touched the
  number it picked.

## 5.1.0

- A control inside a `NeumorphicFormField` in error is in its error state and heard as invalid: a checkbox's and a
  radio's box take the look's ink on their rim, and a text field, select field, text area, search field, password
  field, input group, combobox, multi-select, select, date field and code input carry the error state, so an outline
  of the app's own takes the failure ink. Before, only the field's message showed the error.
- Parts that take a value and had no error of their own now take `errorText`: `NeumorphicRadioGroup`,
  `NeumorphicNumberField`, `NeumorphicSelectField`, `NeumorphicDatePicker`, `NeumorphicDateRangePicker`,
  `NeumorphicTimePicker` and `NeumorphicFileUpload`. The look's error mark leads the words under the part, as under
  every field, and a screen reader hears the part as invalid, with the words as its hint.
- A `NeumorphicCheckbox` or `NeumorphicCheckRow` with `isError` is heard as invalid; it was only drawn. A
  `NeumorphicTap` takes `isError` for a press that holds a value.
- A carousel turns to the next slide once a swipe passes half the slide, as the other looks' carousels do. Before, it
  turned only past half the strip, which also holds the room for the slide's relief, so a 200 px swipe across a 350 px
  slide sprang back.
- By night a checkbox's socket keeps its rim (a lighter lip and a deeper shade), so the box stands off the wall as
  far as by day, and its hover, press and focus move it as far as by day. Before, the box nearly vanished.
- By night an open list's row sinks under the pointer and presses in under a finger as clearly as by day.
- Every field in error shows the error mark in one place: leading the message under the field. A text field, a text
  area and a search field carried it inside the field before, while a select, a password field and the others led
  the message with it. A date field keeps its calendar in error.

## 5.0.1

- Parts answer the pointer, in depth as every state is. Under a pointer a button, a chip, a tab, a row, a link, a
  navigation item and the parts like them swell off the wall: a longer, softer pair of shadows, short of the lift
  keyboard focus draws, and never a tint. A checkbox's and a radio's socket, a field's well and a switch go part of
  the way to their focus, and a slider's or a range's thumb swells. A disabled part stays as it is, and a part's
  `overlay` style still adds a tint of your own.
- A checkbox goes right in while it is held: its socket deepens to its focus depth under the press.
- A radio's chosen dot is a bead half its socket wide (12, was 10) with its own short shade, so the choice reads at a
  glance.
- A reorderable row's grip shows the keyboard's focus: it rises off the wall, as a key does. Tab reached the grip
  before and nothing showed.

## 5.0.0

Neumorphism stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on neumorphism_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take
`neumorphism_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** neumorphism_ui depends on ui_core and lucide_icons_flutter alone. An app that
  uses Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`NeumorphicApp` and `NeumorphicTheme` no longer install Material's and Cupertino's words.** Neumorphism's parts
  need none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  NeumorphicApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const NotesPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **`NeumorphicPageRoute` is no longer a `MaterialRouteTransitionMixin`.** It plays Neumorphism's page change as
  before, is a route's scope to a screen reader as before, and plays the page under it out as Material's did; it no
  longer has the mixin's `includeRouteSemantics`.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `NeumorphicColors`: `ground`, `faceStart`, `faceEnd`, `rim`, `ink`, `inkSecondary`, `inkTertiary` and
    `accentInk` (`background`, `surfaceStart`, `surfaceEnd`, `innerHighlight`, `text`, `textSecondary`,
    `textTertiary` and `accentText`), with the same names on `copyWith` and `pigmentInk:` and `pigmentInkLit:` there;
    `pigmentInk` and `pigmentInkLit` (`pigmentText` and `pigmentTextOnTint`); `ground:` on
    `NeumorphicThemeData.from` (`background:`, now required, as 4.1 asserted one of the two).
  - `NeumorphicScaffold.railAct` (`railAction`), `NeumorphicTap`'s `faceAlignment` and `faceOutset`
    (`surfaceAlignment` and `surfaceOutset`), `NeumorphicMenu.fieldWords` (`textStart`), `NeumorphicBay.lit`
    (`windowLight`), `NeumorphicRelief.ground` (`notes`), `NeumorphicGroundNote` (`NeumorphicReliefNote`, now the
    class itself, and its `words`: `text`), `NeumorphicTooltipFace` (`NeumorphicTooltipSurface`) and
    `neumorphicWidgetsWords` (`neumorphicWidgetsLocalizationsDelegate`, itself deprecated in 5.0.0).
  - In `neumorphism_parts.dart`: `NeumorphicTapFace`, `NeumorphicLabelInk`, `NeumorphicCellFace`,
    `NeumorphicDayFace` and `NeumorphicFacePlace` (`NeumorphicTapSurface`, `NeumorphicFieldLabel`,
    `NeumorphicCellSurface`, `NeumorphicDaySurface` and `NeumorphicSurfacePlace`); `NeumorphicFieldLabel.lit`
    (`focused`, now required); `NeumorphicLiveText`'s `lit` and `words` (`onTint` and `text`); `leastWords` on
    `NeumorphicBesideOrUnder` and `minWords` on `NeumorphicBeside` (`minTextWidth`); `NeumorphicTrayFree.words`
    (`label`); `NeumorphicPanelRowRaise.rim` (`shadingOnly`); `face:`, `faceDeg:` and `rim:` on the paint
    helpers (`surface:`, `surfaceAngle:` and `innerHighlight:`); `neumorphicFormFace`, `neumorphicIsColourFace`,
    `neumorphicInkOn`, `neumorphicRim`, `neumorphicWideRoom`, `neumorphicWordsOf`, `neumorphicWordsOr`,
    `neumorphicStateInk`, `neumorphicFaceStyle` and `neumorphicFieldWords` (`neumorphicFormSurface`,
    `neumorphicIsColourSurface`, `neumorphicForegroundOn`, `neumorphicBorderSide`, `neumorphicWideButtonSpace`,
    `neumorphicStringOf`, `neumorphicTextOr`, `neumorphicStateColors`, `neumorphicSurfaceStyle` and
    `neumorphicFieldTextStart`).
  - `neumorphicMaterialWords` and `neumorphicCupertinoWords` (deprecated in 4.1.0 as going in 5.0; `dart fix` has no
    replacement for them), with `neumorphicPlatformWordsUnder`, which gave them: an app's own Material or Cupertino
    widgets take their delegates from the app, as above.

### Also in 5.0.0

- A `NeumorphicPage`'s page and a full-screen `NeumorphicSheetPage` are new screens to a screen reader: their routes
  scope their semantics, as a `MaterialPageRoute` and `NeumorphicPageRoute` do. In 4.x a push or a pop of them was not
  heard as a move to another screen.
- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- **Deprecated:** `neumorphicWidgetsLocalizationsDelegate`, which ui_core's `RawWidgetsLocalizations.widgetsDelegate`
  now covers (`NeumorphicApp` gives it); `dart fix --apply` replaces it. It goes in 6.0.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `NeumorphicColors`: `ground`, `faceStart`, `faceEnd`, `rim`, `ink`, `inkSecondary`, `inkTertiary` and
    `accentInk` are `background`, `surfaceStart`, `surfaceEnd`, `innerHighlight`, `text`, `textSecondary`,
    `textTertiary` and `accentText`, in `copyWith` too; the pigment's `pigmentInk` and `pigmentInkLit` are
    `pigmentText` and `pigmentTextOnTint`. `NeumorphicThemeData.from(ground:)` is `from(background:)`.
  - `NeumorphicScaffold.railAct` is `railAction`; `faceAlignment` and `faceOutset` are `surfaceAlignment` and
    `surfaceOutset` on `NeumorphicTap`; `fieldWords` is `textStart` on `NeumorphicMenu` and `showNeumorphicMenu`.
  - `NeumorphicLiveText`'s `words` and `lit` are `text` and `onTint`; `NeumorphicTrayFree.words` is `label`;
    `NeumorphicBay.lit` is `windowLight`; `NeumorphicRelief.ground` is `notes`, a list of `NeumorphicReliefNote`
    (was `NeumorphicGroundNote`), whose `words` is `text`.
  - `neumorphicWidgetsWords` is `neumorphicWidgetsLocalizationsDelegate`.
  - In `neumorphism_parts.dart`: `NeumorphicTapFace`, `NeumorphicCellFace`, `NeumorphicDayFace`,
    `NeumorphicFacePlace`, `NeumorphicTooltipFace` and `NeumorphicLabelInk` are `NeumorphicTapSurface`,
    `NeumorphicCellSurface`, `NeumorphicDaySurface`, `NeumorphicSurfacePlace`, `NeumorphicTooltipSurface` and
    `NeumorphicFieldLabel` (its `lit` is `focused`); `minWords` and `leastWords` are `minTextWidth` on
    `NeumorphicBeside` and `NeumorphicBesideOrUnder`; `NeumorphicPanelRowRaise.rim` is `shadingOnly`; the paint
    helpers' `face`, `faceDeg` and `rim` are `surface`, `surfaceAngle` and `innerHighlight`; `neumorphicFormFace`,
    `neumorphicIsColourFace`, `neumorphicInkOn`, `neumorphicWideRoom`, `neumorphicStateInk`, `neumorphicFaceStyle`,
    `neumorphicFieldWords`, `neumorphicWordsOf`, `neumorphicWordsOr` and `neumorphicRim` are
    `neumorphicFormSurface`, `neumorphicIsColourSurface`, `neumorphicForegroundOn`, `neumorphicWideButtonSpace`,
    `neumorphicStateColors`, `neumorphicSurfaceStyle`, `neumorphicFieldTextStart`, `neumorphicStringOf`,
    `neumorphicTextOr` and `neumorphicBorderSide`.
- **Deprecated, going in 5.0:** `neumorphicMaterialWords` and `neumorphicCupertinoWords`: the look's parts no longer
  read them. Until 5.0 the app and the theme still give them to your own Material or Cupertino widgets; from 5.0 those
  take flutter_localizations' delegates.
- No `intl`: dates, times, numbers and percentages come from ui_core's `RawWidgetsLocalizations`, and the shipped delegate loads at once, with no `initializeDateFormatting`.
- The parts hear of a window resize when the window class changes, not at every pixel: `NeumorphicTheme` sets the theme for the window once, where it stands.
- Rows take their place from their list: in a `NeumorphicList` or a `NeumorphicRailSet` the first row draws no rule above without `isFirst: true` (`NeumorphicListPosition` tells a list of your own). `isFirst: true` still wins.
- The API docs use plain Flutter words: text colour, surface, typeface, background, tint, edge, action, light and dark mode.
- **Text fields on ui_core.** `NeumorphicTextField`, `NeumorphicTextFormField` and every Neumorphism part that takes
  typing are ui_core's `RawTextField`, with Neumorphism's own copy and paste menu (`NeumorphicTextContextMenu`: a
  raised panel on the wall, as before, one line on a phone that pages what doesn't fit, a list on a desktop),
  selection handles (`NeumorphicTextSelectionControls`: a drop on a stem, as before) and lens
  (`NeumorphicTextMagnifier`), light and dark. The text, the caret and the well are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it.** A drag that started beside a
  selection's handle, off the drawn drop but inside that box (Material's touch floor), went to the field and left the
  selection as it was: on iOS the field's drag wins there, and on Android a Neumorphism field's reach takes the finger
  under its line. The handle now stands in that box and the whole box takes the finger; it is drawn as before, and
  the caret's handle still leaves the text round it its taps.
- **No Material under Neumorphism.** `NeumorphicTheme` no longer puts a Material `Theme` under its parts: the menu's
  words come from ui_core's `RawWidgetsLocalizations`. Neumorphism's own routes (`NeumorphicApp`, `NeumorphicPageRoute`)
  change pages as before; an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: neumorphicPageTransitions)`.
- **`NeumorphicApp` and `NeumorphicTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app
  gives none, they give an app's own Material or Cupertino widgets Material's and Cupertino's words, in the app's
  language where material_ui and cupertino_ui translate it. 5.0 stops giving them: an app that uses Material or
  Cupertino widgets adds their delegates itself.
- **Neumorphism's routes on their own.** `NeumorphicPageRoute` and the app's pages lay the page down in Neumorphism's
  motion whatever theme stands above them, and `NeumorphicHost` no longer puts a Material under the app's pages. A
  field's lens is new: `NeumorphicTextMagnifier`, a raised round-cornered lens on a phone and none on a desktop.
- **material_ui and cupertino_ui until 5.0.** neumorphism_ui depends on ui_core ^3.2.0, lucide_icons_flutter,
  material_ui (the page route's `MaterialRouteTransitionMixin` and the deprecated `neumorphicMaterialWords`) and
  cupertino_ui (the deprecated `neumorphicCupertinoWords`), the two delegates `NeumorphicApp` and `NeumorphicTheme`
  give.

## 4.0.0

Neumorphism on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await neumorphicLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** neumorphism_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing neumorphism_ui draws or does changes. Take `neumorphism_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no neumorphism_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`neumorphism_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:neumorphism_ui/neumorphism_parts.dart`. `NeumorphicShellAction`, `NeumorphicChromeScope`, `NeumorphicPage` and `NeumorphicSheetPage` keep their names and come from `package:neumorphism_ui/neumorphism_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `neumorphism_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`NeumorphicTab`, `neumorphicShellAction`, `NeumorphicPresentation` and `NeumorphicPreview` are gone.** An app's navigation is `NeumorphicAppShell`; the preview has no replacement.
- **`NeumorphicShellAction` stands alone.** It carries its fields itself now (`icon`, `onPressed`, `label`, `accent`, `key`) and is const, and `NeumorphicChromeScope.action` and `NeumorphicNavigationBar.action` take a `NeumorphicShellAction`.
- **A `NeumorphicTap` in a group (`inMutuallyExclusiveGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

- **Pictures from an `ImageProvider`.** `NeumorphicMedia(slotId:)` is gone: give `image:` an `AssetImage` or a `NetworkImage`. `NeumorphicPictureCard(slotId:)` is `image:`. With neither, the media draws its `glyph`, or the look's mark. `MediaSlotImage` is gone too.

- **`cssLinear` and `cssRadial` are `neumorphicLinearGradient` and `neumorphicRadialGradient`** (the parts library's gradient helpers), so every public name carries the look's prefix. `dart fix --apply` renames them.

- **`NeumorphicColumnParentData`** is public: `NeumorphicGrow`'s parent data, which the API named while its class was private.

## 2.2.0

- A filled face keeps its words readable; moonstone keeps its blue act.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- 2.0: make Neumorphism yours; every part honours its style, as Material's do; Neumorphism's signature as options; a
  theme of your own; words as widgets; nothing is held to a band; colours as given; five presets as code; nested fills
  follow their group's corners; a state keeps its signal under an app's side.

## 0.10.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets;
  `neumorphism_host.dart` and `neumorphism_parts.dart` follow semantic versioning; pompeii's danger is a crimson,
  apart from the pigment's red.

## 0.9.3

- `NeumorphicAppShell` gives each place's root page its top on a phone or a tablet; a list row's status stays on the
  title's line while it fits; a control in a labelled `NeumorphicFormField` is heard once.

## 0.9.2

- `neumorphicLoadFonts` loads the Lucide icon font the parts draw their glyphs from, as well as Manrope;
  `NeumorphicHost` takes `density` and `shapeScheme`, next to `palette` and `brightness`; `NeumorphicTextFormField`'s
  doc says what a form's `reset()` does with a controller.

## 0.9.1

- Requires ui_core 0.8.7; a bottom sheet stops at the app's tab bar.

## 0.9.0

- Requires ui_core 0.8.6; a theme's corners and relief open within the look's bands; `NeumorphicElevation` and
  `NeumorphicThemeData.elevation` are removed; a part's own corners; `NeumorphicTap.radius` and
  `NeumorphicTapFace.radius` are nullable; a chosen segment is told by its depth and its words together.

## 0.8.0

- Requires ui_core 0.8.2; a field turning wrong, or right again, eases where it changed in one frame; new
  `NeumorphicAppShell`, the app's frame, on ui_core's `RawAdaptiveShell.branches`; new `NeumorphicRadio.suffix`; form
  fields take their column's width at every size, as a text field does.

## 0.7.0

- Requires ui_core 0.7.2; tap targets follow ui_core's floor (`RawTapTargets`); `NeumorphicLocalizations.less` and
  `.more` are no longer deprecated; `NeumorphicBreadcrumb` lays out as ui_core's chip group (`RawChipGroup`);
  `NeumorphicThemeData.from` derives its palette with ui_core's palette maths (`RawPalette`); a sixth palette, capri.

## 0.6.3

- Requires ui_core 0.6.1.

## 0.6.2

- Keyboard focus by night lights a long part with a soft light, as it lights a small one.

## 0.6.1

- The light stands at the top start; `NeumorphicTheme.of` and `maybeOf` place the light by the `Directionality`
  where they are read.

## 0.6.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a calendar writes its days in the app's digits (`RawCalendarDayDetails.label`).

## 0.5.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `NeumorphicTextField.lines` and
  `NeumorphicTextArea.lines` are `maxLines`, as `TextField` names it; `NeumorphicCheckbox.error` and
  `NeumorphicCheckRow.error` are `isError`, as `Checkbox` names it.

## 0.4.3

- A `NeumorphicListTile`'s compact `action` stays at the row's end at every width.

## 0.4.2

- Stands on ui_core 0.4.1; `NeumorphicErrorState` stands in a well, as `NeumorphicEmptyState` does, and its dome
  carries a glyph; the bars of `NeumorphicColumnBars`, `NeumorphicTwoWayBars` and `NeumorphicShareBars` are printed in
  one flat ink; charts read in the page's direction; `NeumorphicTextTheme` is a value.

## 0.4.1

- When a `NeumorphicDialog`'s or a `NeumorphicBottomSheet`'s keys don't fit side by side (long labels on a phone, large text), they stack, each as wide as the slab, the main one on top. Before, they stacked at their own widths at the end, a staircase.

## 0.4.0

- `NeumorphicRadioGroup` is built on Flutter's `RadioGroup`, with a `RawRadio` for each option; `NeumorphicTooltip`
  is built on Flutter's `RawTooltip`; an empty checkbox prints no rim.

## 0.3.5

- A focused checkbox, radio or switch now stays in the wall; a disabled part keeps its moulding; a radio group takes
  its keyboard from ui_core's shared radio group, as every look's does; stands on ui_core 0.3.4; comments and test
  names describe the code rather than how it was reviewed.

## 0.3.4

- A focused slider raises its thumb, as in 0.3.1.

## 0.3.3

- `NeumorphicLocalizations.delegate` now serves every locale.

## 0.3.2

- Tappable list tiles announce their title, subtitle and note together; split menus open at the reading-order start
  of the button in both left-to-right and right-to-left layouts; phone navigation labels use the requested text size
  and wrap into additional rows; `showNeumorphicDatePicker` accepts a `today` date.

## 0.3.1

- Fixed the flat, square-edged rectangle inside text fields, Hearth’s stat tiles and other pressed wells; opening a
  split button now sinks only its chevron in the button’s own colour.

## 0.3.0

- Built on ui_core 0.3.0; `NeumorphicNumberField` is a number field on ui_core's `DesignNumberField`;
  `NeumorphicRating`'s `onChanged` can report 0.

## 0.2.1

- A date range picker's count of nights follows the app's language and its plural forms; the package's tests come in
  three tiers.

## 0.2.0

- A quality release; a press anywhere in a text field's well reaches its words, as a Material field's does; fields,
  sheets and menus no longer crash in apps set to a language other than English; a snack bar's first line and its
  glyph sit level with its act and dismiss keys; shadows are never cut flat.

## 0.1.0

- First release of the Neumorphism design system; five presets in light and dark; theme value APIs, animated
  inherited themes, custom palettes, component themes and state-resolved styles; paired shadows on one surface colour
  and no printed line.
