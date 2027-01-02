## 5.15.0

### Added

- `KeycapDevice` says which device the components are made for. With `desktop` keys and fields are 40 high and rows of
  a menu 36. With `mobile`, for a phone and a tablet, keys and fields are 48 high and rows of a menu 44. Set `device`
  on `KeycapApp`, on a `KeycapHost` or in `KeycapThemeData`. Without it the device decides, as before. With `mobile` a
  mouse gets the room of a finger too, for a till or a screen on a wall. A `density` still sets the sizes whatever the
  device is.
- `KeycapContents` lists the headings of a long page beside it, marks the one that is read and goes to any of them. On
  a phone a button above the page opens the list.
- `KeycapDatePicker`, `KeycapDateField`, `KeycapDateRangePicker` and `KeycapCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `KeycapTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them. Its button opens wheels.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `KeycapMeter` and `KeycapStepProgress` after the name, such as "Storage, 70%". It read
  the name alone.
- On a Mac a typed letter in an open menu or list of choices goes to the first item that starts with it, each time, as in
  the menus of macOS. It went on to the next.

## 5.14.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- The page of `KeycapPagination` that Enter opens keeps the focus. The focus stayed on its place in the row, which then
  showed another number.
- A `KeycapTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin", it
  showed the new ones.
- A screen reader hears the error of a `KeycapRadioGroup`, a `KeycapStepper` and a `KeycapDropZone` once as it comes,
  and stays in the field meanwhile. It needs ui_core 3.28.0.
- A screen reader hears the name of a `KeycapSideSheet` as it opens, and on a computer the keyboard focus goes into it.
  It needs ui_core 3.28.0.
- **A `KeycapNavigationRail` and a `KeycapSideNavigation` scroll in a low window, such as that of a phone held
  sideways.** The last destinations ran out of it, where nobody could reach them.
- On a phone held sideways they keep clear of the notch. It lay over the icons.
- A screen reader finds the words of an `error` widget once, with its field. It read them a second time under it.

## 5.13.0

### Added

- `RawButtonRole` comes with the package, so that a `RawButton` of your own can be a checkbox or a link for a screen
  reader.
- `RawMotionMode` and `RawMotionScope` come with the package, to move a component of your own by the `motion` of the
  theme.
- The skill `keycap-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `KeycapMentions` opens and closes with a movement, as that of a `KeycapSelect` does. It was there and
  gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- The mark of a `KeycapRefresh` grows with the pull and keeps its shape. As the pull began it was pressed flat.
- The card of a `KeycapTour` is gone with its dark ground. It stood there for a moment longer.
- The words of an action in a `KeycapSwipeActions` stay whole while the row slides away. They were broken letter by letter,
  and with large text also in an open row.
- A place of a navigation bar, a rail or a side list that is chosen with the keyboard no longer turns blue for a moment
  as its key comes up.
- A list, a menu, a popover or a calendar is gone as soon as it has moved back. It stood still for a moment and then
  vanished, so that it seemed stuck.
- A `KeycapTabBar` in a window under 600 wide reaches from edge to edge also where a word is too long for an equal share
  of it. It stopped short of the edge.
- The README's table names only components the package has. It also listed a floating action button.
- With `dialogFrom: null`, a drag beside a sheet of `showKeycapBottomSheet` or `showKeycapActionSheet` in a wide window
  doesn't move the sheet any more. It needs ui_core 3.26.0.

## 5.12.0

### Fixed

- A click takes the focus ring away from a radio button and from a segment, as from every other control. It stayed until
  the focus moved on.
- The list of a `KeycapCombobox` and of a `KeycapTagInput` opens and closes with a movement, as that of a `KeycapSelect`
  does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.11.0

### Added

- The package exports `RawTapTargets` now, the class for the size of a tap area that `RawTapTargetScope` takes, so you
  don't have to import ui_core for it.
- A finger or a mouse can push the key of a `KeycapSwitch` to the other side, also in a `KeycapSwitchListTile`. Letting
  go past the middle turns it, and so does a quick push. A tap turns it as before.
- `keycapSeriesInks` in `keycap_parts.dart` takes a `count`: the colours for so many series, no two of them alike.
- `KeycapListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text of Keycap in other words and keep all others in the user's language. Extend
  `KeycapLocalizations` with its new `forLocale` constructor. For a text of ui_core, such as "Cancel", do the same with
  `DefaultRawWidgetsLocalizations`, which comes with this package. Before, all others became English. It needs ui_core
  3.24.0.

### Changed

- All texts of Keycap are now in the 30 languages of ui_core, such as "Choose a file" and "Select row". Some of them
  were in English in every language. An app needs nothing but `RawWidgetsLocalizations.delegates`, and texts you give
  yourself still come first. It needs ui_core 3.24.0.
- Escape in a `KeycapSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close a
  dialog for instance. It needs ui_core 3.24.0.
