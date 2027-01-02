## 5.14.0

### Added

- `GlossDevice` says which device the components are made for. With `desktop` controls are 40 high and rows of a menu
  36. With `mobile`, for a phone and a tablet, controls are 48 high and rows of a menu 44. Set `device` on `GlossApp`,
  on a `GlossHost` or in `GlossThemeData`. Without it the device decides, as before. With `mobile` a mouse gets the
  room of a finger too, for a till or a screen on a wall. A `density` still sets the sizes whatever the device is.
- `GlossContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `GlossDatePicker`, `GlossDateRangePicker` and `GlossCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `GlossTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens wheels.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `GlossMeter` after the name, such as "Storage, 70%". It read the name alone.
- A long date in a `GlossDatePicker` or a `GlossDateRangePicker` goes on in a second line. Its end was cut.

## 5.13.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A row that is lifted out of a `GlossReorderableList` leaves the line above it in the list. It took the line along.
- The page of `GlossPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A screen reader reads the number of a page in `GlossPagination` once. It read it twice.
- A `GlossTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- On Android a screen reader no longer hears the error of a field twice. It needs ui_core 3.28.0.
- **A `GlossNavigationRail` and a `GlossSidebar` scroll in a low window, such as that of a phone held sideways.** The
  last destinations ran out of it, where nobody could reach them.
- On a phone held sideways they keep clear of the notch. It lay over the icons.
- A screen reader reads an `error` of your own that isn't a `Text` on a field without an `errorText`. It said nothing of it.
  With an `errorText` beside it, it reads that one.

## 5.12.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotion`, `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the
  `motion` of the theme.
- The skill `gloss-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `GlossMentions` opens and closes with a movement, as that of a `GlossSelect` does. It was there and gone
  at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- A key that comes up or goes, such as one of a `GlossToggleGroup` or the page in a `GlossPagination`, no longer turns
  dull grey on the way.
- The page behind a sheet no longer turns dark again for a moment as a sheet that was pulled down is let go, or as one is
  closed while it still opens.
- The mark of a `GlossPullToRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The README's table names only components the package has. It also listed a floating action button.
- A sheet of `showGlossSheet` or `showGlossActionSheet`, or a `GlossSheetPage`, closes when it is pulled down by half of
  its own height and let go. It had to be pulled by half the window.
- With `dialogFrom: null`, a drag beside such a sheet in a wide window doesn't move it any more. It needs ui_core
  3.26.0.

## 5.11.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `GlossCombobox` and of a `GlossTagInput` opens and closes with a movement, as that of a `GlossSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.10.0

### Added

- The package exports `RawTapTargets` now, the class for the size of a tap area that `RawTapTargetScope` takes, so you
  don't have to import ui_core for it.
- `GlossListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Gloss in other words and keep all others in the user's language. Extend
  `GlossLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same with
  `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs ui_core
  3.24.0.

### Changed

- All texts of Gloss are now in the 30 languages of ui_core, such as "Choose files". Some of them were in English in
  every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you give yourself still come
  first. It needs ui_core 3.24.0.
- Escape in a `GlossSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `GlossSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `GlossSlider` or `GlossRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `GlossNavigationBar`, a `GlossNavigationRail` and a `GlossSidebar` once, at the selected destination,
  the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their position, as in
  a `GlossAppShell`. It needs ui_core 3.24.0.

### Fixed

- The text in a `GlossInputGroup` starts and ends 16 px from the edge, like the text in a `GlossTextField`. It was 12.
- The text after an icon in a `GlossInputGroup` starts where it does in a `GlossTextField`. It was 4 px further in.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- The menu of a `GlossSplitButton` opens and closes with the movement of a `GlossMenu`. It opened at once, and stood
  there for a quarter of a second when you closed it.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- In a browser a screen reader hears a progress bar as one, with the value. It was plain text there. On a phone nothing
  changes.
- A `GlossTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a `richMessage`
  still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `GlossMenu` or a `GlossPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- In a browser the first menu opens without a pause. It looks the same.

## 5.9.0

### Added

- `RawStatGroup`: put it round `GlossStat`s that are beside each other, and their numbers have the same size.
- `AnimatedGlossSurface.builder` builds the content with the current foreground colour. Use it for text on a surface
  that changes from light to dark, so that the text can be read all the time.
- The skill `gloss-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawCorner`, `RawCorners`, `RawDataTableController`, `RawOtpController`, `RawPopoverSide`,
  `RawSheetEdge`, `RawTimeOfDay` and `RawToastController` now, so you don't have to import ui_core for them.
- `GlossSurface.extendBelow`: for a panel of your own at the bottom of the screen, so that no edge shows there.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- In a browser, pages scroll more smoothly on a phone, also those of brushed metal, linen or pinstripes
  (`GlossPageTexture`), and the first visit to an app has shorter pauses. This doesn't change how your app looks.

