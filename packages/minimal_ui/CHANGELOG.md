## 5.15.0

### Added

- `MinimalPhoneField` takes your own list of countries. `countries` are those one can choose, such as Austria and Germany: a number from
  elsewhere stays as it is and is an error. `topCountries` stand first in the list, above a line. It needs ui_core 3.30.0.
- `readOnly` of `MinimalPhoneField`, `MinimalMoneyField` and their form fields: the text can be selected and copied but not changed.
- `selected` of a `MinimalSchedule` is the event whose details are open beside it, in its full colour. When `onDaysChanged` fails, the
  schedule says so and has a button to try again. With `RawScheduleView.year()` in `views` it shows a year too.

### Fixed

- In a low window the list of a `MinimalPhoneField` gets shorter and no longer covers the field.
- On a phone the sheet of a `MinimalPhoneField` with few countries is only as high as they are.
- A data grid without rows opens no menu to copy nothing.
- A data grid whose server finds nothing says "No results". It said "No data".
- A short event of a `MinimalSchedule` and the lines of its month are 24 high for a mouse, where they were 22 and easy to miss.

## 5.14.0

### Added

- **`MinimalDraggable` and `MinimalDragTarget` let people drag things into places**, such as files into folders, by mouse, finger, keyboard and
  screen reader. The selected ones go together. The page "Drag and drop" shows it, and how files from another app get there.
- `editor` of a `MinimalMentions`, for mentions and commands in any text editor, such as one for formatted text. It needs ui_core 3.29.0.
- A `MinimalDataGrid` has check boxes that select rows, with a `RawDataGridColumn.selection()`.
- `MinimalDevice` says which device the components are made for. With `desktop` controls are 28 high and rows of a
  menu 32. With `mobile`, for a phone and a tablet, controls are 32 high and rows of a menu 40. Set `device` on
  `MinimalApp`, on a `MinimalHost` or in `MinimalThemeData`. Without it the device decides, as before. With `mobile` a
  mouse gets the room of a finger too, for a till or a screen on a wall. A `density` still sets the sizes whatever the
  device is.

### Fixed

- A screen reader hears the name of a `MinimalDataGrid` where it opens the menu of its cells.
- The button of `MinimalContents` no longer cuts "On this page" when there is room for it.
- A screen reader hears the name, the help and the error of a `MinimalInputGroup`, `MinimalMoneyField` or `MinimalPhoneField` with a
  button in it on the field itself.
- On a Mac, VoiceOver reads the value of `MinimalMeter`, `MinimalSegmentBar`, `MinimalPieChart` and `MinimalTimeRangePicker` after
  the name, such as "Storage, 70%". It read the name alone. A check box that is mixed says so.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.13.0

### Added

- **`MinimalWizard` is a form in steps**, for a page or a sheet. Next checks the fields of a step; a step can be skipped or depend on
  an answer. The last button checks all steps again, is busy while your app saves, and says above it what failed.
- **`MinimalPhoneField` takes a phone number of any country.** It writes the number as its country does while you type, and
  a number pasted with its calling code changes the country. The list of countries has a search. It needs ui_core 3.28.0.
- **`MinimalMoneyField` takes an amount of money**, a `RawMoney`. It parts the thousands while you type and fills in the cents
  as you leave it. With several currencies the sign is a button to choose one.
- `MinimalPhoneFormField` and `MinimalMoneyFormField` are the same in a `MinimalForm`.
- **`MinimalFilterEditor` lets people put conditions together**, such as "Due date: before Friday" or "Hours: more than 2", to see only
  the rows they ask for. Each condition is a chip that opens in a popover, or in a sheet on a phone. `MinimalFilterEditor.panel` shows
  them open below each other, with groups of which all or any count. Your app gets a `RawFilterGroup`, tests its rows with it or reads
  it for a query, and can write it as JSON.
- `search` of a `MinimalMultiSelect` finds its options as people type, and can take time and fail. `semanticLabel` names one without a label.
- `axis` of a `MinimalEdgeFade`, for a list that scrolls up and down.
- **The items of a `MinimalTreeView` can be dragged to another place** (`onMove`, `canMove`), with a mouse, a finger or the keyboard. A closed
  folder opens as something rests on it, and a line shows where it goes between two others.
- **Things go from one part of a page to another**: put a `RawDragArea` round both. The rows of a `MinimalReorderableListView` and the
  cards of a `MinimalBoard` go into the folders of a `MinimalTreeView` (`onAccept`, `onWillAccept`), the selected ones together, and a
  small card with their number goes along. `feedbackBuilder` draws another one.
- `dragWithMouse` of a `MinimalReorderableListView` lets a mouse drag a row from anywhere on it, and not only by its grip.
- **`MinimalDatePicker` also takes a month, a quarter, a year or a week** (`MinimalDatePickerMode`). The value is its first day. A week reads
  "Dec 28, 2026 – Jan 3, 2027", or "Week 53 of 2026" where weeks are numbered.
- **`MinimalTimeRangePicker` takes a range of times**, such as 9:00 to 17:30. Start and end are chosen side by side, in a sheet on a phone, and the
  field shows the length. An end before the start is on the next day.
- **The name of the month leads to the other months and years**, in every calendar, so that a date of birth is a few presses away.
- `unit` of a `MinimalCalendar` and a `MinimalDateRangePicker`, for whole weeks, months, quarters or years, such as January to March.
- `showWeekNumbers` of the calendar and both date pickers, and `firstWeekday` of a `MinimalDatePicker`. The numbers show by themselves where
  people choose a week that begins on Monday.
- A `RawNamedDateRange` needs no label any more: `RawNamedDateRange.lastDays(7)` reads "Last 7 days" in the app's language.
- **`MinimalSchedule` shows events by days and hours**, as a calendar app does: a day, a week, a month, an agenda, or people beside each
  other. They are of any type of your app. On a phone three days stand in place of the week, and a month has dots with
  the events of a day below. It folds to one week as people scroll that list. The schedule turns by a swipe, the arrows or Page Up and
  Page Down. With `onCreate` people draw a new event over free time, and with `onMove` they drag one to another time or make it longer
  by its edge, by mouse, finger or keyboard. `MinimalScheduleEvent` draws one in a tone or a colour of your own. It needs ui_core 3.28.0.
