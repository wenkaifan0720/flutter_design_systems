## 5.15.0

### Fixed

- `flutter build web` no longer stops in some apps with "The compiler crashed: RangeError".

## 5.14.0

### Added

- `PolariscopeContents` lists the headings of a long page beside it, marks the one that is read and goes to any of
  them. On a phone a button above the page opens the list.
- `PolariscopeDatePicker`, `PolariscopeDateRangePicker` and `PolariscopeCalendar` take whole weeks, months, quarters or years with
  `unit`, such as the month of an invoice or the week of a timesheet. `firstWeekday` sets the first day of the week, and
  `showWeekNumbers` shows the number of each week.
- `PolariscopeTimeRangePicker` is a field to type a start and an end, such as opening hours, also over midnight. It shows the
  length beside them.
- `RawCalendarUnit` and `RawTimeRange` come with the package. All of this needs ui_core 3.29.0.

### Changed

- A press on the month's name over a calendar leads to the months, and one on the year to the years.

### Fixed

- On a Mac, VoiceOver reads the value of `PolariscopeStepProgress` after the name, such as "Payment, done". It read the name
  alone.

## 5.13.0

### Added

- `RawSliverList` and `RawListController` come with the package: a long list that goes to a row by its index, opens at one and knows
  which rows are in sight. They need ui_core 3.28.0.

### Changed

- Menus, lists, popovers, tooltips, dialogs, the command palette and toasts come on and go out like the light between
  two filters that turn. They were there and gone at once.
- Charts, gauges, rulers and dials write a negative number with a real minus sign, "−5" and not "-5".

### Fixed

- In a `PolariscopeNavigationBar`, a `PolariscopeNavigationRail` and a `PolariscopeSegmentedButton` a name becomes light
  when the dark background is under it, as in a `PolariscopeTabBar`. It became light at once, and for a moment you
  couldn't read it on the light plate.
- The line round a `PolariscopeSwitch` fades as you turn it. It was gone in the first picture and back in the last.
- A `PolariscopeTooltip` keeps its words while it goes away. After a press that changed them, as from "Pin" to "Unpin",
  it showed the new ones.
- On a phone held sideways a `PolariscopeNavigationRail` keeps clear of the notch. It lay over the icons.

## 5.12.1

### Fixed

- On Windows an app stood still for up to 25 seconds before the plastic came, while Direct3D, through which Flutter draws
  there, compiled its shader. The shader is written anew for it. The plastic looks the same as before, pixel for pixel.

## 5.12.0

### Added

- `RawButton` comes with the package, and `RawButtonRole`: a press area that draws nothing, for a control of your own.
  It works with a finger, a mouse, the keyboard and a screen reader, and gives its builder the states to draw.
- The skill `polariscope-ui-screens` has a page on making a component of your own, with a whole example.

### Fixed

- The list of a `PolariscopeMentions` opens and closes with a movement, as that of a `PolariscopeSelect` does. It was
  there and gone at once.
- Escape while you drag a dial, a colour or the divider between two panes puts it back where the drag began. In a dialog it closed the
  dialog, and the value stayed where the pointer was.
- Enter goes through a `PolariscopeTour` from step to step: the focus stays on Next. It was lost after the first step.
- Two toasts stand apart, and the first makes room for the second with a movement. They touched, and the first one
  jumped.
- With `dialogFrom: null`, a press beside a sheet of `showPolariscopeBottomSheet` or `showPolariscopeActionSheet` in a
  wide window closes it. It did nothing, and a drag there moved the sheet. It needs ui_core 3.26.0.
- On the web the rows of a `PolariscopeCombobox` or a `PolariscopeTagInput` keep their look to the end as the list closes. Their shaders were disposed
  before. It needs ui_core 3.26.0.

## 5.11.0

### Added

- `PolariscopeTextField.onEditingComplete`, as in Flutter's `TextField`: with it the field keeps the focus after Enter.

### Fixed

- Enter in a `PolariscopeCombobox` or a `PolariscopeTagInput` chooses an option and leaves the focus in the field, so
  that you can type the next one. The field lost the focus and the keyboard.
- The list of a `PolariscopeCombobox` and of a `PolariscopeTagInput` opens and closes with a movement, as that of a
  `PolariscopeSelect` does. It was there and gone at once.
