## 5.15.0

### Added

- `ApplianceDevice` says which device the components are made for. With `desktop` controls are 40 high and rows of a
  menu 36. With `mobile`, for a phone and a tablet, controls are 48 high and rows of a menu 44. Set `device` on
  `ApplianceApp`, on an `ApplianceHost` or in `ApplianceThemeData`. Without it the device decides, as before. With
  `mobile` a mouse gets the room of a finger too, for a till or a screen on a wall. A `density` still sets the sizes
  whatever the device is.
- `ApplianceContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them.
  On a phone a button above the page opens the list.
- `ApplianceDatePicker`, `ApplianceDateField` and `ApplianceDateRangePicker` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. So does `ApplianceCalendar` with the `unit` of its
  controller. `firstWeekday` sets the first day of the week, and `showWeekNumbers` shows the number of each week.
- `ApplianceTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows
  the length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `ApplianceStepper`, `ApplianceMeter` and `ApplianceListTile` after the name, such as
  "Storage, 70%". It read the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.
- The buttons for AM and PM of an `ApplianceTimePicker` hold their words at the largest text. They ran over the edge.
- A screen reader hears the label of `ApplianceDateTimePicker` once. It heard it twice.

## 5.14.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `AppliancePagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which
  then showed another number.
- An `ApplianceTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin",
  it showed the new ones.
- A menu, a popover, a calendar, the card of an `ApplianceTour` and the list of a select, a combobox, a field with tags or mentions close as
  fast as the menu of an `ApplianceMenuBar`. They stood there unchanged for a moment first.
- The chosen row of an `ApplianceMenu` goes straight to its grey as the pointer or a key comes to it. It was pink on the way.
- A screen reader hears the name of an `ApplianceSideSheet` and of an `ApplianceSheetPage` as it opens, and on a
  computer the keyboard focus goes into it. It needs ui_core 3.28.0.
- On Android a screen reader no longer hears the error of an `ApplianceDropZone` twice. It needs ui_core 3.28.0.
- **An `ApplianceSideNavigation` scrolls in a low window, such as that of a phone held sideways.** The last
  destinations ran out of it, where nobody could reach them.
- On a phone held sideways it and an `ApplianceNavigationRail` keep clear of the notch. It lay over the icons.

## 5.13.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `appliance-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of an `ApplianceMentions` opens and closes with a movement, as that of an `ApplianceSelect` does. It was
  there and gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `ApplianceRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The words of an action in an `ApplianceSwipeActions` stay whole while the row slides away. They were broken letter by letter,
  and with large text also in an open row.
- The README's table names only components the package has. It also listed a floating action button.
- With `dialogFrom: null`, a drag beside a sheet of `showApplianceSheet` or `showApplianceActionSheet` in a wide window
  doesn't move the sheet any more. It needs ui_core 3.26.0.
- The light of the keyboard focus goes with a key that goes down: the one under it gives way to the one inside it. For a moment an orange
  spot stood in the middle of the key. A text key and a key of an `ApplianceMenuBar` that come up again keep their small lamp, too. Light
  showed through them for a moment.

## 5.12.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of an `ApplianceCombobox` and of an `ApplianceTagInput` opens and closes with a movement, as that of an
  `ApplianceSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times. The plus and the minus of
  `ApplianceStepper` go on while the key is held.

## 5.11.0

### Added

- A finger or a mouse can push the knob of an `ApplianceSwitch` to the other side. Letting go past the middle turns it,
  and so does a quick push. A tap turns it as before.
- `ApplianceSpringValue` has `follows`, for something under a finger: it is at its value at once.
- `ApplianceListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Appliance in other words and keep all others in the user's language. Extend
  `ApplianceLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same
  with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Appliance are now in the 30 languages of ui_core, such as "Total", "Password" and "Select row". Some of
  them were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you
  give yourself still come first. It needs ui_core 3.24.0.
- Escape in an `ApplianceSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `ApplianceSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that
  starts with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag an `ApplianceSlider` or `ApplianceRangeSlider` puts it back where the drag began. It needs
  ui_core 3.24.0.
- Tab reaches an `ApplianceNavigationBar`, an `ApplianceNavigationRail` and an `ApplianceSideNavigation` once, at the
  selected destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with
  their position, as in an `ApplianceScaffold`. It needs ui_core 3.24.0.

### Fixed

- The first digit in an `ApplianceDateTimePicker` starts where the text of an `ApplianceTextField` does, 12 px from
  the edge. It was 4 px further in.
- The options in the lists of `ApplianceSelect`, `ApplianceCombobox` and `ApplianceTagInput` start where the text in the
  field does. They were 4 px further in.
