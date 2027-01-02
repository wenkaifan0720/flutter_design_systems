## 5.14.0

### Added

- `BrutalDevice` says which device the components are made for. With `desktop` controls are 40 high. With `mobile`,
  for a phone and a tablet, they are 48 high. Set `device` on `BrutalApp`, on a `BrutalHost` or in `BrutalThemeData`.
  Without it the device decides, as before. With `mobile` a mouse gets the room of a finger too, for a till or a
  screen on a wall. A `density` still sets the sizes whatever the device is.
- `BrutalContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `BrutalDatePicker`, `BrutalDateRangePicker` and `BrutalCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `BrutalTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens wheels.
- `BrutalTimePicker.alwaysUse24HourFormat`: with false a third wheel has AM and PM.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `BrutalSparkline`, `BrutalMeter` and `BrutalListTile` after the name, such as "Storage,
  70%". It read the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.
- With two months side by side, the last row of the one with fewer weeks has a line below it.

## 5.13.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `BrutalPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A screen reader reads the number of a page in `BrutalPagination` once. It read it twice.
- A `BrutalTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A screen reader hears the name of a `BrutalDialog` and of a `BrutalSheet` as it opens, and on a computer the keyboard
  focus goes into it. It needs ui_core 3.28.0.
- On Android a screen reader no longer hears the error of a field twice. It needs ui_core 3.28.0.
- On a phone held sideways a `BrutalNavigationRail` and a `BrutalSideNavigation` keep clear of the notch. It lay over
  the icons.
- A screen reader reads an `error` of your own that isn't a `Text` on a field without an `errorText`. It said nothing of it.

## 5.12.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `brutal-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `BrutalMentions` opens and closes with a movement, as that of a `BrutalSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `BrutalPullToRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- With `dialogFrom: null`, a press beside a sheet of `showBrutalSheet` or `showBrutalActionSheet` in a wide window
  closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.

## 5.11.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `BrutalCombobox` and of a `BrutalTagInput` opens and closes with a movement, as that of a `BrutalSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.
- A `BrutalListTile` with a button at its end keeps the focus that an app gives it as it appears, such as a row that Undo
  brings back. It lost it in the next frame.

## 5.10.0

### Added

- The package exports `RawTapTargets` now, the class for the size of a tap area that `RawTapTargetScope` takes, so you
  don't have to import ui_core for it.
- A finger or a mouse can push the knob of a `BrutalSwitch` to the other side. Letting go past the middle turns it, and
  so does a quick push. A tap turns it as before.
- `BrutalListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Brutalism in other words and keep all others in the user's language. Extend
  `BrutalLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same with
  `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs ui_core
  3.24.0.

### Changed

- All texts of Brutalism are now in the 30 languages of ui_core, such as "3 rows", "Pages" and "Choose a file". Some of
  them were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you
  give yourself still come first. It needs ui_core 3.24.0.
- Escape in a `BrutalSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `BrutalSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `BrutalSlider` or `BrutalRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `BrutalNavigationBar`, a `BrutalNavigationRail` and a `BrutalSideNavigation` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `BrutalAppShell`. It needs ui_core 3.24.0.

### Fixed

- A screen reader outlines the text of a `BrutalInputGroup` over the whole height of the group, up to its border. The
  outline was as high as the line of text, 24 px.
- In a menu and a select, letters typed quickly spell the start of an item.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- In a browser a screen reader hears a progress bar as one, with the value. It was plain text there. On a phone nothing
  changes.
- A `BrutalTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core
  3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `BrutalMenu` or a `BrutalPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.9.0

### Added

- `RawStatGroup`: put it round `BrutalStat`s that are beside each other, and their numbers have the same size.
- `AnimatedBrutalSurface.builder` builds the content with the current foreground colour. Use it for text on a surface
  that changes from light to dark, so that the text can be read all the time.