- On a closed `KeycapSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that starts
  with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `KeycapSlider` or `KeycapRangeSlider` puts it back where the drag began. It needs ui_core
  3.24.0.
- Tab reaches a `KeycapNavigationBar`, a `KeycapNavigationRail` and a `KeycapSideNavigation` once, at the selected
  destination, the arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their
  position, as in a `KeycapScaffold`. It needs ui_core 3.24.0.

### Deprecated

- `KeycapMetrics.fieldRadius` and `panelRadius`. No component uses them: a field has the small corner of the theme,
  dialogs, sheets and menus have the medium one. They go in 6.0.

### Fixed

- With a mouse the text in an empty `KeycapTagInput` starts where that in a `KeycapTextField` does. It was 2 px
  further in.
- The options in the list of a `KeycapSelect` start where the text on its key does. They were up to 2 px beside it.
- In a select, letters typed quickly spell the start of an option.
- In a `KeycapToolbar` the keyboard reaches the button after a search field, a slider or a segmented control: Tab goes
  on to it. Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- In a browser a screen reader hears progress bars and rings as progress bars, with the value. They were plain text
  there. On a phone nothing changes.
- A `KeycapTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the mouse
  is on it. In a column of buttons it kept the next one from its first click and its own tooltip. It needs ui_core
  3.24.0.
- A spinner, a progress bar without a value and a skeleton rest while they are out of sight, which saves battery:
  scrolled away, in a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says whether a `KeycapMenu` or a `KeycapPopover` is open, on the button that opens it.
- A screen reader says whether the calendar of a `KeycapDateTimePicker` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- In a browser the first menu and the first sheet open with a shorter pause. They look the same.

## 5.10.0

### Added

