## 3.29.0

### Added

- `RawCalendarDayDetails.isChosen` and `inBand` say how to draw a day of a range, or of a whole week. `isRowStart` and
  `isRowEnd` say where its row begins and ends, for a band with round ends.
- `RawCalendarController.isSelected` tells whether a date is in what is selected, such as in the week or the month.
- `RawTimeRangeDraft` keeps a range of times while the user is choosing it: with the same time twice the app gets null, and
  both times stay to be seen.
- `RawTimeRangeField.timeBuilder` builds what is round each of the two times, such as a line below the one that people
  type in.
- `RawCalendarDatePicker.periodColumns` is how many months or years stand in a row, such as four.
- `RawPeriodWords.dateLabel` is the text of a field for a day or for a whole week, month, quarter or year, and `rangeLabel`
  that of a range of them, such as "October – November 2026". It was in Minimal before.

## 3.28.0

### Added

- **`RawWizard` is a form in steps.** Each step has its own fields, which Next checks; the last button checks all steps again and
  opens the first that is wrong. A step can be skipped, depend on an answer or ask a server. The back button of a phone or a
  browser goes a step back, and `confirmLeave` asks before something typed is lost. `RawWizard.of(context)` goes to a step from
  inside another. When your app's answer throws, `errorMessage` says what to tell people near the buttons. In a sheet that is a
  dialog, the head stays where it is from step to step.
- `rawCloseRoute` closes the dialog or the sheet around a button, as `RawBottomSheetDetails.close` does, where the details aren't at hand.
  A `Navigator.maybePop` in its place is a step back in a wizard.
- `onChanged` of a `RawForm` is called when the value of a field changes, as Flutter's `Form` has it. `RawFormState.validate()` checks the
  fields and leaves the focus where it is, and `focusFirstError()` goes to the first field that is wrong, such as after a server's answer.
- Two texts in all languages: `skippedLabel` and `actionFailedMessage`.
- **`RawMoney` is an amount of money in whole cents**, or in the smallest coin of any other currency, so that adding amounts up loses none.
  `RawWidgetsLocalizations.formatMoney` writes it as people do in the app's language, such as "€85.00" or "85,00 €".
- **`RawMoneyField` is a field for it.** It parts the thousands while one types, with the caret behind the digit it was behind, fills in the cents
  as the focus leaves, and reads a pasted "€1.234,50" or "1 234,50". A full stop or a comma works as the decimal sign on any keyboard, so that
  "1.5" typed in a German app is one and a half and not fifteen. With more than one currency your design system puts a list beside it, and
  `min` and `max` bring their own error texts in all 30 languages.
- **`RawPhoneField` is a field for a phone number**, in `package:ui_core/phone.dart`. It writes the number as its country does while one types,
  for 245 countries, and a number that begins with +49 changes the country. The value is a `RawPhoneNumber`, always with its calling code, which
  also reads a number from a text, writes it out for people and says whether it is too short or too long.
- `package:ui_core/names.dart` has the names of countries and currencies in 30 languages, for the lists beside these fields. Without its two
  delegates they are English. `RawCountryNames` and `RawCurrencyNames` give them to you.
- **`RawFormattedField` writes what is typed in a format**, such as a card number in fours: `RawMaskFormat('#### #### #### ####')`. The caret stays
  behind the character it was behind, and a pasted number may have other marks. For a format that a mask can't describe, extend `RawFieldFormat`;
  its `formatter` writes the text of any other text field.
- **`RawFilter`: conditions such as "Due date: before Friday", as a value of your app.** A `RawFilterCondition`, or a `RawFilterGroup` of several with
  all or any, equal by its content. Name your fields once (`RawFilterField`), and `filter.matcher(fields)` tests a row. A `RawFilterDate` such as
  Friday, the last 7 days or this week stays what it says. `toJson` and `RawFilterGroup.fromJson` write and read it, also for an address, and
  `onLeftOut` tells your app of a condition that its fields no longer have.
- **`RawFilterEditor` lets people put such conditions together**, as a bar with a chip for each, or as a panel with groups
  (`RawFilterEditor.panel`). A chip opens in a popover, or in a sheet on a phone. The keyboard and a screen reader reach all of it, and your app
  only gets conditions that are whole. `RawFilterWords` says a condition in 30 languages, each in its own order, and names a saved filter.
- **`RawTree.onMove`: people put the nodes of a tree in another order and into one another**, by mouse, by a finger that holds a row, and with
  Alt+Enter (Option+Return on a Mac) and the arrow keys. `canMove` refuses a place, `lineBuilder` draws the line between two rows,
  `RawTreeItem.isTarget` marks the folder that a node goes into, and `feedbackBuilder` draws what goes along under the pointer.
- **`RawDragPlaces` has many places in one widget, such as the times of a schedule.** A place is a value of your app: you say which one is at a point,
  which one comes next and where it is. The arrow keys and a screen reader go from one to the next and say each one, the schedule scrolls near its
  edges, and `onTurnPage` turns to the next week while something rests there. `onWillAccept` refuses what doesn't belong there.
- **`RawDragHandle` is a grip that a finger drags without holding first.** With an `edge` it makes the thing longer or shorter, such as an event by
  its end. With the keyboard Shift with an arrow key does that, and a screen reader has "Move the start" and "Move the end" (`RawDraggable.edges`).
  `startDrag` with an `edge` draws a new event.
- `boardPickUpLabel`, `dragStartLabel` and `dragEndLabel` of `RawWidgetsLocalizations` are the words for it, in all languages.
- `submenuDelay` of a `RawMenuBar`, a `RawContextMenu` and a `RawSubmenuRow` is how long the pointer rests on an item before its submenu
  opens, and on another one before it closes, such as 400 milliseconds on Windows.
- `RawSubmenuRow` is a row that opens a menu beside it, for a menu of your own with `RawMenuRow`s. A `RawMenuBar` and a
  `RawContextMenu` had such rows already.
- `isRadio` of a `RawMenuEntry` and a `RawMenuRow` is for a choice of one in a menu, such as the way a list is sorted. A screen reader
  says so, and the design can draw a dot in place of the check mark.
- `RawMenuBar.showsAccessKeysOf(context)` says when to show the letters that open the menus: while Alt is held, and as long
  as the keyboard is in the bar after it. Ask it in your `itemBuilder` and underline the letter.
- `RawTooltipContent` keeps what a tooltip shows as it was while the tooltip goes away. Put it round what the
  `tooltipBuilder` of a `RawTooltip` builds.
- `transitionBuilder` of a `RawBottomSheetRoute` and a `RawBottomSheetPage` draws how a sheet comes and goes where it
  stands in the middle of a wide window (`dialogFrom`), in place of the fade from a little below.
- `listPadding` of a `RawCommandPalette` is the space around its results, which scrolls with them, and `onReset` of a `RawFormField` is
  that of Flutter's `FormField`.
- **`RawSystemSettings` tells what the user has set on the device and Flutter doesn't pass on.** `reduceTransparency` is the wish for solid
  surfaces, on iOS, macOS, Windows and in a browser, and `highContrast` the one for stronger contrast on a Mac and in a browser. `of` rebuilds
  a widget when one changes.
- **A calendar selects whole weeks, months, quarters or years too**: `RawCalendarController(unit: RawCalendarUnit.month)`, one, several or a range of
  them. A month is the `DateTime` of its first day, and a range runs to the last day of its last month. A year stands on one page, as many months
  in a row as their names have room for, and the keyboard, a screen reader and `selectable` work as they do for days.
- **The name of the month leads to the other months and years**, so that a date of birth is a few presses away. `RawCalendarHeaderDetails.zoomOut`
  is the press for it, and `previousLabel` and `nextLabel` name the two arrows there. A `headerBuilder` of your own works as before without them.
- `showWeekNumbers` of a `RawCalendarDatePicker` puts the number of each week beside it. `rawWeekOf` counts them, as in ISO 8601 where weeks begin
  on Monday. `weekBuilder` draws round a week that is selected as a whole.
- **`RawTimeRange` is a range of times, such as 9:00 to 17:30**, and `RawTimeRangeField` a field in which people type or paste one. An end before the
  start is on the next day, as for a night shift, and a start that passes the end takes it along.
- `showDay: false` makes a `RawDateField` a field for a month, such as the 11/2029 of a bank card.
- `RawPeriodWords` names a quarter, a week and a length of time in 30 languages, such as "Q4 2026", "Week 53 of 2026" and "8 hr 30 min".
- **Things are dragged from any place of a page to another**, such as a card from a list into a folder of a tree. Put a `RawDragArea` round both, a
  `RawDraggable` round each card and a `RawDragTarget` round each folder. A mouse takes a card as it moves, a finger after it has held it, and with the
  keyboard Space takes it, the arrow keys go to the targets, Enter puts it there and Escape puts it back. A screen reader has "Pick up" as an
  action and says each place. What is `selected` goes along, a closed folder opens as a card rests on it, and the page scrolls near its edges.
  What goes along stands beside a mouse and above a finger, so that the name of the folder there can be read. `RawDragArea.of(context).startDrag`
  begins a drag of your own, such as of files from another app.
- In a `RawDragArea` the cards of a `RawBoard` go into the other targets of the page too, such as a bin or a folder, and the `selected` cards go
  together. `onMove` is called once for each. A board alone works as before, and `feedbackBuilder` draws what goes along under the pointer.
- The items of a `RawReorderableList` go to the other targets of a `RawDragArea` too, and the `selected` ones together. With the keyboard Alt+Enter
  takes an item, or Space on its handle, and a screen reader has "Pick up". A list alone is used as before. What drags an item is `reorder.handle`:
  Flutter's own `ReorderableDragStartListener` in an item does nothing any more. `feedbackBuilder` draws what goes along under the pointer.
- `undoButtonLabel` and `redoButtonLabel` in all languages, for the menu of a text field on a desktop.
- Eight texts in all languages: `allDayLabel`, `freeTimeLabel`, `weekLabel`, `agendaLabel`, `scheduleViewLabel`, `eventCountLabel`,
  `moreCountLabel` and `dayCountLabel`; and `formatMonthRange`, which writes the months of a week ("Dec 2026 – Jan 2027").
- `alwaysShowsOverflow` of a `RawToolbarOverflow` keeps its button there when every child fits, for a menu that always
  has some commands in it.
- **`RawSchedule.onMove`: people move events to another time, day or person, and make them longer by an edge**, in steps of 15 minutes (`step`). A
  mouse drags them, a finger holds one first and has handles at its edges then, and the keyboard takes one with Space and moves it with the arrow
  keys. At the side it turns to the next days. `canMove` refuses a time. `onCreate` draws a new event over free time in the same way.
- A header of several months can have both arrows (`turnBack` and `turnForward` of `RawCalendarHeaderDetails`), and knows its place (`index`). It and each day say
  what they stand for (`unit`): a day, a month or a year.
- **`RawDataGrid` is a table of thousands of rows** that scrolls down under its headings and sideways. It builds only
  the cells on the screen, so 10,000 rows scroll as easily as 100. Columns can stay at either side
  (`RawDataGridColumn.pinned`), and people make them wider, move them and hide them as in `RawTableColumns`, with the
  same `RawTableLayout`. `RawDataGridColumn.number`, `.money` and `.date` write their values in the app's language.
  The keyboard goes from cell to cell, and Shift, a mouse or a finger selects several (`RawDataGridController.range`),
  which Ctrl+C copies for a spreadsheet. A screen reader hears where people go. A right click on a heading, or a finger
  that holds it, asks for your menu of columns.
- **People change what is in a `RawDataGrid`** where a column has `withValue`. They type over a cell, open it with Enter, a double
  click or a second tap, go on with Enter and Tab, and paste from Excel, Numbers or Google Sheets. Numbers, money and dates are
  read in the app's language, so your app gets a `num`, a `RawMoney` or a `DateTime`; a `FormatException` from `withValue`
  keeps the cell open with its message. `onRowsChanged` gets all rows that changed at once, each as it was and as it is now,
  which is also all that an undo needs. A changed row keeps its place in a sorted grid until people go to another one.
- Words in all languages for it: `numberUnreadableLabel`, `dateUnreadableLabel`, `editButtonLabel` and `valuesLeftOutLabel`.
- `RawNamedDateRange.lastMonth()` and the others have their name in the app's language when you give none, such as "Letzter Monat" in German.
  A filter says it in a sentence, "Fällig: letzten Monat".
- **`RawSchedule` shows an app's events by days and hours**, as in a calendar app: a day or several, a week, a month, a list, or people and rooms
  beside each other (`RawScheduleView`). The events are of any type and in any number; only those in sight are built. Those at the same time stand
  beside each other, each as wide as it can be, and what has no room is together as "12 more". Whole days and events of 24 hours or more stand above
  the hours. A swipe turns to the next days, two fingers or Control and the wheel change the height of the hours, and a line goes with the time. The
  arrow keys go from event to event and through the free time between them, which a screen reader reads too. It knows days of 23 and 25 hours, and
  shows the hours of other time zones beside (`RawScheduleZone`). On a phone a month stands over the list of its chosen day, and folds to one week
  as people scroll that list. Put `RawScheduleText` round what you write in an event, and its name stays in sight while the hours scroll on.
- `repeatSteps` of a `RawNumberField` lets a button that is held take several steps at once, such as five after two seconds.
- **`RawTabStrip` is a row of tabs that open, close and move**, such as the documents of an app. The tabs share the width, and the row
  scrolls where they don't fit. After a close with the mouse they keep their width until it leaves the row, so that the next close
  button is under it. The mouse, a finger and the keyboard move a tab, also out of the row to another one or to any target in the same
  `RawDragArea`, and `onWillAccept` refuses what doesn't belong in a row. Ctrl+Tab, Ctrl+W and Ctrl+T work from anywhere on the page.
  `trailing` is the place for a button after the tabs.
- Four texts in all languages for the places of a panel, such as `dockLeftOfLabel` ("Left of Files").
- **Groups, totals and trees in a `RawDataGrid`.** `groupBy` of its controller puts the rows that share a value under a line with its name, which
  Enter closes. `hasTotal` of a column adds it up in each of these lines and in one that stays at the foot, amounts in several currencies
  apart. `RawDataGridController.tree` shows things that hold others, such as projects and their parts, with the same keys, copying and editing.
  `summaryBuilder` draws the lines of groups and totals. `expandedLabel` and `collapsedLabel` are the words for a screen reader, in all languages.
- **`RawDockView` shows panels side by side, in groups with tabs, as an editor does.** People drag a tab to another group, to a side of a panel,
  which splits it, or to an edge of the window, with a mouse or with a finger that holds it. With the keyboard Alt+Enter (Option+Return on a Mac)
  takes it and the arrow keys go from place to place, and a screen reader has actions for it. They also make the groups wider, close a side to its
  tabs, with all groups in it, and close panels. `RawDockLayout` says where each panel is: `put` opens or moves one, as a tab, beside a group or at
  the edge, and `toJson` saves it all. A panel keeps what it has wherever it goes: words half typed, how far it is scrolled, a video or a web
  page in it. Behind another tab it isn't built again or laid out, and `TickerMode` tells it. `trailingBuilder` puts a button after the last tab,
  and `canMove` tells a tab when to show a grip. In a narrow window all panels are tabs of one group, and with room again they are where they
  were. F6 goes from group to group.
- **`RawImageCropper` lets people choose the part of an image that your app uses**, such as a round portrait for an account, a 16:9 cover or a receipt
  without the table. They move the image, zoom with two fingers, the wheel or a double tap, turn it by 90 and by single degrees and mirror it, and
  the frame is always full. `shapes` has one shape or several to choose from; a ratio has handles at the corners, a free shape also at the sides.
  The arrow keys, + and -, [ and ] do the same, and a screen reader moves each edge. Your design system draws the frame and the buttons.
- **`RawImageCrop` is that part as a value**: a rectangle in the image's own pixels and how it is turned, equal by its content, to and from JSON, for
  a server that cuts. `toImage` cuts here, such as for an upload, and **`RawCroppedImage` shows the part in any `Image` or avatar**. A photo is cut
  as people see it, however the camera was held, and one of 48 megapixels takes about 30 MB on a phone while people crop it, not 195.
- Words in all languages for it, such as `cropImageLabel`, `turnLeftTooltip`, `mirrorTooltip`, `straightenLabel` and `resetButtonLabel`.
the edge, and `toJson` saves it all. A panel keeps what it has wherever it goes: words half typed, how far it is scrolled, a video or a web page in it. Behind another
  tab it isn't built again or laid out, and `TickerMode` tells it. In a narrow window all panels are tabs of one group, and with room again they are
  where they were. F6 goes from group to group.
- `RawSliverList.builder` is a list by its number of rows, as `SliverList.builder` is. A `RawSliverList` can be reversed now, and run sideways.
- **`RawListController` scrolls a `RawSliverList` to a row by its index**, at once or in some time, and builds none of the rows in between:
  `rows.show(560)`. `initialIndex` opens the list there in its first frame, such as a chat at the first unread message. `alignment` puts the row
  at the top, in the middle or at the bottom, below the bars of the page; a row that is already in sight isn't moved without one.
  `firstVisible` and `lastVisible` are the rows in sight, for a button such as "3 new messages". In a `NestedScrollView` the head folds
  on the way.
- **`RawPlayerControls`, for a player of video or sound.** Give it a `RawPlayback` of your player (`video_player`, `media_kit`, `just_audio` or
  your own) and do in the callbacks what people ask for; what has no callback has no button and no key. Over a picture the controls go away
  after three seconds and come back with a move of the mouse, a tap, a key or a screen reader; they stay while a menu is open or the
  keyboard is on one of them. Two taps at a side go back or on, and the space bar, the arrows and J, K, L, M, C and F do what they do in a
  browser. The picture fills the window without being built again. Only the line is built as the position moves.
- `RawPlayerLine` is the line to move along, with what is loaded, the chapters and the time over the pointer. The player goes there once, when
  people let go. A screen reader doesn't say every second.
- `formatPlaybackTime`, `timeLeftLabel` and `secondCountLabel` write a time as a player does, in all languages.
- **People zoom in a `RawChart`** when you give it a `range`: with two fingers, with Control or Command and the wheel, or by marking a part with the
  mouse. Then one finger or a sideways wheel moves it, and at its end goes on to the page or the pager around it. + and - zoom, 0 or a
  double click shows all, and Shift with an arrow moves it. The heights follow what is in view: they grow at once and shrink when the hand lets go.
- **Several charts show the same part** when they have the same `RawChartRangeController`. Its value is a `RawChartRange`, such as
  `RawChartRange.last(30)` for the last 30 days, which stays there as new days come, and `null` is everything. So "7 days, 30 days, All" is a row
  of buttons of yours.
- **`RawChartOverview` is a small chart of everything below**, with a window on the part in view. People drag the window or one of its two ends, or
  press where it should go, and the keyboard and a screen reader move all three.
- `RawChartDetails.linesOf(series)` gives the lines to draw: what is in view, in pieces where values are missing, and only the lowest and the
  highest for every two pixels. In Chrome with the processor slowed down six times, two charts of 10,000 points each move at 55 to 60 frames a
  second with it, and at 5 when every point is drawn. `inView` is the same for bars, and `marked` the part under a mouse that marks.