- Space or Enter held down presses a button, a checkbox, a switch or a row once, as in an app on a Mac. It pressed it
  again with each repeat of the key, so that a form could be sent ten times.

## 5.10.0

### Added

- A finger or a mouse can push the pin of a `PolariscopeSwitch` to the other side. Letting go past the middle turns it,
  and so does a quick push. A tap turns it as before.
- `PolariscopeListTile` takes a `focusNode`, so that the arrow keys of a `RawListSelection` can choose the rows of a list.
- An app can say one text in other words and keep all others in the user's language. Extend
  `DefaultRawWidgetsLocalizations`, which now comes with this package, with its new `forLocale` constructor. Before, all
  others became English. It needs ui_core 3.24.0.

### Changed

- In a browser the soft space round the words of a `PolariscopeSlideToConfirm` and a `PolariscopeHoldToConfirm` is drawn
  faster. It looks the same.
- Escape in a `PolariscopeSearchField` clears it, and the field keeps the focus. In an empty field it goes on, to close
  a dialog for instance. It needs ui_core 3.24.0.
- On a closed `PolariscopeSelect` Down, Up and Alt with Down open the list, and a letter opens it at the option that
  starts with it. In the open list Alt with Up chooses the option that has the focus. It needs ui_core 3.24.0.
- Escape while you drag a `PolariscopeSlider` or `PolariscopeRangeSlider` puts it back where the drag began. It needs
  ui_core 3.24.0.
- Tab reaches a `PolariscopeNavigationBar` and a `PolariscopeNavigationRail` once, at the selected destination, the
  arrow keys, Home and End move between the destinations, and a screen reader hears tabs with their position, as in a
  `PolariscopeScaffold`. It needs ui_core 3.24.0.

### Fixed

- A widget test in a browser (`flutter test --platform chrome`) of an app with `PolariscopeApp` ends without a pending timer. The
  app waited for its shader, which never comes in a test.
- The options in the lists of `PolariscopeSelect`, `PolariscopeCombobox` and `PolariscopeTagInput` start where the text
  in the field does. They were 2 px further in.
- A screen reader reads the `semanticsLabel` of a `Text` that you give to a widget. It read the text on the screen.
- In a `PolariscopeToolbar` the keyboard reaches the button after a search field or a slider: Tab goes on to it.
  Before, it left the toolbar.
- Tab goes through a page to its end, and then to its footer. In a long form it went to the footer before the fields
  that were scrolled away.
- A finger hits the cross of a tag in a `PolariscopeTagInput` over 32 x 32 px. It was 24 x 24.
- A dialog and a command palette are gone as soon as they have moved away. They stood still for a moment first.
- No two series of a chart, slices of a pie or parts of a meter have the same colour, or nearly, in any style and
  palette. One that is like another is darker or lighter now, also when there are more than the theme has colours. It
  needs ui_core 3.24.0.
- A `PolariscopeTooltip` lets a click, the wheel and the hover through to what is under it, and still stays while the
  mouse is on it. In a column of buttons it kept the next one from its first click and its own tooltip. One with a
  `richMessage` still takes the clicks, as it may have a link in it. It needs ui_core 3.24.0.
- A spinner and a progress bar without a value rest while they are out of sight, which saves battery: scrolled away, in
  a tab that doesn't show or on a page under another. Back in sight, they are where they would be.
- A screen reader says on the text field of a `PolariscopeCombobox` or a `PolariscopeTagInput` whether its list is open.
- A screen reader says whether a `PolariscopeMenu` or a `PolariscopePopover` is open, on the button that opens it.
- In a browser a screen reader finds a menu, the list of a select and a menu bar as a menu with its items, not as
  buttons.
- A `PolariscopeGauge` in a box that is wider or narrower than its size stays round, in the middle. It drew its ring
  past its own frame.

## 5.9.0

### Added

- `PolariscopeStatGroup`: put it round `PolariscopeStat`s that are beside each other, and their numbers have the same
  size.
- The skill `polariscope-ui-screens` has a page on painting a widget of your own in this style, such as a chart or a
  dial.