### Fixed

- On a phone the page's text showed through a sheet and an action sheet while they opened, closed or were dragged. Now
  they stay solid.
- The steps of a `GlossBreadcrumb` have even spaces between them now, also beside a short one, and the arrows are
  vertically centred on the text. They were 1 px too high.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- In light mode the number of a day in a `GlossCalendar` couldn't be seen for a moment as the day was chosen. Now it can
  be read all the time.
- `GlossScatter` and `GlossHeatmap` take the app's own colours, as the other charts do. They had four of their own, so a
  series had different colours in different charts.
- In dark mode the first colour of a chart was hard to see, most of all with a dark accent colour. Now it is as light as
  the others.
- A screen reader read text beside a `GlossSearchField` as part of the field's name. Now it reads the field on its own.
- An `IntrinsicHeight` round a row of `GlossStat`s with a `history` threw an error. Now it makes them equally high.
- A `GlossButton` in a `GlossTextField` filled the field from edge to edge. Now it has 4 px above, below and after it.
  After a `GlossIconButton` there are 4 px too; it was more.

## 5.8.1

### Fixed

- The list of a `GlossCombobox` and a `GlossTagInput` has the rows of a `GlossSelect`'s: the value in jade, semibold,
  with the same tick. The list hangs as far from its field, over it and under it.
- An open list and a command palette mark one row, and the focus ring comes with the first arrow key. It was there as
  soon as they opened.
- The jade words of a chosen row can be read under the pointer in dark mode.
- With several lines in a `GlossTextField` the `suffix` keeps to the last one, and the words stand in the middle of the
  field, at 200 % text too.
- A corner scale's `fullMaxRadius` is the most a round end reaches, in buttons, icon buttons, chips, tags, counts,
  segments, tabs, search fields, chosen labels, a stepper's keys, the key of a `GlossDisclosure`, toasts, skeletons and
  days. It did nothing in Gloss. A switch, a slider, a progress bar, a radio button and a person's picture stay round.
- The colour strip in a `GlossColorPicker` is round as its groove, whatever the theme's corners.
- The rim and the shade of a `GlossDisclosureGroup`, an accordion and a `GlossDataTable` follow the corners of their
  style, and the focus's light on a tab lies where the chosen tab's plate does. They had Gloss's corners inside the style's.
- The light on a day of the calendar under the pointer runs along the top of the day. It was a crooked sliver.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 5.8.0

### Added

- `GlossMenuItem.checked`: the choice in force has its text in jade and a tick at the end of its row, as a select's chosen
  row, in `GlossMenu`, `GlossMenuBar` and, from `RawMenuEntry.checked`, `GlossContextMenu`. The rows' texts keep one edge,
  and a screen reader says that it is chosen.

### Changed

- The tick of a `GlossMenuRow` stands after its `trailing`, at the row's end. It stood before it.

### Fixed

- In a round theme the socket of a `GlossCheckbox` keeps a square's corners, 7 at the most, as in Gloss's own theme, and
  so do the ticks of a `GlossDataTable`. They became circles and read as radios. A checkbox's own style still says
  otherwise.
- A `GlossMessageBubble` has the corners of the theme's `shapeScheme` (its `large` step, 18 by default). It kept 18
  whatever the theme said.
- A `GlossSwitch` that is off takes the theme's finish, as the wells and the cards do. It stayed a cool grey on a warm page.
- With less motion the page behind a dialog or a sheet darkens and lightens with it, in one short fade. It darkened after
  the panel had come, and as the panel closed it stayed dark and was then bright at once.
- `depth` in the style of a button, or of another raised part, shows. It moved only the faint shadow under a key; now a key
  under 1 is flatter with less light on it, and one above 1 rounder with more. Without a `depth`, or at 1, a key is as it
  was. An app that sets one sees its keys change.
- `GlossPageTexture.pinstripes` shows on a dark page, in lines of light. Its lines were dark there too, and one saw a
  plain page.
- An entry with a submenu has its arrow in a `GlossContextMenu`. It had none, and it stood in the colour of one that is
  switched off.
- The words of a menu start at one edge as soon as one of its entries has an icon: `GlossMenu`, `GlossContextMenu` and
  `GlossMenuBar`. Those without one started further out.
- The `leading` of a `GlossSplitAction` is drawn in the menu of a `GlossSplitButton`, and that of a `GlossMenuItem` in a
  `GlossMenuBar`. They were left out.
- With less motion a page is there, and gone, within 100 ms, also a `GlossSheetPage` with `fullScreen`. With an iPhone's
  Reduce Motion it faded for as long as it otherwise moves, 380 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- Under the pointer the head of a `GlossDisclosure` in a `GlossDisclosureGroup` or a `GlossAccordion` stands clear of the
  well's edge, as a list row does. It covered the edge above the first head and below the last.

## 5.7.0

### Added

