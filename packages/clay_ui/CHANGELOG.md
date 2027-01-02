## 5.15.0

### Added

- `ClayDevice` says which device the components are made for. With `desktop` controls are 40 high. With `mobile`, for
  a phone and a tablet, they are 48 high. Set `device` on `ClayApp`, on a `ClayHost` or in `ClayThemeData`. Without it
  the device decides, as before. With `mobile` a mouse gets the room of a finger too, for a till or a screen on a
  wall. A `density` still sets the sizes whatever the device is.
- `ClayContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On a
  phone a button above the page opens the list.
- `ClayDatePicker`, `ClayDateRangePicker` and `ClayCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `ClayTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens drums.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `ClayMeter` after the name, such as "Storage, 70%". It read the name alone.
- A long date in a `ClayDatePicker` or a `ClayDateRangePicker` goes on in a second line. Its end was cut.

## 5.14.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- A row that is lifted out of a `ClayReorderableList` leaves the line above it in the list. It took the line along.
- The page of `ClayPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A screen reader reads the number of a page in `ClayPagination` once. It read it twice.
- A `ClayTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- On Android a screen reader no longer hears the error of a `ClayFileDrop` twice. It needs ui_core 3.28.0.
- **A `ClayNavigationRail` and a `ClaySidebar` scroll in a low window, such as that of a phone held sideways.** The
  last destinations ran out of it, where nobody could reach them.
- On a phone held sideways they keep clear of the notch. It lay over the icons.

## 5.13.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `clay-ui-screens` has a page on making a component of your own, with a whole example.

### Changed

- On a phone a tall sheet is as high as 88% of the screen. It was lower by the radius of its corners.

### Fixed

- The list of a `ClayMentions` opens and closes with a movement, as that of a `ClaySelect` does. It was there and gone
  at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- A radio button stays pale between its rim and its ball as it goes on or off. It was a dark disc for a moment, and then
  jumped.
- A list, a menu, a popover or a calendar is gone as soon as it has shrunk. It stood there small for a moment and then
  vanished, so that it seemed stuck.
- The mark of a `ClayPullToRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The card of a `ClayTour` is gone with its dark ground. It stood there for a moment longer.
- The arrow of a `ClaySelect` stands in the middle of its round end in every density, as that of a `ClayCombobox` does. Under each other in a form the two were 2 px apart.
- The README's table names only components the package has. It also listed a floating action button.
- A sheet of `showClayBottomSheet` or `showClayActionSheet`, or a `ClaySheetPage`, closes when it is pulled down by half
  of its own height and let go. It had to be pulled by half the window.
- With `dialogFrom: null`, a drag beside such a sheet in a wide window doesn't move it any more. It needs ui_core
  3.26.0.

## 5.12.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `ClayCombobox` and of a `ClayTagInput` opens and closes with a movement, as that of a `ClaySelect` does.
  It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.11.0

### Added

- `ClayListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Claymorphism in other words and keep all others in the user's language. Extend
  `ClayLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same with
  `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs ui_core
  3.24.0.

### Changed

- All texts of Claymorphism are now in the 30 languages of ui_core, such as "Choose files" and "3 new". Some of them
  were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you give
  yourself still come first. It needs ui_core 3.24.0.
- Escape in a `ClaySearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `ClaySelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `ClaySlider` or `ClayRangeSlider` puts it back where the drag began. It needs ui_core 3.24.0.
- Tab reaches a `ClayNavigationBar`, a `ClayNavigationRail` and a `ClaySidebar` once, at the selected destination, the
  arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their position, as in a
  `ClayScaffold`. It needs ui_core 3.24.0.

### Deprecated

- `ClayLocalizations.newActionLabel`. No component shows it. It goes in 6.0.

### Fixed

- A screen reader outlines the text of a `ClaySearchField`, and of a `ClayInputGroup` with a button in it, over the
  whole height of the field. The outline was as high as the line of text, 24 px.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- The menu of a `ClaySplitButton` opens and closes with the movement of a `ClayMenu`. It opened at once, and stood there
  for a quarter of a second when you closed it.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. With the sky palette the first two were the same. One that is like another is darker or lighter now, also
  when there are more than the theme has colours. It needs ui_core 3.24.0.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `ClayTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse is
  on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core 3.24.0.