- **A tree can have check boxes and load its folders as they open.** With `RawTreeController.selectsDescendants` a node is selected with everything
  under it, and `RawTreeItem.partlySelected` while only some of it is. `loadChildren` gets the children of a node that is opened for the first time;
  `RawTreeItem.loading` is true meanwhile. `selected` and `expanded` of the controller can be set from code, and `RawTree.onPressed` says what a
  press on a row does.
- `RawToastController.isReplaced` says whether another toast with the same id has taken its place.
- **`RawErrorAnnouncer` and `RawErrorBelow` are for a field that draws its error itself.** A screen reader is told the
  error as it comes and as it changes, also on Android, and the control keeps its state and the keyboard focus.
- `RawPageSemantics` is what a screen reader knows a dialog or a sheet by that you draw yourself: its name, or its first
  heading, and on a computer the place of the keyboard focus until something in it takes it.
- **Rows from a server or a database in a `RawDataGrid`.** With `RawDataGridController.lazy` your app writes one function that answers a
  `RawDataGridRequest`: which rows, sorted and searched by what. The grid is as long as the first answer says, asks for the rows that
  people stop at and a screen further on, and uses no answer that comes after another search. A database on the device may answer in a
  few milliseconds: then nothing flickers, not even while people drag the scroll bar over a million rows. `placeholderBuilder` draws a
  row that isn't there yet, and `failureBuilder` that loading failed, with a way to try again. `reload()` asks for all rows anew.
  Copying, emptying and pasting over rows that aren't there loads them first, up to 10,000, so that a copy is never less than what was
  selected. `onFetch` tells your app to show it, and how it went. `rowLimitLabel` says in all languages that there are too many.
  With a `save` people change the rows: a change is shown at once, and one that the server refuses comes back with the reason at its
  cell, where Enter opens what was typed, and a tooltip in the cell shows for the keyboard and a finger too. `onRefused` tells your app,
  `retry()` saves what was lost without a connection, `change()` saves what your app or an undo changes, and `update()` puts in rows that
  somebody else has changed. `saveFailedMessage` is its text in all languages.
  With `groupBy` the server makes the groups: a request with a `groupColumn` asks for them, and `RawDataGridResponse.groups` answers, each
  group with how many rows it has and what they add up to. They are closed at first, and a group's rows are loaded once people open it.
  `totals` in any answer are the grid's last line. The sums are asked for again after people or `update()` have changed rows, and a row
  whose group has changed goes there when the keyboard leaves it.
- `RawDataGridSummary.rowCount` says how many rows are in a group, also in one whose rows aren't loaded.
- **A `RawCombobox` takes a text that is no option** with `onCreate`, which makes an option of it or refuses it. With `onSubmitted` it is a search
  field with suggestions. In both, Enter is for what was typed until an arrow key goes to an option. In a `RawEscapeClears` Escape
  closes the list first.
- `RawNavigationSafeArea` keeps a rail or a sidebar clear of the notch of a phone held sideways. Put it inside the background, which goes
  on under the notch.
- **The pointer reaches a submenu in a straight line.** The rows it crosses on the way neither light up nor open their own submenus, until it
  rests on one of them or turns elsewhere. So it is in every menu with submenus, unless `submenuDelay` is set.
- `consumeOutsideTaps` of a `RawMenuBar`: the tap that closes its menu does nothing else, as on a Mac. Another menu of the bar still opens with
  one tap. A `RawPopover`, a `RawContextMenu` and a `RawSelect` have it already.
- The row of an open submenu stays `WidgetState.hovered` while the pointer or the keyboard is in that submenu, so that one sees where it belongs.
- **`RawPasswordReveal.peek` shows a password only while its button is held**, as on Windows, and Alt+F8 does the same. The button, with a
  `RawPasswordPeek` round it, is there only for a password typed just now, so that nobody can look at one that is already in the field. A
  screen reader shows it until more is typed.
- `contentsLabel` is "On this page" in all languages.
- **`RawContents` shows the headings of a long page in a list**, marks the one that is read and goes to any of them, as "On this page" does
  beside an article. It finds each `RawContentsHeading` by itself. In a page that is built as it is read, `headings` of a `RawSliverList` names
  them by their row, and the list goes to row 4000 without building the rows before it. Where the page is too narrow for a list at its side,
  `topBuilder` draws a button or tabs above it. `RawContentsList` draws the entries, with a mark that slides, and takes the focus along with the
  keyboard or a screen reader. `RawContentsController` opens the page at a heading, such as for a link that ends with `#install`.
  With `maxPageWidth` the page and its list stand together in the middle of a wide window, and a wheel beside them scrolls the page too.
- `selected` of a `RawSplitButton` is for one that turns something on and off, such as a list with the kinds of list in
  its menu. A screen reader says whether it is on.

### Changed

- What drags an item of a `RawReorderableList` is `reorder.handle`. If your app put Flutter's own `ReorderableDragStartListener` into an item, put
  `reorder.handle` there: Flutter's does nothing in this list any more.
- `rawShortcutLabel` and `rawShortcutKeys` write a shortcut in the order of the system: "Ctrl+Alt+N" and "Ctrl+Shift+N" on Windows,
  "Shift+Ctrl+Alt+N" on Linux, as GNOME does. It was "Alt+Ctrl+N" on both. macOS and iOS stay as they were.
- **A calendar of several months for a range shows today's month last** where more days can be selected before today than after it, as for a report.
  It showed the next month beside it, mostly without a day to choose. A range for a stay opens as before, and so does a calendar with `initialMonth`.
- A recording of an hour or more has hours in `playbackPositionLabel`: "0:12 of 1:12:05". It was "0:12 of 72:05".
- Rulers, gauges and the axes and values of charts write a negative number with a real minus sign, "−5" and not "-5". Your own labels can do it too,
  with `RawWidgetsLocalizations.formatFigure`; `formatDecimal` still writes what people type and copy.

### Fixed

- Better words in some languages: the Spanish for picking up a card is no longer one that is vulgar in Latin America, a date out of range no longer
  says in Romanian and Turkish that the phone has no coverage, and the start of a range of dates no longer says "date of payment" in Hindi.
  In German a section opens and closes ("Aufklappen") where it was maximized, and "last quarter" is no longer the final one in Arabic and Hindi.
- The numbers of a `RawPicker` stay whole when you pull it past its end on the web. A fade round the wheel cut them off.
- On a Mac whose screen has one pixel for each logical one, the caret of a `RawTextField` stands after the last letter.
  It covered half of it.
- In a browser with a screen reader on, the field of a `RawCombobox` or a `RawTagInput` keeps the keyboard while you
  type. It lost it at the first letter that changed the list.
- **An open submenu closes when the pointer goes on to another command of its menu.** It stayed open beside that command until the whole menu
  closed. The pointer has a moment to go across other commands into the submenu.
- The row of a submenu has the `mouseCursor` of its menu. It had the hand in every design.
- A card of a `RawBoard` that the mouse flicks into another column goes there, also if the button is up before the next frame. It went back.
- Escape that puts back a held card of a `RawBoard` goes no further: a dialog round the board stays open.
- The items of a `RawReorderableList` keep their state as they go to another place, and they take it at once where the app moves them. The item you
  let go of is where you held it, also after the list has scrolled far. Under Reduce Motion the others make room at once.
- **With "Animation effects" off in Windows, motion is reduced**, as with an iPhone's Reduce Motion. Flutter doesn't tell an app of that
  switch, so everything moved. `rawReduceMotionOf`, `RawMotionScope.of` and `RawMotionPolicy.of` know it now. Flutter's own widgets don't.
- Ctrl+Y in a `RawTextField` does again what was undone, in apps on Windows and Linux. Only Ctrl+Shift+Z did.
- A `RawDateTimeField` shows a value that your app sets before anybody typed in it. It kept the one it began with.
- **A submenu on a phone has its own width.** With too little room on both sides of its menu it was squeezed into what was left, down to a
  few letters a line. Now it lies over the menu, from the edge of the screen. A `RawPopover` beside its anchor does the same with
  `RawPopoverFit.whole`.
- A screen reader in a browser reads a toast once. It read it out again as the toast went away.
- In a browser with a screen reader on, a text field that keeps the focus also keeps the keyboard when you click beside it, such as
  on a row of an open list. What you typed after that was lost.
- **In Arabic and Hebrew, Left and Right in a `RawTextField` go the way they point**, with Shift too, by words, and to the end of a line. Flutter's
  field goes back for Left, which is to the right there, and in a browser Left did nothing at the start of a text. Through a number or a
  Latin word in an Arabic text the caret goes on to the same side, as in a Mac's own fields. A mail address in an Arabic field is gone through as before.
- Under a `RawPressReach.beyondEdge` a held button of a `RawNumberField` stops as the pointer leaves it, and goes on when it comes back, as a
  `RawButton` does. It went on up to 18 pixels outside, and then stopped for good.
- In an app on Windows, a `RawDateField`, a `RawTimeField` and a `RawDateTimeField` no longer throw a `PlatformException` as the keyboard
  focus comes to them. It left them without a connection to the touch keyboard.
- The divider of a `RawSplitView` in a browser goes on with the mouse over an iframe or a video, and so does a held card of a `RawBoard` or an
  item of a `RawReorderableList`. They took the mouse, and the divider or the card stood still.
- A finger that holds something with a tooltip drags it, where it can be dragged: an item of a `RawReorderableList` or its handle, and the same
  for a `RawTree`, a `RawTabStrip` and a `RawDraggable`. The tooltip opened in its place. A mouse and the keyboard show it as before.
- A dialog without a button has the keyboard on its name there, where a screen reader begins. It was nowhere.
- A tab and a `RawButton` with `RawButtonRole.menuItem` are buttons for a screen reader on a Mac, Windows and Linux, which know no such roles from
  Flutter. They were texts that nobody could press.
- The hint of a `RawTextField` that is the field's name as well is read once, and not as "Email, Email".
- The days of a calendar have the name of their month for a screen reader, also where the header with the month is a button.
- **A screen reader says what the cells of a `RawDataTable` are**: "A-104, Total $48, State Paid", and not "A-104, $48, Paid". The first column is
  the name of the row, and an empty cell is left out. In a browser the table itself says it, as before.
- **A screen reader on a Mac, Windows or Linux hears what comes up by itself**: a toast, a message in a live region, and an alert with its
  question. Flutter passes none of it on there, so ui_core announces it, also for live regions of your own. If your app announces the same text
  there itself, take that out, or it is heard twice. What changes many times a second is read once it rests.
- A `RawCombobox` or a `RawTagInput` that searches no longer says "Search results found" while it still searches, when the search failed, or
  when it found nothing.
- On an iPad the frame that a mouse draws round cards (`frameBuilder` of a `RawListSelection`) adds the cards it touches to the chosen ones while
  Shift is held, as iPadOS does. It took out those that were chosen. With Cmd it still turns them over.
- A `RawTagInput` and a `RawNumberField` keep the keyboard as a `RawInputDecorator` comes round them, for an error say. Their text field was built
  anew and lost it.
- A tag input whose design lays the tags in its text field keeps them apart for a screen reader while the field shows an error. They were read as a
  part of the field's name then, and couldn't be removed.
- What is read in a `RawSliverList` stays where it is when a row above it gets higher, such as with a picture that has loaded, and when rows come
  or go above it, if they have keys and the delegate has a `findChildIndexCallback`.
- **A `RawSliverList` in a tab comes back at the rows that were read**, if its scroll view has a `PageStorageKey`. With rows of different
  heights it came back some rows further on.
- A screen reader hears the name of a dialog, a sheet, a side sheet or a popover as it opens. Without a `semanticLabel`
  that is its first heading, or its title. On a Mac, Windows and Linux the keyboard focus goes into it, which these
  systems read.
- The option that Enter takes is heard as one types in a `RawCombobox`, a `RawTagInput`, a `RawMentions` or a
  `RawCommandPalette`, and the one that the arrow key opens the list at.
- A `RawInputDecorator` tells its error on Android as on the other systems, and its control stays the same one for a
  screen reader as the error comes and goes.
- **The arrow keys scroll to the control that they go to**, in a `RawNavigationGroup`, a `RawAdaptiveShell` and a `RawRovingFocusGroup`.
  In a rail that scrolls the focus went out of sight.
- **A tap in a popover stays in it where its surface is see-through or drawn by yourself.** On something in a `MouseRegion` with `opaque: false`, as
  some tooltips have one, it also reached the page under the popover and counted as a tap outside. So it did on the options of a `RawSelect` with
  `RawSelectOpenPlace.chosen`, and with `consumeOutsideTaps` a finger could choose none of them.
- **A tap on the status bar of an iPad scrolls the page to its top**, also beside a list, a rail or a sidebar, and under a header. It did so
  only for a page in the window's top left corner. With several pages beside each other the one under the middle of the window's top edge
  scrolls, or else the one on its left: `RawStatusBarScrollToTop` says how to choose another.
- A tap on the status bar leaves the page under an open menu, popover or sheet where it is. In a sheet the list of the sheet scrolls.
- **On a folding phone a popover stands in the half that its button is in**, held like a book and half open on a table, and so do menus, context
  menus, hover cards, tooltips, the list of a `RawSelect` and the card of a `RawTour`. They lay across the fold. One that you place yourself, with a
  `positionDelegate`, still has the whole screen.
- An empty `errorText` of a `RawInputDecorator` marks the field as wrong and says nothing to a screen reader. It was told an empty message, and the help
  text began with a full stop.
- The `error` widget of a `RawErrorBelow` is read once. With an `errorText` beside it a screen reader read it a second time under the control.
- **VoiceOver on a Mac comes to the buttons in a field**: the one that shows a password, clears a search or opens a list. A Mac's text field
  passes on nothing that is in it, so there the text stands beside them, in a group without a name. Elsewhere all is as it was. A test that runs
  as a Mac and reads a field with `getSemantics` gets that group: look for the flag `isTextField`.

## 3.27.0

### Added

- `placement` of a `RawContextMenu` says where the menu opens from the point of the click, such as right at it with a `gap` of 0.
  A submenu, also one of a `RawMenuBar`, comes as near to the edges of the screen as its menu (`margin`).
- `anchorPoint` of a `RawBottomSheetRoute` and a `RawBottomSheetPage` chooses the half of a folding screen in which the sheet stands, as it
  does for a dialog.
- **In a `RawListSelection` with `grid` a finger goes over the cards to choose them**, as in Photos on a phone. While `editing` a finger that goes
  sideways turns over all cards from the first to where it is, in the order of `values`, and a card that it leaves again is as it was. Up and
  down it scrolls the page as before, and near the top and the end the page scrolls under it. The cards need no `handle`. Meanwhile the page is
  swiped back from its edge alone.
- **People hide and show the columns of a `RawTableColumns`.** `RawTableColumns.choicesOf` gives a menu of yours the columns in their order, each
  with whether it shows and what turns it over, and `showAllOf` shows them all. The others take the room of a column that goes, each the same, and
  give it back. `RawTableHeadings.onChooseColumns` opens the menu from a heading with Shift+F10 or the menu key, and a screen reader has it and "Hide
  column" as actions. `hideable: false` keeps a column in the table, and `startsHidden` leaves it out until somebody asks for it. All columns can be
  hidden unless you say so; the last one that shows stays.
- `RawTableLayout.shown` says which columns are hidden, and `withColumn` hides or shows one from your own code. A layout that an app saved with an
  earlier version reads as before, and its JSON has a new key only once somebody hid or showed a column.

### Fixed

- A press on the row of a submenu that is open leaves it open, as on Windows and on a Mac. The mouse opens a submenu as it
  comes over the row, and the press that followed closed it again. Another row or a press outside the menu closes it.
- **A tap on the status bar takes a list in a `RawFollowEnd` to its top while more comes in**, such as an answer that is being written. The list went
  on to its end. It is the same for any other scroll of your app's own, such as `animateTo`.
- **A sheet no longer lies across the hinge of a folding phone that is held like a book.** A `RawBottomSheetRoute` stands in the half where
  reading starts, and a `RawSideSheetRoute` in the half at its edge, narrower where that half is narrow. `dialogFrom` counts the half's width.
  On a table a sheet still lies over the fold, and keeps to one half only where a hinge hides a strip of the screen. One that `dialogFrom` turns
  into a dialog is in the upper half there, as every dialog.
- A mouse that marks words in a field and rests past its edge scrolls the field on, faster the farther away it is, as on a Mac. Before, the
  field went on only while the mouse moved.
- In an app on Windows, a `RawDateField`, a `RawTimeField` and a `RawDateTimeField` no longer throw a `PlatformException` as the keyboard
  focus comes to them. It left them without a connection to the touch keyboard.

## 3.26.0

### Added

- `constraints` of a `RawBottomSheetRoute` and a `RawBottomSheetPage`, such as `BoxConstraints(maxWidth: 560)`, are the
  smallest and the largest size of the sheet, as in Flutter's `showModalBottomSheet`. In a wide window it stands in the
  middle, and a press beside it closes it.
- `RawToaster.gap` is the space between two toasts. It opens and closes with the toast that comes or goes.
- `closeMotion` of a `RawTour` says how it ends, as on the other overlays.
- `focusOnClick` of a `RawButton` and a `RawRadioButton` gives the control the focus when the mouse presses it, and shows it, as on
  Windows. `RawFocusShown.afterClick` does the second part for a control of your own. With a finger nothing changes.
- `RawDevice.of` says whether an app runs on a phone, a tablet or a desktop, in a browser too, for a design of its own for each. It goes by
  the platform (`RawPlatformScope`) and the shorter side of the window, so a phone on its side stays a phone.
- `openOnPress` of a `RawMenuBar` opens a menu as the mouse is pressed. The pressed mouse goes on to an item or to another menu, and letting go
  chooses the item.
- `accessKey` of a `RawMenuEntry` is the letter that chooses it in its open menu. In a `RawMenuBar`, Alt with the letter opens the menu, and Alt
  alone or F10 goes to the bar and back. On Windows and Linux, and with `usesAccessKeys` elsewhere, too.
- `RawScrollPadding` tells the lists of a page how much of them its bars cover: at the top of the page, once it has scrolled, and now, while a
  large title goes. `RawScrollPadding.freeOf` is the part of a list that is free. A `RawListIndex` under one needs no `padding`.
- **`RawListSelection.editing` and `onEditingChanged`: several rows are chosen by drawing over them**, as in Mail on a phone. While `editing` a
  tap adds a row or takes it away, and a finger drawn along the rows' `RawListSelectionItemDetails.handle`s does so with each row it comes to;
  near the ends of the list the list scrolls. With `onEditingChanged` two fingers on the rows begin it. `RawListSelectionItem.maybeOf` gives a
  design system's own row what it needs to draw the circle.
- In an app on macOS and iOS Shift+Cmd+A in a `RawListSelection` with `multiple` chooses none, as in Apple's lists. In a browser it does what
  the browser has it for, as before.
