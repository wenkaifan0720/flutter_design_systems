## 5.14.0

### Added

- `SketchDevice` says which device the components are made for. With `desktop` buttons are 36 high and fields 40. With
  `mobile`, for a phone and a tablet, buttons are 44 high and fields 48. Set `device` on `SketchApp`, on a
  `SketchHost` or in `SketchThemeData`. Without it the device decides, as before. With `mobile` a mouse gets the room
  of a finger too, for a till or a screen on a wall. A `density` still sets the sizes whatever the device is.
- `SketchContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `SketchDatePicker`, `SketchDateRangePicker` and `SketchCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `SketchTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens wheels.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `SketchSparkline` and `SketchMeter` after the name, such as "Storage, 70%". It read the
  name alone.

## 5.13.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `SketchBadge` with one figure is round in large text. It was higher than wide.
- The count of a tab or a segment keeps its distance from the words in large text. It touched them.
- A screen reader reads a toggle button, such as Bold in a toolbar, as a button that is on or off. It read it as a
  switch.
- The needle of a `SketchGauge` and of a `SketchDialPicker` stops for the reading near the ends of the scale. It ran
  through the words.
- The page of `SketchPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A screen reader hears the error of a `SketchRadioGroup` once as it comes, and stays in the field meanwhile. It needs
  ui_core 3.28.0.
- **A `SketchNavigationRail` scrolls in a low window, such as that of a phone held sideways.** The last destinations
  ran out of it, where nobody could reach them.
- On a phone held sideways it and a `SketchSideNavigation` keep clear of the notch. It lay over the icons.
- A screen reader finds the words of an `error` widget once, with its field. It read them a second time under it.

## 5.12.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotion`, `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the
  `motion` of the theme.
- The skill `sketch-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `SketchMentions` opens and closes with a movement, as that of a `SketchSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `SketchPullToRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The README's table names only components the package has. It also listed a floating action button.
- With `dialogFrom: null`, a drag beside a sheet of `showSketchBottomSheet` or `showSketchActionSheet` in a wide window
  doesn't move the sheet any more. It needs ui_core 3.26.0.

## 5.11.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `SketchCombobox` and of a `SketchTagInput` opens and closes with a movement, as that of a `SketchSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.10.0

### Added

- The package exports `RawTapTargets` now, the class for the size of a tap area that `RawTapTargetScope` takes, so you
  don't have to import ui_core for it.
- A finger or a mouse can push the thumb of a `SketchSwitch` to the other side, also in a `SketchSwitchListTile`.
  Letting go past the middle turns it, and so does a quick push. A tap turns it as before.
- `SketchSwitchIndicator` has `onChanged`, so that a finger or a mouse can push the switch in a row of your own.
  `SketchSpringValue` has `follows`, for something under a finger: it is at its value at once.
- `SketchListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- Escape in a `SketchSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `SketchSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `SketchSlider` or `SketchRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `SketchNavigationBar`, a `SketchNavigationRail` and a `SketchSideNavigation` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `SketchScaffold`. It needs ui_core 3.24.0.

### Fixed

- The text in an empty `SketchTagInput` starts 14 px from the edge, like the text in a `SketchTextField`. It was 8.
- The options in the lists of `SketchSelect`, `SketchCombobox` and `SketchTagInput` start where the text in the field
  does. They were 2 px further in.
- In a `SketchToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab goes
  on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `SketchTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `content`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a skeleton rest while they are out of sight, which saves battery: scrolled away, in a tab that doesn't
  show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `SketchCombobox` or a `SketchTagInput` whether its list is open.
- A screen reader says whether a `SketchMenu` or a `SketchPopover` is open, on the button that opens it.
- A screen reader says whether the calendar of a `SketchDateTimePicker` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- `fixedSize` in the style of a `SketchSwipeRow` sets the width of an action. It set that of the row too.
- `fixedSize` in the style of a `SketchNumberField` sets the size of the field. It set that of its two buttons too,
  which then ran out of the field.

## 5.9.0

### Added

- `RawStatGroup`: put it round `SketchStat`s that are beside each other, and their numbers have the same size.
- `SketchFrame.builder` builds the content with the current foreground colour. Use it for text on a surface that changes
  from light to dark, so that the text can be read all the time.