- A spinner and a skeleton rest while they are out of sight, which saves battery: scrolled away, in a tab that doesn't
  show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `ClayMenu` or a `ClayPopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.

## 5.10.0

### Added

- `RawStatGroup`: put it round `ClayStat`s that are beside each other, and their numbers have the same size.
- `AnimatedClaySurface.builder` builds the content with the current foreground colour. Use it for text on a surface that
  changes from light to dark, so that the text can be read all the time.
- The skill `clay-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCorner`, `RawCorners`, `RawDataTableController`, `RawHct`,
  `RawOtpController`, `RawPopoverSide`, `RawSheetEdge`, `RawTapTargetScope` and `RawToastController` now, so you don't
  have to import ui_core for them.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- In a browser, pages scroll more smoothly on a phone, and the first visit to an app has shorter pauses. This doesn't
  change how your app looks.
- The dots of a `ClayPageDots` for the other pages are a little darker in light mode, so that they are easy to see on a
  phone too.

### Fixed

- The steps of a `ClayBreadcrumb` have even spaces between them now, also beside a short one, and all are on one line.
  The last one was 4 px nearer to its arrow and half a pixel lower.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- In a theme with corners rounder than Clay's own, the highlighted row of a menu, a list of options, a command palette
  or a card reached out of the corners. Now it stays inside.
- In dark mode the number of a day in a `ClayCalendar` couldn't be seen for a moment as the day was chosen. Now it can
  be read all the time.
- The lists of a `ClayCombobox` and a `ClayTagInput` look and work like the list of a `ClaySelect`: rows as high, one
  row lit at a time, and the arrow keys go on from the row under the mouse.
- With a mouse a `ClayTagInput` grew by 2 px when it had a tag. Now it stays as high as a `ClayTextField`.
- A `ClayIconButton` or a `ClayButton` in a `ClayTextField` or a `ClayInputGroup` has 4 px above and below it now, and
  in a `ClayTextField` also after it. It was too near the field's edge, and the space after it was larger.
- At 200 % text size a `ClayTagInput` grows as a `ClayTextField` does, 72 high on a touch screen. It stayed 48.
- At 200 % text size a `ClayNumberField` cut off a number with four digits. Now it gets wider than its `width` if the
  number needs it.
- A `ClayDatePicker` and a `ClayDateRangePicker` didn't show a `hint` given as a widget. Now they do.
- An `IntrinsicHeight` round a row of `ClayStat`s with a `history` threw an error. Now it makes them equally high.

## 5.9.1

### Fixed

- A corner scale's `fullMaxRadius` is the most a round end reaches, in buttons, icon buttons, chips, tags, counts, tabs,
  search fields, days, a stepper's keys, page keys and a step to confirm. It did nothing in Clay. What is between the
  steps, a `ClayIconTile`, the dock of a `ClayNavigationBar` and the chosen row of a drum, goes along. A switch, a
  slider, a progress bar, a radio button and a person's picture stay round.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- The `suffix` of a `ClayTextField` with several lines, a send button say, keeps to the last line, and one line stands in
  the middle beside it. It stayed at the top while the field grew.
- The list of a `ClayCombobox` and a `ClayTagInput` stands 8 clear of its field, over it too, as a `ClaySelect`'s. It
  touched the field.
- What stands in a `ClayCard` and a `ClayGroup` keeps its room above the seam along their foot, in a theme that has a
  crisp one (`ClayRelief.edgeSoftness`). The seam took its height from the room below. In Clay's own theme nothing changes.
- The glow round what has the focus has the corners of a style's own shape as far out as it reaches, and square ones
  round a square part. It had the shape's own radius out there, and was rounded round a square corner.

## 5.9.0

### Added

- `ClayMenuItem.checked`: the choice in force has its text in the accent's colour and a check at the end of its row, as a
  select's chosen item, in `ClayMenu`, `ClayContextMenu` and `ClayMenuBar`. The rows' texts keep one edge, and a screen
  reader says that it is chosen.

### Fixed

- A page with a `ClayHeatmap` scrolls at a phone's full rate: on a Pixel 10 at 120 frames a second where it was 38. The
  light and the shade in each cell were blurred anew for every frame; now they are blurred once and kept with the
  heatmap. It looks the same.
- `ClayThemeData.edge` is a line round what is clay. It was drawn too round what has none at rest: a row of a list, a
  plain icon. It comes there with the clay, under a pointer, the keyboard or a press.
- With an `edge` in the theme an empty checkbox and an empty radio have that one line. They had it twice, round their rim
  and inside it.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for as long as it
  otherwise moves, 340 ms.
- With less motion a `ClaySheetPage` with `fullScreen` fades in its place. It rose from the foot of the screen.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- In a `ClayDataTable` the checkbox over the rows stands over theirs, and in one without checkboxes a heading over its
  cells. They stood 2 and 4 further out, and under the pointer their clay reached over the slab's round corner.

## 5.8.0

### Added

- A skill for coding agents, `clay-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Claymorphism, and a checklist. `dart run skills@ get --skill clay-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showClayBottomSheet`, `showClayActionSheet` and `ClaySheetPage` sets the width; null keeps them at the foot of
  every window.

### Fixed

- A screen reader hears the number of a `ClayNumberField` once, on the field that has its name. It heard it twice, and the
  field to type in had no name.
- A `ClayScreen` that comes back as far down as it was left, on the page of a tab for example, fades under its bar from
  the first frame. The fade came one frame late.
