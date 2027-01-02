## 5.18.0

### Fixed

- `flutter build web` no longer stops in some apps with "The compiler crashed: RangeError".

## 5.17.0

### Added

- `ComicDevice` gives a computer sizes of its own. With `desktop` controls and rows of a menu are 40 high and not 48.
  With `mobile` they are as large as before, and a mouse gets the room of a finger too, for a till or a screen on a
  wall. Set `device` on `ComicApp`, on a `ComicHost` or in `ComicThemeData`; `ComicDevice.adaptive(context)` asks the
  device. Without it nothing changes, and a `density` still sets the sizes whatever the device is.
- `ComicContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `ComicDatePicker`, `ComicDateField`, `ComicDateRangePicker` and `ComicCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `ComicTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens a panel.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `ComicSparkline`, `ComicPageDots`, `ComicStepProgress`, `ComicTimeline`, `ComicMeter` and
  `ComicBadge` after the name, such as "Storage, 70%". It read the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.16.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `ComicPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A `ComicTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A screen reader hears the error of a `ComicTextField`, a `ComicSelect`, a `ComicFileUpload` and a `ComicInputOtp` once
  as it comes, and stays in the field meanwhile. It needs ui_core 3.28.0.
- A screen reader hears the name of a dialog, a drawer and a `ComicBottomSheet` as it opens, and on a computer the
  keyboard focus goes into it. It needs ui_core 3.28.0.
- On a phone held sideways a `ComicNavigationRail`, a `ComicNavigationDrawer` and the side of a `ComicAppShell` keep
  clear of the notch. It lay over the icons.

## 5.15.0

### Added

- The skill `comic-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `ComicMentions` opens and closes with a movement, as that of a `ComicSelect` does. It was there and gone
  at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- The first toast makes room for the second with a movement. It jumped.
- The README's table names only components the package has. It also listed a floating action button and a colour
  picker.

## 5.14.0

### Deprecated

- `ComicMotion.exit`. No component uses it: what closes goes back on the curve it came with. It goes in 6.0.

### Fixed

- A `ComicReorderableListView` of `ComicListTile`s has one line between two rows. It had two, one under the other.
- A dialog, and a sheet in the middle of a window, is gone as soon as it has closed. It stood there for a tenth of a
  second more, over the page it had led to.
- The list of a `ComicCombobox` and of a `ComicMultiSelect` opens and closes with a movement, as that of a `ComicSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times. The plus and the minus of a
  `ComicNumberField` go on while the key is held.

## 5.13.0

### Added

- A finger or a mouse can push the knob of a `ComicSwitch` to the other side, also in a `ComicSwitchRow`. Letting go
  past the middle turns it, and so does a quick push. A tap turns it as before.
- An app can say one text of Comic in other words and keep all others in the user's language. Extend
  `ComicLocalizationsEn` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same with
  `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs ui_core
  3.24.0.

### Changed

- All texts of Comic are now in the 30 languages of ui_core, such as "Drop files here", "You are here" and "Average".
  Some of them were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and
  texts you give yourself still come first. It needs ui_core 3.24.0.
- Tab closes an open `ComicMenuAnchor`, a `ComicSelect` or a menu of `showComicMenu` and goes on to the next control,
  and Shift+Tab goes back to the button that opened it. Tab went round in the menu before.
- Escape in a `ComicSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `ComicSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `ComicSlider` or `ComicRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `ComicNavigationBar`, a `ComicNavigationDrawer` and a `ComicNavigationRail` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `ComicAppShell`. It needs ui_core 3.24.0.

### Deprecated

- `ComicTextField.nameOnly`. It has no effect. It goes in 6.0.

### Fixed

- The text in a `ComicInputGroup` starts where that in a `ComicTextField` does, with every border width and density.
  It was 2.5 px or more further in.
- An icon at the start of a `ComicInputGroup` and the text after it are where they are in a `ComicTextField`. They were
  4 px further out.
- Page Up and Page Down move a `ComicSlider` by a tenth of its range.
- In a menu the same letter typed again goes to the next item that starts with it.
- In a `RawToolbar` of ui_core the keyboard reaches the control after a `ComicSlider` or a `ComicSegmentedButton`: Tab
  goes on to it. Before, it left the toolbar.
- A screen reader reads the note of a `ComicRadio` and of a `ComicChoice` as a hint. It read only the label.
- A disabled action in a `ComicActionSheet` takes the border from the sheet's own style. It took the one from the theme's
  `sheetStyle`.
- The list of a `ComicMentions` has the corners of its style. They were always 16.
- A `ComicThought` with a style keeps its capital letters.
- `ComicAreaChart` and `ComicBarChart` have a `style`, as `ComicLineChart` has.
- A `ComicButton` with `isDestructiveAction` takes the theme's `buttonStyle`, as every button with an outline does. It
  took `filledButtonStyle`.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger or a mouse hits the cross of a tag in a `ComicMultiSelect` over 40 x 36 px, or 40 x 40 between two lines of
  tags. It was 32 x 32.
- A dialog, a toast, and a sheet in the middle of a wide window, are gone as soon as their movement ends. They stood
  there for up to a sixth of a second longer.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `ComicTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `ComicMenuAnchor` or a `ComicPopover` is open, on the button that opens it.
- A screen reader no longer says "not selected" on every row of a menu that has no choice.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- In another language than English, a screen reader says what a star of a `ComicRating` does, as "Mit 3 von 5 bewerten".
  It said the same as for the rating, "3 von 5".

## 5.12.0

### Added

- `RawStatGroup`: put it round `ComicStat`s that are beside each other, and their numbers have the same size.
- `ComicSelectField.maxLines`: how many lines the value can take, for one that must not be cut off, such as a range of
  dates.