- The skill `sketch-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCornerScale`, `RawDataTableController`, `RawOtpController`,
  `RawTapTargetScope`, `RawToastController` and `RawWidgetsLocalizations` now, so you don't have to import ui_core for
  them.
- `SketchFrame.extendBelow`: for a panel of your own at the bottom of the screen, so that no edge shows there.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- Pages with a pen that you can see through (`SketchPen.marker`, `ballpoint`, `chalk`, `charcoal`) scroll more smoothly
  in a phone's browser. The strokes look the same.

### Fixed

- The steps of a `SketchBreadcrumb` have even spaces between them now, also beside a short one and before the last.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- The highlight of a half of a `SketchSplitButton`, of a `SketchButtonGroup` and of a `SketchSegmentedButton` filled the
  corners outside the `shape` of its style. Now it stays inside.
- The number of a step in a `SketchStepProgress` can be read all the time while its circle fills.
- The lists of a `SketchCombobox` and a `SketchTagInput` mark their rows as that of a `SketchSelect` does: the selected
  row has only a tick, the row under the mouse is shaded, and the row that the arrow keys are on has a zigzag under its
  text.
- A press on the arrow of a `SketchCombobox` opens its list. It did nothing.
- A `SketchTagInput` is as high as a `SketchTextField`, with a tag as without one: 48 on a touch screen, 40 with a
  mouse. It was 6 px higher.
- The rings of a line or area chart and the space between the lines of a pie chart's hatching had the page's colour,
  also on a card. Now they show what is behind the chart.
- At a large text size a `SketchDateRangePicker` shows its whole range, on a second line where it needs one. The last
  date was cut off.
- With a single share, `SketchPieChart` stayed empty where `SketchEffects.wobble` is 0. Now it shows the ring.

## 5.8.1

### Fixed

- With several lines in a `SketchTextField` the `trailing` stands on the last one, in its middle, at 200 % text and in
  every size of field. It stood at the top. A message field of one line is as high as any other field.
- A card in a `SketchBoard` shows that the keyboard is on it by its line, gone over in the accent as a field's is. It had a
  short squiggle under one corner, in the gap to the next card.
- The list of a `SketchCombobox` and a `SketchTagInput` stands 4 clear of its field, over it too, as a `SketchSelect`'s. It
  touched the field.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 5.8.0

### Added

- `SketchMenuItem.checked`: the choice in force has a tick at the end of its row, in `SketchMenu`, `SketchContextMenu` and
  `SketchMenuBar`. The rows' words keep one edge, the keys start on it, and a screen reader says that it is chosen.

### Fixed

- In a round theme the box of a `SketchCheckbox` keeps a square's corners, 5 at the most. It became a circle and read as
  a radio. Its own style still says otherwise.
- On a phone one key in a `SketchScreen`'s footer is as wide as the page, in the thumb's reach. It was as wide as its
  words, at the end; from 600 wide it still is.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- A picture or rows flush in a `SketchCard`, with `padding: EdgeInsets.zero`, stand inside its drawn line and take its
  corners. They covered the line, and in a theme with round corners stood out past them.
- Charts and `SketchMeter.parts` fill their series in the theme's `SketchHatch.pattern`, as a progress bar and a tag do:
  crossed, in a zigzag, dotted, dashed or flat. They were hatched whatever the theme said. Each series still differs
  from the others without its colour. With `SketchHatchPattern.hachure` nothing changes.
- The agent skill's pagination example starts at the first page. It started at page 0, which is an error in a debug
  build, and marked no page.

## 5.7.0

### Added

- A skill for coding agents, `sketch-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Sketch, and a checklist. `dart run skills@ get --skill sketch-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, with no grip. The bottom sheet did
  so from 1024, as a dialog of its own; the action sheet stood at the foot. What is typed in one stays when the
  window's width changes. On a phone they rise from the foot as before. `dialogFrom` on `showSketchBottomSheet` and
  `showSketchActionSheet` sets the width; null keeps them at the foot of every window.
- An action sheet has no empty line over its title.
- A `SketchScreen` stands in the middle of a wide window, with its bar and its footer. It stood at the start.
  `alignment` stands it elsewhere: `AlignmentDirectional.topStart` where it was.

### Deprecated

- `dialogOnDesk` on `showSketchBottomSheet`: use `dialogFrom: null`.