- `RawStatGroup`: put it round `KeycapStat`s that are beside each other, and their numbers have the same size.
- The skill `keycap-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a dial.
- The package exports `RawBranchBackBehavior`, `RawCorner`, `RawCornerScale`, `RawShapeScheme`, `RawTapTargetScope` and
  `RawToastController` now, so you don't have to import ui_core for them.
- `KeycapPanel.extendBelow`: for a panel of your own at the bottom of the screen, so that no edge shows there.

### Changed

- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.
- In a browser, pages scroll more smoothly on a phone, also with continuous or cut corners or the matte grain of
  `KeycapFinish.pbt`, and the first visit to an app has shorter pauses. This doesn't change how your app looks, only the
  grains are in other places.

### Fixed

- The space between the steps of a `KeycapBreadcrumb` is even now, also beside a short one.
- The row that you type in was 2 px further from the other rows of a `KeycapTagInput`. Now all have the same space
  between them.
- In a `KeycapTimePicker` AM and PM touched each other and were higher than the wheels. Now there is a space between
  them, and they end where the wheels do. The keys of a `KeycapSegmentedButton` on a card or a sheet have a space
  between them too.
- A press on the arrow of a `KeycapCombobox` opens its list. It did nothing.
- A `KeycapIconButton` or a `KeycapButton` in a `KeycapTextField` filled the field from edge to edge, with a larger
  space after it. Now it has 4 px above, below and after it.
- At 200 % text size a `KeycapDatePicker`, a `KeycapTimePicker` and a `KeycapTagInput` are as high as a
  `KeycapTextField`, 72 on a touch screen. They were 68 to 84.
- At 200 % text size a `KeycapStepper` cut off a number with four digits. Now it gets wider if its number needs it.
- At a large text size a `KeycapDateRangePicker` shows its whole range, on a second line where it needs one. The last
  date was cut off.

## 5.9.1

### Fixed

- With several lines in a `KeycapTextField` the `trailing` keeps to the last one, and the words stand in the middle of
  the field. The `trailing` stayed on the first.
- The list of a `KeycapCombobox` and a `KeycapTagInput` is as far from its field as a `KeycapSelect`'s, below it and
  above. It was 6 closer and touched the field from below.
- The value in the list of a `KeycapCombobox` is marked as in a `KeycapSelect`'s: lit only once the pointer or an arrow
  key is on it. The list of a `KeycapSelect` with `well` has its words under the field's; they were 4 further in.
- The arrow of a `KeycapSelect` turns up while its list is open, as a `KeycapCombobox`'s does. With less motion both are
  there at once.
- A `KeycapAvatar` and a `KeycapAvatarGroup` are no rounder than the theme's wells, a `KeycapBadge` no rounder than its
  small keys and a `KeycapPaletteSwatch` no rounder than its keys. In a squarer theme they kept Keycap's corners.
- The light round a key, a field or a chart with the focus reaches as far out at the corners as along the sides, and is
  square round a square one. Round a part with a `shape` of its own it was closer at the corners.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.

## 5.9.0

### Fixed

- A long label on a `KeycapButton` takes a second line before it is cut, and a third in large text, and the key grows
  with it. At 200 % text it ended in an ellipsis after one line. A label that fits looks the same.
- The labels under a line, an area and a bar chart stand apart to the end. The last one is held inside the chart, and it
  could touch the one before it.
- On a phone the key in a `KeycapScreen`'s footer is as wide as the page, as the keys in a sheet's footer are. It was as
  wide as its words, in the middle.
- A screen reader hears the entry and the button of a sized `KeycapTextField` apart. It heard them as one.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- With less motion a page is there, and gone, within 100 ms. With an iPhone's Reduce Motion it faded for as long as it
  otherwise moves, 300 ms.
- The thin light of `KeycapGlow.seam` takes a phone less time to draw. It was so slightly blurred that Flutter's renderer
  took the long way for it, anew for every frame and key. It looks the same.

## 5.8.0

### Added

- How much of a key shows is a setting, `KeycapStrength`: `full` as before, `half` or `low`. Set it for the whole app
  (`KeycapThemeData.strength`), for one kind of key (`KeycapButton.styleFrom(strength:)` in its component theme) or for
  one key. `halfDepth` says how deep a half key is.
- `KeycapKeyLine` gives keys side by side one strength, height and line. Dialogs, sheets, banners and bars do it by
  themselves.
- `tray` on `KeycapSegmentedButton` and `KeycapTabBar`, or `KeycapThemeData.tabTray` for all: the choices lie in one
  tray, the chosen one a key.
- `well` on `KeycapSelect`, `KeycapDatePicker`, `KeycapDateRangePicker` and `KeycapTimePicker`: they look like the
  form's text fields.
- `KeycapBacklight.mainOnly` lights only the main action and what is chosen. `KeycapThemeData.sockets` set to false lays
  the keys on a card without a socket round them.
- A skill for coding agents, `keycap-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Keycap, and a checklist. `dart run skills@ get --skill keycap-ui-screens` puts it in your app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showKeycapSheet`, `showKeycapBottomSheet` and `showKeycapActionSheet` sets the width; null keeps them at the foot
  of every window.
- A `KeycapScreen` stands in the middle of a wide window, with its bar and its footer. It stood at the start.
  `alignment` stands it elsewhere: `AlignmentDirectional.topStart` where it was.
- A key's shadow falls away from the light and gets shorter as the key goes down, as a real one's does.
- A theme that prints the words of its keys in a corner does so on every key with words, a select's and a tab's too.

### Fixed

- A screen reader hears the number of a `KeycapStepper` once, with its name. It heard it twice, and in a browser a
  number typed into an emptied one was lost.
- Menus, selects, popovers, sheets and dialogs have the corners of the theme's cards. They had their own, whatever the
  theme said.
- The colour of `KeycapSlideToConfirm` reaches round its key, and fills the whole track at the end. Where the key goes is
  a hollow, without the cross that looked like a plus.
- The image viewer's words and buttons stand on the case. Over a picture made larger they could not be read.
- A title of two lines in a bar has its middle on the bar's keys, and the names in a bar at the foot are on one line.
- A `KeycapScreen` that comes back as far down as it was left, on the page of a tab for example, has the line under its
  bar from the first frame. It came one frame late.
- New `colors` in `KeycapThemeData.copyWith` change the text's colours alone. The sizes and weights you had set in the
  `textTheme` went back to Keycap's own.
- `package:keycap_ui/keycap_ui.dart` exports ui_core's `RawButton`, `RawCarouselController`, `RawCornerStyle`,
  `RawDensity`, `RawForm`, `RawGlyph`, `RawGlyphs`, `RawMotion`, `RawRadioGroupTraversal`, `RawStyle`, `RawStyleOf`,
  `RawTextField`, `RawThemeExtension`, `RawThemeExtensions`, `RawTypeface` and `RawWidgetsLocalizations`, which the
  README and the docs tell a page to use. It had to import ui_core for them.
- An iPhone's Reduce Motion reaches the page change, the spinner and the progress bar. They moved on; only Android's
  setting and the web's reached them.

## 5.7.0

### Added

- `namedRanges` on `KeycapCalendar` and `KeycapDateRangePicker`: ranges to choose by their names, "Last 7 days" or
  "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days chosen is marked.
  They stand beside the calendar, and on a phone in a row over it.
- `KeycapChip.focusNode`.
- `KeycapMenu.align` and `KeycapPopover.align`: at the end of a page they can
  end where their button does. They always began with it, and ran on past the page's edge.

### Fixed

- The band behind a range of days is one piece in each week. On many phones a fine seam showed between two days.
- Months side by side share one pair of arrows, back over the first and on over the last. Each had its own, the second
  always dead.
- A screen reader hears a control's name once where its `KeycapTooltip` says the same. On the web it heard it twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `KeycapTagInput` shows its whole hint. It was cut after a few letters.
- The words of `KeycapSlideToConfirm` and `KeycapHoldToConfirm` stand exactly where a button's do. They were a
  fraction of a pixel off.
- A `KeycapTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and gone, at
  once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action.