- A light neutral of your own, between Clay's white and its background, casts the neutral's soft shade
  (`ClayColors.shadeOf`). It was taken for a colour and shaded in violet.
- New `colors` in `ClayThemeData.copyWith` colour the text too. It kept the old ones: dark words on a dark page. The
  typeface, sizes, weights and colours you had set in the `textTheme` stay.
- `package:clay_ui/clay_ui.dart` exports ui_core's `RawCarouselController`, `RawCornerStyle`, `RawForm`, `RawFormField`,
  `RawGlyph`, `RawGlyphs`, `RawMotion`, `RawNamedPalette`, `RawRadioGroupTraversal`, `RawTapTargets`, `RawTextField`,
  `RawTypeface` and `RawWidgetsLocalizations`, which the README and the docs tell a page to use. It had to import
  ui_core for them.
- An iPhone's Reduce Motion reaches the page change, dialogs and sheets, the skeleton, a tree's arrows and the change of
  theme. They moved on; only Android's setting and the web's reached them.

## 5.7.0

### Added

- `namedRanges` on `ClayCalendar.range` and `ClayDateRangePicker`: ranges to choose by their names, "Last 7 days" or
  "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked.
  They stand beside the calendar, and on a phone in a row over it.
- `ClayPopover.alignEnd`, as a `ClayMenu` has it: at the end of a page a popover can end where its button does. It always
  began with it, and ran on past the page's edge.

### Fixed

- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A tab whose `TextSpan.semanticsLabel` says more than its words (“Tasks 2”, heard “Tasks, 2 wait for you”) no longer
  widens every tab of a `ClayTabBar`, and stands on the other tabs' line.
- A screen reader hears a control's name once where its `ClayTooltip` says the same. On the web it heard it twice.
- A `ClayTooltip` round a `ClayIconButton` shows. The button's own name came up in its place.
- Escape closes a menu at once while the mouse is on its button. The button's tooltip, unseen, took the first Escape.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- A `ClayTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action. Its action is as large as its words, too.
- A plain `Text` you give a part (a list tile's title or subtitle, a button's label) keeps its own `maxLines`,
  `overflow`, `softWrap` and `textAlign`. They were left out, so a line meant to be one ran on.
- With large text the names of a `ClayNavigationBar` and of a `ClayTabBar` stay one size. The widest alone was made
  smaller, beside others that had room.
- Under a mouse the tabs of a `ClayTabBar`, the segments of a `ClaySegmentedButton` and the places of a
  `ClayNavigationBar` and a `ClayNavigationRail` lie still: no clay comes up under a name. A press shows as before.
- A long `ClayTextField` hint ends in an ellipsis inside its well. In a field of several lines, and in one that grows with
  its text, it ran on below.

## 5.6.0

### Added

- `ClaySlideToConfirm` and `ClayHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take its
  time and may fail: the part shows both.
- `ClayMentions` round a text field: people after @, commands after /, each one piece of the text.
- `ClayThumbnail` and `showClayImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or pull it
  away to close it.
- `ClayBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `ClayThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `ClayTextField` and `ClayTextArea`: how the text could go on, quieter than what is typed.
- `ClayDataTable.detailBuilder`: rows that open to show more under them.
- `ClayMeter.parts`: a meter of several parts, each a piece of clay of its own, picked by a pointer, a tap or the arrow
  keys.
- `ClayRelief.edgeSoftness`: how soft the light and the shade inside a part's edges are, apart from its shadow. 0 draws
  them as crisp bands, like the seam of a cushion; left out, they follow `softness` as before.

### Changed

- The documentation calls this design system Claymorphism now. The package and its classes keep their names.

### Fixed

- What a clay surface holds keeps its state when the surface is pressed or comes up under the pointer. A card with a
  menu in it closed the menu as the mouse moved.
- A number in `ClayDataTable` ends under its heading: it stood 4 to one side.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `ClayScaffold` hears what the dock leaves it of the window. While a phone's keyboard was up it stood the
  dock's height too high, and its end kept room for the home indicator, which the dock has already.
- A long bottom sheet keeps clear of a phone's status bar over a tall keyboard too.
- A `ClayPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in a
  preview. It asked the device alone.
- A `showClayActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen, with
  Cancel out of reach.

## 5.5.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `ClaySwap` (a word or an icon changes
  where it stands and its width follows), `ClayAnimatedRows` (rows come, go and move over), `ClayCounter` (a number
  rolls digit by digit), `ClayArrivingText` (text that arrives in pieces, without moving what is already there),
  `ClayFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back), `ClayWorkMark`
  (waiting, working, needs you, paused, done, failed), `ClayCodeBlock` (lines with numbers, additions, removals and
  copying) and `ClaySoundBars` (a recording drawn as bars, to move through or as it is made). Each can be changed again
  midway without a jump, stays still under Reduce Motion, has its words in the app's language and a slot in the theme.
- `ClayTimelineEntry.mark` puts a mark of your own, such as a `ClayWorkMark`, on the line. `ClayHoverCard.controller`
  opens the card from a press as well, where there is no pointer.
- The package includes Sono, a fixed-width typeface, for `ClayCodeBlock`. On the web, Flutter has none of its own. Your
  app's own still wins, in the theme or on the block.

### Fixed

- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- The faces of a `ClayAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size. The
  count at its end reads "+2" from right to left too; it read "2+".