- A skill for coding agents, `gloss-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Gloss, and a checklist. `dart run skills@ get --skill gloss-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showGlossSheet`, `showGlossActionSheet` and `GlossSheetPage` sets the width; null keeps them at the foot of every
  window.

### Fixed

- New `colors` in `GlossThemeData.copyWith` change the text's colours alone. The sizes and weights you had set in the
  `textTheme` went back to Gloss's own.
- `package:gloss_ui/gloss_ui.dart` exports ui_core's `RawCarouselController`, `RawGlyph`, `RawTapTargetScope`,
  `RawTextField`, `RawTypeface` and `RawWidgetsLocalizations`, which the README and the docs tell a page to use. It had
  to import ui_core for them.
- An iPhone's Reduce Motion reaches the page change, dialogs, the spinner, the skeleton, the charts, a disclosure and the
  change of theme. They moved on; only Android's setting and the web's reached them.

## 5.6.0

### Added

- `namedRanges` on `GlossCalendar.range` and `GlossDateRangePicker`: ranges to choose by their names, "Last 7 days" or
  "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked.
  They stand beside the calendar, and on a phone in a row over it.
- A `GlossIconButton` shows its `tooltip` over the bead while a mouse rests on it or the keyboard is on it. Until now
  only a screen reader heard it. A `GlossTooltip` you put round the bead shows in its place.
- `GlossPopover.alignEnd`: a popover whose key stands at the end of a page ends where the key does. It ran on past the
  page's edge.

### Fixed

- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `GlossTooltip` says the same.
- A `GlossTooltip` in a toast no longer fails for want of an overlay: a screen reader hears its words.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A `GlossTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- A long `GlossTextField` hint ends in an ellipsis inside its box. In a field of several lines, or one that grows with
  its text, it ran on below.
- Under a mouse a tab of `GlossTabBar` shows its words in full ink, without a glaze behind them. A
  `GlossSegmentedButton`, a `GlossNavigationBar` and a `GlossNavigationRail` stay as they are.
- `GlossThemeData.from` colours the wells, cards, menus and dialogs with your `finish` too, as light as they were. They
  stayed a cool grey on a page of another colour. A chosen row is lit in your `gel`; it was always jade.
- A `GlossSegmentedButton` is as wide as the words it shows need. A longer `semanticLabel` made it wider.
- A toast's action has the size of its words, and a toast may be 480 wide.
- The names and amounts under a `GlossMeter.parts` begin and end with its bar. They stood 8 px further in.
- A column's name on a `GlossBoard` stands over the words of its cards. It stood 4 px before them.
- A `GlossAvatar` stands in a row or a grid whose cards are as high as each other. It threw there while debugging.

## 5.5.0

### Added

- `GlossSlideToConfirm` and `GlossHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `GlossMentions` round a text field: people after @, commands after /, each one piece of the text.
- `GlossThumbnail` and `showGlossImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull
  it away to close it.
- `GlossBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `GlossThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `GlossTextField` and `GlossTextArea`: how the text could go on, quieter than what is typed.
- `GlossDataTable.detailBuilder`: rows that open to show more under them.
- `GlossMeter.parts`: a meter of several parts, each in a colour of its own, picked by a pointer, a tap or the arrow
  keys.

### Changed

- The fifth series of a chart has a gel of its own, rose; it had the first one's.
- In large text a data table gives its words more room than its numbers.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A `GlossPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in a
  preview. It asked the device alone.
- A `showGlossActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen, with
  Cancel out of reach and its title behind the clock.
- A bottom sheet with a long content, over the keyboard, keeps clear of a phone's status bar. Its title went behind the
  clock.

## 5.4.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `GlossSwap` (a word or an icon changes
  where it stands), `GlossAnimatedRows` (rows come, go and move over), `GlossCounter` (a number moves to its new value
  digit by digit), `GlossArrivingText` (text that arrives in pieces, without moving what is already there),
  `GlossFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back), `GlossWorkMark`
  (waiting, working, needs you, paused, done, failed), `GlossCodeBlock` (lines with numbers, additions, removals and
  copying) and `GlossSoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed again
  midway without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the theme.
- `GlossTimelineEntry.mark` puts a mark of your own, such as a `GlossWorkMark`, on the line.
  `GlossHoverCard.controller` opens the card from a press as well, where there is no pointer.
- The package includes Red Hat Mono, a fixed-width typeface, for `GlossCodeBlock`. On the web, Flutter has none of its
  own. Your app's own still wins, in the theme or on the block.

### Fixed

- Under `GlossApp` a scroll view's bar on a desktop is drawn in the theme's ink, and a list's end stretches on Android:
  Flutter's pale grey bar was lost in a light well.
- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- The faces of a `GlossAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size. The
  count at its end reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.3.4

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. A popover's content scrolls where it has no room.
  Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Gloss: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`, a
  part's `textStyle` or a part's theme. They were looked for in `gloss_ui` and drawn in another font.