- `KeycapMenu`, `KeycapContextMenu`, `KeycapMenuBar` and `KeycapCommandPalette` draw what is before the words of an entry:
  `leading` of a `RawMenuEntry` or a `RawCommand`, such as an icon. They left it out.
- The keys of a `KeycapDatePicker` and a `KeycapTimePicker` are as high as the other controls in the compact density, a
  desktop's. They were 2 higher.
- On the web a page of cards, wells and keys scrolls without a picture drawn for each of them in every frame.
- The keys of a `KeycapTabBar` keep their places as another is held down. Its heavier legend made it wider.
- A long `KeycapTextField` hint ends in an ellipsis inside its well. In a field that grows with its text it ran on below.
- The names of a `KeycapNavigationBar`, a `KeycapNavigationRail` and a `KeycapScaffold`'s places are one size. Where one
  was too long for its key, it alone was set smaller.

## 5.6.0

### Added

- `KeycapSlideToConfirm` and `KeycapHoldToConfirm`, for a step that should not happen by accident. `onConfirm` may take
  its time and may fail: the part shows both.
- `KeycapMentions` round a text field: people after @, commands after /, each one piece of the text.
- `KeycapThumbnail` and `showKeycapImageViewer`: a picture opens out of its small one. Page to the next, zoom in, or
  pull it away to close it.
- `KeycapBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `KeycapThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `KeycapTextField.suggestion`: how the text could go on, quieter than what is typed.
- `KeycapDataTable.detailBuilder`: rows that open to show more under them.
- `KeycapMeter.parts`: a meter of several parts, each in a colour of its own, picked by a pointer, a tap or the arrow
  keys.

### Changed

- The third series of a bar or donut chart is a paler grey: in light mode it looked like the black key beside it.

### Fixed

- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `KeycapPageRoute` goes back under a finger wherever `RawPlatformScope` says that the app stands on an iPhone, as in
  a preview. It asked the device alone.
- A `showKeycapActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen, with
  Cancel out of reach.

## 5.5.0

### Added

- Eight small parts for chats, agents and whatever else changes as it is read: `KeycapSwap` (a word or an icon changes
  where it stands), `KeycapAnimatedRows` (rows come, go and move over), `KeycapCounter` (a number moves to its new value
  digit by digit), `KeycapArrivingText` (text that arrives in pieces, without moving what is already there),
  `KeycapFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a way back),
  `KeycapWorkMark` (waiting, working, needs you, paused, done, failed), `KeycapCodeBlock` (lines with numbers,
  additions, removals and copying) and `KeycapSoundBars` (a recording drawn as bars, to move through or as it is made).
  Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in the app's language
  and a slot in the theme.
- `KeycapTimelineEntry.mark` puts a mark of your own, such as a `KeycapWorkMark`, on the line.
  `KeycapHoverCard.controller` opens the card from a press as well, where there is no pointer.
- The package includes Sono, a fixed-width typeface, for `KeycapCodeBlock`. On the web, Flutter has none of its own.
  Your app's own still wins, in the theme or on the block.

### Fixed

- Under `KeycapApp` a scroll view's bar on a desktop is drawn in the theme's ink, and a list's end stretches on Android:
  Flutter's pale grey bar was lost on a light case.
- A link in a sentence no longer makes its line taller: it took the height of its touch target. With larger text it
  grows as much as the words around it, not twice as much.
- The faces of a `KeycapAvatarGroup` overlap less where one would cover its neighbour's initials, at any text size.
  The count at its end reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.
- In a `KeycapStepProgress` with its names under the keys, every name stands in the middle under its key, the first
  and the last too.

## 5.4.1

- The on-screen keyboard no longer covers part of a side sheet or the command palette. Where the window is too short, as
  on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog, a sheet or a side
  sheet scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- An app's own fonts work inside Keycap: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a `Text`, a
  part's `textStyle` or a part's theme. They were looked for in `keycap_ui` and drawn in another font.
- `KeycapSkeleton` without a `width` fills the width it is given (160 in a `Row`, which gives it none). It drew nothing
  in a `Column` that lines its children up at the start, and in a `Row`. `KeycapSkeleton.lines` failed with an error in
  a `Row`.
- `KeycapDivider` shows in a `Column` that lines its children up at the start. It drew nothing.
- A chosen list row shows the keyboard's light. Its shade covered it, so the focus could not be seen. The light takes
  the row's own shape: square corners on a row that stands alone.

## 5.4.0

### Added

- `KeycapThemeData.wellDepth`: how deep the wells are cut (a card's, a field's, a slider's slot, the socket round a key on
  a card), in logical pixels. 2 by default, as before; at 0 only the floor and its edge are left.

### Fixed

- `KeycapListTile.trailingText` stands under the title, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter one at a large text size. The value ran off the row, and the title was
  gone. A row with room for both looks as it did. Asks for ui_core ^3.12.0.