- The skill `comic-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior` now, so you don't have to import ui_core for it.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- Pages with pen lines and halftone dots scroll more smoothly in a phone's browser: `ComicPen`, `ComicLines`,
  `ComicCrosshatch`, `ComicDots` and `ComicStipple`. They look the same, but the grains of a `ComicStipple` are in other
  places.

### Fixed

- The space between the steps of a `ComicBreadcrumb` is even now, also beside a short one.
- A time in a `ComicDateTimePicker` has no gaps between its digits any more: 8:30, not 8 : 30. A press beside them goes
  to the nearest part.
- In the list of a `ComicSelect` that a click opened, the first press of an arrow key seemed to do nothing. Now it moves
  on from the selected row, and in a `ComicMenu` from the chosen item.
- From right to left the hint of an empty `ComicTextField` moves in a little as the caret shows, as it does from left to
  right.
- The numbers of a `ComicPagination` and the labels of a `ComicSegmentedButton` change colour as the yellow comes to
  them. They changed before it was there, dark on the dark background in dark mode.
- The lists of a `ComicCombobox` and a `ComicMultiSelect` look and work like that of a `ComicSelect`: the row under the
  mouse is shaded, and the row that the arrow keys are on has a pattern inside its outline. A list that opens upwards
  has the same gap to its field as one that opens downwards.
- A press beside the tags of a `ComicMultiSelect` goes to its field. Only the row that you type in took it before.
- With compact density a `ComicInputGroup`, a `ComicNumberField` and a `ComicMultiSelect` are as high as a
  `ComicTextField`, 40. They were 44.
- A `ComicIconButton` in a `ComicTextField` or a `ComicInputGroup`, and a `ComicButton` in a `ComicTextField`, covered
  the field's thick line. Now they are smaller there and leave it free, and the space after them is the same as above
  them. It was larger.
- A `ComicTextField` of several lines didn't show its `leading`, `prefixText` and `trailing`. Now the first two are on
  its first line and `trailing` is on its last.
- A screen reader outlines the whole of a `ComicInputGroup` and of a `ComicMultiSelect`, with the thick line. It
  outlined only the inside.
- At 200 % text size a `ComicInputGroup` and a `ComicMultiSelect` grow as a `ComicTextField` does. They stayed 48.
- An `IntrinsicHeight` round a row of `ComicStat`s threw an error. Now it makes them equally high.

## 5.11.1

### Fixed

- The corners of a `ComicBalloon`, and so of a `ComicMessageBubble`, are at most the theme's corner scale's
  `fullMaxRadius`. They were 24, whatever the scale. An oval, a cloud and a shout keep their form, and a balloon's
  `shape` its own corners.
- The arrow of a `ComicSelect` turns up while its list is open, as a `ComicCombobox`'s does.
- The icons in a `ComicButtonGroup` too narrow for its buttons keep their size: the widest button gives first, and the
  room beside its words before the words. With large text on a phone they were drawn a third as large.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 5.11.0

### Changed

- On a tablet the button in a `ComicScaffold`'s footer stands at the end of the page, as it does on a computer. It stood
  at the start.
- A menu `showComicMenu` or a `ComicMenuAnchor` opens is as wide as its words, from 180 to 320. It was always 320. A
  list that opens from a field is as wide as the field, as before, and `ComicMenu.style` sizes a menu as before.

### Fixed

- An entry is drawn as given in a `ComicContextMenu` and a `ComicMenuBar`: in the bar its `leading` and its
  `labelWidget`, in the context menu its check and the arrow of a submenu. They were left out.
- A press on a `ComicMultiSelect` or a `ComicInputOtp` no longer reaches what lies behind it.
- The words of a menu start at one edge as soon as one of its entries has an icon: `ComicMenu`, `ComicContextMenu`,
  `ComicMenuBar` and `ComicSplitButton`. Those without one started further out.
- The words and icons in an open dialog or sheet follow the app's theme when it changes. They kept the colours of the
  one it was opened in.
- With less motion a page that closes is gone within 100 ms. With an iPhone's Reduce Motion it stood there unchanged for
  110 ms.

## 5.10.0

### Added

- A skill for coding agents, `comic-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Comic, and a checklist. `dart run skills@ get --skill comic-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showComicBottomSheet`, `showComicActionSheet` and `ComicBottomSheetRoute` sets the width; null keeps them at the
  foot of every window.

### Fixed

- `ComicSlideToConfirm` fills its track to the far side of the knob, and all of it once the knob is at the end. The
  fill stopped half-way under the knob.
- `ComicSplash` with its title low keeps the title clear of the burst: a long one wraps beside it, or stands below it
  in a taller panel. It ran under the burst.
- `heroSize` sizes a title that stands low too. It sized only one that stands high.
- In dark mode the title of a `ComicSplash` stands on the colour of its `ComicArtBand`. A darker box lay behind it.
- `package:comic_ui/comic_ui.dart` exports ui_core's `RawCarouselController`, `RawRadioGroupTraversal` and
  `RawTextField`, which the README and the docs tell a page to use. It had to import ui_core for them.
- A `ComicBurst` stays a burst when a change of the window's width builds the page's other layout. It turned into a small
  stamp and stayed one.
- The count of a `ComicBoard`'s column stands on a clear ground while a card is over the column. The dots ran through
  it.
- The action of a `ComicSnackBar` stands on the line of its message, two pixels higher than it did. Beside several lines
  it stands in their middle, and so does the mark, which stood at the first.
- A `ComicSnackBar` with a title and an action no longer throws while it is laid out in a debug build.

## 5.9.0

### Added

- `namedRanges` on `ComicDateRangePicker` and `showComicDateRangePicker`: ranges to choose by their names, "Last 7
  days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `showComicMenu` takes an `align`: the menu of a control at the end of a page may end where the control does. It ran
  past the page's edge.

### Changed

- Needs ui_core 3.18.0, which has what `ComicTooltip` did by itself: a tooltip that repeats its control's name is heard
  once.
- The count at the head of a `ComicBoard`'s column ends where its cards do. It stood 4 further out.
- A mouse lays nothing under a name of a `ComicTabBar`, a `ComicSegmentedButton`, a `ComicNavigationBar` or a
  `ComicNavigationRail`. A press and the keyboard's focus show as before.

### Fixed

- On a phone `ComicCalendar` is as wide as the page. It left room at one side.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- On a narrow phone a `ComicTabBar` still ends with the page where tabs of one width would cut a name: each is as wide as
  its name and an even part of what is left. The bar stopped short of the page's edge.
- A `ComicTabBar` with a `padding` of its own is measured with it: four tabs that fit a phone stand still there, where
  they scrolled as if they kept Comic's 16.
- An oval, a cloud and a shout hold what they say on any number of lines: the body squares its corners round the words,
  which ran over its edge from the second line on. A short line is drawn as before.
- A `ComicTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A snack bar is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- The action of a snack bar is as large as its message. It was lettered larger than the words beside it.

