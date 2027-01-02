## 5.18.0

### Added

- **`TermDataGrid`**: a table of thousands of rows whose cells people select, copy and change as in a spreadsheet, with sorting, groups and totals,
  rows that hold others, and rows from a server. `TermDataTable` stays for some dozens of rows.

### Fixed

- `flutter build web` no longer stops in some apps with "The compiler crashed: RangeError".

## 5.17.0

### Added

- `TermDevice` says which device the components are made for. With `desktop` a row is one line high. With `mobile`,
  for a phone and a tablet, it is two lines high. Set `device` on `TermApp`, on a `TermHost` or in `TermThemeData`.
  Without it the device decides, as before. With `mobile` a mouse gets the room of a finger too, for a till or a
  screen on a wall.
- `TermContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a
  phone a button above the page opens the list.
- `TermDatePicker`, `TermDateRangePicker` and `TermCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `TermTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `TermNumberField` and `TermMeter` after the name, such as "Storage, 70%". It read the
  name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.16.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `TermPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A `TermTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- In a wide window a `TermSheet` fades in where it stands, as a `TermDialog` does. It rose a little as well.
- A screen reader hears the error of a `TermOtpField`, a `TermNumberField` and a `TermFileField` once as it comes, and
  stays in the field meanwhile. It needs ui_core 3.28.0.
- A screen reader hears the name of a dialog as it opens, and on a computer the keyboard focus goes into it. It needs
  ui_core 3.28.0.
- On a phone held sideways a `TermNavigationRail` and a `TermSideBar` keep clear of the notch. It lay over the icons.

## 5.15.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `terminal-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `TermMentions` opens and closes with a movement, as that of a `TermSelect` does. It was there and gone
  at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The first toast makes room for the second with a movement. It jumped.
- The README's table names only components the package has. It also listed a floating action button, a wheel picker, a
  carousel, swipe actions and a pie or donut chart.

## 5.14.0

### Added

- The skill `terminal-ui-screens` has a page on forms: how to say what is wrong, what shows while it is sent and when that
  fails, and a whole form to start from.

### Fixed

- The list of a `TermCombobox` and of a `TermTagInput` opens and closes with a movement, as that of a `TermSelect` does.
  It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.13.0

### Added

- A finger or a mouse can push the block of a `TermSwitch` to the other side. Letting go past the middle turns it, and
  so does a quick push. A tap turns it as before.
- `TermSpring` has `follows`, for something under a finger: it is at its target at once.
- An app can say one text of Terminal in other words and keep all others in the user's language. Extend
  `DefaultTermLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same
  with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Terminal are now in the 30 languages of ui_core, such as the names of the pages, steps and colours. They
  were in English, Arabic and German only. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you
  give yourself still come first. It needs ui_core 3.24.0.
- On a closed `TermSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `TermSlider` or `TermRangeSlider` puts it back where the drag began. It needs ui_core 3.24.0.
- Tab reaches a `TermNavigationBar`, a `TermSideBar` and a `TermNavigationRail` once, at the selected destination, the
  arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their position, as in a
  `TermScaffold`. It needs ui_core 3.24.0.

### Fixed

- The options in the lists of `TermSelect`, `TermCombobox` and `TermTagInput` start where the text in the field does.
  They were a cell further in.
- Right to left, what is written in a `TermTextField` starts in the same column as its label and as the text in a
  `TermSelect`. It was 1 px too near the edge.
- A screen reader no longer reads the ≡ of a `TermReorderableList`.
- In a menu and a select, letters that spell nothing start over from the last one.
- In a `TermToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab goes
  on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. In a palette of one colour, such as phosphor, all lines were the same. One that is like another is darker or
  lighter now, also when there are more than the theme has colours. It needs ui_core 3.24.0.
- In a browser a screen reader hears a progress bar as one, with the value. It was plain text there. On a phone nothing
  changes.
- A `TermTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `content`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a progress bar without a value rest while they are out of sight, which saves battery: scrolled away, in
  a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `TermMenu` or a `TermPopover` is open, on the button that opens it.
- A screen reader says whether the calendar of a `TermDateTimePicker` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A selected `TermListTile` keeps a faint background while the keyboard is on it.
- In another language than English, Arabic and German, a screen reader says "page 4" for a page's button. It said only
  the number.

## 5.12.0

### Added

- `RawStatGroup`: put it round `TermStat`s that are beside each other, and their numbers have the same size.
- The skill `terminal-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCalendarController`, `RawColorController`, `RawDataColumn`,
  `RawDataTableController`, `RawDateRange`, `RawOtpController`, `RawScrollbarVisibility`, `RawTapTargetScope`,
  `RawTapTargets`, `RawTimeOfDay`, `RawToastController` and `RawTreeController` now, so you don't have to import ui_core
  for them.