- `ClayDateRangePicker` writes a range outside this year in the language's own order, as the date field does: "Sep 7 –
  Dec 18, 2027", "2027年9月7日" in Chinese. It put the year after the day in every language.
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.4.4

- `ClaySidebar` always leaves a phone at least 56 of the page beside it, to press on. In larger text it grew to 360,
  as wide as many phones.
- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. A popover's content scrolls where it has no room.
  Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `ClaySkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.
- An empty checkbox and a radio button glow round their rim under the keyboard, as a button does, and their middle stays
  empty. The light filled the middle and hardly showed.

## 5.4.3

- `ClayListTile.trailingText` is whole where it stands under the title, at large text on a phone, and starts where the
  title starts. It stood at the row's end, and a long one (an e-mail address) was cut after two lines.

## 5.4.2

- `ClayScreen` keeps its body as its `footer` comes or goes. The page was built anew: it jumped to its top, a field
  lost the keyboard, and tabs jumped to the tab chosen instead of sliding to it.
- A page scrolls more smoothly in a web build without WebAssembly: there Clay's corners are plain round ones, a hair
  fuller than the eased ones. Apps and WebAssembly builds keep the eased corners.

## 5.4.1

- A screen reader hears `ClayInputGroup`'s name before the words of its add-ons. A labelled group read its unit first
  ("h, Budget").
- `ClayMeter` puts its figure under its label where the two don't fit side by side. A long figure (Arabic at twice the
  text size) overflowed the line.
- `ClayTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.4.0

- `ClayCombobox` stands its chevron in the middle of the field's round end, where a date field's calendar stands; it
  stood 4 further in.
- ClayPageDots keeps one even gap round every dot: where the dots take a tap, the current page's longer dot had less
  room either side than the others, and the row stood off its centre. ClayCarousel counts the same gaps when it decides
  whether its dots are keys, so five pages in a phone dialog now show the page only.