## 5.3.2

- A page takes far less graphics memory in a web build without WebAssembly, and on a phone it scrolls more smoothly. The
  shade inside a key's dish is drawn another way and looks the same.

## 5.3.1

- A screen reader hears `KeycapInputGroup`'s name before the words of its add-ons. A labelled group read its unit first
  ("h, Budget").
- `KeycapTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `KeycapSearchField` is one text node, its entry's. The node round the field and its clear key said it was a text field
  too: a second one, unnamed, which on the web was a disabled input over the field.
- `KeycapMessageBubble` sets its sender's name on the bubble's edge, as the time under the run, rather than 12 in.
- `KeycapDateField`: a day in a form's well. It takes the text field's well, height and words' start and shows the day
  as `KeycapDatePicker` writes it with a calendar glyph at the end. A press opens the same calendar (a sheet on a
  phone). Among text fields it stands as one of them, where the picker's raised key stood out.
- `KeycapPageDots`: a page not showing is a well with a floor in the quiet ink's tone, at least 3:1 on the case and on a
  panel, day and night. The well's own shades vanished there (1.2:1 by night on a dialog, 2:1 by day).
- `KeycapSideNavigation`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the
  bar's title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding,
  out of line with the title.
- `KeycapMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.
- `KeycapSwitchListTile` is one Tab stop: the row, which a screen reader hears as the switch. The switch at its end took
  the focus as a second stop that said nothing.

## 5.2.2

- `KeycapTimeline`: an entry's time stands at the end of its title's line while the title keeps room there for its
  longest word, and goes under the title when it doesn't (a time in words, Arabic at twice the text). It stood beside
  the title at its own width and ran up to 50 px past the entry. A title that wraps beside the time keeps 8 px from it.

## 5.2.1

