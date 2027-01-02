## 5.18.0

### Fixed

- A page in a `CyberdeckScreen` keeps what is typed in it when its window goes from a phone's width to a wider one or
  back, as when a tablet is turned. It began anew.
- `flutter build web` no longer stops in some apps with "The compiler crashed: RangeError".

## 5.17.0

### Added

- `CyberdeckDevice` says which device the components are made for. With `desktop` buttons are 40 high and fields 36.
  With `mobile`, for a phone and a tablet, both are 44 high. Set `device` on `CyberdeckApp`, on a `CyberdeckHost` or
  in `CyberdeckThemeData`. Without it the device decides, as before. With `mobile` a mouse gets the room of a finger
  too, for a till or a screen on a wall. A `density` still sets the sizes whatever the device is.
- `CyberdeckContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them.
  On a phone a button above the page opens the list.
- `CyberdeckDatePicker`, `CyberdeckDateRangePicker` and `CyberdeckCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `CyberdeckTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens wheels.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

## 5.16.0

### Added

- `CyberdeckRangeSlider.valueText`: what a screen reader says for a value, such as a price with its currency.
- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `CyberdeckPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which
  then showed another number.
- A screen reader reads the number of a page in `CyberdeckPagination` once. It read it twice.
- A `CyberdeckTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A screen reader hears the error of a `CyberdeckTextField`, a `CyberdeckInputGroup`, a `CyberdeckSelect` and a date
  picker once as it comes, and stays in the field meanwhile. It needs ui_core 3.28.0.
- A screen reader hears the name of a `CyberdeckDialog` and of the command palette as it opens, and on a computer the
  keyboard focus goes into it. It needs ui_core 3.28.0.
- **The rail and the sidebar of a `CyberdeckScaffold` scroll in a low window, such as that of a phone held sideways.**
  The last destinations ran out of it, where nobody could reach them.
- On a phone held sideways they keep clear of the notch. It lay over the icons.
- A screen reader reads an `error` of your own that isn't a `Text` on a field without an `errorText`. It said nothing of it.
  The date and time picker said nothing of a `Text` either.
- The line at the foot of the sidebar isn't drawn with a `sideFooter`. It ran across it.

## 5.15.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `CyberdeckSurface` comes with the main library: a box with cut corners, as Cyberpunk's own parts are drawn on, for a
  component of your own.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `cyberdeck-ui-screens` has a page on making a component of your own, with a whole example.

### Changed

- In the open list of a `CyberdeckSelect`, a `CyberdeckCombobox` and a `CyberdeckTagInput` only the row where the pointer or the keys
  are is yellow. The chosen one has its tick and bold words, as in a `CyberdeckMenu`; both were yellow, and looked the same. A row
  that your `itemBuilder` makes has a light shade of the yellow when it is chosen. A chosen `CyberdeckListTile` stays filled.

### Fixed

- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `CyberdeckRefreshIndicator` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The words of an action in a `CyberdeckSwipeActions` stay whole while the row slides away. They were broken letter by letter,
  and with large text also in an open row.
- The bar before the title of a `CyberdeckAppBar` grows with the reader's text size, as its letters do.
- The words of a `CyberdeckListTile` stay readable while it is chosen. In dark mode they took the dark ink of the yellow block before it
  was there, and the row was empty for a moment.
- The tabs of a `CyberdeckTabBar` change from one to the other in their own colour. On the way both were olive and grey.
- The calendar that a `CyberdeckDatePicker` and a `CyberdeckDateRangePicker` open is raised, with a dark edge, as their menus are. It had
  the colour and the thin line of a card, and didn't stand out from the form it covers.
- The README's table names only components the package has. It also listed a floating action button.

## 5.14.0

### Fixed

- Enter in a `CyberdeckCombobox` or a `CyberdeckTagInput` chooses an option and leaves the focus in the field, so that
  you can type the next one. The field lost the focus and the keyboard.
- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.13.0

### Added

- The package exports `RawTapTargets` now, the class for the size of a tap area that `RawTapTargetScope` takes, so you
  don't have to import ui_core for it.
- A finger or a mouse can push the thumb of a `CyberdeckSwitch` to the other side, also in a `CyberdeckSwitchListTile`.
  Letting go past the middle turns it, and so does a quick push. A tap turns it as before.
- `CyberdeckSwitchIndicator` has `onChanged`, so that a finger or a mouse can push the switch in a row of your own.
- `CyberdeckListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- Escape in a `CyberdeckSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `CyberdeckSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that
  starts with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `CyberdeckSlider` or `CyberdeckRangeSlider` puts it back where the drag began. It needs
  ui_core 3.24.0.

### Deprecated

- `CyberdeckMetrics.sliderThumb` and `readingWidth`. No component uses them. They go in 6.0.

### Fixed