- The skill `brutal-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCorner`, `RawCorners`, `RawDataTableController`, `RawPopoverSide`,
  `RawToastController` and `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before. What scrolls in a sheet
  without a footer goes down to the bottom of the screen; it was cut off above the home indicator.

### Fixed

- The space between the steps of a `BrutalBreadcrumb` is even now, also beside a short one.
- In a browser the bottom of the "g" in "60 kg" was cut off in a `BrutalRulerPicker`.
- The text of a component that turns black, or back, can be read all the time: a `BrutalListTile`, a `BrutalDisclosure`,
  segments, a button group, toggles, tabs and the destinations of the navigation. It changed at once while the black
  faded in, and couldn't be read for a moment at every tap.
- A `BrutalTagInput` is as high as a `BrutalTextField`, with a tag as without one: 48 on a touch screen, 40 with a
  mouse. It was 4 to 8 px higher. So is a `BrutalDateTimePicker`.
- There was a gap of 14 px after a button at the end of a `BrutalTextField`. Now the button reaches the field's end, as
  it reaches its top and its bottom.
- A series has the same colour in every chart: blue, pink, green, violet, orange. In `BrutalScatter` and in the segments
  of a meter the third and the fourth had changed places, and the fifth was blue again.

## 5.8.1

### Fixed

- The value in the list of a `BrutalCombobox` and a `BrutalTagInput` is marked as in a `BrutalSelect`'s.
- The arrow of a `BrutalCombobox` is as wide as a `BrutalSelect`'s on a phone. It was drawn 20 wide there, not 12.
- An open list and a command palette mark one row, and the focus ring comes with the first arrow key. It was there as
  soon as they opened.
- With several lines in a `BrutalTextField` the `suffix` keeps to the last one, and the words stand in the middle of the
  field. The `suffix` stayed on the first.
- The heavier rule under a mouse, the outline of the focus and a shadow's `spreadRadius` keep their distance round the
  corners of a part whose style has a `shape`: concentric round a round corner, and as wide along a cut one as at the
  sides. They had the part's own radius further out, so they came closer at the corners.
- In a round menu, select, combobox or list of mentions the rule round the keyboard's row takes the list's corners in its
  first and last row. It was square there and the list's corner cut it.
- The buttons and chips of the example's preset Pop sticker name the full corner step instead of a `StadiumBorder`: with
  a `fullMaxRadius` in `BrutalThemeData.cornerScale` they are no rounder than that.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- A `BrutalMenu` that your app opens after a press marks no row until the pointer or a key goes to one. It framed the
  first.

## 5.8.0

### Added

- `BrutalMenuItem.checked`: the choice in force has bold text and a square mark at the end of its row, as a select's chosen
  item, in `BrutalMenu`, `BrutalContextMenu`, `BrutalMenuBar` and a `BrutalSplitButton`'s menu. The rows' texts keep one
  edge, and a screen reader says that it is chosen.

### Fixed

- A long label on a `BrutalButton` takes a second line before it is cut, and a third in large text, and the button grows
  with it. At 200 % text it ended in an ellipsis after one line. A label that fits looks the same.
- In a round theme the box of a `BrutalCheckbox` keeps a square's corners, 5 at the most. With a corner of 16 it was as
  good as a circle and read as a radio. A `shape` or `corners` in its own style still says otherwise; `corners` was not
  read in a theme with a `shape`.
- With less motion a page that closes is gone within 100 ms, also a `BrutalSheetPage` with `fullScreen`. With an
  iPhone's Reduce Motion it stood there unchanged for 200 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- Under a round theme, what lies flush in a box takes its corners: the actions of a dialog, the held cells of a sheet,
  an action sheet, a toast, a select, a date and time field and a tag, the end cells of an input group, the colour
  picker's field, and a picture in its frame, an avatar, a card or a popover. They stood out square over the rule.
- The calendar key of a `BrutalDatePicker` and a `BrutalDateRangePicker` turns over in the field's whole height while it
  is held, as in a `BrutalDateTimePicker`. Only a strip behind the icon did.

## 5.7.0

### Added

- A skill for coding agents, `brutal-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Brutalism, and a checklist. `dart run skills@ get --skill brutal-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a sheet and an action sheet stand in the middle, as a dialog does. They stood at the foot,
  far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on `showBrutalSheet`,
  `showBrutalActionSheet` and `BrutalSheetPage` sets the width; null keeps them at the foot of every window.

### Fixed

- A screen reader hears the number of a `BrutalStepper` once, with its name. It heard it twice, and in a browser a
  number typed into an emptied one was lost.
- `BrutalSlideToConfirm` fills its track to the far side of the knob, and all of it once the knob is at the end. The
  fill stopped half-way under the knob.
- `package:brutal_ui/brutal_ui.dart` exports ui_core's `RawCarouselController`, `RawForm`, `RawMotion`,
  `RawNamedPalette`, `RawRadioGroupTraversal`, `RawStyle`, `RawTapTargetScope`, `RawTextField` and `RawTypeface`, which
  the README and the docs tell a page to use. It had to import ui_core for them.

## 5.6.0

### Added

- `namedRanges` on `BrutalCalendar.range` and `BrutalDateRangePicker`: ranges to choose by their names, "Last 7 days"
  or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `BrutalChip.focusNode`.
- `BrutalIconButton`, and a `BrutalFloatingButton` without a label, show their `tooltip` over the button while a mouse
  rests on it or the keyboard is on it. Until now only a screen reader heard it. A `BrutalTooltip` you put round the
  button shows in its place.
- `BrutalPopover.alignEnd`, as a `BrutalMenu` has it: at the end of a page a popover can end where its button does. It
  always began with it, and ran on past the page's edge.

### Fixed

- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `BrutalTooltip` says the same.
- A `BrutalTooltip` in a toast no longer fails for want of an overlay: a screen reader hears its words.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `BrutalTagInput` shows its whole hint. It was cut after a few letters.
- A tab of `BrutalTabBar` is as wide as the words it shows. Where a screen reader hears more than that (`semanticsLabel`
  of a `TextSpan`), it was as wide as those.
- `BrutalPageDots`, and a `BrutalCarousel` with them, fit a place narrower than all the dots. They ran over its edge.
- A plain `Text` you give a part (a list tile's title or subtitle, a button's label) keeps its own `maxLines`,
  `overflow`, `softWrap` and `textAlign`. They were left out, so a line meant to be one ran on.
- A `BrutalTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- With large text the names of a `BrutalNavigationBar` and of a `BrutalNavigationRail` stay one size. The widest alone
  was made smaller, beside others that had room.
