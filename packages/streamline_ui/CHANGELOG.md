## 5.14.0

### Added

- `StreamlineDevice` gives a computer sizes of its own. With `desktop` buttons are 40 high and not 48, fields 42 and
  not 50, rows of a menu 36 and not 44. With `mobile` they are as large as before, and a mouse gets the room of a
  finger too, for a till or a screen on a wall. Set `device` on `StreamlineApp`, on a `StreamlineHost` or in
  `StreamlineThemeData`; `StreamlineDevice.adaptive(context)` asks the device. Without it nothing changes, and a
  `density` still sets the sizes whatever the device is.
- `StreamlineContents` lists the headings of a long page beside it, marks the one that is read and goes to any of
  them. On a phone a button above the page opens the list.
- `StreamlineDatePicker`, `StreamlineDateRangePicker` and `StreamlineCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `StreamlineTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `StreamlineStepProgress` and `StreamlineTimeline` after the name, such as "Payment,
  done". It read the name alone.

## 5.13.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `StreamlineTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin",
  it showed the new ones.
- On a phone held sideways a `StreamlineNavigationRail` and the side of a `StreamlineScaffold` keep clear of the
  notch. It lay over the icons.

## 5.12.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `streamline-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `StreamlineMentions` opens and closes with a movement, as that of a `StreamlineSelect` does. It was
  there and gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Enter goes through a `StreamlineTour` from step to step: the focus stays on Next. It was lost after the first step.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- With `dialogFrom: null`, a press beside a sheet of `showStreamlineBottomSheet` or `showStreamlineActionSheet` in a
  wide window closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.
- A menu, the list of a select or another field, a popover, a tooltip, the command palette and a toast fade as they
  leave, as a dialog does. They stood there whole until the end and were gone in one frame, the command palette over a
  page that was bright again.
- A row taken up in a `StreamlineReorderableList` hides the rows it passes over. Their words were read through its own.
- A row taken up in a `StreamlineReorderableList` leaves the line under it in the list. It went along on the row's lower
  edge.

## 5.11.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `StreamlineCombobox` and of a `StreamlineTagInput` opens and closes with a movement, as that of a
  `StreamlineSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.10.0

### Added

- A quick push turns a `StreamlineSwitch`, also when it ends before the middle.
- `StreamlineListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- In a browser the glow of a `StreamlineGauge` and of the picked slice of a donut chart, and the shadows of needles and
  pointers, are drawn faster. They look the same.
- Escape in a `StreamlineSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `StreamlineSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that
  starts with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `StreamlineSlider` or `StreamlineRangeSlider` puts it back where the drag began. It needs
  ui_core 3.24.0.
- Tab reaches a `StreamlineNavigationBar` and a `StreamlineNavigationRail` once, at the selected destination, and the
  arrow keys, Home and End move between the destinations, as in the scaffold. It needs ui_core 3.24.0.
- Texts share the height of their line equally above and below the letters, as in CSS and the other design systems. Many
  stand one pixel lower, in the middle of their row, and no box changes its size. A text of your own with a `height` can
  move by one or two pixels too.

### Fixed

- The text in an empty `StreamlineTagInput` starts 18 px from the edge, like the text in a `StreamlineTextField`. It
  was 16.
- A widget test in a browser (`flutter test --platform chrome`) of an app with `StreamlineApp` ends without a pending timer. The
  app waited for its shader, which never comes in a test.
- The options in the lists of `StreamlineSelect`, `StreamlineCombobox` and `StreamlineTagInput` start where the text in
  the field does. They were 2 px further in.
- In a `StreamlineToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it.
  Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away. It does the same in each pane of a `StreamlineSplitView`.
- A finger hits the cross of a tag in a `StreamlineTagInput` over 36 x 36 px. It was 26 x 26.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- A `StreamlineTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the
  mouse is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a progress bar without a value rest while they are out of sight, which saves battery: scrolled away, in
  a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `StreamlinePopover` is open, on the button that opens it.
- A screen reader says whether a `StreamlineMenu` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `StreamlineGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring past
  its own frame.
- In a browser the first date picker opens without a pause also in an app that shows Streamline from its first frame.

## 5.9.0

### Added

- `StreamlineStatGroup`: put it round `StreamlineStat`s that are beside each other, and their numbers have the same
  size.
- The skill `streamline-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- `StreamlinePaint` and `StreamlineCanvas` paint a widget of your own in Streamline's style, such as a dial or a lamp:
  boxes, circles and lines in a colour or a gradient, with shadows.