- A screen reader outlines the text of a `CyberdeckInputGroup` over the whole height of the group. The outline was as
  high as the line of text, 22 px.
- With a mouse the text in a `CyberdeckInputGroup`, a `CyberdeckSelect` and the pickers for a date, a range and a date
  with a time starts where that in a `CyberdeckTextField` does. It was 2 px further in.
- The options in the lists of `CyberdeckSelect`, `CyberdeckCombobox` and `CyberdeckTagInput` start where the text in the
  field does. They were 4 px further in, or 6 with a mouse.
- In a `CyberdeckButtonGroup` the keyboard reaches the button after a search field, a slider or a segmented control:
  Tab goes on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- The cross of a tag in a `CyberdeckTagInput` is a button of its own for a screen reader, with a name such as "Remove
  Work". A finger hits it over 40 x 32 px and a mouse over 24 x 24. It was 14 x 14.
- Menus, selects, popovers, hover cards, date pickers and split buttons are gone as soon as you close them. They stood
  there for a quarter of a second.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. In the ice palette the first two were the same. One that is like another is darker or lighter now, also when
  there are more than the theme has colours. It needs ui_core 3.24.0.
- In a browser a screen reader hears a progress bar as one, with the value. It was plain text there. On a phone nothing
  changes.
- A `CyberdeckTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the
  mouse is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a skeleton rest while they are out of sight, which saves battery: scrolled away, in a tab that doesn't
  show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `CyberdeckCombobox` or a `CyberdeckTagInput` whether its list is open.
- A screen reader says whether a `CyberdeckMenu` or a `CyberdeckPopover` is open, on the button that opens it.
- A screen reader says whether a `CyberdeckSelect`, a `CyberdeckDatePicker`, a `CyberdeckDateRangePicker` or the
  calendar of a `CyberdeckDateTimePicker` is open.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.12.0

### Added

- `RawStatGroup`: put it round `CyberdeckStat`s that are beside each other, and their numbers have the same size.
- The skill `cyberdeck-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBottomSheetController`, `RawDensity`, `RawOtpController`, `RawPasswordController`,
  `RawPopoverPlacement`, `RawPopoverSide`, `RawScrollbarVisibility`, `RawSheetEdge`, `RawToastController` and
  `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- In a browser, pages scroll more smoothly on a phone, and the first visit to an app has shorter pauses. This doesn't
  change how your app looks.

### Fixed

- The space between the steps of a `CyberdeckBreadcrumb` is even now, also beside a short one.
- The colon of a time is in the middle between the hour and the minutes. It was further from an hour of one digit.
- The highlight of a `CyberdeckDisclosure`'s header filled the cut corners of its panel, in a `CyberdeckAccordion` too.
  Now it stays inside them.
- Taking tabs out of a `CyberdeckTabBar` while it was still scrolling threw "Build scheduled during frame." in a debug
  build.
- A button in a `CyberdeckTextField`, a `CyberdeckInputGroup` or a `CyberdeckDateTimePicker` takes the field's height,
  and so does the cross of a search field and the eye of a password. With a mouse it made a field of 36 one of 40.
- The `hintText` of a `CyberdeckInputGroup` didn't show, and a screen reader didn't read it. Now it shows while the
  field is empty.
- An `IntrinsicHeight` round a row of `CyberdeckStat`s with a `history` threw an error. Now it makes them equally high.
- At a large text size a `CyberdeckDateRangePicker` shows its whole range, on a second line where it needs one. The last
  date was cut off.
- With a single share, `CyberdeckDonutChart` showed the picked share's outline as a small box at the top. Now it goes
  all round the ring.

## 5.11.1

### Fixed

- With `CyberdeckFocus.outline` a field with the focus has one frame, its own edge in the outline. It had a second frame
  round the first. In error the outline goes close round the red edge.
- Where edges are brackets (`CyberdeckLineStyle.brackets`), what lies over the page has a whole edge: a list, a menu, a
  popover, a tooltip and a calendar opened from its field. What they covered looked out at their open sides.
- The list of a `CyberdeckCombobox`, a `CyberdeckTagInput` and a `CyberdeckMentions` marks its value and one more row,
  the pointer's or the keys', as a `CyberdeckSelect`'s does. The value looked like the row the keys are on.
- The keys in an open `CyberdeckSelect` go on from its value. They began at the first row.
- The words in a field stand in its middle with what is beside them, at 200 % text too. With several lines the button at
  the end keeps to the last one. It stayed on the first.
- With a corner scale's `fullMaxRadius` the brackets and the focus of a part with full corners stand at its cut, and a
  sheet's own cut is no deeper than it. They reached half the part's height.
- A checkbox stays a box in a corner scale with a deep `extraSmall`: its cut is at most a quarter of its side. It became
  a diamond.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- A month that a date field opens has its whole edge, also where a theme's cards are held by their corners alone, and
  on a phone it is as wide as its field.