- Legends and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and
  Greek capitals drop their accents. `keycapCaps` takes an optional `locale` for it (a Text's own locale first). A
  screen reader hears the words as written. Asks for ui_core ^3.7.0.
- `KeycapLocalizations`: Keycap's own words an app gives in its language: a timeline's states, a drop zone's key and a
  data table row's box (`doneLabel`, `underWayLabel`, `toComeLabel`, `chooseFileLabel`, `selectRowLabel`). An app's
  words name a row's box in its language even with no row label.
- `keycapLoadFonts`: a font file that can't be loaded is reported to `FlutterError` by name and the family's other files
  still load; it was dropped in silence, the family's others with it.
- A `KeycapSplitButton`'s menu is as wide as its widest row asks (200 to 320 px). It spread to the window's width.

## 5.2.0

- Keyboard focus is the backlight on every part, with no ring or border: light spills from under a key's foot, faint all round and full
  along its front, so it never closes into a line; a well is lit the same way; a row, a cell or a day with no cap of its own is lit through the floor;
  a link, a text key or a crumb is lit under its words. The light is the colourway's `focus` hue at a lamp's tone, in light
  mode as in dark (`keycapFocusLight`); a key in a socket fills its socket with it, and a key with no cap of its own (a place not
  chosen) is lit through its floor.
- An error no longer draws a red rim. A field's well stays a well: its message, its icon and a lamp glowing behind the
  icon say it. A key in error (a select, a checkbox, a radio, a date field's key) is in danger-tinted plastic.
- A key on a `KeycapCard`, a dialog or a sheet sits in a socket cut into it instead of standing on top of it. New
  `KeycapGroundScope` and `KeycapGround` say what the parts under them stand on; `KeycapWell` and `KeycapPanel` set
  it, and an app's own surface can. With no scope a part is on the plate, as before. `KeycapCap` and
  `AnimatedKeycapCap` take `seated` (true); false keeps a cap that rides a track (a thumb) out of a socket.
- `KeycapWell.borderColor` is now the light under the well's foot, not a line inside its rim.
- Deprecated `KeycapMetrics.focusWidth` and `KeycapMetrics.focusGap`: keyboard focus draws no band. Use `KeycapLit`
  or `keycapFocusLight`. They go in 6.0.0.
- New `KeycapAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `KeycapDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader hears
  its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `KeycapFieldset` and `KeycapCheckboxGroup<T>`: controls that answer one question share one legend, one note and
  one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- `KeycapToolbar` is one Tab stop, built on ui_core's `RawToolbar`: Tab lands on the control used last and the next
  Tab leaves, Left and Right (mirrored right to left) move between the controls, Home and End go to the ends. Before,
  Tab stopped on every control.
- `KeycapToolbar` takes `overflowBuilder`, which folds the keys that do not fit into a More key. Without it, a narrow
  toolbar's row of keys scrolls sideways instead of overflowing.
- New `KeycapStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
- `KeycapStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `KeycapMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `KeycapGauge`: a reading on an arc of small keys, lit in the reading's cap up to the reading, the figure in the
  middle. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do, and `valueFormat` writes the
  reading and the scale's ends with their unit (else a whole percentage of the scale). A screen reader hears one node:
  `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `KeycapHeatmap`: a grid of values as small keys in the chart's well, moulded in four steps from the well to the
  accent; the picked cell lit from under by the backlight. A mouse shows the cell under it, a tap holds one, a finger
  scrubs along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends (with
  Control or Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about the
  data, or the picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own cell.
  Built on ui_core's `RawHeatmap`.
- New `KeycapScatterChart`: points against two scales in the chart's well, a key per point; the picked one lit from
  under by the backlight. Each series has its own mark as well as its own ink. A mouse shows the nearest point, a tap
  holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series' points and Up and Down move
  between series. A screen reader hears `semanticLabel` and a sentence about the data, or the picked point, and Show
  data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `KeycapRulerPicker`: a value picked on a ruler in the chart's well, ticks in the legend ink, the value over the
  scale and a slim key in the accent's cap over the middle. A drag moves the scale and a fling coasts onto a step. It is
  one Tab stop: the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go
  to the ends, and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `KeycapDialPicker`: a value picked round a ring of small keys, as `KeycapGauge` reads one, the keys lit in the
  accent's cap up to the value and a round key at the value. A press or a drag points it at the pointer; the arrows,
  Page Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's `RawDialPicker`.
- Keyboard focus on a heatmap, scatter chart, ruler picker or dial picker is Keycap's backlight: light spills from
  under the well's foot, and the ruler's key or the dial's round key is lit in it, with no line round the well. A
  heatmap's picked cell is lit from under in the gap round it, with no ring.
- New `KeycapDateTimePicker`: a day and a time typed in one well, a small calendar key at its end that lays the month
  and the time over the keyboard (in a sheet on a phone). Each figure is a stop the arrows step and digits type; OK
  sets the day and the time at once, Cancel or Escape leaves the value as it was. Built on ui_core's
  `RawDateTimeField` and `RawDateTimePicker`. Where the day and the time do not fit on one line (large text, a narrow
  phone), the time goes under the day, and a day wider than the field breaks after a separator.
- New `KeycapTour` and `KeycapTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is a keycap panel, its buttons keys (Next the
  accent key). Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when
  the tour ends; a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and
  nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is
  exported with the parts.
- `KeycapContextMenu` takes `mergeSemantics`: what it holds and its Show menu are heard as one node, for a child that
  is one thing (a message, a file's tile); a `KeycapMessageBubble` in one reads as one sentence with Show menu as its
  action. `regionLabel` names the region a child of several parts stands in.
- `KeycapScatterChart` and `KeycapHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- A long series name takes a second line in every chart's key (it ran past the chart), and at large text the names
  along a chart's foot stand clear of its lowest value.
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `KeycapHeatmap`: the well round the grid ends at the chart's own edge, where it reached 8 px past it.
- `KeycapRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `KeycapGauge` and a `KeycapDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis, and the two ends of the scale are written at one size.
- A `KeycapTag` label wider than its line ends in an ellipsis; it ran past the edge.
- `KeycapRulerPicker`'s well is drawn inside its own box.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `KeycapToolbar` longer than its room scrolls with no scrollbar over its keys.
- A `KeycapTabBar` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower; it
  opened on the first tabs, the chosen one out of sight.
- Buttons, toggle groups, steppers, text fields, input groups, comboboxes, tag inputs and the date and time fields
  grow with the reader's text. They kept close to their own height while the text doubled, so at 200% a tall letter
  lost its top or its tail, and an Arabic one the dots that tell it from another. Each takes the room its line gains,
  so the controls of a row stay one height, and at the normal text size each is as tall as it was.
- Each step of a `KeycapTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `KeycapRulerPicker` ends a little above its numbers at every text size; it all but touched the number
  it picked.

## 5.1.0

- By night an open list's highlighted row (a menu, a select, a combobox, an action sheet, the command palette) stands
  on a plate a step lighter than the panel. Before, it was 6 levels off the panel and hover, focus and press were hard
  to see. A shortcut at the row's end keeps 4.5:1 on it.
- By night the edge round a key, a well and a panel is lighter (`KeycapColors.dark.edge` is a third of white), so a
  checkbox, a switch's slot and a field stand 3:1 from the case, as Material's outlines do. They were under 2.2:1.
- `KeycapCheckbox` and `KeycapRadio` take `isError`; `KeycapRadioGroup`, `KeycapStepper` and `KeycapDropZone` take `errorText`, written
  under them as a `KeycapField` writes it. In error the key's or the well's edge, and its focus ring, take the danger
  text colour, and a screen reader hears the part as invalid.
- A `KeycapField` in error now marks the part inside it: a checkbox, a radio, a stepper, a text field, an input group, a
  code field, a select, a date picker, a combobox, a drop zone and a tag field each show the error on their own edge and are heard as
  invalid. Before, only the message under them showed it.

## 5.0.2

- A row on a page darkens further while it is held, so the press reads at a glance (`KeycapColors.pagePressed` is a
  shade deeper in both colourways).
- By night a held row off a page (in a well, or straight on the case) takes the page's pressed shade; its own was
  too near the case to see.
- A calendar's day sinks a small well under its figure while it is held; before, only its figure dimmed.
- The README says plainly that keys show no hover (a key is pressed or it is not) and that the hand cursor is what
  answers a pointer.
- A reorderable row's grip shows the keyboard's focus: the focus band round it, as round a key. Tab reached the
  grip before and nothing showed.

## 5.0.1

- A pressable list tile keeps a control at its end (a checkbox, a menu button) a node of its own, which a screen
  reader reaches apart from the row, as Material's `ListTile` does; the row's words still name the row. A switch row is
  still one node with its switch.

## 5.0.0

Keycap stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on keycap_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `keycap_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** keycap_ui depends on ui_core and lucide_icons_flutter alone. An app that uses
  Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`KeycapApp` and `KeycapTheme` no longer install Material's and Cupertino's words.** Keycap's parts need none.
  An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  KeycapApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const NotesPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `KeycapColors`: `ground`, `ink`, `inkMuted`, `inkDisabled`, `accentInk`, `dangerInk` and `inkOutside`
    (`background`, `text`, `textMuted`, `textDisabled`, `accentText`, `dangerText` and `textOutsideMonth`);
    `ground:` on `KeycapColors.from`, `KeycapThemeData.from` and `keycapStateSide` (`background:`). The
    `KeycapColors` constructor takes `background`, `text`, `textMuted`, `textDisabled`, `accentText` and
    `dangerText` as required, as 4.1 asserted one of each pair.
  - `KeycapFace` (`KeycapCapDecoration`, now the class itself), and `face:` on `KeycapCap` and
    `AnimatedKeycapCap` (`decoration:`, now required).
  - `KeycapWell`'s `floor`, `rim`, `rimWidth` and `rimStyle` (`backgroundColor`, `borderColor`, `borderWidth`
    and `outlineStyle`).
  - `KeycapMenuRow.lit` (`highlighted`), `words` on `KeycapSelectItem` and `KeycapDestination` (`labelText`),
    `KeycapTone.inkIn` (`colorIn`) and `KeycapRadioFace` (`KeycapRadioBuilder`).
  - In `keycap_parts.dart`: `keycapKeyFace`, `keycapFaceSize`, `keycapWordsOf` and `keycapWords`
    (`keycapKeyDecoration`, `keycapControlSize`, `keycapTextOf` and `keycapText`).

### Also in 5.0.0

- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names and plain docs. Nothing breaks: every old name still works, marked deprecated, and `dart fix --apply`
moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `KeycapColors`: `ground` is `background`; `ink`, `inkMuted`, `inkDisabled`, `accentInk`, `dangerInk` and
    `inkOutside` are `text`, `textMuted`, `textDisabled`, `accentText`, `dangerText` and `textOutsideMonth`.
    `ground:` is `background:` on `KeycapColors.from`, `KeycapThemeData.from` and `keycapStateSide`.
  - `KeycapFace` is `KeycapCapDecoration`, and `face:` is `decoration:` on `KeycapCap` and `AnimatedKeycapCap`.
  - `KeycapWell`'s `floor`, `rim`, `rimWidth` and `rimStyle` are `backgroundColor`, `borderColor`, `borderWidth` and
    `outlineStyle`.
  - `KeycapMenuRow.lit` is `highlighted`; `words` is `labelText` on `KeycapSelectItem` and `KeycapDestination`;
    `KeycapTone.inkIn` is `colorIn`; `KeycapRadioFace` is `KeycapRadioBuilder`.
  - The helpers `keycapKeyFace`, `keycapFaceSize`, `keycapWordsOf` and `keycapWords` are `keycapKeyDecoration`,
    `keycapControlSize`, `keycapTextOf` and `keycapText`.
- The API docs use plain Flutter words: background, text colour, border, decoration, highlighted, light and dark mode.
- **Text fields on ui_core.** `KeycapTextField` and every Keycap part that takes typing are ui_core's `RawTextField`,
  with Keycap's own copy and paste menu (`KeycapTextContextMenu`: menu rows on a keycap plastic panel, one line on a
  phone, a list on a desktop), selection handles (`KeycapTextSelectionControls`: a small accent key on a stem) and
  lens (`KeycapTextMagnifier`), light and dark. The text, the caret and the well are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Keycap.** `KeycapTheme` no longer puts a Material `Theme` under its parts: the menu's words, and a
  date range field's placeholder in a language other than English, come from ui_core's `RawWidgetsLocalizations`.
  Keycap's own routes (`KeycapApp`, `KeycapPageRoute`) change pages as before; an app on `MaterialApp` whose
  `MaterialPageRoute`s should too gives its `ThemeData` a `PageTransitionsTheme(builders: keycapPageTransitions)`.
- **`KeycapApp` and `KeycapTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app gives
  none, they give an app's own Material or Cupertino widgets Material's and Cupertino's English words. 5.0 stops giving
  them: an app that uses Material or Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** keycap_ui depends on ui_core ^3.2.0 and lucide_icons_flutter, and on
  material_ui and cupertino_ui only for the words `KeycapApp` and `KeycapTheme` give.

## 4.0.0

Keycap on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await keycapLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** keycap_ui depends on `ui_core` alone. Take `keycap_ui: ^4.0.0`. Nothing keycap_ui draws or does changes.
- **`keycap_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:keycap_ui/keycap_parts.dart`. Nothing else it carried has a replacement. `keycap_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **Pictures from an `ImageProvider` only.** `KeycapAvatar(slotId:)` and `KeycapMedia(slotId:)` are gone, and the media slot (`MediaSlotImage`) with them: give `image:` an `AssetImage` or a `NetworkImage`. With none, an avatar prints the initials and a picture shows its `placeholder`.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- Errors keep their red outline at the app’s stroke width. Disabled keys and wells fade the app’s outline, and a state-specific side or edge can supply its own colour.

## 2.1.1

- Fields and tooltips take their size.

## 2.1.0

- Every part honours its style; choices at an app's size; nested fills run concentric; helpers for an app's own
  parts; presets with range.

## 2.0.0

- 2.0: make Keycap yours; the look's signature, as options on the theme; a style reaches the cap; words as widgets;
  a style for every part; nothing is held to a band or moved to meet a ratio; pictures of your own; six presets as
  code; a metal ring is metal; requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).