### Fixed

- `SketchApp` and `SketchHost` paint Sketch's paper under every page, also where the device asks for less motion.
  There an app's page without a `SketchScreen` had none, and on the web the light words of dark mode stood on white.
- `SketchSlideToConfirm` fills its track to the far side of the knob, and all of it once the knob is at the end. The
  fill stopped half-way under the knob.
- The action of a toast stands on the line of its message. It stood up to two pixels beside it. Beside several lines it
  stands in their middle, as before.
- New `colors` in `SketchThemeData.copyWith` change the text's colours alone. The typefaces, sizes and weights you had set
  in the `textTheme` went back to Sketch's own.
- A `SketchNumberField` takes a tap over its whole height. A tap over or under the number did nothing.
- A key with words at the end of a page's bar stands on the page's margin; it stood 8 outside it.
- Dashed frames, the place a card is dropped in and the one for files, have the corners of the style that is on.
- `package:sketch_ui/sketch_ui.dart` exports ui_core's `RawCarouselController`, `RawCorner`, `RawForm`, `RawGlyph`,
  `RawGlyphs`, `RawNamedPalette`, `RawRangeValues`, `RawTextField` and `RawTypeface`, which the README and the docs tell
  a page to use. It had to import ui_core for them.
- An iPhone's Reduce Motion reaches the page change, the spinner and the skeleton. They moved on; only Android's setting
  and the web's reached them.

## 5.6.0

### Added

- `namedRanges` on `SketchCalendar.range` and `SketchDateRangePicker`: ranges to choose by their names, "Last 7 days"
  or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `SketchChip.focusNode`.
- `SketchPopover.alignEnd`: what a key at the end of a page opens may end where the key does, as a `SketchMenu` may. It
  ran past the page's edge.

### Changed

- Under a mouse a tab of a `SketchTabBar` shows its name in full ink, and nothing is laid under it. A
  `SketchSegmentedButton`, a `SketchNavigationBar` and a `SketchNavigationRail` stay as they are.

### Fixed

- On a phone `SketchCalendar` is as wide as the page. It left room at one side.
- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `SketchTooltip` says the same. On the web it heard it twice.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `SketchTagInput` shows its whole hint. It was cut after a few letters.
- A long `SketchTextField` hint ends in an ellipsis inside its box. In a field that grows with its text it ran on below.
- A `SketchTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- The names of a `SketchNavigationBar`, a `SketchNavigationRail` and a `SketchScaffold`'s places are one size. Where one
  was too long for its place, it alone was set smaller.
- On the web a page scrolls with less work: the graphics card draws the pencil's lines, its hatching and the paper
  inside them. The browser drew each anew for every place it scrolled to.

## 5.5.0

### Added

- `SketchSlideToConfirm` and `SketchHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `SketchMentions` round a text field: people after @, commands after /, each one piece of the text.
- `SketchThumbnail` and `showSketchImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `SketchBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `SketchThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `SketchTextField`: how the text could go on, quieter than what is typed.
- `SketchDataTable.detailBuilder`: rows that open to show more under them.
- `SketchMeter.parts`: a meter of several parts, each hatched in a colour of its own, picked by a pointer, a tap or the
  arrow keys.

### Fixed

- The chosen segment of a `SketchSegmentedButton` keeps its look under the pointer.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `SketchPage` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in a
  preview. It asked the device alone.

## 5.4.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `SketchSwap` (a word or an icon changes where
  it stands and its width follows), `SketchAnimatedRows` (rows come, go and move over), `SketchCounter` (a number that
  moves on digit by digit), `SketchArrivingText` (text that arrives in pieces, without moving what is already there),
  `SketchFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `SketchWorkMark` (waiting, working, needs you, paused, done, failed), `SketchCodeBlock` (lines with numbers,
  additions, removals and copying) and `SketchSoundBars` (a recording drawn as bars, to move through or as it is made).
  Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's language
  and a slot in the theme.
- A timeline's entry takes a `mark`, a `SketchWorkMark` for one, in place of its dot. The line makes room for it, at
  any text size.
- The package includes Fantasque Sans Mono, a fixed-width typeface, for `SketchCodeBlock`. On the web, Flutter has none
  of its own. Your app's own still wins, in the theme or on the block.