- Under a mouse the tabs of a `BrutalTabBar`, the segments of a `BrutalSegmentedButton` and the places of a
  `BrutalNavigationBar` and a `BrutalNavigationRail` take no rule round a name. A press shows as before.
- The names of a `BrutalSegmentedButton` and of a `BrutalTabBar` are one size. Where one was too long for its place, it
  alone was set smaller.

## 5.5.0

### Added

- `BrutalSlideToConfirm` and `BrutalHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `BrutalMentions` round a text field: people after @, commands after /, each one piece of the text.
- `BrutalThumbnail` and `showBrutalImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `BrutalBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `BrutalThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `BrutalTextField`: how the text could go on, quieter than what is typed.
- `BrutalDataTable.detailBuilder`: rows that open to show more under them.
- `BrutalMeter.parts`: a meter of several parts, flat blocks of colour, picked by a pointer, a tap or the arrow keys.

### Changed

- The documentation calls this design system Brutalism now. The package and its classes keep their names.

### Fixed

- `BrutalDataTable`: the numbers of a numeric column stand at its end, under their heading.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `BrutalPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in
  a preview. It asked the device alone.
- A page of `BrutalScaffold` over its bar stands right on a phone's keyboard, not the bar's height over it.

## 5.4.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `BrutalSwap` (a word or an icon changes
  where it stands), `BrutalAnimatedRows` (rows come, go and move over), `BrutalCounter` (a number moves to its new value
  digit by digit), `BrutalArrivingText` (text that arrives in pieces, without moving what is already there),
  `BrutalFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `BrutalWorkMark` (waiting, working, needs you, paused, done, failed), `BrutalCodeBlock` (lines with numbers,
  additions, removals and copying) and `BrutalSoundBars` (a recording drawn as bars, to move through or as it is made).
  Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's language
  and a slot in the theme.
- `BrutalTimelineEntry.mark` puts a mark of your own, such as a `BrutalWorkMark`, on the line.
  `BrutalHoverCard.controller` opens the card from a press as well, where there is no pointer.
- The package includes Space Mono, a fixed-width typeface, for `BrutalCodeBlock`. On the web, Flutter has none of its
  own. Your app's own still wins, in the theme or on the block.

### Fixed

- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- The faces of a `BrutalAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size.
  The group grows with the reader's text size: at 200 % its letters were cut off. The count at its end reads "+2" from
  right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.3.5

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog or a sheet scroll
  together, and the field being typed in stays in view. A popover's content scrolls where it has no room. Asks for
  ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `BrutalSkeleton` without a `width` fills the width it is given (160 in a `Row`, which gives it none). It drew nothing
  in a `Column` that lines its children up at the start, and in a `Row`. `BrutalSkeleton.lines` failed with an error in
  a `Row`.
- `BrutalRule` shows in a `Column` that lines its children up at the start. It drew nothing.
- The focus bar is 4 px thick, twice as thick as before, so the part the keyboard is on stands out from its neighbours.
  A `width` in your `BrutalFocusStyle` is kept, and the outline stays 2 px.

## 5.3.4

### Fixed

- `showBrutalCommandPalette` opens in the theme round the button that opens it. It took the app's, so a page or a part
  under a `BrutalTheme` of its own opened a palette in another one.

## 5.3.3

### Fixed

- `BrutalFloatingButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.3.2

### Fixed

- A control in the `trailing` of a `BrutalListTile` that presses has a press of its own: held, it no longer turns the
  row dark. A screen reader reaches the row, then the control.
- A menu, a popover or a select's list opened from the end of a chosen `BrutalListTile` comes up in the page's colours.
  It came up in the row's: light in the dark theme, dark in the light one.

## 5.3.1

- `BrutalMeter`'s cells have an even rule between them at every pixel ratio, in a run of full cells too. Between full
  cells the rules came out faint, doubled or missing.
- `BrutalMeter` puts its figure under its label where the two don't fit side by side. A long figure (German at twice the
  text size) overflowed the line.
- `BrutalDateRangePicker` writes its range with short months, and a year both days share once: "Sep 7 – Dec 18, 2026".
  With the months in full it took two lines in a phone's field.
- `BrutalTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `BrutalCombobox` stands its mark in the middle of a square cell at the field's end, where a select's mark and a date
  field's calendar stand; on a desk it stood 4 further in.
- `BrutalListTile.leadingSize`: the side of the square its leading is seated in, 24 by default. A row of files gives a
  thumbnail 40 or more, which a person can make out; the 24 square drew one about 24 by 18.
- `BrutalFileDrop.dragging`: an app that takes drops sets it while a file is over the box, and its rule goes heavy, as
  under a pointer.
- `BrutalDatePicker`, `BrutalDateRangePicker`: the field stands as tall as a select and a text field beside it at every
  density (40 at compact, where it stood 44). Its one line keeps inside the control's height rather than adding its
  padding to it.

## 5.2.1

- Legends and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and
  Greek capitals drop their accents. `BrutalThemeData.letters` and `BrutalAvatar.initialsOf` take an optional `locale`
  for it. A screen reader hears the words as written. Asks for ui_core ^3.7.0.
- A busy button, a step progress, a timeline, a sparkline, an avatar group and a required field's mark take their words
  from `BrutalLocalizations` (`busyLabel`, `stepOf`, `doneLabel`, `currentLabel`, `toComeLabel`, `rangeLabel`, `andMore`,
  `requiredLabel`), so an app words them in its language. With no words of the app's, another language gets ui_core's
  where it has them (Wird geladen, Schritt 2 von 4, 3 bis 9, erforderlich), and a file drop writes sizes in the
  language's units (1,5 MB, 1,5 Mo).
- With no Brutal words of the app's, a data table's select-page box says ui_core's word for it in another language.
- A calendar's month that is too long for its cell takes a second line, and the header grows with it. At 200% text on a
  phone a date picker's "November 2026" lost its year, as a calendar's "September 2026" did.
- `brutalLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- New `BrutalAccordion<T>`: disclosures in one ruled slab, one or several open (`multiple`, `collapsible`), held by
  the caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up move between the
  headings, round the ends, Home and End to the first and the last; each is a heading to a screen reader.
- New `BrutalTour` and `BrutalTourStep` on ui_core's `RawTour`: a step at a time, each part cut out of the dim in a
  square spotlight ruled round as every box is, and the popover's raised box beside it (flipping when its side lacks
  room, mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next or Done as a
  text button, a button and the filled button. Next takes the first focus, Tab stays in the box, Escape skips and the
  focus returns; each step is announced with its place.