- **`RawListSelection.frameBuilder`: a mouse draws a frame round cards to choose them**, as on the desktop of a Mac. Each card is chosen as the
  frame touches it and let go as it leaves it, with Shift or Cmd (Ctrl) it turns cards over, and near an edge the page scrolls.
- `RawListSelection.grid` is for cards side by side: Up and Down go to the card above and below, Left and Right along the row.
- `RawTableColumns` round a table lets people make its columns wider and narrower by their edge, fit one to its words with a double click, and
  move one by its heading, with the keyboard and a screen reader too. Where the columns need more room than there is, the table scrolls
  sideways, its headings with it. No cell is built again while a hand drags. `RawTableLine`, `RawTableHeadings` and `RawTableCells` lay out
  the table's lines, and a design system says how an edge and a held column look. Your app keeps the `RawTableLayout` and can save it as JSON.
- `placement` of a `RawMenuBar` says where its menus open, such as right below their names with a `gap` of 0.
- `rawDisposeShader(shader)` is for a render object that paints with a `FragmentShader` of its own: call it in `dispose` in place of
  `shader.dispose()`. The list of a `RawCombobox` or a `RawTagInput` and a column of a `RawBoard` close as their last picture, and on
  the web that picture reads the shader's numbers as long as it is shown. With the shader gone it was drawn in a wrong place.

### Fixed

- The list of a `RawMentions` keeps its heading while it closes. Once an option was chosen or the field had lost the
  focus, a list with a `closeMotion` or a `motion` went on without it and got shorter at once.
- Escape while you drag a `RawDialPicker`, a `RawColorArea`, a `RawColorSlider` or the divider of a `RawSplitView` puts it back where the
  drag began, as it does for a `RawSlider`, and a dialog round it stays open.
- A `RawRefreshIndicator` round a short list refreshes: the pull it asks for is a quarter of the list's height at the most.
- A popover or a sheet that a key opens shows no tooltip on the control that it gives the focus, so the first Escape closes it. Tab to that
  control shows the tooltip as before.
- Page Up and Page Down scroll the page on a tablet with a keyboard, also when a sidebar beside it is a list, too. Flutter's own action threw
  an error there.
- A toast makes room for the next one with a movement, and the others close up with one as it leaves. They jumped.
- A menu that a key opens starts on its first item also where the mouse rests over another one, and a key that scrolls a
  menu keeps its place. The item under the mouse took the focus, so that Enter chose the wrong one. It waits for the
  mouse to move now, and so does a submenu.
- A `RawTour` is gone as soon as nothing more of its going can be seen. Its card stood there until its spring had come to rest.
- The shadow of a side sheet and of a bottom sheet leaves the window with the sheet. It stood at the window's edge for a moment and vanished.
- In a menu that the app opens in answer to a press, such as a right click, Down goes to the first item and Up to the last, as in
  one that its own button opens. The first item had the focus unseen, so that Down went past it.
- A press on a `RawButton` within a tenth of a second of the last tap shows and lets go like any other. Slid off the button
  and let go there, it still acted.
- **A `RawReorderableList` scrolls while the pointer is near the end of what its page's bars leave free**, faster the nearer it is, as a list on
  iOS. It did only once the item was past the list's edge, so under a bar. The item stays in sight meanwhile.
- When the number of items changes while one is dragged, the drag ends. Lifting the finger then threw an exception in a debug build.
- On macOS and iOS Command with Up or Down scrolls a page to its top or its end, as in Safari and in a Mac's own pages of text. It scrolled by
  one line while a control had the focus, and not at all before that.
- On an iPhone a tap on the caret or on selected words closes a text field's menu, and the next one opens it, as in Apple's fields. With iOS's
  own menu each of these taps opened it again.
- On an iPhone a hold that puts the caret into some words shows no menu when the finger lifts. A tap on the caret does, and in an empty field
  the hold still does, to paste.
- A button in a `RawOpener`, or one that opens a popover, drawn as selected while that is open says only that it is
  open or closed. A screen reader heard both, as "collapsed, not selected" on the calendar button of a date and time
  field.

## 3.25.0

### Added

- `RawReorderableList.dragWithMouse`: a mouse drags an item from anywhere on it as soon as it moves, as in an app on a Mac.
- In a `RawTree` on macOS and iOS, Option with an arrow key or a press opens or closes a node with everything under it.
  `expandAll` and `collapseAll` of `RawTreeController` take `under` for one node.
- `transitionBuilder` on `showRawCommandPalette` opens and closes the palette with a movement of your own instead of a
  fade.
- `RawRadioButton` is Flutter's `RawRadio` for a design system: its builder gets the states to draw, with `focused` only
  while the focus should show, so after a key and not after a click.
- `RawPressAction` is the action for a control that you build with a `FocusableActionDetector` of your own: Space or
  Enter presses it once, however long the key is held.
- `RawStepButtons` round the plus and the minus of a stepper lets them go on while the key is held.
- `RawListIndex`: an index of letters at a list's side, as in a phone's contacts. A touch on a letter shows its section at once, and a finger
  that slides along the letters goes from section to section. A screen reader finds one control that goes to the next section or back.
- `RawSliverList`: rows of any height in a `CustomScrollView` that can be left and entered anywhere without the rows in between being built,
  and the sections for a `RawListIndex`. A design system's own list extends `RenderRawSliverList`.

### Fixed

- In a browser two fingers on a trackpad open the row of a `RawSwipeActions`, as they do in an app. The row stayed shut, and the browser could go
  back a page. `onSwipingChanged` tells when a finger, or two on a trackpad, start to move the row and when they let go.
- On a Mac a click with Control opens a `RawContextMenu` and the menu of a field, as a right click does. It pressed what was
  under it, or put the caret there.
- In a browser blurred glass is drawn with fewer programs for the graphics card, so that a page with it opens a little
  sooner. Where a page ends between two pixels, the last line of glass that reaches past it no longer changes when the
  glass comes to rest.
- Space or Enter held down presses a `RawButton` once, as in an app on a Mac. It pressed it again with each repeat of
  the key, so that a form could be sent ten times. The same goes for a day of a `RawCalendarDatePicker`, a node of a
  `RawTree`, a row of a `RawDataTable` and Enter in a `RawDateField`. A key that is still down as a dialog opens doesn't
  press the dialog's button either. The arrow keys go on while they are held, as before.
- On the coming Flutter 3.52 a `RawBottomSheetRoute` that is dragged away gives the focus back to the button that opened
  it, as on earlier versions.

## 3.24.0

### Added

- In a `RawPopover` with `arrowKeyNavigation` a typed letter goes to the next item that starts with it, and letters typed
  quickly spell the start of an item. `typeToFind: false` turns it off.
- `RawTypeToFind` does the same in a menu or a list of your own, and `RawTypedLetters` finds the row in a list of labels.
- `RawArrowKeyControl` marks a control of your own that uses the arrow keys itself, such as a dial. In a `RawToolbar`
  Tab then goes on from it to the next control.
- `RawWidgetsLocalizations` has 51 more texts, in all 30 languages: names that a screen reader says, such as
  `breadcrumbLabel` and `paginationLabel`, the texts of buttons, such as `sendButtonLabel` and `removeForLabel`, the
  hints of fields, such as `messageFieldHint`, states, such as `unreadLabel` and `noDataLabel`, and counts, such as
  `nightCountLabel` ("3 nights") and `relativeDayLabel` ("3 days ago"). Several packages had them in English only. If
  your own class extends `RawWidgetsLocalizations`, they are in English until you override them.
- `RawTranslations` finds a text in the app's language in a table of your own, and puts names and numbers into it. Use
  it for texts of a design system that `RawWidgetsLocalizations` doesn't have.
- A finger turns the month of a `RawCalendarDatePicker` by pulling its days to the side: the next month comes in beside
  the finger. A throw turns it, or a pull past the middle, and a shorter one comes back. The selected day stays. In right
  to left it goes the other way, and with Reduce Motion the month changes at once. A mouse pulls nothing, and in a list
  that scrolls sideways the list takes the pull. `swipeToTurn: false` turns it off.
- `RawPageKeys` scrolls a page with Page Up, Page Down, Home and End, and in a browser with Space and the arrow keys. It
  scrolls the list that the user pressed, scrolled or focused last, else the largest one. A control with the focus keeps
  those that it uses, and nothing scrolls under a dialog, a sheet or a menu. `RawAdaptiveShell` and
  `RawStatusBarScrollToTop` have it, so pages of a design system with one of them need nothing more. Before, these keys
  did nothing on most pages until a control was focused. Put `RawPageKeys(enabled: false)` round an app to turn it off.
- In a `RawTree` a typed letter goes to the next row in sight that starts with it, by its `labelOf`, and letters typed
  quickly spell the start of a name.
- On macOS and iOS Command-Period closes a dialog, a sheet, a popover, a menu and an image viewer as Escape does.
- `RawSwitchDrag` lets a finger or a mouse push the thumb of your own switch. It calls you with where the thumb is while
  you draw it. Letting go past the middle turns the switch, and so does a throw. In right to left it goes the other way.
- `RawReadingOrderTraversalPolicy` is the order for Tab in an app: through a page to its end, and then to its footer. With
  Flutter's own, Tab goes from the last field in view to the footer, before the fields that are scrolled away.
- `RawMenuRoute` lets Tab leave a menu that you show with a route of your own: it closes the menu and goes on to the
  control after the button that opened it, and Shift+Tab goes back to that button. The menus of a `RawPopover` do this
  already.
- `RawTagDetails.withRemoveTarget` gives the small button at the end of a tag in a `RawTagInput` a larger area for a
  press. The tag looks the same and takes no more space. A press nearer to another tag or to the text doesn't remove it.
- `motion` and `closeMotion` on `RawCombobox`, `RawTagInput` and `RawMentions` open and close the list with a movement.
  Draw it in `surfaceBuilder` with `RawCombobox.animationOf`, or with `RawMentions.placeOf`. Without them the list
  opens and closes at once, as before.
- `motion` and `closeMotion` on `RawSplitButton` and `RawMenuBar` say how the menu opens and closes.
- `RawControlActions` gives a control more for a screen reader to do, such as the menu of a row that can be held, or the
  actions of a swipe of your own. The control stays one thing to hear, with its name and its tap. What a
  `RawSwipeActions` does joins it there.
- `RawHoldRegion` tells when a control is held and let go, for something that goes on while a finger is down, such as a
  voice message that is recorded. It also tells how far the finger has moved, so that sliding away can cancel, and
  Escape cancels too. A short press is still the button's own.
- `RawEscapeClears` round a search field: Escape clears the text, the field keeps the focus and its `onChanged` hears
  the empty text. In an empty field, while a word is being composed and in a `RawCommandPalette` the key goes on, as to
  close a dialog.
- `RawSelectKeys` opens a select of your own from the keyboard: Down, Up and Alt with Down open the list, a letter opens
  it at the option that starts with it, and Alt with Up chooses the option that has the focus.
- `RawDragEscape` round a slider or a dial of your own: Escape during a drag puts back the value from before it.
- `RawPalette.seriesColor` gives the colours for the series of a chart: one that is nearly the same as another before it
  is darker or lighter, also when there are more series than colours.
- The Menu key, or Shift with F10, opens the menu of a `RawTextField` at the caret or the selected text, with its first
  command highlighted. The arrow keys, Home, End and a typed letter move the highlight, Enter or Space chooses, and
  Escape closes the menu and leaves the selection as it was. The focus stays in the field all the time. A menu of your
  own has this too: a `RawButton` in it takes part by itself, and any other control with a `RawTextSelectionMenuControl`
  round it. A Mac has no such key, and a browser that shows its own menu keeps it. In a `RawOtpField` the key offers
  Paste.
- Page Up and Page Down go through the options of a `RawSelect`, the commands of a `RawCommandPalette` and the rows of a
  `RawDataTable`: as many on as can be seen, less one.
- Home and End move the focus to the first and the last row of a `RawAnimatedRows` and of a `RawReorderableList`, and
  scroll it into view, while the focus is in one of its rows. A text field in a row keeps both keys. On a Mac and an iPad
  they scroll, as they do there. No other list has this: in a plain or a grouped list they scroll the page.
- A double click on the divider of a `RawSplitView` puts it back where it was at first. Two taps with a finger don't.
- `debugRawWebSemanticsOverride` makes parts such as `RawProgressSemantics` act in a test as they do in a browser.
- `RawProgressSemantics` tells a screen reader the name of a progress bar or a ring that you draw yourself, and how far
  the work is. In a browser it is a progress bar there too. A `RawProgress` has this already.
- `semanticHint` of `RawProgress` and `RawProgressSemantics` is what a screen reader adds after the name and the
  value, such as "3 files left".
- `RawNavigationGroup` with a `RawNavigationItem` round each destination gives a navigation bar, a rail or a sidebar that
  stands without a `RawAdaptiveShell` what the shell's has: one Tab stop, arrow keys that move, Enter that opens, and tabs
  with their position for a screen reader.
- A double click on a row of a `RawDataTable` calls `onActivate`, also when the table is `selectable`.
- `ignorePointer` on a `RawTooltip` in a `RawTooltipPlacement`, with a `RawTooltipFocusTrigger` round its control: the
  tooltip still stays while the mouse is on it, but a click, the wheel and the hover go through to what is under it,
  such as the next button of a column. Without it the tooltip took that button's first click and kept its tooltip from
  showing.
- `RawListSelection` chooses the rows of a list with the keyboard and the mouse, as the lists of a desktop do: arrows,
  typed letters, Shift for a range, Cmd or Ctrl for single rows, and Enter or a double click to open. It works in a list
  that builds its rows as they come into view. The keyboard stays in the list when the page beside it has a `Navigator` of
  its own, unless something in that page asks for the focus. With `arrowsSelect` off the arrow keys only move, and Space
  or Enter chooses.
- `RawLoop` is a clock for a motion that repeats without an end, such as a spinner or a blinking caret. It asks for
  frames only while what it moves is on the screen, not in a part that is scrolled away, in a tab that doesn't show or
  on a page under another. With `steps` it asks for one frame for each step. In a browser, which draws the whole page
  again for each frame, something small that turns takes 30 frames a second. Loops that are `together` move as one.
  `RawLoop.anyMoves` tells whether one is moving now.
- `RawLoopBuilder` builds a spinner, a skeleton or a progress bar without a value on such a clock, without a `State` of
  your own.
- `RawOpener` tells the button inside it whether what it opens is open, for a screen reader. It is for a button of a
  design system that has no parameter for it.
- `RawMenuSemantics` tells a screen reader in a browser that a widget is a menu and that the buttons in it are its
  items. It is for a menu in a route of your own.
- `DefaultRawWidgetsLocalizations.forLocale`: extend the class with this constructor to say one text in other words and
  keep all others in the user's language. Before, all others became English.
- `backToLabel` ("Back to Orders"), `pageNumberLabel` ("Page 4") and `rateLabel` ("Rate 3 of 5") in
  `RawWidgetsLocalizations`, in all 30 languages.
- `RawBoardItemDetails.pickUp` picks up a card of a `RawBoard` from a gesture of your own, such as a hold that opens the
  card's menu first. `touchDrags: false` leaves a held finger to that gesture. A mouse and the keyboard move cards as
  before.
- `RawBoard.useRootOverlay` shows a dragged card in the root overlay, such as over a menu that opens there.
- `RawBoard.actionsOf` gives a screen reader more actions for a card, such as the choices of its menu, beside the moves
  to another column.

### Changed

- `RawBackdropBlurLayer` cuts an `RRect` in the same way everywhere in a browser, as `RawClipRRect` does, so a page with
  glass of several sizes compiles fewer shader programs on the first visit.
- In a `RawReorderableList` a screen reader hears the name of a row together with the actions that move it. Where the row
  is a button, or has a handle, they were on an element without a name.
- Tab closes an open menu and goes on to the control after its button, and Shift+Tab closes it and goes back to the
  button. This holds for a `RawSelect`, a `RawContextMenu`, a `RawMenuBar`, a `RawSplitButton` and a `RawPopover` with
  `arrowKeyNavigation`. Tab went round among the items. With `RawPopover.tabCloses: false` it still does. In another
  popover Tab still goes round, unless `tabCloses` is true.
- The icon of a `RawWorkMark` runs on a `RawLoop`. While work goes on it no longer asks for frames when it is out of
  sight, and in a browser an icon of 22 pixels or less turns 30 times a second, so that a page with one on it leaves
  a phone more rest.
- Escape no longer shows the focus. After a dialog, a menu or a popover that a finger or a mouse opened, the button that
  opened it gets the focus back as before, but its focus ring shows only with the next key. If the keyboard was in use
  already, the ring stays.
- The submenus of a `RawContextMenu` open and close with the `motion` of the menu. They had ui_core's own.
- The actions of a `RawSwipeActions` are on the row's button when it fills more than half of the row or is all there is in
  it, also when it is in a `Stack` or a `Row`.
- On a closed `RawSelect` Down, Up, Alt with Down and a letter open the list, and in the open list Alt with Up chooses
  the option that has the focus.
- Escape while you drag a `RawSlider` or a `RawRangeSlider` puts it back where the drag began: `onChanged` hears that
  value and `onChangeEnd` is called once.
- In the list of a `RawCombobox`, a `RawTagInput` and a `RawMentions` Page Up and Page Down go as many options on as can
  be seen, less one. They always went four on.
- A `RawProgress` whose `semanticValue` is a number with a percent sign, such as "40%", is a progress bar for a
  screen reader too. It was a text.
- A `RawTabGroup` with another control among its tabs is still a tab bar to a screen reader, and the control is beside it.
  It was a plain group before.
- In a browser, a clip with round ends (`RawClipRRect`, `RawClipRRect.outlineOf`, `paintInnerShadow`) and an even border
  of a `RawBoxDecoration` are drawn with fewer shader programs, so the page stops less often. They look the same.

### Fixed

- In a browser a screen reader says the name of a slider, of both ends of a range slider, of a rating, a wheel and a
  divider that is dragged. It said only the value: up to Flutter 3.47 the engine writes the name beside its input and
  not on it. An app's own `Semantics` with `onIncrease` and `onDecrease` gets its name too.
- A `RawBoard` stays where it is when a column is added or removed. Everything jumped to the side.
- Escape closes a `RawPopover` that a finger or a mouse opened, also when nothing in it has the focus, or when a text
  field on the page has it. The button that opened it then gets the focus, so that Tab goes on from there.
- When Escape closes a menu, a dialog or a sheet that a finger or a mouse opened with a `RawButton`, that button gets
  the focus. Nothing had it, and Tab began at the top of the page. This also works for a `PopupRoute` of your own.
- In a `RawTextField` with one line, Up goes to the start of the text and Down to its end, also in text that is centred,
  at the end or right to left. There a debug build threw an error.
- In a `RawOtpField` Up, Down, Page Up and Page Down do nothing. A debug build threw an error.
- With one `RawToaster` inside another, F6 goes to the messages of the outer one when the inner one has none.
- In a `RawToolbar` the keyboard reaches the controls after a text field, a slider, a rating, a radio group or a date.
  Tab goes on from there to the next control. Before, it left the toolbar, and the arrow keys did not lead out of the
  field.
