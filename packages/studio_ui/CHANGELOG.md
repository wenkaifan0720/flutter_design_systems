## 5.15.0

### Added

- **`StudioDataGrid`**: a table of thousands of rows whose cells people select, copy and change as in a spreadsheet, with sorting, groups and totals,
  rows that hold others, and rows from a server. `StudioDataTable` stays for some dozens of rows.

## 5.14.0

### Added

- `StudioDevice` says which device the components are made for. With `desktop` controls and rows are 36 high. With
  `mobile`, for a phone and a tablet, they are 44 high. Set `device` on `StudioApp`, on a `StudioHost` or in
  `StudioThemeData`. Without it the device decides, as before. With `mobile` a mouse gets the room of a finger too,
  for a till or a screen on a wall. A `density` still sets the sizes whatever the device is.
- `StudioContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `StudioDatePicker`, `StudioDateRangePicker` and `StudioCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `StudioTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `StudioMeter`, `StudioStepper` and `StudioPagination` after the name, such as "Storage,
  70%". It read the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.13.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A `StudioTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A screen reader hears the error of a radio group, a `StudioStepper` and a `StudioTimePicker` once as it comes, and
  stays in the field meanwhile. It needs ui_core 3.28.0.
- A screen reader hears the name of a `StudioDialog` and of a `StudioSheet` as it opens, and on a computer the keyboard
  focus goes into it. It needs ui_core 3.28.0.
- **A `StudioNavigationRail` and a `StudioSideNavigation` scroll in a low window, such as that of a phone held
  sideways.** The last destinations ran out of it, where nobody could reach them.
- On a phone held sideways they keep clear of the notch. It lay over the icons.
- A screen reader finds the words of an `error` widget once, with its field. It read them a second time under it.

## 5.12.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `studio-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `StudioMentions` opens and closes with a movement, as that of a `StudioSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `StudioPullToRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- Where the labels of a `StudioSegmentedButton` need two lines, as with large text on a phone, the buttons fill each of
  them. Beside them stood an empty piece of the channel.
- Page Up and Page Down move a `StudioFader` by a tenth of its range. They moved it by half of it, or by ten steps where
  it has `divisions`, so one press took a volume of 50 % to 100 %.
- A focused part whose surface comes or goes, such as a row of a `StudioTree` that Enter or an arrow key opens,
  keeps its light round it or behind its words. For a moment it was orange all over.
- With `dialogFrom: null`, a drag beside a sheet of `showStudioBottomSheet` or `showStudioActionSheet` in a wide window
  doesn't move the sheet any more. It needs ui_core 3.26.0.

## 5.11.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `StudioCombobox` and of a `StudioTagInput` opens and closes with a movement, as that of a `StudioSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.10.0

### Added

- A finger or a mouse can push the switch in a `StudioListTile.toggle`.
- `StudioListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Studio in other words and keep all others in the user's language. Extend
  `DefaultStudioLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the
  same with `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs
  ui_core 3.24.0.

### Changed

- All texts of Studio are now in the 30 languages of ui_core, such as "3 rows", "Nothing to show" and "Type a command or
  search". Some of them were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`,
  and texts you give yourself still come first. It needs ui_core 3.24.0.
- Escape in a `StudioSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `StudioSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `StudioFader` or `StudioRangeFader` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `StudioNavigationBar`, a `StudioNavigationRail` and a `StudioSideNavigation` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `StudioAppShell`. It needs ui_core 3.24.0.

### Fixed

- The text in an empty `StudioTagInput` and the first digit in a `StudioDateTimePicker` start 14 px from the edge,
  like the text in a `StudioTextField`. They were at 10 and 11.
- The options in the lists of `StudioSelect`, `StudioCombobox` and `StudioTagInput` start where the text in the field
  does. They were 2 px further in.
- In a menu and a select, letters typed quickly spell the start of an item.
- In a `StudioToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab goes
  on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A long label on a `StudioSwipeAction` is set smaller. Before, it ran over the edge of its key.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. The fifth slice of a pie had the colour of the first. One that is like another is darker or lighter now, also
  when there are more than the theme has colours. It needs ui_core 3.24.0.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `StudioTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `content`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `StudioMenu` or a `StudioPopover` is open, on the button that opens it.
- A screen reader says whether the calendar of a `StudioDateTimePicker` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- In a browser the first menu and the first sheet open without a pause. They look the same.

## 5.9.0

### Added