- New `BrutalRulerPicker`, `BrutalDialPicker` and `BrutalDateTimePicker` on ui_core 3.5.0's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`. The ruler slides its ticks in a ruled field under a
  block in the signal colour, the value in the headline's figures over it; a fling settles on a step. The dial bends
  the slider round an arc: its ruled track on its hard shadow, inked to the value, and its square thumb, which sinks
  while held. Both are sliders to a screen reader and step with the arrows, Page Up and Page Down, Home and End; inside
  a field in error they take the danger colour. The date-time picker is the date picker's field with figures to type
  (the one being typed turns over, ink for paper; the time moves under the day where both do not fit), and its calendar
  cell opens the month, an Enter time field, Cancel and OK on one panel: OK, or Enter in the time, commits both at once;
  Escape drops them.
- New `BrutalCheckboxGroup<T>`: a box per option under one label, its help or error under them; `selectAllLabel` adds
  a box over the options, a bar while only some are checked. In error each box says it is invalid.
- New `value` and `headingLevel` on `BrutalDisclosure`; `BrutalDisclosureGroup` keeps its look on the shared accordion
  behaviour, its headers now headings.
- New `selected` on `BrutalButtonGroupItem`: a latched act takes the chosen fill. `BrutalButtonGroup` is a toolbar:
  one Tab stop, the arrows move within (mirrored right to left), Home and End go to the ends, and a screen reader hears
  a toolbar.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `BrutalStat`: one figure in a block, its name in capitals over it, the change a tag with an arrow and its
  sign (signal yellow when good, danger when bad, plain when flat, whichever way a rise counts: `increaseIsPositive`),
  the comparison quiet beside it, units set smaller on the figure's baseline (`valueParts`) and a square-barred
  history under it. One sentence to a screen reader ("Revenue, $12,400, up 12%, vs last month"); `onPressed` makes it
  one button saying the same. On ui_core 3.5.0's `RawStat`.
- New `BrutalMessageBubble`: a square slab per message, yours in lead ink at the end, theirs on the surface at the
  start, close together within a run (`RawChatMessage.runPositionsOf`), the sender over a run and its time and status
  in words under it; a message that failed says so in danger and offers Try again, as a button and as an action. One
  sentence to a screen reader. On ui_core's `RawChatMessage`.
- New `BrutalContextMenu`: a menu of `BrutalMenuItem`s on a long press, a right click, Shift+F10 or the Menu key, on
  ui_core's `RawContextMenu`.
- New `BrutalGauge`: a reading on a heavy arc drawn as Brutal draws a bar: the surface ruled in the text colour at
  the theme's rule width, on the hard shadow (mirrored right to left), filled to the reading in the blue block with a
  rule where the fill ends; with an HTML meter's `low`/`high`/`optimum` the fill takes blue, the signal or the danger
  block. One node to a screen reader. On ui_core's `RawGauge`.
- New `BrutalHeatmap`: square cells sharing the text colour's rules, the grid on the hard shadow, five steps of the
  blue block (pink under zero), a missing value crossed out on the paper; the picked cell turns to the signal and
  lifts on its own shadow, and a ruled block reads it. One tab stop, the arrows between cells, the theme's focus mark
  while the keys are on it. On ui_core's `RawHeatmap`.
- New `BrutalScatter`: ruled square blocks in the series' colours over a dashed grid with heavy axes; the picked block
  turns to the signal on its hard shadow over a dashed guide, and a ruled block reads it. Nearest-point picking, Up and
  Down between series. On ui_core's `RawChart`.
- Chart blocks take the block colours (blue, pink, lead, violet, signal) and stand on the theme's hard shadow,
  mirrored right to left; the grid rules dash; line points are edged blocks; the pie casts the same shadow.
- The line, area and bar charts and `BrutalPieChart` now pick: a pointer, a finger or the arrow keys pick a point, a
  group or a slice, and its figures show on a Brutal surface beside it. A pointer's pick sits down on its shadow as a
  pressed block does; the keyboard's stands up on a shadow cast in the focus colour (with the outline focus form, a
  ruled ring). A screen reader steps through the points.
- New `showTableToggle` and `labelHeader` on `BrutalLineChart`, `BrutalAreaChart`, `BrutalBarChart` and
  `BrutalPieChart`: a "Show data table" `BrutalDisclosure` under the chart opens its values as a table drawn in the
  look's table style, with `labelHeader` over the first column. A screen reader's "Show data table" action opens the
  same table whether or not the toggle is on.