- **`MinimalDockView` shows panels side by side, in groups with tabs, and people arrange them as in an editor.** They drag a tab to other tabs,
  to a side of a panel or to an edge, by mouse, finger or keyboard, close a side to its tabs and make it wider. What is typed in a panel stays
  wherever it goes. Your app keeps the `RawDockLayout` and can save it. In a narrow window all panels are tabs of one group. It needs ui_core 3.28.0.
- **`showMinimalImageCropper` lets people choose the part of an image that your app uses**, such as a portrait for their account or a cover.
  They move and zoom it with two fingers, a mouse or the keyboard, straighten it on a ruler, turn and mirror it. The part has the shapes
  you give: a ratio, a square, a circle or any. It is a page on a phone and a dialog in a wider window; `MinimalImageCropper` is the
  same in a page of your own. Your app gets a `RawImageCrop`, shows it with a `RawCroppedImage`, also in a `MinimalAvatar`, and can
  cut the image itself with `toImage`. It needs ui_core 3.28.0.
- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.
- **`MinimalDataGrid` is a table of thousands of rows**, whose cells people select with a mouse, a finger or the keyboard and copy into a
  spreadsheet. Its columns sort, stay in view, and can be made wider, moved and hidden. With `onRowsChanged` people type into the cells
  and paste from a spreadsheet; what can't be read says so in its cell, and a message counts what didn't fit. Rows stand in groups with
  their totals (`groupBy` of its controller), and `RawDataGridController.tree` shows things that hold others, such as projects and their parts.
  `RawDataGridController.lazy` loads rows from a server or a database as people come to them: grey bars stand for those on their way,
  and a button tries again what failed. To copy rows that aren't there yet it loads them first, and a message says so. With a `save` it
  saves what people type: a cell that the server refuses is marked, a tooltip says why, and a message has a button to mend it. Groups and
  their sums can come from the server too.
- **`MinimalVideoControls` are the controls over a video**: play, a line with the chapters and what is loaded, ten seconds back and on,
  speed, loudness, subtitles and the whole window. They go away while it plays and come back with the mouse, a tap or a key, and the
  keys are those of players in a browser. With a mouse they are in one row, and for a finger the large buttons are in the middle. What
  has no room goes into one menu.
- **`MinimalAudioControls` are the same for a podcast or a song**, in one row or with the line above the buttons. Neither plays anything:
  give them a `RawPlayback` of video_player, media_kit, just_audio or a player of your own. They need ui_core 3.28.0.
- **People zoom in a `MinimalLineChart`, a `MinimalAreaChart` and a `MinimalBarChart`** when you give it a `range`, a `RawChartRangeController`:
  with two fingers, with Control or Command and the wheel, or by marking a few days with the mouse. Charts with the same controller move
  together, and your own buttons set it, such as `RawChartRange.last(30)`. The bars have a scale then. It needs ui_core 3.28.0.
- **`MinimalChartOverview` is a small chart of everything for below them.** People drag its window, or one of its two ends.
- A `MinimalSegmentedButton` with a `value` of null has no segment selected.
- **`MinimalContents` lists the headings of a long page**, as "On this page" beside an article: it marks the one that is read and goes to
  any of them. In a narrow window a button above the page opens the list. It finds the titles of the sections by itself, and a heading
  of your own in a `RawContentsHeading`. `RawContentsController` opens the page at one, such as for a link. In a wide window the page and
  its list stand in the middle, 720 wide without the list; `maxPageWidth` changes that. It needs ui_core 3.28.0.

### Changed

- With a large text size, `MinimalStepProgress` names only the current step sooner, before the names are cut off.
- While a button in a `MinimalInputGroup` or a `MinimalPasswordField` has the focus, only the button has a ring. The field around it had
  one too.
- What scrolls in a sheet without buttons runs down to its edge. It was cut off a little above it.
- The text field of a `MinimalMultiSelect` stays on the line of the choices in less room, so that an empty line below them is rarer.
- A `MinimalDateRangePicker` begins with its dates and ends in a calendar, in the same face as a `MinimalDatePicker`, so that the fields of a form are
  alike. It began with a calendar and ended in two arrows.
- Its two months are last month and this one where there is more to choose before today than after it, as for a report. They were this month and the next.
- The calendar of a `MinimalDatePicker` uses the `calendar` style of the `MinimalComponentThemes`, as a `MinimalCalendar` does, and its arrows stop at
  `firstDate` and `lastDate`. They led on to months without a day to choose.
- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".
- The steps of a line or an area chart that would read the same, such as 1.2k at 1,210 and at 1,220, are written in full.

### Fixed

- The circles of a `MinimalStepProgress` with `onStepPressed` stay where they are when a step is done. On a phone they moved apart.
- The page of `MinimalPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A `MinimalTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A long choice in a `MinimalMultiSelect` is shortened. It ran out of the field on a phone or with a large text size.
- A screen reader hears the error of a `MinimalInputRow`, a `MinimalSelect`, a `MinimalRadioGroup`, a
  `MinimalNumberField`, a `MinimalFileUpload` and a date picker once as it comes, and stays in the field meanwhile. It
  needs ui_core 3.28.0.
- On a phone held sideways the side of a `MinimalAppShell` keeps clear of the notch. It lay over the icons.
- **The first page with a `MinimalTabBar` opens faster in a browser.** It stood still for up to a quarter of a second. Tabs that fit
  are no longer drawn in a layer of their own for a fade that doesn't show, and the line under the chosen tab is drawn ahead.
- A screen reader reads an `error` of your own that isn't a `Text` on a field without an `errorText`. It said nothing of it.
- Pointing along a line of more than 200 values is up to twice as fast.

## 5.12.0

### Added

- The skill `minimal-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `MinimalMentions` opens and closes with a movement, as that of a `MinimalSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The mark of a `MinimalRefreshIndicator` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The README's table names only components the package has. It also listed a floating action button and a wheel
  picker.
- With `dialogFrom: null`, a press beside a sheet of `showMinimalBottomSheet` or `showMinimalActionSheet` in a wide
  window closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.
- A screen reader hears of the button that opens a `MinimalDateTimePicker` only that it is open or closed. It said that
  it was not selected as well.

## 5.11.0

### Fixed

- The focus ring of a `MinimalSelect` and of a `MinimalChoiceRow` is whole at the bottom. The line at their foot was
  drawn over it.
- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `MinimalCombobox` and of a `MinimalMultiSelect` opens and closes with a movement, as that of a
  `MinimalSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times. The plus and the minus of
  `MinimalNumberField` go on while the key is held.

## 5.10.0

### Added

- A quick push turns a `MinimalSwitch`, also when it ends before the middle.
- `minimalChartPalette` takes a `count`: the colours for so many series, no two of them alike.
- `showMinimalSnackBar` returns the message: `dismiss()` closes it, and `closed` completes when it is gone.
- An app can say one text of Minimal in other words and keep all others in the user's language. Extend
  `MinimalLocalizationsEn` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same
  with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Minimal are now in the 30 languages of ui_core, such as "Send message", "Drop files here" and the names
  of the priorities. Some of them were in English in every language. An app needs nothing but
  `RawWidgetsLocalizations.delegates`, and texts you give yourself still come first. It needs ui_core 3.24.0.
- Tab closes an open `MinimalMenu` or a `MinimalSelect` and goes on to the next control, and Shift+Tab goes back to the
  button that opened it. Tab went round in the menu before.
- On a closed `MinimalSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `MinimalSlider` or `MinimalRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `MinimalNavigationBar`, a `MinimalNavigationRail` and a `MinimalNavigationDrawer` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `MinimalAppShell`. It needs ui_core 3.24.0.

### Fixed

- The text in a `MinimalInputGroup`, in an empty `MinimalMultiSelect` and in the open list of a `MinimalMultiSelect`
  starts where that in a `MinimalTextField` does. It was up to 4 px further in.
- An icon at the start of a `MinimalInputGroup` is 16 px, as in a `MinimalTextField`, unless you give it a size, and the
  text after it starts where it does there.
- When Escape closes a menu, a select or a date picker that a finger or a mouse opened, the button that opened it gets
  the focus, so that Tab goes on from there.
- Page Up and Page Down move a `MinimalSlider` by a larger step.
- A screen reader gets the actions of a `MinimalSwipeActions` on the row itself.
- In a menu, letters typed quickly spell the start of an item.
- In a `MinimalToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab
  goes on to it. Before, it left the toolbar.
- In Chinese, Japanese and Korean a screen reader said a count such as "4 of 5" as a place, "the 4th of 5".
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- In a `MinimalMultiSelect` with several lines of tags a finger hits every cross over 40 px of height, as with one line.
  In the first and the last line it was 36. For this the field has 4 px more space above and below it.
- Escape held down in a `MinimalSearchField` clears it and no more. It also closed the dialog round it.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. In several styles the second and the third were the same grey. One that is like another is darker or lighter
  now, also when there are more than the theme has colours. It needs ui_core 3.24.0.
- The arrow keys and Enter choose in the menu of a text field that the Menu key opened, and the item they are at is
  highlighted.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `MinimalTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core
  3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `MinimalMenu` or a `MinimalPopover` is open, on the button that opens it.
- A screen reader says whether a `MinimalSelect`, a `MinimalDatePicker`, a `MinimalDateRangePicker`, a
  `MinimalTimePicker` or the calendar of a `MinimalDateTimePicker` is open.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.9.0

### Added

- `RawStatGroup`: put it round `MinimalStat`s that are beside each other, and their numbers have the same size.
- The skill `minimal-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- `MinimalDatePicker.selectable` says which days can be chosen, as `MinimalDateTimePicker.selectable` does.
- The package exports `RawBranchBackBehavior`, `RawCorner`, `RawCornerScale`, `RawCorners`, `RawShapeScheme`,
  `RawTabController`, `RawTapTargetScope`, `RawTimeOfDay` and `RawWidgetsLocalizations` now, so you don't have to import
  ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar and keep clear of the home indicator. They ended above
  the bar before.
- The first menu of a visit opens much faster in a browser.

### Fixed

- The space between the steps of a `MinimalBreadcrumb` is even now, also beside a short one.
- As the message in a `MinimalComposer` grew, its buttons could go out of sight at the bottom of a window. Now the page
  scrolls until all of it is in view.
- In the list of a `MinimalSelect` that a click opened, the first press of an arrow key seemed to do nothing. Now it
  moves on from the selected row, and in a `MinimalMenu` from the chosen item.
- A `MinimalIconButton` in a `MinimalTextField` or a `MinimalInputGroup` takes the field's height, and with a mouse a
  `MinimalMultiSelect` is as high as the other fields. They were 2 to 4 px higher.
- At 200 % text size a `MinimalNumberField` is as high as the other fields on a touch screen, 52. It was 48.
- The text of a row in a menu, a select or a combobox was hard to read while the row was pressed, grey on a darker grey.
  Now it can be read.
- The lists of a `MinimalCombobox` and a `MinimalMultiSelect` look and work like that of a `MinimalSelect`: the selected
  row isn't filled as the list opens, the row that the arrow keys are on has the ring, and the rows and their text are
  in the same place.
- The text of a row in a context menu, a `MinimalMenuBar` and the menu of a `MinimalSplitButton` is vertically centred
  by its capitals, as in a `MinimalMenu`. It was 1.5 px too high.
- The inside of a picked point in a line or area chart and the gaps of a pie chart had the card's colour of the theme.
  Now they show what is behind the chart. `fill` in the chart's style still sets a colour.
- A `MinimalPasswordField` didn't show a `label`, `hint`, `helper` or `error` given as a widget. Now it does.
- The calendar of a `MinimalDateTimePicker` ignored its `selectable`. Now a day that is not allowed is pale and can't be
  chosen.
- When a chosen row of a `MinimalDataTable` was no longer in its `rows`, `onSelectionChanged` was called during the
  build, and a `setState` in it threw an error. Now it is called after the build. The chosen rows also stay chosen when
  you add a column.
- If two actions of a `MinimalSplitButton` had the same label, the menu showed the last one twice. Now it shows both.
- The rows of a `MinimalMenu` that a tap opens take `textStyle` and `iconSize` from its style, as those of a long press
  do.
- `MinimalFormat.weekday` and `MinimalLocalizations.weekdays` were always in English. Now they are in the language of
  the app.
- With a single share, `MinimalPieChart` showed the keyboard's focus as a short line at the top. Now it goes all round
  the ring.

## 5.8.1

### Fixed

- A corner scale's `fullMaxRadius` is the most a chip's and a count's round ends reach. It did nothing in Minimal. The
  tracks of a switch, a slider and a progress bar, and page dots, stay round.