- `StreamlineMedia.clipBehavior`: use `Clip.none` for a picture that is round already.
- The package exports `RawOtpController`, `RawOverlayAnchor`, `RawPopoverAlign`, `RawPopoverSide`, `RawSheetEdge`,
  `RawToastController` and `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- Pages are drawn faster in a browser. They look the same.
- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.

### Fixed

- The steps of a `StreamlineBreadcrumb` have even spaces between them now, also beside a short one, and the arrows are
  vertically centred on the text. They were 1 px too low.
- The number of a day in a `StreamlineCalendar` can be read all the time while the day is chosen.
- A `StreamlineIconButton` or a `StreamlineButton` in a `StreamlineTextField` or a `StreamlineInputGroup` was only 3 px
  from the field's edge, with a larger space after it. Now it is 34 high, as the field's own buttons are, with 8 px
  above, below and after it.
- At 200 % text size a `StreamlineTextField` that grows with its lines is as high with one of them as the other fields,
  67. It stayed 50.
- Numbers that you make smaller to fit a `StreamlineReadout`, such as with a `FittedBox`, were up to 7 px too high. Now
  they are in the middle.
- A page without a navigation bar has no shade along its bottom edge any more.
- In a debug build a `StreamlineDialPicker` with more than 60 steps, such as 0 to 100, threw an error and had no scale.
  Now it shows the numbers of its scale.

## 5.8.0

### Added

- `StreamlineShapes.key`: the corner of what is pressed as a key: a button, an icon button, a chip, a button group, a
  floating action button, a field's keys, a hold to confirm and a navigation's places. Null, as before, is round ends.
  The example's preset Brushed has 8.
- `StreamlineShapes.fullMaxRadius`: the most a round end's corner may be, on a key, a chip, a tag, a badge, a floating
  action button, a navigation bar's place and a calendar's day. Null, as before, is half their height. Under 24 the
  corners of the small parts, a tick box, a segment, a key's cap, a page's number, the plate of a colour picker, shrink
  alike.

### Fixed

- The list of a `StreamlineCombobox`, a `StreamlineTagInput` and a `StreamlineMentions`, and a command palette, mark one
  row, and the focus ring comes with the first arrow key. It was there as soon as they opened.
- A list that opens upwards keeps as far from its field as one that opens downwards. It touched it.
- The words in a field and in a select stand in its middle, at 200 % text too. With several lines the button at the end
  keeps to the middle of the last one.
- The first arrow key in an open `StreamlineSelect` goes on from its value, as in a `StreamlineCombobox`.
- A list or a sheet that scrolls can get less room while it is open without an error in the log.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 5.7.0

### Added

- `StreamlineMenuEntry.checked`: the choice in force has a check at the end of its row. The keys start on it, and a screen
  reader says that it is chosen.

### Fixed

- A page scrolls at a phone's full rate: on a Pixel 10 at 114 to 119 frames a second where it was 101 to 112. The shade
  inside a groove, a window or a seat was blurred anew for every frame it was in; now the program that draws it on the
  web draws it everywhere. It looks the same.
- `StreamlineShapes.bezel` sets how wide the chrome rims are, as it says: a card's, and every other rim in proportion.
  It could be set and changed nothing. With the default, 3, everything looks the same.
- `StreamlineMenu` shows an entry's `labelWidget`. It showed the label's words; the menu bar and the context menu had it.
- A bottom sheet over a tab bar ends at the bar. Its frame, which runs on past the screen's edge, lay over the bar's top
  and cut its signs.
- With less motion a page that closes is gone within 100 ms. With an iPhone's Reduce Motion it stood there unchanged for
  320 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- A picture or rows flush in a `StreamlineCard`, with `padding: EdgeInsets.zero`, stand inside its chrome bezel and take
  its corners. They covered the bezel, and stood out past the corners.

## 5.6.0

### Added

- A skill for coding agents, `streamline-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Streamline, and a checklist. `dart run skills@ get --skill streamline-ui-screens` puts it in your
  app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showStreamlineBottomSheet` and `showStreamlineActionSheet` sets the width; null keeps them at the foot of every
  window.

### Fixed

- `StreamlineSlideToConfirm` fills its track to the far side of the knob, and all of it once the knob is at the end.
  The fill stopped half-way under the knob.
- The action of a toast stands on the line of its message. It stood up to two pixels beside it. Beside several lines it
  stands in their middle, as before.
- New `colors` in `StreamlineThemeData.copyWith` change the text's colours alone. The sizes and weights you had set in the
  `textTheme` went back to Streamline's own.
- A key with words at the end of a page's bar stands on the page's margin; it stood 8 outside it.
- `package:streamline_ui/streamline_ui.dart` exports ui_core's `RawTapTargetScope` and `RawTapTargets`, which the README
  and the docs tell a page to use. It had to import ui_core for them.
- An iPhone's Reduce Motion reaches the page change, dialogs, menus, the command palette, the spinner, the progress bar,
  the gauge and the switch. They moved on; only Android's setting and the web's reached them.

## 5.5.0

### Added

- `namedRanges` on `StreamlineCalendar.range` and `StreamlineDateRangePicker`: ranges to choose by their names, "Last
  7 days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen
  is marked. They stand beside the calendar, and on a phone in a row over it.
- `StreamlineChip.focusNode`.

### Fixed

- On a phone `StreamlineCalendar` is as wide as the page. It left room at one side.
- A screen reader hears a control's name once where its `StreamlineTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- A count on a place's icon can be heard: `StreamlineDestination.semanticLabel`. A screen reader heard the place's name
  alone.