### Changed

- On a phone a sheet and an action sheet cover the window list and the status line. They ended above them before.
- A `TermCombobox` has a `▾` at its end, as a `TermSelect` has.

### Fixed

- The space between the steps of a `TermBreadcrumb` is even now, also beside a short one.
- The gap after a title in a border was too large in Chinese, Japanese and Korean. `TermGrid.widthOf` now measures these
  characters as they are drawn, as it does Arabic.
- A long line of Arabic in a `TermListTile` could break inside a word. Now it breaks between words.
- The text of a row, a button, a chip and a menu's button couldn't be read for a moment while it was pressed. Now it can
  be read all the time.
- The text under the cursor block couldn't be read for a moment as the block came and went: the value of a date field
  and of a select on a touch screen, and any control that gets the focus. Now it can be read all the time.
- What is drawn with characters (the bars of a chart, a progress bar, a meter, a spinner, frames and brackets) now grows
  with the text size. It always had the same size.
- The last label under a `TermLineChart` or a `TermAreaChart` could reach past the axis. Now it ends where the axis
  does.
- With large text, a field that grows with its text stayed two lines high after something was written, if its hint had
  two lines. Now it is as high as what is written.
- A `TermTextField` told screen readers and browsers a frame that was half a line larger at the top and at the bottom.
  Now it is the frame that you see.
- Taking tabs out of a `TermTabBar` while it was still scrolling threw "Build scheduled during frame." in a debug build.

## 5.11.0

### Added

- `TermTextField.maxLines`: the frame is as high as its words, line by line, from `lines` up to `maxLines`, and scrolls
  from there on. A message field that starts on one line has `maxLines: 6`; its `prompt` keeps to the first line and its
  `suffix` to the last. Without it a frame keeps its `lines`, as before.

### Fixed

- What a field opens has its upper line on the field's own lower one, so it covers the next field's label whole. It ran
  through the label's letters. Where the field has help or an error there, the list keeps under those. The row its frame
  ends in is covered whole too.
- A field near the window's edge opens its list and its calendar in its own columns. They stood half a character to the
  side.
- The list of a `TermCombobox`, a `TermTagInput`, a `TermMentions` and a `TermCommandPalette` marks one row: in the
  accent, and under the cursor once an arrow key has moved it. The pointer's row and the keys' were two.
- The `×` of a tag can be read under the pointer in light mode.
- Every sign on a row under the keyboard's cursor has the one ink its words have there: a count, a work mark, a person's
  initials, a sign in a colour of the palette, in a `TermListTile` and in a `TermTree`. They kept their colours, which
  couldn't be read on the accent. A sign in a colour of your own follows where it reads `TermTheme.of` in the row.
- The cursor on a row whose `padding` leaves no cell before its words has no brackets. They ran through the first letter.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- The rows of a `TermCommandPalette` draw a command's `leading`, as a menu's do. It was left out.

## 5.10.1

### Fixed

- With a bar, an underline or an outline for the cursor (`TermCursor`), what the keyboard's focus stands on can be read
  where it is chosen or in inverse video: a row of a list, a menu, a select or the command palette, a tab, a day, a
  heading of a table. Its fill went while its words kept the page's colour, so they could not be seen. The fill stays
  now, and the cursor stands inside it in the page's colour. A block is as it was.

## 5.10.0

### Added

- `TermThemeData.pagePattern` (`TermPagePattern`): bars printed across the page in a colour of their own, as on a line
  printer's paper. They stand under the page's words and what opens over it, and move with it as it scrolls. None by
  default. `TermPageGround` draws them for a page of your own that is neither a `TermScreen` nor in a `TermScaffold`.
- `TermListTile.stacked`: the subtitle stands under the title on a wide row too, or beside it on a narrow one. Without it
  the row's width decides, as before.

### Fixed

- On the bar of a chosen row a `TermAvatar`, and a sign in a colour of the palette, stand in a tone that reads there. In
  a `TermMenu` a sign before the words kept the page's colours: dark blue on black in light mode.
- A line break in a `TermListTile`'s `subtitle` stays one beside a `trailing`; the second line was lost without a sign. A
  row on one line sets the lines side by side.
- Words in a `TermListTile` that fill their room to the last cell stand there whole on the web and on Linux too. They
  ended in an ellipsis.
- `TermCrt.phosphor` and `TermCrt.amber` glow at 0.3 in place of 0.5: the light also falls on the dark words of a filled
  button, which could hardly be read. An app's own `glow` is drawn as given.
- The words in an open dialog or sheet and the veil behind it follow the app's theme when it changes. They kept the
  colours of the one it was opened in.

## 5.9.0

### Added

- A skill for coding agents, `terminal-ui-screens`: which part to use for what, their names and parameters, what makes
  a screen Terminal, and a checklist. `dart run skills@ get --skill terminal-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showTermSheet` and `showTermActionSheet` sets the width; null keeps them at the foot of every window.