- The frame a `MinimalSearchField` draws round itself with the focus has the field's own corners, as every other field's.
  It took the theme's.
- No corner of a `MinimalMessageBubble` is rounder than the bubble, and none of a `MinimalPaletteSwatch` rounder than a
  small control's: in a square theme both are square.
- What stands at the end of a `MinimalTextField` with several lines, a send button say, keeps to the last line, and its
  middle is the line's. It stayed at the top while the field grew.
- What stands outside an edge follows its corner: the keyboard's ring round a square button, and the rim of a square
  `MinimalBadge`, are square, and round a cut corner the ring runs along the cut. They were rounded, or cut deeper, by
  their distance.
- In a `MinimalSegmentedButton` whose style gives it one corner all round, full for a pill, the chosen segment has it all
  round, as with a `shape`. Its corners inside the strip kept Minimal's own, so a pill had two different ends.
- The boxes of a `MinimalInputOtp` keep their width where the text fields' style gives a least height alone,
  `Size(0, 32)`. They were 0 wide.
- In a low window the calendar of a `MinimalDatePicker` and a `MinimalDateTimePicker` stays whole, over its field where it
  has to. It shrank and scrolled, and the buttons at its foot were cut off.
- In a theme without motion a field's error line and the side of a `MinimalAppShell` no longer report an error in a debug
  build as they come and go.

## 5.8.0

### Added

- `MinimalElevation.withStrength`: the theme's shadows with one number, 0 for none, 1 as they are, 2 twice as dark.
- A `side` for `WidgetState.selected` in `MinimalTabBar`'s style, where it is another than the strip's, is the colour and
  width of the line under the current tab; `BorderSide.none` leaves the tab without one. The line always had the colour
  of the tab's words.
- Six more presets in the example, as code to copy: Swiss poster, Metro map, Pinboard, Control room, Data centre and
  E-reader. Merge looks more like a code host.

### Fixed

- A `MinimalNavigationRail` and a `MinimalNavigationDrawer` used on their own keep what they hold clear of a phone's
  notch, status bar and home bar; their ground still runs to the screen's edges. Inside a `SafeArea` nothing changes.
- In a round theme the box of a `MinimalCheckbox` keeps a square's corners, 5 at the most. With an extra small corner of
  8 it was a circle and read as a radio. Its own style still says otherwise.
- A `MinimalSplitButton`'s menu shows `MinimalMenuItem.selected`, as `MinimalMenu` does, and a screen reader says that it is
  chosen. It was left out.
- With less motion a page is gone within 100 ms as it closes. With an iPhone's Reduce Motion it stood there until the
  time of its motion was over.
- A side sheet opened from a part of the page with a theme of its own wears that theme, as a dialog does. It wore the
  app's.
- The hour and minute columns of a `MinimalTimePicker`, and of a `MinimalDatePicker` that sets a time, are as high as they
  are drawn, and in a sheet they share its width. On a phone the sheet they open in stood nearly as tall as the screen,
  mostly empty.

## 5.7.0

### Added

- A `backgroundColor` for `WidgetState.selected` in `MinimalComponentThemes.navigationDrawer`, `navigationRail` or
  `navigationBar` sets the current place on a plate, in `MinimalNavigationDrawer`, `MinimalNavigationRail`,
  `MinimalNavigationBar` and `MinimalAppShell`. `foregroundColor` and `shape` go with it. Without one the place says
  itself in colour, as before. In the tab bar a plate that fills its tab runs down to the foot, the safe area included.
- A `side` for `WidgetState.selected` in `MinimalSegmentedButton`'s style, where it is another than the strip's, is the
  chosen segment's line: `BorderSide.none` leaves a filled segment without one.
- `side` in a section header's style, or in `MinimalComponentThemes.sectionHeader` for all: a rule over the heading. The
  header's own room stands between the two.
- A skill for coding agents, `minimal-ui-screens`: which part to use for what, their names and parameters, what makes
  a screen Minimal, and a checklist. `dart run skills@ get --skill minimal-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showMinimalBottomSheet`, `showMinimalActionSheet`, `MinimalBottomSheet.pageRoute` and `MinimalSheetPage` sets the
  width; null keeps them at the foot of every window.

### Deprecated

- `MinimalBottomSheet.centresAt` and `MinimalBottomSheet.centredRoute`: `pageRoute` stands in the middle by itself.

### Fixed

- `package:minimal_ui/minimal_ui.dart` exports ui_core's `RawCarouselController`, `RawFormField`, `RawGlyph`,
  `RawGlyphs`, `RawPlatformScope`, `RawRadioGroupTraversal`, `RawStyle`, `RawTapTargets`, `RawTextField` and
  `RawTypeface`, which the README and the docs tell a page to use. It had to import ui_core for them.
- `MinimalAppShell`'s sidebar, rail and tab bar take the fill, rule, lift, space and size that
  `MinimalComponentThemes.navigationDrawer`, `navigationRail` and `navigationBar` give, as `MinimalNavigationDrawer`,
  `MinimalNavigationRail` and `MinimalNavigationBar` do. They kept Minimal's own.
- The card `MinimalCommand.show` stands in takes the fill, edge, outline and shadow of `MinimalComponentThemes.dialog`. No
  style could set them.

## 5.6.0

### Added

- `namedRanges` on `MinimalDateRangePicker`: ranges to choose by their names, "Last 7 days" or "This month", each a
  `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked. They stand beside the
  calendar, and on a phone in a row over it.
- `MinimalPressable` takes `hovers`: false, nothing is laid under it before a press.
- `MinimalPopover` takes an `align`: a popover whose button stands at the end of a page may end where the button does. It ran
  past the page's edge.

### Fixed

- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- A screen reader hears a control's name once where its `MinimalTooltip` says the same. On the web it heard it twice.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A `MinimalSegmentedButton` keeps its width when another segment is chosen. It grew and shrank with the heavier name,
  and what stood beside it moved.
- A pointer lays nothing under a name in a `MinimalSegmentedButton`, a `MinimalNavigationBar` or a
  `MinimalNavigationRail`, as in a `MinimalTabBar`. A press shows as before.
- A `MinimalTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.

## 5.5.0

### Added