## 1.0.0

- One colourway in the package, and yours; a face's fallbacks; a colourway swatch; toasts stay long enough to read;
  a press settles within 150 ms; a tree's rows are a finger's target; a dialog's words scroll; a scroll area shows one
  bar; the text input types come with the main library; figures in the reader's digits.

## 0.7.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a select or a date picker in a labelled `KeycapField` is
  heard once; a warning tag is told from a tag with no tone.

## 0.6.3

- Requires ui_core 0.8.8 (ui_core_test 0.6.3 for the checks); `KeycapTextField`'s doc says what `reset()` does with
  a controller.

## 0.6.2

- `KeycapTooltip` opens no tooltip over a key whose menu or popover is open, so Escape closes the menu.

## 0.6.1

- Requires ui_core 0.8.5 (ui_core_test 0.6.2 for the checks); `KeycapSwitch`, `KeycapCheckbox` and `KeycapRadio`
  keep their own size in any parent, as Material's do; `KeycapColors.info`, a note's ink, stays apart from the
  accent's words in every colourway; a part's corners stay fixed.

## 0.6.0

- Requires ui_core 0.8.2; `KeycapScaffold` stands on ui_core's `RawAdaptiveShell` at every width;
  `KeycapColors.info`, the information tone, and `KeycapTone.inkIn`; `KeycapTextField` takes `validator`, `onSaved`
  and `autovalidateMode`, as `TextFormField` does; a date, range or time field reads its label once.