- `SketchSegment.badge` puts a small count after the text of a segment or a tab, such as a `SketchBadge`. Say what it
  counts in `semanticLabel`.

### Fixed

- A disclosure's title keeps clear of its chevron where it fills the row, as in large text on a phone. One that is no
  plain text (a mark and words) says its own words to a screen reader; it was a button without a name.
- The count at the end of a `SketchAvatarGroup` reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.
- The words in a `SketchSegmentedButton` keep more room to the lines beside them, as far as the row has it.
- The label of a `SketchGauge` that has no room inside the scale stands under it, whole, over the gauge's width and on
  two lines if it needs them. It was cut there.

## 5.3.3

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. A popover's content scrolls where it has no room.
  Asks for ui_core ^3.14.0.
- The example's Charcoal preset (`example/lib/presets/sketch_presets.dart`): charcoal on toned paper, white chalk on
  black paper in dark mode.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `SketchSkeleton` and `SketchSparkline` without a `width` fill the width they are given (160 in a `Row`, which gives
  them none). They drew nothing in a `Column` that lines its children up at the start, and in a `Row`.
- `SketchDivider` in a `Row` draws nothing, as Flutter's `Divider` does. The app stopped responding.

## 5.3.2

- A date field's calendar opens on the side of the field with more room and scrolls where neither side holds it whole.
  On a phone on its side it showed a week or two, and the rest of the month was out of reach. It opens with the chosen
  day's week in view, or today's.
- `SketchListTile.value` stands under the title, whole, where it leaves the title no room for its longest word: a long
  e-mail address on a phone. The title broke inside its word, and the value ran off the row. A row with room for both
  looks as it did. Asks for ui_core ^3.12.0.

## 5.3.1

- `SketchAvatarGroup` keeps every face's initials whole. The faces overlap by 30%, as before, but less where the next
  one would cover a face's initials.
- `SketchMeter` puts its figure under its label where the two don't fit side by side. A long figure (German at 1.5 times
  the text size) overflowed the line.
- `SketchTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `SketchSwitchListTile` keeps a row's 16 at its end, so its switch ends where another row's trailing control does; it
  kept 12.
- `SketchBadge`: its count reads at 15 (was 12, about 6.5 pt of ink), cap-centred down the disc and set back by the
  hand's lean so it stands in the disc's middle; it no longer stretches to the height it is given.
- `SketchTag.icon`: a glyph in place of the tone's pip, in its colour at 12 by default: a hash before an ID, where the
  neutral pip's dash would read as a minus.
- `SketchFileUpload.dragging`: an app that takes drops sets it while a file is over the box, and its dashed line goes
  over in the accent pencil, half again as heavy.
- `SketchListTile`: a control at the end of a row that presses (its menu key, a switch) keeps a node of its own, so a
  screen reader reaches it apart from the row and its press runs it, not the row. It was merged into the row's node.
- `SketchMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0.
- `sketchLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- New `SketchAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `SketchDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader hears
  its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `SketchFieldset` and `SketchCheckboxGroup<T>`: controls that answer one question share one legend, one note and
  one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `SketchToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right to
  left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text field
  keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- A `SketchDisclosure` row's wash stands 12 round the title and the chevron on every side, reaching 4 past the rules'
  ends; the title stays 8 in from the rules, as the body's words are. At large text the row grows with 12 above and
  below its words.
- `SketchStat` takes `change`, `trend`, `increaseIsPositive`, `footnote`, `history` and `historySummary`: a
  pencilled arrow and the signed change in the success or the danger ink, a sparkline and a quiet line at the foot.
  When its label and value are `Text`s (or `semanticLabel` and `semanticValue` give their words) it is built on
  ui_core's `RawStat`, and a screen reader hears the label as the node's name and the figure, the change and the
  note as its value; otherwise its words merge as before.