- The package exports `RawBranchBackBehavior`, `RawOtpController`, `RawOverlayAnchor`, `RawPopoverSide`, `RawSheetEdge`,
  `RawToastController` and `RawWidgetsLocalizations` now, so you don't have to import ui_core for them.

### Changed

- Pages are drawn faster and look the same. In a browser the first page of an app comes sooner.
- On a phone a sheet and an action sheet cover the navigation bar. They ended above it before.

### Fixed

- The space between the steps of a `PolariscopeBreadcrumb` is even now, also beside a short one.
- A time and a date have no gaps between their parts any more: 8:30, not 8 : 30. A press beside the digits goes to the
  nearest part.
- A `PolariscopeTimeField` and a `PolariscopeDateField` are as high as a `PolariscopeTextField`. They were 2 px higher.
- In the list of a `PolariscopeSelect` that a click opened, the first press of an arrow key seemed to do nothing. Now it
  moves on from the selected row.
- A number that is too long for a `PolariscopeStat` gets smaller. It broke into two lines.
- A button in a `PolariscopeTextField` made the field higher. Now it takes the field's height, 46. A
  `PolariscopeNumberField` is 46 high too; it was 48.
- At 200 % text size a `PolariscopeSelect`, a `PolariscopeTagInput` and a `PolariscopeDateField` are as high as a
  `PolariscopeTextField`, 68. They were 46 to 70.
- The gap round a point in a line, area or scatter chart, and round the end of a sparkline, had the page's colour, also
  on a card. Now it shows what is behind the chart.
- With compact density the content of a `PolariscopeAccordion` or a `PolariscopeDisclosure` and the lines between the
  parts began 4 px further in than the heading. Now they begin under it.

## 5.8.0

### Added

- `PolariscopeShapes.fullMaxRadius`: the most a round end's corner may be, on an icon button, a chip, a badge, a floating
  action button, a calendar's day and a slide to confirm. Null, as before, is half their height; with a small number
  they are as square as the rest.
- `PolariscopeCard.focused`: the tint of the focus slides over a card, as over a key, for one that an app presses as a
  whole.

### Fixed

- A tag, a key's cap, a navigation bar and rail, a page's number, a swiped action, a wheel's lens, a ruler, a skeleton, a
  chat bubble, the row of an open list, the small pictures under an image viewer's, the plate of a heatmap and the press
  of a link and a breadcrumb keep their corner in proportion to `PolariscopeShapes.control`. It was the same whatever the
  theme's shapes said.
- A tap on an iPhone's status bar leads the page to its top, as in the phone's own apps.
- In a `PolariscopeTextField` of several lines what stands at the end keeps to the last one, in its middle, and what stands
  at the start to the first. Both stayed at the top.
- The list of a `PolariscopeCombobox` and a `PolariscopeTagInput` that opens upwards keeps as far from its field as one that
  opens downwards. It touched it.
- The arrow of a `PolariscopeSelect` turns up while its list is open, as a `PolariscopeCombobox`'s does, and both stand as
  far from the field's end. A combobox's stood 4 further in.
- `PolariscopeDialPicker`: the value stands clear of the figures round it. "20.5 °C" lay against "15 °C" and "25 °C".
- The row that Enter chooses is marked as soon as a `PolariscopeCommandPalette` opens, and as you type in a
  `PolariscopeCombobox`, a `PolariscopeTagInput` and a `PolariscopeMentions`: in a share of the
  focus tint, and in all of it once an arrow key moved there. One row is marked: a mouse that rests on another no longer
  loads it, too.

## 5.7.0

### Added

- `PolariscopeMenuEntry.checked`: the choice in force has a check at the end of its row, in `PolariscopeMenu`,
  `PolariscopeContextMenu` and `PolariscopeMenuBar`. The rows' words keep one edge, the keys start on it, and a screen
  reader says that it is chosen.

### Fixed

- The bands a piece was cast with no longer depend on the graphics chip. One of them squared a number under 0 in a way
  that GPUs may each answer differently, so a phone could colour what is clear, or leave a hole. Where it came out right,
  nothing changes.
- The strokes of a date in `PolariscopeDateField` stand in the middle between its parts. On a phone the last one touched
  the year.
- With less motion a page that closes is gone within 100 ms. With an iPhone's Reduce Motion it stood there unchanged for
  320 ms.