- `BrutalHeatmap` names every second or third row where the reader's text is too large for them all, never one name
  over the next.
- `BrutalBadge` writes its count in the reader's digits (١٢ in Arabic).
- A scatter chart or a heatmap measures its words again when a font arrives, so on the web the names beside its scale
  stay inside the card from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's row and a select's option taking the
  keys.
- `BrutalRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `BrutalGauge` and a `BrutalDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- A `BrutalChip` label wider than its line ends in an ellipsis; it ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `BrutalButtonGroup`, `BrutalToggleGroup` or `BrutalMenuBar` longer than its room scrolls with no
  scrollbar over its cells.
- A `BrutalTabBar` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower; it
  opened on the first tabs, the chosen one out of sight.
- Buttons, split buttons, button and toggle groups, segmented controls, steppers, text, search and number fields,
  selects, tag inputs and the date and time fields grow with the reader's text. They kept close to their own height
  while the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it
  from another. Each takes the room its line gains, so the controls of a row stay one height, and at the normal text
  size each is as tall as it was. A `BrutalSheet`'s title wraps onto up to three lines; it was cut to one.
- A `BrutalTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- The mark of a `BrutalRulerPicker` ends above its numbers; it ran into the number it picked.
- Where the labels along the foot of a `BrutalScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- Every part that takes input shows an error: a part in a `BrutalFormField` in error draws its rule red as a text
  field does (text, password, search and group fields, the code field, select, combobox, tag input, date and range
  pickers, stepper, time picker, checkbox, each radio and the file box), and its control says it is invalid. New, all
  optional: `errorText` on `BrutalStepper`, `BrutalTimePicker` and `BrutalFileDrop`, shown under the part.
- A part keeps the keyboard's focus as its error comes.
- A finger held on a tag's cross turns its cell over, as every Brutal press does; it drew nothing while held.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- Every part answers a resting mouse pointer. A part on a hard shadow (a button, a framed icon button, a slider's
  thumb, a pressable block) slides half way into it, and the press takes it home. A flat part's rule goes heavy: a
  field, a select, a date field, a chip, a checkbox, a radio and a switch take a second rule round them; a segment, a
  tab, a row, a day, a navigation destination and every other cell take a rule inside their edges, as a menu's row
  already did; a text button's and a link's rule doubles. Before, only a menu's and a select's rows showed the pointer.
- A held text button turns over: its rule rises behind its words. It only thickened before, to the 4 px the pointer
  now draws.
- A date field held down turns its glyph's cell over, a data table's page box turns over with the head's other cells,
  and a page's dot is drawn half way to the current page's block under a pointer or a press. None of them answered a
  press.
- A switch cuts from one ink to the other and only its thumb moves: it no longer fades through a grey on the way. A
  quick tap on a switch or a checkbox turns it over once; it turned back for a moment before it settled.
- The grip of a reorderable list's row shows the keyboard's bar inside its lower edge, as any cell does. The row's Tab
  stop showed nothing.
- A stepper's number takes the rule a cell of a ruled group takes under the pointer, as the keys beside it do, and
  a code field's rule goes heavy, as a text field's. Before, both showed the pointer's text cursor alone.
- A breadcrumb's link takes a link's heavy rule under the pointer. It is bare words at rest and showed nothing.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Brutal on ui_core alone, without Material: brutal_ui no longer depends on material_ui or cupertino_ui, `BrutalApp` and
`BrutalTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing
Brutal draws changes. Brutal joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `BrutalApp` and `BrutalTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `BrutalApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const BrutalApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: EventsPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** brutal_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through brutal_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `BrutalFace` is
  `BrutalSurfaceDecoration` (a class now, no longer a typedef); `BrutalColors.ink` and `inkMuted`, and their parameters,
  are `foreground` and `textMuted`; `BrutalColors.wordsOn` is `textOn`; `BrutalThemeData.ruleInk`, `shadowInk`,
  `focusInk` and `focusInkOn` are `ruleColor`, `shadowColor`, `focusColor` and `focusColorOn`; `BrutalTextTheme.inFace`
  is `inTypeface`; `BrutalSurface.face` and `AnimatedBrutalSurface.face`, and `face:`, are `decoration`;
  `brutalToSides(keepsRoom:)` is `keepsTextClear:`; `brutalWordsOf` is `brutalTextOf`; `brutalWidgetsWords` is ui_core's
  `RawWidgetsLocalizations.widgetsDelegate` (below).
- **`brutalMaterialWords` and `brutalCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the
  delegates above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew and Urdu; a reorderable list's actions, say, are now read in the reader's language.
  `brutalWidgetsLocalizationsDelegate` is now ui_core's `RawWidgetsLocalizations.widgetsDelegate` and is deprecated for
  it (`dart fix --apply` moves it); it goes in 6.0.