- `GlossSkeleton` without a `width` fills the width it is given (160 in a `Row`, which gives it none). It drew nothing
  in a `Column` that lines its children up at the start, and in a `Row`.
- Keyboard focus shows at a glance on a filled button, a checked box and a switch that is on: the light at the foot of
  the coloured glass is stronger. It was hard to tell from the glass at rest.

## 5.3.3

- A label that ends in an ellipsis keeps the feet of its letters: in buttons, menus, tables and steps. Its line cut them
  off. Labels that fit look as they did. Asks for ui_core ^3.12.0.

## 5.3.2

- A page scrolls more smoothly in a web build without WebAssembly, and takes far less graphics memory. The shade inside
  a sunken edge (a field, a well, a switch's slot) is drawn another way and looks the same.

## 5.3.1

- `GlossMeter` puts its figure under its label where the two don't fit side by side. A long figure (Arabic at twice the
  text size) overflowed the line.
- `GlossTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `GlossMessageBubble` sets its sender's name and its time on the bubble text's edge (its padding, the style's when it
  gives one); set 12 in, they stood 4 short of its words.
- GlossPageDots keeps one even gap round every dot: where the dots take a tap, the current page's longer dot had less
  room either side than the others, and the row stood off its centre.
- `GlossPageDots`: by night a page not shown is a socket with a lighter floor, at least 3:1 on the page and on a
  porcelain sheet such as a dialog's face (2.6:1 there before).
- `GlossDialog` takes its width from its style: a `fixedSize` or `maximumSize` width sets how wide it stands (a picture
  in a viewer, say), still a margin in from the screen's edges; `maxWidth` (440) stays the default. Its style read those
  sizes but stood 440 wide whatever they said.
- `GlossListTile.leadingSize` (default 24, a glyph's): the square `leading` stands in, larger for a thumbnail to make
  out. The title starts after it, and a `GlossWell` of such rows starts its rules where their titles do.
- `GlossFileDrop.dragging`: an app that takes drops sets it while a file is over the tray, and its well takes a focused
  field's edge and glow.

## 5.2.2

- `GlossTimeline`: an event's time stands at the end of its title's line while the title keeps room there for its
  longest word, and goes under the title when it doesn't (a time in words, Arabic at twice the text). It stood beside
  the title at its own width and ran up to 24 px past the event. A title that wraps beside the time keeps 8 px from it.

## 5.2.1

- An avatar's initials and a narrow `GlossBrand`'s letter follow the app's language: a Turkish or Azerbaijani i keeps
  its dot (İ), and Greek capitals drop their accents, each initial on its own. Asks for ui_core ^3.7.0.
- `GlossLocalizations`: Gloss's own words an app gives in its language, for now a file drop's key (`chooseFilesLabel`,
  English: Choose files). A file drop writes its files' sizes in the language's units outside English (1,5 MB, 1,5 Mo).
- `glossLoadFonts`: a font file that can't be loaded is reported to `FlutterError` by name and the family's other files
  still load; it was dropped in silence, the family's others with it.
- `GlossBreadcrumb`: a screen reader says a link's name once, not twice.

## 5.2.0

- An error draws no ring: a field, select, date, date-and-time and time picker, stepper window, ruler, checkbox and
  radio socket and drop zone in error keep the rim they have at rest and take a ruby gel under the glaze of their well,
  deepest toward its foot; under the keys the red light glows up from that foot. A message that could not be sent is
  set in the ruby gel instead of the jade, with no rim. An app's own `side` keeps its colour in error, where Gloss
  recoloured it ruby; `glossStateSide` (in `gloss_parts`) is deprecated and returns the style's side.
- A row's focus lights no edge: the list's, the table's, the tree's, the disclosure head's, the sidebar's and a link's
  take the row's even pale glaze, the gel's jade light glowing up from their foot; a chart's tray under the keys
  glows from its foot the same way instead of taking a jade edge. The chosen row in a list, a table or
  a tree and the sidebar's current place are the well's own floor lit, a jade gel level with it, no longer a pearl plate
  raised on it with its own shadow.
- New `GlossGround` and `GlossGroundScope`: what a part stands on (the page, a raised glazed tile or sheet, a well).
  Gloss's cards, dialogs, sheets, action sheets, popovers, hover cards and toasts set `glaze` and its list groups
  `well`; there a key is a dome in the same glaze and casts no second shadow on a sheet that already floats. With no
  scope above, a part stands on the page, as before; an app's own `shadows` are kept.
- New `GlossGauge`, `GlossHeatmap` and `GlossScatter` on ui_core's `RawGauge`, `RawHeatmap` and `RawChart` (nearest
  picking). The gauge sets a capsule of gel in a groove pressed into the porcelain, lit from inside, jade or (with
  `low`, `high`, `optimum`) amber a step from the good zone and ruby two steps from it, the reading in the middle and
  the scale's ends under the arc; one screen-reader node, no focus. The heatmap sets each value as a tile of gel in a
  step of jade (from lagoon blue through pale when the scale runs either side of zero) in a shallow well, an empty cell
  as a socket, a legend of five steps; the arrows move a cell at a time past empty ones, Home and End to a row's ends
  (with Control the grid's), and the picked tile swells, lit by the jade glow, under the tooltip's smoke capsule. The
  scatter sets each point as a bead of gel, each series its own shape so colour is not the only channel; the nearest
  point is picked, Up and Down go between series; its series are ui_core's `RawChartSeries` (exported). While the
  keyboard is on the heatmap or the scatter its well is edged in the focus jade and lit from its foot. Both take
  `interaction` (`dragOnly` leaves a tap to a card) and `onShowTable`.
- New `GlossTour` and `GlossTourStep` on ui_core's `RawTour`: a step at a time, each part lifted out of the scrim
  in a spotlight with the panel's corners and the popover's porcelain panel beside it (flipping when its side lacks
  room, mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next or Done as a
  text, pearl and jade key. Next takes the first focus, Tab stays in the card, Escape skips and the focus returns;
  each step is announced with its place.
- New `GlossRulerPicker`, `GlossDialPicker` and `GlossDateTimePicker` on ui_core's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimePicker` and `RawDateTimeField`. The ruler slides a scale along the slider's pressed
  well under a mark of its jade gel, fine ticks cut into the floor and a figure under each long one, the value over it in
  the headline's figures; a fling settles on a step. The dial is the slider's groove bent into the gauge's open arc, its
  gel filling to the value and its pearl bead riding the groove. Held by the keys the ruler's well lights jade from
  inside and the dial's bead takes the jade reflection; in error the gel turns ruby and the value takes the danger ink.
  The date-time picker types a day and a time in the date picker's well, the figure the keys hold on a jade bead, its
  pearl calendar bead opening the month, the time and Cancel and OK on a porcelain panel (a sheet on a phone); a draft
  is committed once.