- A `TermScreen` with `maxCols` stands in the middle of a wide window, with its title line, on whole cells. It stood
  at the start. `alignment` stands it elsewhere: `AlignmentDirectional.topStart` where it was.

### Fixed

- On the web with a screen reader on, a `TermTextField` whose `suffix` comes and goes, such as a clear button, keeps
  what is typed. Each letter was lost.
- With a screen reader on, a field that has the focus keeps its text there too when the theme changes its style.
- `package:terminal_ui/terminal_ui.dart` exports ui_core's `RawCommand`, `RawCommandShortcut`, `RawMenuEntry`,
  `RawNamedPalette`, `RawRadioGroupTraversal`, `RawRangeValues`, `RawSplitAction`, `RawTextField` and
  `RawWidgetsLocalizations`, which the README and the docs tell a page to use. It had to import ui_core for them.
- The list of `TermMentions` stays inside its field's frame; it was wider than a phone's field and lay over the frame.
- The button of `TermFollowEnd` begins on a whole cell and hides whole letters of a row, never half of one.
- An iPhone's Reduce Motion reaches the scroll that makes room for the calendar of a date field. It ran; only Android's
  setting and the web's reached it.

## 5.8.0

### Added

- `namedRanges` on `TermCalendar` and `TermDateRangePicker`: ranges to choose by their names, "Last 7 days" or "This
  month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked. They
  stand beside the calendar, and on a phone in a row over it.
- `TermChip.focusNode`.
- `TermPopover` and `TermMenu` take an `align`: what a button at the end of a page opens may end where the button does.
  It ran past the page's edge.

### Fixed

- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `TermTooltip` says the same. On the web it heard it twice.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- In a browser a page of boxes scrolls more smoothly: the browser drew the frame of every box in view again for each
  step. The corners of a frame are whole, too. A quarter of the pixel was missing.

## 5.7.0

### Added

- `TermSlideToConfirm` and `TermHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take its
  time and may fail: the part shows both.
- `TermMentions` round a text field: people after @, commands after /, each one piece of the text.
- `TermThumbnail` and `showTermImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull it
  away to close it. A status line stands under it.
- `TermBoard`: columns of cards that move with a mouse, a finger or the keyboard, from cell to cell.
- `TermComponentThemes` takes a style for each of these four: `confirm`, `mentions`, `imageViewer` and `board`.
- `TermTextField.suggestion`: how the text could go on, dim after the cursor as in a shell.
- `TermDataTable.detailBuilder`: rows that open to show more under them.
- `TermMeter.parts`: a meter of several parts, each in a fill and a colour of its own, picked by a pointer, a tap or the
  arrow keys.
- `TermMenuItem.leading`: something before the words, such as an icon.
- `TermMenuItem.checked`: the choice in force is marked, and said to be checked.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `TermScaffold` and a `TermScreen` end at the top of a phone's keyboard, so a field at the foot stays in
  sight. An app that padded the page for the keyboard itself has the room twice until it takes that out.
- `TermTopBar` keeps clear of a phone's status bar, its background behind it, and a page under one hears that the room
  is taken. An app that padded the bar for it takes that out; one in a `SafeArea` stays as it is.
- A `TermPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in a
  preview. It asked the device alone.
- A `TermTopBar` title with no subtitle ends before the actions; a long one, or larger text, ran under them.
- A long line of Chinese or Japanese in a narrow `TermListTile` wraps between its letters; it was cut.
- A `TermListTile` measures a `SizedBox` with a width at its start and end: words beside an app's own mark wrapped as
  if it were one cell wide, and the last of them was cut.
- The words at the end of a `TermPane`'s line are cut where they are longer than the line; they ran past the frame.
- Under a pointer, the grip of a `TermReorderableList` row of several lines stands on its first line, not between two.

## 5.6.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `TermSwap` (a word or an icon changes
  where it stands and its width follows), `TermAnimatedRows` (rows come, go and move over), `TermCounter` (a number is
  typed over), `TermArrivingText` (text that arrives in pieces, without moving what is already there), `TermFollowEnd`
  (a list that stays at its newest row until the reader scrolls away, with a way back), `TermWorkMark` (waiting,
  working, needs you, paused, done, failed), `TermCodeBlock` (lines with numbers, additions, removals and copying) and
  `TermSoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed again midway
  without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the theme.
- `TermTimelineEntry.mark` puts a mark of your own, such as a `TermWorkMark`, on the line. `TermHoverCard.controller`
  opens the card from a press as well, where there is no pointer.

### Fixed

- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- A `TermDisclosure` whose title is more than words is named by it to a screen reader.
- A `TermButton` whose label is a `Text` with a `semanticsLabel` is called that by a screen reader, not by the letters
  or the glyph it shows.

