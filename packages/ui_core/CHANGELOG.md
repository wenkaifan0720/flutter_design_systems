## 3.13.0

### Added

- `RawPressReach` and `RawPressReachScope`: how far a press may slide off a `RawButton` before it is let go, set by a
  design system for its tree and by a part on `RawButton.reach`. `RawPressReach.fromDown` counts from where the press
  came down and does not bring it back, as before: `RawPressReach.fallback`, 18 points, is what a design system that
  sets none keeps. `RawPressReach.beyondEdge` lets it go past the edge of the box that takes the taps and presses it
  again when the pointer comes back, a mouse by a figure of its own, as iOS's buttons keep a finger's press to some 70
  points past their edge and a desktop's controls track the mouse by their bounds. In a scroll view that can take the
  pointer, and under a pull that takes it (a sheet's), the press is let go where they take it, whatever the reach.
- `RawToolbarOverflow.squeezesLast`: false lets a control that is too wide for the line even alone fold too, for a
  design system that offers what has folded outside the line. By default it stays, squeezed into the line, as before.

## 3.12.0

### Added

- `RawBesideOrUnder`: a row's words with what the row ends in, a value, a tag or a control. The end stands beside the
  words while their longest word has room beside it, and else under them, where it may take the whole width: a long
  e-mail address on a phone neither runs off its row nor breaks the row's title.
- `RawWholeLetters`: a label that ends in an ellipsis keeps the feet of its letters. Flutter clips a text cut short to
  its lines, and a line set lower than the font's letters, as a control's is, took the feet of a g or a y with it. The
  label keeps its size and its place, and one that fits is drawn as it was.

### Fixed

- A label cut short in a `RawCapCenter` keeps the feet of its letters as well.

## 3.11.0

### Added

- `RawToolbarOverflow.priorityOf`: a rank for each child, so that a toolbar folds by rank rather than from its end, as
  iOS's bar buttons fold by their visibility priority and Fluent 2's toolbar by its items' priority. The lowest rank
  folds first, wherever it stands, and of two of the same rank the later one; what stays keeps its order, and the
  keyboard and a screen reader go through it in that order. A separator stands while a control stands on both sides of it.
  Without `priorityOf` a toolbar folds as before.
- An overflow control of no size takes no room in a `RawToolbarOverflow`, nor the spacing before it, for a design
  system that offers what has folded outside the line (iOS's bottom toolbar has its More apart from the buttons' glass).
- `RawPopover.holdsBack` and `RawPopover.loopsFocus`: false leaves the system's back to the page while the surface is
  open, and lets Tab go on into the page at its ends, for a surface beside which the page is used on, such as a sheet
  over its foot. `RawPopover.blockSemantics` may now change while it is open.

### Fixed

- A control of a `RawToolbarOverflow` that folds while it has the focus hands the focus to the overflow control. The
  focus was lost.
- A `RawButton` in a scroll view lets its press go where the scroll view takes the finger, by the touch slop in
  `MediaQuery`'s gesture settings (8 on most Android phones). It looked pressed until the finger had gone 18, while the
  list was already moving.

## 3.10.1

### Fixed

- `RawAdaptiveShell`: as the bar leaves or comes back, the page under it is laid out once, not in every frame of the
  bar's spring, so a page pushed on a phone slides in more smoothly. The page takes the bar's room as soon as the bar
  starts to leave, and gives it back once the bar is in. What stands at the page's foot in a `RawToasterKeepClear` (a
  row of buttons, a floating button) rides on the bar, as before; a floating button outside one goes behind it.
- `RawCornerBorder`: a bevelled, notched or stepped corner is made of straight lines, the same outline as before. A web
  build without WebAssembly drew the curves it was made of anew in every frame of a scroll.

## 3.10.0

### Added

- `RawListRow`: a list's row that presses, with a control of its own on it (a menu button at its end, a switch). The row
  is as wide as the list, so its hover, press, focus and selection run to the end, under the control. A press on the
  control doesn't press the row, and a screen reader and the Tab key reach the row, then the control.

## 3.9.1

### Fixed

- `RawChart` stays inside its plot when its x axis changes kind, for example from days to names as a chart gets
  narrower. For a moment, the areas were drawn up to seven times too wide, over what stood beside the chart.
- On a 12-hour clock, Up on the hour of a `RawTimeField` goes from 11 AM to 12 PM, and Down from 12 PM to 11 AM, as on a
  Mac. It stayed in the same half of the day, so Up from 11 AM was midnight. A screen reader's steps do the same.

## 3.9.0

### Added

- `RawWidgetsLocalizations.showMenuForLabel(name)`: the label of a button that opens the menu of one thing among several
  ("Show menu for Report.pdf"), in the 30 languages. A class that implements `RawWidgetsLocalizations`, rather than
  extending `DefaultRawWidgetsLocalizations`, must add it.

### Fixed

- `RawTextField` takes its taps, long presses and drags from the platform it presents (`RawPlatformScope`), as its
  caret, handles and menu already did. An iPhone shown on a Mac now puts the caret at a word's edge when tapped, and a
  Mac shown on an iPhone selects as a Mac does. The gesture code is copied from Flutter 3.47 (BSD-3, in
  THIRD_PARTY_NOTICES).
- `RawTextMagnifier` and `RawTextField.defaultMagnifierConfiguration` follow the field's platform too, so an iPhone
  shown on a Mac has the magnifier as a finger drags the caret.
- `RawAdaptiveShell` takes no focus as it opens, so the first Tab goes in reading order from the top: into the
  navigation first, unless it is a bar below the page. The first Tab went into the page, and a shell shown inside a page
  took that page's focus. A control with `autofocus` and a page pushed later still take the focus.
- F6 moves between `RawAdaptiveShell`'s panes once the focus is in the shell.
- Tab goes down `RawAdaptiveShell`'s sidebar in reading order. A button under the brand, set in from the destinations,
  came after them.
- `RawTour` scrolls to a step's target only when the target or its card is cut off. It scrolled every step to the
  middle.
- On the web, `RawContextMenu`'s "Show menu" button names what it is for to a screen reader ("Show menu for
  Report.pdf"): by `regionLabel`, else the region's own words. It said "Show menu" on every row of a list.
- `RawPopover` picks its side from a surface's full size while the surface grows open (a `SizeTransition`, an `Align`
  height factor, an `AnimatedSize`), and keeps that side until it closes. Near the bottom of the window, a hover card or
  a calendar opened below its anchor, then jumped above.

## 3.8.1