- New `GlossAccordion<T>`: disclosures in one glazed well, one or several open (`multiple`, `collapsible`), held by
  the caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up move between the
  headings, round the ends, Home and End to the first and the last; each is a heading to a screen reader.
- New `GlossCheckboxGroup<T>`: a checkbox per option under one label, its help or error under them; `selectAllLabel`
  adds a box over the options, mixed while only some are checked. In error each socket turns ruby and says it is
  invalid.
- New `value` and `headingLevel` on `GlossDisclosure`; `GlossDisclosureGroup` keeps its look on the shared accordion
  behaviour, its headers now headings.
- New `selected` on `GlossButtonGroupItem` (a latched key stays down) and `semanticLabel` on `GlossButtonGroup`, now a
  toolbar: one Tab stop, the arrows move within (mirrored right to left), Home and End go to the ends.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `GlossStat`: one figure on a porcelain card, the change an enamel tag with its arrow in success or danger
  (whichever way a rise counts), a jade sparkline of its history; a figure too long for its card shrinks with its
  baseline, so stats in a baseline row line up. One sentence to a screen reader; with `onPressed` the card is a button
  that settles into the page. On ui_core 3.5.0's `RawStat`.
- New `GlossMessageBubble`: a message on a glazed bead, theirs white pearl, yours the jade gel, close together within
  a run; the sender over a run, the time and status (glyph and words) under it; a message that failed is rimmed in
  the danger colour, says so and offers Try again. One sentence to a screen reader. On ui_core's `RawChatMessage`.
- New `GlossContextMenu`: `RawMenuEntry` rows on Gloss's porcelain menu panel, opened at the pointer on a long press,
  a right click, Shift+F10 or the Menu key.
- Bars are gel capsules in wells; the series gels come from the theme's jade turned round the wheel, each 3:1 on its
  well.
- The line, area and bar charts and `GlossPieChart` now pick: a pointer, a finger or the arrow keys pick a point, a
  capsule or a slice, and a pearl tag beside it reads its figures. The picked gel catches the light as any Gloss part
  does (the keyboard's in full, a pointer's softer) and glows at its edge, under the keys an Aqua-like halo in the
  focus colour; a bead and a slice swell, and the donut's
  middle reads the picked slice. A screen reader steps through the points.
- New `showTableToggle` and `labelHeader` on `GlossLineChart`, `GlossAreaChart`, `GlossBarChart` and `GlossPieChart`:
  a "Show data table" `GlossDisclosure` under the chart opens its values as a table drawn in the look's table style,
  with `labelHeader` over the first column. A screen reader's "Show data table" action opens the same table whether or
  not the toggle is on.
- `GlossHeatmap` names every second or third row where the reader's text is too large for them all, never one name
  over the next.