- `MinimalSlideToConfirm` and `MinimalHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may
  take its time and may fail: the part shows both.
- `MinimalMentions` round a text field: people after @, commands after /, each one piece of the text.
- `MinimalThumbnail` and `showMinimalImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `MinimalBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `MinimalComponentThemes` takes a style for each of these four: `confirm`, `mentions`, `imageViewer` and `board`.
- `suggestion` on `MinimalTextField`, `MinimalTextArea` and `MinimalComposer`: how the text could go on, quieter than
  what is typed.
- `MinimalDataTable.detailBuilder`: rows that open to show more under them.
- `MinimalMeter.parts`: a meter of several parts, each in a colour of its own, picked by a pointer, a tap or the arrow
  keys.

### Changed

- `MinimalComposer`: Enter on a computer's keyboard sends and Shift+Enter starts a line, as in a messenger; it started a
  line. `sendOnEnter: false` keeps it so for long texts.

### Fixed

- What is inside a part keeps its state as the part is pointed at, pressed and focused.
- A data table's words go on to the next line in large text; they were cut after a few letters.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A `showMinimalActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen,
  with Cancel out of reach and its title behind the clock.
- The hint of an empty `MinimalMultiSelect` stands whole; it was cut after a few letters.
- A bottom sheet with a long content, over the keyboard, keeps clear of a phone's status bar. Its title went behind the
  clock.

## 5.4.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `MinimalSwap` (a word or an icon changes where
  it stands and its width follows), `MinimalAnimatedRows` (rows come, go and move over), `MinimalArrivingText` (text
  that arrives in pieces, without moving what is already there), `MinimalFollowEnd` (a list that stays at its newest row
  until the reader scrolls away, with a way back) and `MinimalSoundBars` (a recording drawn as bars, to move through or
  as it is made). Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the
  app's language and a slot in `MinimalComponentThemes`.
- `MinimalStatusIcon.work` marks work that goes on by itself in six states: waiting, working, needs you, paused, done
  and failed. It turns from one into the next.
- `MinimalCodeBlock.lines` shows a change: lines with their own numbers and colours, the added and the removed ones on a
  tint behind their sign. `MinimalCodeBlock.textDirection` is for words that are no code.
- `MinimalActivity.mark` puts a mark of your own before an event, such as a `MinimalStatusIcon.work`.

### Changed

- `MinimalCodeBlock` with lines too long for it is a stop for Tab: the arrow keys scroll them, Home and End go to their
  ends.
- `MinimalCounter` turns round where it is when its value changes on the way. It began the roll again.
- `MinimalCounter` with a unit reads in order in Arabic and Hebrew. It stood backwards, letter by letter.

### Fixed

- The faces of a `MinimalAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size.
  The group is as large as its faces at a larger text size; they ran over its edge. The count at its end reads "+2"
  from right to left too; it read "2+".
- `MinimalDateRangePicker` writes its two days in the language's own order, as the date field does: "Sep 7 – Dec 18,
  2026" in American English, "7 Sept – 18 Dec 2026" in British English, "9月7日 – 2026年12月18日" in Chinese. It wrote the
  day first in every language.

## 5.3.2

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a sheet scroll together, and
  the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `MinimalSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It drew nothing.

## 5.3.1

### Fixed

- `MinimalCommand.show` opens in the theme round the button that opens it. It took the app's, so a page or a part
  under a `MinimalTheme` of its own opened a palette in another one.
- `MinimalListTile.meta` stands under the title, whole, where it leaves the title no room for its longest word: a long
  e-mail address on a phone, or a shorter one at a large text size. It ran off the row, and at large text it was cut. A
  row with room for both, and rows with a `metaWidth`, look as they did. Asks for ui_core ^3.12.0.

## 5.3.0

### Added

- `MinimalTreeView.selected`: the node the app keeps selected, such as the page open beside the tree. The tree follows
  it when it changes.

### Fixed

- A screen reader hears the words of `MinimalInputGroup`'s add-ons after its name. They were left out, so a figure in
  hours was read as a bare number.
- `MinimalMeter` puts its figure under its label where the two don't fit side by side. A long figure (German at twice
  the text size) overflowed the line.

## 5.2.3

- `MinimalDatePicker`'s and `MinimalTimePicker`'s row names itself in the row's own ink, as a switch row does; in the
  muted ink a live time read as one turned off.
- `MinimalTextField`, `MinimalTextArea`: the band that brings a box up to a finger's height reckons its air from one
  line's height, so a text area's label and help stand as far from its box as a field's do (6 against 10 at a touch).
- `MinimalFormRow`: a row holding a switch or a checkbox stands at the row height under a finger, as a row of words and
  a time row do: its air above and below stays round its words, and the control's target reaches into it (the row grew
  to 48 beside 44).