- The rows of a `CyberdeckCommandPalette` draw a command's `leading`. It was left out.
- The plate a `CyberdeckMedia` shows without its picture has its words in the middle, and all of it stands in the frame at
  any text size: large words are set smaller, as far as they need. They stood at the start and ran over the foot.

## 5.11.0

### Added

- `CyberdeckMenuItem.checked`: the choice in force has a check at the end of its row in `CyberdeckMenu`, before the keys.
  The rows' texts keep one edge, and a screen reader says that it is chosen.

### Changed

- On a phone the button in a `CyberdeckScreen`'s footer is as wide as the page. It was as wide as its words, in the
  middle. From 600 wide it stands at the end, as wide as its words, as before.
- A `CyberdeckMenu` and a `CyberdeckContextMenu` are as wide as their words, from 180 up to the width they always had
  (320 and 300). `minimumSize` in the menu's style widens them, as before.

### Fixed

- An entry is drawn as given in a `CyberdeckContextMenu` and a `CyberdeckMenuBar`: its `leading` stands before its words
  and its check at the end, and in the bar one that destroys something is in the danger colour. They were left out.
- A press on a `CyberdeckOtpField`, or on what has a `CyberdeckTooltip`, no longer reaches what lies behind it.
- The words of a menu start at one edge as soon as one of its entries has an icon: `CyberdeckMenu`,
  `CyberdeckContextMenu` and `CyberdeckMenuBar`. Those without one started further out.
- The `leading` of a `RawSplitAction` is drawn in the menu of a `CyberdeckSplitButton`. It was left out.
- A long label takes a second line before a `CyberdeckButton` cuts it, and a third in large text, and the button grows.
  It was cut after one. A label that fits looks as before, and a height the style sets keeps as many lines as it holds.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for as long as it
  is otherwise cut in, 220 ms.

## 5.10.0

### Added

- A skill for coding agents, `cyberdeck-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Cyberpunk, and a checklist. `dart run skills@ get --skill cyberdeck-ui-screens` puts it in your app.

### Changed

- A `CyberdeckScreen` stands in the middle of a wide window, with its bar and its footer, the open grid on both sides
  of it. It stood at the start. `alignment` stands it elsewhere: `AlignmentDirectional.topStart` where it was.

### Fixed

- The line along the top of a `CyberdeckAppBar`, and of a `CyberdeckScaffold`'s rail and sidebar, runs under a phone's
  status bar. It ran along the screen's edge, over the signs there, and a round corner cut it.
- An open menu has its line down both sides, and so do the lists of `CyberdeckSelect`, `CyberdeckCombobox`,
  `CyberdeckSplitButton`, `CyberdeckMenuBar` and `CyberdeckMentions`, and the menu of a chosen text. The rows lay over it.
- A frame keeps its line where what is in it runs to its sides: `CyberdeckTable` and `CyberdeckDataTable` beside their
  head, `CyberdeckDataFrame` beside a chosen row, `CyberdeckCodeBlock` beside a changed line, and `CyberdeckMedia`,
  `CyberdeckCarousel` and a `CyberdeckAvatar` with a picture all round it.
- New `colors` in `CyberdeckThemeData.copyWith` change the text's colours alone. The typeface, sizes and lettering you had
  set in the `textTheme` went back to Cyberdeck's own.
- A key with words at the end of a page's bar stands on the page's margin; it stood 8 outside it.
- `package:cyberdeck_ui/cyberdeck_ui.dart` exports ui_core's `RawCarouselController`, `RawCommand`, `RawCorner`,
  `RawCornerStyle`, `RawCorners`, `RawDataColumn`, `RawDataTableController`, `RawForm`, `RawGlyph`, `RawGlyphs`,
  `RawMotion`, `RawNamedPalette`, `RawPieSlice`, `RawRangeValues`, `RawSplitAction`, `RawStyle`, `RawSwipeAction`,
  `RawTapTargetScope`, `RawTextField`, `RawThemeExtension`, `RawThemeExtensions`, `RawTimeOfDay`, `RawTreeController`
  and `RawTypeface`, which the README and the docs tell a page to use. It had to import ui_core for them.

## 5.9.0

### Added

- `namedRanges` on `CyberdeckCalendar` and `CyberdeckDateRangePicker`: ranges to choose by their names, "Last 7 days"
  or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `currentDate` on `CyberdeckCalendar` and `CyberdeckDateRangePicker`.
- `cyberdeck_ui` exports `RawDateRange`, `RawCalendarController` and `RawCalendarMode`, which its calendar takes.

### Fixed

- With a range chosen, turning the month closed `CyberdeckDateRangePicker` and told `onChanged` the old range again.
  `CyberdeckCalendar.onRangeChanged` is called only when the range changes, no longer for each day the pointer or the
  arrow keys pass.
- A screen reader hears a control's name once where its `CyberdeckTooltip` says the same. On the web it heard it twice.
- A `CyberdeckAvatarGroup` stays on one line in an `IntrinsicWidth` or a column as wide as its content. The last avatar
  went to a second line.
- The count at the end of a `CyberdeckAvatarGroup` reads "+3" right to left too. It read "3+".
- A `CyberdeckAvatar`'s initials stay inside a small tile in large text. They were cut.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- The dots under a `CyberdeckCarousel` of many pages stay between its two keys in a narrow window. They ran over them.
- A `CyberdeckDescriptionList` puts a value under its term where large text leaves it no room beside it. It ran out of its
  frame.
- The words of `CyberdeckSlideToConfirm` and `CyberdeckHoldToConfirm` stand exactly where a button's do. They were a
  fraction of a pixel off.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- In a `CyberdeckStatusStrip` the name of a readout and its value have one size. The name was smaller.
- Under a mouse a tab of `CyberdeckTabBar` and a place in a `CyberdeckScaffold`'s bar or rail show their names in full
  ink, and nothing is laid under or drawn round them; a `CyberdeckSegmentedButton` stays as it is. A press shows as before.
- A hint too long for an empty `CyberdeckTextField` that grows (`minLines: 1`) ends in an ellipsis. It ran out of the
  field.

## 5.8.0

### Added

- `CyberdeckSlideToConfirm` and `CyberdeckHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may
  take its time and may fail: the part shows both.