- **Required again.** `BrutalColors(foreground:, textMuted:)`, `BrutalSurface(decoration:)`,
  `AnimatedBrutalSurface(decoration:)` and `brutalToSides(keepsTextClear:)` are required, as their old names were in
  4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `BrutalColors.ink` is `foreground`, `BrutalColors.inkMuted` is
  `textMuted`, `BrutalThemeData.ruleInk` is `ruleColor`, `BrutalThemeData.shadowInk` is `shadowColor`,
  `BrutalThemeData.focusInk` is `focusColor`, `BrutalThemeData.focusInkOn` is `focusColorOn`, `BrutalColors.wordsOn`
  is `textOn`, `BrutalTextTheme.inFace` is `inTypeface`, `BrutalSurface.face` is `decoration`,
  `AnimatedBrutalSurface.face` is `decoration`, `brutalToSides(keepsRoom:)` is `keepsTextClear:`, `brutalWordsOf` is
  `brutalTextOf`, `brutalWidgetsWords` is `brutalWidgetsLocalizationsDelegate` and `BrutalFace` is
  `BrutalSurfaceDecoration`.
- **Text fields on ui_core's `RawTextField`**, with Brutal's own selection menu (`BrutalTextSelectionMenu`), handles
  (`BrutalTextSelectionControls`) and lens (`BrutalTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`BrutalTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Brutal's colours and a
  `PageTransitionsTheme(builders: brutalPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `brutalMaterialWords` and `brutalCupertinoWords`. `BrutalApp` and `BrutalTheme`
  still install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- The 2.0.0 typeface fix completes again: `dart fix` moves `BrutalTypeface.spaceGrotesk` to
  `BrutalThemeData.spaceGrotesk` and `capHeightFactor` to `capHeight`, importing `brutal_parts.dart` for
  `RawTypeface`.
- `BrutalRating` shows its focus mark as the last input decides (ui_core's `RawFocusShown`), and follows a change of
  input without a rebuild.
- The API docs use plain Flutter words: foreground, text colour, background, decoration, typeface.

## 4.0.0

Brutal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await brutalLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** brutal_ui depends on `ui_core` alone. Take `brutal_ui: ^4.0.0`. Nothing brutal_ui draws or does changes.
- **`brutal_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:brutal_ui/brutal_parts.dart`. Nothing else it carried has a replacement. `brutal_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **`BrutalPresentation`, `BrutalPreview`, `BrutalTab` and `BrutalInventory` are gone.** An app's navigation is `BrutalAppShell`; the preview and the component checklist have no replacement.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- A disabled control fades a plain app outline toward the paper colour, at the supplied width; pagination and
  interactive page dots announce the current page as selected.

## 2.1.1

- Error and disabled outlines keep their state colour at the width of an app's plain side. A state-specific side or edge can supply its own colour.

## 2.1.0

- Every part honours its style, as Material's do; nested fills follow their group's corners.

## 2.0.0

- 2.0: make Brutal yours; the look's signature, as options on the theme; words as widgets; three more part styles;
  nothing is held to a band; the focus mark's colours; any number of block colours; a data table's cells as widgets;
  five presets as code; a framed group's fills take its corners; a switch's track grows with a heavier rule.

## 1.0.0

- `BrutalApp`: Brutal's own app widget; a tree row grows with its words; a tree row is marked from its own indent;
  one scroll bar, Brutal's; one palette and your own; icons are widgets; the shell takes destinations; a frequent
  control never lags a finger; `BrutalColorPicker.onChanged` is nullable.

## 0.8.0

- Requires ui_core 0.9.0; one import draws an app; `brutal_parts.dart` and `brutal_host.dart` follow semantic
  versioning.

## 0.7.2

- Requires ui_core 0.8.7; `BrutalTextField`'s doc says what a form's `reset()` does with it.

## 0.7.1

- Requires ui_core 0.8.6; `BrutalColors.lead` names the lead block's colour, which a palette recolours (peach in
  Zine, yellow in Riso).