- `SketchStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's `RawStatValue(fit: true)`), so a
  row of stats lined up by baseline stays on one line. At large text the change's note goes under the change rather
  than past the tile's edge.
- New `SketchMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition` and `RawChatStatus` are exported with the parts.
- New `SketchGauge`: a reading on a dial drawn in pencil, gone over in the accent up to the reading, with a hand-drawn
  needle. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do, and `valueFormat` writes the
  reading and the scale's ends with their unit (else a whole percentage of the scale). A screen reader hears one node:
  `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `SketchHeatmap`: a grid of values in pencil, hatched denser with the value and cross-hatched at the top step;
  the picked cell boxed in heavier pencil. A mouse shows the cell under it, a tap holds one, a finger scrubs along a
  row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends (with Control or Command,
  the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about the data, or the picked
  cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own cell. Built on ui_core's
  `RawHeatmap`.
- New `SketchScatterChart`: points against two scales in pencil: filled and open circles and small boxes on faint
  ruling; the picked one crossed through. Each series has its own mark as well as its own ink. A mouse shows the
  nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series' points
  and Up and Down move between series. A screen reader hears `semanticLabel` and a sentence about the data, or the
  picked point, and Show data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `SketchRulerPicker`: a value picked on a ruler, short pencil strokes, the value over the scale and a heavy accent
  stroke over the middle. A drag moves the scale and a fling coasts onto a step. It is one Tab stop: the arrows step it
  (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go to the ends, and a screen reader
  hears a slider. Built on ui_core's `RawRulerPicker`.
- New `SketchDialPicker`: a value picked round the gauge's pencilled arc, as `SketchGauge` reads one, the accent stroke
  up to the value and the needle with a pencilled disc at its tip. A press or a drag points it at the pointer; the
  arrows, Page Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's
  `RawDialPicker`.
- New `SketchDateTimePicker`: a day and a time typed in one pencil box, a calendar key at its end that opens the month
  and the time on a sheet of paper under it. Each figure is a stop the arrows step and digits type; OK sets the day
  and the time at once, Cancel or Escape leaves the value as it was. Built on ui_core's `RawDateTimeField` and
  `RawDateTimePicker`. Where the day and the time do not fit on one line (large text, a narrow phone), the time goes
  under the day, and a day wider than the field breaks after a separator.
- New `SketchTour` and `SketchTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is a pencilled panel, Next the primary button.
  Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when the tour ends;
  a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and nothing under it.
  With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is exported with the
  parts.
- `SketchContextMenu` takes `mergeSemantics`: what it holds and its Show menu are heard as one node, for a child that
  is one thing (a message, a file's tile); a `SketchMessageBubble` in one reads as one sentence with Show menu as its
  action. `regionLabel` names the region a child of several parts stands in.
- `SketchCalendar`'s day names stay whole in their columns at large text ("Mo", never "M" over "o"), drawn smaller
  where they outgrow them.
- `SketchScatterChart` and `SketchHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- The room beside a chart's scale grows with its values ("2 h 40 min"), the scale names every second value at large
  text, and a long series name takes a second line in every chart's key; they ran past the chart or over each other.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `SketchRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `SketchGauge` and a `SketchDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis, and the two ends of the scale are written at one size.
- A `SketchTag` label wider than its line ends in an ellipsis; it ran past the edge. A `SketchChip`'s does too; it
  faded, and in a right-to-left language the fade hid its first words.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- `SketchAppBar` grows with its title: at 200% text, and in a tall script such as Arabic, the title stood on the pencil
  line and touched the window's edge. It now keeps 8 above and below its line; at the normal text size the bar is as
  tall as it was. The name at the head of `SketchSideNavigation` grows the same way and stays level with it.
- A pointer or a press over a chosen `SketchListTile` or `SketchDataTable` row lies over the choice's wash. In
  a list it replaced it, so the chosen row looked like any other, and a chosen table row did not answer the pointer.
- Buttons, split buttons, button groups, segmented controls, text and search fields, input groups and the boxes of the
  other fields grow with the reader's text. They kept close to their own height while the text doubled, so at 200% a
  tall letter lost its top or its tail, and an Arabic one the dots that tell it from another. Each takes the room its
  line gains, so the controls of a row stay one height, and at the normal text size each is as tall as it was. A
  `SketchSheet`'s title wraps onto up to three lines; it was cut to one.
- Each step of a `SketchTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `SketchRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- A field in error shows the keyboard's focus: the line's second pass is drawn in the accent over the red line, on a
  text field, a text area, a password field, an input group, a one-time code's slot, a select and a date field.
  Before, the red line stayed as it was and only the caret, or nothing, showed the focus.
- A select and a date field answer a finger as soon as it is down: the pencil's wash and a heavier line, as a plain
  button is pressed. They showed nothing until the menu or the calendar opened.
- `SketchRadioGroup` takes `errorText` and `error`, drawn as a text field's error: the message under it, every
  circle and the chosen dot in the danger colour, the circle drawn twice, each radio heard as invalid.
- A checkbox, a radio group, a select, a date or time field, a number field, a combobox, a tag input and a text field
  inside a `SketchField` in error draw their error state, and the controls are heard as invalid.
- `SketchDecoration.emphasisColor` draws the line's second pass in its own colour.

## 5.0.1

- Page dots, a carousel's too, take the pencil wash under a pointer and a darker one while held, each in its own
  cell, as a radio does. They answered neither.
- A data table's page check takes the same wash under a pointer and a press.
- The cross that takes a label out of a `SketchTagInput` takes the wash too, inside the tag's box. It answered
  neither.
- A rating's keyboard focus shows on a filled star: its hatch is drawn in the paper's colour over the ink, where a
  hatch of the ink's own colour did not show.
- A reorderable row's grip shows the keyboard's focus: a short pencil zigzag under it, as under a glyph key's
  glyph. Tab reached the grip before and nothing showed.
- A text field with no label shows the focus its first Tab brings, whatever came before. After a pointer's press on
  a page since left, on a page with no other control, the field missed the key that brought the focus and showed
  only its caret until the next key. `SketchFocusShown`, which watches the focus of an input group, a number field,
  a combobox, a tag input and the command palette's field, hears that key too.

## 5.0.0

Sketch stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its parts.
Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on sketch_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `sketch_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** sketch_ui depends on ui_core and lucide_icons_flutter alone. An app that uses
  Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`SketchApp` and `SketchTheme` no longer install Material's and Cupertino's English words.** Sketch's parts need
  none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  SketchApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const NotesPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `SketchColors`: `ink`, `inkMuted`, `inkFaint`, `inkDisabled`, `hoverWash` and `pressWash` (`text`,
    `textMuted`, `disabledLine`, `disabledText`, `hoverOverlay` and `pressOverlay`), on the constructor and
    `copyWith` too; the constructor takes `text`, `textMuted`, `disabledLine` and `disabledText` as required, as
    4.1 asserted one of each pair. `SketchMetrics.stateWash` (`stateLayerSize`).
  - `SketchInk` (`SketchDecoration`, now the class itself) and its `wash` (`overlay`); `ink` on `SketchFrame`
    and `SketchWallFrame` (`decoration`, now required).
  - In `sketch_parts.dart`: `SketchInkPainter`, `SketchInkClipper`, `SketchStateWash`, `SketchRadioFace`,
    `SketchSwitchFace` and `SketchHandWash` (`SketchDecorationPainter`, `SketchDecorationClipper`,
    `SketchStateLayer`, `SketchRadioIndicator`, `SketchSwitchIndicator` and `SketchHandHighlight`); their `ink`
    (`decoration`, now required on `SketchDecorationPainter`) and `wash` (`color`); `SketchMenuRow.lit`
    (`highlighted`); `sketchWords`, `sketchWordsOf`, `sketchChoiceWash`, `sketchFaceSize`, `sketchInkOutline`
    and `sketchInk` (`sketchSlotText`, `sketchStringOf`, `sketchChoiceOverlay`, `sketchControlSize`,
    `sketchDecorationOutline` and `sketchDecoration`).
- **Removed, deprecated in 0.3:** `SketchPencil.ring`. A round part is drawn by hand: stroke `SketchPencil.circle`,
  fill `SketchPencil.disc`.

### Also in 5.0.0

- A `SketchPage`'s page is a new screen to a screen reader: its route scopes its semantics, as a `MaterialPageRoute` and
  `SketchPageRoute` do. In 4.x a push or a pop of a router's page was not heard as a move to another screen.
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
  - `SketchColors`: `ink`, `inkMuted`, `inkFaint` and `inkDisabled` are `text`, `textMuted`, `disabledLine` and
    `disabledText`, in `copyWith` too; `hoverWash` and `pressWash` are `hoverOverlay` and `pressOverlay`.
  - `SketchMetrics.stateWash` is `stateLayerSize`.
  - `SketchInk` is `SketchDecoration` (a part's paper, hatching, line, shape and shadows, as a `BoxDecoration`
    describes a box), its `wash` is `overlay`; `SketchInkPainter` is `SketchDecorationPainter`; `SketchFrame.ink`
    is `decoration`.
  - In `sketch_parts.dart`: `SketchInkClipper`, `SketchHandWash`, `SketchStateWash`, `SketchRadioFace` and
    `SketchSwitchFace` are `SketchDecorationClipper`, `SketchHandHighlight`, `SketchStateLayer` (its `wash` is
    `color`), `SketchRadioIndicator` and `SketchSwitchIndicator`; `SketchWallFrame.ink` is `decoration`;
    `SketchMenuRow.lit` is `highlighted`; `sketchChoiceWash`, `sketchFaceSize`, `sketchInk`, `sketchInkOutline`,
    `sketchWords` and `sketchWordsOf` are `sketchChoiceOverlay`, `sketchControlSize`, `sketchDecoration`,
    `sketchDecorationOutline`, `sketchSlotText` and `sketchStringOf`.
- A part that only sorts by the window's width (a dialog on the desk, a wide picker) reads the width alone, so a change of the window's height doesn't rebuild it.
- The API docs use plain Flutter words: text, colour, overlay, surface, decoration, light and dark mode.
- **Text fields on ui_core.** `SketchTextField` and every Sketch part that takes typing are ui_core's `RawTextField`,
  with Sketch's own copy and paste menu (`SketchTextContextMenu`: menu rows on a sheet of paper, one line on a phone
  that pages what doesn't fit, a list on a desktop), selection handles (`SketchTextSelectionControls`: a pencilled dot
  on a stem) and lens (`SketchTextMagnifier`), light and dark. The text, the caret and the box are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Sketch.** `SketchTheme` no longer puts a Material `Theme` under its parts: the menu's words come
  from ui_core's `RawWidgetsLocalizations`. Sketch's own routes (`SketchApp`, `SketchPageRoute`) change pages as before;
  an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: sketchPageTransitions)`.
- **`SketchApp` and `SketchTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app gives
  none, they give an app's own Material or Cupertino widgets Material's and Cupertino's English words. 5.0 stops giving
  them: an app that uses Material or Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** sketch_ui depends on ui_core ^3.2.0 and lucide_icons_flutter, and on
  material_ui and cupertino_ui only for the words `SketchApp` and `SketchTheme` give.

## 4.0.0

Sketch on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await sketchLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** sketch_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing sketch_ui draws or does changes. Take `sketch_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no sketch_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`sketch_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:sketch_ui/sketch_parts.dart`. Nothing else it carried has a replacement. `sketch_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`SketchInventory` is gone.** The component checklist has no replacement.

## 2.1.1

- The current page takes a click, as its neighbours do.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.2

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.1

- Long tab labels keep their first letters and end with an ellipsis, including beside an icon.

## 2.0.0

- 2.0: make Sketch yours; the look's signature, as options on the theme; measures and motion on the theme; the two
  hands are typefaces; glyphs and tokens on the theme; words as widgets; a style for every part; lines keep their
  state; nothing is held to a band or moved to meet a ratio; five presets as code; helpers for an app's own parts.

## 0.3.0

- Requires ui_core 1.0.0; `SketchApp`: the app, on Flutter's widgets layer, as `CupertinoApp` is; breaking: one
  palette; breaking: a smaller main library; breaking: the labels keep their hand; corners in pairs; drawn by hand all
  the way through; `SketchIcon` and `SketchIcons`; a tree's rows line up at every depth.

## 0.2.0

- Requires ui_core 0.9.0; one import draws an app; `sketch_parts.dart` and `sketch_host.dart` follow semantic
  versioning; `SketchOtpField` with no `semanticLabel` is named by the app's localizations (ui_core's
  `oneTimeCodeLabel`); `SketchSideNavigation`, the scaffold's side column from 1024 wide, takes any footer.

## 0.1.0

- First release of Sketch; `SketchInventory.registry` (`package:sketch_ui/sketch_parts.dart`); the pencil;
  `SketchEffects` tunes the decorative layers; corners on ui_core's `RawStyle.corners`; a date field writes the day in
  the app's locale ("Nov 23, 2026" in English); keyboard focus is drawn in the part, shown under the keyboard alone.