- `MinimalMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.2.2

- A `MinimalSelect` in a popover (a filter popover's select) leaves the popover open under its list or its sheet,
  and the choice holds, as does any list `MinimalMenu.popover` opens there (a menu, a calendar). Picking closed the
  popover and the select with it, so the choice was lost. Asks for ui_core ^3.8.0.

## 5.2.1

- Legends and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and
  Greek capitals drop their accents. `MinimalAvatar.initialsOf` takes an optional `locale` for it. A screen reader hears
  the words as written. Asks for ui_core ^3.7.0.
- `MinimalLocalizations.keyName` and `notSet`: a shortcut's modifier keys and a property pill with no value, read aloud
  in the app's words. With none of the app's, another language hears ui_core's names for the keys, and a file row
  writes its size in the language's units, digits and decimal sign.
- On the web a screen reader can open a bar chart's data table ("Show data table", a button after the chart) where its
  bars are pressed (`onBarPressed`).
- On the web a screen reader hears a `MinimalSectionHeader` that folds its section as a button inside a heading, open
  or closed, and can press it. It was a bare heading there.
- A calendar's and a date picker's month that is too long for its line takes a second one. At 200% text on a phone
  "September 2026" was cut to "September 20…".
- `minimalLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- New `MinimalAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `MinimalDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader
  hears its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `MinimalFieldset` and `MinimalCheckboxGroup<T>`: controls that answer one question share one legend, one note
  and one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `MinimalToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right
  to left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text
  field keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- `MinimalCheckbox` and `MinimalPressable` take `mixed`: the box shows a dash and a screen reader hears it mixed.
- A `MinimalDisclosure`'s hover, press and focus ring stand 12 past its title and chevron on each side, as far as above
  and below them; the words and the chevron stay on the column's keylines and the row's rule keeps its length. They
  touched the row's edges.
- A `MinimalIconButton` showing a letter (B for bold) centres it in its square and draws it in the button's ink, so
  a toggle shows on and off. The letter sat at the square's top start in the text's own colour.
- `MinimalStat` is built on ui_core's `RawStat` and takes `valueParts` (units set apart), `footnote` and
  `historySummary`; its `spark` is the stat's history. A screen reader now hears the label as the node's name and
  the figure, the change in ui_core's words and the detail as its value (before, one merged label).
  `MinimalLocalizations.trend` is deprecated: the change is said through ui_core's `RawWidgetsLocalizations`.
- `MinimalStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `MinimalMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `MinimalGauge`: a reading on a hairline arc, the reading a thin arc of ink over it, the figure in the middle;
  colour only in the zones called worse. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do,
  and `valueFormat` writes the reading and the scale's ends with their unit (else a whole percentage of the scale). A
  screen reader hears one node: `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `MinimalHeatmap.grid`: a grid of values as squares in four steps from the muted grey to the foreground (below
  zero, the same steps as outlines); the picked cell ringed, its value in a card. `MinimalHeatmap` itself (the
  contribution grid) keeps its API and is read the same way: a picked day says its weekday, week and level ("Mon, Week
  3: Kept") in `MinimalLocalizationsEn`'s `heatmapWeek`, `heatmapWeeks` and `heatmapLevel`, which an app's translation
  overrides. A mouse shows the cell under it, a tap holds one, a finger scrubs along a row; it is one Tab stop, the
  arrows move a cell at a time, Home and End go to a row's ends (with Control or Command, the grid's) and Escape lets
  go. A screen reader hears `semanticLabel` and a sentence about the data, or the picked cell, and Show data table
  when `onShowTable` is given; `highlight` marks the app's own cell. Built on ui_core's `RawHeatmap`.
- New `MinimalScatterChart`: points against two scales as 4 px dots on hairline rules, a second series a square, a
  triangle, a diamond rather than a colour; the picked one larger with hairline guides. Each series has its own mark
  as well as its own ink. A mouse shows the nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left
  and Right step through a series' points and Up and Down move between series. A screen reader hears `semanticLabel`
  and a sentence about the data, or the picked point, and Show data table when `onShowTable` is given. Built on
  ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `MinimalRulerPicker`: a value picked on a ruler, hairline ticks, the value over the scale and a 2 px line in the
  foreground over the middle. A drag moves the scale and a fling coasts onto a step. It is one Tab stop: the arrows step
  it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go to the ends, and a screen
  reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `MinimalDialPicker`: a value picked round the gauge's hairline arc, as `MinimalGauge` reads one, the arc heavier
  up to the value and a slider's thumb at the value. A press or a drag points it at the pointer; the arrows, Page Up,
  Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's `RawDialPicker`.
- New `MinimalDateTimePicker`: a day and a time typed in one box, as a text field stands beside it; its calendar
  button opens the month and the time in a popover (in a sheet on a phone's width). Each figure is a stop the arrows
  step and digits type; OK sets the day and the time at once, Cancel or Escape leaves the value as it was. Built on
  ui_core's `RawDateTimeField` and `RawDateTimePicker`. Where the day and the time do not fit on one line (large text,
  a narrow phone), the time goes under the day, and a day wider than the field breaks after a separator.
- New `MinimalTour` and `MinimalTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is the kit's panel, Next the primary button. Next
  takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when the tour ends; a
  screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and nothing under it.
  With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is exported with the
  parts.
- `MinimalMenu` with `MinimalMenuTrigger.longPress` (a context menu) takes `mergeSemantics`: what it holds and its
  Show menu are heard as one node, for a child that is one thing (a message, a file's tile); a `MinimalMessageBubble`
  in one reads as one sentence with Show menu as its action. `regionLabel` names the region a child of several parts
  stands in.
- `MinimalScatterChart` and `MinimalHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- A long series name takes a second line in a line or area chart's key, and `MinimalBarChart`'s names thin out evenly
  where they don't all fit, the highlighted bar's always shown; both ran over their neighbours or past the chart.
- Counts on `MinimalTabBar`, `MinimalFilter`, `MinimalChip` and `MinimalBadge` are written and read in the reader's
  digits (١٢ in Arabic).
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- A pie's key wraps a long name and grows its shares with the reader's text, where it cut both.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a rating's hover after a press.
- `MinimalRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `MinimalGauge` and a `MinimalDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis, and the two ends of the scale are written at one size.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `MinimalTabBar` longer than its room draws no scrollbar over its labels.
- A `MinimalTabBar` that scrolls shows the chosen tab as it opens and in a window made narrower, and right to left
  too, where it stopped short of the tab; the tab stands clear of the strip's faded ends, and only the strip scrolls,
  not the page round it.
- On a desktop, a `MinimalMenuBar`, `MinimalToolbar` or `MinimalFilterBar` longer than its room scrolls with no
  scrollbar over its controls.
- Every control grows by the same line of text at the reader's text size, `MinimalButtonGroup` and
  `MinimalSplitButton` included, so a row of them stays one height and no letter is cut: at 200% the group and the
  split button cut theirs, and Arabic lost its dots. The head of a dialog and a sheet grows with its title, which was
  cut too.
- Each step of a `MinimalTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `MinimalRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- Every part that takes a value can now show an error. This covers a select, a checkbox, a radio, a radio group, the
  date, time and date-range pickers, a number field and a file upload, and matches how shadcn/ui marks a control
  `aria-invalid`. Set `invalid` and the part draws its border in the destructive colour (a select's rule, the
  square or circle of a checkbox or radio) and its focus ring too, and a screen reader hears it as invalid. Set
  `errorText` and the part also prints the message under itself, as a form field does. A checkbox and a bare radio
  take only `invalid`.
- These parts now show the error of the form field around them, as the text fields already did. That form field can be
  a `MinimalFormField` or any field built on ui_core's `RawInputDecorator`.
- The date pickers keep the destructive colour when they get keyboard focus. Before, the ring's colour replaced it.
- In a code that is wrong, the box for the next figure keeps the destructive colour, as a focused text field does.
  Before, it turned to the ring's colour.