## 0.5.0

- Six colourways, each by day and by night; requires ui_core 0.7.1; `KeycapTagInput`'s tags and `KeycapBreadcrumb`'s
  places lay out in `RawChipGroup`; `KeycapThemeData.from` and `KeycapColors.from` work out their colours with
  ui_core's `RawPalette` (`RawAccentRule.named`).

## 0.4.3

- `KeycapTimePicker`'s wheels keep hours before minutes right to left too, as Material's time picker does.

## 0.4.2

- Requires ui_core 0.6.1.

## 0.4.1

- A toast stands above `KeycapScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons, and as it already stands above `KeycapScaffold`'s tab bar. It stood over the page's keys.

## 0.4.0

- Requires ui_core 0.6.0; `KeycapLegendKey`'s value reads at 4.5:1 on its key by night too (4.8:1; it was 4.4:1).

## 0.3.0

- Needs ui_core 0.5.1; `KeycapScaffold`, `KeycapNavigationBar`, `KeycapNavigationRail` and `KeycapSideNavigation`;
  `KeycapListTile`, `KeycapSheetAction` and `KeycapMenuRow`.

## 0.2.1

- Needs ui_core 0.4.1; `KeycapMenu`, `KeycapContextMenu` and `KeycapMenuBar` print an entry marked
  `RawMenuEntry.isDestructiveAction` in the danger ink; charts and `KeycapMeter` write their figures in the reader's
  digits (Arabic-Indic in Arabic); `KeycapCalendar` numbers its days in the reader's digits too.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47; `KeycapTooltip` is Flutter's `RawTooltip`, with ui_core's
  `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.1.0

- First release; dates and values; lists and layout; overlays and feedback; ready for the world; requires ui_core
  0.3.4.