- `ClayListTile.leadingSize`: the width of the leading slot, 36 by default (a glyph's badge). A file's or a photo's
  thumbnail takes more (48) to be made out; the words start after it, and a `ClayGroup` led by the row starts its
  dividers with them. The slot was 36 for every row, so a thumbnail could not be larger than a glyph.
- `ClayScreen`: once the page scrolls, it fades into the ground under its top bar, as it does over a footer; it stopped
  at an unseen line under the bar.
- `ClayPageDots` by night: another page's dot is a deeper grey of the text, so its shaded bead reads 3:1 on the clay; in
  the groove's grey it read 2.8:1.
- `ClayCarousel`: where the row under the slides can't hold each dot at the platform's tap size beside the arrows (six
  pages in a phone's dialog), the dots show the page only and the arrows, a swipe and the keys turn it; the row no
  longer overflows.
- `ClayFileDrop.dragging`: an app that takes drops sets it while a file is over the tray, and the well takes a focused
  field's face.

## 5.3.0

- A group's slab tells the rows on it where they stand: `ClaySlabCorner.maybeOf(context)` gives its corner (`radius`)
  and its outline (`shape`), null off a slab. `ClaySlabCorner` is on the main library: an app's own container wraps its
  content in one, and the rows inside keep to it as on a group's slab.
- Keeping to the slab (a row's plate and an open swipe row's actions concentric with it, a disclosure in a
  `ClayDisclosureGroup` standing on the group's slab) is a choice, `ClayMerge`: `separate` stands a part as on the
  background. Choose it with a `ClayMergeScope` over a subtree or one part, or by kind in `ClayThemeData.merges`
  (`ClayMerges`: `ClayListTile`, `ClaySwipeRow`, `ClayDisclosure`). The nearest choice wins. Every default is as in
  5.2.1, and nothing draws differently.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0.
- A pagination, a step progress and a badge take their words from `ClayLocalizations` (`pageLabel`, `stepOf`,
  `newCount`), so an app words them in its language. With no words of the app's, another language gets ui_core's where
  it has them (3 von 12, Schritt 2 von 3), and a file drop writes sizes in the language's units (1,5 MB, 1,5 Mo).
- `clayLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- Focus and error draw no line, as clay has none. A focused raised part swells: it lifts, and a soft glow of the
  accent's light blooms round it, by day and by night (`ClayColors.focus` is now the accent by day, and
  `ClayThemeData.from` takes its glow at that tone, a light); a focused well glows from inside its recess (a small
  one, a box or a ring, lights its floor from the middle); a flat part (a row, a tab, a segment, the text button, a
  link) puffs into a low mound, as its hover does. In error a part's clay takes the danger tint (a ticked box is
  moulded in the danger colour, as Material fills it) and a well presses deeper; a message that failed to send is
  tinted, not rimmed. The heatmap's and the scatter's focus is the pillow or the ball the keys are on rising, nothing
  round the grid. `ClaySurfaceDecoration.focusInset` is deprecated: it has no effect.
- New `ClayGauge`, `ClayHeatmap` and `ClayScatter` on ui_core's `RawGauge`, `RawHeatmap` and `RawChart` (nearest
  picking). The gauge rolls a coil of clay along a groove pressed into the clay, the accent's or (with `low`, `high`,
  `optimum`) the zone's colour, the reading in the middle and the scale's ends under the arc; one screen-reader node,
  no focus. The heatmap sets each value as a raised pillow in a step of the accent (from a second hue through pale clay
  when the scale runs either side of zero), an empty cell as a dimple, rows and columns named, a legend of five steps;
  the arrows move a cell at a time past empty ones, Home and End to a row's ends (with Control the grid's), and the
  picked pillow rises under a slab that reads it. The scatter draws each point as a small ball of clay, each series its
  own shape so colour is not the only channel; the nearest point is picked, Up and Down go between series. The heatmap
  and the scatter take `interaction` (`dragOnly` leaves a tap to a card) and `onShowTable`.
- New `ClayTour` and `ClayTourStep` on ui_core's `RawTour`: a step at a time, each part lifted out of the dim in a
  spotlight with a slab's round corners and the popover's slab of clay beside it (flipping when its side lacks room,
  mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next or Done as a text
  button, a button and the filled button. Next takes the first focus, Tab stays in the slab, Escape skips and the
  focus returns; each step is announced with its place.
- New `ClayRulerPicker`, `ClayDialPicker` and `ClayDateTimePicker` on ui_core 3.5.0's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`. The ruler slides a scale along a well under a coral peg,
  the value in large figures over it; a fling settles on a step. The dial turns the slider's ball round a groove, the
  coral coil following it, the value in the middle. Both are sliders to a screen reader and step with the arrows, Page
  Up and Page Down, Home and End; inside a field in error the value takes the danger colour. The date-time picker
  types a day and a time in one well (the time moves under the day where both do not fit) and opens the month and a
  time well on one slab with Cancel and OK: OK, or Enter in the time, commits both at once; Escape drops them.
- New `ClayAccordion<T>`: disclosures in one clay card, one or several open (`multiple`, `collapsible`), held by the
  caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up move between the headings,
  round the ends, Home and End to the first and the last; each is a heading to a screen reader.
- New `ClayCheckboxGroup<T>`: a clay check per option under one label, its help or error under them; `selectAllLabel`
  adds a check over the options, mixed while only some are checked. In error each check says it is invalid.
- New `value` and `headingLevel` on `ClayDisclosure`; `ClayDisclosureGroup` keeps its look on the shared accordion
  behaviour, its headers now headings.
- New `selected` on `ClayButtonGroupItem` (a latched key stays pressed into the slab) and `semanticLabel` on
  `ClayButtonGroup`, now a toolbar: one Tab stop, the arrows move within (mirrored right to left), Home and End go to
  the ends.
- A checkbox row (`ClayListTile.checked`) with `showChevron: false` leaves its check to its own `leading`, as a to-do
  list draws it at the start; it drew a second tick at its end.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `ClayStat`: one figure on a raised clay card, the change a success or danger tag with its arrow
  (whichever way a rise counts), a sparkline of its history; a figure too long for its card shrinks with its
  baseline, so stats in a baseline row line up. One sentence to a screen reader; with `onPressed` the card is a
  button that squashes in. On ui_core 3.5.0's `RawStat`.
- New `ClayMessageBubble`: a message on a raised slab of clay, theirs white, yours in the accent, close together
  within a run; the sender over a run, the time and status (glyph and words) under it; a message that failed is
  rimmed in the danger colour, says so and offers Try again. One sentence to a screen reader. On ui_core's
  `RawChatMessage`.
- `ClaySparkline.interaction`: on a card that opens on a tap, `RawChartInteraction.hoverOnly` leaves the tap to the
  card (ui_core 3.5.0).
- The chart's well no longer takes the focus band, and no band is drawn round the mark: the bar, the piece or the ball
  the keys are on (the first before an arrow) rises and puffs fuller than a pointer's pick.
- New `showTableToggle` and `labelHeader` on `ClayLineChart`, `ClayAreaChart`, `ClayBarChart` and `ClayPieChart`: a
  "Show data table" `ClayDisclosure` under the chart opens its values as a table drawn in the look's table style, with
  `labelHeader` over the first column. A screen reader's "Show data table" action opens the same table whether or not
  the toggle is on.
- The room beside a chart's scale grows with its values ("2 h 40 min"), which ran past the chart's edge.
- `ClayHeatmap` names every second or third row where the reader's text is too large for them all, never one name over
  the next.
- `ClayBadge` writes and reads its count in the reader's digits (١٢ in Arabic).
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge. The words along the axes of a line or bar chart follow the
  reader's text size.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's lit row.
- `ClayRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `ClayGauge` and a `ClayDialPicker` keeps its own size however long it is: it wraps onto a second line
  or ends in an ellipsis.
- A `ClayTag` label wider than its line ends in an ellipsis; it ran past the edge.
- In `ClayTour`'s card Skip stands on Next's centre line at large text too.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `ClayButtonGroup`, `ClayToggleGroup` or `ClayPagination` longer than its room scrolls with no
  scrollbar over its keys.
- Buttons, split buttons, button and toggle groups, segmented controls, chips, text, search and number fields, input
  groups, selects and the pickers' fields grow with the reader's text. They kept close to their own height while the
  text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it from
  another. Each takes the room its line gains, so the controls of a row stay one height, and at the normal text size
  each is as tall as it was.
- A `ClayTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- The mark of a `ClayRulerPicker` ends above its numbers; it ran into the number it picked.
- Where the labels along the foot of a `ClayScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- Every part that takes input shows an error: a part inside a `ClayFormField` in error draws the danger rim and says it
  is invalid (text field, password, text area, search, select, combobox, multi-select, date and date-range pickers,
  time picker, checkbox and radio). New `errorText` on `ClayNumberField`, `ClayTimePicker` and `ClayFileDrop` shows
  the message under the part, as a text field does.
- Focused in error, an entry keeps a 2 px danger side and draws its rust focus ring inset round it; before, the pink
  ring stood in for focus. A checkbox or radio keeps its focus ring inside the danger edge, and an app's error side no
  longer hides the focus ring of a focused part.
- By night, a field's dent under a pointer and a pressed part's well read as strongly as by day: their lit lip catches
  more light by night. By day nothing changes.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- The pointer and a press now show plainly on a flat part: a place of the navigation bar, rail or side navigation, a
  tab, a list or table row, a toolbar or toggle key, an accordion's heading, a menu bar's name, a page number and a
  day. Its clay comes up as a low mound of deeper clay under the pointer, and a press sinks it into a well. Before,
  the pointer left a dent too faint to see, and in the dark theme a press looked the same as the pointer.
  A list row the keyboard holds carries the same mound under its rim, where it carried that dent.
- A checkbox, a radio, a switch's ball and a page's dot lift under the pointer as a key does, and an empty checkbox or
  radio shows a press: its cup comes up under the pointer and sinks.
- A segmented button's and a toggle group's other items come up under the pointer and sink into a well under a
  press.
- A list row that is a checkbox (`checked:`) with no control at its end draws its tick there. It drew a chevron, as a
  row that opens something does.
- Page dots: the shown page's dot shows the keys' rim when Tab reaches it.
- The grip of a reorderable list's row opens a small well, rimmed in the focus colour, while the keyboard holds it, as
  a bare glyph button does. The row's Tab stop showed nothing.
- A field's well gives a little under the pointer: a text, search, password or number field, a text area, a combo
  box, a tag field, a time field, an input with add-ons, a date's key and a code's boxes. By day its shade deepens;
  by night its floor catches a little light. Before, a field showed the pointer's text cursor alone.
- A rating's focus rim is the keyboard's: it shows after a key and not after a click. On the web a click on the page
  rimmed a rating the browser's focus rested on.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Clay on ui_core alone, without Material: clay_ui no longer depends on material_ui or cupertino_ui, `ClayApp` and
`ClayTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing Clay
draws changes. Clay joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `ClayApp` and `ClayTheme` gave material_ui's
  and cupertino_ui's localizations to an app that had none; 5.0's `ClayApp` gives ui_core's words and Flutter's widget
  words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or Cupertino widget under
  it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const ClayApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: ShelfPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** clay_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through clay_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `ClayFace` and
  `ClayButtonFace` are `ClaySurfaceDecoration` and `ClayButtonSurface` (classes now, no longer typedefs);
  `ClayColors.ground`, `groundShade`, `ink`, `inkSecondary`, `inkDisabled`, `accentInk`, `dangerInk`,
  `chosenInkSecondary`, `risenInkSecondary`, `inkQuiet`, `wellAccentInk` and `tagInks`, and their parameters, are
  `background`, `backgroundShade`, `text`, `textSecondary`, `textDisabled`, `accentText`, `dangerText`,
  `chosenTextSecondary`, `risenTextSecondary`, `textQuiet`, `wellAccentText` and `tagTextColors`; `ClayTextTheme.inFace`
  is `inTypeface`, and `ClayTextTheme.from(ink:, secondaryInk:)` is `color:, secondaryColor:`; `ClaySurface.face`,
  `AnimatedClaySurface.face` and `ClayEntryWell.face`, and `face:`, are `decoration`; `claySignalSide(ground:)` and
  `claySignalDecoration(ground:)` are `background:`; `clayScalerToFit(room:)` is `maxWidth:`; `claySignalFace`,
  `clayStyledFace`, `clayEntryFace`, `clayMenuFace`, `clayWordsOf`, `clayFieldWords` and `clayWidgetsWords` are
  `claySignalDecoration`, `clayStyledDecoration`, `clayEntryDecoration`, `clayMenuDecoration`, `clayTextOf`,
  `clayFieldText` and ui_core's `RawWidgetsLocalizations.widgetsDelegate` (below).
- **`clayMaterialWords` and `clayCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the delegates
  above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew and Urdu; a reorderable list's actions, say, are now read in the reader's language.
  `clayWidgetsLocalizationsDelegate` is now ui_core's `RawWidgetsLocalizations.widgetsDelegate` and is deprecated for it
  (`dart fix --apply` moves it); it goes in 6.0.
- **Required again.** `ClayColors(background:, backgroundShade:, text:, textSecondary:, textDisabled:, accentText:,
  dangerText:)`, `ClayTextTheme.from(color:, secondaryColor:)`, `ClaySurface(decoration:)`,
  `AnimatedClaySurface(decoration:)`, `ClayEntryWell(decoration:)` and `clayScalerToFit(maxWidth:)` are required, as
  their old names were in 4.0.

### Also

- `ClayColors.copyWith(text:)` and `copyWith(background:)` work out the tones that follow them (`chosenTextSecondary`,
  `risenTextSecondary`, `textQuiet`, `tagTextColors`) again, as `ink:` and `ground:` did in 4.0; under 4.1's new names
  they kept the old palette's.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `ClayColors.ground` is `background`, `ClayColors.groundShade` is
  `backgroundShade`, `ClayColors.ink` is `text`, `ClayColors.inkSecondary` is `textSecondary`,
  `ClayColors.inkDisabled` is `textDisabled`, `ClayColors.accentInk` is `accentText`, `ClayColors.dangerInk` is
  `dangerText`, `ClayColors.chosenInkSecondary` is `chosenTextSecondary`, `ClayColors.risenInkSecondary` is
  `risenTextSecondary`, `ClayColors.inkQuiet` is `textQuiet`, `ClayColors.wellAccentInk` is `wellAccentText`,
  `ClayColors.tagInks` is `tagTextColors`, `ClayTextTheme.inFace` is `inTypeface`, `ClayEntryWell.face` is
  `decoration`, `ClaySurface.face` is `decoration`, `AnimatedClaySurface.face` is `decoration`,
  `claySignalSide(ground:)` is `background:`, `claySignalFace(ground:)` is `background:`, `clayScalerToFit(room:)` is
  `maxWidth:`, `claySignalFace` is `claySignalDecoration`, `clayStyledFace` is `clayStyledDecoration`, `clayEntryFace`
  is `clayEntryDecoration`, `clayMenuFace` is `clayMenuDecoration`, `clayWordsOf` is `clayTextOf`, `clayFieldWords` is
  `clayFieldText`, `clayWidgetsWords` is `clayWidgetsLocalizationsDelegate`, `ClayButtonFace` is `ClayButtonSurface`,
  `ClayFace` is `ClaySurfaceDecoration`, `ClayTextTheme.from(ink:)` is `color:` and
  `ClayTextTheme.from(secondaryInk:)` is `secondaryColor:`.
- **Text fields on ui_core's `RawTextField`**, with Clay's own selection menu (`ClayTextSelectionMenu`), handles
  (`ClayTextSelectionControls`) and lens (`ClayTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`ClayTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Clay's colours and a
  `PageTransitionsTheme(builders: clayPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `clayMaterialWords` and `clayCupertinoWords`. `ClayApp` and `ClayTheme` still install
  Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- The API docs use plain Flutter words: background, text colour, surface, decoration, typeface.

## 4.0.0

Clay on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await clayLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** clay_ui depends on `ui_core` alone. Take `clay_ui: ^4.0.0`. Nothing clay_ui draws or does changes.
- **A typeface without its `capHeight` centres on Rubik's capitals.** ui_core 3.1 retires its table of known faces, so the theme no longer reads it: give the face's `capHeight` (`RawTypeface(family: 'Inter', capHeight: 0.727)`), or load it with `RawTypeface.fromAsset`, which reads it from the font file.
- **`clay_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:clay_ui/clay_parts.dart`. Nothing else it carried has a replacement. `clay_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **`ClayAppShell`, `ClayTab`, `ClayShellAction`, `ClayPresentation`, `ClayPreview` and `ClayInventory` are gone.** An app's navigation is `ClayScaffold`'s `destinations`; the preview and the component checklist have no replacement.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.1

- The current page takes a click, as its neighbours do.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.2

- Switching a running screen to or from Candy preserves its pill keys through the
  transition. Unbounded radii switch halfway while finite radii interpolate.

## 2.1.1

- Error outlines keep their danger colour at the app’s stroke width. Disabled outlines fade the app colour, and an outline that answers the state keeps its own colour.

## 2.1.0

- Every part honours its style, as Material's do; nested fills follow their group's corners.

## 2.0.0

- 2.0: make Clay yours; the look's signature, as options on the theme; words as widgets; field words as widgets;
  cells and items as widgets; nothing is held to a band; colours as given; tap targets on the theme; any outline;
  typeface, glyphs, motion and your own values on the theme; the theme's corner style reaches every face.

## 1.0.0

- `ClayApp`: Clay's own app widget; one scroll bar, Clay's; one palette and your own; icons are widgets; a frequent
  control never lags a finger; a typeface's cap height; a press settles within 150 ms; a part turned off still reads;
  lit and chosen rows keep their words at 4.5:1; `ClayColorPicker.onChanged` is nullable; a palette swatch.

## 0.7.0

- Requires ui_core 0.9.0; one import draws an app; `clay_parts.dart` and `clay_host.dart` follow semantic
  versioning.

## 0.6.5

- `ClayScreen`'s `footer` takes the page's width on a phone, as its docs said; a `ClayIconTile` given no `tint` is
  moulded in its palette's own pastel, `ClayColors.paletteTint` (new).

## 0.6.4

- The README names the date call the date fields write with, `RawWidgetsLocalizations.of(context).formatMediumDate`
  ("Oct 2, 2026").

## 0.6.3

- Requires ui_core 0.8.8; `clayLoadFonts` loads the Lucide icon font Clay's parts draw their glyphs from, as well as
  Rubik; `ClayTextField`'s doc says how a form resets a field with a controller; the README gives one list of
  localization delegates.

## 0.6.2

- Needs ui_core 0.8.7; a date field writes a chosen day in the app's locale, as Material's does (ui_core 0.8.6); a
  `ClaySwipeRow` in a `ClayGroup` stays on the group's slab; `ClaySelect`, `ClayDatePicker` and `ClayDateRangePicker`
  say their label once; the README's list section puts a `ClaySwipeRow` round each tile in the group.

## 0.6.1

- Needs ui_core 0.8.5; a part's own corners; every part with an outline of its own reads it.

## 0.6.0

- Needs ui_core 0.8.4; shapes an app can change, within Clay's laws (`ClayThemeData.shapeLimits`);
  `ClayScaffold.branches` gives each place its own stack of pages; the example is Shelf, a reading list you can copy;
  `ClayWell.radius` and `ClayMedia.radius` are nullable; palettes for an app's settings.

## 0.5.0

- Six palettes, each by day and by night; requires ui_core 0.7.1; `ClayTagInput`'s tags and `ClayBreadcrumb`'s
  places lay out in `RawChipGroup`; `fontFamilyFallback` on `ClayTextTheme.from` and every `ClayThemeData` factory;
  `clayContrast` is `RawPalette.contrastRatio`, with the same results.

## 0.4.2

- A press reads as a dent, as Clay's third law has it.

## 0.4.1

- At a large text size on a phone, parts keep their words whole and inside their shapes, following Material:
  avatars, badges, tags, tables and list tiles.

## 0.4.0

- Requires ui_core 0.6.0, whose parts that still began with `Design` take `Raw` names (`DesignStyleOf` is `RawStyleOf`, `DesignDialogRoute` is `RawModalDialogRoute`). Clay's code and docs say the new names. The old names stay through ui_core 0.6 as deprecated aliases, and `dart fix --apply` moves an app's code.

## 0.3.0

- Needs ui_core 0.5.1; `ClayHost` and `ClayPreview`; `ClayAppShell`, `ClayScaffold`, `ClayNavigationBar`,
  `ClayNavigationRail` and `ClaySidebar`; `ClayTextTheme.of` is `ClayTextTheme.from`; a field's help and error are
  read with the field; a phone's bottom sheet is cut at the screen's foot.

## 0.2.1

- Needs ui_core 0.4.1; `ClayCombobox` and `ClayTagInput` ring an option only after a key, as a select's list does;
  `ClayMenu` is as wide as its widest row, between 160 and 320, under its key; `ClayScaffold`'s body keeps its parts'
  semantics nodes apart; `ClayTable` and `ClayDataTable` never break a word inside a cell.

## 0.2.0

- On ui_core 0.4.0, on Flutter 3.47 or later as before; radio groups are Flutter's own; `ClayRadio` is a `RawRadio`;
  toggle buttons read as buttons; `ClayTooltip` is Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and
  `RawTooltipPlacement`.

## 0.1.1

- Charts in clay; every series weighs the same; an area lies under its line as a slab of pastel clay with rounded
  feet; progress rings.

## 0.1.0

- First release; the clay material; actions and choices; over a page; an app frame; keyboard and screen reader;
  large text and right to left; page transitions with the iOS swipe back.