- An open dialog or sheet follows the app's theme when it changes. It kept the one it was opened in.
- The corner of a `PolariscopeListTile` follows `PolariscopeShapes.control`, as a button's does. It was 12 whatever the
  theme said, and still is with the look's own shapes.

## 5.6.0

### Added

- A skill for coding agents, `polariscope-ui-screens`: which part to use for what, their names and parameters, what
  makes a screen Polariscope, and a checklist. `dart run skills@ get --skill polariscope-ui-screens` puts it in your
  app.

### Changed

- In a window from 600 wide a bottom sheet and an action sheet stand in the middle, as a dialog does, with no grip.
  They stood at the foot, far from what opened them. On a phone they rise from the foot as before. `dialogFrom` on
  `showPolariscopeBottomSheet` and `showPolariscopeActionSheet` sets the width; null keeps them at the foot of every
  window.

### Fixed

- New `colors` in `PolariscopeThemeData.copyWith` change the text's colours alone. The typeface, sizes and weights you had
  set in the `textTheme` went back to Polariscope's own.
- A `PolariscopeNumberField` takes a tap over its whole height. A tap over or under the number did nothing.
- A key with words at the end of a page's bar stands on the page's margin; it stood 8 outside it.
- `package:polariscope_ui/polariscope_ui.dart` exports ui_core's `RawRadioGroupTraversal`, `RawTapTargetScope` and
  `RawTapTargets`, which the README and the docs tell a page to use. It had to import ui_core for them.
- An iPhone's Reduce Motion reaches the page change, dialogs, the command palette, the spinner, the progress bar, the
  switch and the light that follows a press. They moved on; only Android's setting and the web's reached them.

## 5.5.0

### Added

- `namedRanges` on `PolariscopeCalendar.range` and `PolariscopeDateRangePicker`: ranges to choose by their names,
  "Last 7 days" or "This month", each a `RawNamedDateRange`. One press chooses both days, and the one with the days
  chosen is marked. They stand beside the calendar, and on a phone in a row over it.
- `PolariscopeChip.focusNode`.
- `PolariscopeMenu.align` and `PolariscopePopover.align`: at the end of a page they can
  end where their button does. They always began with it, and ran on past the page's edge.

### Fixed

- On a phone `PolariscopeCalendar` is as wide as the page. It left room at one side.
- A `PolariscopeCarousel` too narrow for a dot a slide no longer overflows: its dots then only show the page.
- `PolariscopeDisclosure`: a `trailing` too long to stand beside the title goes under it. In a narrow row or with large text
  it ran over the edge.
- `PolariscopeDestination.semanticLabel`: what a screen reader says for a place whose icon has a badge.
  The badge was not heard.
- A screen reader hears a control's name once where its `PolariscopeTooltip` says the same. On the web it heard it
  twice.
- The words of a tooltip that shows are no longer on the page a second time for a screen reader: the control says them.
- On the web ⌘, ⇧, ⌥ and ⌃ show from the start, in your own typeface too. They were empty boxes until the browser had
  fetched a font for them.
- An empty `PolariscopeTagInput` shows its whole hint. It was cut after a few letters.
- A `PolariscopeTour`'s card comes and goes as a popover does, and what dims the page fades. Both were there, and
  gone, at once.
- A toast is as wide as its words and its action need. A short one was as wide as a long one, with a hole before its
  action. Its action is as large as its words, too.
- `PolariscopeTextField.minLines`: a field for several lines with 1 begins as one line and grows. It was as high as three.
- Under a mouse a `PolariscopeTabBar`, a `PolariscopeSegmentedButton`, a `PolariscopeNavigationBar` and a narrow
  `PolariscopeNavigationRail` stay as they are: no light runs into the plastic under a name. A press shows as before.
- A page that scrolls to a piece a list has not laid out yet no longer throws.
- The names of a `PolariscopeNavigationBar`, a `PolariscopeNavigationRail`, a `PolariscopeScaffold`'s places and a
  `PolariscopeTabBar` are one size. Where one was too long for its place, it alone was set smaller.

## 5.4.0

### Added

- `PolariscopeSlideToConfirm` and `PolariscopeHoldToConfirm`, for a step that should not happen by accident. `onConfirm`
  may take its time and may fail: the part shows both.