## 5.8.0

### Added

- `ComicSlideToConfirm` and `ComicHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `ComicMentions` round a text field: people after @, commands after /, each one piece of the text.
- `ComicThumbnail` and `showComicImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull
  it away to close it.
- `ComicBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `ComicComponentThemes` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `ComicTextField`: how the text could go on, quieter than what is typed.
- `ComicDataTable.detailBuilder`: rows that open to show more under them.
- `ComicShares` as a meter: `total` and `freeLabel` for what is left, `formatValue` for its amounts, `semanticLabel` for
  its name, and a part picked by a pointer, a tap or the arrow keys comes off the strip (`onActivePartChanged`). A fifth
  fill, `primary`.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- `ComicScaffold` stands over a phone's keyboard with its footer, so a field at the foot of the page stays in sight. An
  app that padded the page for the keyboard itself has the room twice until it takes that out.
- A `ComicPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in a
  preview. It asked the device alone.

## 5.7.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `ComicSwap` (a word or an icon changes
  where it stands), `ComicAnimatedRows` (rows come, go and move over), `ComicCounter` (a number moves to its new value
  digit by digit), `ComicArrivingText` (text that arrives in pieces, without moving what is already there),
  `ComicFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back), `ComicWorkMark`
  (waiting, working, needs you, paused, done, failed), `ComicCodeBlock` (lines with numbers, additions, removals and
  copying) and `ComicSoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed again
  midway without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the theme.
- `ComicTimelineEntry.mark` puts a mark of your own, such as a `ComicWorkMark`, on the line.
  `ComicHoverCard.controller` opens the card from a press as well, where there is no pointer.
- The package includes Recursive Mono in its casual cut, a fixed-width typeface, for `ComicCodeBlock`. On the web,
  Flutter has none of its own. Your app's own still wins, in the theme or on the block.

### Changed

- `ComicDatePicker`, `ComicCalendar` and `ComicDateRangePicker` begin their weeks on the day the reader's language
  begins them on, a Sunday in American English. They always began on a Monday; `firstWeekday: DateTime.monday` keeps
  that, and an app that gives a day keeps its own.
- `showComicDateRangePicker` shows two months side by side where the window has the room for them.

### Fixed

- The date range dialog is as wide as its months: the month stood at the start of a wider dialog, with empty room beside
  it. Of several months only the first has the arrow back and only the last the one on.
- A scroll view's bar in dark mode is drawn in the light contour: it was black on black.
- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- What a `ComicPanelSwitcher` holds goes on once its panel stands: it began again, a field in it losing its text and its
  focus. A row's trailing widget of the app's own keeps its state too.
- The faces of a `ComicAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size. A
  small group's count keeps its figure: it was cut to "+". The count at its end reads "+2" from right to left too; it
  read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.6.0

### Deprecated

- `ComicColors.nightLine` is `darkModeLine`, and `comicLampNightLine` is `comicLampDarkModeLine`. The old names still
  work, and `dart fix --apply` renames them.

### Fixed

- `ComicNavigationDrawer`, beside a page or raised with `showComicNavigationDrawer`, always leaves a phone at least 56
  of the page, to press on. Raised it left 45 on a phone 320 wide, and beside a page 16.
- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a sheet or a side sheet scroll
  together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Comic: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`, a
  part's `textStyle` or a part's theme. They were looked for in `comic_ui` and drawn in another font. To name one of
  Comic's own fonts, write it in full: `packages/comic_ui/Bangers`.
- Right-to-left words in Comic's lettering stand in its text typeface, as its documentation says: the name was built
  with the package twice, and an app's typeface of another package had none to fall back to.
- A row's `trailing` widget and what a `ComicPanelSwitcher` holds keep their state. Each began again, the first as the
  row found its place, the second as its panel stood: a field in it lost its text and its focus.