- `RawStatGroup`: put it round `StudioStat`s that are beside each other, and their numbers have the same size.
- The skill `studio-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawDataTableController`, `RawOtpController`, `RawTimeOfDay`,
  `RawToastController` and `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- Pages scroll more smoothly in a browser, and the first visit to an app has shorter pauses, also at the first change of
  page. This doesn't change how your app looks.

### Fixed

- The steps of a `StudioBreadcrumb` have even spaces between them now, also beside a short one, and the arrows are
  vertically centred on the text. They were 1 px too high.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- The lamp of the highlighted row in the lists of a `StudioCombobox` and a `StudioTagInput` was brighter than in that of
  a `StudioSelect`. Now both are the same.
- The arrow of a `StudioCombobox` is lit while its list is open, like that of a `StudioSelect`.
- A `StudioTagInput` is as high as a `StudioTextField`, with a tag as without one: 44 on a touch screen, 36 with a
  mouse. It was 8 px higher.
- Lit text can be read on every kind of display. In dark mode the text of a lit `StudioTag` on an LCD was green on pale
  green; now it is dark. In light mode lit text was hard to read on a fluorescent, an LED or an OLED display; now it has
  the display's own bright colour. Secondary text on an LCD is darker.
- A `StudioIconButton` or a `StudioButton` in a `StudioTextField` or a `StudioInputGroup` filled the field from edge to
  edge, with a larger space after it. Now it has 4 px above, below and after it.
- The third line of a chart was hard to see on some displays, such as an LCD. Now it can be seen on all of them.
- A `StudioPaletteSwatch` shows a palette's second colour as the metal. It showed the last one, which is another in a
  palette of three or four colours.

## 5.8.1

### Fixed

- A corner scale's `fullMaxRadius` is the most a round end reaches, in a `StudioFloatingKey` and in every part a style
  gives the full step. It did nothing in Studio. Lamps, knobs, a radio button and a person's picture stay round.
- A `StudioBadge` has the corners of a readout's window and a `StudioWorkMark` a key's, whatever the theme's scale. They
  kept Studio's own. So does the dish of a `StudioKeyForm.mechanical` key in a theme squarer than Studio's: it is square
  on a square key.
- The light of the focus and under a mouse has the corners of its part, also where a style gives it its own `shape`: it
  is square round a square key, and as far from a cut corner as from the sides. Round a square key it had round
  corners. A `StudioFloatingKey`'s shadow has its shape, too; it was a circle's.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- The `suffix` of a `StudioTextField` with several lines, a send button say, keeps to the last line. It stayed at
  the top while the field grew.
- An empty `StudioCheckbox` can be seen in dark mode wherever it stands: its cap is a step paler than a button's. On a
  sheet or a card it had the panel's own tone.

## 5.8.0

### Added

- `StudioMenuItem.checked`: an action that is a choice has a lamp at the end of its row, lit on the one in force, as in a
  select's list, in `StudioMenu`, `StudioMenuBar` and a `StudioSplitKey`'s menu. The rows' texts keep one edge, and a
  screen reader says which is chosen.

### Fixed

- In dark mode a page with a `StudioPieChart` scrolls at a phone's full rate: on a Pixel 10 at 120 frames a second where
  it was 45. The glow round each of its sixty lamps was blurred anew for every frame; now one is blurred, once, and kept
  with the chart. It looks the same.
- In a round theme the key of a `StudioCheckbox` keeps a square's corners, 5 at the most, as in Studio's own theme. It
  became a circle and read as a radio. Its own style still says otherwise.
- With less motion a page is there, and gone, within 100 ms, also a `StudioSheetPage` with `fullScreen`. With an
  iPhone's Reduce Motion it faded for as long as it otherwise moves, 300 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- A picture or rows flush in a `StudioPanel` or a `StudioDisplay`, with `padding: EdgeInsets.zero`, take its corners and
  leave its edge line clear. They covered both, and stood out past the corners.
- On a tablet a field in a `StudioScreen`'s footer, as one to write a comment in, is as wide as the page's column, and
  so is a row of keys that share it. They were 360 wide, at the end. On a desktop they are, as before.

## 5.7.0

### Added

- A skill for coding agents, `studio-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Studio, and a checklist. `dart run skills@ get --skill studio-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showStudioBottomSheet`, `showStudioActionSheet` and `StudioSheetPage` sets the width; null keeps them at the foot
  of every window.

### Fixed