- In a select, letters typed quickly spell the start of an option.
- In an `ApplianceToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab
  goes on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. The fifth slice of a pie had the colour of the first. One that is like another is darker or lighter now, also
  when there are more than the theme has colours. It needs ui_core 3.24.0.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- An `ApplianceTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the
  mouse is on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core
  3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether an `ApplianceMenu` or an `AppliancePopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- In a browser the first menu and the first sheet open without a pause. They look the same.

## 5.10.0

### Added

- `RawStatGroup`: put it round `ApplianceStat`s that are beside each other, and their numbers have the same size.
- The skill `appliance-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCorner`, `RawCorners`, `RawHct`, `RawOtpController`,
  `RawPopoverSide`, `RawSheetEdge`, `RawToastController` and `RawWidgetsLocalizations` now, so you don't have to import
  ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- In a browser, pages scroll more smoothly on a phone, also with a perforated background
  (`ApplianceTextureKind.perforated`), and the first visit to an app has shorter pauses. This doesn't change how your
  app looks.

### Fixed

- The steps of an `ApplianceBreadcrumb` have even spaces between them now, also beside a short one and before the last.
  The arrows are vertically centred on the text; they were 1 px too high.
- The lists of an `ApplianceCombobox` and an `ApplianceTagInput` look and work like the list of an `ApplianceSelect`:
  rows as high, the lamp as bright, and the selected row not held down as the list opens.
- With a mouse an `ApplianceTagInput` and an `ApplianceDateTimePicker` are 40 high, as an `ApplianceTextField` is. They
  were 44.
- An `ApplianceIconButton` or an `ApplianceButton` in an `ApplianceTextField` filled the field from edge to edge, with a
  larger space after it. Now it has 4 px above, below and after it.
- The space after the button that clears an `ApplianceSearchField`, or that shows the text of an
  `AppliancePasswordField`, is 10 px on a touch screen and 6 with a mouse now, the same as above it. It was 18 and 12.
- An `IntrinsicHeight` round a row of `ApplianceStat`s with a `history` threw an error. Now it makes them equally high.
- An `AppliancePaletteSwatch` shows a palette's second colour as the plastic, as the theme of
  `ApplianceThemeData.fromPalette` has it. It showed the last one, which is another in a palette of three or four
  colours. A palette of one colour is shown on Appliance's own plastic.

## 5.9.2

### Fixed

- A command under the pointer in a menu and in a command palette, and the one a palette opens on, has a quiet fill. The
  lamp and the lit legend are the keys' alone: before, the palette's first command looked chosen.
- A corner scale's `fullMaxRadius` is the most a round end reaches, in an `ApplianceChip` and in every part a style gives
  the full step. It did nothing in Appliance. Lamps, knobs, a radio key and a person's picture stay round.
- In a theme squarer than Appliance's own, an `ApplianceBadge`, a link's light, a table's row, a date's figures and an
  `ApplianceSkeleton` are square too. They kept corners of 4 and 5.
- The lamp of a latching `ApplianceIconButton` whose style names its `corners` keeps clear of them. It stood where the
  theme's corner would have left room.
- A part whose style has a `shape` has it at its edge, too: the groove and the recess round a square key are square,
  those round a cut key are cut, and the place that opens for a drawer in an `ApplianceBoard` has the drawer's shape.
  Round a square key they had round corners.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- What stands at the end of an `ApplianceTextField` with several lines, a send button say, keeps to the last line. It stayed at
  the top while the field grew.
- The list of an `ApplianceCombobox` and an `ApplianceTagInput` stands 6 clear of its field, over it too, as an
  `ApplianceSelect`'s. It touched the field.
- The month keys of an `ApplianceCalendar` and the up and down keys of a time have the shape and the colours that
  `ApplianceThemeData.iconButtonStyle` gives. Beside round icon buttons they stayed square.
- The rows of an `ApplianceCommandPalette` draw a command's `leading` and its `labelWidget`. They were left out.

## 5.9.1

### Fixed

- An entry is drawn as given in an `ApplianceMenu`, an `ApplianceContextMenu` and an `ApplianceMenuBar`: its `leading`
  stands before its words, and its `labelWidget` in place of its label. Both were left out.
- The words of a menu start at one edge as soon as one of its entries has an icon: `ApplianceMenu`,
  `ApplianceContextMenu` and `ApplianceMenuBar`. Those without one started further out.
- The `leading` and the `labelWidget` of a `RawSplitAction` are drawn in the menu of an `ApplianceSplitButton`. They
  were left out.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for as long as it
  otherwise moves, 340 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- The shade right under each raised key is less work for Flutter's renderer. It was so slightly blurred that the
  renderer took the long way for it, anew for every frame. A page of tasks scrolls at 118 frames a second on a Pixel 10,
  and it looks the same.

## 5.9.0

### Added

- A skill for coding agents, `appliance-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Appliance, and a checklist. `dart run skills@ get --skill appliance-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showApplianceSheet`, `showApplianceBottomSheet`, `showApplianceActionSheet` and `ApplianceSheetPage` sets the
  width; null keeps them at the foot of every window.