## 5.5.0

### Deprecated

- `TermPalette.night` is `TermPalette.dark`. The old names still work, and `dart fix --apply` renames them.

### Fixed

- `TermSideBar` is 26 cells wide where its parent sets no width, as in `TermScaffold`, and always leaves a phone at
  least 56 of the page. It took all the width there was, and straight in a `Row` it threw an error. A width its
  parent sets stays.
- The on-screen keyboard no longer covers part of a dialog, a side sheet or the command palette. Where the window is too
  short, as on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog or a sheet
  scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Terminal: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`,
  a part's `textStyle` or a part's theme. They were looked for in `terminal_ui` and drawn in another font.

## 5.4.2

- `TermListTile.trailing`: words too long for a line of their own under the title (an e-mail address on a phone) stand
  there whole, on as many lines as they need. They were cut to half the row, with the rest of the line empty.

## 5.4.1

### Fixed

- A `TermListTile` with an `action` lights up whole: its press and the keys' cursor run under the action to the row's
  end, as the chosen row's bar does. They stopped short of it.
- A `TermMenu`, `TermPopover`, `TermHoverCard` or `TermSelect` opened from the action of a chosen row comes up in the
  page's colours. It came up in the row's: light in the dark theme, dark in the light one.

## 5.4.0

### Added

- `TermAvatarGroup.semanticLabel`: what a screen reader hears for the group, in place of its names.

### Fixed

- A screen reader hears `TermDatePicker` and `TermDateRangePicker` once: the name, then the date. The date drawn in the
  field was read as well.
- A field keeps the focus and every key typed as its error or helper line comes and goes, on the web with a screen
  reader on. Keys were lost there, so a budget of "160" read "0".
- A screen reader no longer reads the bar ("│") between a `TermTextField`'s words and an add-on.
- `TermListTile` in a narrow row keeps the line breaks of a plain `Text` title or subtitle, as Material's `ListTile`
  does. It read each break as a space.
- `TermListTile` in a narrow row wraps its words in the room beside a leading `TermAvatar`. It took the avatar for one
  cell, so a long line was cut at the end.
- `TermListTile` in a narrow row puts a trailing `TermAvatar` or `TermAvatarGroup` on a line of its own where it doesn't
  fit beside the subtitle. It cut the subtitle.
- `TermMeter` puts its label on a line above the bar where the two don't fit side by side, as with larger text on a
  phone.
- `TermMeter` wraps a reading longer than its line.
- `TermTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `TermMessageBubble`: the sender's name and the time and status under it stand on the bubble's line, half a cell inside
  its box, where its fill starts and ends; at the box's edge a sent message's read mark ran half a cell past the fill.
- `TermTimeField`: its default help names the arrow keys that step it (`· ↑↓`) only where keys are shown
  (`termKeysShown`); under touch it gives the times it takes alone, as the look leaves keys out everywhere else.
- `TermPageDots`: another page's dot is the `hollow` ring, as wide as the shown page's disc (it was the `dot`, a 3 px
  speck). `TermGlyphs.dot` is a neutral note only.
- `TermBreadcrumb` prints its path evenly, a cell either side of each `/`: a short crumb's tap target, wider than its
  words, pushed only its own neighbour aside (`Tasks /Open studio/…`).
- `TermFileField.dragging`: an app that takes drops sets it while a file is over the box, and its frame doubles in the
  accent, as a field's does with focus.
- `TermNavigationBar`: where the names don't take equal cells, they stand the same number of cells apart, as near an
  even share as leaves a cell at each end, and the ends take the rest. An odd cell between two names read as a gap of
  its own (four places at 390 stood two cells apart, then one, then two).
- `TermNumberField` says on its node that Tab is on the number, so a screen reader follows the focus there and, on the
  web, the browser's focus goes there too. It took the focus and said nothing of it.

## 5.2.2

- `TermSplitButton`: the main half takes the room the arrow leaves, its label shortening with an ellipsis. It kept its
  label's width and ran 6 px past a 390 px screen in Arabic at twice the text.
- `TermTimeline`: a screen reader hears an entry's title by its words (`build passed`). It heard the title widget's
  description, `Text("build passed")`.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0.