- `ComicSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. The app stopped responding.
- `ComicDivider` in a `Row` draws nothing, as Flutter's `Divider` does. The app stopped responding.
- A button that stands on its print jumps twice as far off it under the keyboard (4 px at the default depth). The step
  was hard to see beside a button without the focus.

## 5.5.0

### Added

- `ComicLocalizations.chooseDates`: the date range dialog's title. It comes in every language ui_core speaks; words of
  your own say their `chooseDate` until they give it.

### Fixed

- The date, date range and date and time dialogs show the whole week on narrow phones. At 320 wide Saturday and Sunday
  were out of view, and at 360 with larger text Sunday was. The seven days now share the width; the dialog's sides give
  way first, then large numbers shrink to fit. A `ComicDatePicker` in a narrow box does the same.
- A chosen day in a `ComicCalendar` keeps its whole outline on a narrow phone. The day beside it covered one edge.
- The date range dialog is titled "Choose dates" and says "Start date – End date" until a day is chosen. It said "Choose
  a date" twice.
- A bar chart's hard shadows follow `ComicThemeData.print`: its direction, depth and colour. They fell 3 px whatever it
  said.
- A `ComicThought`'s cloud is drawn in `ComicThemeData.pen`, at its weight and in its hand. It was always an even line
  of 2.5.
- A label that ends in an ellipsis keeps its letters whole: in chips, in a `ComicNavigationRail` and under a gauge's or
  a dial's figure. Its line cut off the feet of a g or a y, and the accents of capitals. Asks for ui_core ^3.12.0.

## 5.4.1

### Fixed

- A `ComicListTile` with an `action`, or a control in `trailing`, lights up whole: its press, hover and focus run under
  the control as far as a chosen row's plate. They stopped short of it.
- In the dark theme an outlined `ComicButton` or a `ComicIconButton` on a chosen row or a lamp panel keeps its own light
  letters or icon. They took the panel's black there and could not be read.
- A `ComicMenuAnchor`, `ComicSelect`, `ComicPopover`, `ComicHoverCard`, `ComicTooltip` or dialog opened from a chosen
  row or a lamp panel can be read in the dark theme: it comes up in the page's own colours. Its words were black on dark
  blue.
- `ComicListTile.style` applies to a row with a control in `trailing` too. It was dropped there.

## 5.4.0

### Added

- `ComicMeter.valueLabel`: a reading to show in place of the figure, such as the value against its goal ("118 h of 160
  h").

### Fixed

- `ComicMeter` writes its figure in the reader's digits and rounds a long fraction. It showed every digit
  ("118.33333333333333 h").
- `ComicTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `ComicFormField` reads a `ComicNumberField` as ui_core's field reads a stepper: its less and more keys keep a node
  each, under the field's node that names them and says its error, so Tab, a screen reader and, on the web, the
  browser's focus reach each key. In a field in error each key says it is invalid. They were merged into the field's
  node: Tab stopped on each while a screen reader and the browser stayed on the field.
- ComicTextField with `minLines` below `maxLines` starts as tall as a one-line field and grows with its words; it stood
  at the note box's 92 from the start. A field with no `minLines` is still a note box.
- A chosen `ComicListTile` with an `action` stands on one plate with it: the caption's fill runs under the action to the
  row's end, and the action reads in the plate's letters. The fill stopped at the row's end, clear of the action, so the
  row read as cut in two.
- A disabled `ComicIconButton` or outlined `ComicButton` draws its rim and its glyph or words in the disabled ink,
  flat, as a disabled filled button's words are. With no print and its own black rim, a disabled key read as one held
  down.
- `ComicDialog.lettered`: whether the title is set in capitals in the Bangers display face (the default). Pass false
  to show the title as written in the body font, for names such as file names; the dialog turned every title into
  capitals.
- `ComicFileUpload.dragging`: an app that wires its platform's drop sets it while files are over the well, which takes
  the fill an in-app drag gives.
- `ComicTabBar.semanticLabels`: what a screen reader hears for each tab where it says more than the tab's words, such as
  a count its widget draws as a badge ("Comments, 2 unread"). The words in `tabs` still size the tabs, so a phone's tabs
  no longer scroll while a count shows.

## 5.2.2

- A `ComicSelect`, or any menu `showComicMenu` opens, in a popover (a filter popover's select) leaves the popover
  open under its panel, and the choice holds. Picking closed the popover and the select with it, so the choice was
  lost. Asks for ui_core ^3.8.0.

## 5.2.1

- Lettering, tags, heads and initials printed in capitals follow the language in force: a Turkish or Azerbaijani i keeps
  its dot (İ), and Greek capitals drop their accents. `comicText` takes `capitals`; `comicUpper`, `comicDisplayFor`,
  `comicMarkedLeading` and `comicMarkedPitch` take an optional `locale`. A screen reader hears the words as written, and
  a person's name without the letters. Asks for ui_core ^3.7.0.
- `comicLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- New `ComicGauge`, `ComicHeatmap` and `ComicScatter` on ui_core's `RawGauge`, `RawHeatmap` and `RawChart` (nearest
  picking), inked as Comic's bars and line marks. The gauge is a band round at both ends, the part up to the reading in
  the bar's fill and halftone dots with an ink line where it ends (with `low`, `high`, `optimum`: the status tones,
  flat); one screen-reader node, no focus; its own width, through `comicOwnSize`. The heatmap prints each value as
  Ben-Day dots of the first series' colour in five steps, the greatest solid, each cell outlined in ink, a legend of the
  five steps; the arrows move a cell at a time past empty ones, Home and End to a row's ends (with Control the grid's).
  The scatter sets each point as the line chart's mark, a square, a diamond or a dot per series, over dashed guides and
  a 2-pixel ink baseline. The picked cell or mark pops off its print, flat in the primary colour, and a plate reads it;
  with the keys on it the whole chart pops, as Comic's focus does. Both take `interaction` (`dragOnly` leaves a tap to a
  card) and `onShowTable`.
- New `ComicTour` and `ComicTourStep` on ui_core's `RawTour`: a step at a time, each part lifted out of the screen in
  a spotlight inked round as a panel is and the popover's raised panel beside it (flipping when its side lacks room,
  mirrored right to left), holding the step's place, its title lettered, its words, and Skip, Back and Next or Done as
  a text button, a button and the filled button. Next takes the first focus, Tab stays in the panel, Escape skips and
  the focus returns; each step is announced with its place.
- New `ComicRulerPicker`, `ComicDialPicker` and `ComicDateTimePicker` on ui_core 3.5.0's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`. The ruler slides an inked strip of ticks under the slider's
  pointer, their numbers lettered under it as a printed ruler's are and the value over it as the stat's is; a fling settles on a step. The dial is the slider's rail bent
  round to its round knob, which pops off a print of itself under the keyboard. Both are sliders to a screen reader and
  step with the arrows, Page Up and Page Down, Home and End; inside a field in error they take the danger tone. The
  date-time picker types a day and a time in the text field's slot (the time moves under the day where both do not
  fit); its calendar button opens a dialog, as the date field's does, with the month, an Enter time field, Cancel and
  Choose: Choose, or Enter in the time, commits both at once; Escape drops them.