- New `colors`, or a new `display`, in `StudioThemeData.copyWith` change the text's colours alone. The sizes and weights
  you had set in the `textTheme` went back to Studio's own.
- `package:studio_ui/studio_ui.dart` exports ui_core's `RawCarouselController`, `RawCorner`, `RawCorners`,
  `RawFormField`, `RawGlyph`, `RawGlyphs`, `RawMotion`, `RawNamedPalette`, `RawSpringMotion`, `RawTapTargetScope`,
  `RawTapTargets`, `RawTextField`, `RawThemeExtension`, `RawThemeExtensions` and `RawTypeface`, which the README and the
  docs tell a page to use. It had to import ui_core for them.
- An iPhone's Reduce Motion reaches the spinner, the skeleton, the progress bar, sheets, the tab bar, the knob and the
  change of theme. They moved on; only Android's setting and the web's reached them.
- With less motion a page fades in where it stands. It slid in from the side.

## 5.6.0

### Added

- `namedRanges` on `StudioCalendar.range` and `StudioDateRangePicker`: ranges to choose by their names, "Last 7 days"
  or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is
  marked. They stand beside the calendar, and on a phone in a row over it.
- `StudioChip.focusNode`.
- `StudioIconButton`, `StudioTransportKey` and a round `StudioFloatingKey` show their `tooltip` over the key while a
  mouse rests on it or the keyboard is on it. Until now only a screen reader heard it. A `StudioTooltip` you put round
  the key shows in its place.
- `StudioPopover.alignEnd`: a popover whose key stands at the end of a page ends where the key does. It ran on past the
  page's edge.

### Fixed

- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `StudioTooltip` says the same.
- A `StudioTooltip` in a toast no longer fails for want of an overlay: a screen reader hears its words.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `StudioTagInput` shows its whole hint. It was cut after a few letters.
- A `StudioTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- Under a mouse a tab of `StudioTabBar` shows its words brighter, without a line under them. A `StudioSegmentedButton`,
  a `StudioNavigationBar` and a `StudioNavigationRail` stay as they are.
- The names and amounts under a `StudioMeter.parts` begin and end with its bar. They stood 8 px further in.
- A column's name on a `StudioBoard` stands over the words of its cards. It stood 4 px before them.
- What stands at a `StudioSectionHeader`'s end stands at the end of the line. After a short title it stood in the
  middle of a wide one.

## 5.5.0

### Added

- `StudioSlideToConfirm` and `StudioHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `StudioMentions` round a text field: people after @, commands after /, each one piece of the text.
- `StudioThumbnail` and `showStudioImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `StudioBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `StudioComponentThemes` takes a style for each of these four: `confirm`, `mentions`, `imageViewer` and `board`.
- `suggestion` on `StudioTextField`: how the text could go on, quieter than what is typed.
- `StudioDataTable.detailBuilder`: rows that open to show more under them.
- `StudioMeter.parts`: a meter of several parts, each in a colour of its own, picked by a pointer, a tap or the arrow
  keys.
- `semanticLabel` on `StudioMenuItem`, `StudioMenuEntry` and `StudioMenuBarMenu`: the name of one whose label isn't
  text.

### Changed

- In large text a data table gives its words more room than its numbers.

### Fixed

- A `StudioMenuBar` draws any widget given as an item's label; one that wasn't a `Text` left the row empty.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A chart whose points have no labels counts them from 1, not from 0.
- A `StudioPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in
  a preview. It asked the device alone.
- A bottom sheet with a long content, over the keyboard, keeps clear of a phone's status bar. Its title went behind the
  clock.

## 5.4.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `StudioSwap` (a word or an icon changes
  where it stands), `StudioAnimatedRows` (rows come, go and move over), `StudioCounter` (a number moves to its new value
  digit by digit), `StudioArrivingText` (text that arrives in pieces, without moving what is already there),
  `StudioFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `StudioWorkMark` (waiting, working, needs you, paused, done, failed), `StudioCodeBlock` (lines with numbers,
  additions, removals and copying) and `StudioSoundBars` (a recording drawn as bars, to move through or as it is made).
  Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's language
  and a slot in the theme.
- `StudioTimelineEntry.mark` puts a mark of your own, such as a `StudioWorkMark`, on the line.
  `StudioHoverCard.controller` opens the card from a press as well, where there is no pointer.
- The package includes Overpass Mono, a fixed-width typeface, for `StudioCodeBlock`. On the web, Flutter has none of its
  own. Your app's own still wins, in the theme or on the block.