- `termLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.
- `TermTag`: a screen reader says its words once, not twice.

## 5.2.0

- New `TermAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `TermDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader hears
  its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `TermFieldset` and `TermCheckboxGroup<T>`: controls that answer one question share one legend, one note and one
  error, and a screen reader hears the legend as the group's name and the group invalid while it has an error. With
  `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are checked.
  Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `TermToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right to
  left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text field
  keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- A pressed `TermDisclosure` title's inverse-video block reaches half a cell past the words on each side, as the
  keyboard's cursor does; it hugged the words.
- New `TermStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
- `TermStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `TermMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `TermGauge`: a reading as a bar of blocks on the screen's cells, the reading in brackets in the zone's ink, the
  scale's ends under it. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do, and
  `valueFormat` writes the reading and the scale's ends with their unit (else a whole percentage of the scale). A
  screen reader hears one node: `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `TermHeatmap`: a grid of values on the screen's cells, a shade glyph per cell (░ ▒ ▓ █ by value, zero a dim
  dot); the picked cell in the accent, its value in brackets. A mouse shows the cell under it, a tap holds one, a
  finger scrubs along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends
  (with Control or Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about
  the data, or the picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own cell.
  Built on ui_core's `RawHeatmap`.
- New `TermScatterChart`: points against two scales in braille dots on dim dotted rules; the picked one a block cell,
  its values in brackets. Each series has its own mark as well as its own ink. A mouse shows the nearest point, a tap
  holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series' points and Up and Down move
  between series. A screen reader hears `semanticLabel` and a sentence about the data, or the picked point, and Show
  data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `TermRulerPicker`: a value picked on a ruler set on the grid, a 1 px rule a cell, a whole line tall where a number
  stands, the value over the scale and the block cursor over the middle. A drag moves the scale and a fling coasts onto
  a step. It is one Tab stop: the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps,
  Home and End go to the ends, and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `TermDialPicker`: a value picked on a ring of braille dots drawn in the screen's cells, dim on the track and lit
  up to the value, the picked cell in inverse video and the reading in brackets in the middle, in inverse video while
  the keyboard's focus is on it. It grows with the text, as the cells do. A press or a drag points it at the pointer;
  the arrows, Page Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's
  `RawDialPicker`.
- New `TermDateTimePicker`: a day and a time typed as a terminal takes them (`2026-12-14 09:30` in the reader's
  order), the figure the keys are on in the cursor's block; a `[▾]` at the line's end opens the month as `cal` prints
  it and the time under the field. Each figure is a stop the arrows step and digits type; OK sets the day and the time
  at once, Cancel or Escape leaves the value as it was. Built on ui_core's `RawDateTimeField` and `RawDateTimePicker`.
  Where the day and the time do not fit on one line (large text, a narrow phone), the time goes under the day, and a
  day wider than the field breaks after a separator; the frame takes the lines.
- `TermFieldFrame` takes `grows`: a child that wraps onto more lines than `lines` (the date-time field's) gets them,
  the frame growing by whole lines.
- New `TermTour` and `TermTourStep`: a short look round a screen, one part at a time. The page dims but for the part a
  step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step) and Skip;
  it goes above a part at the foot of the screen. The card is a raised pane titled with the step ("Step 1 of 3"), Next
  the filled button. Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was
  when the tour ends; a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3")
  and nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is
  exported with the parts.
- `TermContextMenu` takes `mergeSemantics`: what it holds and its Show menu are heard as one node, for a child that is
  one thing (a message, a file's tile); a `TermMessageBubble` in one reads as one sentence with Show menu as its
  action. `regionLabel` names the region a child of several parts stands in.
- `TermCalendar`'s text grows with the reader's only as far as a day's two figures and half a cell fit a seventh of
  the month, as Material's calendar's does: in a narrow month at large text no day is cut to one figure. Its head
  takes a second line for the year rather than losing it.
- `TermScatterChart` and `TermHeatmap` name as many ticks, columns and rows as fit with space between them, evenly, at
  any text size and in either reading direction, and a long series name takes a second line in the key.
- `TermLineChart`'s two names under the plot share the line at large text, the last one wrapping rather than running
  past the edge.
- `TermBadge` writes and reads its count in the reader's digits (١٢ in Arabic).
- On the web (CanvasKit and skwasm), a frame drawn round an outline (its style's `shape`, `borderRadius` or corners)
  ran its line through its title and its note: the gaps cut for them came back uncut. The line now keeps clear of them
  on every renderer. Every release since 2.0.0 had this fault.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `TermScatterChart`: each point, and each series' mark in the key, fills a cell of the grid (a half block, a braille
  cell, an open block), where it was a dot no bigger than the ones its rules are drawn with.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's row taking the keys.
- `TermRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- A `TermDialPicker`'s label ends in an ellipsis inside the ring when it is long; it ran over the ring. The value and
  the ends of its scale stand clear of each other.
- A `TermTag` or `TermChip` label wider than its line ends in an ellipsis; it ran past the edge.
- `TermPane`'s frame closes at the foot of its box; with content that was no whole number of lines tall it stopped
  short of it.