- New `ComicAccordion<T>`: disclosures in one ruled panel, one or several open (`multiple`, `collapsible`), held by
  the caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up move between the
  headings, round the ends, Home and End to the first and the last; each is a heading to a screen reader.
- New `ComicCheckboxGroup<T>`: a box per option under one label, its help or error under them; `selectAllLabel` adds a
  box over the options, mixed while only some are checked. In error each box says it is invalid; the group says the
  error in its hint, as Comic's other field groups do.
- New `value` and `headingLevel` on `ComicDisclosure`.
- A disclosure's heading and a checkbox group's row light a plate that stands past the keyline by the row's padding,
  the words, the box and the chevron on the keyline with equal room round them; the lit plate started at the words.
  The rules a lit heading meets stand aside (clear, at their width), so the plate's edges are even: a rule ran across
  them only between the keylines.
- New `selected` on `ComicButtonGroupItem`: a latched act takes the toggle group's chosen fill. `ComicButtonGroup` is
  a toolbar: one Tab stop, the arrows move within (mirrored right to left), Home and End go to the ends.
- A panel's caption stands a margin in from the panel's corner, boxed on all four sides, its glyph or words still on the
  keyline of the panel's own words; it hung flush in the corner.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `ComicStat`: one figure in a panel, its label in a narrator's caption box, the figure lettered large, the
  change an arrow and the signed change in the success or danger tone (whichever way a rise counts), a sparkline of
  its history; a figure too long for its panel shrinks with its baseline, so stats in a baseline row line up, and a
  caption too narrow for its widest word at large text sets its box smaller rather than break the word. One sentence
  to a screen reader; with `onPressed` the panel is a button. On ui_core 3.5.0's `RawStat`.
- New `ComicMessageBubble`: a message in a speech balloon, paper for theirs and your own colour for yours, lettered
  in caps; a run stands close and only its last balloon has a tail, down to the speaker's side; the sender over a run,
  the time and status (glyph and words) under it; a message that failed is rimmed in the danger tone, says so and
  offers Try again. One sentence to a screen reader. On ui_core's `RawChatMessage`.
- New `ComicContextMenu`: `RawMenuEntry` rows on the raised panel Comic's menus open on, at the pointer, on a long
  press, a right click, Shift+F10 or the Menu key; on ui_core's `RawContextMenu`.
- Chart bars are inked: a 2.5 contour in the outline colour on a 3 hard shadow, mirrored right to left, at most 44
  wide; a lone series' picked bar fills in the primary; nought draws a stub.
- A chart no longer pops whole under the keys: the point, bar or slice they are on (the first before an arrow) pops
  off its print, or is ringed where the theme rings its stops, and its plate reads it.
- `ComicPieChart` now picks: a pointer, a finger or the arrow keys pick a slice, which pulls out and reads in the
  middle. New `semanticLabel` names it for a screen reader (by default its centre words and unit).
- New `showTableToggle` and `labelHeader` on the charts and `ComicPieChart`: a "Show data table" `ComicDisclosure`
  under the chart opens its values as a table drawn in the look's table style, with `labelHeader` over the first
  column. A screen reader's "Show data table" action opens the same table whether or not the toggle is on.
- A long series name takes a second line in a chart's key, and bars leave their last name the room it needs, as lines
  did; both ran past the chart.
- `ComicHeatmap` names every second or third row where the reader's text is too large for them all, never one name
  over the next.
- `ComicIconButton`'s `badge` writes its count in the reader's digits (١٢ in Arabic).
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `ComicFlow`: the total's burst stays inside the chart.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's reached row, a page indicator's
  hovered dot.
- `ComicRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `ComicGauge` and a `ComicDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- In a right-to-left language the indent of a quiet `ComicKvRow` mirrors.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `ComicMenuBar` longer than its room scrolls with no scrollbar over its names.
- A `ComicTabBar` that scrolls keeps the chosen tab in view in a window made narrower.
- `ComicSplitButton` grows with the reader's text and its words take a second line where one can't hold them, as a
  button's do; at 200% they ran out past its end. A tag in a `ComicMultiSelect` keeps room over and under its words,
  so no letter's tail meets its rim.
- A `ComicTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- Where the labels along the foot of a `ComicScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- The select in error takes the danger rim and prints its message in the danger tone, as every other Comic field does.
  It showed the error as grey help.
- Every part that takes input shows an error: a part inside a `ComicFormField` in error draws it (the number field's
  trough, each radio's ring and the date pickers' rules take the danger tone). New `errorText` on `ComicNumberField`,
  `ComicRadioGroup`, `ComicDatePicker`, `ComicDateRangePicker`, `ComicTimePicker` and `ComicCombobox` shows the
  message under the part.
- The textbox itself says it is invalid (text field, password, text area, input group, multi-select, combobox), not
  only a wrapper round it, and so does the file upload's choose key.
- A checkbox, a select or a time picker keeps the keyboard's focus as an error comes.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.2

- The pointer shows on newsprint. A part under it takes an even tint in its letters' ink, twice as deep as before, and
  a press deepens it: one plain ground behind the words in both. Before, the tint was a shade from the paper's, hard
  to see on a button, a chip, a tab, a card, a switch and the rest. A style's own `overlay` is drawn as given.
- A filled part (a filled button, a chosen chip, tab, day or box) tints in its letters' colour. The text colour's did
  not show on its fill.
- A menu bar's names and a tree's rows answer the pointer: the name takes the tint, the row lights as a menu's row
  does. They showed nothing.
- The grip of a reorderable list's row pops inside its row while the keyboard holds it. The row's Tab stop showed
  nothing.
- The first option of a radio group the keyboard reaches pops, whatever came before. After a pointer's press on a
  page with no other control, the group missed the key that brought the focus and the option showed nothing.