- `CyberdeckMentions` round a text field: people after @, commands after /, each one piece of the text.
- `CyberdeckThumbnail` and `showCyberdeckImageViewer`: a picture opens out of its small one. Page to the next, zoom in,
  or pull it away to close it.
- `CyberdeckBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `CyberdeckThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `CyberdeckTextField.suggestion`: how the text could go on, quieter than what is typed.
- `CyberdeckDataTable.detailBuilder`: rows that open to show more under them.
- `CyberdeckMeter.parts`: a meter of several parts, each in a colour of its own, picked by a pointer, a tap or the arrow
  keys.

### Changed

- The documentation calls this design system Cyberpunk now. The package and its classes keep their names.

### Fixed

- `CyberdeckDataTable`: the heading and the numbers of a numeric column stand at its end.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A `CyberdeckPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as
  in a preview. It asked the device alone.
- A bottom sheet with a long content, over the keyboard, keeps clear of a phone's status bar. Its title went behind the
  clock.

## 5.7.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `CyberdeckSwap` (a word or an icon
  changes where it stands), `CyberdeckAnimatedRows` (rows come, go and move over), `CyberdeckCounter` (a number moves to
  its new value digit by digit), `CyberdeckArrivingText` (text that arrives in pieces, without moving what is already
  there), `CyberdeckFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `CyberdeckWorkMark` (waiting, working, needs you, paused, done, failed), `CyberdeckCodeBlock` (lines with numbers,
  additions, removals and copying) and `CyberdeckSoundBars` (a recording drawn as bars, to move through or as it is
  made). Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's
  language and a slot in the theme.
- `CyberdeckTimelineItem.mark` puts a mark of your own, such as a `CyberdeckWorkMark`, on the line.
  `CyberdeckHoverCard.controller` opens the card from a press as well, where there is no pointer.
- `CyberdeckLineChart`, `CyberdeckBarChart` and `CyberdeckAreaChart` take `formatY`, which writes a value on the axis,
  in the readout, in the table and for a screen reader: "3 h", "$1,200".

### Fixed

- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.6.0

### Deprecated

- `CyberdeckThemeData.night` and `.day`, and `CyberdeckColors.night` and `.day`, are `.dark` and `.light`, as in the
  other looks. The old names still work, and `dart fix --apply` renames them.

### Fixed

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. A popover's content scrolls where it has no room.
  Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Cyberdeck: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`,
  a part's `textStyle` or a part's theme. They were looked for in `cyberdeck_ui` and drawn in another font. To name one
  of Cyberdeck's own fonts, write it in full: `packages/cyberdeck_ui/Share Tech Mono`.
- What a dialog holds keeps its state once the dialog is open. It began again: a field in it lost its text and its
  focus.
- `CyberdeckSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.
- The corner brackets of the keyboard's focus are longer and thicker on a chosen list row. Its own frame hid most of
  them.

## 5.5.0

### Added

- `CyberdeckThemeData.lineGlow`: how strongly the edges glow under `lineStyle: CyberdeckLineStyle.glow`. 1 by default, as
  before; 2 is a wide neon tube, 0 the bare line. `CyberdeckCutBorder.glow` sets it for one outline.

### Fixed

- The calendar of a date, date range or date and time field scrolls inside its frame where the window is too short for
  it. On a phone on its side it showed a week or two, and the rest of the month was out of reach. It opens with the
  chosen day's week in view, or today's.