- `PolariscopeMentions` round a text field: people after @, commands after /, each one piece of the text.
- `PolariscopeThumbnail` and `showPolariscopeImageViewer`: a picture opens out of its small one. Page to the next, zoom
  in, or pull it away to close it.
- `PolariscopeBoard`: columns of cards that move with a mouse, a finger or the keyboard.
- `PolariscopeThemeData` takes a style for each of these four: `confirmStyle`, `mentionsStyle`, `imageViewerStyle` and
  `boardStyle`.
- `suggestion` on `PolariscopeTextField`: how the text could go on, quieter than what is typed.
- `PolariscopeDataTable.detailBuilder`: rows that open to show more under them.
- `PolariscopeMeter.parts`: a meter of several parts, each a dyed piece of the plastic, picked by a pointer, a tap or
  the arrow keys.
- `PolariscopeMenuEntry.labelWidget`: an entry's words as a widget, such as a `PolariscopeSwap` that changes while the
  menu is open.

### Fixed

- Keyboard focus tints a part where the plastic is clear too. There only its edge was lit, and a wide part was tinted in
  one half and not in the other.
- The figures a part writes by itself, on screen and for a screen reader (counts, percentages, scales, page numbers),
  are in the reader's digits in Arabic, Persian and Bengali; some were in Latin ones. A count of 1,000 or more is
  grouped: 1,284. A one-time code can be typed in the reader's digits.
- A page in `PolariscopeScaffold` ends at the top of a phone's keyboard, so a field at its foot stays in sight. An app
  that padded the page for the keyboard itself has the room twice until it takes that out.
- An iPhone's swipe from the screen's start edge goes back from a `PolariscopePageRoute`.
- A bottom sheet with a long content, or over the keyboard, keeps clear of a phone's status bar. Its title went behind
  the clock.
- A `showPolariscopeActionSheet` with more actions than fit scrolls between its title and Cancel. It ran off the screen,
  with Cancel out of reach.
- A `PolariscopeTooltip` with only a `richMessage` shows; it never came up.

## 5.3.0

### Added

- Small parts for chats, agents and whatever else changes as it is read: `PolariscopeSwap` (a word or an icon changes
  where it stands and its width follows), `PolariscopeAnimatedRows` (rows come, go and move over), `PolariscopeCounter`
  (a number that moves on digit by digit), `PolariscopeArrivingText` (text that arrives in pieces, without moving what
  is already there), `PolariscopeFollowEnd` (a list that stays at its newest row until the reader scrolls away, with a
  way back), `PolariscopeWorkMark` (waiting, working, needs you, paused, done, failed), `PolariscopeCodeBlock` (lines
  with numbers, additions, removals and copying) and `PolariscopeSoundBars` (a recording drawn as bars, to move through
  or as it is made). Each can be changed again midway without a jump, stays still under Reduce Motion, has its words in
  the app's language and a slot in the theme.
- A timeline's entry takes a `mark`, a `PolariscopeWorkMark` for one, in place of its dot. The line makes room for it,
  at any text size.
- The package includes Azeret Mono, a fixed-width typeface, for `PolariscopeCodeBlock`. On the web, Flutter has none of
  its own. Your app's own still wins, in the theme or on the block.
- `PolariscopeIcons.pause`.
- `PolariscopeHeatmap` shows its scale's key under the grid: the steps, with the least and the greatest value at their
  ends. `showLegend: false` leaves it out.

### Changed

- A row's handle in a `PolariscopeReorderableList` is its six dots at rest. Its plate comes under the pointer, a
  finger and the keyboard focus.

### Fixed

- The faces of a `PolariscopeAvatarGroup` overlap less where one would cover its neighbour's initials, at any text
  size. The count at its end reads "+2" from right to left too; it read "2+".
- The time and icons in the phone's status bar are light over a dark page and dark over a light one, whatever mode the
  phone itself is in.

## 5.2.0

### Added

- Every part has a `style`, and the theme one for each kind of part (`buttonStyle`, `primaryButtonStyle`, `cardStyle`,
  `textFieldStyle`, `chipStyle` and so on): a `PolariscopeStyle` with the ink of the face or the plate, the words,
  corners, padding and least size. What an app puts in a part keeps the app's own theme.