- A press on the field of a `RawCombobox` or a `RawTagInput` opens its list again after Escape or a choice closed it.
  While the field kept the focus, only typing and the arrow keys did.
- In Arabic, Hebrew, Persian and Urdu a name in Latin letters took the punctuation at its end to the other side, as
  "plan (2).pdf" in "Remove plan (2).pdf". Now it stays with the name. So does that of an Arabic name in English.
- Escape puts back an item of a `RawReorderableList` that a finger or a mouse holds, and a dialog round the list stays
  open. Before, the item moved all the same as it was let go.
- In a `RawPopover` Tab goes through what scrolls to its end before it goes to a button below it. With a long list it
  went to the button first.
- In a browser a screen reader says the title of a dialog or an alert as its name. Flutter's web engine makes it the
  description, and some screen readers leave that out. On a phone nothing changes.
- A `RawPopover` that closes is gone as soon as nothing more of its movement can be seen. It stood there for up to a
  sixth of a second longer.
- A tap or a screen reader reaches the text of a `RawTagInput` over the whole height of the field. Under several lines
  of tags it reaches it over as much as in a field with one line. It was only as high as its line of text, or as the
  smallest tap target inside a `RawInputDecorator`.
- A screen reader hears a toast that is shown as a row of a held menu is chosen, such as "Moved. Undo". It was on the
  screen, but the reader never found it.
- In a `RawDataTable` the arrow keys, Home and End scroll to the row they go to. In a table higher than the window the
  focus went out of sight.
- In a browser a screen reader no longer says the value of a progress bar twice, as in "Upload 40, 40 percent", and
  reads the name of a `RawProgress` without a value as a text. Its element had a name but no role, which some screen
  readers leave out.
- A button with a `RawProgress` in it, such as a row for an upload, is a button for a screen reader again. It was a
  progress bar.
- **Two fingers on a trackpad scroll the page over a control too**, and the control keeps its value: `RawSlider`, `RawRangeSlider`,
  `RawSwitchDrag`, `RawRating`, `RawSlideToConfirm`, `RawColorPicker`, `RawChart` and the divider of a `RawSplitView`. In an app on a Mac
  or an iPad they moved it as a finger that drags it does.
- With the pointer on the bar of a `RawScrollArea`, a wheel and two fingers scroll the page as anywhere else on it. The wheel did nothing
  there, and the page went against the fingers.
- In a `RawDataTable` a range chosen with Shift can be made smaller again. Rows that were in it once stayed selected.
- A screen reader says on the `RawTextField` of a `RawCombobox` or a `RawTagInput` whether the list is open. A field
  that says it already with a `Semantics` round it stays as it is.
- A screen reader says whether a `RawPopover` is open, on the `RawButton` that opens it, when the button's `onPressed`
  is the popover's `toggle` or `open`.
- A field with an empty hint in a `RawTextFieldHint` is as high as one with words in it or with no hint. It was up to
  1.5 pixels higher.
- In a browser a `RawPopover` that Tab closes, the list of a `RawSelect` and a `RawMenuBar` are a menu with its items
  for a screen reader. An item says whether it is checked, and can be pressed.
- On iOS a hold in a `RawTextField` that hasn't the focus puts the cursor where the finger is, inside the word, as Apple's
  text fields do. It selected the word, and the next letter replaced it.
- A tap beside the words of a row in a `RawPicker` turns the wheel to that row, as in iOS. Only the words took it, which on a
  wheel of numbers is little.
- `RawDrawAhead` waits while an app holds back its first frame. What it drew before that was lost, and the first menu
  was as slow as without it.

## 3.23.0

### Fixed

- On a phone the menu of a `RawTextField` (Paste, Copy) goes as the page scrolls, also in an app without a `Scaffold`,
  where it stayed open. On iOS a finger that scrolls puts it away for good, as Apple's text fields do. On Android it is
  there again when the page rests.
- The menu of a `RawTextField` no longer stays open if the field loses the focus in the moment the menu opens.
- The Paste button of a `RawOtpField` goes as the page scrolls, and it no longer opens after the field has lost the
  focus.
- In a browser on an iPhone, an app no longer draws its page 60 times a second for as long as a text field has the
  focus. The caret faded there as it blinked, and Flutter drew a frame at every step of the clock for it. Now it blinks
  without a fade, as on other systems, and asks for a frame only as it comes or goes. `cursorOpacityAnimates: true`
  brings the fade back. In an app on an iPhone the caret fades as before.
- In a browser the processor painted a part of a `RawArrivingText` anew in every frame while its words arrived, which is
  slow on a phone. Now the graphics chip draws all of it.

## 3.22.0

### Added

- `RawPalette.lerpForeground` changes a text's colour together with its background, as when a chip is chosen, so that
  the text can be read all the time. With `Color.lerp` both have the same colour half way.
- `RawTapTargets.inLine` makes tap targets for controls in a line of text, such as the steps of a breadcrumb. A target
  is no wider than its text, so the gaps between the words are even, and a tap beside a short word still reaches it.
- `rangeWords` gives the text for a field that shows a range, such as two dates. If the text needs two lines, the first
  one ends after the dash, not inside a date.
- `RawWholeInView` keeps a whole message field in view as it grows, with the send button below the text. Put it round a
  field at the bottom of a page.
- `RawStatGroup` gives the numbers of all `RawStatValue`s with `fit` in it the same size. Use it for tiles beside each
  other, where a longer number was smaller than a short one.
- `paintSoftShadow`, `paintInnerShadow` and `paintSoftBorder` draw a shadow round a box, a shadow inside it and a glow
  along its edge. Use them in a painter in place of `MaskFilter.blur`: they look the same, and pages with many small
  shadows scroll more smoothly in a phone's browser. With `shape` the box can have any outline, and with `shader` the
  colours of a gradient. `outside: true` on `paintSoftShadow` leaves out what is under the box, for a pane of glass, and
  `clip: true` on `paintInnerShadow` keeps the shadow inside the box, so you don't have to clip the canvas.
- `RawBoxDecoration` and `RawShapeDecoration` are a `BoxDecoration` and a `ShapeDecoration` that draw their shadows as
  `paintSoftShadow` does. For a painter, `paintBoxShadow` draws one `BoxShadow`.
- `RawLinearGradient`, `RawRadialGradient` and `RawSweepGradient`, and `RawGradient` for a painter, take the arguments
  of Flutter's gradients and look the same. With them a browser pauses much less when a gradient is drawn for the first
  time. They need a `RawGradientHost` round the app; without it, and outside a browser, they are Flutter's own.
- `RawMarks` draws many dots, lines and ribbons of one colour at once, and `tileShader` draws a pattern once and repeats
  it. Use them for a chart or a pattern with many parts, which is slow in a browser if each part is drawn on its own.
  `RawPattern` uses them too.
- `paintShape` paints the outline of any border, filled or as a line. Use it for a shape that a page has many times,
  such as cards with cut corners: in a browser it is faster than `Canvas.drawPath`, and elsewhere it is the same.
- `RawClipRRect` is a `ClipRRect` for something that scrolls or moves. With it a browser pauses less often on a first
  visit. `RawClipRRect.outlineOf` gives the outline for a painter of your own.
- `RawCornerBorder.maybeRRect` gives the `RRect` of a border that is a rounded rectangle, a pill or a circle.
- `RawBackdropScope`, `RawBackdropSurface` and `RawBackdropBlur` make blurred glass much faster in a browser, where
  Flutter blurs every `BackdropFilter` again in each frame. Put a `RawBackdropScope` round the app and a
  `RawBackdropSurface` round each card or bar of glass, and use `RawBackdropBlur` in place of `BackdropFilter`. Outside
  a browser they change nothing.
- `RawBackdropBlurLayer` does the same for a render object that paints its glass itself. Add `RawPaintsNothing` to a
  layout of your own that paints nothing itself, so that the glass in it is as fast.
- `clipOut` leaves an area out of what is painted next, such as the ring round a point of a line chart, so that what is
  behind the chart shows there. `RawPieChartDetails.slicePath` is the outline of a slice, with a gap to the next one
  that has the same width everywhere.
- `RawWidgetsLocalizations.formatWeekday` gives the full name of a day of the week, in every language.

### Changed

- A change on the page of a `RawAdaptiveShell` no longer repaints its navigation, and a change in the navigation no
  longer repaints the page.

### Fixed

- When a card of a `RawBoard` had moved within its column, a screen reader still found it at its old place. Now it finds
  it where it is drawn.
- When slides are added to or removed from a `RawCarousel` that loops, the slide that is shown keeps its state, and a
  swipe goes on. Another slide appeared for a moment before.
- When the app removes the slide of a `RawCarousel` that is shown, a screen reader says which slide is there now.
- In a `RawCarousel` an arrow key, Home or End that doesn't change the slide leaves the focus where it is. With
  `focusable: false`, a key that changes the slide moves the focus to the first control of the new slide. It could move
  to a slide that isn't shown.
- If the system interrupts a touch, such as for a call, that no longer counts as letting go. A `RawBottomSheetRoute`, a
  `RawSideSheetRoute`, a `RawImageViewerRoute` and a page that is swiped back stay open; they closed. The row of a
  `RawSwipeActions` goes back; it ran its action, also a delete. The knob of a `RawSlideToConfirm` goes back; it
  confirmed.
- Turning a `RawSlideToConfirm` off (`onConfirm: null`) or removing it while its knob was being dragged caused an error.
  Now the knob goes back to its start.
- Enter or Space on a day of a `RawCalendarDatePicker` that can't be chosen still called `onChanged`, which closed an
  app's popover for example. Now it doesn't call it.
- On a phone, the shadow of a `RawAdaptiveShell`'s bar, or the fade under it, still covered the bottom of a page that
  hides the bar, such as a message field. Now nothing is left of it.
- A press beside the digits of a `RawDateField`, a `RawTimeField` or a `RawDateTimeField` goes to the nearest part, or
  to the first empty one. It always went to the first, and in a `RawDateTimeField` it did nothing.
- A `RawDateField` and a `RawTimeField` had gaps between their digits: 8 : 30. Now they have none, and the minimum size
  that their builders get has no width any more.
- In a browser the bottom of a letter such as "g" was cut off in a `RawRulerPicker` that fades out at its ends. Now it
  is whole.
- From right to left the text of a `RawTextField` began a little further in than its hint and its label, and the caret
  of an empty field was in the hint's first letter. Now they are in line, and the caret is beside the hint. Centred text
  is exactly in the middle.
- With `RawCombobox.focusedByKeysOnly`, a list that opens as you type didn't highlight the selected option, although
  Enter chose it. Now it does.
- A `RawBoard` tells a screen reader the name of the card that is picked up or moved, from `labelOf`: "Picked up, Order
  paper, To do, 2 of 5".
- The list of a `RawMentions` threw a `RangeError` if its field got another controller while the list was open, and
  could change the text of a field that had become read-only. On a phone it came back after a press beside it. Now it
  closes in all three cases, and it moves with its field when something above the field grows.
- When the app changes the options of an open list in `RawMentions`, `RawCombobox` or `RawTagInput`, the highlighted
  option stays highlighted. The highlight went back to the first one, so Enter chose the wrong option.
- In a `RawTextField` that has reached its `maxLength`, or whose formatters don't allow the suggested text, Tab did
  nothing while there was a `suggestion`. Now no suggestion is shown there and Tab leaves the field.
- In a field of one line the end of a long text was cut off when the button of a `suggestion` appeared. Now it stays in
  view.
- A `RawThumbnail` without a width threw an error in a row. Now it is as wide as its image is at that height.
- A `RawCornerBorder` with a side wider than its box, such as in a progress bar that has just started, stopped a debug
  build with an assertion. Now it doesn't.
- `RawDrawAhead` could draw during a long press or a scroll. Now it waits until no finger or mouse button is down, no
  list scrolls and no page opens, and for 40 frames after.

## 3.21.0

### Added

- `focusedByKeysOnly` on `RawCombobox`, `RawTagInput`, `RawMentions` and `RawCommandPalette`: the highlighted
  option is `WidgetState.focused` only once a key moved the highlight there, and `WidgetState.hovered` where typing or the
  pointer brought it. A list that opens on its chosen option shows that one as selected alone, or with
  `RawCombobox.pointerOpenPlace` as hovered too. So are the options of a `RawSelect`, and a ring round a focused option no
  longer stands in a list that was opened with a press. Off by default: the option is focused from the start, as before.
  From 4.0.0 on it is so everywhere, without a flag.
- `RawMenuRow`: a row for a menu that a design system builds itself in a `RawPopover` with `arrowKeyNavigation`. The
  pointer and the arrow keys have one place in the menu, so one row at most is hovered or focused, as in a `RawMenuBar`.
- `RawCombobox.sideOf`: on which side of its field the list of a combobox or a tag input stands, for its
  `surfaceBuilder`. A list that opens upwards can keep clear of the field's label.
- `RawCornerBorder.outsetRadius` and `outsetRRect`: the corner of a line that runs outside a part, for a focus ring, a
  glow or a shadow's spread that a design system draws itself.
- `RawTooltipPlacement.anchorOf`: where the control's middle is in the tip's own coordinates, for the arrow of a tip that
  the screen's edge moved aside. `sideOf` told the side alone, so an arrow stood in the middle of the tip.

### Changed

- A ring outside a corner that is smaller than its distance is less round than before, and round a nearly square corner
  nearly square: `RawCornerBorder.outset`, and so every focus ring drawn with it. Round a corner of 1 it had a radius of 1
  and its distance, and round a square one 0. Round the end of a bar or a dot that is round all across it stays round.
- A surface with `RawPopoverFit.whole` that neither side of its anchor holds has the screen's whole height, and lies over
  the anchor as far as it must: in a low window a picker's buttons stay in view. It shrank to the roomier side and
  scrolled. Over an on-screen keyboard it still does, so that what is typed stays in view.
- `RawCapCenter` moves a text entry of several lines as it moves one of one line, however many lines it has, so a design
  system wraps every field of words in it. It left several lines where they were laid out, and in a typeface whose
  capitals stand high or low in their line a message field's words stood up to 2 px off the button beside them.

### Fixed

- `RawCapCenter` round a text entry with a widget among its words, as suggested words stand after what is typed, places
  it as one without. It failed as the caret was drawn.
- A press on a `RawRating`, a `RawColorArea` or a row of a `RawPicker` takes the focus, as on a `RawRangeSlider`: the
  arrow keys go on from there. They did nothing until Tab had reached it.
- A key on a `RawRating`, or a screen reader's step, shows the rating it gives also while a pointer rests on it. The items
  stayed as the pointer's preview had them, beside another number.
- On Flutter 3.47 a screen reader hears a toast that is shown as a whole page closes over the page it is on, and can press
  what it offers. With a dialog, a sheet or a menu it did already.
- Under a finger one row at most is marked in a list whose highlight follows the pointer, and in a command palette: the row
  that is held takes the highlight. It stayed on the first one, beside the held one.
- A `RawCombobox` that is open shows its `options` as the page builds them now. It showed the ones it had as it opened, so
  that a chosen option built anew, with no equality of its own, lost its mark.
- In a `RawSelect`'s list that an arrow key has moved in, a row under the pointer is `WidgetState.hovered` again as the
  pointer moves. It stayed `WidgetState.focused`, so a keyboard's ring followed the pointer.
- A press in a `RawTagInput` whose `layoutBuilder` has a `MouseRegion` with `opaque: false` round the tags reaches the
  text entry once. It got the press twice, and a debug build failed an assertion.
- In a browser with semantics on, Tab leaves the app from its last stop, and Shift and Tab from its first. Where a screen
  reader's order differs from Tab's, the browser went on to another of the app's own elements, and who has only a
  keyboard went round a part of the page for ever.
- A row of a `RawReorderableList` that reaches past the list at its sides is whole for a screen reader too. In a page that
  scrolls the frame round it ended at the list's edges.
- A `RawScrollArea` shows the focus only while it has it itself. Its frame stayed while a control in it had the focus, so
  two parts showed it at once.
- A tap on an iPhone's status bar leads the first page of a branch of `RawAdaptiveShell.branches` to its top, whether the
  design system has a screen that answers the tap or not.
- With a `RawBottomSheetRoute` open, a tap on an iPhone's status bar leads what is in the sheet to its top. It did
  nothing.
- `RawDateField` and `RawTimeField` give their `literalBuilder` a separator without the mark of direction that Arabic
  writes before it. In a browser some text styles lost the slash with the mark.

## 3.20.0

### Added

- `RawTapTargetPadding(mergeSemantics: false)`: a tap target round something that holds several controls, a field with a
  button at its end. It has the size and takes the taps, and a screen reader hears each part by itself.
- `RawPageRouteTimes`: a mixin for a page route with a transition of its own. The page is there, and gone, within 100 ms
  with less motion, however long it takes with motion. `RawPageRoute` and `RawPage` have it.
- `RawDisclosure.followsReduceMotion`: false keeps its `motion` under the reader's Reduce Motion too, for a design
  system whose original moves there, as Apple's does. True, the default, opens it at once there.
- `RawSplitAction.checked`: a check on an action in a `RawSplitButton`'s menu, as `RawMenuEntry.checked` has it. A
  screen reader hears it.

### Changed

- With less motion a `RawDisclosure`, alone or in a `RawAccordion`, has its height at once and what is in it fades in
  within 100 ms; it shuts at once. It ran on the design system's own spring, so that its words were cut on the way or its
  room jumped at the end. `RawDisclosureDetails.animation` is 0 or 1 there, and an arrow that turns by it turns at once.
- With less motion the knob of a `RawSlideToConfirm` that is let go half-way is back at its start at once, and so is the
  fill of a `RawHoldToConfirm`.

### Fixed

- With less motion a popover, a menu, a list, a hover card and a toast are gone in the time of a short fade, as a dialog
  and a sheet are. They ran on the design system's own spring, without its swing, and so took longer than with motion.
- With less motion every fade ends within 100 ms: `RawMotionPolicy.reducedEffectsStiffness` is 8600, and
  `RawMotion.drive` and `durationOf` give an effect 100 ms at most. It was 150. The page of a `RawPageRoute` or a
  `RawPage` fades in that time too; on an iPhone it took as long as the design system's own transition.
- With less motion the bar of a `RawAdaptiveShell` goes and comes at once as a page opens over its place and closes, as
  the places themselves change. It slid out and in on the design system's own spring.
- With less motion a move never takes longer than with it. A spring without its bounce often did: it crept up to its end
  for up to a quarter of a second more. `RawMotionPolicy.spatial` gives a stiffer one then.
- A spinner or a skeleton that is on the screen stops as somebody switches an iPhone's Reduce Motion on. Who reads
  `rawReduceMotionOf`, `RawMotionScope.of` or `RawMotionPolicy.of` hears the change in `didChangeDependencies` too, as
  with Android and the web; it came as a build alone.
- A tooltip goes as a menu, a dialog or another page opens over the page it is on, also when a screen reader pressed the
  button and no pointer came down, and also where the page is in a `Navigator` of its own, a router's shell or a tab. It
  went only for a `RawPopover` of the button's own.