### Fixed

- `package:appliance_ui/appliance_ui.dart` exports ui_core's `RawCarouselController`, `RawDensity`, `RawFormField`,
  `RawGlyph`, `RawGlyphs`, `RawInputDecorator`, `RawMotion`, `RawNamedPalette`, `RawTapTargetScope`, `RawTapTargets`,
  `RawTextField`, `RawTimeOfDay` and `RawTypeface`, which the README and the docs tell a page to use. It had to import
  ui_core for them.
- What the image viewer says of a picture stands in a display of its own, as its place in the row does. Zoomed in, the
  words lay on the picture and could not be read.
- An iPhone's Reduce Motion reaches the page change, the progress bar and ring, the skeleton and the change of theme. They
  moved on; only Android's setting and the web's reached them.

## 5.8.0

### Added

- `namedRanges` on `ApplianceCalendar` and `ApplianceDateRangePicker`: ranges to choose by their names, "Last 7 days"
  or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `ApplianceChip.focusNode`.
- `AppliancePopover.alignEnd`: a popover whose key stands at the end of a page ends where the key does. It ran on past the
  page's edge.

### Fixed

- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `ApplianceTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `ApplianceTagInput` shows its whole hint. It was cut after a few letters.
- The words of `ApplianceSlideToConfirm` and `ApplianceHoldToConfirm` stand exactly where a button's do. They were a
  fraction of a pixel off.
- A `ApplianceTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone,
  at once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- On the web without WebAssembly fields, displays and other wells cost no more than a plain box while something on the page
  moves. The browser drew the shade at their edge on the processor for every frame.
- A toast's action has the size of its words. It stood in small capitals.
- The words in a select and in a date key begin where a text field's do. In a form they stood 4 px further in.
- A plain `Text` you give a part (a list tile's title or subtitle, a button's label) keeps its own `maxLines`,
  `overflow`, `softWrap` and `textAlign`. They were left out, so a line meant to be one ran on.
- `ApplianceBoard`: a column's name and count stand over the start and the end of its cards' words. They stood a few
  pixels to the side.
- `ApplianceBoard`: the grip at a card's foot is a quiet groove in the card's own material, dark only under a pointer or
  while the card is held. In light mode the empty place of a carried card is a shallow well in the board's material. Both
  were nearly black.

## 5.7.0

### Added

- `ApplianceSlideToConfirm` and `ApplianceHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may
  take its time and may fail: the part shows both.
- `ApplianceMentions` round a text field: people after @, commands after /, each one piece of the text.
- `ApplianceThumbnail` and `showApplianceImageViewer`: a picture opens out of its small one. Page to the next, zoom in,
  or pull it away to close it.
- `ApplianceBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `ApplianceThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `ApplianceTextField` and `ApplianceTextFormField`: how the text could go on, quieter than what is
  typed.
- `ApplianceDataTable.detailBuilder`: rows that open to show more under them.
- `ApplianceMeter.parts`: a meter of several parts, each in an ink or a pattern of its own, picked by a pointer, a tap
  or the arrow keys.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `AppliancePageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as
  in a preview. It asked the device alone.
- A `showApplianceActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen,
  with Cancel out of reach.

## 5.6.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `ApplianceSwap` (a word or an icon
  changes where it stands), `ApplianceAnimatedRows` (rows come, go and move over), `ApplianceCounter` (a number moves to
  its new value digit by digit), `ApplianceArrivingText` (text that arrives in pieces, without moving what is already
  there), `ApplianceFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `ApplianceWorkMark` (waiting, working, needs you, paused, done, failed), `ApplianceCodeBlock` (lines with numbers,
  additions, removals and copying) and `ApplianceSoundBars` (a recording drawn as bars, to move through or as it is
  made). Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's
  language and a slot in the theme.
- `ApplianceTimelineEntry.mark` puts a mark of your own, such as an `ApplianceWorkMark`, on the line.
  `ApplianceHoverCard.controller` opens the card from a press as well, where there is no pointer.
- The package includes Overpass Mono, a fixed-width typeface, for `ApplianceCodeBlock`. On the web, Flutter has none of
  its own. Your app's own still wins, in the theme or on the block.

### Fixed

- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- The count at the end of an `ApplianceAvatarGroup` reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.5.2

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Appliance: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`,
  a part's `textStyle` or a part's theme. They were looked for in `appliance_ui` and drawn in another font.
- What stands on a key, a panel or a row keeps its state as it springs back from a press. It began again, more than
  once: a field on a pressed panel lost its text and its focus.
- `ApplianceSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It drew nothing.
- `ApplianceDivider` and `ApplianceProgressBar` show in a `Column` that lines its children up at the start. They drew
  nothing. In a `Row`, which gives it no width, the bar is 160 wide.