- `StreamlineSegmentedButton`, `StreamlineToggleGroup` and `StreamlineTabBar` take their height from `minimumSize`, as a
  button and a field do, so that all in one row can have one height.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `StreamlineTagInput` shows its whole hint. It was cut after a few letters.
- A `StreamlineTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone,
  at once.
- A toast is as wide as its words and its action need, up to 440. It was 440 wide however few they were, with a hole
  before its action.
- A field that grows from one line (`minLines: 1`) is as high as a field of one line until it does, with its words, its
  icon and its key on that line. It stood 68 high beside a key, its words above the key's middle.
- `StreamlinePopover.align` and `StreamlineMenu.align`: what opens ends where its button does. At the end of a page it
  ran past the page.
- A mouse lays no light on the keys of a `StreamlineTabBar` and a `StreamlineSegmentedButton`, nor round the signs of a
  `StreamlineNavigationBar` and a rail. A press and the keyboard's lamp show as before.

## 5.4.0

### Added

- `StreamlineSlideToConfirm` and `StreamlineHoldToConfirm`, for a step that should not happen by accident. `onConfirm`
  may take its time and may fail: the part shows both.
- `StreamlineMentions` round a text field: people after @, commands after /, each one piece of the text.
- `StreamlineThumbnail` and `showStreamlineImageViewer`: a picture opens out of its small one. Page to the next, zoom
  in, or pull it away to close it.
- `StreamlineBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `StreamlineThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `StreamlineTextField`: how the text could go on, quieter than what is typed.
- `StreamlineDataTable.detailBuilder`: rows that open to show more under them.
- `StreamlineMeter.parts`: a meter of several parts, each its own pane of glass, picked by a pointer, a tap or the arrow
  keys.
- `StreamlineMenuEntry.labelWidget`: an entry's words as a widget, such as a `StreamlineSwap` that changes while the
  menu is open.

### Fixed

- The chosen key of a `StreamlineSegmentedButton` keeps its look under the pointer.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `StreamlineScaffold` ends at the top of a phone's keyboard, so a field at its foot stays in sight. An app
  that padded the page for the keyboard itself has the room twice until it takes that out.
- An iPhone's swipe from the screen's start edge goes back from a `StreamlinePageRoute`.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `StreamlineTooltip` with only a `richMessage` shows; it never came up.

## 5.3.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `StreamlineSwap` (a word or an icon changes
  where it stands and its width follows), `StreamlineAnimatedRows` (rows come, go and move over), `StreamlineCounter` (a
  number that moves on digit by digit), `StreamlineArrivingText` (text that arrives in pieces, without moving what is
  already there), `StreamlineFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way
  back), `StreamlineWorkMark` (waiting, working, needs you, paused, done, failed), `StreamlineCodeBlock` (lines with
  numbers, additions, removals and copying) and `StreamlineSoundBars` (a recording drawn as bars, to move through or as
  it is made). Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the
  app's language and a slot in the theme.
- A timeline's entry takes a `mark`, a `StreamlineWorkMark` for one, in place of its dot. The line makes room for it,
  at any text size.
- The package includes Courier Prime, a fixed-width typeface, for `StreamlineCodeBlock`. On the web, Flutter has none of
  its own. Your app's own still wins, in the theme or on the block.