- `PolariscopeSelect.menuStyle` and `PolariscopeCombobox.menuStyle`: the style of the list they open.
- `PolariscopeBands.asStyle()` and `PolariscopeEffects.asStyle()`: the bands, or all of the light, of one part or of one
  kind of part. They could only be set for the whole app, and for a card.
- `PolariscopeThemeData.density`: lower and narrower controls, `PolariscopeDensity.standard` by default.
- `PolariscopeThemeData.motion`: how long a press takes to rise and to ease back.
- The example's presets (`example/lib/presets/polariscope_presets.dart`), as code to copy: Vivid, Quiet, Plain and
  Amber.

### Deprecated

- `PolariscopeThemeData.day` and `.night`, and `PolariscopeColors.day` and `.night`, are `.light` and `.dark`, as in the
  other looks; `PolariscopeColors.isDay` is `isLight`. The old names still work, and `dart fix --apply` renames them.

### Fixed

- An extended `PolariscopeNavigationRail` always leaves a phone at least 56 of the page beside it, to press on. In
  larger text it left 16 on a phone 320 wide.
- The on-screen keyboard no longer covers part of a dialog, a side sheet or the command palette. Where the window is too
  short, as on a phone on its side with the keyboard up, the title, the content and the buttons of a dialog or a sheet
  scroll together, and the field being typed in stays in view. Asks for ui_core ^3.14.0.
- The command palette's search field stays in place as you type. It moved down as the list got shorter.
- Tab scrolls the page to the control it goes to. A control above the view got the focus and stayed out of sight. An app
  that sets a traversal policy of its own in its `builder` keeps it.
- `PolariscopeHeatmap` names every second or third column where all the names have no room. On a phone the hours ran into
  each other.
- An app's own fonts work inside Polariscope: `TextStyle(fontFamily: 'Inter')`, and its `fontFamilyFallback`, in a
  `Text`, a part's `textStyle` or a part's theme. They were looked for in `polariscope_ui` and drawn in another font.
- `PolariscopeSkeleton` without a `width` is 160 wide in a `Row`, which gives it none. It failed with an error.
- The band of colour round a focused button, switch or chosen row is wider: up to 5 px, in step with the part's size. It
  was 3 px on all of them and hard to see on a large part.

## 5.1.1

- `PolariscopeFloatingActionButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.1.0

- `PolariscopeTextField.semanticLabel`: the field's name for a screen reader when it has no `label`, said on the entry's
  own node before its hint. `PolariscopeSearchField` names its entry with it, so it is one text node. Its name was on a
  node round the field that said it was a text field too: a second one, which on the web was a disabled input over the
  field.
- `PolariscopeChatBubble` sets its sender's name and its time on the bubble text's edge; set 6 in, they lined up with
  neither the bubble nor its words.
- PolariscopeChatBubble writes a sent message's receipt as "15:41 · Read", as the other looks do; it was joined by
  commas ("15:41, Read"). A screen reader still hears the bubble's label.
- PolariscopePageDots keep one even gap round every dot: where the dots take a tap, the current page's longer dot had
  less room either side than the others, and the row stood off its centre.
- A flat `PolariscopeIconButton` on a printed part (a chosen row's menu key) draws its glyph in the print's ink, as the
  part's words are, at rest, under a load and pressed. In the plastic's own ink it was dark on the dark print, about
  1:1.
- `PolariscopeIcons.image` and `PolariscopeIcons.document`: a picture (a frame round a sun over hills) and a page of
  text, for a file that is a photo or a document where `PolariscopeIcons.file` would say only "a file".
- `PolariscopeTab.badge`: a count or dot at the end of a tab's words, inside the tab, so it reads as that tab's rather
  than the whole bar's; a screen reader hears it after the tab's name.
- `PolariscopeFileUpload`: its glyph, message and key stand in the middle of the well's least height rather than at its
  top over an empty band.
- `PolariscopeDialog.maxWidth` (400 by default): a dialog that shows a picture or a wide form takes more; the window
  still bounds it.
- `PolariscopeFileUpload.dragging`: an app that takes drops sets it while a file is over the box, and its window takes a
  focused field's light.
- `PolariscopeListTile`: a control at the end of a row that presses (its menu key, a switch) keeps a node of its own, so
  a screen reader reaches it apart from the row and its press runs it, not the row. It was merged into the row's node.
- `PolariscopeScaffold`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the
  bar's title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding,
  out of line with the title.

## 5.0.1

### Fixed

- An unchecked checkbox, a radio and a switch at off show their edge. At rest each is known by its outline alone, and
  Polariscope drew that outline in the plastic's own colour: where the material's shader is not running (before it is
  ready, or on a platform that can't run it) an empty box on a card drew nothing at all, and with it the moulded edge
  read 2.1 to 2.8:1. The line just inside the outline now reads about 3.5:1 against the plastic and the background
  beside it, darker by day and lighter by night, shader or not, past WCAG 2's 3:1 for a control (1.4.11). A checked
  box and a switch turning on hand their edge over to the ink as before; a turned-off control keeps its annealed look.

## 5.0.0

Polariscope joins the family's numbering: polariscope_ui goes from 0.2.0 to 5.0.0, the major every look of the family
takes, so a Polariscope app moves with the others from here on, and a change that breaks one waits for the family's next
major.

### Moving from 0.2.x

Run `dart fix --apply` first: it renames `PolariscopeSegmented` to `PolariscopeSegmentedButton`, and `FieldFrame` to
`PolariscopeField` with its `label` and `window` as `labelText` and `child`. The old names stay, deprecated, until the
family's next major. Then:

- **A control's frame has the family's name.** `PolariscopeField` frames a control of an app's own, or one with no label
  of its own, as `PixelField`, `HologramField` and `StreamlineField` do: `labelText`, `helperText`, `errorText`,
  `required` (a star, and said), `enabled`, `focusNode` and `mergeSemantics`. `FieldWindow`, `kFieldNotchRoom`,
  `kFieldWindowRim` and `iconRoom` were the fields' insides, exported by mistake, and are no longer exported.
- **Controls take a finger's reach, at Polariscope's own size.** Polariscope declares its tap targets round the app
  (`PolariscopeTheme.tapTargets`, which `PolariscopeHost` puts there): 32 by 32 for a finger, the height of its small
  button and its chips, and 24 by 24 for a pointer, unless the app puts its own `RawTapTargetScope` round it
  (`RawTapTargets.material` for Android's 48, `RawTapTargets.cupertino` for Apple's 44). A control drawn under that
  takes a tap over the whole of it, through ui_core's `RawTapTargetPadding`: the faces are drawn as before, and only the
  layout round them grows, where a control needs the room. A field's key, a link, a page dot, a date and time segment
  and a file's delete key take the floor; a chip's delete key and a tag input's words line reach it inside the chip's
  and the field's own room, so neither grows. A control drawn at least that size keeps its size and spacing. A carousel
  keeps the room its keys and dots need under its frame. A layout that counted on a control's old size (a row of fixed
  height, a stack placed by hand) may need the room now.

### Fixed

- A carousel at a fixed height no longer overflows by its keys' 4 px.
- A one-time code field takes a tap on the whole of its row, as a screen reader outlines it, not on its cells alone.
- A timeline entry's time goes under its title where the two do not fit on one line (a long time, large text, a phone),
  where it ran past the entry's edge. Beside the title, it stays on the title's baseline.

## 0.2.0

- Each piece of plastic holds bands of colour at rest, the stress it was moulded with, like oil on water.
  `PolariscopeBands` sets their `strength`, `cover`, `width`, `colors`, `shift` (how far they move as the pointer
  moves, the page scrolls or a window opens) and `drift` (how fast they wander by themselves) in
  `PolariscopeEffects.bands`, and a card takes its own with `bands`. Standard shows them at strength 0.55 over 60% of
  a piece, its middle clear for the words; Vivid fills each piece and lets its bands wander slowly; Quiet calms them
  (`PolariscopeBands.calm`); Plain has none. What is read closely (charts, tables, fields, long lists) stays still, and
  so does everything under Reduce Motion. Words keep 4.5:1 at every setting: the palettes' softer inks are a step
  deeper by day and paler by night to stand on the bands.
- Hover and press blend with the bands: a load adds its stress to the stress cast in the piece, so the bands already
  there bend, crowd and part round the pointer, and a press grows new orders out of them. Hover stays soft. Plain
  plastic keeps its press as it was.
- A filled part (a primary key's ink, a chosen segment, a body of dye) carries the bands in its own shades and keeps
  to its words' side of the light. A pressed danger or dyed key deepens in its own hue, never to grey.
- Parts inside a piece share its bands: a key in a dialog, a field on a card or a card on a sheet is cut from the
  piece and shows its bands running on across its outline, and a press on it loads the piece. A filled part takes the
  piece's flow at its own strength, so it keeps its colour in the piece's quiet middle. A `PolariscopeMergeScope` round
  a part or a subtree, or `PolariscopeThemeData.merges` (`PolariscopeMerges`, by kind of part), makes parts pieces of
  their own instead (`PolariscopeMerge.separate`). `PolariscopePlastic.maybeOf` finds the piece a widget lies in.
- Keyboard focus calms the bands under the tint plate into its colour and lights the edge, so a focused row or key on
  banded plastic is easy to find.
- Words take relief from a press near them, and a lone item keeps its plastic as a press starts. A press's first step
  slows with the app's animations.
- A segmented control stretched by its parent keeps its ink under the chosen segment's label.
- On the web the first visit compiles the material's program once instead of twice and builds its colour table
  faster: the first frame comes about 0.2 s sooner than in 0.1.1.
- `PolariscopeEffects.residual` is removed. It set the moulding skin along each edge, which no longer showed once the
  pieces held bands.

## 0.1.1

- A section header's and a command palette group's words and an avatar's initials, printed in capitals, follow the app's
  language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop their accents. A screen reader hears
  the words as written. Asks for ui_core ^3.7.0.
- A data table's select-all box left at its default name says ui_core's word for it in a language other than English.
- `polariscopeLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it
  before `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name;
  the rest load.
- `PolariscopeAvatarGroup` with a `semanticLabel`: a screen reader hears that alone, without the avatars' names again.

## 0.1.0

- First release: Polariscope, controls moulded in clear plastic and seen between polarisers, the stress in
  interference colour, night in the dark field and day in the light field.
- One fragment program draws every part, opacity and coverage inside it, with a Michel-Lévy table of interference
  colours; on the web the first frame waits until it is compiled and drawn once.
- Loads that rise under a press or a drag, follow it and relax after it, shared by the parts on a plate; a mouse at
  rest loads the plastic softly where it is, and a press raises that same load, easing back to it on release; a drag
  carries it with the pointer wherever the part is grabbed (a slider's knob, a range's pins, a dial's figures, a
  wheel's drum over its lens), kept to the plastic when the pointer strays off it; popups
  open unloaded; keyboard focus turns the analyser, its edge band lit round a faint face (an item inside a part, which has no edge of its own, tinted over its box; a group's key over its slice of the piece);
  an error cuts a notch at the starting edge, its ring in the plastic ahead of it, clear of the words; primary actions, selections and knobs (a radio's dot, a switch's, a slider's) printed in ink inside a clear
  margin, the part's edge their one stressed boundary, the fringes running over it (a destructive action's red ink filters them: bands of deeper red, red under any
  press); corners inside corners concentric (ink in its part, a selected row in its card, a segment in its track). Labels, icons and a field's words, typed or shown, sit on annealed plastic, solid under any load; round a dark print's words the anneal comes in with a press, so a hover's soft load reaches the letters.
- `PolariscopeApp` on `WidgetsApp`, `PolariscopeTheme` with one palette by day and by night and
  `PolariscopeThemeData.from` for your own, `PolariscopeEffects` (vivid, standard, quiet, plain) and Archivo.
- Clear plastic by default; `PolariscopeDye` (amber, blue or any colour) moulds the parts that carry meaning in tinted
  resin, a press's fringes through the dye, its key ink's words at 4.5:1 by night and by day.
- Buttons, icon button, text field, select and menu, checkbox, radio, switch, slider, segmented control, tab bar, chip,
  navigation bar, card, list tile, divider, dialog, toast and progress bar, on ui_core's behaviours; right to left,
  200% text and Reduce Motion.