- `MinimalPressable` and `MinimalPressFeedback` take `invalid`, for a part of your own built on them.

## 5.0.1

- Controls answer the pointer as shadcn/ui's do. A bare or a bordered button, a chip, a toggle, a navigation item, a
  row, a day and the parts like them take the accent tint under the pointer, and a filled button stands at 90%. An
  idle tab's words take the text colour, and a link's underline firms. A checkbox, a radio, a switch and a text field
  stay as they are, as shadcn/ui's do, and an open menu's row keeps the muted fill it had. A part's `overlay` style
  still replaces the tint.
- A slider's thumb wears shadcn/ui's ring under the pointer, and the page dots take the tint and show a press.
- Buttons and the controls like them keep the arrow cursor, as shadcn/ui's do; a link shows the hand. A slider's
  track and the page dots keep the click cursor, and a thumb its grab.
- A day in the date picker no longer says it can be focused. The days are reached with the arrow keys from the
  grid's one stop; on the web the browser made each a Tab stop of its own, where nothing showed.
- On the web the slider is one Tab stop and shows its ring there. Its node now says the focus and takes it; before, the
  browser stopped twice, once with nothing shown.

## 5.0.0

Minimal stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words or widgets
under its parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on minimal_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `minimal_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** minimal_ui depends on ui_core and lucide_icons_flutter alone. An app that uses
  Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`MinimalApp` and `MinimalTheme` no longer install Material's and Cupertino's words.** Minimal's parts need
  none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  MinimalApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const InboxPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **No Material under Minimal's surfaces.** `MinimalScaffold` is no longer a Material `Scaffold`, and Minimal's
  sheets, dialogs, menus and toasts are no longer `Material`s: a Material widget that needs a `Material` above it
  (`TextField`, `InkWell`, `ListTile`) on a Minimal page brings its own,
  `Material(type: MaterialType.transparency, child: ...)`. `Scaffold.of`, a `ScaffoldMessenger`'s snack bars and a
  `Scaffold`'s drawers don't reach a `MinimalScaffold`: use `showMinimalSnackBar` and `MinimalAppShell`. A
  `MinimalScaffold` keeps what the Material one gave it: the page's background, the room above the keyboard and, on
  iOS and macOS, a tap on the status bar scrolling the page to its top.
- **`MinimalPageRoute` is a `PageRoute`,** no longer Material's `MaterialRouteTransitionMixin`. It moves as before.
  A `MinimalScaffold` in Material's `showModalBottomSheet` lays out as a page; show it with `showMinimalSheet`.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `MinimalColors` and `MinimalThemeData`: `primaryInk`, `successInk`, `warningInk`, `destructiveInk` and `rim`
    (`primaryText`, `successText`, `warningText`, `destructiveText` and `borderWidth`);
    `MinimalTextTheme.reinked` (`recolored`).
  - `MinimalGround` and `MinimalGroundScope` (`MinimalBackground`, `MinimalBackgroundScope`), `ground:` on
    `MinimalPage` and `MinimalNavItem.iconOnly` (`background:`), `MinimalCard.groundOf` (`backgroundOf`).
  - In `minimal_parts.dart`: `MinimalTableGround`, `MinimalTableGroundRow`, `MinimalFace`, `MinimalTabFace`,
    `MinimalRailFace`, `MinimalSidebarFace`, `MinimalRingRoom` and `MinimalGroundFill`; `minimalGround`,
    `minimalTapFloor`, `minimalBandFloor`, `minimalFieldWordsStart`, `minimalWords`, `minimalLineAir`,
    `minimalPressInk`, `minimalDirectionWords` and `minimalMissingWords`; the `face`, `ink`, `ground` and `wash`
    parameters (`backgroundColor`, `foregroundColor`, `gapColor` and `overlayColor`).
  A removed class named after `const` or `new` is one `dart fix` can't rename on 5.0: run it on 4.1.1.

### Also in 5.0.0

- Minimal's push, a field's selection handles and lens, and the status bar's tap follow the platform an app puts in
  force with ui_core's `RawPlatformScope`, as ui_core's own parts do; with none, the device's. The status bar's tap
  is ui_core's `RawStatusBarScrollToTop`.
- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves)
  come in ui_core's 30 languages, where 4.x gave them in English.
- **Deprecated:** `minimalWidgetsLocalizationsDelegate`, now ui_core's `RawWidgetsLocalizations.widgetsDelegate`
  (`MinimalApp` gives it). `dart fix --apply` moves it; it goes in 6.0.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, tidier runtime. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `MinimalColors` and `MinimalThemeData`: `primaryInk`, `successInk`, `warningInk` and `destructiveInk`
    are `primaryText`, `successText`, `warningText` and `destructiveText`; `rim` is `borderWidth`.
    `MinimalTextTheme.reinked` is `recolored`.
  - `MinimalGround` is `MinimalBackground`, `MinimalGroundScope` is `MinimalBackgroundScope`, and `ground:`
    is `background:` on `MinimalPage` and `MinimalNavItem.iconOnly`. `MinimalCard.groundOf` is `backgroundOf`.
  - In `minimal_parts.dart`: `MinimalTableGround` and `MinimalTableGroundRow` are `MinimalTableBackground` and
    `MinimalTableBackgroundRow`, `MinimalFace` is `MinimalAnimatedBox`, `MinimalTabFace`, `MinimalRailFace` and
    `MinimalSidebarFace` are `MinimalTabCell`, `MinimalRailCell` and `MinimalSidebarRow`, `MinimalRingRoom` is
    `MinimalFocusRingClipper`, `MinimalGroundFill` is `MinimalBackgroundFill`; the helpers `minimalGround`,
    `minimalTapFloor`, `minimalBandFloor`, `minimalFieldWordsStart`, `minimalWords`, `minimalLineAir`,
    `minimalPressInk` and `minimalDirectionWords` are `minimalBackgroundColor`, `minimalTapTargetHeight`,
    `minimalBandTapTargetHeight`, `minimalFieldTextStart`, `minimalText`, `minimalLinePadding`,
    `minimalPressColor` and `minimalWidgetsLocalizationsDelegate`; `face`, `ink`, `ground` and `wash`
    parameters are `backgroundColor`, `foregroundColor`, `gapColor` and `overlayColor`.
- **Text fields on ui_core's `RawTextField`**, with Minimal's own selection menu (`MinimalTextSelectionMenu`), handles
  (`MinimalTextSelectionControls`) and lens (`MinimalTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`MinimalTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Minimal's colours and
  a `PageTransitionsTheme(builders: minimalPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `minimalMissingWords`. `MinimalApp` and `MinimalTheme` still install Material's
  and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds flutter_localizations'
  delegates itself.
- `MinimalThemeData.from` keeps the last 16 themes it built instead of every one ever asked for, so a colour picker
  driving it no longer grows memory.
- The reorder grip, the date picker's keyboard day, the rating and the charts show their focus ring as every other
  part does (ui_core's `RawFocusShown`): after a key, not after a click.
- `MinimalPageRoute` plays Minimal's own push without reading Material's page transitions theme.
- The API docs use plain Flutter words: background, text colour, surface, overlay, minimum tap target, border.

## 4.0.0

Minimal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await minimalLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** minimal_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing minimal_ui draws or does changes. Take `minimal_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no minimal_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`minimal_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:minimal_ui/minimal_parts.dart`. `MinimalChromeMetrics`, `MinimalHitTarget`, `MinimalRouteChrome`, `MinimalShellInsets`, `MinimalGround` and `MinimalGroundScope` keep their names and come from `package:minimal_ui/minimal_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `minimal_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`MinimalPresentation` and `MinimalPreview` are gone.** The preview has no replacement.

- **Pictures from an `ImageProvider`.** `MinimalMedia.photo(image)` and `MinimalAvatar(photo:)` show a photograph, Minimal's placeholder (or the initials) standing while it loads and if it fails. The media slots belonged to the preview host and leave the package: `MinimalMedia.media`, `MinimalAvatar(media:)`, `MinimalMediaImage`, `MinimalMediaSource` and `MinimalMediaReference` are gone; give a part an `AssetImage` or a `NetworkImage` instead.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- A style on every part; the theme's knobs; words and glyphs are widgets; a field's box is its `style`; lists build
  widgets; the typeface is two `RawTypeface`s; sizes a style can set; an app's colours are drawn as given; presets to
  copy; no limits on the corners; `MinimalApp`, on WidgetsApp, as CupertinoApp is; one palette, and yours.

## 0.10.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets;
  `minimal_host.dart` and `minimal_parts.dart` follow semantic versioning; a control in a labelled `MinimalFormField`
  is heard once.

## 0.9.1

- Glyphs on the first frame; the host.

## 0.9.0

- Requires ui_core 0.8.7; corners on the theme; a part's own corners; deprecated `MinimalThemeData(shapes:)` and
  `copyWith(shapes:)`.

## 0.8.0

- Requires ui_core 0.8.3; text size; tabs with panels; any control in a form; `MinimalRadioOption.secondary` shows a
  widget after the label, as `RadioListTile.secondary` does (a palette's swatches); the example is Shelf, one app to
  copy (`example/lib/main.dart`); messages under fields; the bar's keylines; tags and select rows.

## 0.7.0

- Requires ui_core 0.7.1; deprecated `MinimalLayout.minHitTarget`, `MinimalLayout.pointerHitTarget` and
  `MinimalChromeMetrics.sheetBar`; small reading marks meet contrast; page info and spoken positions use ui_core's
  `positionLabel` (Arabic: "٦ من ١٢"); `MinimalTypeface.fallback` names fallback font families for every text style.

## 0.6.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a calendar writes its days in the app's digits (`RawCalendarDayDetails.label`).

## 0.5.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `MinimalComposerStyle` is
  `MinimalComposerVariant`, and `MinimalTextTheme.of` is `MinimalTextTheme.from`; `MinimalThemeData.lerp` is static,
  `MinimalThemeData.lerp(a, b, t)`, as `ThemeData.lerp` is.

## 0.4.1

- Stands on ui_core 0.4.1; a `MinimalIconButton` without `onPressed` dims as `MinimalButton` does; `MinimalBarChart`
  takes `format` for the value a screen reader hears; a `MinimalSparkline` of zeros lies along its foot;
  `MinimalDensity.copyWith` replaces either step, as `VisualDensity.copyWith` does.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; `MinimalSelectionGroup` is a radio group too; radios
  that draw their own rows group in Flutter's `RadioGroup`.

## 0.3.5

- `MinimalRadioGroup` takes its keys from ui_core's `DesignRadioGroup`, over Flutter's `RadioGroup`, and answers
  them as before; stands on ui_core 0.3.4.

## 0.3.4

- A time's figures and a calendar's days are in the reader's digits.

## 0.3.3

- `MinimalLocalizations.delegate` loads Minimal's words for every locale; `MinimalRadioGroup` works from the
  keyboard as Flutter's `RadioGroup` does.

## 0.3.2

- At large text sizes a date picker's value grows with the text.

## 0.3.1

- A focused field shows focus by its own edge; menu highlights fill the entire touch row and follow custom menu
  corners; snack-bar actions and banner close buttons sit evenly inside the message outline; keyboard focus outlines
  the reorder grip; escape dismisses an empty command palette on the first press.

## 0.3.0

- Built on ui_core 0.3.0; `MinimalMenuItem.shortcut` and `MinimalMenuEntry.shortcut` are a
  `MenuSerializableShortcut`, no longer a `String`; `MinimalSheet.pageRoute` and the action sheet build ui_core's
  `DesignBottomSheetRoute`, no longer Flutter's `ModalBottomSheetRoute`; a dialog opens with focus on its safe answer.

## 0.2.1

- Built on ui_core 0.2.1; reduce Motion now includes iOS's; a heatmap's label said "1 of 1 days kept", and in
  English whatever the app's language; an avatar group's "Ana, Ben and 3 more" was English in every language; from
  ui_core 0.2.1; the tests come in three tiers.

## 0.2.0

- Built on ui_core 0.2.0; fields, sheets and menus no longer crash in apps set to a language other than English;
  page routes move Minimal's way under `MinimalTheme` alone, on every platform; an open list shows its choice at a
  glance, as Minimal shows every choice; a combobox's and a multi-select's list keys are ui_core's.

## 0.1.0

- First release of Minimal as a package; the theme; the knobs; the parts; behaviour from ui_core; every size of
  screen; states at idle size; text entry built one way; sign-in buttons; the host library; Geist and Geist Mono
  bundled (SIL OFL 1.1), loaded by `minimalLoadFonts()`.