- Keyboard focus shows at a glance on the main button in light mode: the lamp under it shines in its own deep colour.
  Its pale light was lost on the light housing. A checked box and a chosen chip hold more light too.

## 5.5.1

### Fixed

- `showApplianceCommandPalette` opens in the theme round the button that opens it. It took the app's, so a page or a part
  under an `ApplianceTheme` of its own opened a palette in another one.

## 5.5.0

### Added

- `ApplianceMeter.direction`: with `Axis.horizontal` the label and the figure stand beside the window, not centred under
  it. Use it for a meter in a form's column, where centred words float in the middle.

### Fixed

- `ApplianceAvatarGroup` keeps every face's initials whole. The faces overlap by 30%, as before, but less where the next
  one would cover a face's initials.
- At large text sizes an `ApplianceAvatarGroup` grows with its faces instead of clipping them.
- A screen reader hears `ApplianceInputGroup`'s name before the words of its add-ons. A labelled group read its unit
  first ("h, Budget").
- `ApplianceTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`),
  not the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none.
  Asks for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.4.0

- `AppliancePageDots`: each page's lamp stands in a ring printed round it, in the panel's print. An unlit lens is dark,
  near the dark lid's own colour (1.5:1), and the ring keeps every page in sight at 3:1 or more in either mode; it
  follows the lamp's form.
- `ApplianceSegment.badge`: a short figure (an `ApplianceBadge`) beside a segment's or tab's words, measured with them
  for the positions' width. A tab's count stands beside its name rather than over the selector's corner.
- A disabled key's legend takes the disabled print (`textDisabled`). It was halfway to the live print and read as
  enabled beside a live key; the key itself stays level and matte.
- `ApplianceDropZone` shows the upload glyph beside its lamp when it is given no `icon`, as its documentation says it
  holds a glyph; the lamp alone read as a stray dot.
- `ApplianceDateField`: a day in a form's well, sunk as a text field's, the medium date in it and the calendar glyph at
  its end; a press opens the month on a plate (a sheet on a phone), as `ApplianceDatePicker`'s key does. Among text
  fields it stands as one of them.
- `ApplianceTimePicker`: Tab passes a figure's up and down keys. The figures take the arrows and say what the keys do,
  so the keys are the pointer's, as a screen reader already found them; Tab stopped on each of them, where a screen
  reader heard nothing.

## 5.3.0

- A part reads its host: `ApplianceGroundScope.maybeOf(context)` gives what it stands on (a panel, a card or a lid is
  `ApplianceGround.panel`, a sunken surface `ApplianceGround.well`), null on the housing, and `ApplianceNest.maybeOf`
  the group a row, a menu row or a toolbar key stands in, with its outer corners. `ApplianceNest` and `ApplianceNested`
  are on the main library. An app's own host wraps its content in an `ApplianceGroundScope` (and its rows in an
  `ApplianceNest`), and the parts inside are moulded from it as from the look's own.