- `CyberdeckListTile.trailing` stands under the words, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter value at a large text size. The title broke inside its word beside it. A
  row with room for both looks as it did. Asks for ui_core ^3.12.0.

## 5.4.0

### Added

- `CyberdeckInputGroup.keyboardType`: the keyboard a phone shows for the group, such as the number keyboard for a
  figure. It always showed the text keyboard.

### Fixed

- `CyberdeckInputGroup`'s label names its text field for a screen reader, as a text field's label does. On the field a
  screen reader heard only the value.
- `CyberdeckMeter` puts its readout under its label where the two don't fit side by side. A long readout (German at
  twice the text size) overflowed the line.
- `CyberdeckTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`),
  not the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none.
  Asks for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `CyberdeckMessageBubble` draws a read message's ticks in the line colour, as the look's links, not the information
  blue the palette uses nowhere else.
- CyberdeckPageDots keeps one even gap round every dot: where the dots take a tap, the current page's longer dot had
  less room either side than the others, and the row stood off its centre.
- `CyberdeckScaffold.header` stands in a band as tall as an app bar's row, as far down, on its middle as the bar's title
  is, so the side column's name reads on one line with the page's title beside it.
- `cyberdeckCaps` sets a `Text.rich` in capitals span by span, its widgets as given, so a tab's name with a badge after
  it (`CyberdeckTabBar`) reads in the same capitals as one without, selected or not. A screen reader still hears each
  span as written.
- `CyberdeckFileUpload` centres its heading and help line as its glyph and key are: a help line that wraps keeps each
  line to the middle instead of the start.
- `CyberdeckDialog.capitals` (default true): false shows a `Text` title as written, for a name such as a file's, which
  is data and keeps its own case.
- `CyberdeckSelect`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker` and `CyberdeckTimePicker` wear the corner clamps
  `CyberdeckTextField` wears when `CyberdeckEffects.frameBrackets` is on, as its documentation says fields do, so the
  fields of one form share one frame.
- `CyberdeckFileUpload.dragging`: an app that takes drops sets it while a file is over the zone, and its dashes take the
  rail colour.

## 5.2.3

- `CyberdeckTagInput`'s field carries its label: on the field a screen reader hears what it is for (`labelText`,
  or the `label` widget's words), not only its placeholder, and the drawn label is silent so the name is said once.

## 5.2.2

- `cyberdeckLoadFonts` loads the Lucide icon font Cyberdeck's parts draw their glyphs in, as well as its faces, as
  `comicLoadFonts` does. A test that loads the faces drew each glyph as an empty box.

## 5.2.1

- Legends, chart labels and initials printed in capitals follow the language in force: a Turkish or Azerbaijani i keeps
  its dot (İ), and Greek capitals drop their accents. `cyberdeckCaps` reads it (a Text's own locale first). A screen
  reader hears the words as written. Asks for ui_core ^3.7.0.
- `cyberdeckLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.
- A screen reader says a name once, not twice, for a disclosure, a link, a breadcrumb, a menu's row, an avatar and a
  media plate without its picture. An avatar with a `semanticLabel` says that name without its initials.

## 5.2.0

- New `CyberdeckGauge`, `CyberdeckHeatmap` and `CyberdeckScatter` on ui_core's `RawGauge`, `RawHeatmap` and
  `RawChart` (nearest picking), in the HUD's language. The gauge is a ring of flat, square-ended segments, those up to
  the reading lit in the fill (with `low`, `high`, `optimum`: success, warning, danger by zone), the reading in the
  figures and the label in the deck's lettering; one screen-reader node, no focus. The heatmap sets each value as a flat
  cell in a step of the first series' ink on a HUD panel, an empty cell as an empty slot, a legend of five steps; the
  arrows move a cell at a time past empty ones, Home and End to a row's ends (with Control the grid's). The scatter sets
  each point as the line chart's node, a shape per series, over dashed rules with solid axes and bracketed corners. The
  picked cell or node lights in the focus colour, bracketed, and a block of it reads the value; the deck's brackets mark
  the keys' place. Both take `interaction` (`dragOnly` leaves a tap to a card) and `onShowTable`.