### Fixed

- A scroll view's bar on a display is drawn in the display's own ink: in dark mode it was black on black.
- The line under a page's bar falls on what scrolls there: a card covered it as it passed.
- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- A `StudioButton` whose words stand in a widget of their own (a `StudioSwap`, a `StudioCounter`) says them to a screen
  reader: it had no name. So does a `StudioDisclosure` whose title holds a mark beside its words.
- `StudioGroove` shows: its two lines were laid out without a width, so the grooves between rows, beside a group's name
  and in menus were missing.
- The faces of a `StudioAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size.
  The group grows with the reader's text size: at 200 % its letters were cut off. The count at its end reads "+2" from
  right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.3.4

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog scroll together, and
  the field being typed in stays in view. A popover's content scrolls where it has no room. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `StudioSkeleton` without a `width` fills the width it is given (160 in a `Row`, which gives it none). It drew nothing
  in a `Column` that lines its children up at the start, and in a `Row`.
- `StudioProgressBar` and `StudioMeter` are 160 wide in a `Row`, which gives them no width. The app stopped responding.
- A switch that is off lights round its cap under the keyboard, as one that is on does, and light rises from the groove
  under the focused tab. The focus hardly showed on them.

## 5.3.3

- `showStudioCommandPalette` opens in the theme round the button that opens it. It took the app's, so a page or a part
  under a `StudioTheme` of its own opened a palette in another one.

## 5.3.2

- A page scrolls more smoothly in a web build without WebAssembly, and takes far less graphics memory. The shade inside
  a sunken edge (a field, a well, a switch's slot) is drawn another way and looks the same.

## 5.3.1

- A screen reader hears the words of `StudioInputGroup`'s `Text` add-ons after its name. They were left out, so a figure
  in hours was read as a bare number.
- `StudioTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `StudioMessageBubble` sets its sender's name on the bubble's edge, as the time under the run, rather than 12 in.
- A key that takes no press reads as one in both modes: its legend is about 2.5:1 on its face by day as by night (by day
  it was 6:1, as strong as a live key's), and on a plate, where its socket shades its faded face, it stays in sight (a
  disabled `StudioIconButton`'s glyph was 1.2:1 there).
- `StudioBadge.child` is optional: with none the badge stands alone, as beside a tab's words. A badge on a child
  narrower than itself was clipped on its start side.
- `StudioFileDrop.dragging`: an app that takes drops sets it while a file is over the tray, and its engraved dashed edge
  lights in the indicator, as a lit legend does.
- `StudioListTile.check`: a row that is a checkbox, its box where a toggle row's switch stands. Toggle and check rows
  stand at the row height under a finger (the switch's own target grew them to 68 beside 59), and a chevron's tip ends
  where a switch row's switch ends.
- StudioListTile's trailing value is centred on its capitals, as the title is, so the two stand on one line.
- `StudioMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.2.1

- Legends, a pie chart's picked slice and an avatar's initials, printed in capitals, follow the app's language: a
  Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop their accents. A screen reader hears the words as
  written. Asks for ui_core ^3.7.0.
- `StudioLocalizations` carries the words Studio's parts still said in English: a carousel's keys, a timeline's done, a
  badge's and an action key's New, an action sheet's Cancel and a step progress's place (`previousSlideLabel`,
  `nextSlideLabel`, `doneLabel`, `newLabel`, `newActionLabel`, `cancelLabel`, `stepOf`). With none of the app's,
  another language gets ui_core's words where it has them (the carousel's keys, Cancel, the step's place), and a file
  drop writes a size in the language's units, digits and decimal sign.
- With no Studio words of the app's (`StudioLocalizations.delegate` or none), another language hears ui_core's words
  for Studio's own that ui_core has too: an empty search, a data table's select-all box, a split view's grip and the
  date pickers' hints. An app's own words still win; English is unchanged.
- `studioLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- Keyboard focus is light, with no line: it spills from the gap round a key or a recess (a field, a pane, a slot),
  deepest along the foot, and comes up behind a legend that has no key of its own (a link, a row, a disclosure's
  head, a text key). A key in a socket lights its socket. A page dot and a colour thumb light themselves. The light is
  the lamp's own colour in light mode as in dark (new `studioFocusLight`). Before, a 1.5 px amber line ran round the part.
- Under a pointer a plain key's legend lifts and nothing is drawn round it; a lit or destructive key shows a faint
  spill. `studioPointerLight` is 0.4 (was 0.5).
- An error no longer draws a red rim. A field, a select, a date field, a code field and a stepper glow red from
  inside their recess, with the red lamp by the message; a checkbox or a radio in error is warmed by the danger
  light. New `StudioDecoration.recessGlow` is that light.
- A key on a `StudioPanel`, a dialog or a sheet sits in a socket milled into the plate, as a bank's keys do. New
  `StudioGroundScope` and `StudioGround` say what the parts under them stand on; the panel, the display, the dialog
  the sheet, a popover, a hover card, a side sheet, a tour card and the command palette set it (a menu's and a
  select's list are glass), and an app's own plate can. With no scope a part is on the chassis, as before.
  `AnimatedStudioSurface` takes `seated` (false).
- `StudioFocusLight` paints its light behind its child.
- A heatmap's picked cell is lit from within, with no line round it.
- Deprecated `StudioMetrics.focusWidth`: keyboard focus draws no edge. Use `paintStudioFocusLight` or
  `studioFocusLight`. It goes in 6.0.0.
- New `StudioAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `StudioDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader hears
  its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `StudioFieldset` and `StudioCheckboxGroup<T>`: controls that answer one question share one legend, one note and
  one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `StudioToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right to
  left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text field
  keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- `StudioCheckbox`, `StudioCheckRow` and `StudioKeyRow` take `mixed`: the key latched in with a lit dash, heard as
  mixed.
- A `StudioDisclosure` keeps what is inside it (a field's text, a scroll position) while it is shut.
- A `StudioDisclosure` head's recess and edge light stand 12 past the title and the wedge on each side, as far as above
  and below them, reaching 4 past the column's edges; the title stays 8 in, as the body is.
- New `StudioStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
- `StudioStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `StudioMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `StudioGauge`: a reading in a VU meter's window: lamp segments lit up to the reading and a needle from the
  pivot; the lamps glow by night. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do, and
  `valueFormat` writes the reading and the scale's ends with their unit (else a whole percentage of the scale). A
  screen reader hears one node: `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `StudioHeatmap`: a grid of values as square lamps on the readout glass, lit by value in four steps; the picked
  cell in the focus's amber edge light. A mouse shows the cell under it, a tap holds one, a finger scrubs along a row;
  it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends (with Control or Command, the
  grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about the data, or the picked cell,
  and Show data table when `onShowTable` is given; `highlight` marks the app's own cell. Built on ui_core's
  `RawHeatmap`.
- New `StudioScatterChart`: points against two scales as lamp dots on the readout glass (round, a ring, square); the
  picked one larger and ringed. Each series has its own mark as well as its own ink. A mouse shows the nearest point,
  a tap holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series' points and Up and Down
  move between series. A screen reader hears `semanticLabel` and a sentence about the data, or the picked point, and
  Show data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `StudioRulerPicker`: a value picked on a ruler read off the glass, the graticule's ticks, the value lit over the
  scale and a lamp segment over the middle. A drag moves the scale and a fling coasts onto a step. It is one Tab stop:
  the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go to the ends,
  and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- `StudioKnob` is built on ui_core's `RawDialPicker`: a press or a drag points it at the pointer (a drag up or right
  turned it), clockwise in either reading direction as on the hardware; Page Up, Page Down, Home and End move it too.
  Its API is unchanged.
- New `StudioDateTimePicker`: a day and a time typed in one glass window, the figure the keys are on glowing as a
  readout's digit; a calendar key at its end opens the month and the time under it. Each figure is a stop the arrows
  step and digits type; OK sets the day and the time at once, Cancel or Escape leaves the value as it was. Built on
  ui_core's `RawDateTimeField` and `RawDateTimePicker`. Where the day and the time do not fit on one line (large text,
  a narrow phone), the time goes under the day, and a day wider than the field breaks after a separator.
- New `StudioTour` and `StudioTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is a brushed panel lifted off the chassis, Next
  the lit key. Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when
  the tour ends; a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and
  nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is
  exported with the parts.
- `StudioCalendar`'s month head takes a second line for the year at large text in a narrow month rather than cutting
  it off.
- `StudioScatterChart` and `StudioHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- A long series name takes a second line in every chart's key; it ran past the chart.
- `StudioBadge` is read out with its count in the reader's digits (١٢ in Arabic).
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `StudioHeatmap` and `StudioScatterChart`: the display's glass ends at the chart's own edge, where it reached 8 px
  past it on every side.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a select's option taking the keys, a suggestion
  list's pointer mode.
- Right to left, a line, area or bar chart's scale stands at the right, where reading starts.
- `StudioRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `StudioGauge` keeps its own size however long it is: it wraps onto a second line or ends in an
  ellipsis, and the two ends of the scale are written at one size.
- `StudioChip` grows with the reader's text, and a label wider than its line ends in an ellipsis; it ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `StudioKeyRow`, `StudioToggleBank`, `StudioMenuBar`, `StudioToolbar` or `StudioPagination` longer than
  its room scrolls with no scrollbar over its keys.
- A `StudioTabBar` grows with the reader's text: at large text the names stood on the lamp under the chosen one, their
  feet cut.
- Buttons, split keys, toggle banks, segmented controls, steppers, text, search and number fields, input groups,
  selects, tag inputs and the date and time fields grow with the reader's text. They kept close to their own height
  while the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it
  from another. Each takes the room its line gains, so the controls of a row stay one height, and at the normal text
  size each is as tall as it was. A tag longer than its field ends in an ellipsis; it ran past the edge.
- Each step of a `StudioTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `StudioRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- By night a field's well, a checkbox and a sheet's handle stand 3:1 off the dark panel round them, as by day: a
  recess's lower lip and a key's top edge catch the light. They were under 2:1.
- By night a breadcrumb sinks under a finger as clearly as by day.
- A text field, a text area, a password field, a code field and a checkbox in error show the keyboard's focus: its
  amber light sits beside the red edge, as on a select. Before, the red edge replaced it.
- A checked checkbox in error keeps its red edge by day.
- A combobox in error shows one error lamp, on its message's line. It showed a second, empty one above it.
- A text field, a checkbox, a select and a date or time picker inside a `StudioFormField` in error draw their error
  state and are heard as invalid.
- `StudioRadioGroup`, `StudioStepper` and `StudioTimePicker` take `errorText` and `error`, drawn as a text field's
  error: the message and its lamp under them and the red edge, each radio and the stepper heard as invalid.
- A lone `StudioRadio` takes `isError`, as a checkbox does: its key takes the danger light on its edge and a screen
  reader hears it as invalid. Inside a `StudioFormField` in error it shows the field's error the same way.

## 5.0.1

- A part's light warms under a pointer, as the docs say a lamp does: a key's, a chip's, a segment's, a link's, a
  checkbox's, a radio's, a page lamp's and a calendar day's edge light comes up half-way to the keyboard's, and a
  key's, a tab's and a list row's legend warms with it. It was drawn at a seventh of the keyboard's light, or not at
  all. A held key stays dark, pressed home.
- A row of an open menu or select lights its legend under the pointer as it does under the keyboard. The pointer's
  row was read from the wrong focus node and stayed dark.
- A list row starts into its slot under a pointer, as a tree's and a table's rows do; a press sinks it home.
- A pointer no longer brightens a pilot lamp: a lamp half lit read as half on. The keyboard still does.
- An unchosen radio's edge lights amber with the keyboard on it, as a checkbox's does. Only its lamp brightened
  before, which is how a chosen radio reads.
- A page lamp's ring lights whole while it is held, and a data table's page check sinks under a press; neither
  showed a press.
- A tag's and a chip's cross warms toward its danger light under a pointer.
- A reorderable row's grip shows the keyboard's focus: its edge lit amber, warming half-way under a pointer. Tab
  reached the grip before and nothing showed.

## 5.0.0

Studio stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its parts.
Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on studio_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `studio_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** studio_ui depends on ui_core and lucide_icons_flutter alone. An app that uses
  Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`StudioApp` and `StudioTheme` no longer install Material's and Cupertino's English words.** Studio's parts need
  none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  StudioApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const NotesPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `StudioFace` (`StudioDecoration`, now the class itself) and its `rim` (`edge`); `face` on `StudioSurface`
    and `AnimatedStudioSurface` (`decoration`, now required); the `StudioFaces` extension and its `keyFace`,
    `litKeyFace`, `litKeyDangerFace`, `panelFace`, `displayFace`, `readoutFace` and `recessFace`
    (`StudioDecorations`: `keyDecoration`, `litKeyDecoration`, `litKeyDangerDecoration`, `panelDecoration`,
    `displayDecoration`, `readoutDecoration` and `recessDecoration`); `rimLight` (`edgeLight`).
  - `StudioDisplayTech`'s `ink` and `unlitInk` (`color` and `unlitColor`); `StudioColors.wordsOn` (`textOn`).
  - In `studio_parts.dart`: `StudioWords` and `StudioFacePainter` (`StudioSlotText` and
    `StudioDecorationPainter`); `face` on `StudioDecorationPainter` (`decoration`, now required);
    `StudioSegmentFigures.ink` (`color`, now required); `studioWordsOr`, `studioTapFloor` and `paintStudioFace`
    (`studioTextOr`, `studioMinTapTargetSize` and `paintStudioDecoration`).

### Also in 5.0.0

- A full-screen `StudioSheetPage` is a new screen to a screen reader: its route scopes its semantics, as
  `StudioPageRoute` does. In 4.x its push or pop was not heard as a move to another screen.
- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs. Nothing breaks: every old name still works, marked deprecated, and `dart fix --apply` moves
your code to the new one.

- **Renamed** (the old names are deprecated):
  - `StudioFace` is `StudioDecoration` (a surface's fill, edge, depth, glow and corners at one moment, as a
    `BoxDecoration` describes a box), its `rim` is `edge`; `StudioSurface.face` and `AnimatedStudioSurface.face`
    are `decoration`; the `StudioFaces` getters on `StudioColors` (`keyFace`, `litKeyFace`, `litKeyDangerFace`,
    `panelFace`, `displayFace`, `readoutFace`, `recessFace`) are `keyDecoration`, `litKeyDecoration`, and so on, in
    `StudioDecorations`; a style's `rimLight` is `edgeLight`.
  - `StudioColors.wordsOn` is `textOn`; `StudioDisplayTech.ink` and `unlitInk` are `color` and `unlitColor`.
  - `StudioWords` is `StudioSlotText`; `studioWordsOr` is `studioTextOr`; `studioTapFloor` is
    `studioMinTapTargetSize`.
  - In `studio_parts.dart`: `StudioFacePainter` is `StudioDecorationPainter` (its `face` is `decoration`),
    `paintStudioFace` is `paintStudioDecoration`, `StudioSegmentFigures.ink` is `color`.
- The app frame reads only the window's width, padding and keyboard inset, and the parts that sort by width read the width alone, so other changes to the window don't rebuild them.
- The API docs use plain Flutter words: text, colour, surface, decoration, edge, light and dark mode. Studio's lamps, legends and lit keys keep their names: they are the gear the look draws.
- **Text fields on ui_core.** `StudioTextField` and every Studio part that takes typing are ui_core's `RawTextField`,
  with Studio's own copy and paste menu (`StudioTextContextMenu`: rows on a glass list in its metal bezel, one line on
  a phone, a list on a desktop), selection handles (`StudioTextSelectionControls`: a lit lamp on a stem) and lens
  (`StudioTextMagnifier`), light and dark. The text, the caret and the window are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Studio.** `StudioTheme` no longer puts a Material `Theme` under its parts: the menu's words come
  from ui_core's `RawWidgetsLocalizations`. Studio's own routes (`StudioApp`, `StudioPageRoute`) change pages as before;
  an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: studioPageTransitions)`.
- **`StudioApp` and `StudioTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app gives
  none, they give an app's own Material or Cupertino widgets Material's and Cupertino's English words. 5.0 stops giving
  them: an app that uses Material or Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** studio_ui depends on ui_core ^3.2.0 and lucide_icons_flutter, and on
  material_ui and cupertino_ui only for the words `StudioApp` and `StudioTheme` give.

## 4.0.0

Studio on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await studioLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** studio_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing studio_ui draws or does changes. Take `studio_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no studio_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`studio_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:studio_ui/studio_parts.dart`. Nothing else it carried has a replacement. `studio_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`StudioInventory` is gone.** The component checklist has no replacement.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.2

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.1

- The tab strip reveals the selected legend when it scrolls and shortens long legends with an ellipsis.

## 2.1.0

- 2.1: every style slot, and presets with range; every part reads every slot that applies; inner lines follow the
  outline; the tap target is a floor; states keep their signal under a plain side; a dark rubber pad keeps an even
  face; for parts of your own; presets with range; make it yours.

## 2.0.0

- Studio goes to 2.0; everything the look draws is a setting; colours as given; words are widgets; a theme and a
  style for every part; signature options; presets as code; every style slot of ui_core 2.0; glyphs, face, motion, tap
  areas and tokens on the theme; every style says what it reads; an app's drawn glyph keeps its size.

## 1.0.0

- Needs ui_core 1.0.1; `StudioApp`: an app on Studio alone; one finish, and the app's own; a part's shape held to
  its band; parts for a copied part; tree rows at every depth; a long dialog scrolls; an app's own glyphs and cells;
  one scroll bar to a view; choice semantics; focus for the keyboard only.

## 0.9.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets; `studio_host.dart`
  and `studio_parts.dart` follow semantic versioning.

## 0.8.0

- Requires ui_core 0.8.8; dates can be cleared; removed `StudioRadii` (deprecated in 0.7.0); focus on a press;
  popups named for their purpose; swipe rows in a list group; switches keep their size; glyphs on the first frame; the
  host.

## 0.7.0

- Requires ui_core 0.8.5; corners on the theme; a part's own corners; `StudioSkeleton.radius` is nullable;
  deprecated `StudioRadii.cap`, `.small`, `.key`, `.display`, `.bank` and `.panel`.

## 0.6.0

- Requires ui_core 0.8.3; `StudioShellAction` is Studio's own class, no longer a `ShellAction`; destructive keys;
  text size; `StudioRadioGroup(secondaryOf:)` shows a widget after a choice's words, as `RadioListTile.secondary` does
  (a palette's swatches).

## 0.5.1

- By day the `moss` preset's metal stands two tones lighter, a pale anodised olive; the example's Home on a desk
  fills the screen as a rack does.

## 0.5.0

- Requires ui_core 0.7.2; `StudioThemeData.from` derives its colours with ui_core's `RawPalette`; a calendar's
  chosen day prints its figure at 4.5:1 on its lit slot under any light; `StudioColors.copyWith` takes every colour;
  removed `StudioMetrics.focusGap`, deprecated since 0.1.2; deprecated `studioContrast`.

## 0.4.1

- A toast stands above `StudioScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons. It stood over the page's one action.

## 0.4.0

- Requires ui_core 0.6.0, whose parts that still began with `Design` take `Raw` names (`DesignStyleOf` is `RawStyleOf`, `DesignDialogRoute` is `RawModalDialogRoute`). Studio's code and docs say the new names. The old names stay through ui_core 0.6 as deprecated aliases, and `dart fix --apply` moves an app's code.

## 0.3.0

- Needs ui_core 0.5.1; a field's words take Flutter's names; more of Flutter's names, each moved by `dart fix
  --apply`; a field's label, help and error are ui_core's `DesignField` (`RawInputDecorator`); `StudioDialog` lays its
  keys out with ui_core's `RawActionBar`.

## 0.2.1

- Needs ui_core 0.4.1; a calendar's today keeps its lamp lit when it is also the chosen day.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47; `StudioRadioGroup` and `StudioSegmentedButton` are Flutter's `RadioGroup`,
  each radio a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside; `StudioTooltip` is Flutter's `RawTooltip`,
  with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.1.5

- Keyboard focus and hover brighten existing lamps, fader marks and tab indicators; stands on ui_core 0.3.4 and uses
  ui_core_test 0.1.4 for qualification; `StudioSegmentedButton` reads as a group of radios, the latched key checked; a
  selectable `StudioDataTable` row reads as a checkbox, checked when selected, from ui_core 0.3.4's `DesignDataTable`.

## 0.1.4

- Bar, line and area charts draw Arabic day names and axis digits with the bundled Noto Sans Arabic face. The charts measure labels in the reader’s locale and repaint when additional script fonts arrive.
- Requires ui_core 0.3.3 and uses ui_core_test 0.1.3 for qualification.

## 0.1.3

- A screen reader names a time drum's drums in the reader's language, from ui_core's words; a radio, a checkbox and
  a check row read as Flutter's do; a chart's labels thin evenly when they crowd.

## 0.1.2

- Every part shows keyboard focus as lit studio gear does; a select and a combobox show one indicator at their end;
  a dialog's actions stand in one row while their labels fit.

## 0.1.1

- Recorder transport and confirmation buttons show the entire destructive action at large text sizes; segmented
  filters and zoom keys follow the system text size; count badges reserve space for their digits and surrounding
  icons; tag chips and banner actions sit evenly inside their curved frames.

## 0.1.0

- First release; the app frame; buttons take their words first, as Flutter's text does; tokens beside
  `StudioSpacing`; counts are plurals; reading is on glass; large text and narrow columns; a file's row takes a glyph
  by its kind (audio, image, video, text); one light from the top.