- A slider is one Tab stop on the web. Its node says it takes the focus and takes it when the browser's Tab or a
  screen reader gives it: before, the browser stopped on the slider twice, once with no pop.
- A field takes the pointer's even tint, as every part a pointer can use: a text, search or password field, a text
  area, a combo box, a field with add-ons, a tag field, a code's boxes and a command palette's field row. Before, a
  field showed the pointer's text cursor alone. A field the keyboard holds has popped, and takes no tint as well.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.1

- A text field or a search field inside a banner, a list section or a box an app labels is a node of its own for a
  screen reader, named by its own words, as every other control is. The box's node took it in, with the box's words
  as its name.

## 5.0.0

Comic on ui_core alone, without Material: comic_ui no longer depends on material_ui or cupertino_ui, `ComicApp` and
`ComicTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing Comic
draws changes. Comic joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `ComicApp` and `ComicTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `ComicApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const ComicApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: PanelsPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** comic_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through comic_ui names them in its own pubspec.
- **A `ComicSheetPage` lays no Material under its screen.** 4.x put a transparent Material round the screen a sheet
  raises, so a Material widget there (an `InkWell`, a `ListTile`) found one; 5.0 gives the screen the same text style
  and nothing else. A sheet whose screen holds such widgets puts its own `Material(type: MaterialType.transparency)`
  round them.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones):
  `ComicColors.currentUserTint` is `currentUserBackground`; `ComicThemeData.rim()` is `borderWidth()`; `comicRim` and
  `comicFilledRim` are `comicBorderSide` and `comicFilledBorderSide`; `rim` on `ComicTrack` and `ComicTrough` is `side`,
  and `ComicTrack.lit` is `selectedIndex`; `wordsAt` on `ComicCaption`, `ComicMenu` and `ComicChoiceBox` is `textStart`;
  `ComicBeside.minWords` is `minTextWidth`; `comicDisabledRowSide(ink:)` is `color:`; `ComicBalloon.room` is
  `reserveTailSpace`; `ComicSegments.air` is `labelPadding`. In `comic_parts.dart`, `comicWordsStyle`, `comicWordsOf`,
  `comicBalloonFormRoom`, `comicFieldListWords`, `comicFieldWords`, `comicFieldWordsAt`, `comicWordsRoom`,
  `comicOwnWords` and `comicScaleWordsMost` are `comicTextStyle`, `comicTextOf`, `comicBalloonFormPadding`,
  `comicFieldListTextStart`, `comicFieldTextStart`, `comicFieldTextStartAt`, `comicOneLineHeight`,
  `comicDisabledTextColors` and `comicScaleLabelsMost`; `ComicButtonRoom` is `ComicButtonWidthLimit`; `ComicRowLit`,
  `RenderComicRowLit` and `ComicRowLights` are `ComicRowHighlight`, `RenderComicRowHighlight` and `ComicRowHighlights`
  (a class now, no longer a typedef), `lit` is `highlighted` and `lights` is `highlights`, also on `ComicRowFrame`,
  whose `lightsOf` is `highlightsOf`; and `comicWidgetsWordsDelegate` is ui_core's
  `RawWidgetsLocalizations.widgetsDelegate` (below).
- **`comicMaterialWordsDelegate`, `comicCupertinoWordsDelegate` and `comicMaterialWords` are gone** (deprecated in
  4.1.0), with no replacement: the delegates above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew and Urdu; a reorderable list's actions, say, are now read in the reader's language.
  `comicWidgetsLocalizationsDelegate` is now ui_core's `RawWidgetsLocalizations.widgetsDelegate` and is deprecated for
  it (`dart fix --apply` moves it); it goes in 6.0.
- **Required again.** `ComicColors(currentUserBackground:)`, `ComicTrack(side:)`, `ComicTrough(side:)` and
  `ComicRowHighlight(highlights:, highlighted:)` are required, as their old names were in 4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- A screen reader reads a form's text field as one node over its whole frame, with its error as a node of its own,
  as Material's `TextFormField`.

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `ComicColors.currentUserTint` is `currentUserBackground`,
  `ComicThemeData.rim()` is `borderWidth()`, `comicRim` and `comicFilledRim` are `comicBorderSide` and
  `comicFilledBorderSide`, `ComicTrack.rim` and `ComicTrough.rim` are `side`, `wordsAt` on `ComicCaption`,
  `ComicMenu` and `ComicChoiceBox` is `textStart`, `ComicBeside.minWords` is `minTextWidth`,
  `comicDisabledRowSide(ink:)` is `color:`, and `comicWidgetsWordsDelegate` is
  `comicWidgetsLocalizationsDelegate`. `ComicBalloon.room` is `reserveTailSpace`, and `ComicSegments.air` is
  `labelPadding`.
- **Renamed in `comic_parts.dart`** (the old names are deprecated): `comicWordsStyle`, `comicWordsOf`,
  `comicBalloonFormRoom`, `comicFieldListWords`, `comicFieldWords`, `comicFieldWordsAt`, `comicWordsRoom`,
  `comicOwnWords` and `comicScaleWordsMost` are `comicTextStyle`, `comicTextOf`, `comicBalloonFormPadding`,
  `comicFieldListTextStart`, `comicFieldTextStart`, `comicFieldTextStartAt`, `comicOneLineHeight`,
  `comicDisabledTextColors` and `comicScaleLabelsMost`; `ComicButtonRoom` is `ComicButtonWidthLimit`; `ComicRowLit`,
  `RenderComicRowLit` and `ComicRowLights` are `ComicRowHighlight`, `RenderComicRowHighlight` and `ComicRowHighlights`
  (`lit` is `highlighted`, `lights` is `highlights`, also on `ComicRowFrame`, whose `lightsOf` is `highlightsOf`);
  `ComicTrack.lit` is `selectedIndex`.
- **Text fields on ui_core's `RawTextField`.** The selection menu (`ComicTextContextMenu`) is ui_core's menu in Comic's
  caption, its words readable in dark mode, and the new `ComicTextMagnifier` is Comic's lens on Android and iOS. The
  menu's words are ui_core's, in the app's language. A bar too wide for the screen pages, where 4.0.0 wrapped it onto a
  second line.
- **`ComicTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Comic's colours and a
  `PageTransitionsTheme(builders: comicPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `comicMaterialWordsDelegate`, `comicCupertinoWordsDelegate` and
  `comicMaterialWords`. `ComicApp` and `ComicTheme` still install Material's and Cupertino's words; 5.0 stops, and
  an app with Material or Cupertino widgets adds flutter_localizations' delegates itself.
- **No `intl`.** Dates and times come from ui_core's `RawWidgetsLocalizations`, and the package no longer depends
  on `intl` or calls `initializeDateFormatting`. A date picker's day is announced as the full date with its weekday
  ("Sunday, November 1, 2026"), as Material's is.
- The full-screen sheet opens on a `ComicPageRoute`, so it turns like every other Comic page.
- The API docs use plain Flutter words: border, space, text, highlighted, light and dark mode.

## 4.0.0

Comic on ui_core alone, in plain Flutter terms: pictures from an `ImageProvider`, rows that take their place from
their list, one name for each plumbing concept, and nothing of the preview, the shell or the inventory in the package.

An app needs no `await comicLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes every rename in the table at the end. Then:

- **One import, ui_core only.** The package depends on `ui_core` ^3.1.0 alone. `comic_host.dart` is gone:
  `ComicChromeMetrics`, `ComicShellAction`, `ComicChromeScope`, `ComicPage` and `ComicSheetPage` come from
  `package:comic_ui/comic_ui.dart`. `ComicShellAction` stands alone, and `ComicChromeScope.action` takes a
  `ComicShellAction`.
- **The main library exports the ui_core types the look's API takes** (`RawForm`, `RawGlyph`, `RawMotionScope`,
  `RawNamedPalette`, `RawShapeScheme`, `RawTapTargetScope`, `RawThemeExtensions`, `RawTypeface`,
  `RawWidgetsLocalizations` and their kin), not all of ui_core. For another `Raw*` name, add `ui_core` to your
  dependencies and import it. A copied component imports `comic_parts.dart`, which exports all of ui_core and the
  token tables the components read.
- **Pictures from an `ImageProvider`.** `ComicMedia`, `ComicPictureCard`, `ComicPerson`, `ComicCast` and
  `ComicVoicePanel` take `image:` (an `AssetImage` or `NetworkImage`, say). On `ComicMedia` and
  `ComicPictureCard`, `placeholder:` stands in while it loads, when it fails or when it is null; a widget that was
  their `image:` goes there. `slotId:` and `MediaSlotImage` are gone.
- **Rows take their place from their list.** `ComicList`, `ComicListSection` and `ComicChapterPanel` tell each
  child, through any wrapper, whether it is first (`ComicListPosition`). `isFirst` on `ComicKvRow`,
  `ComicListTile`, `ComicTimedRow`, `ComicSwitchRow`, `ComicAmountRow` and `ComicLedgerRow` is a `bool?` that
  overrides it. A list's first row that left out `isFirst: true` loses its top rule; a row on its own keeps it.
- **One name for each plumbing concept.** `ComicListTile.onPressed` is `onTap`, as on `ListTile`;
  `ComicButton(wide:)` is `expand:`; `ComicMenuRowBox(danger:)` is `isDestructiveAction:`, as on buttons and
  tiles.
- **Focus from ui_core.** `ComicKeyFocus` is gone: a part of your own shows its focus by ui_core's
  `RawFocusShown`, as Comic's radio group now does.
- **`ComicPreview`, `ComicPresentation` and `comicInventory` are gone.** An app's navigation is `ComicAppShell`; the
  preview and the component checklist have no replacement.
- **A `ComicPressable` in a group (`inGroup: true`) given no `checked` is announced as an unchecked radio**, where a
  screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

| 3.x | 4.0.0 |
|---|---|
| `ComicPressFace` | `ComicPressMarks` |
| `ComicSceneInks` | `ComicSceneColors` |
| `ComicTooltipFace` | `ComicTooltipBox` |
| `ComicMenuRowFace` | `ComicMenuRowBox` |
| `ComicTrackFace` | `ComicTrackCell` |
| `ComicAnchorFace` | `ComicAnchorBox` |
| `ComicPrintGround` | `ComicPrintBackground` |
| `ComicGlyphSlot` | `ComicGlyphBox` |
| `ComicFace` | `ComicAvatarGroupMember` |
| `comicInked` | `comicPenDecoration` |
| `comicInkFilledRim` | `comicFilledRim` |
| `comicAnchorFaceOf` | `comicAnchorBoxOf` |
| `comicTabFace` | `comicTabItem` |
| `comicLinkFace` | `comicLinkItem` |
| `comicRailFace` | `comicRailItem` |
| `comicDrawerFace` | `comicDrawerItem` |
| `comicInkOn` | `comicColorOn` |
| `comicUnofferedDayInk` | `comicUnofferedDayColor` |
| `comicToneInks` | `comicToneColors` |
| `ComicColors(unlit:)`, `.unlit` | `inactive` |
| `ComicColors.artGround` | `artBackground` |
| `ComicPrint(focusInk:)`, `.focusInk` | `focusColor` |
| `ComicPressable(wash:)`, `.wash` | `tint` |
| `ComicPressable(washColor:)`, `.washColor` | `tintColor` |
| `ComicHighlight(wash:)`, `.wash` | `tint` |
| `ComicHighlight(washColor:)`, `.washColor` | `tintColor` |
| `ComicPressMarks(wash:)`, `.wash` | `tint` |
| `ComicPressMarks(washColor:)`, `.washColor` | `tintColor` |
| `ComicScreenScrim(ink:)`, `.ink` | `color` |
| `ComicDialogRoute(screenInk:)`, `ComicBottomSheetRoute(screenInk:)`, `ComicScreenedRoute.screenInk` | `screenColor` |
| `ComicBar(ink:)`, `.ink` | `fill` |
| `ComicShare(ink:)`, `.ink` | `fill` |
| `ComicActionLines(ground:)`, `.ground` | `background` |
| `ComicArtBand(ground:)`, `.ground` | `background` |
| `ComicEventPanel(ground:)`, `.ground` | `background` |
| `ComicMarkPanel(ground:)`, `.ground` | `background` |
| `ComicStepPanel(ground:)`, `.ground` | `background` |
| `ComicPanel(ground:)`, `.ground` | `fill` |
| `ComicAvatarGroup.faces` | `members` |
| `ComicTypeface.faces` | `typefaces` |
| `ComicListTile(onPressed:)`, `.onPressed` | `onTap` |
| `ComicButton(wide:)`, `.wide` | `expand` |
| `ComicMenuRowBox(danger:)`, `.danger` | `isDestructiveAction` |