- `StreamlineIcons.pause`.

### Changed

- `StreamlineCheckbox` is 28 wide, as in a table's rows; it was 40. What you can press stays 44, and its words line up
  with a radio's. A menu's check row follows.
- A row's handle in a `StreamlineReorderableList` is its six dots at rest. Its key comes under the pointer, a finger
  and the keyboard focus.

### Fixed

- The faces of a `StreamlineAvatarGroup` overlap less where one would cover its neighbour's initials, at any text
  size.
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.2.0

### Added

- Every part has a `style`, and the theme one for each kind of part (`buttonStyle`, `primaryButtonStyle`,
  `chromeButtonStyle`, `cardStyle`, `textFieldStyle`, `chipStyle` and so on): a `StreamlineStyle` with the catalin, the
  enamel or the dial, the words, corners, padding and least size. What an app puts in a part keeps the app's own theme.
- `StreamlineSelect.menuStyle`, `StreamlineMultiSelect.menuStyle` and `StreamlineCombobox.menuStyle`: the style of the
  list they open.
- `StreamlineFinish.asStyle()` and `StreamlineEffects.asStyle()`: the polish of the chrome, or all of the light, of one
  part or of one kind of part. They could only be set for the whole app.
- `StreamlineColors.chrome`: the metal of bezels, trims and chrome keys in a colour of your own: copper, brass, plain
  steel. Without it chrome is silver in light mode and blue steel in dark mode, as before.
- `StreamlineThemeData.density`: lower and narrower controls, `StreamlineDensity.standard` by default.
- `StreamlineThemeData.motion`: how long a key takes down and back.
- `StreamlineTextTheme.from` takes a `fontFamily`, and `copyWith(colors:)` keeps it.
- The example's presets (`example/lib/presets/streamline_presets.dart`), as code to copy: Vivid, Quiet, Plain and
  Brushed.

### Deprecated

- `StreamlineThemeData.day` and `.night`, and `StreamlineColors.day` and `.night`, are `.light` and `.dark`, as in the
  other looks; `StreamlineColors.isDay` is `isLight`. The old names still work, and `dart fix --apply` renames them.

### Fixed

- An extended `StreamlineNavigationRail` always leaves a phone at least 56 of the page beside it, to press on. On a
  phone 320 wide it left 48.
- The on-screen keyboard no longer covers part of a dialog, a side sheet or the command palette. Where the window is too
  short, as on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog or a sheet
  scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Streamline: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a
  `Text`, a part's `textStyle` or a part's theme. They were looked for in `streamline_ui` and drawn in another font.
- `StreamlineSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.

## 5.1.2

- `StreamlineListTile.trailing` stands under the words, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter value at a large text size. The title broke inside its word, and the
  value ran off the row. A row with room for both looks as it did. Asks for ui_core ^3.12.0.
- A key's legend that ends in an ellipsis keeps the accents of its capitals (É, Ü). Its line cut them off.

## 5.1.1

- `StreamlineFloatingActionButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.1.0

- `StreamlineListTile`: a control at the row's end (a "more" key) keeps a node of its own, so Tab, a screen reader and,
  on the web, the browser's focus reach it apart from the row. It was merged into the row's node: Tab stopped on it
  while a screen reader and the browser stayed on the row.
- `StreamlineChatBubble` sets its sender's name and its time on the plaque text's edge; set 6 in, they stood 11 short of
  its words.
- `StreamlineTab.badge`: a count or lamp after a tab's name on its key, so it reads as that tab's rather than the whole
  bank's; a screen reader hears it after the tab's name.
- `StreamlineIcons.image` and `StreamlineIcons.document`: a picture (a frame round a sun over hills) and a page of text,
  for a file that is a photo or a document where `StreamlineIcons.file` would say only "a file".
- `StreamlineButton`: a key's ends narrow from 22 to 10 (a small key's 16 to 8) before its legend takes a second line,
  so "REMOVE FILE" keeps one line in half a phone's dialog.
- `StreamlineButton`: by day a key that takes no press sinks its legend toward its face (7:1 to 2.7:1 for a primary
  key), so it reads as unavailable as it does by night.
- `StreamlineListTile`: the chosen row latches fully in and takes the accent's tint, 1.4:1 off the rows round it by day
  and by night (was 1.1:1). Its subtitle takes the ink there, as the title does: the soft ink read 3.96:1 on the tint by
  day.