- With less motion a chosen tab is there at once: the marker under it, the page and the strip that scrolls to it.
  `RawTabController.animateTo` took only the bounce out, and the marker went all the way.
- With less motion a `RawChart` and a `RawPieChart` draw new values at once. Their bars and lines moved for 300 ms.
- A calendar that opens from a `RawPopover` in a low window, where its panel has to scroll, opens at the top if the
  chosen day shows there. It stood scrolled by the panel's padding, its head at the panel's edge. A day out of sight is
  brought in, with half of the next week.
- A `RawScrollArea`, a `RawAlertDialog` and a `RawRefreshIndicator` take a scroll that starts or ends while it is laid
  out, as in a list that opens at its end or has nothing left to scroll under the finger. In a debug build they threw
  "Build scheduled during frame".

## 3.19.0

### Added

- `dialogFrom` on `RawBottomSheetRoute` and `RawBottomSheetPage`: in a window at least that wide, such as 600, the sheet
  stands in the middle as a dialog. It fades in there, no drag moves it and its `RawBottomSheetDragHandle` draws
  nothing. In a narrower window it rises from the foot as before, and it goes from one to the other, with what is typed
  in it, as the window changes. Null, the default, keeps it at the foot of every window.
  `RawBottomSheetDetails.isDialog` and `RawBottomSheetRoute.isDialogOf` tell the panel, which draws all its corners then.
- A `RawBoard` with a `PageStorageKey` comes back as it was left, for example on the page of a tab: each column keeps
  how far it was scrolled, and one that got shorter stands at its end. Without a key it begins at its first cards, as
  before.

### Fixed

- On the web with a screen reader on, the text field of a `RawCommandPalette` keeps what is typed when a clear button
  comes beside it. In a field that makes a semantics node of its own the first letter was lost.

## 3.18.0

### Added

- `RawTooltipSemantics` round a `RawTooltip`: a screen reader hears the tooltip with its control, as in a
  `MergeSemantics`, and a tooltip that repeats the control's name isn't heard. On the web "Save" on a Save button was
  "Save Save". `RawTooltipSemantics.isRound` tells a control that shows its own name whether an app has put a tooltip
  round it.
- `RawWrap`, a `Wrap` whose gaps count in the width it asks for. Flutter's leaves them out, so in an `IntrinsicWidth`
  its last child goes to a second line.
- `RawMotion.timed(exact: true)`: a dialog, a popover, a menu, a sheet or a toast runs for the time and on the curve it
  is given, there and back. Without it they run on the spring that settles in that time, as before. Use it to follow an
  original's curve. When a finger or a new target turns the movement on its way, it goes on from there on the spring.
  `RawMotionPolicy.simulationOf` gives a part of your own the same.
- The signs of a keyboard, ⌘ ⇧ ⌥ ⌃ ↵ ⌫ ⇪ ⎋ ⇥ and the four arrows, have a font in a browser: 4.6 kB, in every weight, in
  ui_core (`rawKeySignsFamily`). A browser drew boxes until it had fetched a font for them. `RawTypeface.apply` puts it
  behind a style's own fallbacks, and `rawWithKeySigns` does so where a design system builds its styles by hand. On a
  phone and a computer nothing changes.
- `RawNamedDateRanges`: ranges with a name beside a calendar that chooses a range, "Last 7 days" or "This month". One
  press chooses both ends, and the one with the days chosen is marked. It takes the controller of the
  `RawCalendarDatePicker` and a list of `RawNamedDateRange`: today, yesterday, the last so many days, this or the last
  week, month, quarter or year, or your own. `RawCalendarController.selectRange` chooses a range from code.
- `optionsPadding` on `RawCombobox`, `RawTagInput` and `RawMentions`: room round the options inside what scrolls, so that
  a focus ring drawn outside a row is whole, at the list's ends too.
- `RawTour.motion`: how the card and what dims the page come and go. Without it both fade in 150 ms. With it only the
  dimming fades, and the card is yours to move by `RawTourDetails.animation`; `RawMotion.none` has them there at once.

### Changed

- `RawToaster`: a toast is as wide as its words and its action need, up to the greatest width, and stands on the side of
  the toaster's `alignment`. Every toast was as wide as the greatest width, a short one with a hole before its action.
  `constraints: BoxConstraints(minWidth: double.infinity)` keeps a bar across the screen, `BoxConstraints.tightFor` one
  width for all. A toast with a `LayoutBuilder` in it needs one of the two. A `stackBuilder` lays its toasts out as before.
- `RawTagInput.onChanged` may be null, which disables the field. Code that calls it from the widget writes
  `input.onChanged?.call(tags)`. Code that only builds a `RawTagInput` stays as it is.
- Two months side by side open on ones with days to choose. With today, in December, as the last day they were December
  and a January all in grey. Now they are November and December.

### Fixed

- `rawLoadFonts` doesn't load a file again that it has loaded. Flutter keeps every copy, so an app that opened its
  design system more than once, or a long test file, took more memory each time. A test that keeps a font from loading
  has to do so before the first call: a file that has loaded isn't asked for again.
- `RawToaster`: where one fills another from edge to edge (an app with one for its middle and one for its foot), the
  toasts of both keep clear of the same parts. The outer one's stood in the middle of the window beside a side bar, not
  of the page.
- `RawToaster`: a screen reader hears a toast that is shown as a dialog, a sheet or a menu closes, where the toaster is in
  the page under it. On Flutter 3.47 it never did, though the toast was on the screen.
- A tooltip in a `RawTooltipPlacement` or round a `RawTooltipFocusTrigger` stays down while the menu or panel of its
  control is open, also where a screen reader pressed the control. It lay over the menu and took the first Escape.
- `RawBesideOrUnder` measures words that are laid out in device pixels as large as they are drawn. On a sharp screen it
  took a pixel font's words for two or three times as wide and put the end under them.
- A field in a `RawTextEntryBox` stays the same field as its `hint` comes or goes. It was built anew, so a tag field lost
  its place in the text input as the first tag came.
- `RawPopover`:
  - A press beside a menu that is open in a popover closes that menu, and the popover stays.
  - A hover card stays while a menu opened from it is open. Escape closes a card a mouse opened. A screen reader opens it
    with the action "Show more" on its anchor.
  - Tab and the arrow keys go through a popover whose button is in a `RawToolbar`. They never left its first control.
  - Page Down and iOS's tap on the status bar work while a list is open in it on a phone. They threw.
  - Its `animation` says `reverse` as it closes, and so does a toast's.
  - After Escape the focus is on the control a finger pressed, in an anchor with several.
  - A screen reader comes to a menu that opens in a popover also where a tooltip, a hover card or another popover is
    round its button. It never got there.
- Enter or Space held a moment longer than it takes to open a menu, a popover, a dialog, a sheet or the command palette
  presses nothing in it.
- What scrolls in a `RawScrollingBody` goes to the edges of the dialog or the sheet, its padding inside, and so does its
  scrollbar. It was cut at the padding.
- `RawSplitButton`: a press on the main half closes the open menu.
- `RawContextMenu`: a text field with `autofocus` that a command brings has the focus.
- `RawCommandShortcut` hears its keys in a page where nothing has the focus yet. Around the app, pressing them again
  opens no second palette.
- `RawCommandPalette`: Enter and the arrow keys are an input method's own while that is at a word. When the app gives
  other commands, the highlight stays on its command, or near where that was.
- `RawTour`: the spotlight stays around a target that scrolls. The card goes over to its next place, also on another side
  or to a step without a target. The tour fades in and out; it was there, and gone, at once.
- `RawAdaptiveShell`: a screen reader can focus the places of a rail that follows a hidden bar.
- `RawSideSheetRoute`: in a browser, Tab from its last control goes to its first. It left the page.
- `RawForm` goes to the first wrong field without a `focusNode` too.
- `RawChatMessage`: a screen reader reaches what can be pressed in a message, such as a link or a reaction.
- `RawBoard`: a card in hand leaves none over the app when the board gets hidden.
- A dialog keeps the focus where Back closes something in it (a `LocalHistoryEntry`).
- TalkBack says whether a button's menu, a menu bar's menu or a `RawDisclosure` is open, and goes from heading to heading
  through `RawPressableHeading`, a dialog's title and the groups of a `RawCommandPalette`.
- TalkBack hears what other screen readers are told: where a moved row is now, a tour's next step, how many commands
  there are. Android takes no announcement from an app; the words stand in a live region for a second.
- A year typed in two digits is the one near today, 80 years back to 19 ahead: 6/20/27 is in 2027 and 6/20/64 in 1964.
  It was the year 27. Where the field's `firstDate` and `lastDate` leave only another century, it is that one.
  `currentDate` on `RawDateField` and `RawDateTimeField` is the today it counts from.
- `RawOtpField`: a new code in place of a wrong one calls `onCompleted` too, and a mouse can press Paste in its menu.
- `RawNumberField` shows every decimal it keeps (1.2346 with `fractionDigits: 4` was 1.235), and what the app makes of the
  number while it has the focus. An arrow key on a number of 15 digits with a step of 0.01 no longer throws.
- `RawCombobox` and `RawTagInput` search once for the same words: an input method that ended a word searched again.
- `RawCombobox` with `requireSelection` and `RawNumberField` keep what is half typed while the app's window is not the
  active one.
- `RawTagInput`: a picked name with a comma in it is one tag. A field that is disabled, with `onChanged` null, offers a
  screen reader no "Remove", and its tags take no focus.
- `RawInputDecorator`: controls can come in beside a list in the field while a screen reader is on. It threw.
- `RawDataTable`: an edited copy of a row keeps the state of its cells, by its `rowKey`.
- `RawReorderableList` with `shrinkWrap` in a page: an item held at the edge scrolls the page. In a browser a screen
  reader finds a button for each move of an item.
- `RawSwipeActions` can stand in an `IntrinsicHeight`, and `RawSplitView` in a page that scrolls, as tall as its taller
  pane. Past a limit the divider waits until the pointer is back at it.
- `RawRefreshIndicator`: a list with `reverse: true` refreshes at its top, not at its bottom. A page with little in it
  fills its room, so a pull below its content counts.
- `RawSegmentedButton`, or any roving group, inside an item of another group or in an open section of a `RawAccordion`:
  the arrow keys work.
- `RawCarousel`: the app can turn to a slide it has just added, a slide added ends no swipe, and with fewer slides the
  controller and `onPageChanged` hear where it is. A text field in a slide keeps its arrow keys. With `focusable: false`
  an arrow key no longer sends the focus out of the carousel. One slide left under a finger no longer throws.
- `RawPicker` can be disabled, or left with one row, while a finger turns it. It goes back from a row the app does not
  take, and tells it once. With fewer rows the one in the middle is selected, it stays at its row as rows get higher,
  and a finger past a disabled row gets to the next one.
- `RawDialPicker` in a page: a drag round the ring turns it, any other scrolls the page and changes nothing. A drag
  through the gap stays at the end it came from. Disabled while a finger holds it, it is no longer held.
- `RawRulerPicker`: a wheel over it scrolls the page, unless it turns the way of the scale. A tick keeps its state as the
  scale moves, and a fling only gets slower. Disabled in a drag it stands at its value, and it goes back from one the app
  does not take.
- `RawDialPicker` and `RawRulerPicker`: where the steps do not fill the range (30 up to 100), the arrow keys go 30, 60,
  90, as a drag does. They went by 33.3.
- `RawColorArea` in a page: a finger can go up and down on it, and a screen reader can set the saturation. A finger that
  scrolls the page from a `RawColorSlider` changes no colour.
- `RawCalendarDatePicker`: a screen reader hears the day as the days get the focus, no longer at the arrow of the month.
- `RawChart`, `RawPieChart` and `RawHeatmap` take a number that is none (an average of nothing, `0 / 0`) or infinite as a
  gap. They threw. `RawProgress`, `RawMeter` and `RawGauge` show it as the least value: it was 100 %.
- `RawChartTable` has a row for each point, also for several at one x. It showed the first.
- `RawHeatmap`: where all numbers are equal, each has the middle of the scale. It had the strongest colour.
- `RawButton`: what is in it keeps its state as a name for screen readers comes or goes.
- `RawToolbarOverflow`: a control with a key keeps its state as one comes before it.
- `RawToolbarOverflow`, `RawChipGroup`, `RawActionBar` and `RawAnimatedRows` can stand on a line of text in an
  `IntrinsicHeight`.

## 3.17.1

### Fixed

- `RawDateField` and `RawTimeField`: what is typed is the date or the time the app gets. 06/20/2026 over 15 March 2025
  was 15 June, and 6:30 PM over 9:45 was 6:45: the separator typed after a part that had gone on by itself went on once
  more. It belongs to the part before now, and so does a Tab. 29 February and 31 March can be typed over any date, a day
  the month lacks is its last day, and the app no longer hears of a month 0, or of an hour 0 on a 12-hour clock. A
  12-hour clock takes 18:30 and 00:30 too. A whole word for AM or PM is read as one: Greek's AM ended as PM.
- `RawDateField` and `RawTimeField`: a date or a time pasted from a phone's keyboard fills every part, or none where it
  is in another order. A pasted 6/20/2026 filled the month over and over.
- `RawDateField`: no error shows, and none is said, while the year is half typed. Going to another window on a computer
  no longer ends it: the year was 20 then.
- `RawDateTimeField`: typing goes on from the year to the hour, and a Backspace in an empty hour back to the year.
- `RawDateField` and `RawTimeField` in a list: scrolled out of sight while typing, they keep the focus, the keyboard and
  what is typed.
- `RawSideSheetRoute` and `RawBottomSheetRoute`: a sheet that Back or the app closes while a finger holds it goes. It
  came back and covered the page, with no way to close it, or a fast finger closed the page below as well. A route that
  opens over a held sheet or a pulled picture (`RawImageViewerRoute`) stays; the finger closed it.
- `RawPopover`, and with it every menu, select and hover card: it goes when its button gets hidden, on another tab of
  the app or behind a `Visibility`. It stayed over the app for good, and with `consumeOutsideTaps` it took every tap.
- On Android, a swipe back closes an open menu, popover, select, combobox or tag input list, and the page stays. The
  swipe starts with a press at the side of the screen, which closed the menu, and the page went after it, or the app. A
  menu closes at the same moment as before.
- `RawCombobox` and `RawTagInput`: Back closes what stands in the place of the list too, the words of `emptyBuilder` or
  of a search under way. It closed the page.
- In a list with a `PageStorageKey`, what scrolls inside starts at its own place, not where that list stands. A list in
  a `RawPopover` or a `RawSelect` opened far down. `RawPicker` showed another row than its value, and `RawCarousel`
  started at its last slide. So did a scrolling `RawTabBar`, a `RawTabBarView`, a `RawCodeBlock` and a `RawBoard`. Under
  a `RawCombobox` or a `RawTagInput` whose first options can't be chosen, those were out of sight. A `RawCarousel` with
  such a key of its own comes back to its slide, and its details and its controller say so.
- Alt, Control or Cmd with an arrow or a letter goes on to the app and the browser: Alt and the left arrow go back while
  `RawSlider`, `RawRangeSlider`, `RawRating`, `RawDialPicker`, `RawRulerPicker`, `RawSplitView`, `RawPicker`,
  `RawNumberField`, `RawCalendarDatePicker`, a part of a color picker, a chart, `RawPartsMeter`, `RawTree`,
  `RawCarousel`, `RawSwipeActions`, `RawTagInput`, `RawDataTable`, `RawSlideToConfirm` or an open list of `RawSelect`
  has the focus. They took the arrow, and a wheel Cmd+K for the letter K. So did `RawMenuBar`, `RawScrollArea`, and the
  bar and the rail of `RawAdaptiveShell`.
- `RawContextMenu` and `RawPopover` (a hover card too): the arrow keys move the caret of a text field in the area of the
  menu or in the anchor, and what is round it hears them. They moved nothing, also while the menu was closed.
- `RawTree`: the arrows, Home, End and the space bar are a text field's own where one in a row has the focus (a file's
  new name). They moved through the rows, closed one or selected it.

## 3.17.0

### Added

- `RawAdaptiveShell.resizeToAvoidBottomInset`: the shell's body stands over the on-screen keyboard, as with Material's
  `Scaffold`, for a design system whose shell is the page's frame.

### Changed

- `RawSlideToConfirm`: a press on the track beside the knob is answered. The knob looks pressed for a moment and moves a
  little along the track and back, to show where to take hold. Nothing is confirmed. A mouse shows the click cursor
  there.
- Counts of 1,000 or more are grouped: a `RawCounter` with no `format` shows 1284 as 1,284, and as ١٬٢٨٤ in Arabic
  (`RawWidgetsLocalizations.formatDecimal`). Give it a `format` for a number that isn't a count: a year, a code, an ID.

### Fixed

- `RawSlideToConfirm`: the mouse cursor is a closed hand from the press to the release, also where the mouse runs ahead
  of the knob. It closed only in the middle of the drag.
- `RawOtpField` takes a code typed or pasted in another script's digits (٤٢٧٥); they were dropped. The app gets the code
  as 0 to 9, and the boxes show the reader's digits.
- `RawRating`: the number keys work in another script's digits too (٢ sets two).
- `RawPicker`: a typed digit finds its row in whichever script the row and the digit are.
- A page over `RawAdaptiveShell`'s bar hears how much of the on-screen keyboard reaches into it, not how high the
  keyboard is: a page that made that room stood the bar's height too high. A page that took the bar's height off itself
  takes it off twice until it stops. A page under the bar (`extendBody`) hears of no bar while the keyboard covers it.

## 3.16.0

### Added

- `RawSlideToConfirm` and `RawHoldToConfirm`: a step that should not happen by accident. The knob goes with the finger
  and back when let go too early; the button fills while it is held. `onConfirm` may return a future: working, then done,
  or back again where it fails. Who can't drag presses the knob and then the end; the arrow keys move the knob, and Enter
  or Space confirms at the end.
- `RawMentions` and `RawMentionsController`: people after @ and commands after / in any text field. A list at the line
  finds them, a `Future` too, and what is chosen is one piece of the text, which the controller gives with its place.
  `RawMentions.placeOf` tells the list's surface where the sign is, for a tail that points there.
- `RawEnterToSend`: Enter on a computer's keyboard sends what is written and Shift+Enter starts a line, or the other way
  round for long texts. A phone's own keyboard starts a line.
- `RawImageViewerRoute` and `RawThumbnail`: a picture opens out of its small one and goes back into it, to turn, zoom
  and pull away. Pictures come as an `ImageProvider` or from a builder, and only the neighbours are loaded.
- `RawBoard`: columns of cards that move with a mouse, a finger, the keyboard or a screen reader. The app holds the
  lists and may refuse a move; long columns are built as they come into view. In a design system on a grid the cards
  move in whole steps (`moveStep`).
- `RawTextField.suggestion`: how the text could go on, in grey after the caret. Tab takes it, Option or Ctrl with the
  arrow key takes a word, Escape hides it. `RawTextFieldDetails.suggested` gives the words to a caret that covers a
  letter.