### Also in 4.0.0

- `ComicTheme` sets the theme for the window's width once, in its own scope, and tells the parts under it when the
  window class changes, not at every pixel of a resize. A part that follows every pixel reads `MediaQuery.widthOf`.
- The docs use plain Flutter words, and the README is rewritten. The example is three apps: `lib/main.dart`, the
  smallest; `lib/shelf.dart`, the reading list in the pictures; `lib/gallery.dart`, every part.

## 3.0.0

- On ui_core 3, with `ui_core_host` and `ui_core_inventory` beside it; nothing Comic draws or does changes.
- `ShellInsets` is `RawShellInsets` (`dart fix --apply`).

## 2.2.1

- Each carousel slide sits on a panel, and the page dots centre under the slides.

## 2.2.0

- `ComicCarouselView.controller` takes ui_core's `RawCarouselController`, so a pager of your own stays in step.

## 2.1.3

- A slider's cursor follows its state, and drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- Nested columns keep fractional heights, and fractional list rows fit at large text sizes.

## 2.1.1

- Error outlines keep their colour at the app's stroke width; disabled outlines fade against the surface.

## 2.1.0

- Every part reads every style property that applies to it; a control's size sets the control, not its row.
- The parts library adds the helpers the parts read their styles with; nested corners stay concentric.

## 2.0.0

- A style on every part, content as widgets, presets as code and no clamps on colour or shape.
- On ui_core 2.0, with Material's names for the part themes and the renames `dart fix` makes.

## 1.0.0

- `ComicApp`, Comic's own app widget; one palette of its own and `from(primary:)` for yours; icons as widgets.
- The main library is the parts an app places; `comic_parts.dart` carries what a part is built from.

## 0.9.0

- On ui_core 0.9.0; one import draws an app, and the README opens with four pictures of the example.

## 0.8.3

- `ComicSegmentedButton.expandedInsets`; unoffered calendar days as a tint; `ComicAppShell.brand` placement.

## 0.8.2

- On ui_core 0.8.8; `comicLoadFonts` loads the icon font; `ComicHost.density`; `ComicTextField.required`.

## 0.8.1

- On ui_core 0.8.6; a part's own corners from its style; a desktop page reads in a column (`maxWidth`).

## 0.8.0

- On ui_core 0.8.4; `ComicAppShell` and its branches; a page changes by a panel wipe.
- Fields take `validator`, `onSaved` and `autovalidateMode`; `ComicDateField`; the example is an app to copy.

## 0.7.1

- The palettes read apart on any screen; page dots and multi-select tags stand evenly.

## 0.7.0

- On ui_core 0.7.2, with a 40 by 40 tap target; a sixth palette, `cosmic`; the emanata constants are removed.

## 0.6.2

- Time pickers and pagination write the app's digits and keep the hour before the minutes.

## 0.6.1

- A snack bar's action is the filled button; a date picker's chosen day is heavy.

## 0.6.0

- On ui_core 0.6.0 and its names; calendars meet on one rule and write the app's digits.

## 0.5.1

- Date pickers, comboboxes and modal screens fixes; the row under the keys or the pointer is marked.

## 0.5.0

- On ui_core 0.5.1; Flutter's parameter names for fields, pickers, tabs and toggles.
- Dialog actions, form field errors and section headers come from ui_core.

## 0.4.1

- On ui_core 0.4.1; destructive menu items; modal screens in dots; combobox and dialog fixes.

## 0.4.0

- On ui_core 0.4.0; `ComicRadioGroup` on Flutter's `RadioGroup`; `ComicTooltip` on Flutter's `RawTooltip`.

## 0.3.6

- Menu rows show keyboard focus as other parts do; on ui_core 0.3.4.

## 0.3.5

- Time pickers, selects and tag inputs keep their words whole at large text sizes.

## 0.3.4

- Date pickers and calendars fit at 300% text; `ComicLocalizations.delegate` supports every locale.

## 0.3.3

- Three more parts keep their words whole at large text sizes.

## 0.3.2

- Keyboard focus is Comic's own pop; the emanata constants are deprecated; `ComicSelectField.label`.

## 0.3.1

- Hover and press tints, chart, tab and accessibility fixes.

## 0.3.0

- Tabs, tooltips, wheel pickers, charts, dialogs and sheets stand on ui_core's parts.

## 0.2.1

- Reduce Motion on iOS calms Comic; tests run in tiers.

## 0.2.0

- Ben-Day hover and press, offset prints on buttons, dot-screen backdrops and a 4-point spacing scale.
- The parts' shared words come in 30 languages, and every API example is compiled by the tests.

## 0.1.0

- First release: five palettes by day and by night, the everyday parts, pages and navigation, lists, overlays,
  charts and Comic's own balloons, captions, bursts and sound effects.