- `RawButton` has `WidgetState.focused` in its states only while it holds the focus itself, not while a control inside
  it does (a row's menu key), so a row and its key never both draw a ring. Given no `focusNode`, it keeps one of its
  own.

## 3.8.0

### Added

- `RawPopover.stayOpenWhile(context, future)`: a route a widget in a popover pushes and waits on (a select's list or
  sheet, a picker) covers the popover rather than closing it, and the popover is there again, focus and all, as the
  route goes. A popover opened from inside another keeps that one open with it. Until the future completes, only the
  surface's own close (`RawPopoverInfo.close`) closes the popover.
- `RawPopoverTapRegion`: puts an overlay a widget in a popover shows outside the surface (an `OverlayPortal`'s child)
  in the popover's tap region group, so a pick in it doesn't close the popover. `RawPopoverTapRegion.groupIdOf` gives
  the group, for an overlay built where the popover can't be found.

### Fixed

- A pick in the list of a `RawCombobox` or a `RawTagInput` in a `RawPopover` (a filter popover's multi-select or
  tags) closed the popover. Their lists are in the popover's group now.
- In a `RawPopover`, a `RawTextField`'s selection menu (Cut, Copy, Paste) closed the popover when pressed.
- A `RawSelect` whose list is a route (`RawSelectPresentation.route`, a phone's sheet) in a `RawPopover`: a press on
  its field was taken for a press outside the popover, and its route closed the popover, the select with it. The
  popover stays open under the route now, and the choice holds.
- A read-only `RawTextField` with `onTap` (a select's or a date's value) takes a screen reader's tap: the field takes
  the focus and `onTap` runs, as for a tap on it. It had only the focus action, so a reader opened it by tapping at
  its place.

## 3.7.0

### Added

- `upperCaseFor(text, locale)`: words in capitals, right for the language. Turkish and Azerbaijani `i` keeps its dot
  (`İ`), and Greek capitals drop their accents and keep a diaeresis (`Κράτηση` is `ΚΡΑΤΗΣΗ`); anything else is as
  `toUpperCase()` gives it. Design systems print their legends in capitals with it.
- `formatFileSize(bytes)`: a file's size in the app's language, with its units, digits, decimal sign and space
  (`1.5 MB`, German's `1,5 MB`, French's `1,5 Mo`, Arabic's `١٫٥ م.ب`), from Unicode CLDR for the 30 languages. A
  kilobyte is 1000 bytes, or 1024 with `binary: true`. It reads from any `RawWidgetsLocalizations`
  (`RawFileSizeFormatting`); an app's own words that don't extend `DefaultRawWidgetsLocalizations` keep compiling and
  get English units with their own digits.
- `RawWebSemanticsActions`: gives a screen reader on the web the custom actions it would otherwise not have, each as a
  button of its own after (or before) what they act on. Flutter's web engine offers no custom semantics actions. Put
  it round a `Semantics` of your own that has some; ui_core's parts hold one already. Anywhere else it is its child.
- `RawPressableHeading`: a heading that is a control (a section that folds, a table's sortable column). It is one node on
  a phone and a desktop, and a heading round a button on the web, where one node can't be both. `RawDisclosure` and
  `RawDataTable` hold one already.
- `rawLoadFonts`: loads a design system's font files by hand, each for itself. One that can't be loaded is tried three
  times, then reported to `FlutterError` by name, and the future still completes, so an app that waits for it before
  `runApp` starts in the fallback font.
- `RawWidgetsLocalizations.errorLabel`: what a screen reader says of something that has failed ("Error", "Fehler",
  "エラー"), in all 30 languages.
- `RawChatMessage.semanticLabel`: the whole sentence a screen reader hears, in place of the one made from the sender,
  the text, the time and the status.

### Fixed

- `RawChatMessage`: a screen reader on the web had no way to send a failed message again. The message's retry button is
  now a button of its own inside the message on every platform, named and focused as drawn, in place of the "Try again"
  custom action: the `RawButton` given `details.retry`, or any other button named `retryButtonLabel`. A builder that
  draws neither keeps the action, and has a button on the web. A test that finds the custom action has to find the
  button instead.
- On the web, `RawSwipeActions`' actions, a chart's "Show data table" and `RawRefreshIndicator`'s refresh are buttons
  for a screen reader: they were custom actions alone, which the web doesn't offer.
- On the web, `RawDisclosure`'s header with `heading`, as in an accordion, and `RawDataTable`'s sortable columns are
  buttons inside headings. Each was a bare heading: a screen reader didn't hear that it could be pressed or whether it
  was open, and its own press did nothing. Elsewhere they are one node, as before.
- On the web, `RawCalendarDatePicker`'s days are a group named by the month. They were the page's banner.
- On the web with a screen reader on, moving between the parts of a `RawDateField` or `RawTimeField` threw an uncaught
  error each time.
- `RawNumberField`: its step buttons show a hand, as a `RawButton` does, where no `mouseCursor` is given. One at its
  limit or turned off shows what is under it, as before.
- `RawButton` with a `semanticLabel`: words its visible box draws that are that label again are read once also when they
  are drawn in capitals or stand in a `RawTapTargetPadding` inside the box. They were read twice.

## 3.6.0

Fixes from building design systems on 3.5, with the two small additions they need. Nothing breaks.

### Added

- `RawPopover.blockSemantics` and `RawContextMenu.blockSemantics`: whether a screen reader can reach the page while
  the popup is open. See the first fix below.
- `RawOtpSlot.hovered`: whether a mouse pointer is over the code field, so a design system paints its hover without a
  `MouseRegion` of its own.

### Fixed

- Screen readers: an open menu (a `RawMenu`, a `RawContextMenu`, a menu bar's menu, a select's list) and a popover
  that takes the focus now hide the page behind them, as Material's menus and UIKit's popovers do, on Android, iOS,
  desktop and the web. Before, VoiceOver and TalkBack could walk off the menu onto the page under it. The page comes
  back as soon as the popup starts to close. Hover cards and popovers that leave the focus where it is still leave the
  page in reach, and a submenu leaves its menu in reach. `blockSemantics: false` keeps the old behaviour; `true`
  hides the page for any popover.
- `RawButton`'s press now shows at once under a scroll view that cannot scroll: a toolbar whose items fit, a page
  that fits the screen, `NeverScrollableScrollPhysics`. It still waits a moment (`kPressTimeout`) where a scroll
  view round it could take the drag, so a fling through a list lights no row.
- `RawTagInput`: each tag is one node for a screen reader. Before, a blank focusable node round each tag made
  VoiceOver stop on nothing before every tag.
- `RawButton` and `RawContextMenu`, merging what they hold (the default), now form one semantics node. Before, a
  second node merged into it never took Flutter's hidden flag, so a row scrolled out of a list (a combobox's options,
  a menu, a command palette) still read as on screen to anything that walks the whole semantics tree, such as
  `find.semantics` or an accessibility check in a test. What Flutter sends to the platform was right and is the same.
- `RawBottomSheetDragHandle`: a drag that starts on the handle moves the sheet from the first move. Before, the
  sheet waited for the touch slop and then jumped about 20 points. A short press with a little movement is still a
  press. On the web a screen reader hears the sheet's size ("50%") rather than a bare counter.
- `RawContextMenu` on the web: a screen reader can open the menu (a "Show menu" button the size of the region, under
  the region's own controls, or the region's own tap when `mergeSemantics` is true). A test finds that button by
  `RawContextMenu.readerButtonIdentifier`, the same in every language. A right click outside an open menu closes it
  without also opening the browser's own menu.
- `RawRangeSlider`: turning it off while a finger rests on a thumb no longer throws "setState() called during
  build". Turned off, its thumbs resolve a `WidgetStateMouseCursor` as disabled, as `RawSlider`'s do. In a row
  taller than a thumb, the thumbs sit centred on the track.
- `RawCalendarDatePicker`: Tab reaches the month's arrows before the days, as in Material's date picker.
- `RawWidgetsLocalizations.carouselSlideLabel` and `RawCarousel.slideLabel` now say plainly that the index counts
  from 0: pass the index, not `index + 1`.
- With a screen reader on, a list that changed while a dialog covered it could throw inside Flutter
  (flutter/flutter#195316) when a button in a `RawTapTargetPadding` just past the list's end was built again. The
  reader missed that frame's update: it read the open dialog as it was until something else changed. Each
  `RawTapTargetPadding` now has Flutter work out its control's place again when it is built while a screen reader is
  on; what the reader hears is the same, and nothing else is laid out again. Every release had this fault. The
  work-round goes once the least Flutter has flutter/flutter#192724.

## 3.5.0

New parts for a design system to build on: a checkbox group, a toolbar, a guided tour, a day and a time in one field
and one picker, ruler and dial pickers, stats, chat messages, a heatmap and a gauge. Charts run down the page, scatter
and let a tap through, and an accordion answers the arrow keys. Nothing breaks.

### Added

- `RawAccordion`: the arrows, Home and End move the focus between its headers, as WAI-ARIA's accordion pattern
  does: Down and Up (`orientation`, Right and Left along a row, mirrored right to left), round the ends (`loop`),
  Home and End (`homeAndEnd`), past a header turned off; `shortcuts` changes the key bindings, `const {}` turns
  them off. Each header stays a tab stop, and a key pressed inside an open region is that region's. Every
  `RawDisclosure` under it joins, one that keeps its own state too, so a design system's disclosures in a group get
  the arrows from a `RawAccordion` round them. Each move is a `RawRovingFocusIntent` an `Actions` round the
  accordion overrides.
- `RawRebuildWhenSystemFontsChangeMixin`: mixed into a design system's theme scope (an `InheritedTheme`, any
  `InheritedWidget`), what reads the theme builds again when a font arrives and everything under it lays out again, so
  every part that measures its words takes their width in that font. One line on the theme instead of a listener in each
  part; once for each change of the fonts and nothing between. The widgets' counterpart of Flutter's
  `RelayoutWhenSystemFontsChangeMixin`.
- `RawDisclosure.headingLevel`: the header's level as a heading (1 to 6), as the page's outline places it; on the
  web, the `<h3>` round each header's button.
- `RawCheckboxGroup`: a set of checkboxes over options, any number checked, controlled or not, with a parent
  ("Select all") that is checked, unchecked or mixed and checks or unchecks every enabled option
  (`RawCheckboxGroupDetails.allChecked`, `onAllChanged`). Its fieldset is the design system's
  `RawInputDecorator` round it: the legend names the group, its help and error are the group's, and each checkbox
  keeps its own node. `RawCheckboxGroupDetails.isError` is the field's error for a fieldset that marks every box.
- `RawToolbar`: one tab stop over the controls in it, whatever they are, entered on the one last focused; the
  arrows, Home and End between them (WAI-ARIA's toolbar pattern), along a row or down a column, mirrored right to
  left. A text field keeps its arrows, and a `RawSegmentedButton` or any `RawRovingFocusGroup` in it hands an
  arrow past its ends, and Home and End, on to the toolbar. A screen reader hears a named group.
- `RawToolbarOverflow`: lays a toolbar's controls in a line while they fit and folds the last into the control
  `overflowBuilder` builds (a "More" that opens a menu of them), as Fluent 2's toolbar does; measured, so labels
  fold as the text grows; a separator never ends the line; right to left the overflow control stands at the left. Each
  control is told the room the line has, so a button with a widest width of its own does not wrap where its label fits.
- `RawTour`: a guided walk over a screen. Each `RawTourStep` points at a widget's `GlobalKey` (or none, for a card in
  the middle); the screen dims but for a spotlight round the target (`RawTourBarrier`, or `barrierBuilder`) and the
  card goes beside it on the step's `RawPopoverPlacement` side, flipped when its side lacks room, held inside the
  screen's margin, aligned from the reading start. `step` and `onStepChanged` drive it; `RawTourDetails` gives the
  card "Step 2 of 5", `next` (finishes on the last step), `back`, `skip`, the target's rect and the side used. The
  target is scrolled into view and followed through scrolls and resizes; steps glide, at once under Reduce Motion.
  Focus moves into the card (its first control, or one marked `autofocus`; the control that moved the tour on keeps
  it) and stays there, Escape skips, focus returns where it was; each step is announced and
  the screen behind is hidden from a screen reader. The barrier holds pointers unless the step's target is
  `targetInteractive`. `RawTourBarrier` cuts its spotlight on every renderer, the web's included.
- `RawDateTimeField`: a `RawDateField` and a `RawTimeField` in one frame and one value, sent once both are complete;
  each part keeps what was typed while the other is empty. The frame is focused while either part has the focus and in
  error out of range or inside a field in error. Where the two do not fit side by side (a narrow screen, 200% text) the
  time moves under the day, `runSpacing` apart, and a day wider than the field breaks after one of its separators as a
  `RawDateField` does ("12 /", "14 /", "2026"), in reading and focus order, right to left too.
- `RawDateTimePicker`: a day and a time in one surface with one commit, a popup's content. The builder lays out a
  `RawCalendarDatePicker` over `RawDateTimePickerDetails.calendar` and a `RawTimeField` on its `time`; both change
  a draft, `commit` sends it as one `DateTime` (null until complete; give it to the time field's
  `onEditingComplete` so Enter commits), `cancel` and Escape drop it.
- `RawRulerPicker`: a value picked on a scale of ticks that scrolls under a fixed indicator (a weight, an age, a tempo).
  A drag moves the scale, a fling coasts on and settles on a step, a mouse wheel or a trackpad moves it, each step
  crossed plays `RawHaptics.selectionChanged`. The values grow towards the reading end (mirrored right to left) or
  upwards. The keyboard and the screen reader work it as a slider (`RawValueHandle`): the arrows a step, Page Up and
  Page Down a major step, Home and End the ends, the value written by `format`. A key's change glides the scale there,
  without overshoot under Reduce Motion. `tickBuilder` draws each tick in view from `RawRulerTickDetails` (`isMajor`,
  `label`, `distance` from the indicator); `builder` frames the scale.
- `RawDialPicker`: the same picking round an arc (a thermostat, a volume knob). A press or a drag points the value at
  the pointer's angle and holds the nearer end past the arc; `RawDialDetails` gives the angles, `angleOf`,
  `valueAngle` and ticks as a `RawGauge`'s.
- `RawStat`: a figure with its name and how it moved. The builder draws it from `RawStatDetails`: the change without
  a sign and its `RawStatTrend`, `signedChange` ("+12%", "−3%", set in a left-to-right isolate so the sign leads in a
  right-to-left line too), and the `RawStatSentiment` its colour follows (`increaseIsPositive: false` where less is
  better). A screen reader hears one node: the name, then the figure, the move in words and what it is measured against
  ("Revenue, $12,400, up 12%, vs last month"). `RawStat.changeOf` writes the change between two numbers, as a share or
  a difference, in the reader's digits.
- `RawStat.valueParts` (`RawStatValuePart`, `.unit`): the figure as runs of figures and units ("15h 45m") so units
  can be set smaller on its baseline; the screen reader still hears `value`. `RawStat.footnote`, `history` and
  `historySummary`: a footnote line and the values of a micro chart. The chart is a picture; a screen reader hears its
  one-phrase summary and the footnote after the comparison.
- `RawStatValue`: the drawn figure, whose baseline becomes the stat's, so a `Row` of stats aligned by baseline lines
  up the figures where a name wraps. `fit` shrinks a figure too long for its tile (as `FittedBox` with
  `BoxFit.scaleDown`) and the baseline the stat reports with it; `alignment` places a fitted figure in its room, at the
  reading start by default.
- `RawChatMessage`: one chat message, incoming at the reading start or outgoing at the end. The builder draws it from
  `RawChatMessageDetails`: its `RawChatRunPosition` in a run of one sender's messages, its `RawChatStatus` (sending,
  sent, delivered, read, failed) in words, its time on the reader's clock and a retry for a failed one. A screen
  reader hears one sentence ("You, See you at six, 9:41 AM, Read") and finds "Try again" on a failed message.
  `RawChatMessage.runPositionsOf` and `breaksOf` work out the runs and the time headings from a list of messages.
- `RawPartWords`: a chat message's statuses and "You", a stat's "up 12%", "down 3%" and "no change", and a guided
  tour's "Step 2 of 5", "Next" and "Skip", in the 30 languages. `DefaultRawWidgetsLocalizations` holds them, as it
  holds `RawPickerWords`'.
- `RawHeatmap`: a grid of values shown as colour (hours by weekdays, a contribution calendar). The builder paints the
  cells from `RawHeatmapDetails` (`cellRect` in reading order, `fractionOf` for the colour scale, `valueAt`, the
  picked cell). A mouse shows the cell under it, a tap holds one, a finger scrubs a row; the arrows move a cell at a
  time past cells with no value, Home and End go to the row's ends (with Control, the grid's), Escape lets go. A
  screen reader hears the data in a sentence or the picked cell ("Mon, 9 AM: 4"), steps through the cells and is
  offered the data table, which `RawHeatmap.seriesOf` feeds.
- `RawGauge`: a `RawMeter` on an arc. `RawGaugeDetails` adds the arc's `startAngle` and `sweepAngle`, `angleOf`,
  `valueAngle`, ticks at their angles and the reading written by `valueFormat`, which a screen reader hears. Right to
  left the arc runs from the right (`matchTextDirection`).
- `RawChart.picking`: `RawChartPicking.nearest` makes a scatter. A pointer picks the nearest point in both directions,
  Up and Down go to the next and the previous series at its point nearest along x, and the x scale is rounded out so
  no point sits on the plot's edge. `RawChartPicking.alongX`, the default, is how a chart picked before.
- `RawChart.direction`: `Axis.vertical` runs x down the chart, top to bottom, and the values across from the reading
  start (bars as rows; mirrored right to left). Picking goes by the pointer's height, a vertical drag scrubs, Up and
  Down step the points (Home and End to the ends), Left and Right move to the series greater and less, and the readout
  and what a screen reader hears are as across. `RawChartDetails.direction` tells a builder; `positionOf` and the scales
  follow it. `Axis.horizontal` stays the default.
- `RawChart`, `RawPieChart` and `RawHeatmap` take `interaction` (`RawChartInteraction`, as `RawSliderInteraction`
  for a slider): `tapAndDrag`, the default and the behaviour so far, keeps taps and drags with the chart; `dragOnly`
  lets a tap or a click go on to what holds the chart (a card that opens on a tap) and keeps a drag's scrub;
  `tapOnly` picks and holds on a tap and lets a drag go on (a list that scrolls past a chart of rows, a page that
  swipes); `hoverOnly` lets both go on. A mouse's hover, the keyboard and a screen reader pick in each. `RawGauge`
  takes no pointer, so a tap on it already reaches its card.
- `RawContextMenu.mergeSemantics`: the region and its child are heard as one node, the child's words with the menu's
  "Show menu" and long press (a message, a file's tile). `RawContextMenu.regionLabel` names the region for a child of
  several controls. Without either, a child with its own node (a chat bubble) left "Show menu" on an unnamed node.
- `RawAdaptiveShell.extendBody` (both constructors): the body runs under the navigation (the bar, the header, the rail
  or the sidebar) instead of beside it, for navigation that floats over the page, as Material's `Scaffold.extendBody`
  and `extendBodyBehindAppBar` do. The body takes the whole shell and its `MediaQuery` padding on the navigation's side
  is the navigation's extent (the bar's height as much as shows while it springs away, the header's height, the rail's
  width on the reading start) or the safe inset when that is more, so a list scrolls its ends clear of the navigation.
  The body keeps its state as the option changes; a screen reader meets the navigation and the body in the same order.
  Defaults to false.
- `RawTextField.cursorOffset` (and `RawTextFormField`'s): where the caret is drawn from where the text puts it, passed
  to `EditableText.cursorOffset`. Null keeps the platform's: two device pixels to the left on iOS and macOS, as
  Material's and Cupertino's fields hard-code it, none elsewhere. A design system that keeps its caret on whole pixels
  gives `Offset.zero`.
- `RawTextMagnifier.filterQuality`: how the lens samples the text it enlarges. Flutter's `RawMagnifier` hard-codes
  `FilterQuality.high`, which smooths; `FilterQuality.none` keeps each pixel a sharp square, for a pixel-art lens. At
  any other quality the lens is ui_core's own, built as `RawMagnifier` is (the same spot, scale, shape, border and
  shadows). Defaults to `FilterQuality.high`, where the lens stays Flutter's `RawMagnifier`.
- `RawChartBounds`: keeps a chart inside the box it is given, whatever its size. With the room the chart wants nothing
  changes; with less height its plot gets shorter first, and what still does not fit is cut at the edge with no
  overflow error, down to a box of no size. Every design system here stands its charts in one.
- `RawControlBox.grownHeight`: a control's own height at the reader's text size, taller by what a line of its text
  gains, in whole pixels. Controls grown by the same style stay one height side by side, and large text never meets
  their edges.
- `RawScaleTick.labelStep`: how many ticks apart an axis's labels stand so that none touches the next: every one,
  every second, every third. A chart that leaves out labels one by one thins them unevenly.

### Fixed

- `RawCapCenter` (and so `RawLabel`) reported its child's baseline where the label was laid out, not where it is drawn
  (moved to centre its capitals), so in a `Row` aligned by `CrossAxisAlignment.baseline` a cap-centred label sat off its
  neighbours by the move (18 px for a 14 px label in a 48 px box), and a cap-centred figure in `RawStatValue(fit: true)`
  by the move's unshrunk part. Its baseline and dry baseline are now the label's as drawn. Every
  release since 2.0.0 had this fault.
- `RawDisclosure(maintainState: true)` kept a shut body built but lost its state on every open and shut (a field's
  typed text, a scroll offset): the body sat in a different set of widgets open and shut. It now sits in the same ones,
  offstage and without tickers while shut.
- A one-open accordion that keeps its open section (`collapsible: false`) no longer offers a screen reader
  Collapse on that section's header, which a press would not do.
- `RawChart`, `RawPieChart` and `RawHeatmap` build again when a font arrives, as a `Text` does, so `yLabelGutter` and
  a builder that measures its words take their new widths. On the web, where a font can arrive after the first frame,
  a gutter kept the fallback font's width until the chart's next rebuild.
- What sizes itself to its text (an `IntrinsicWidth` round a menu, a table's column, an `IntrinsicHeight` round a row)
  kept the old font's size when a font arrived after the first frame, and a rebuild didn't cure it: Flutter keeps the
  measure (flutter/flutter#195134). Under a theme with `RawRebuildWhenSystemFontsChangeMixin` it takes the new size.
- A `RawSwipeActions` row standing open kept its place when `actionExtent` changed under it (larger text, a font that
  arrives), so its actions were cut short or left a gap. It now moves with them.
- `RawLitEdge(inside: false)` drew its rim inside the outline on the web (CanvasKit and skwasm), over the part itself:
  the clip that keeps it outside came back without its hole. It is now one even-odd path, cut on every renderer. Every
  release since 2.0.0 had this fault.
- A scatter chart (`RawChartXAxis.linear` with points picked by the nearest) kept a point whose value fell on a round
  number on the very edge of its plot, half its mark outside. Its scales now leave a little room past such an extreme,
  as they already did for the others.
- `RawLinearScale`, and so every chart, threw for values past about 10¹⁹ and for a single value a step of 1 is lost
  in. It now scales, ticks and maps any finite values.
- On a touch screen in a web build, the browser's pointerleave after each lift reaches Flutter as a hover of kind
  touch, and no exit ever follows it. A touched toast stack paused its time for good, a chart picked the point under a
  lifted finger and kept it (`RawChart`, `RawPieChart`, `RawHeatmap`), a rating kept the touched preview, and a command
  palette, a list of options and a menu moved their highlight to the touched row. A touch's hover moves none of them now.
- `RawStatDetails.signedChange` (the change a `RawStat` shows with its sign) put the sign of a change worded in a
  right-to-left language at the left end, after its words. The sign now stands at the right, before the first word; a
  change in figures alone keeps its sign on the left.
- A `RawTabBar` that scrolls sideways (`isScrollable`) takes no scrollbar, as Material's `TabBar`: on a desktop the
  bar of the app's `ScrollBehavior` lay over the labels each time a chosen tab was scrolled into view. A vertical strip
  keeps it.
- `RawToolbar`: the control an arrow, Home or End lands on comes into view where the toolbar scrolls; the focus could go
  to one scrolled out of sight.
- A `RawTabBar` that scrolls (`isScrollable`) opens with its selected tab in view, and a row keeps it there as its
  width changes. Without `scrollInsets` it opened on its first tabs, whichever was selected.
- A row of `RawTabBar` tabs that fill, given only a least width (in a horizontal scroll view), shares it by need:
  evenly, but a tab wider than its even share keeps its own width and the others share what it leaves.
- `RawTour` followed its target only after its own overlay was built or the page scrolled, so when the page moved by
  itself while a step showed (a font or a picture arriving late, a list getting its items) the spotlight and the card
  stayed behind: in Arabic on the web, the fallback font landed after the tour opened and the light stood 35 pt off its
  row. While a step shows, the tour now looks again after every frame that happens anyway; it asks for no frame of its
  own.

## 3.4.0

A field's error reaches the controls inside it, and a control in error says so to a screen reader on its own node.
Nothing breaks.

### Added

- `RawInputDecorator.isErrorOf(context)`: whether the field round a control is in error (its `errorText` or
  `isError`, or a field round that one in error). A form field that wraps a design system's own text field, select,
  checkbox or picker puts that control in its error state, as Material's `TextFormField` hands its error to its
  `TextField`; the message stays the form field's. A control on a `RawButton` (a checkbox, a radio, a select's
  button, an upload's button) passes it as `RawButton.isError`.
- `RawInputDecorator.errorMarksInside`: whether a field's error puts the controls inside it in error too. True by
  default, so a form field still hands its error to the field it wraps. A group whose fields say for themselves which
  of them is wrong (a date's day, month and year boxes; a fieldset of choices) sets it false: the group shows its
  error, and a field inside is in error only by its own.
- `RawCarousel.slidePadding`: room round each slide inside its page, as for a slide's shadow that the page must
  hold. A slow swipe turns once it passes half the slide, not half the page: a design system that kept room round its
  slides inside each one turned only past half the page, so a swipe that turned every other carousel settled back.
  A fling turns as before.

### Fixed

- A control inside a field in error is in error too. `RawTextField`, `RawDateField`, `RawTimeField`, `RawOtpField`,
  `RawInputGroup` and `RawNumberField` add `WidgetState.error` to their states while a `RawInputDecorator` round
  them is in error, so a frame drawn from those states shows the error the field round it prints. A
  `RawInputDecorator` inside one in error is in error too (`RawInputDecoratorDetails.isError`), with no message of
  its own.
- A text field in error says it is invalid on its own node (`SemanticsValidationResult.invalid`; on the web,
  `aria-invalid` on its input), not only on the field's node round it. Where the field's node names a group and the
  text entry stands apart, a screen reader heard the error as a hint but not that the field was invalid. A text past
  `maxLength` is invalid too, as it is drawn, and so is a number field whose text does not read as a number.
- A date or time field inside a field in error carries `WidgetState.error` on its segments and frame and says it is
  invalid; it still says "out of range" only for a date out of range.
- A wheel picker's columns, a slider's and a range slider's thumbs (any `RawValueHandle`), a colour area, a rating and
  a segmented button's items inside a field in error carry `WidgetState.error` in the states they are drawn with,
  and each says it is invalid on its own node. A design system could not mark these nodes itself: ui_core builds
  them round what it draws. A read-only rating stays as it is.
- A `RawInputDecorator` inside another with nothing of its own to say (no label, error or help, not required), as a
  design system's own field round its number field under a form field, adds no node to the semantics tree and lets
  the outer field's words through. An unlabelled one with an error or help of its own hands a number field or a tag
  input's entry the outer field's name, then its own hint and the outer one.

## 3.3.1

Fixed; nothing breaks, and no API is added. Faults in where the pointer's cursor and the keyboard's focus show, most
of them on the web, where the engine turns the semantics tree into the page's own elements.

- A slider, a range slider, a split view's divider, a wheel picker, a rating, a colour area, a date or time field's
  part, a chart and a sheet's drag handle show the cursor they ask for on the web with semantics on. The engine lays
  an `<input type="range">` over each part that says increase and decrease, and a browser draws its own arrow over an
  input, so the grab, resize or click cursor under it never showed. ui_core adds one style rule to the page, once,
  that has those inputs take the cursor of what is under them. A design system's own slider gets it too, from the
  first part on the page that shows a focus through ui_core.
- A calendar's days no longer tell assistive technology they can be focused. The grid is the one stop and lights the
  keyboard's day; the days never take the focus. They said they could, and on the web each became a Tab stop of the
  browser's: past the last stop of the view, or in a popover, Tab landed on a day that nothing focused or highlighted.
  A day's node still says its date, that it is a button and whether it is selected, and still takes a press.
- A calendar highlights the keyboard's day only while the grid itself holds the focus. With the focus on a part inside
  the grid (a header's arrow) the day stayed highlighted, so two parts read focused; now the arrow alone does, as in
  Material's `CalendarDatePicker`. The grid's keys (the arrows, Home, End, Page Up and Page Down, Enter and Space) are
  its own too: pressed on a header's arrow they no longer move a day that is not shown as the keyboard's.
- A carousel and a scroll area show the focus the first Tab brings them. Each made what hears the input
  (`RawFocusShown`) at its first focus, after the key that brought it: on a page where no other part was hearing,
  that Tab went unheard and the slides or the area showed nothing until the next key, and a click's focus could show.
  Both make it as they mount. `RawFocusShown`'s example makes it in `initState`, and says why.
- A rating's and a chart's `WidgetState.focused` (`RawRating`, `RawChart`, `RawPieChart`) is on while their focus
  shows, as every other part's: after a key, not after a pointer's press. They followed the node's focus alone, so a
  focus that came with no key showed: on the web, a click on the page showed the focus of a rating that the browser's
  focus rested on.
- A one-time code (`RawOtpField`) takes the focus a browser or a screen reader gives its node, as a text field does:
  its node has the focus action. On the web the browser's focus rests on the node's own input as a route opens, or
  after a Tab of the browser's; what was typed there stayed in that input and never reached the code.

## 3.3.0

What the design systems need to leave Material: the platform its parts follow, Flutter's widgets' words without
flutter_localizations, a status-bar tap, and a text field frame that lays its hint as `InputDecorator` does. Nothing
breaks.

### Added

- `RawPlatformScope`: the platform ui_core's parts follow below it, as Material's widgets follow `ThemeData.platform`,
  for a preview that draws one platform's screen on another device, or a test. `RawPlatformScope.of` gives the
  device's platform (`defaultTargetPlatform`) where none stands above. Following it: `RawTextField`'s caret, force
  press, screen-reader focus, default handles, default `maxLengthEnforcement`, and its menu hidden by a drag on a
  desktop; `RawTextSelectionMenu`'s layout; the menu's words from `RawWidgetsLocalizations.of` (Apple's on iOS and
  macOS); `RawPageRoute`'s swipe back on iOS; `RawTapTargets.of`'s input, where the targets set none; and
  `RawHaptics.of`'s default long press. A text field's gestures and editing keys, its magnifier and spell check, iOS's
  own menu and shortcut labels stay the device's, as they do under Material.
- `RawWidgetsLocalizations.widgetsDelegate`: Flutter's `WidgetsLocalizations` (a reorderable list's moves, a text
  field's menu, search results, the reading direction) in ui_core's 30 languages, `flutter_localizations`' own
  translations, so an app on `WidgetsApp` needs no `flutter_localizations`. `RawWidgetsLocalizations.delegates` lists
  it with `RawWidgetsLocalizations.delegate`. An app's `GlobalWidgetsLocalizations.delegate` listed first still wins.
  `tool/ui_core_widgets_words.dart` copies the words after a Flutter upgrade.
- `RawStatusBarScrollToTop`: on iOS and macOS a status-bar tap scrolls the screen's primary scroll view to its top, in
  a second on `Curves.easeOutCirc`, as Material's `Scaffold` does, and only for the screen in front (its hit test at
  the window's origin). A design system's screen puts it round its body.
- `RawTextFieldDetails.maxLines`, `RawTextFieldDetails.expands` and `RawTextFieldDetails.style`: the field's lines,
  whether it expands, and the style it draws its text in, for its frame.

### Fixed

- `RawTextFieldHint` lays the hint as `TextField`'s `InputDecorator` does: in the field's text style under the hint's
  own (as `CupertinoTextField` draws its placeholder too), so a hint with no size of its own is the text's size; on as
  many lines as the field shows, cut short with an ellipsis (a hint's own `Text` still decides); and filling the
  height it is let be where the field expands.
- `RawTextField`'s diagnostics name `keyboardAppearance` and a field the user can't select as `TextField`'s do
  (`keyboardAppearance: Brightness.dark`, `selection disabled`).

## 3.2.1

Fixed; nothing breaks.

- A tap anywhere in a `RawTextField`'s builder reaches the field and places the caret, as in Material's
  `InputDecorator`. A `RawInputDecorator`'s label and a `RawInputGroup` in the builder asked for focus instead: a
  focused field lost focus as a mouse went down on the label, and on a desktop or the web the tap selected all the
  text. A `RawInputDecorator` in the builder names the field's own node, where it made a second node round it.
- A `RawTextField` with a `builder` listens to its focus node and controller once, not again at each build. Built
  once more as its route left, its controller already disposed by the code that awaited the route, it failed.
- `RawTextSelectionMenu` stays on the screen: where its bar fits neither above nor below the selection (a short view,
  a large text size), it takes the side with more room and moves in as far as it must.

## 3.2.0

A text field of ui_core's own: a design system needs neither Material's `TextField` nor Material's or Cupertino's
localizations for one. Nothing breaks.

### Added

- `RawTextField`: a text field on `EditableText` that behaves as Material's `TextField` (selection gestures, menu,
  handles and magnifier per platform, iOS's system menu, spell check, max length, autofill, restoration, semantics)
  and draws no decoration: its `builder` lays out the frame from the field's states (`RawTextFieldDetails`).
  `RawTextFieldHint` lays a hint as Material's `InputDecorator` does.
- `RawTextFormField`: a `RawTextField` in a form, as `TextFormField`; and `RawFormField.restorationId`.
- `RawTextSelectionControls`, `RawTextSelectionMenu` and `RawTextMagnifier`: plain handles, menu and magnifier,
  placed as Material's and Cupertino's are. A design system draws its own through them.
- `RawTextSelectionMenuBar`: the bar of the default menu on a phone, for a design system's own menu. It keeps one
  row and pages what doesn't fit, as Cupertino's toolbar does, with the previous and next controls you build.
- `RawWidgetsLocalizations`, in its 30 languages:
  - the menu's words (cut, copy, paste, select all, look up, search web, share, scan text, no replacements found):
    Cupertino's on iOS and macOS, Material's elsewhere, as Material's text field says them;
  - `remainingTextFieldCharacterCount`;
  - the other `MaterialLocalizations` words design systems read, under Material's names: the date range, date and
    time pickers' words, `popupMenuLabel`, `scrimLabel`, `closeButtonTooltip`, and `formatNarrowWeekday` (a
    month's column headers, Material's `narrowWeekdays`). Material's `formatShortDate` is `formatMediumDate`.

### Fixed

- British English, and the English of Australia, Ireland, India, New Zealand, Singapore and South Africa, say
  Material's words where they differ from American English's: "Dialogue", "Bottom sheet", "Look up", "Pop-up menu",
  "Start date", "End date".

### Moving to 3.2

Raise the constraint to `ui_core: ^3.2.0`. A class that extends `RawWidgetsLocalizations` gets the new words in
English; one that implements it adds them. To move a field off Material's `TextField`, build it on `RawTextField`
and draw its frame in the `builder`; ui_core's plain handles, menu and magnifier serve until you draw your own.

## 3.1.0

Nothing breaks: old names keep working, deprecated, until 4.0.0; `dart fix --apply` moves
your code. [Migrating](doc/migrating.md#moving-from-30-to-31) has every change and what to write instead.

### Added

- `RawTapTargets.material` (48 × 48 for a finger) and `RawTapTargets.cupertino` (44 × 44); the default stays 40 × 40.
- `RawButtonRole` and `RawButton.role`: what a screen reader hears a pressable as, with `checked` for on or off.
- `motion` (a `RawMotion`) on every part that took a `dampingRatio` and `stiffness`, and `closeMotion` on the routes.
- `navigationMotion` on `RawAdaptiveShell`.
- `RawMotionPolicy.springOf`: the spring a motion token runs as under the mode in force.
- Guides in `doc/` (styles, motion, shapes, colour, forms, shell, overlays, localization, accessibility, testing),
  shown on each API category's page.

### Changed

- The README is a short landing page; its long sections moved to the guides.
- The API docs use Flutter's words throughout, and every sample is laid out by `dart format`.
- `lib/fix_data.yaml` lists only `package:ui_core/ui_core.dart`; a design system lists its own libraries.

### Deprecated

- `RawButton`'s `button`, `link`, `tab`, `toggled` and `inMutuallyExclusiveGroup`: use `role`.
- The `dampingRatio` and `stiffness` pairs, and the routes' `closeDampingRatio` and `closeStiffness`: use `motion`
  and `closeMotion` (dart fix).
- `RawStyle`'s `fill`, `foreground`, `edge` and `overlay`: use `ButtonStyle`'s names (dart fix).
- `RawTapTargets.floorFor` and `floorOn`: use `sizeFor` and `sizeOn` (dart fix).
- `RawSelectOpenPlace.unlitChosen`: use `chosenNotHighlighted` (dart fix).
- `RenderTapTargetPadding.faceRectOf` and `faceRect`: use `visibleRectOf` and `visibleRect` (dart fix).
- `RawAccentFill.ink`, `lightInk` and `darkInk`: use `foreground`, `lightForeground` and `darkForeground` (dart fix).
- `RawKeylineRegion` and `RawKeylineFace`: no effect at run time; ui_core_test's checks take `faces:`.
- `RawCapCenter.knownCapHeights`: give a `RawTypeface` its cap height in a `RawTypefaceScope`.

## 3.0.0

One library, `package:ui_core/ui_core.dart`. The scaffold contract and the component checklist moved to
`ui_core_host` and `ui_core_inventory`; `ShellInsets` is `RawShellInsets`. Nothing a part draws or does changes.
[Moving from 2.x](doc/migrating.md#moving-from-2x-to-30).

## 2.2.0

Added `RawSlider`, `RawProgress`, `RawMeter`, `RawPagination` and `RawPageWindow`, `RawSelect`,
`RawDisclosure` and `RawAccordion`, and `RawFormField.forceErrorText`. Overlays can refuse to open or close
(`onOpenChangeRequested`). Recipes for a slider, a progress bar and pagination.

## 2.1.0

Added `RawCarouselController` and `RawSwipeActions.openFraction`. A turn the app makes is announced while autoplay
runs.

## 2.0.3

Fixed: reorderable list handles and a split view's divider hold their cursor for the whole drag, and a handle a drag
unmounts no longer sets state after dispose.

## 2.0.2

Fixed: a selected tab wider than its strip shows its start. Added `RawTabBar.scrollInsets` and
`RawTabBar.labelDirectionOf`.

## 2.0.1

Fixed: a toast covers no part kept clear, and `RawTypeface.apply` works on a packaged style.

## 2.0.0

Every design system can be customised by an app: `RawStyle` gains twelve slots, `RawStyle.from`, `RawGlyphs`,
`RawTypeface`, `RawMotion` and `RawMotionScope`, `RawThemeExtensions`, style slots and new painting
(`RawCornerStyles`, `RawDashedBorder`, `RawLitEdge`, `RawPattern`). [Moving from 1.x](doc/migrating.md#moving-from-1x-to-20).

## 1.0.1

Fixed: one scrollbar in a scroll area on desktop.

## 1.0.0

The first stable release. Added `RawCapCenter.capHeightFactorOf`; fixed the cursors of a field's label and of date
and time fields; docs for building a design system without Material.

## 0.9.0

Fixes the API for 1.0.0: behaviours named for what they do (`RawRadioGroupTraversal`, `RawTooltipFocusTrigger`,
`RawTapTargetPadding`, `RawRoutePresentation`), builders that take a details object, private render objects, and
all libraries under semantic versioning. [Moving from 0.8](doc/migrating.md#moving-from-08-to-09).

## 0.8.9

Toasts step aside while a modal route stands over the page.

## 0.8.8

A bottom sheet covers a page's footer and stands on the shell's bar only; a popover keeps clear of the shell's
navigation only. Fixes to toasts, swipe actions and `RawValueHandle` focus.

## 0.8.7

A sheet stands on the shell's bar; a popover open on a destination's page holds Back.

## 0.8.6

Dates follow the app's locale, as Material's do, with one documented way to write an app's own. A popup leaves the
shell's bar in place.

## 0.8.5

Added `RawCorners` (a step per corner, mirrored right to left), `RawStyle.corners` and `RawCornerScale.borderOf`.

## 0.8.4

Added `RawShapeScheme`, `RawCornerScale` and `RawCornerBorder`, for design systems that open their shapes to an
app.

## 0.8.3

A part shows its focus on Tab after a mouse has moved, on a touch platform. `RawAdaptiveShell.branches` takes a
`transitionBuilder`.

## 0.8.2

Fixed: Tab reaches `RawAdaptiveShell.branches`' navigation from a page with nothing to focus.

## 0.8.1

Added `RawButton.mergeSemantics`.

## 0.8.0

`RawAdaptiveShell` gains `RawNavigationMode.top` and `modeForWidth`, keeps its navigation in the semantics tree
under a pushed page, and steps the bar away under one. Added `RawFocusShown`, `RawNamedPalette` and
`RawToasterKeepClear.edge`; removed the `Design*` names deprecated in 0.7.2.

## 0.7.2

Added `RawPickerWords`. Deprecated the `Design*` names renamed `Raw*` in 0.6.0.

## 0.7.1

Added `RawPalette`, `RawNeutralTones` and `RawHct`, palette maths in Material's HCT colour space.

## 0.7.0

The minimum tap target for a finger is 40 × 40 (was 44). Added `RawChipGroup`; `RawPageRoute` and `RawPage` move
the page under them out as they come in.

## 0.6.1

Added `RawTimeFormatting`; toasts keep clear of a part that stands on another one kept clear.

## 0.6.0

The `Design*` names are `Raw*`. Added `RawPage`, `RawBottomSheetPage` and `RawModalRoute.closeOnEscape`;
calendar days are at least the minimum tap target.

## 0.5.6

The adaptive shell keeps toasts clear of its navigation only as a bar.

## 0.5.5

Added `RawPopover.role`. A popover its `positionDelegate` places is sized by the bounds it keeps to, and one closing
takes no pointer or focus.

## 0.5.4

Added `RawTabGroupTab.order` and `RawReorderItemDetails.buildHandle`; a required field with no label is named by
its control.

## 0.5.3

`RawTagInput` inside a `RawInputDecorator` reads as one field.

## 0.5.2

Added `RawModalRoute`, a modal page that is not heard as a dialog, and `RawPopover.positionDelegate`.

## 0.5.1

Semantics fixes for toasts, the adaptive shell and a tag input in a field.

## 0.5.0

Added `RawActionBar`, `RawRovingFocusGroup`, `RawTabGroup`, `RawToasterKeepClear` and
`RawPopoverPlacement.fit`; required and invalid fields say so to a screen reader.

## 0.4.2

Fixed: a page drawn afresh over a Flutter framework that lives on (a widget-preview host) no longer fails its first
focus-showing part.

## 0.4.1

A list opens below its field while there is room; `RawMenuEntry.isDestructiveAction`.

## 0.4.0

Renames toward `Raw*`; a toggle button reads as a selected button; a mouse press shows at once in a scroll view;
added `RawRovingFocusIntent` and `WidgetState.dragged` on a drag.

## 0.3.4

A checkbox, switch or radio built on the pressable says its role; a radio group of custom radios is one tab stop.

## 0.3.3

Accessibility fixes for date and time fields, the colour picker, sliders and number fields.

## 0.3.2

Focus shows as a browser's `:focus-visible` shows it; a value handle shows the grab cursor.

## 0.3.1

Keyboard and semantics fixes for charts, comboboxes, menus, reorder handles, number fields and dialogs.

## 0.3.0

Added overlays at a point, context menus, tooltips, shortcut labels, dialog, bottom and side sheet routes on
springs, tabs, the adaptive shell, list and detail, haptics, a wheel picker, date, time and number fields, ratings
and charts. Removed `alignment.dart`, now in ui_core_test.

## 0.2.2

Compiles on Flutter 3.50.

## 0.2.1

Focus goes back to a menu's anchor when it closes; iOS's Reduce Motion is honoured.

## 0.2.0

ui_core's own text in 30 languages; tap targets, density, spacing and per-part styles; the first design checks; many
behaviour fixes.

## 0.1.0

First release: 24 headless behaviours, the press and the value handle they are built on, `RawControlBox` and
`RawCapCenter`.