- Being moulded from the host (a key in a recess on a panel, with no shade of its own; a fill in a group concentric with
  the group's corners) is a choice, `ApplianceMerge`: `separate` stands a part as on the housing. Choose it with `merge`
  on `ApplianceSurface` and `AnimatedApplianceSurface`, with an `ApplianceMergeScope` over a subtree or one part, or by
  kind in `ApplianceThemeData.merges` (`ApplianceMerges`: `ApplianceSurface` for every key on a panel,
  `ApplianceButton`, `ApplianceIconButton`, `ApplianceMenuRow`, `ApplianceListTile`). The nearest choice wins. In the
  parts library, `applianceNestedDecoration` takes the part's `kind`, so an app's own part built on it follows the same
  choice. Every default is as in 5.2.1, and nothing draws differently.

## 5.2.1

- Legends and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and
  Greek capitals drop their accents. A screen reader hears the words as written. Asks for ui_core ^3.7.0.
- A step progress, page dots and a timeline take their words from `ApplianceLocalizations` (`stepOf`, `pageOf`,
  `doneLabel`, `underWayLabel`, `toComeLabel`), so an app words them in its language. With no words of the app's, a step's
  and a page's place are ui_core's in another language (Schritt 2 von 4).
- With no Appliance words of the app's, a data table's select-all box says ui_core's word for it in another language.
- `applianceLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- Focus draws no line round a part. A key's lamp light leaks softly from under it onto the housing, deepest along its
  foot, in the lamp's own light by day and by night; a window (a field, a display, a well, a scroll area) lights its
  backlight along its foot; a printed part (a text key, a link, a crumb, a list row, a table cell, a rating) lights a
  pilot lamp beside it in the lamp colour; a page dot's light blooms round it. `ApplianceMoulding.focusWidth` and
  `ApplianceSurfaceDecoration.focusReach` are deprecated: they have no effect.
- Error no longer edges a control in red: the message says it beside the red lamp, and the field keeps its moulded
  edge.
- New `ApplianceGround` and `ApplianceGroundScope`: what a part stands on. `AppliancePanel` and the lids of dialogs
  and sheets set `ApplianceGround.panel`, so a key on them sits in a recess moulded into the panel instead of casting
  its own shade; a sunken part sets `ApplianceGround.well` for what it holds. With no scope a part stands on the
  housing, as before.
- A pointer passing over a part lights nothing: no hover glow on keys, fields or caps.
- New `ApplianceAccordion<T>`: disclosures as the rows of one faceplate split by hairline seams, one or several open
  (`multiple`, `collapsible`), held by the caller (`expanded`, `onExpansionChanged`) or by itself
  (`initiallyExpanded`). Down and Up move between the rows, round the ends, Home and End to the first and the last;
  each row is a heading to a screen reader.
- New `ApplianceTour` and `ApplianceTourStep` on ui_core's `RawTour`: a step at a time, each part lifted out of the
  housing's dim in a spotlight with a trough's corners and the popover's raised plate beside it (flipping when its
  side lacks room, mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next or
  Done as a text key, a key and the signal key. Next takes the first focus, Tab stays in the plate, Escape skips and
  the focus returns; each step is announced with its place.
- New `ApplianceRulerPicker`, `ApplianceDialPicker` and `ApplianceDateTimePicker` on ui_core 3.5.0's
  `RawRulerPicker`, `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`. The ruler is a radio's tuning scale:
  ticks sliding in a moulded well under a signal-coloured needle, the value in the title's figures over it; a fling
  settles on a step. The dial is a thermostat's: the slider's slot bent round, lit to a round moulded cap whose index
  line points at the middle and lights under the keyboard's focus. Both are sliders to a screen reader and step with
  the arrows, Page Up and Page Down, Home and End; inside a field in error they take the danger colour. The date-time
  picker types a day and a time in the text field's well (the time moves under the day where both do not fit); its key
  opens the month, an Enter time well, Cancel and OK on a plate, or a sheet on a phone as the date picker's does: OK,
  or Enter in the time, commits both at once; Escape drops them.
- New `ApplianceCheckboxGroup<T>`: a check per option under one label, each row a latching key beside its words, the
  help or the error beside the fault lamp. `selectAllLabel` adds a key over the options, a dash while only some are
  down. In error each key's rim turns the danger red and says it is invalid.
- New `value` and `headingLevel` on `ApplianceDisclosure`: its name in an accordion's open set, and its heading level
  to a screen reader. The lid still opens on the lid spring.
- `ApplianceToolbar` is one Tab stop: Tab enters on the control last used, the arrows move within (mirrored right to
  left), Home and End go to the ends. A screen reader hears a toolbar. A full row still runs on to a second row in its
  strip.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `ApplianceStat`: one figure on a faceplate, its name printed over it as a caps legend, the figure in the
  panel's readout window (units smaller and fainter on its baseline: `valueParts`), the change on a printed tag with
  its arrow, sign and a lamp (the ready lamp when good, the danger lamp when bad, whichever way a rise counts:
  `increaseIsPositive`), the comparison beside it and the history traced on the plate. One sentence to a screen
  reader; `onPressed` makes the plate press like `AppliancePanel`'s. On ui_core 3.5.0's `RawStat`.
- New `ApplianceMessageBubble`: a message on a small faceplate, theirs in the surface's plastic at the start, yours
  in the signal's at the end, close together within a run, the sender's legend over a run and its time under it with
  the status in words and a lamp (lit once read); a message that failed is edged in danger, says so and offers Try
  again. One sentence to a screen reader. On ui_core's `RawChatMessage`.
- New `ApplianceGauge`: a reading on an arc behind a display window's glass (a pale LCD by day, smoked glass at
  night), the arc a recessed slot lit to the reading in the display's figure colour; with an HTML meter's
  `low`/`high`/`optimum` the lit part takes the display's signal a step from the good zone and the danger red two
  steps from it. One node to a screen reader. On ui_core's `RawGauge`.
- New `ApplianceHeatmap`: a recessed slot to each cell behind the glass, lit at one of five strengths (the ready
  lamp's green under zero), a missing value unlit; the picked cell lights in the display's signal and a pane of the
  glass reads it. One tab stop, the arrows between cells, the window's focus backlight while the keys are on it. On
  ui_core's `RawHeatmap`.
- New `ApplianceScatter`: points lit behind the glass (the figure colour, the ready lamp's green, then rings), the scale
  printed faint with a solid baseline; the picked point ringed in the display's signal on its cursor rule. Nearest-point
  picking, Up and Down between series. On ui_core's `RawChart`.
- Charts read in the display's ink: the series in the ink and the ready lamp (a softer step of each after them, still
  3:1 on the glass), each bar in a slot the plot's height and a 2 stub for nought; the signal colour marks only the
  picked bar, the cursor and the picked point.
- Focus is on the mark, as a lamp: the keyboard backlights the slot, lights the point's lamp or glows behind the slice
  the keys are on (the first before an arrow) in the focus colour, with no line round it and none round the window.
- New `showTableToggle` and `labelHeader` on `ApplianceLineChart`, `ApplianceAreaChart`, `ApplianceBarChart` and
  `ApplianceDonutChart`: a "Show data table" disclosure under the chart opens its values as a table drawn in the
  look's table style, with `labelHeader` over the first column. A screen reader's "Show data table" action opens the
  same table whether or not the toggle is on.
- The names along a line, area or bar chart's foot thin out evenly where large text leaves no room for them all, never
  one over the next; `ApplianceHeatmap`'s row names do the same. A long series or slice name takes a second line in
  the key; it ran past the card.
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `ApplianceRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no
  two numbers meet, and draws each one whole.
- The label in an `ApplianceGauge` and an `ApplianceDialPicker` keeps its own size however long it is: it wraps onto a
  second line or ends in an ellipsis.
- An `ApplianceChip` label wider than its line ends in an ellipsis; it ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- An `ApplianceAvatar` as an `ApplianceListTile`'s `leading` stands at its own size, up to 40; it was squeezed into the
  24 px slot of a glyph and its initials ran past the disc. A glyph keeps its slot. An avatar given a smaller place
  draws its initials smaller with it.
- Buttons, split buttons, toggles, segmented controls, steppers, text and number fields, input groups, selects,
  comboboxes, tag inputs and the date and time fields grow with the reader's text. They kept close to their own height
  while the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it
  from another. Each takes the room its line gains, so the controls of a row stay one height, and at the normal text
  size each is as tall as it was.
- An `ApplianceTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and
  Next always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top
  of its words.
- The mark of an `ApplianceRulerPicker` ends above its numbers; it ran into the number it picked.
- Where the labels along the foot of an `ApplianceScatter` don't all fit, every second or every third stands, one step
  all along; they were left out unevenly.

## 5.1.0

- Every part that takes input shows an error: a part in a field in error draws the red rim its text field takes
  (text, password, search and group wells, the select, date, date-range, combobox and tag keys, the stepper's and time
  picker's windows, the checkbox, each radio and the drop zone), and its control says it is invalid to a screen reader.
  New, all optional: `ApplianceCheckbox.isError`, and `errorText` on `ApplianceStepper`, `ApplianceTimePicker`,
  `ApplianceRadioGroup` and `ApplianceDropZone`, shown under the part beside the red lamp. `applianceFieldFrame`
  takes `stretch: false` for a control of its own size.
- Focused in error, a field keeps its red rim and catches the warm focus light just outside it, as wide as a plain
  field's; before, the light turned red and the focus was hard to find.
- An error message reads at 4.5:1 or better: it takes the danger hue at the signal text's tone (5:1 on the housing by
  day, lighter by night). The lamp keeps the danger red.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- A tab or a segment the keyboard's focus is on lights its bezel whether it is the chosen one or not, and a fader's
  cap (a slider's, each of a range's) lights its rim. Only the tab's lamp or the cap's index line took the focus
  colour before, too small a light to find.
- A menu's command is lit under the pointer as it is under the arrow keys, its legend underlined and its row backlit.
  Under the pointer its line barely showed.
- A page lamp held down sinks its seat and warms (`AppliancePageDots` with `onChanged`, a carousel's lamps), and a
  knob's legend held down prints as the chosen one does. Neither answered a press.
- The README says plainly that Appliance's keys have no hover: the hand cursor is the pointer's feedback.
- The grip of a reorderable list's row lights its ridges in the signal colour while the keyboard holds it. The row's Tab
  stop showed nothing.
- A rating or a chart the keyboard reaches first lights its focus, whatever came before. After a pointer's press on a
  page with no other control, it missed the key that brought the focus and showed nothing.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Appliance on ui_core alone, without Material: appliance_ui no longer depends on material_ui or cupertino_ui,
`ApplianceApp` and `ApplianceTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated
are gone. Nothing Appliance draws changes. Appliance joins the family's 5.0, its one planned major: every breaking
change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `ApplianceApp` and `ApplianceTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `ApplianceApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const ApplianceApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: LarderPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** appliance_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through appliance_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `ApplianceFace` is
  `ApplianceSurfaceDecoration` (a class now, no longer a typedef); `ApplianceSurfaceDecoration.rimWidth` and `rimWidth:`
  are `borderWidth`; `ApplianceColors.face`, `print`, `printMuted`, `printDisabled`, `printQuiet` and `signalInk`, and
  their parameters, are `surface`, `text`, `textMuted`, `textDisabled`, `textQuiet` and `signalText`;
  `ApplianceSurface.face` and `AnimatedApplianceSurface.face`, and `face:`, are `decoration`; `ApplianceStyleFace.rimOn`
  is `borderOn`; `applianceFocusLight(ink:)` is `color:`; `applianceKeyFace`, `paintApplianceFace`,
  `applianceNestedFace`, `applianceWindowFace`, `applianceWordsOf`, `applianceFieldWords` and `applianceWidgetsWords`
  are `applianceKeyDecoration`, `paintApplianceSurface`, `applianceNestedDecoration`, `applianceWindowDecoration`,
  `applianceTextOf`, `applianceFieldText` and ui_core's `RawWidgetsLocalizations.widgetsDelegate` (below).
- **`applianceMaterialWords` and `applianceCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the
  delegates above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew and Urdu; a reorderable list's actions, say, are now read in the reader's language.
  `applianceWidgetsLocalizationsDelegate` is now ui_core's `RawWidgetsLocalizations.widgetsDelegate` and is deprecated
  for it (`dart fix --apply` moves it); it goes in 6.0.
- **Required again.** `ApplianceColors(surface:, text:, textMuted:, textDisabled:, signalText:)`,
  `ApplianceSurface(decoration:)` and `AnimatedApplianceSurface(decoration:)` are required, as their old names were in
  4.0.

### Also

- The example's larder runs on `ApplianceApp`, with its own words and `AppliancePageRoute`; it was a `MaterialApp`.
- A page an `AppliancePageRoute` raises is a route scope for screen readers, as a `MaterialPageRoute`'s is; in 4.x it
  was not.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `ApplianceFace.rimWidth` is `borderWidth`, `ApplianceColors.face` is
  `surface`, `ApplianceColors.print` is `text`, `ApplianceColors.printMuted` is `textMuted`,
  `ApplianceColors.printDisabled` is `textDisabled`, `ApplianceColors.printQuiet` is `textQuiet`,
  `ApplianceColors.signalInk` is `signalText`, `ApplianceSurface.face` is `decoration`,
  `AnimatedApplianceSurface.face` is `decoration`, `ApplianceStyleFace.rimOn` is `borderOn`, `applianceKeyFace` is
  `applianceKeyDecoration`, `paintApplianceFace` is `paintApplianceSurface`, `applianceNestedFace` is
  `applianceNestedDecoration`, `applianceWindowFace` is `applianceWindowDecoration`, `applianceWordsOf` is
  `applianceTextOf`, `applianceFieldWords` is `applianceFieldText`, `applianceWidgetsWords` is
  `applianceWidgetsLocalizationsDelegate`, `applianceFocusLight(ink:)` is `color:` and `ApplianceFace` is
  `ApplianceSurfaceDecoration`.
- **Text fields on ui_core's `RawTextField`**, with Appliance's own selection menu (`ApplianceTextSelectionMenu`),
  handles (`ApplianceTextSelectionControls`) and lens (`ApplianceTextMagnifier`), where 4.0.0 showed Material's and
  Cupertino's. The menu's words are ui_core's, in the app's language.
- **`ApplianceTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Appliance's colours
  and a `PageTransitionsTheme(builders: appliancePageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `applianceMaterialWords` and `applianceCupertinoWords`. `ApplianceApp` and
  `ApplianceTheme` still install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino
  widgets adds flutter_localizations' delegates itself.
- The 0.3.0 `ApplianceTime(…).copyWith` fix completes again: `dart fix` now moves it to `RawTimeOfDay(…).replacing`.
- The API docs use plain Flutter words: surface, decoration, text colour, border, highlighted.

## 4.0.0

Appliance on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await applianceLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** appliance_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing appliance_ui draws or does changes. Take `appliance_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no appliance_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **A typeface without its `capHeight` centres on Barlow's capitals.** ui_core 3.1 retires its table of known faces, so the theme no longer reads it: give the face's `capHeight` (`RawTypeface(family: 'Inter', capHeight: 0.727)`), or load it with `RawTypeface.fromAsset`, which reads it from the font file.
- **`appliance_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:appliance_ui/appliance_parts.dart`. Nothing else it carried has a replacement. `appliance_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`AppliancePresentation`, `AppliancePreview` and `ApplianceTab` are gone.** An app's navigation is `ApplianceScaffold`'s `destinations`; the preview has no replacement.

- **`AnimatedApplianceSurface(control:)` is gone.** It marked a face for layout checks the package no longer has, and
  changed nothing an app sees; `dart fix --apply` removes it.

## 2.1.1

- The current page is a key, not a key turned off.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.3

- A slider's cursor follows its state; a knob grabs while it turns; drags hold their cursor (ui_core 2.0.3).

## 2.0.2

- **Choices a screen reader hears.** The time picker's AM and PM keys read as one choice of two, each a radio of
  the pair checked when chosen, as a toggle group's one choice reads; a pagination's current page and page dots'
  shown page read selected, as a navigation key's destination does. Nothing draws differently.

## 2.0.1

- A plain app side draws the danger colour on invalid fields and the native moulded rim or seam on disabled controls, at the app’s width. A side or edge that supplies a colour for that state takes precedence.

## 2.0.0

- 2.0: make Appliance yours; every part honours its style, as Material's do; the look's signature, as options on the
  theme; every lamp form keeps clear of what it marks; words as widgets; field words as widgets; cells, items and
  leading glyphs as widgets; nothing is held to a band; colours as given; any outline, any edge, any depth.

## 1.0.0

- `ApplianceApp`: Appliance's own app widget; one palette and your own; a green or red brand never reads as a
  status; destinations take widgets for their icons; a typeface's cap height; keys settle faster; a tree's rows stand
  alike at every depth; a time picker follows the reader's clock; `AppliancePagination.onChanged` is optional.

## 0.8.0

- Requires ui_core 0.9.0; a select or a date picker in a labelled `ApplianceField` is heard once; one import draws
  an app; `appliance_parts.dart` and `appliance_host.dart` follow semantic versioning.

## 0.7.1

- Requires ui_core 0.8.7; glyphs on the first frame; the host.

## 0.7.0

- Requires ui_core 0.8.5; corners on the theme; a part's own corners; deprecated `ApplianceMetrics.panelRadius`,
  `.keyRadius`, `.wellRadius`, `.smallKeyRadius`, `.troughRadius` and `.lidRadius`, and `ApplianceMenuPlate.radius`
  and `.rowRadius`.

## 0.6.0

- Requires ui_core 0.8.3; the frame; list rows; the page's measure; text size; the example; the README; messages
  under fields; selects in a form; switches' marks; the top bar's keys; the side panel's brand.

## 0.5.0

- Six finishes, each by day and by night; requires ui_core 0.7.2; `ApplianceTagInput`'s tags and
  `ApplianceBreadcrumb`'s places lay out in `RawChipGroup`; `ApplianceThemeData.from` and `ApplianceColors.from` work
  out their colours with ui_core's `RawPalette` (`RawAccentRule.named`); warm reads better.

## 0.4.0

- Requires ui_core 0.6.0; `ApplianceDatePicker` and `ApplianceDateRangePicker` open their plate from the label and
  the key together; at large text a key grows with its words, as Material's buttons do.

## 0.3.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `ApplianceListTile`, `ApplianceMenuRow` and
  `ApplianceSheetAction`; `ApplianceTime` goes.

## 0.2.1

- Stands on ui_core 0.4.1; `ApplianceErrorState` stands on the faceplate of `ApplianceEmptyState`;
  `ApplianceThemeData.copyWith(colors:)` recolours the text theme and keeps its family, package and sizes;
  `ApplianceChevronPainter` has a const constructor; the example app resolves from pub.dev alone.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47; `ApplianceRadioGroup` and `ApplianceSegmentedButton` are Flutter's
  `RadioGroup`, each radio a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside; `ApplianceTooltip` is
  Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.1.5

- Hover and keyboard focus brighten the fitted pilot lamps, legends and bezels; stands on ui_core 0.3.4 and uses
  ui_core_test 0.1.4 for qualification; `ApplianceSegmentedButton` reads as a group of radios, the chosen position
  checked; the component inventory's radio group specimen is an `ApplianceRadioGroup`, read as two radios.

## 0.1.4

- Date pickers show the month, digits and date order from the reader’s ui_core localization. For example, 20 November 2026 reads «٢٠ نوفمبر ٢٠٢٦» in Arabic. Date ranges use the same words and show both years when they cross New Year.
- Requires ui_core 0.3.3 and uses ui_core_test 0.1.3 for qualification.

## 0.1.3

- A time picker speaks the reader's language, from ui_core's words; `ApplianceTimePicker.semanticLabel` is a
  `String?`, null by default; a radio and a checkbox read as Flutter's do.

## 0.1.2

- `ApplianceStepper` takes a `step` (one by default); large text, as Material copes with it.

## 0.1.1

- A selected radio keeps its lamp centred; the toast glass follows its bezel; confirmation buttons, navigation keys,
  delivery stages and timeline timestamps make room for larger text; chart axes follow the system text size;
  empty-state messages are shown on a smooth panel, and their number display grows with the text.

## 0.1.0

- Initial release with light and dark themes, form controls, responsive navigation, dialogs, sheets and interactive charts.
- Includes the Larder example app.