- `TermSectionHeader`'s `trailing` words take up to half the line and end in an ellipsis; long ones ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web: what takes
  its size from its text (a table's column, a box as wide as its words) follows the font that arrives after the first
  frame, as the cell grid already did.
- On a chosen `TermListTile`'s inverse bar every colour reads: a ticked `TermCheckbox` in its `action` stood at 2.5:1 in
  the light theme, its brackets too under a pointer. The accent and the status colours take the nearest tone of their
  own that reads as text on the bar, in every palette, and what stands in `leading` and `trailing` (a `TermTag`, say)
  turns with the row as its `action` does.
- On a desktop, a `TermTabBar` longer than its room draws no scrollbar over its labels; half a line high, it hid them
  for a moment each time a chosen tab was scrolled into view. A `TermToolbar` draws none either.
- Each step of a `TermTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.

## 5.1.0

- Every part that takes a value can now show an error. `TermNumberField`, `TermCombobox`, `TermTagInput`,
  `TermFileField` and `TermTimeField` take `errorText`, and `TermRadio` takes `isError`, as a checkbox does. They
  draw it as a field's error: the frame line or the value in the danger colour, a `✗` and the message, and a screen
  reader hears them as invalid. A number in error keeps a `✗` after it while it has the keyboard.
- `TermCombobox.errorText` and `TermTagInput.errorText` are the field's error, as 0.4.0 meant when it renamed the
  search failure's words to `searchFailedText`. `dart fix` no longer renames an `errorText` on these two: code from
  before 0.4.0 that still passes the search failure as `errorText` renames it to `searchFailedText` by hand.
- These parts, the checkbox, and the text, select and date fields now show the error of a field around them (any field
  built on ui_core's `RawInputDecorator`). Before, they showed their own error only.
- A select's and a date field's value line goes under the keyboard's cursor alone: the label in the frame's top line
  and the help or error in its bottom line stay drawn. The cursor's block covered all three lines before.
- A select and a date field show a press under a finger at once: the value line fills in as a key's face does. They
  showed nothing until the list or the calendar opened.
- A `TermMenuBar` name held under a finger or the pointer shows in inverse video at once, as a held destination does
  and as the name shows once its menu opens on lift. Under a finger it showed nothing until the menu opened.

## 5.0.1

- The pointer's mark, the accent on a part's brackets or words, is drawn on the parts that showed none: a toggle
  group's and a pagination's cells, the windows of a navigation bar, a rail's and a side bar's rows, a menu bar's
  names, page dots, a disclosure's title, a list row and a tree row that take a press, a table's sorting headings and
  its boxes, a calendar's days, a colour picker's swatches, a tag's `×`, and the brackets of a split button, a
  select and a date field.
- A link and a crumb, already in the accent, turn to the text's colour under the pointer (a crumb underlined), so
  the pointer shows on them too.
- A held calendar day, a held swatch and a table's held boxes are in inverse video, as a held button is.
- A chosen tab and a navigation bar's current window switch to inverse video in one frame. The fill no longer rises
  from the foot of the cell, which struck through the words half-way.
- A reorderable row's grip shows the keyboard's focus, the cursor over it, and takes the accent under the pointer.
  Tab reached the grip before and nothing showed.
- A scroll area shows the keyboard's focus: the cursor down its bar, the bar's cells in the accent for the length of
  the area with the track's rule cut out of them and a heavier cut where the thumb is, as a split view's divider
  shows it. It stands there whether or not the bar shows, and when there is nothing to scroll. Tab reached the area
  before and nothing showed.

## 5.0.0

Terminal stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on terminal_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `terminal_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** terminal_ui depends on ui_core alone. An app that uses Material or Cupertino
  widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`TermApp` and `TermTheme` no longer install Material's and Cupertino's English words.** Terminal's parts need
  none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  TermApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const DeployPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `TermFace` (`TermFont`, now the class itself), `TermThemeData`'s `face` parameters and getter (`font`),
    `TermGrid.forFace` (`forFont`), `TermNavigationDestination.words` (`labelText`).
  - In `terminal_parts.dart`: `TermFaceAlign`, `TermShellFace`, `TermFaceStates`, `TermCellFace` and
    `TermBracketFace` (`TermTapTargetAlign`, `TermShellDestinationBuilder`, `TermPressableStates`,
    `TermCellLabel` and `TermBracketLabel`, the first three now the classes themselves);
    `TermShellDestinationBuilder`'s `face` (`builder`, now required); `TermFramePainter.wordGround`
    (`textBackground`); `TermCursorCells.inkOf` and `TermFieldCursor.inkOf` (`textColorOf`); `termWordsOf`,
    `termHoverInk`, `termTapFloor`, `termCursorInk`, `termFrameGround`, `termFaceSize`, `termKeepsStateInk`,
    `termGround` and `termGroundAs` (`termTextOf`, `termHoverTextColor`, `termMinTapTargetSize`,
    `termCursorTextColor`, `termFrameBackground`, `termControlSize`, `termKeepsStateColor`, `termBackground`
    and `termBackgroundAs`).
  - `TermKeyFocus` (in `terminal_parts.dart`): read ui_core's `RawFocusShown`, as Terminal's own parts have
    since 4.1.0. `dart fix` has no rename for it: the two are different shapes.

### Also in 5.0.0

- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view at a large text size it ran past the bottom.

## 4.1.0

Plain names, plain docs. Nothing breaks: every old name still works, marked deprecated, and `dart fix --apply` moves
your code to the new one.

- **Renamed** (the old names are deprecated):
  - `TermFace` is `TermFont` (a monospace font and its advance); `TermThemeData.face` is `font`, in `copyWith`,
    `raw`, `from`, `dark` and `light` too; `TermGrid.forFace` is `forFont`.
  - `TermNavigationDestination.words` is `labelText`.
  - In `terminal_parts.dart`: `TermCellFace` and `TermBracketFace` are `TermCellLabel` and `TermBracketLabel`;
    `TermFaceAlign`, `TermShellFace` (its `face` is `builder`) and `TermFaceStates` are `TermTapTargetAlign`,
    `TermShellDestinationBuilder` and `TermPressableStates`; `TermFramePainter.wordGround` is `textBackground`;
    `TermCursorCells.inkOf` and `TermFieldCursor.inkOf` are `textColorOf`; `termFrameGround`, `termTapFloor`,
    `termCursorInk`, `termHoverInk`, `termFaceSize`, `termKeepsStateInk`, `termGround`, `termGroundAs` and
    `termWordsOf` are `termFrameBackground`, `termMinTapTargetSize`, `termCursorTextColor`, `termHoverTextColor`,
    `termControlSize`, `termKeepsStateColor`, `termBackground`, `termBackgroundAs` and `termTextOf`.
- **Deprecated:** `TermKeyFocus`. Terminal's radios and toggle groups show their focus through ui_core's `RawFocusShown`, as every other part does.
- `TermTheme` reads only the text scale, and the parts that sort by width or keep clear of the keyboard read only those, so a resize rebuilds less.
- The API docs use plain Flutter words: text, colour, background, font, light and dark mode.
- **Text fields on ui_core.** `TermTextField` and the command palette's field are ui_core's `RawTextField`, with
  Terminal's own copy and paste menu (`TermTextContextMenu`: a pane of lower-case words, one line on a phone, a list
  on a desktop), selection handles (`TermTextSelectionControls`: blocks on Android, square-topped bars on iOS) and
  lens (`TermTextMagnifier`), light and dark. The text, the caret and the frame are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Terminal.** `TermTheme` no longer puts a Material `Theme` under its parts: the menu's words come
  from ui_core's `RawWidgetsLocalizations`, in 30 languages. Terminal's own routes (`TermApp`, `TermPageRoute`) change
  screens as before; an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: termPageTransitions)`, as the docs show.
- **`TermApp` and `TermTheme` keep Material's words until 5.0.** As in 4.0.0, `TermApp` gives an app's own Material or
  Cupertino widgets Material's and Cupertino's English words, and `TermTheme` gives Material's where the app gives
  none. 5.0 stops giving them: an app that uses Material or Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** terminal_ui depends on ui_core ^3.2.0, and on material_ui and
  cupertino_ui only for the words `TermApp` and `TermTheme` give.

## 4.0.0

Terminal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await termLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** terminal_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing terminal_ui draws or does changes. Take `terminal_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no terminal_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`terminal_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:terminal_ui/terminal_parts.dart`. Nothing else it carried has a replacement. `terminal_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`termInventory` and `TermInventoryGallery` are gone.** The component checklist has no replacement.

- **Pictures from an `ImageProvider` only.** `TermMedia(slotId:)` is gone: give `image:` an `AssetImage` or a `NetworkImage`; with none, the shade shows the `alt` words. `MediaSlotImage` is gone too.

## 2.0.5

- The current page is a key, not a key turned off.

## 2.0.4

- A slider's cursor follows its state; the split view's divider holds one cursor; reorderable rows grow with their
  content; drags hold their cursor (ui_core 2.0.3).

## 2.0.3

- Long tab labels end with an ellipsis before the scroll chevrons and keep their number in view.

## 2.0.2

- ASCII and custom glyph frames keep their bottom border and its labels below wrapped content when the height falls
  between grid lines.

## 2.0.1

- A screen reader hears which of `TermPageDots`' dots (with `onChanged`) is the page shown: that dot reads selected
  and the others not, as `TermPagination`'s pages do.

## 2.0.0

- 2.0: make it yours; every part reads every slot that applies; checks, radios and switches, any size; the part
  themes in one place; nested corners stay concentric; content is widgets; signature options on the theme; colours as
  given; presets as code; the pointer's cursor is a slot like the rest; a fill stands clear inside its brackets.

## 1.0.1

- Requires ui_core 1.0.1 (ui_core_test 1.0.1 for the checks).

## 1.0.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's;
  `TermApp` and `TermApp.router`; a press, an open list's reveal and a frame's move settle within 150 ms (to 1%);
  `TermChip` reads as a toggle button, selected or not, as `RawSegmentedButton`'s many and Material's `FilterChip` do.

## 0.8.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps; README on the family's
  template; the main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and
  cupertino_ui do.

## 0.7.3

- The README's Languages and Forms sections.

## 0.7.2

- Requires ui_core 0.8.7 (ui_core_test 0.6.3 for the checks).

## 0.7.1

- Requires ui_core 0.8.5 (ui_core_test 0.6.2 for the checks); a destructive action carries the danger's `✗` before
  its words; a part's corners stay fixed (ui_core's `cornerFreedom: fixed`).

## 0.7.0

- Requires ui_core 0.8.1 (ui_core_test 0.6.1 for the checks); `TermHost`, the one mount, in the main library; list
  rows; `TermTextField`'s doc gives a form's check (`TextFormField`'s validator, the Terminal way); the example is one
  app to copy, Shelf, a reading list (`example/lib/main.dart`); the README.

## 0.6.1

- The README opens with a first app of twelve lines (`example/lib/minimal.dart`, which the example's analysis
  compiles); the fuller setup, which loads the fonts before the first frame, follows under Theme setup.
- Needs ui_core_test 0.5.3 for the checks.

## 0.6.0

- Needs ui_core 0.7.2 (ui_core_test 0.5.2 for the checks); six palettes, each by day and by night; a tag input's
  tags, a `TermButtonGroup` and a `TermBreadcrumb` wrap as ui_core's `RawChipGroup`; the README links the docs site,
  Stint and the API reference.

## 0.5.2

- On a phone a toast stands a line clear of `TermScaffold`'s status line.

## 0.5.1

- After a meter's, a progress bar's or a bar chart's blocks, the first dot stands one dot gap from their end.

## 0.5.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a `TermTooltip` shows nothing over the `TermMenu` or `TermPopover` its control
  opened; a meter's and a progress bar's blocks stand on whole pixels.

## 0.4.0

- Needs ui_core 0.5.1; renames `termStroke` to `termStrokeWidth`; renames `TermCombobox.errorText` and
  `TermTagInput.errorText`, the words a failed search shows, to `searchFailedText`; `TermDialog`, `TermSheet` and
  `TermConfirmDialog` lay their keys out with ui_core's `RawActionBar`.

## 0.3.1

- Needs ui_core 0.4.1; `TermMenuBar` and `TermContextMenu` draw an entry marked `isDestructiveAction` in the danger
  ink; an open select or combobox keeps its field's frame or brackets on the list's ground; `TermConfirmDialog`
  focuses its no as the default.

## 0.3.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; a one-choice `TermToggleGroup` that can't be emptied
  (a segmented control) stands on `RadioGroup` too; a radio is Flutter's `RawRadio` underneath, drawn as before;
  `TermTooltip` stands on Flutter's `RawTooltip`, drawn and moving as before.

## 0.2.5

- Radios of one choice are one Tab stop; a one-choice `TermToggleGroup` that can't be emptied (a segmented control)
  is a group of radios too; stands on ui_core 0.3.4.

## 0.2.4

- `TermGrid.widthOf` counts Arabic's letter mark (U+061C) as no cell, as it counts the other direction marks.

## 0.2.3

- Terminal speaks Arabic and German as well as English.

## 0.2.2

- The number field is one keyboard stop, as a spin button is; keyboard focus is now the cursor.

## 0.2.1

- Navigation destinations keep their names at large text sizes; phone confirmation sheets start with the warning
  visible; slipway opens the run selected in the overview; deployment commands open the requested environment;
  progress bars leave room for the percentage, and toggle groups wrap their choices on narrow screens.

## 0.2.0

- Built on `ui_core` 0.3.0; `showTermDialog`, `showTermSheet`, `showTermConfirmDialog` and `showTermActionSheet`
  push `ui_core`'s `DesignDialogRoute`, no longer Flutter's `RawDialogRoute`; `TermTabBar` is a `StatefulWidget` (it
  owns a `DesignTabController`), no longer a `StatelessWidget`; `TermTabBar` is one stop for Tab, on the current tab.

## 0.1.1

- The package's tests come in three tiers.

## 0.1.0

- First release; `TermThemeData.from(palette, accentSlot:, accent:)` holds the accent to 4.5:1 (`termReadable` pulls
  a colour until it does); `TermThemeData` with night, paper and monochrome presets, `copyWith`, `lerp` and value
  equality; tap floors on the lattice; open lists by the keys.