- New `CyberdeckTour` and `CyberdeckTourStep` on ui_core's `RawTour`: a step at a time, each part cut out of the dim
  in a spotlight with a panel's cut corners, edged as a panel is, and the popover's cut panel beside it (flipping when
  its side lacks room, mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next
  or Done as a text button, a button and the primary button. Next takes the first focus, Tab stays in the panel,
  Escape skips and the focus returns; each step is announced with its place.
- New `CyberdeckRulerPicker`, `CyberdeckDialPicker` and `CyberdeckDateTimePicker` on ui_core 3.5.0's
  `RawRulerPicker`, `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`. The ruler slides a scale of vernier
  ticks and mono figures in a cut well under a needle of the fill ink capped with the slider's diamond; a fling settles
  on a step. The dial is the slider's rail bent round, its ticks outside it, to the slider's diamond thumb. Both are
  sliders to a screen reader and step with the arrows, Page Up and Page Down, Home and End; the focus sets the pips;
  inside a field in error they take the danger ink. The date-time picker types a day and a time in the time picker's
  well (the time moves under the day where both do not fit); its calendar key opens a panel with the month, an Enter
  time well, Cancel and OK: OK, or Enter in the time, commits both at once; Escape drops them.
- New `CyberdeckAccordion<T>`: disclosures in one cut panel with 1 px rules between, one or several open (`multiple`,
  `collapsible`), held by the caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up
  move between the headings, round the ends, Home and End to the first and the last; each is a heading to a screen
  reader.
- New `CyberdeckCheckboxGroup<T>`: a box per option under one label, its help or error under them; `selectAllLabel`
  adds a box over the options, mixed while only some are checked. In error each box says it is invalid.
- New `expanded`, `onExpansionChanged`, `value` and `headingLevel` on `CyberdeckDisclosure`. A screen reader now hears
  its header as expanded or collapsed (it said selected).
- New `semanticLabel` on `CyberdeckButtonGroup`, now a toolbar: one Tab stop, the arrows move within (mirrored right
  to left), Home and End go to the ends.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `CyberdeckStat`: one figure on a cut card, its label in the caption's capitals, the figure in the condensed
  figure face, the change a tag whose mark and text colour say good or bad news (whichever way a rise counts), a
  sparkline of its history, the footnote a read-out; `hero` puts it on the hero card. A figure too long for its card
  shrinks with its baseline, so stats in a baseline row line up. One sentence to a screen reader; with `onPressed` the
  card is a button. On ui_core 3.5.0's `RawStat`.
- New `CyberdeckMessageBubble`: a message on a flat cut block, theirs the surface on a rule, yours the fill text
  colour, close together within a run; the sender over a run in capitals, the time and status (glyph and words) under
  it as a read-out; a message that failed is edged in the danger text colour, says so and offers Try again. One
  sentence to a screen reader. On ui_core's `RawChatMessage`.
- `CyberdeckSparkline.interaction`: on a card that opens on a tap, `RawChartInteraction.hoverOnly` leaves the tap to
  the card (ui_core 3.5.0).
- `RawMenuEntry` is exported with `CyberdeckContextMenu`, which takes it.
- HUD charts: the first series in the fill with its edge, dashed rules and 8 corner brackets, labels in capitals where
  the theme letters in capitals, the picked bar or point in the focus colour; columns 4 to 40 wide; nought draws a
  stub.
- Tab shows the deck's focus brackets round the bar or point the keys are on (the first before an arrow), and the
  donut outlines its slice; the picked reading shows on a block of the focus colour at the plot's far top.
- New `showTableToggle` and `labelHeader` on `CyberdeckLineChart`, `CyberdeckAreaChart`, `CyberdeckBarChart` and
  `CyberdeckDonutChart`: a "Show data table" `CyberdeckDisclosure` under the chart opens its values as a table drawn
  in the look's table style, with `labelHeader` over the first column. A screen reader's "Show data table" action
  opens the same table whether or not the toggle is on.
- The names along a chart's foot thin out evenly where they don't all fit, never one over the next, and stay inside
  the chart; `CyberdeckHeatmap`'s row names do the same at large text. A long slice name takes a second line in
  `CyberdeckDonutChart`'s key.
- `CyberdeckBadge` writes its count in the reader's digits (١٢ in Arabic).
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge. The words along the axes of a line, area or bar chart follow
  the reader's text size.
- A chart's values and `CyberdeckAvatarGroup`'s overflow count stand in the reader's digits.
- `CyberdeckRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no
  two numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `CyberdeckGauge` and a `CyberdeckDialPicker` keeps its own size however long it is: it wraps onto a
  second line or ends in an ellipsis.
- A `CyberdeckLink` wider than its line wraps; it ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- A `CyberdeckTabBar` takes another number of tabs; it threw when the number changed.
- Buttons, split buttons, toggle groups, segmented controls, text and number fields, input groups, selects and the
  date and time fields grow with the reader's text. They kept close to their own height while the text doubled, so at
  200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it from another. Each takes the
  room its line gains, so the controls of a row stay one height, and at the normal text size each is as tall as it
  was.
- A `CyberdeckTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and
  Next always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the
  top of its words.
- The mark of a `CyberdeckRulerPicker` ends above its numbers; it ran into the number it picked.
- Where the labels along the foot of a `CyberdeckScatter` don't all fit, every second or every third stands, one step
  all along; they were left out unevenly.

## 5.1.0

- The select, the date and date-range pickers, the input group, the number field and the time picker close their well
  with the hatched "!" tab in error, as the text field always has.
- Every part that takes input shows an error: a part inside a `CyberdeckFormField` in error takes the danger rim and
  tab, the checkbox and each radio the danger rim, the file upload a danger dashed edge. New `errorText` on
  `CyberdeckNumberField`, `CyberdeckRadioGroup`, `CyberdeckTimePicker`, `CyberdeckDateRangePicker`,
  `CyberdeckFileUpload`, `CyberdeckCombobox` and `CyberdeckTagInput` shows the message under the part.
- The node the keyboard reaches says it is invalid: the textbox of a text field, password field, text area or input
  group, the select's and the date pickers' button, each radio and the file upload's choose button.
- Focus pips keep the focus colour in error, so focus reads against the danger rim, and every part keeps its focus as
  an error comes.
- Held under a finger, a breadcrumb link takes the text's ink, a page chip its press wash, and the disclosure header and
  tree rows a deeper wash. Under the pointer or held, a page chip and the split button's menu half show by night as
  by day.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.2

- A select's field, a date's and a date range's field, a calendar's day, a page's dot, a number field's steppers, a
  radio and a data table's rows and headings answer the pointer and a press: the part is outlined in the line's ink
  and takes the text's ink over it, deeper while pressed, as a checkbox's box does. Before, they showed nothing until
  the choice landed.
- A place of the navigation bar or rail is outlined under the pointer and a press, as a button is: its tint alone
  was hard to see.
- The field being typed in takes the line's ink and a heavier stroke with its pips, as a select's field does.
- The keyboard's pips stand round a page's dot and a data table's heading that sorts; neither showed focus.
- The remove mark of a tag input's chip shows the hand.
- A wheel picker shows the keyboard: pips stand at the corners of the band its choice stands in. It showed nothing.
- A calendar's day is pipped only while the calendar holds the keyboard. The pips stood on the chosen day at rest,
  so Tab onto the calendar, a date picker's or a date range's changed nothing.
- A number field's number, a field with add-ons and a code's boxes take the text field's tint under the pointer.
  Before, they showed the pointer's text cursor alone.
- A carousel shows the keyboard's pips at its frame's cut corners while the keys hold its slides. Its first Tab stop
  showed nothing.
- The grip of a reorderable list's row is pipped while the keyboard holds it. Only its dots took the focus colour,
  too small a mark to find.
- A scroll area shows the keyboard: pips stand at its corners and its thumb lights while the keys hold it. Its Tab
  stop showed nothing.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.1

- A text field, a search field or an input group inside a banner, an app bar's actions or a box an app labels is a
  node of its own for a screen reader, named by its own words, as every other control is. The box's node took it in,
  with the box's words as its name.

## 5.0.0

Cyberdeck on ui_core alone, without Material: cyberdeck_ui no longer depends on material_ui or cupertino_ui,
`CyberdeckApp` and `CyberdeckTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated
are gone. Nothing Cyberdeck draws changes. Cyberdeck joins the family's 5.0, its one planned major: every breaking
change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `CyberdeckApp` and `CyberdeckTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `CyberdeckApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const CyberdeckApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: ShelfHome(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** cyberdeck_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through cyberdeck_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `CyberdeckColors.ground`,
  `ink`, `inkMuted`, `inkFaint` and `lineInk` are `background`, `text`, `textMuted`, `textFaint` and `lineText`;
  `CyberdeckInsideClipper.rim` is `borderWidth`; `CyberdeckPipSpec.faceInset` is `surfaceInset`;
  `CyberdeckPips.onFaceColor` is `onSurfaceColor`; `CyberdeckSelectItem.words` is `effectiveSemanticLabel`;
  `cyberdeckChosen(restInk:)` is `restColor:`; `cyberdeckStateEdge(ground:)` and `cyberdeckStateSide(ground:)` are
  `background:`; `cyberdeckAppRim`, `cyberdeckFaceSize`, `cyberdeckFocusOnFace`, `cyberdeckButtonFace`, `cyberdeckWords`
  and `cyberdeckWordsOf` are `cyberdeckAppBorder`, `cyberdeckIndicatorSize`, `cyberdeckFocusColorOn`,
  `cyberdeckButtonColors`, `cyberdeckText` and `cyberdeckSemanticLabelOf`; `CyberdeckButtonFace` is
  `CyberdeckButtonColors`; and `CyberdeckCheckFace`, `CyberdeckRadioFace`, `CyberdeckSwitchFace`, `CyberdeckTabFace` and
  `CyberdeckFace` are `CyberdeckCheckIndicator`, `CyberdeckRadioIndicator`, `CyberdeckSwitchIndicator`,
  `CyberdeckTabSurface` and `CyberdeckSurface` (classes now, no longer typedefs).
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu; a reorderable list's actions, say, are now read in the reader's
  language.
- **Required again.** `CyberdeckColors(background:, text:, textMuted:, textFaint:, lineText:)` and
  `cyberdeckChosen(restColor:)` are required, as their old names were in 4.0.

### Also

- A page a `CyberdeckPageRoute` or a `CyberdeckPage` raises is a route scope for screen readers, as a
  `MaterialPageRoute`'s is; in 4.x it was not.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view at a large text size it ran past the bottom.

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `CyberdeckColors.ground` is `background`, `CyberdeckColors.ink` is
  `text`, `CyberdeckColors.inkMuted` is `textMuted`, `CyberdeckColors.inkFaint` is `textFaint`,
  `CyberdeckColors.lineInk` is `lineText`, `CyberdeckInsideClipper.rim` is `borderWidth`, `CyberdeckPipSpec.faceInset`
  is `surfaceInset`, `CyberdeckPips.onFaceColor` is `onSurfaceColor`, `CyberdeckSelectItem.words` is
  `effectiveSemanticLabel`, `cyberdeckChosen(restInk:)` is `restColor:`, `cyberdeckStateEdge(ground:)` is
  `background:`, `cyberdeckStateSide(ground:)` is `background:`, `cyberdeckAppRim` is `cyberdeckAppBorder`,
  `cyberdeckFaceSize` is `cyberdeckIndicatorSize`, `cyberdeckFocusOnFace` is `cyberdeckFocusColorOn`,
  `cyberdeckButtonFace` is `cyberdeckButtonColors`, `cyberdeckWords` is `cyberdeckText`, `cyberdeckWordsOf` is
  `cyberdeckSemanticLabelOf`, `CyberdeckCheckFace` is `CyberdeckCheckIndicator`, `CyberdeckRadioFace` is
  `CyberdeckRadioIndicator`, `CyberdeckSwitchFace` is `CyberdeckSwitchIndicator`, `CyberdeckTabFace` is
  `CyberdeckTabSurface`, `CyberdeckFace` is `CyberdeckSurface` and `CyberdeckButtonFace` is `CyberdeckButtonColors`.
- The API docs use plain Flutter words: background, text colour, surface, indicator, overlay.
- **Text fields on ui_core's `RawTextField`**, with Cyberdeck's own selection menu (`CyberdeckTextSelectionMenu`),
  handles (`CyberdeckTextSelectionControls`) and lens (`CyberdeckTextMagnifier`), where 4.0.0 showed Material's and
  Cupertino's. The menu speaks the app's language (ui_core's words), where 4.0.0 said English.
- **`CyberdeckTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` a
  `PageTransitionsTheme(builders: cyberdeckPageTransitions)` if you want Cyberdeck's.
- `CyberdeckApp`, `CyberdeckHost` and `CyberdeckTheme` still install Material's and Cupertino's words for your own
  Material and Cupertino widgets; 5.0 stops, and an app with them adds flutter_localizations' delegates itself.

## 4.0.0

Cyberdeck on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await cyberdeckLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** cyberdeck_ui depends on `ui_core` alone. Take `cyberdeck_ui: ^4.0.0`. Nothing cyberdeck_ui draws or does changes.
- **`cyberdeck_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:cyberdeck_ui/cyberdeck_parts.dart`. Nothing else it carried has a replacement. `cyberdeck_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **`cyberdeckInventory` and `CyberdeckInventoryGallery` are gone.** The component checklist has no replacement.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- Scrolling tabs keep their labels clear of the edge chevrons and show an ellipsis when a label exceeds the remaining width.

## 2.1.1

- A plain app side keeps the error colour and fades the app ink on disabled controls at the requested width. A state-specific side or edge can supply its own colour.

## 2.1.0

- Every part honours its style; choices and controls at an app's size; nested fills run concentric; helpers for an
  app's own parts; presets with range.

## 2.0.0

- 2.0: make Cyberdeck yours; the look's signature, as options on the theme; the look's edge as a border; words as
  widgets; a style for every part; nothing is held to a band or moved to meet a ratio; five presets as code; painters
  for a part of your own; smaller changes; requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).

## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's;
  `CyberdeckApp` and `CyberdeckApp.router`; `CyberdeckHost`, and so `CyberdeckApp`, paints the theme's ground under
  the app.

## 0.2.0

- Requires ui_core 0.9.0, the API ui_core 1.0 keeps; the main library exports Flutter's widgets
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do; the README is on the family's template.

## 0.1.1

- The bar chart mirrors in RTL; a dialog's diamond stays on its title's first line when the title wraps; nothing of
  the phone bar shows on a pushed page once the bar has stepped away; a control in a labelled `CyberdeckFormField` is
  heard once.

## 0.1.0

- Initial release of `cyberdeck_ui` on `ui_core` `^0.8.8`; six night-first palettes, each with a designed day
  edition.