- A scatter chart or a heatmap measures its words again when a font arrives, so on the web the names beside its scale
  stay inside the card from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- A pie chart's groove stays inside the chart.
- `GlossRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `GlossGauge` and a `GlossDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- A `GlossChip` label wider than its line ends in an ellipsis; it ran past the edge.
- In `GlossTour`'s card Skip stands on Next's centre line at large text too.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `GlossButtonGroup` or `GlossToggleGroup` longer than its room scrolls with no scrollbar over its keys.
- Buttons, split buttons, button and toggle groups, segmented controls, steppers, chips, text, search and number
  fields, input groups, selects, tag inputs and the date and time fields grow with the reader's text. They kept close
  to their own height while the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the
  dots that tell it from another. Each takes the room its line gains, so the controls of a row stay one height, and at
  the normal text size each is as tall as it was.
- A `GlossTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- Where the labels along the foot of a `GlossScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- New `errorText` on `GlossStepper`, `GlossRadioGroup`, `GlossTimePicker` and `GlossFileDrop`, drawn as a wrong
  field is: the message under the part in the danger colour, and a ruby rim on the stepper's window, the time's well,
  each radio's socket and the drop's well.
- A `GlossFormField` in error marks every field inside it the same way: text fields, select, combobox, one-time code,
  search, checkbox, date pickers and the four above.
- The node the keyboard reaches says it is invalid: each radio of a wrong group, the stepper's count, the drop's Choose
  button and the time's drums. A wrong select that holds focus takes the red light inside, as a wrong text field does.
- A field keeps the keyboard's focus as its error comes.
- By night a pressed row lights instead of darkening, so the press shows on the dark glass. By day nothing changes.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- A pointer and the keyboard light a part's glaze from inside, from its foot, as a focused field and a focused row
  already lit: softly under a pointer, stronger and further up the face while the keyboard holds it. A pale part
  lights in the focus colour and a gel in its own. Before, both showed only a thin reflection along the top, which
  was hard to find on a pearl key, a chip, a tab, a segment, a checkbox, a switch, a link or a plain icon. A pale
  part's crown keeps its body colour; no ring is drawn.
- The places of a navigation bar and a rail answer a pointer and the keyboard: the place's pocket lights. Neither
  showed anything.
- A flat part sinks into its surface while held: a page's number, a toggle group's item, a month's day, a plain icon,
  a link. They showed nothing while held.
- A page's dot lights jade under a pointer and the keyboard, and is pressed deep while held.
- The keyboard shows on a rating's last star, on a time picker's drum and a wheel picker's lens (they light), and on
  a colour picker's beads (the bead held turns from pearl to gel).
- The grip of a reorderable list's row shows the keyboard on its Tab stop: the panel under it lights and its dots
  take the text colour.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Gloss on ui_core alone, without Material: gloss_ui no longer depends on material_ui or cupertino_ui, `GlossApp` and
`GlossTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing Gloss
draws changes. Gloss joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `GlossApp` and `GlossTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `GlossApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const GlossApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: ShelfPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** gloss_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through gloss_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `GlossMetrics.rimRoom` is
  `borderPadding`, `GlossMetrics.frameRim` is `frameBorderWidth`, `glossSocketRim` is `glossSocketBorderColor`,
  `GlossButton.isWordsOnly` is `isTextOnly`, `glossRowPlate(lit:)` is `highlighted:` and `glossRowGlaze(lit:)` is
  `highlight:`.
- **`glossMaterialWords` and `glossCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the delegates
  above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x's `GlossApp` gave them in English, read right
  to left in Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu; a reorderable list's actions, say, are now read in the
  reader's language. `GlossApp` gives ui_core's `RawWidgetsLocalizations.delegates`; an app on a `WidgetsApp` with
  `GlossHost` adds them to its `localizationsDelegates`.
- **Required again.** `glossRowPlate(highlighted:)` and `glossRowGlaze(highlight:)` are required, as `lit:` was in 4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `GlossMetrics.rimRoom` is `borderPadding`, `GlossMetrics.frameRim` is
  `frameBorderWidth`, `glossSocketRim` is `glossSocketBorderColor`, `GlossButton.isWordsOnly` is `isTextOnly`,
  `glossRowPlate(lit:)` is `highlighted:` and `glossRowGlaze(lit:)` is `highlight:`.