- `RawDataTable.detailBuilder`: rows that open, what is inside below them over the whole width.
  `RawDataTableController` keeps which are open through sorting and pages. Where the columns scroll sideways,
  `RawDataTable.viewportWidth` keeps what is inside in view.
- `RawPartsMeter`: a meter whose value has several parts, each picked by a pointer, a tap or the arrow keys.
- The words of these in the 30 languages.
- `RawPopover.closeMotion`: a menu, a popover or a select's list can close on a motion of its own, as a dialog and a
  sheet do. `RawSelectPopover` and `RawContextMenu` take it too. Null, as before, closes on `motion`.
- `RawContextMenu.consumeOutsideTaps`: the tap that closes the menu goes no further, neither to what is beside it nor
  to the region it belongs to. Off unless given.
- `RawBottomSheetRoute.coversNavigationBar` and the same on `RawBottomSheetPage`: the sheet stands on the screen's
  foot, over the shell's navigation bar. Off unless given: it stands on the bar.
- `RawDrawAhead`: draws the pieces a design system gives it once, too faint to be seen, soon after the app's first
  picture stands. On the web a blur or a shadow costs a pause when it is first drawn; with this it doesn't fall into
  the first swipe.
- `RawChart.yLabelsAtEnd`: the room for the figures (`yLabelGutter`) is at the reading end of the plot. Off unless
  given: at the reading start.
- `RawWidgetsLocalizations.showSidebarTooltip` and `hideSidebarTooltip`: the names of the button that brings in the
  list at the side of a wide window and puts it away, in the 30 languages.

### Fixed

- A `RawButton` built with a `focusNode` that has the focus already shows it.
- A `RawButton` with no role and no `onPressed` offers a screen reader no press.
- `RawChart`, `RawPieChart` and `RawHeatmap` tell the app after the frame that the picked point is gone. An app that
  called `setState` there got an error.
- `RawListDetail`: where the app clears the choice, a narrow layout's page closes by its route's own movement, still
  showing its item. It was gone at once, with an empty frame before the list.

## 3.15.0

### Added

- `RawSwap`, `RawAnimatedRows`, `RawCounter`, `RawArrivingText`, `RawFollowEnd`, `RawWorkMark`, `RawCodeBlock` and
  `RawSoundBars`: the behaviour of eight small parts for what changes in front of the reader, for a design system to
  draw. A piece that changes where it stands, rows that come, go and move over, a number that rolls, text that comes in
  pieces without moving what is there, a list that stays at its newest row until the reader scrolls away, a mark for
  work in six states, lines of code with what was added and removed, and a recording drawn as bars. Each can be turned
  round half way, and changes at once under Reduce Motion. The digits of a number can change one after the other
  (`RawCounter.stagger`), and a number with units stands in the order of a sentence in the reader's direction.
  A long answer can be read from its start (`RawFollowEnd.keepInView`), and the way back can stand at a side
  (`RawFollowEnd.alignment`). Code lines wider than their block scroll by the arrow keys.
- Their words in the 30 languages: `RawWidgetsLocalizations.workStateLabel`, `followEndLabel`, `newCountLabel`,
  `copiedLabel`, `codeLineAddedLabel`, `codeLineRemovedLabel`, `voiceMessageLabel`, `recordingLabel` and
  `playbackPositionLabel`. An app's own words override them; words of an app's own that extend `RawWidgetsLocalizations`
  say these in English until it translates them.
- `avatarGroupStep` says how far apart the avatars of a group stand: as far as the design overlaps them, and further
  where one would cover the initials beside it. One distance for the whole row, at any text size.

## 3.14.0

### Added

- `RawAboveKeyboard`: its child stands above the on-screen keyboard and moves with it, for a dialog's, a panel's or a
  palette's route of your own. Inside it `MediaQuery` tells of no keyboard, so nothing makes room for it twice.
- `RawScrollingBody`: the inside of a dialog, a sheet or a popover, with a `top`, a `child` that scrolls and a
  `bottom`. Where less than `minChildHeight` is left for the child (a phone on its side with its keyboard up, very
  large text), all three scroll together, so that a field is never squeezed away between the title and the buttons. It
  is one tree in both arrangements: the field keeps its focus, its text and its caret, and comes into view with its
  label.
- `RawAlertDialog.minContentHeight`: the least height the title and the content must have to scroll by themselves; with
  less, the actions scroll with them. It is 0 unless given, and the actions stand as before.
- `RawSteadyAlign`: a child stands where its `alignment` puts it as it opens, and its top stays there while its height
  changes, for a palette's route of your own.
- `rawFocusInView`: a `requestFocusCallback` for an app's `FocusTraversalPolicy` that scrolls to the control Tab goes
  to, whichever way that is. Flutter's own scrolls only the way the key goes, so after a turn of the wheel the focus
  could go to a control above the view and stay out of sight. A control it scrolls to stands 12 px from the edge of the
  view, so its focus ring is whole.

### Fixed

- `showRawCommandPalette` stands above the on-screen keyboard, its list giving up the height. The last commands were
  behind the keyboard.
- A popover, menu or select list whose anchor is behind the on-screen keyboard is at most as tall as the room over it.
  It was given more, and part of it was behind the keyboard.
- A side sheet (`RawSideSheetRoute`) stands on the on-screen keyboard while it is up, or on the shell's bar if that is
  higher, and its panel hears of no keyboard, as a bottom sheet's. Its lower part was behind the keyboard.
- The field of `showRawCommandPalette` stays where it opened as the list gets shorter. The panel was placed by its
  middle, so the line being typed moved down.
- The parts with a traversal group of their own (a calendar, a date field, a table, a tree, a toolbar, a radio group)
  hand on the `requestFocusCallback` of the group round them. Tab out of one used Flutter's own.

## 3.13.0

### Added

- `RawPressReach` and `RawPressReachScope`: how far a press may slide off a `RawButton` before it is let go, set by a
  design system for its tree and by a part on `RawButton.reach`. `RawPressReach.fromDown` counts from where the press
  came down and does not bring it back, as before: `RawPressReach.fallback`, 18 points, is what a design system that
  sets none keeps. `RawPressReach.beyondEdge` lets it go past the edge of the box that takes the taps and presses it
  again when the pointer comes back, a mouse by a figure of its own, as iOS's buttons keep a finger's press to some 70
  points past their edge and a desktop's controls track the mouse by their bounds. In a scroll view that can take the
  pointer, and under a pull that takes it (a sheet's), the press is let go where they take it, whatever the reach.
- `RawToolbarOverflow.squeezesLast`: false lets a control that is too wide for the line even alone fold too, for a
  design system that offers what has folded outside the line. By default it stays, squeezed into the line, as before.

## 3.12.0

### Added

- `RawBesideOrUnder`: a row's words with what the row ends in, a value, a tag or a control. The end stands beside the
  words while their longest word has room beside it, and else under them, where it may take the whole width: a long
  e-mail address on a phone neither runs off its row nor breaks the row's title.
- `RawWholeLetters`: a label that ends in an ellipsis keeps the feet of its letters. Flutter clips a text cut short to
  its lines, and a line set lower than the font's letters, as a control's is, took the feet of a g or a y with it. The
  label keeps its size and its place, and one that fits is drawn as it was.

### Fixed

- A label cut short in a `RawCapCenter` keeps the feet of its letters as well.

## 3.11.0

### Added

- `RawToolbarOverflow.priorityOf`: a rank for each child, so that a toolbar folds by rank rather than from its end, as
  iOS's bar buttons fold by their visibility priority and Fluent 2's toolbar by its items' priority. The lowest rank
  folds first, wherever it stands, and of two of the same rank the later one; what stays keeps its order, and the
  keyboard and a screen reader go through it in that order. A separator stands while a control stands on both sides of it.
  Without `priorityOf` a toolbar folds as before.
- An overflow control of no size takes no room in a `RawToolbarOverflow`, nor the spacing before it, for a design
  system that offers what has folded outside the line (iOS's bottom toolbar has its More apart from the buttons' glass).
- `RawPopover.holdsBack` and `RawPopover.loopsFocus`: false leaves the system's back to the page while the surface is
  open, and lets Tab go on into the page at its ends, for a surface beside which the page is used on, such as a sheet
  over its foot. `RawPopover.blockSemantics` may now change while it is open.

### Fixed

- A control of a `RawToolbarOverflow` that folds while it has the focus hands the focus to the overflow control. The
  focus was lost.
- A `RawButton` in a scroll view lets its press go where the scroll view takes the finger, by the touch slop in
  `MediaQuery`'s gesture settings (8 on most Android phones). It looked pressed until the finger had gone 18, while the
  list was already moving.

## 3.10.1

### Fixed

- `RawAdaptiveShell`: as the bar leaves or comes back, the page under it is laid out once, not in every frame of the
  bar's spring, so a page pushed on a phone slides in more smoothly. The page takes the bar's room as soon as the bar
  starts to leave, and gives it back once the bar is in. What stands at the page's foot in a `RawToasterKeepClear` (a
  row of buttons, a floating button) rides on the bar, as before; a floating button outside one goes behind it.
- `RawCornerBorder`: a bevelled, notched or stepped corner is made of straight lines, the same outline as before. A web
  build without WebAssembly drew the curves it was made of anew in every frame of a scroll.

## 3.10.0

### Added

- `RawListRow`: a list's row that presses, with a control of its own on it (a menu button at its end, a switch). The row
  is as wide as the list, so its hover, press, focus and selection run to the end, under the control. A press on the
  control doesn't press the row, and a screen reader and the Tab key reach the row, then the control.

## 3.9.1

### Fixed

- `RawChart` stays inside its plot when its x axis changes kind, for example from days to names as a chart gets
  narrower. For a moment, the areas were drawn up to seven times too wide, over what stood beside the chart.
- On a 12-hour clock, Up on the hour of a `RawTimeField` goes from 11 AM to 12 PM, and Down from 12 PM to 11 AM, as on a
  Mac. It stayed in the same half of the day, so Up from 11 AM was midnight. A screen reader's steps do the same.

## 3.9.0

### Added

- `RawWidgetsLocalizations.showMenuForLabel(name)`: the label of a button that opens the menu of one thing among several
  ("Show menu for Report.pdf"), in the 30 languages. A class that implements `RawWidgetsLocalizations`, rather than
  extending `DefaultRawWidgetsLocalizations`, must add it.

### Fixed

- `RawTextField` takes its taps, long presses and drags from the platform it presents (`RawPlatformScope`), as its
  caret, handles and menu already did. An iPhone shown on a Mac now puts the caret at a word's edge when tapped, and a
  Mac shown on an iPhone selects as a Mac does. The gesture code is copied from Flutter 3.47 (BSD-3, in
  THIRD_PARTY_NOTICES).
- `RawTextMagnifier` and `RawTextField.defaultMagnifierConfiguration` follow the field's platform too, so an iPhone
  shown on a Mac has the magnifier as a finger drags the caret.
- `RawAdaptiveShell` takes no focus as it opens, so the first Tab goes in reading order from the top: into the
  navigation first, unless it is a bar below the page. The first Tab went into the page, and a shell shown inside a page
  took that page's focus. A control with `autofocus` and a page pushed later still take the focus.
- F6 moves between `RawAdaptiveShell`'s panes once the focus is in the shell.
- Tab goes down `RawAdaptiveShell`'s sidebar in reading order. A button under the brand, set in from the destinations,
  came after them.
- `RawTour` scrolls to a step's target only when the target or its card is cut off. It scrolled every step to the
  middle.
- On the web, `RawContextMenu`'s "Show menu" button names what it is for to a screen reader ("Show menu for
  Report.pdf"): by `regionLabel`, else the region's own words. It said "Show menu" on every row of a list.
- `RawPopover` picks its side from a surface's full size while the surface grows open (a `SizeTransition`, an `Align`
  height factor, an `AnimatedSize`), and keeps that side until it closes. Near the bottom of the window, a hover card or
  a calendar opened below its anchor, then jumped above.

## 3.8.1