- `StreamlineDialog.maxWidth` (440 by default): a dialog that shows a picture or a wide form takes more; the window
  still bounds it.
- `StreamlineBadge`: a count keeps its own 22 high disc in a row taller than it, rather than stretching to the row's
  height.
- `StreamlineFileUpload.dragging`: an app that takes drops sets it while a file is over the plate, and the lamp in its
  corner, where an error's jewel stands, lights.
- `StreamlineFileUpload`: while a file is over it, the whole well answers: its rim takes the lamp's light as a focused
  part's does and the lamp pools in its face, beside the corner lamp, which alone was too small to see during a drag.
- `StreamlineScaffold`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the bar's
  title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding, out of
  line with the title.

## 5.0.0

Streamline joins the family's numbering: streamline_ui goes from 0.2.0 to 5.0.0, the major every look of the family
takes, so a Streamline app moves with the others from here on, and a change that breaks one waits for the family's next
major.

### Moving from 0.2.x

Run `dart fix --apply` first: it renames `StreamlineSegmented` to `StreamlineSegmentedButton`. The old name stays,
deprecated, until the family's next major. Then:

- **Controls take a finger's reach, at Streamline's own size.** Streamline declares its tap targets round the app
  (`StreamlineTheme.tapTargets`, which `StreamlineHost` puts there): 36 by 36 for a finger, the height of its small
  button and its chips, and 24 by 24 for a pointer, unless the app puts its own `RawTapTargetScope` round it
  (`RawTapTargets.material` for Android's 48, `RawTapTargets.cupertino` for Apple's 44). A control drawn under that
  takes a tap over the whole of it, through ui_core's `RawTapTargetPadding`: the faces are drawn as before, and only the
  layout round them grows, where a control needs the room. A chip's and a tag's delete key and a carousel's lamps take
  the floor; the lamps keep their spacing and stand a target apart, and a control drawn at least that size keeps its
  size and spacing. A layout that counted on a control's old size (a row of fixed height, a stack placed by hand) may
  need the room now. A typed date or time field's parts stay drawn touching, so a typed time reads as a picked one
  ("10:00"): a part is as wide as its figures, and a tap off the parts starts typing at the first empty one.

### Fixed

- A page row's gap (…) is printed in cream on its dark bank; it was engraved in the plate's dark ink, which could not be
  read there by day.
### Coming in 5.0.x

- A tap anywhere on a typed date or time field reaches its nearest part, so each part takes a finger's reach while the
  parts stay drawn touching.

## 0.2.0

- `StreamlineSeat` is public: a card, a dialog or a bar tells the parts inside it that they sit in seats cut in its
  enamel (`StreamlineSeat.maybeOf(context)`, `seated`), null on the page. An app's own enamel container wraps its
  content in a `StreamlineSeat`, and the parts inside sit in seats as on a card.
- Sitting in the seat is a choice, `StreamlineMerge`: `separate` keeps a part's own chrome bezel on any surface. Choose
  it with a `StreamlineMergeScope` over a subtree or one part, or by kind in `StreamlineThemeData.merges`
  (`StreamlineMerges`). The nearest choice wins. Words and marks keep the enamel's ink either way, for their contrast.
  Every default is as in 0.1.1, and nothing draws differently.

## 0.1.1

- On the web, an app no longer freezes for seconds as it starts. The renderer compiled about a hundred and fifty
  programs after the first frame, for the parts' shapes, gradients and shadows; they are drawn through one now, which
  the first frame waits for. They look the same, and nothing changes on the other platforms.

## 0.1.0

- First release: Streamline Chrome, controls in 1930s-50s streamline chrome. Polished bezels, vitreous enamel panels
  and cast catalin keys lit from behind by one warm lamp; cream and silver by day, navy and brass by the Space night.
- Keys travel into their bezels under a press and spring back on release; chrome shows one soft reflection under a
  mouse pointer, only while it hovers; keyboard focus lights the gap round the part with the lamp. Every state reads in
  greyscale, and colour changes ease.
- Painted on the canvas: no frames at rest, and a hover repaints only its own part. Light falls from the top start
  corner and mirrors in right-to-left apps.
- `StreamlineEffects` presets from `vivid` to `plain` (mirror, satin or brushed chrome), and
  `StreamlineThemeData.from` for a palette of your own.
- Set in Jost, with Noto Kufi Arabic for Arabic, Persian and Urdu: a geometric Kufi at Jost's weights whose lines are
  as tall as Jost's, so a key or a field holds its height in any of them.