- **Text fields on ui_core's `RawTextField`**, with Gloss's own selection menu (`GlossTextSelectionMenu`), handles
  (`GlossTextSelectionControls`) and lens (`GlossTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`GlossTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Gloss's colours and a
  `PageTransitionsTheme(builders: glossPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `glossMaterialWords` and `glossCupertinoWords`. `GlossApp` and `GlossTheme` still
  install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- The API docs use plain Flutter words: border, surface, background, text colour, highlighted, light and dark mode.

## 4.0.0

Gloss on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await glossLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** gloss_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing gloss_ui draws or does changes. Take `gloss_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no gloss_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`gloss_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:gloss_ui/gloss_parts.dart`. Nothing else it carried has a replacement. `gloss_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`GlossTab`, `glossShellActKey`, `GlossShellAction`, `GlossPresentation`, `GlossPreview` and `GlossInventory` are gone.** An app's navigation is `GlossAppShell`; the preview and the component checklist have no replacement.

- **Plain names.** A face is a surface's decoration and ink is a text colour; `dart fix --apply` makes each rename:

| 2.x | 4.0.0 |
| --- | --- |
| `GlossFace` | `GlossSurfaceDecoration` |
| `GlossSurface(face:)`, `AnimatedGlossSurface(face:)`, `GlossEntryWell(face:)`, `GlossGlazePointerSurface(face:)`, `.face` | `decoration` |
| `glossEntryFace`, `glossKeyFace`, `glossPanelFace`, `glossStyledFace` | `glossEntryDecoration`, `glossKeyDecoration`, `glossPanelDecoration`, `glossStyledDecoration` |
| `paintGlossFace` | `paintGlossSurface` |
| `glossToneInk`, `glossBeadInk` | `glossToneColor`, `glossBeadColor` |
| `GlossColors.ink`, `inkSecondary`, `inkDisabled`, `jadeInk` | `text`, `textSecondary`, `textDisabled`, `jadeText` |

## 2.1.1

- **A press let go after its part is gone stays quiet.** A glazed part that lights under the pointer (`GlossGlazePointerBuilder` and `GlossGlazePointerSurface`, under the text fields, the rating's stars, the carousel and the scroll area) no longer calls `setState` after it is disposed when a pointer lifts after the part has left the tree, as when the press closes the sheet the part sits in. Debug builds reported it as an error.

## 2.1.0

- **Drive the carousel from your own pager.** `GlossCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.0.1

- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.
- **The chosen segment takes a click.** `GlossSegmentedButton`'s chosen segment shows the click cursor, as its other segments and Material's `SegmentedButton` do, where it showed the arrow. A turned-off control still shows the arrow.

## 2.0.0

- Pass content as widgets; Dart fix migrates the unnamed button, section header and trailing value; rename
  `GlossListTile.trailingText` to `value` and wrap its previous string in `Text`; supply motion tokens on
  `GlossThemeData.motion` and tap floors on `GlossThemeData.tapTargets`; a gel's middle uses the given colour.

## 1.0.0

- An app's own text reads in Gloss's ink; one theme in the package, and yours; toasts stay long enough to read; a
  palette swatch; the text input types come with the main library; figures in the reader's digits; words from ui_core;
  a shell act without words wears its glyph; the dialog's and the toast's part themes take hold.

## 0.8.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a list row keeps its start keyline at every text size; a
  swiped row stops at its well's wall.

## 0.7.1

- A row's action, swiped open, is a Gloss key: the danger key's ruby gel (jade for one that keeps), its glaze, its rim and its lens, raised in the strip the row uncovers. It stands 4 px in from the strip's edges with its corners concentric with the well's, as a row's plate does, so in a well's first and last row it follows the well's corners; its shadow falls below it. It was a flat, square block with a dark rim, filling the strip. Its words fade in as the strip opens, never cut at its sides. The row's words still slide under the well's edge.
- `GlossSwipeRow` says how a pointer and the keys reach its actions. The swipe is touch's shortcut; a pointer finds the same actions in the row's own "…" `GlossMenu`; from the keys, with focus on the row, the arrow toward its start shows its end actions and focuses the first. The README's "Row actions" shows the pattern, and the example's book rows carry it: Delete behind a swipe and, from the rail's width up, in each row's menu, both asking first.
- The README shows a `glossPlural` call; says that Gloss parts follow the ambient text scale and that a text-size setting goes in the app's `builder`, above `GlossHost`, with a slider that shows its value in its field's label; gives a palette swatch to copy (`PaletteSwatch`, the example's too); and holds a form to a readable width on a desk. Its requirements name ui_core ^0.8.8.

## 0.7.0

- Requires ui_core 0.8.8; a tag's four tones stand apart in every palette, by day and by night;
  `GlossHost(density:)` sets how tight the controls stand, by day and by night, over the theme's own.

## 0.6.1

- A part's own corners; a part of several pieces takes them on its outer corners and keeps its joins;
  `GlossGlazeHighlight.corners` gives a glaze's own corners, as `GlossFace.corners` gives a face's; a split key right
  to left is round at its ends, as left to right.

## 0.6.0

- The phone's bar is ui_core's tab bar; `GlossTab`, `GlossShellAction`, `GlossPreview` and `GlossPresentation` move
  to `package:gloss_ui/gloss_host.dart`; `GlossTagTone.jade` is `GlossTagTone.accent` (`dart fix` renames it); every
  field takes its column's width; `GlossFormat.mediumDate` writes a day in the reader's language.

## 0.5.1

- A `GlossCheckbox` with `isError` rims its socket in ruby; a `GlossTextField`'s words start 8 px after its
  `prefixIcon`, as in `GlossSearchField`; by night a disabled `GlossSwitch`'s bead sinks halfway to the page, as a
  disabled key does.

## 0.5.0

- Requires ui_core 0.7.2 (and ui_core_test 0.5.2 in tests); six gels on the same porcelain, each by day and by
  night; `GlossThemeData.from`'s `finish` tints the porcelain and pearl toward its hue at the look's own tones;
  `GlossTagInput`'s tags and `GlossBreadcrumb`'s places lay out in ui_core's `RawChipGroup`.

## 0.4.1

- A toast stands above `GlossScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons. It stood over the page's one gel key.

## 0.4.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests); types take ui_core 0.6.0's names; a calendar writes its
  days in the app's digits (ui_core's `RawCalendarDayDetails.label`), as Material's does.

## 0.3.1

- Right to left, Gloss's light comes from the right, the reading start.

## 0.3.0

- Needs ui_core 0.5.1; `GlossHost` and `GlossPreview`; `GlossAppShell`, `GlossScaffold`, `GlossNavigationBar`,
  `GlossNavigationRail` and `GlossSidebar`; `GlossTextTheme.of` is `GlossTextTheme.from`.

## 0.2.1

- Needs ui_core 0.4.1; `GlossDatePicker` and `GlossDateRangePicker` open their calendar where the whole month fits;
  the charts give their figures in the reader's digits (Arabic-Indic on an Arabic page); `GlossLineChart`,
  `GlossAreaChart` and `GlossBarChart` take a `valueLabel`.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47; `GlossRadioGroup` and `GlossSegmentedButton` are Flutter's `RadioGroup`,
  each radio a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside; `GlossTooltip` is Flutter's `RawTooltip`,
  with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.1.5

- Invalid text fields keep their recessed glaze and display the error below; menu, select and combobox rows grow to
  fit large text, including letters with descenders; chrome bars reuse their speckled texture across repaints; stands
  on ui_core 0.3.4 and uses ui_core_test 0.1.4 for qualification.

## 0.1.4

- Keyboard focus sharpens the reflection on glazed controls. Pale surfaces keep their body color in daylight and colored glazes deepen slightly. Recessed fields catch the light on their lower inner edge. Pointer hover gives a softer reflection and pressing a control shifts it. Reduce Motion makes these changes immediate.

## 0.1.3

- A time picker speaks the reader's language, from ui_core's words; a radio, a checkbox and a data table's
  select-all box read as Flutter's do; a chart's labels thin evenly when they crowd.

## 0.1.2

- A stepper's pearl beads stand as tall as its readout (40 px beads beside a 48 px readout before), and both grow with the text, so its words stay whole in the window at 200% and 300%.
- Keyboard focus is a soft halo of jade round the glazed part, as Aqua's was, in place of a ring standing 2 px off it: a band of light against the part's edge that fades into a glow, and the part's highlight brightens. A part with no room round it (a list row, a menu's, a select's or a combobox's row, a position in a slot or a bank, a card's frame) glows inward from its own edge (in white on a chosen segment's jade, where jade would not show); a text button or a link, with no glaze, lights a faint plate just beyond its words. The band reads at 3:1 or more against the part unfocused over a 2 px perimeter, by day and night: by day the focus jade is deeper (`0xFF0C7A54`, 4.4:1 on the page), and `GlossThemeData.from` keeps a brand's at 4:1. `paintGlossHalo` and `GlossFocusHalo` (with an optional `color`) give a part of one's own the same light. `GlossMetrics.focusWidth` is the band's width (3), `focusReach` the glow's (6); `focusGap` is deprecated.
- A form field holding a group of controls (a row, column or wrap of them, a segmented choice, a stepper, a toggle group, a range slider, a tag input, a time picker) keeps each control's own node and tap, and its label names the group. Before, with semantics on (a screen reader, or a browser that turned them on), a tap on any of them went to the first. `GlossFormField.mergeSemantics` is now null by default and decides by the child; true and false still force it.

## 0.1.1

- Date and date-range panels scroll on short screens; line, area, and bar charts scale their axis labels; the pie
  chart places its legend below the ring when labels need more width; the range slider's track meets both handles at
  the minimum and maximum; at large text sizes, list rows measure their trailing control.

## 0.1.0

- Added `GlossHost`, `GlossScreen`, and `GlossScaffold` for app setup and layout; added dialogs, sheets, menus,
  toasts, tooltips, and `glossPageTransitions` for navigation; integrated keyboard navigation, screen reader labels,
  and reduced-motion behavior through `ui_core` 0.3.0.