- `RawButton` has `WidgetState.focused` in its states only while it holds the focus itself, not while a control inside
  it does (a row's menu key), so a row and its key never both draw a ring. Given no `focusNode`, it keeps one of its
  own.

## 3.8.0

### Added

- `RawPopover.stayOpenWhile(context, future)`: a route a widget in a popover pushes and waits on (a select's list or
  sheet, a picker) covers the popover rather than closing it, and the popover is there again, focus and all, as the
  route goes. A popover opened from inside another keeps that one open with it. Until the future completes, only the
  surface's own close (`RawPopoverInfo.close`) closes the popover.
- `RawPopoverTapRegion`: puts an overlay a widget in a popover shows outside the surface (an `OverlayPortal`'s child)
  in the popover's tap region group, so a pick in it doesn't close the popover. `RawPopoverTapRegion.groupIdOf` gives
  the group, for an overlay built where the popover can't be found.

### Fixed

- A pick in the list of a `RawCombobox` or a `RawTagInput` in a `RawPopover` (a filter popover's multi-select or
  tags) closed the popover. Their lists are in the popover's group now.
- In a `RawPopover`, a `RawTextField`'s selection menu (Cut, Copy, Paste) closed the popover when pressed.
- A `RawSelect` whose list is a route (`RawSelectPresentation.route`, a phone's sheet) in a `RawPopover`: a press on
  its field was taken for a press outside the popover, and its route closed the popover, the select with it. The
  popover stays open under the route now, and the choice holds.
- A read-only `RawTextField` with `onTap` (a select's or a date's value) takes a screen reader's tap: the field takes
  the focus and `onTap` runs, as for a tap on it. It had only the focus action, so a reader opened it by tapping at
  its place.

## 3.7.0

### Added

- `upperCaseFor(text, locale)`: words in capitals, right for the language. Turkish and Azerbaijani `i` keeps its dot
  (`İ`), and Greek capitals drop their accents and keep a diaeresis (`Κράτηση` is `ΚΡΑΤΗΣΗ`); anything else is as
  `toUpperCase()` gives it. Design systems print their legends in capitals with it.
- `formatFileSize(bytes)`: a file's size in the app's language, with its units, digits, decimal sign and space
  (`1.5 MB`, German's `1,5 MB`, French's `1,5 Mo`, Arabic's `١٫٥ م.ب`), from Unicode CLDR for the 30 languages. A
  kilobyte is 1000 bytes, or 1024 with `binary: true`. It reads from any `RawWidgetsLocalizations`
  (`RawFileSizeFormatting`); an app's own words that don't extend `DefaultRawWidgetsLocalizations` keep compiling and
  get English units with their own digits.
- `RawWebSemanticsActions`: gives a screen reader on the web the custom actions it would otherwise not have, each as a
  button of its own after (or before) what they act on. Flutter's web engine offers no custom semantics actions. Put
  it round a `Semantics` of your own that has some; ui_core's parts hold one already. Anywhere else it is its child.
- `RawPressableHeading`: a heading that is a control (a section that folds, a table's sortable column). It is one node on
  a phone and a desktop, and a heading round a button on the web, where one node can't be both. `RawDisclosure` and
  `RawDataTable` hold one already.
- `rawLoadFonts`: loads a design system's font files by hand, each for itself. One that can't be loaded is tried three
  times, then reported to `FlutterError` by name, and the future still completes, so an app that waits for it before
  `runApp` starts in the fallback font.
- `RawWidgetsLocalizations.errorLabel`: what a screen reader says of something that has failed ("Error", "Fehler",
  "エラー"), in all 30 languages.
- `RawChatMessage.semanticLabel`: the whole sentence a screen reader hears, in place of the one made from the sender,
  the text, the time and the status.

### Fixed

- `RawChatMessage`: a screen reader on the web had no way to send a failed message again. The message's retry button is
  now a button of its own inside the message on every platform, named and focused as drawn, in place of the "Try again"
  custom action: the `RawButton` given `details.retry`, or any other button named `retryButtonLabel`. A builder that
  draws neither keeps the action, and has a button on the web. A test that finds the custom action has to find the
  button instead.
- On the web, `RawSwipeActions`' actions, a chart's "Show data table" and `RawRefreshIndicator`'s refresh are buttons
  for a screen reader: they were custom actions alone, which the web doesn't offer.
- On the web, `RawDisclosure`'s header with `heading`, as in an accordion, and `RawDataTable`'s sortable columns are
  buttons inside headings. Each was a bare heading: a screen reader didn't hear that it could be pressed or whether it
  was open, and its own press did nothing. Elsewhere they are one node, as before.
- On the web, `RawCalendarDatePicker`'s days are a group named by the month. They were the page's banner.
- On the web with a screen reader on, moving between the parts of a `RawDateField` or `RawTimeField` threw an uncaught
  error each time.
- `RawNumberField`: its step buttons show a hand, as a `RawButton` does, where no `mouseCursor` is given. One at its
  limit or turned off shows what is under it, as before.
- `RawButton` with a `semanticLabel`: words its visible box draws that are that label again are read once also when they
  are drawn in capitals or stand in a `RawTapTargetPadding` inside the box. They were read twice.

## 3.6.0

Fixes from building design systems on 3.5, with the two small additions they need. Nothing breaks.

### Added

- `RawPopover.blockSemantics` and `RawContextMenu.blockSemantics`: whether a screen reader can reach the page while
  the popup is open. See the first fix below.
- `RawOtpSlot.hovered`: whether a mouse pointer is over the code field, so a design system paints its hover without a
  `MouseRegion` of its own.

### Fixed

- Screen readers: an open menu (a `RawMenu`, a `RawContextMenu`, a menu bar's menu, a select's list) and a popover
  that takes the focus now hide the page behind them, as Material's menus and UIKit's popovers do, on Android, iOS,
  desktop and the web. Before, VoiceOver and TalkBack could walk off the menu onto the page under it. The page comes
  back as soon as the popup starts to close. Hover cards and popovers that leave the focus where it is still leave the
  page in reach, and a submenu leaves its menu in reach. `blockSemantics: false` keeps the old behaviour; `true`
  hides the page for any popover.
- `RawButton`'s press now shows at once under a scroll view that cannot scroll: a toolbar whose items fit, a page
  that fits the screen, `NeverScrollableScrollPhysics`. It still waits a moment (`kPressTimeout`) where a scroll
  view round it could take the drag, so a fling through a list lights no row.
- `RawTagInput`: each tag is one node for a screen reader. Before, a blank focusable node round each tag made
  VoiceOver stop on nothing before every tag.
- `RawButton` and `RawContextMenu`, merging what they hold (the default), now form one semantics node. Before, a
  second node merged into it never took Flutter's hidden flag, so a row scrolled out of a list (a combobox's options,
  a menu, a command palette) still read as on screen to anything that walks the whole semantics tree, such as
  `find.semantics` or an accessibility check in a test. What Flutter sends to the platform was right and is the same.
- `RawBottomSheetDragHandle`: a drag that starts on the handle moves the sheet from the first move. Before, the
  sheet waited for the touch slop and then jumped about 20 points. A short press with a little movement is still a
  press. On the web a screen reader hears the sheet's size ("50%") rather than a bare counter.
- `RawContextMenu` on the web: a screen reader can open the menu (a "Show menu" button the size of the region, under
  the region's own controls, or the region's own tap when `mergeSemantics` is true). A test finds that button by
  `RawContextMenu.readerButtonIdentifier`, the same in every language. A right click outside an open menu closes it
  without also opening the browser's own menu.
- `RawRangeSlider`: turning it off while a finger rests on a thumb no longer throws "setState() called during
  build". Turned off, its thumbs resolve a `WidgetStateMouseCursor` as disabled, as `RawSlider`'s do. In a row
  taller than a thumb, the thumbs sit centred on the track.
- `RawCalendarDatePicker`: Tab reaches the month's arrows before the days, as in Material's date picker.
- `RawWidgetsLocalizations.carouselSlideLabel` and `RawCarousel.slideLabel` now say plainly that the index counts
  from 0: pass the index, not `index + 1`.
- With a screen reader on, a list that changed while a dialog covered it could throw inside Flutter
  (flutter/flutter#195316) when a button in a `RawTapTargetPadding` just past the list's end was built again. The
  reader missed that frame's update: it read the open dialog as it was until something else changed. Each
  `RawTapTargetPadding` now has Flutter work out its control's place again when it is built while a screen reader is
  on; what the reader hears is the same, and nothing else is laid out again. Every release had this fault. The
  work-round goes once the least Flutter has flutter/flutter#192724.

## 3.5.0

New parts for a design system to build on: a checkbox group, a toolbar, a guided tour, a day and a time in one field
and one picker, ruler and dial pickers, stats, chat messages, a heatmap and a gauge. Charts run down the page, scatter
and let a tap through, and an accordion answers the arrow keys. Nothing breaks.

### Added

- `RawAccordion`: the arrows, Home and End move the focus between its headers, as WAI-ARIA's accordion pattern
  does: Down and Up (`orientation`, Right and Left along a row, mirrored right to left), round the ends (`loop`),
  Home and End (`homeAndEnd`), past a header turned off; `shortcuts` changes the key bindings, `const {}` turns
  them off. Each header stays a tab stop, and a key pressed inside an open region is that region's. Every
  `RawDisclosure` under it joins, one that keeps its own state too, so a design system's disclosures in a group get
  the arrows from a `RawAccordion` round them. Each move is a `RawRovingFocusIntent` an `Actions` round the
  accordion overrides.
- `RawRebuildWhenSystemFontsChangeMixin`: mixed into a design system's theme scope (an `InheritedTheme`, any
  `InheritedWidget`), what reads the theme builds again when a font arrives and everything under it lays out again, so
  every part that measures its words takes their width in that font. One line on the theme instead of a listener in each
  part; once for each change of the fonts and nothing between. The widgets' counterpart of Flutter's
  `RelayoutWhenSystemFontsChangeMixin`.
- `RawDisclosure.headingLevel`: the header's level as a heading (1 to 6), as the page's outline places it; on the
  web, the `<h3>` round each header's button.
- `RawCheckboxGroup`: a set of checkboxes over options, any number checked, controlled or not, with a parent
  ("Select all") that is checked, unchecked or mixed and checks or unchecks every enabled option
  (`RawCheckboxGroupDetails.allChecked`, `onAllChanged`). Its fieldset is the design system's
  `RawInputDecorator` round it: the legend names the group, its help and error are the group's, and each checkbox
  keeps its own node. `RawCheckboxGroupDetails.isError` is the field's error for a fieldset that marks every box.
- `RawToolbar`: one tab stop over the controls in it, whatever they are, entered on the one last focused; the
  arrows, Home and End between them (WAI-ARIA's toolbar pattern), along a row or down a column, mirrored right to
  left. A text field keeps its arrows, and a `RawSegmentedButton` or any `RawRovingFocusGroup` in it hands an
  arrow past its ends, and Home and End, on to the toolbar. A screen reader hears a named group.
- `RawToolbarOverflow`: lays a toolbar's controls in a line while they fit and folds the last into the control
  `overflowBuilder` builds (a "More" that opens a menu of them), as Fluent 2's toolbar does; measured, so labels
  fold as the text grows; a separator never ends the line; right to left the overflow control stands at the left. Each
  control is told the room the line has, so a button with a widest width of its own does not wrap where its label fits.
- `RawTour`: a guided walk over a screen. Each `RawTourStep` points at a widget's `GlobalKey` (or none, for a card in
  the middle); the screen dims but for a spotlight round the target (`RawTourBarrier`, or `barrierBuilder`) and the
  card goes beside it on the step's `RawPopoverPlacement` side, flipped when its side lacks room, held inside the
  screen's margin, aligned from the reading start. `step` and `onStepChanged` drive it; `RawTourDetails` gives the
  card "Step 2 of 5", `next` (finishes on the last step), `back`, `skip`, the target's rect and the side used. The
  target is scrolled into view and followed through scrolls and resizes; steps glide, at once under Reduce Motion.
  Focus moves into the card (its first control, or one marked `autofocus`; the control that moved the tour on keeps
  it) and stays there, Escape skips, focus returns where it was; each step is announced and
  the screen behind is hidden from a screen reader. The barrier holds pointers unless the step's target is
  `targetInteractive`. `RawTourBarrier` cuts its spotlight on every renderer, the web's included.
- `RawDateTimeField`: a `RawDateField` and a `RawTimeField` in one frame and one value, sent once both are complete;
  each part keeps what was typed while the other is empty. The frame is focused while either part has the focus and in
  error out of range or inside a field in error. Where the two do not fit side by side (a narrow screen, 200% text) the
  time moves under the day, `runSpacing` apart, and a day wider than the field breaks after one of its separators as a
  `RawDateField` does ("12 /", "14 /", "2026"), in reading and focus order, right to left too.
- `RawDateTimePicker`: a day and a time in one surface with one commit, a popup's content. The builder lays out a
  `RawCalendarDatePicker` over `RawDateTimePickerDetails.calendar` and a `RawTimeField` on its `time`; both change
  a draft, `commit` sends it as one `DateTime` (null until complete; give it to the time field's
  `onEditingComplete` so Enter commits), `cancel` and Escape drop it.
- `RawRulerPicker`: a value picked on a scale of ticks that scrolls under a fixed indicator (a weight, an age, a tempo).
  A drag moves the scale, a fling coasts on and settles on a step, a mouse wheel or a trackpad moves it, each step
  crossed plays `RawHaptics.selectionChanged`. The values grow towards the reading end (mirrored right to left) or
  upwards. The keyboard and the screen reader work it as a slider (`RawValueHandle`): the arrows a step, Page Up and
  Page Down a major step, Home and End the ends, the value written by `format`. A key's change glides the scale there,
  without overshoot under Reduce Motion. `tickBuilder` draws each tick in view from `RawRulerTickDetails` (`isMajor`,
  `label`, `distance` from the indicator); `builder` frames the scale.
- `RawDialPicker`: the same picking round an arc (a thermostat, a volume knob). A press or a drag points the value at
  the pointer's angle and holds the nearer end past the arc; `RawDialDetails` gives the angles, `angleOf`,
  `valueAngle` and ticks as a `RawGauge`'s.
- `RawStat`: a figure with its name and how it moved. The builder draws it from `RawStatDetails`: the change without
  a sign and its `RawStatTrend`, `signedChange` ("+12%", "−3%", set in a left-to-right isolate so the sign leads in a
  right-to-left line too), and the `RawStatSentiment` its colour follows (`increaseIsPositive: false` where less is
  better). A screen reader hears one node: the name, then the figure, the move in words and what it is measured against
  ("Revenue, $12,400, up 12%, vs last month"). `RawStat.changeOf` writes the change between two numbers, as a share or
  a difference, in the reader's digits.
- `RawStat.valueParts` (`RawStatValuePart`, `.unit`): the figure as runs of figures and units ("15h 45m") so units
  can be set smaller on its baseline; the screen reader still hears `value`. `RawStat.footnote`, `history` and
  `historySummary`: a footnote line and the values of a micro chart. The chart is a picture; a screen reader hears its
  one-phrase summary and the footnote after the comparison.
- `RawStatValue`: the drawn figure, whose baseline becomes the stat's, so a `Row` of stats aligned by baseline lines
  up the figures where a name wraps. `fit` shrinks a figure too long for its tile (as `FittedBox` with
  `BoxFit.scaleDown`) and the baseline the stat reports with it; `alignment` places a fitted figure in its room, at the
  reading start by default.
- `RawChatMessage`: one chat message, incoming at the reading start or outgoing at the end. The builder draws it from
  `RawChatMessageDetails`: its `RawChatRunPosition` in a run of one sender's messages, its `RawChatStatus` (sending,
  sent, delivered, read, failed) in words, its time on the reader's clock and a retry for a failed one. A screen
  reader hears one sentence ("You, See you at six, 9:41 AM, Read") and finds "Try again" on a failed message.
  `RawChatMessage.runPositionsOf` and `breaksOf` work out the runs and the time headings from a list of messages.
- `RawPartWords`: a chat message's statuses and "You", a stat's "up 12%", "down 3%" and "no change", and a guided
  tour's "Step 2 of 5", "Next" and "Skip", in the 30 languages. `DefaultRawWidgetsLocalizations` holds them, as it
  holds `RawPickerWords`'.
- `RawHeatmap`: a grid of values shown as colour (hours by weekdays, a contribution calendar). The builder paints the
  cells from `RawHeatmapDetails` (`cellRect` in reading order, `fractionOf` for the colour scale, `valueAt`, the
  picked cell). A mouse shows the cell under it, a tap holds one, a finger scrubs a row; the arrows move a cell at a
  time past cells with no value, Home and End go to the row's ends (with Control, the grid's), Escape lets go. A
  screen reader hears the data in a sentence or the picked cell ("Mon, 9 AM: 4"), steps through the cells and is
  offered the data table, which `RawHeatmap.seriesOf` feeds.
- `RawGauge`: a `RawMeter` on an arc. `RawGaugeDetails` adds the arc's `startAngle` and `sweepAngle`, `angleOf`,
  `valueAngle`, ticks at their angles and the reading written by `valueFormat`, which a screen reader hears. Right to
  left the arc runs from the right (`matchTextDirection`).
- `RawChart.picking`: `RawChartPicking.nearest` makes a scatter. A pointer picks the nearest point in both directions,
  Up and Down go to the next and the previous series at its point nearest along x, and the x scale is rounded out so
  no point sits on the plot's edge. `RawChartPicking.alongX`, the default, is how a chart picked before.
- `RawChart.direction`: `Axis.vertical` runs x down the chart, top to bottom, and the values across from the reading
  start (bars as rows; mirrored right to left). Picking goes by the pointer's height, a vertical drag scrubs, Up and
  Down step the points (Home and End to the ends), Left and Right move to the series greater and less, and the readout
  and what a screen reader hears are as across. `RawChartDetails.direction` tells a builder; `positionOf` and the scales
  follow it. `Axis.horizontal` stays the default.
- `RawChart`, `RawPieChart` and `RawHeatmap` take `interaction` (`RawChartInteraction`, as `RawSliderInteraction`
  for a slider): `tapAndDrag`, the default and the behaviour so far, keeps taps and drags with the chart; `dragOnly`
  lets a tap or a click go on to what holds the chart (a card that opens on a tap) and keeps a drag's scrub;
  `tapOnly` picks and holds on a tap and lets a drag go on (a list that scrolls past a chart of rows, a page that
  swipes); `hoverOnly` lets both go on. A mouse's hover, the keyboard and a screen reader pick in each. `RawGauge`
  takes no pointer, so a tap on it already reaches its card.
- `RawContextMenu.mergeSemantics`: the region and its child are heard as one node, the child's words with the menu's
  "Show menu" and long press (a message, a file's tile). `RawContextMenu.regionLabel` names the region for a child of
  several controls. Without either, a child with its own node (a chat bubble) left "Show menu" on an unnamed node.
- `RawAdaptiveShell.extendBody` (both constructors): the body runs under the navigation (the bar, the header, the rail
  or the sidebar) instead of beside it, for navigation that floats over the page, as Material's `Scaffold.extendBody`
  and `extendBodyBehindAppBar` do. The body takes the whole shell and its `MediaQuery` padding on the navigation's side
  is the navigation's extent (the bar's height as much as shows while it springs away, the header's height, the rail's
  width on the reading start) or the safe inset when that is more, so a list scrolls its ends clear of the navigation.
  The body keeps its state as the option changes; a screen reader meets the navigation and the body in the same order.
  Defaults to false.
- `RawTextField.cursorOffset` (and `RawTextFormField`'s): where the caret is drawn from where the text puts it, passed
  to `EditableText.cursorOffset`. Null keeps the platform's: two device pixels to the left on iOS and macOS, as
  Material's and Cupertino's fields hard-code it, none elsewhere. A design system that keeps its caret on whole pixels
  gives `Offset.zero`.
- `RawTextMagnifier.filterQuality`: how the lens samples the text it enlarges. Flutter's `RawMagnifier` hard-codes
  `FilterQuality.high`, which smooths; `FilterQuality.none` keeps each pixel a sharp square, for a pixel-art lens. At
  any other quality the lens is ui_core's own, built as `RawMagnifier` is (the same spot, scale, shape, border and
  shadows). Defaults to `FilterQuality.high`, where the lens stays Flutter's `RawMagnifier`.
- `RawChartBounds`: keeps a chart inside the box it is given, whatever its size. With the room the chart wants nothing
  changes; with less height its plot gets shorter first, and what still does not fit is cut at the edge with no
  overflow error, down to a box of no size. Every design system here stands its charts in one.
- `RawControlBox.grownHeight`: a control's own height at the reader's text size, taller by what a line of its text
  gains, in whole pixels. Controls grown by the same style stay one height side by side, and large text never meets
  their edges.
- `RawScaleTick.labelStep`: how many ticks apart an axis's labels stand so that none touches the next: every one,
  every second, every third. A chart that leaves out labels one by one thins them unevenly.

### Fixed

- `RawCapCenter` (and so `RawLabel`) reported its child's baseline where the label was laid out, not where it is drawn
  (moved to centre its capitals), so in a `Row` aligned by `CrossAxisAlignment.baseline` a cap-centred label sat off its
  neighbours by the move (18 px for a 14 px label in a 48 px box), and a cap-centred figure in `RawStatValue(fit: true)`
  by the move's unshrunk part. Its baseline and dry baseline are now the label's as drawn. Every
  release since 2.0.0 had this fault.
- `RawDisclosure(maintainState: true)` kept a shut body built but lost its state on every open and shut (a field's
  typed text, a scroll offset): the body sat in a different set of widgets open and shut. It now sits in the same ones,
  offstage and without tickers while shut.
- A one-open accordion that keeps its open section (`collapsible: false`) no longer offers a screen reader
  Collapse on that section's header, which a press would not do.
- `RawChart`, `RawPieChart` and `RawHeatmap` build again when a font arrives, as a `Text` does, so `yLabelGutter` and
  a builder that measures its words take their new widths. On the web, where a font can arrive after the first frame,
  a gutter kept the fallback font's width until the chart's next rebuild.
- What sizes itself to its text (an `IntrinsicWidth` round a menu, a table's column, an `IntrinsicHeight` round a row)
  kept the old font's size when a font arrived after the first frame, and a rebuild didn't cure it: Flutter keeps the
  measure (flutter/flutter#195134). Under a theme with `RawRebuildWhenSystemFontsChangeMixin` it takes the new size.
- A `RawSwipeActions` row standing open kept its place when `actionExtent` changed under it (larger text, a font that
  arrives), so its actions were cut short or left a gap. It now moves with them.
- `RawLitEdge(inside: false)` drew its rim inside the outline on the web (CanvasKit and skwasm), over the part itself:
  the clip that keeps it outside came back without its hole. It is now one even-odd path, cut on every renderer. Every
  release since 2.0.0 had this fault.
- A scatter chart (`RawChartXAxis.linear` with points picked by the nearest) kept a point whose value fell on a round
  number on the very edge of its plot, half its mark outside. Its scales now leave a little room past such an extreme,
  as they already did for the others.
- `RawLinearScale`, and so every chart, threw for values past about 10¹⁹ and for a single value a step of 1 is lost
  in. It now scales, ticks and maps any finite values.
- On a touch screen in a web build, the browser's pointerleave after each lift reaches Flutter as a hover of kind
  touch, and no exit ever follows it. A touched toast stack paused its time for good, a chart picked the point under a
  lifted finger and kept it (`RawChart`, `RawPieChart`, `RawHeatmap`), a rating kept the touched preview, and a command
  palette, a list of options and a menu moved their highlight to the touched row. A touch's hover moves none of them now.
- `RawStatDetails.signedChange` (the change a `RawStat` shows with its sign) put the sign of a change worded in a
  right-to-left language at the left end, after its words. The sign now stands at the right, before the first word; a
  change in figures alone keeps its sign on the left.
- A `RawTabBar` that scrolls sideways (`isScrollable`) takes no scrollbar, as Material's `TabBar`: on a desktop the
  bar of the app's `ScrollBehavior` lay over the labels each time a chosen tab was scrolled into view. A vertical strip
  keeps it.
- `RawToolbar`: the control an arrow, Home or End lands on comes into view where the toolbar scrolls; the focus could go
  to one scrolled out of sight.
- A `RawTabBar` that scrolls (`isScrollable`) opens with its selected tab in view, and a row keeps it there as its
  width changes. Without `scrollInsets` it opened on its first tabs, whichever was selected.
- A row of `RawTabBar` tabs that fill, given only a least width (in a horizontal scroll view), shares it by need:
  evenly, but a tab wider than its even share keeps its own width and the others share what it leaves.
- `RawTour` followed its target only after its own overlay was built or the page scrolled, so when the page moved by
  itself while a step showed (a font or a picture arriving late, a list getting its items) the spotlight and the card
  stayed behind: in Arabic on the web, the fallback font landed after the tour opened and the light stood 35 pt off its
  row. While a step shows, the tour now looks again after every frame that happens anyway; it asks for no frame of its
  own.

## 3.4.0

A field's error reaches the controls inside it, and a control in error says so to a screen reader on its own node.
Nothing breaks.

### Added

- `RawInputDecorator.isErrorOf(context)`: whether the field round a control is in error (its `errorText` or
  `isError`, or a field round that one in error). A form field that wraps a design system's own text field, select,
  checkbox or picker puts that control in its error state, as Material's `TextFormField` hands its error to its
  `TextField`; the message stays the form field's. A control on a `RawButton` (a checkbox, a radio, a select's
  button, an upload's button) passes it as `RawButton.isError`.
- `RawInputDecorator.errorMarksInside`: whether a field's error puts the controls inside it in error too. True by
  default, so a form field still hands its error to the field it wraps. A group whose fields say for themselves which
  of them is wrong (a date's day, month and year boxes; a fieldset of choices) sets it false: the group shows its
  error, and a field inside is in error only by its own.
- `RawCarousel.slidePadding`: room round each slide inside its page, as for a slide's shadow that the page must
  hold. A slow swipe turns once it passes half the slide, not half the page: a design system that kept room round its
  slides inside each one turned only past half the page, so a swipe that turned every other carousel settled back.
  A fling turns as before.

### Fixed

- A control inside a field in error is in error too. `RawTextField`, `RawDateField`, `RawTimeField`, `RawOtpField`,
  `RawInputGroup` and `RawNumberField` add `WidgetState.error` to their states while a `RawInputDecorator` round
  them is in error, so a frame drawn from those states shows the error the field round it prints. A
  `RawInputDecorator` inside one in error is in error too (`RawInputDecoratorDetails.isError`), with no message of
  its own.
- A text field in error says it is invalid on its own node (`SemanticsValidationResult.invalid`; on the web,
  `aria-invalid` on its input), not only on the field's node round it. Where the field's node names a group and the
  text entry stands apart, a screen reader heard the error as a hint but not that the field was invalid. A text past
  `maxLength` is invalid too, as it is drawn, and so is a number field whose text does not read as a number.
- A date or time field inside a field in error carries `WidgetState.error` on its segments and frame and says it is
  invalid; it still says "out of range" only for a date out of range.
- A wheel picker's columns, a slider's and a range slider's thumbs (any `RawValueHandle`), a colour area, a rating and
  a segmented button's items inside a field in error carry `WidgetState.error` in the states they are drawn with,
  and each says it is invalid on its own node. A design system could not mark these nodes itself: ui_core builds
  them round what it draws. A read-only rating stays as it is.
- A `RawInputDecorator` inside another with nothing of its own to say (no label, error or help, not required), as a
  design system's own field round its number field under a form field, adds no node to the semantics tree and lets
  the outer field's words through. An unlabelled one with an error or help of its own hands a number field or a tag
  input's entry the outer field's name, then its own hint and the outer one.

## 3.3.1

Fixed; nothing breaks, and no API is added. Faults in where the pointer's cursor and the keyboard's focus show, most
of them on the web, where the engine turns the semantics tree into the page's own elements.

- A slider, a range slider, a split view's divider, a wheel picker, a rating, a colour area, a date or time field's
  part, a chart and a sheet's drag handle show the cursor they ask for on the web with semantics on. The engine lays
  an `<input type="range">` over each part that says increase and decrease, and a browser draws its own arrow over an
  input, so the grab, resize or click cursor under it never showed. ui_core adds one style rule to the page, once,
  that has those inputs take the cursor of what is under them. A design system's own slider gets it too, from the
  first part on the page that shows a focus through ui_core.
- A calendar's days no longer tell assistive technology they can be focused. The grid is the one stop and lights the
  keyboard's day; the days never take the focus. They said they could, and on the web each became a Tab stop of the
  browser's: past the last stop of the view, or in a popover, Tab landed on a day that nothing focused or highlighted.
  A day's node still says its date, that it is a button and whether it is selected, and still takes a press.
- A calendar highlights the keyboard's day only while the grid itself holds the focus. With the focus on a part inside
  the grid (a header's arrow) the day stayed highlighted, so two parts read focused; now the arrow alone does, as in
  Material's `CalendarDatePicker`. The grid's keys (the arrows, Home, End, Page Up and Page Down, Enter and Space) are
  its own too: pressed on a header's arrow they no longer move a day that is not shown as the keyboard's.
- A carousel and a scroll area show the focus the first Tab brings them. Each made what hears the input
  (`RawFocusShown`) at its first focus, after the key that brought it: on a page where no other part was hearing,
  that Tab went unheard and the slides or the area showed nothing until the next key, and a click's focus could show.
  Both make it as they mount. `RawFocusShown`'s example makes it in `initState`, and says why.
- A rating's and a chart's `WidgetState.focused` (`RawRating`, `RawChart`, `RawPieChart`) is on while their focus
  shows, as every other part's: after a key, not after a pointer's press. They followed the node's focus alone, so a
  focus that came with no key showed: on the web, a click on the page showed the focus of a rating that the browser's
  focus rested on.
- A one-time code (`RawOtpField`) takes the focus a browser or a screen reader gives its node, as a text field does:
  its node has the focus action. On the web the browser's focus rests on the node's own input as a route opens, or
  after a Tab of the browser's; what was typed there stayed in that input and never reached the code.

## 3.3.0

What the design systems need to leave Material: the platform its parts follow, Flutter's widgets' words without
flutter_localizations, a status-bar tap, and a text field frame that lays its hint as `InputDecorator` does. Nothing
breaks.

### Added

- `RawPlatformScope`: the platform ui_core's parts follow below it, as Material's widgets follow `ThemeData.platform`,
  for a preview that draws one platform's screen on another device, or a test. `RawPlatformScope.of` gives the
  device's platform (`defaultTargetPlatform`) where none stands above. Following it: `RawTextField`'s caret, force
  press, screen-reader focus, default handles, default `maxLengthEnforcement`, and its menu hidden by a drag on a
  desktop; `RawTextSelectionMenu`'s layout; the menu's words from `RawWidgetsLocalizations.of` (Apple's on iOS and
  macOS); `RawPageRoute`'s swipe back on iOS; `RawTapTargets.of`'s input, where the targets set none; and
  `RawHaptics.of`'s default long press. A text field's gestures and editing keys, its magnifier and spell check, iOS's
  own menu and shortcut labels stay the device's, as they do under Material.
- `RawWidgetsLocalizations.widgetsDelegate`: Flutter's `WidgetsLocalizations` (a reorderable list's moves, a text
  field's menu, search results, the reading direction) in ui_core's 30 languages, `flutter_localizations`' own
  translations, so an app on `WidgetsApp` needs no `flutter_localizations`. `RawWidgetsLocalizations.delegates` lists
  it with `RawWidgetsLocalizations.delegate`. An app's `GlobalWidgetsLocalizations.delegate` listed first still wins.
  `tool/ui_core_widgets_words.dart` copies the words after a Flutter upgrade.
- `RawStatusBarScrollToTop`: on iOS and macOS a status-bar tap scrolls the screen's primary scroll view to its top, in
  a second on `Curves.easeOutCirc`, as Material's `Scaffold` does, and only for the screen in front (its hit test at
  the window's origin). A design system's screen puts it round its body.
- `RawTextFieldDetails.maxLines`, `RawTextFieldDetails.expands` and `RawTextFieldDetails.style`: the field's lines,
  whether it expands, and the style it draws its text in, for its frame.

### Fixed

- `RawTextFieldHint` lays the hint as `TextField`'s `InputDecorator` does: in the field's text style under the hint's
  own (as `CupertinoTextField` draws its placeholder too), so a hint with no size of its own is the text's size; on as
  many lines as the field shows, cut short with an ellipsis (a hint's own `Text` still decides); and filling the
  height it is let be where the field expands.
- `RawTextField`'s diagnostics name `keyboardAppearance` and a field the user can't select as `TextField`'s do
  (`keyboardAppearance: Brightness.dark`, `selection disabled`).

## 3.2.1

Fixed; nothing breaks.

- A tap anywhere in a `RawTextField`'s builder reaches the field and places the caret, as in Material's
  `InputDecorator`. A `RawInputDecorator`'s label and a `RawInputGroup` in the builder asked for focus instead: a
  focused field lost focus as a mouse went down on the label, and on a desktop or the web the tap selected all the
  text. A `RawInputDecorator` in the builder names the field's own node, where it made a second node round it.
- A `RawTextField` with a `builder` listens to its focus node and controller once, not again at each build. Built
  once more as its route left, its controller already disposed by the code that awaited the route, it failed.
- `RawTextSelectionMenu` stays on the screen: where its bar fits neither above nor below the selection (a short view,
  a large text size), it takes the side with more room and moves in as far as it must.

## 3.2.0

A text field of ui_core's own: a design system needs neither Material's `TextField` nor Material's or Cupertino's
localizations for one. Nothing breaks.

### Added

- `RawTextField`: a text field on `EditableText` that behaves as Material's `TextField` (selection gestures, menu,
  handles and magnifier per platform, iOS's system menu, spell check, max length, autofill, restoration, semantics)
  and draws no decoration: its `builder` lays out the frame from the field's states (`RawTextFieldDetails`).
  `RawTextFieldHint` lays a hint as Material's `InputDecorator` does.
- `RawTextFormField`: a `RawTextField` in a form, as `TextFormField`; and `RawFormField.restorationId`.
- `RawTextSelectionControls`, `RawTextSelectionMenu` and `RawTextMagnifier`: plain handles, menu and magnifier,
  placed as Material's and Cupertino's are. A design system draws its own through them.
- `RawTextSelectionMenuBar`: the bar of the default menu on a phone, for a design system's own menu. It keeps one
  row and pages what doesn't fit, as Cupertino's toolbar does, with the previous and next controls you build.
- `RawWidgetsLocalizations`, in its 30 languages:
  - the menu's words (cut, copy, paste, select all, look up, search web, share, scan text, no replacements found):
    Cupertino's on iOS and macOS, Material's elsewhere, as Material's text field says them;
  - `remainingTextFieldCharacterCount`;
  - the other `MaterialLocalizations` words design systems read, under Material's names: the date range, date and
    time pickers' words, `popupMenuLabel`, `scrimLabel`, `closeButtonTooltip`, and `formatNarrowWeekday` (a
    month's column headers, Material's `narrowWeekdays`). Material's `formatShortDate` is `formatMediumDate`.

### Fixed

- British English, and the English of Australia, Ireland, India, New Zealand, Singapore and South Africa, say
  Material's words where they differ from American English's: "Dialogue", "Bottom sheet", "Look up", "Pop-up menu",
  "Start date", "End date".

### Moving to 3.2

Raise the constraint to `ui_core: ^3.2.0`. A class that extends `RawWidgetsLocalizations` gets the new words in
English; one that implements it adds them. To move a field off Material's `TextField`, build it on `RawTextField`
and draw its frame in the `builder`; ui_core's plain handles, menu and magnifier serve until you draw your own.

## 3.1.0

Nothing breaks: old names keep working, deprecated, until 4.0.0; `dart fix --apply` moves
your code. [Migrating](doc/migrating.md#moving-from-30-to-31) has every change and what to write instead.

### Added

- `RawTapTargets.material` (48 × 48 for a finger) and `RawTapTargets.cupertino` (44 × 44); the default stays 40 × 40.
- `RawButtonRole` and `RawButton.role`: what a screen reader hears a pressable as, with `checked` for on or off.
- `motion` (a `RawMotion`) on every part that took a `dampingRatio` and `stiffness`, and `closeMotion` on the routes.
- `navigationMotion` on `RawAdaptiveShell`.
- `RawMotionPolicy.springOf`: the spring a motion token runs as under the mode in force.
- Guides in `doc/` (styles, motion, shapes, colour, forms, shell, overlays, localization, accessibility, testing),
  shown on each API category's page.

### Changed

- The README is a short landing page; its long sections moved to the guides.
- The API docs use Flutter's words throughout, and every sample is laid out by `dart format`.
- `lib/fix_data.yaml` lists only `package:ui_core/ui_core.dart`; a design system lists its own libraries.

### Deprecated

- `RawButton`'s `button`, `link`, `tab`, `toggled` and `inMutuallyExclusiveGroup`: use `role`.
- The `dampingRatio` and `stiffness` pairs, and the routes' `closeDampingRatio` and `closeStiffness`: use `motion`
  and `closeMotion` (dart fix).
- `RawStyle`'s `fill`, `foreground`, `edge` and `overlay`: use `ButtonStyle`'s names (dart fix).
- `RawTapTargets.floorFor` and `floorOn`: use `sizeFor` and `sizeOn` (dart fix).
- `RawSelectOpenPlace.unlitChosen`: use `chosenNotHighlighted` (dart fix).
- `RenderTapTargetPadding.faceRectOf` and `faceRect`: use `visibleRectOf` and `visibleRect` (dart fix).
- `RawAccentFill.ink`, `lightInk` and `darkInk`: use `foreground`, `lightForeground` and `darkForeground` (dart fix).
- `RawKeylineRegion` and `RawKeylineFace`: no effect at run time; ui_core_test's checks take `faces:`.
- `RawCapCenter.knownCapHeights`: give a `RawTypeface` its cap height in a `RawTypefaceScope`.

## 3.0.0

One library, `package:ui_core/ui_core.dart`. The scaffold contract and the component checklist moved to
`ui_core_host` and `ui_core_inventory`; `ShellInsets` is `RawShellInsets`. Nothing a part draws or does changes.
[Moving from 2.x](doc/migrating.md#moving-from-2x-to-30).

## 2.2.0

Added `RawSlider`, `RawProgress`, `RawMeter`, `RawPagination` and `RawPageWindow`, `RawSelect`,
`RawDisclosure` and `RawAccordion`, and `RawFormField.forceErrorText`. Overlays can refuse to open or close
(`onOpenChangeRequested`). Recipes for a slider, a progress bar and pagination.

## 2.1.0

Added `RawCarouselController` and `RawSwipeActions.openFraction`. A turn the app makes is announced while autoplay
runs.

## 2.0.3

Fixed: reorderable list handles and a split view's divider hold their cursor for the whole drag, and a handle a drag
unmounts no longer sets state after dispose.

## 2.0.2

Fixed: a selected tab wider than its strip shows its start. Added `RawTabBar.scrollInsets` and
`RawTabBar.labelDirectionOf`.

## 2.0.1

Fixed: a toast covers no part kept clear, and `RawTypeface.apply` works on a packaged style.

## 2.0.0

Every design system can be customised by an app: `RawStyle` gains twelve slots, `RawStyle.from`, `RawGlyphs`,
`RawTypeface`, `RawMotion` and `RawMotionScope`, `RawThemeExtensions`, style slots and new painting
(`RawCornerStyles`, `RawDashedBorder`, `RawLitEdge`, `RawPattern`). [Moving from 1.x](doc/migrating.md#moving-from-1x-to-20).

## 1.0.1

Fixed: one scrollbar in a scroll area on desktop.

## 1.0.0

The first stable release. Added `RawCapCenter.capHeightFactorOf`; fixed the cursors of a field's label and of date
and time fields; docs for building a design system without Material.

## 0.9.0

Fixes the API for 1.0.0: behaviours named for what they do (`RawRadioGroupTraversal`, `RawTooltipFocusTrigger`,
`RawTapTargetPadding`, `RawRoutePresentation`), builders that take a details object, private render objects, and
all libraries under semantic versioning. [Moving from 0.8](doc/migrating.md#moving-from-08-to-09).

## 0.8.9

Toasts step aside while a modal route stands over the page.

## 0.8.8

A bottom sheet covers a page's footer and stands on the shell's bar only; a popover keeps clear of the shell's
navigation only. Fixes to toasts, swipe actions and `RawValueHandle` focus.

## 0.8.7

A sheet stands on the shell's bar; a popover open on a destination's page holds Back.

## 0.8.6

Dates follow the app's locale, as Material's do, with one documented way to write an app's own. A popup leaves the
shell's bar in place.

## 0.8.5

Added `RawCorners` (a step per corner, mirrored right to left), `RawStyle.corners` and `RawCornerScale.borderOf`.

## 0.8.4

Added `RawShapeScheme`, `RawCornerScale` and `RawCornerBorder`, for design systems that open their shapes to an
app.

## 0.8.3

A part shows its focus on Tab after a mouse has moved, on a touch platform. `RawAdaptiveShell.branches` takes a
`transitionBuilder`.

## 0.8.2

Fixed: Tab reaches `RawAdaptiveShell.branches`' navigation from a page with nothing to focus.

## 0.8.1

Added `RawButton.mergeSemantics`.

## 0.8.0

`RawAdaptiveShell` gains `RawNavigationMode.top` and `modeForWidth`, keeps its navigation in the semantics tree
under a pushed page, and steps the bar away under one. Added `RawFocusShown`, `RawNamedPalette` and
`RawToasterKeepClear.edge`; removed the `Design*` names deprecated in 0.7.2.

## 0.7.2

Added `RawPickerWords`. Deprecated the `Design*` names renamed `Raw*` in 0.6.0.

## 0.7.1

Added `RawPalette`, `RawNeutralTones` and `RawHct`, palette maths in Material's HCT colour space.

## 0.7.0

The minimum tap target for a finger is 40 × 40 (was 44). Added `RawChipGroup`; `RawPageRoute` and `RawPage` move
the page under them out as they come in.

## 0.6.1

Added `RawTimeFormatting`; toasts keep clear of a part that stands on another one kept clear.

## 0.6.0

The `Design*` names are `Raw*`. Added `RawPage`, `RawBottomSheetPage` and `RawModalRoute.closeOnEscape`;
calendar days are at least the minimum tap target.

## 0.5.6

The adaptive shell keeps toasts clear of its navigation only as a bar.

## 0.5.5

Added `RawPopover.role`. A popover its `positionDelegate` places is sized by the bounds it keeps to, and one closing
takes no pointer or focus.

## 0.5.4

Added `RawTabGroupTab.order` and `RawReorderItemDetails.buildHandle`; a required field with no label is named by
its control.

## 0.5.3

`RawTagInput` inside a `RawInputDecorator` reads as one field.

## 0.5.2

Added `RawModalRoute`, a modal page that is not heard as a dialog, and `RawPopover.positionDelegate`.

## 0.5.1

Semantics fixes for toasts, the adaptive shell and a tag input in a field.

## 0.5.0

Added `RawActionBar`, `RawRovingFocusGroup`, `RawTabGroup`, `RawToasterKeepClear` and
`RawPopoverPlacement.fit`; required and invalid fields say so to a screen reader.

## 0.4.2

Fixed: a page drawn afresh over a Flutter framework that lives on (a widget-preview host) no longer fails its first
focus-showing part.

## 0.4.1

A list opens below its field while there is room; `RawMenuEntry.isDestructiveAction`.

## 0.4.0

Renames toward `Raw*`; a toggle button reads as a selected button; a mouse press shows at once in a scroll view;
added `RawRovingFocusIntent` and `WidgetState.dragged` on a drag.

## 0.3.4

A checkbox, switch or radio built on the pressable says its role; a radio group of custom radios is one tab stop.

## 0.3.3

Accessibility fixes for date and time fields, the colour picker, sliders and number fields.

## 0.3.2

Focus shows as a browser's `:focus-visible` shows it; a value handle shows the grab cursor.

## 0.3.1

Keyboard and semantics fixes for charts, comboboxes, menus, reorder handles, number fields and dialogs.

## 0.3.0

Added overlays at a point, context menus, tooltips, shortcut labels, dialog, bottom and side sheet routes on
springs, tabs, the adaptive shell, list and detail, haptics, a wheel picker, date, time and number fields, ratings
and charts. Removed `alignment.dart`, now in ui_core_test.

## 0.2.2

Compiles on Flutter 3.50.

## 0.2.1

Focus goes back to a menu's anchor when it closes; iOS's Reduce Motion is honoured.

## 0.2.0

ui_core's own text in 30 languages; tap targets, density, spacing and per-part styles; the first design checks; many
behaviour fixes.

## 0.1.0

First release: 24 headless behaviours, the press and the value handle they are built on, `RawControlBox` and
`RawCapCenter`.