## 0.7.0

- Requires ui_core 0.8.2; `BrutalAppShell` stands on ui_core's `RawAdaptiveShell` at every width; `BrutalTextField`
  takes `validator`, `onSaved` and `autovalidateMode`, as `TextFormField` does; a `BrutalListTile`'s `leading` is
  decoration, out of the row's name; a chip's, a segment's and a button's glyph grow with the words beside it.

## 0.6.1

- Requires ui_core 0.7.2; `BrutalThemeData.copyWith(typeface:)` keeps the typeface's fallback when its family is the
  theme's own.

## 0.6.0

- Requires ui_core 0.7.1; `BrutalTagInput` and `BrutalBreadcrumb` wrap in ui_core's `RawChipGroup`; six palettes,
  each designed by day and by night; the focus ink is the signal's nearest tone that holds 3:1 on its ground;
  `brutalContrast` is deprecated.

## 0.5.3

- `BrutalPagination` shows a page where its ellipsis would have stood for that one page alone.

## 0.5.2

- Requires ui_core 0.6.1.

## 0.5.1

- `BrutalDatePicker`'s and `BrutalDateRangePicker`'s calendar drops in a panel of its own, as a menu does.

## 0.5.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests); types take ui_core 0.6.0's names; a calendar writes its
  days in the app's digits (`RawCalendarDayDetails.label`), as Material's does; keyboard focus marks a field's lower
  edge in the look's accent, as on `BrutalTextField`.

## 0.4.1

- The calendar's header is a row of its day grid; a toast stands as every raised Brutal surface does.

## 0.4.0

- Needs ui_core 0.5.1; `BrutalCombobox` and `BrutalTagInput`; `BrutalHost` and `BrutalPreview`; `BrutalAppShell`,
  `BrutalScaffold`, `BrutalNavigationBar`, `BrutalNavigationRail` and `BrutalSideNavigation`; `BrutalTextTheme.of` is
  `BrutalTextTheme.from`; a `BrutalDialog`'s actions are laid out by ui_core's `RawActionBar`.

## 0.3.1

- Needs ui_core 0.4.1; `BrutalDatePicker` and `BrutalDateRangePicker` open their calendar where the whole month
  fits; a `BrutalSegmentedButton` that hugs its words stands on whole pixels, so its rules are crisp;
  `BrutalLineChart`, `BrutalAreaChart` and `BrutalBarChart` take a `valueLabel`.

## 0.3.0

- `BrutalRadio` is built on Flutter's `RawRadio`; `BrutalSegmentedButton`'s cells are the radios of a Flutter
  `RadioGroup`; `BrutalTooltip` is built on Flutter's `RawTooltip`.

## 0.2.3

- Stands on ui_core 0.3.4; keyboard focus marks one edge of a control with a solid accent block; a disabled checkbox
  with a validation error keeps a warning square beside it; the slider thumb sinks on pointer down and rises after
  release or cancellation; `BrutalSegmentedButton` is one radio group, as Flutter's `RadioGroup` is.

## 0.2.2

- `BrutalFormField.mergeSemantics` is now `bool?` and defaults to null; tables never break a figure or a word.

## 0.2.1

- Calendar popovers scroll when the available height is short; step progress displays the steps in a vertical list
  when their names would be cut off; line, area and bar charts scale the axis labels with the system text size; large
  app bar titles use the available height above the bottom rule.

## 0.2.0

- Built on ui_core 0.3.0; `BrutalStepper.decreaseLabel` and `increaseLabel` are gone; `BrutalTabBar` is a
  `StatefulWidget` (it holds ui_core's tab controller) and `BrutalMenuPanel` a `StatelessWidget`; a menu a pointer
  opened lights no row, as before, and its surface holds the keys.

## 0.1.1

- Needs ui_core 0.2.1; reduce Motion on iOS calms Brutal too; from ui_core 0.2.1.

## 0.1.0

- First release; the app frame; buttons take their words first, as Flutter's text does.
