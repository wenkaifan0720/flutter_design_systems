## 5.4.2

### Fixed

- `LedgerCommandPalette.show` opens in the theme round the button that opens it. It took the app's, so a page or a part
  under a `LedgerTheme` of its own opened a palette in another one.
- `LedgerSettingRow`: a value too long for a line keeps the text size, wrapping under the title, and starts where the
  title starts. It was shrunk to fit the line, so at 200% text it stayed as small as at 100%. A value with room at the
  leader's end looks as it did.
- A label that ends in an ellipsis keeps the feet of its letters: in buttons, tab bars, menus, search and the date range
  picker's month. Its line cut them off. Labels that fit look as they did. Asks for ui_core ^3.12.0.

## 5.4.1

### Fixed

- A `LedgerRow` that presses lights up whole with a control in `trailing`: its press, hover and focus run under the
  control to the row's end. They stopped short of it. The control keeps its place, its own press and its own name for a
  screen reader.

## 5.4.0

### Added

- `LedgerDateRangeField`: a range of days in a form field, as `LedgerDateField` is for one day. The field shows the
  range ("Sep 7 – Dec 18, 2026"), and a press opens the month in a sheet, where Done takes the range once both ends are
  set.
- `LedgerDisclosure.open`: whether it is open, for a page that keeps that itself. A press calls `onChanged` and the page
  sets `open`, so the page can also close it, as when a choice inside it is made.
- `LedgerDateRangePicker.spanLabel` writes the length of the range in the app's own words, from the nights between its
  ends ("4 days", "٤ أيام"). `unit` only puts a fixed word after the figure.

### Fixed

- `LedgerDateRangePicker`'s band between the two ends shows in a sheet and a dialog. It was the same colour as their
  paper.
- `LedgerDateRangePicker`'s band is unbroken from day to day. A pale line could show between two days.
- `LedgerDateRangePicker` draws no band while the pointer is still on the first day chosen. Half a band stood beside it.
- `LedgerDateRangePicker` keeps the length of the range to a third of its row, wrapping there. At twice the text size it
  ran past the row's end.
- A screen reader hears the words of `LedgerInputGroup`'s add-ons after its name. They were left out, so a figure in
  hours was read as a bare number.

## 5.3.0

- `LedgerComposer` and the fields that type in `LedgerTextInput` say on their node that they take typing, as a text
  field's does. Saying nothing of it, on the web they were a disabled input: with a screen reader on, a click left the
  browser's focus on the page and typing went nowhere.
- `LedgerScreen`'s footer band keeps the page's sides on a phone, a page's own padding included; it kept the 24 gutter,
  out of line with a form that sets 20.
- `LedgerStepper`'s rings stand at their targets' ends, so the last ends on the line's end as a field's acts do;
  centred, it fell 4 to 6 short.
- `LedgerTextArea`'s first line stands as far under its label as a text field's line; its paper began 8 higher, the
  label tight on the words.
- `LedgerComposer`'s send ring stands on its one line's middle; it sat 3 low, at the foot of the box. As the words grow
  it keeps to the last line.
- LedgerPageDots keeps one even gap round every dot: where the dots take a tap, the current page's longer dot had less
  room either side than the others, and the row stood off its centre.
- `LedgerDateField`: a day on a form's line, written as a text field is. Its label sits above, the day in the field's
  words on the line with a calendar glyph at its end, ruled under as a field is. A press raises the month in a sheet, as
  the picker's day pill does, and Done sets the day. Among text fields it stands as one of them, where the compact
  picker's dot leader and pill read as a line of another kind.
- `LedgerBreadcrumb`: a way back carries the slash after it inside its target. The room a short step's target needs past
  its words now falls after the slash, so the slashes stand evenly between the steps (a short first step stood 22 from
  its slash, against 12 elsewhere).
- `LedgerPageDots`: a page not shown is a mark in the third text colour, at least 3:1 on the paper and on a sheet, day
  and night. The rule's colour read 1.3:1 by day and 1.5:1 by night.
- `LedgerFileUpload.dragging`: an app that takes drops sets it while a file is over the slip, and its paper takes the
  pointer's wash and its rule and words turn to the text colour, as under a pointer.
- `LedgerToggleRow.check`: the switch row with a `LedgerCheck` at its end in the switch's place, the whole row ticking
  it, heard as one checkbox, so a thing ticked off stands among switch rows as one form.
- `LedgerRow.opensInPlace`: a row whose `onTap` opens something on the page (a dialog, a viewer) is heard as a button,
  not a link.
- `LedgerStepper`: its two rings stand at least 8 apart on any tap floor. On a pointer's floor, smaller
  than a ring, they met.
- `LedgerMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.2.1

- Rubrics, legends and initials printed in capitals follow the language in force: a Turkish or Azerbaijani i keeps its
  dot (İ), and Greek capitals drop their accents. `ledgerText` reads it with `upper` (a Text's own locale first),
  `ledgerSpanOf` and `LedgerFormat.initials` take an optional `locale`. A screen reader hears the words as written. Asks
  for ui_core ^3.7.0.
- `LedgerLocalizations` carries the words Ledger's parts still wrote in English: a range's From, To and nights, a week's
  days and how they stand, a timeline's states, a back key's "Back to", a page's key, an avatar stack, a wordmark's
  link home, a note's and a badge's unread, a day's net, a file's remove key, a bell, a search's filters and a pie's
  Total. With none of the app's, another language gets ui_core's words where it has them (From and To, Back, the
  page's place, the days, a file's size in its units and remove key), and a pie shows its whole without a word, as
  before.
- With no Ledger words of the app's, another language hears ui_core's words for more of Ledger's own: a date picker's
  label, a busy action bar, a data table's page box and a pull to refresh's words (its line is set smaller rather than
  cut where the language's word is longer than the line at a large text size). An app's own words still win; English
  is unchanged.
- `ledgerLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- A focused `LedgerCarousel`, `LedgerScrollArea` and toast take the accountant's double rule beneath them, as every
  other part does. Before, a 1.5 px frame ran round each.
- New `LedgerAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `LedgerDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader hears
  its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `LedgerFieldset` and `LedgerCheckboxGroup<T>`: controls that answer one question share one legend, one note and
  one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `LedgerToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right to
  left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text field
  keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- `LedgerIconButton` takes `selected`: on, a toggle is filled in the text colour with its glyph in the paper, as a
  chosen filter pill, and a screen reader hears it pressed. A letter for a glyph ("B") takes the glyph's ink too.
- A `LedgerDisclosure` line's hover and a labelled `LedgerCheckbox` line's hover and press stand 14 past the words and
  the box on each side, as far as above and below them; the words, the box and the line's hairline stay on the column's
  keylines. The words and the box touched the fill's start.
- New `LedgerStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
- `LedgerStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `LedgerMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- `LedgerGauge` is built on ui_core's `RawGauge`. Its API, its drawing and what a screen reader hears (its label and
  the share spent) are unchanged.
- New `LedgerHeatmap`: a grid of values as engraved squares, hatched closer the greater the value and solid at the top
  of the scale; the picked cell framed in the accent on a ruled slip. A mouse shows the cell under it, a tap holds
  one, a finger scrubs along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's
  ends (with Control or Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence
  about the data, or the picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own
  cell. Built on ui_core's `RawHeatmap`.
- New `LedgerScatterChart`: points against two scales as an engraving: ink rings, squares, triangles and diamonds on
  dotted rules over a double ink rule; the picked one solid in the accent. Each series has its own mark as well as its
  own ink. A mouse shows the nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left and Right step
  through a series' points and Up and Down move between series. A screen reader hears `semanticLabel` and a sentence
  about the data, or the picked point, and Show data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `LedgerRulerPicker`: a value picked on a ruler, ruled ticks, the value over the scale in the ledger's figures and
  a double rule in the accent over the middle, as under a total. A drag moves the scale and a fling coasts onto a step.
  It is one Tab stop: the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and
  End go to the ends, and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `LedgerDialPicker`: a value picked on a printed instrument dial, a fine-ruled scale round two thirds of a turn
  with its figures inside the rules, a band hatched from the least value to the picked one and a hairline needle; the
  value stands in the scale's open foot, a double rule under it while the keyboard's focus is on it. It grows with the
  text. A press or a drag points it at the pointer; the arrows, Page Up, Page Down, Home and End step it, and a screen
  reader hears a slider. Built on ui_core's `RawDialPicker`.
- New `LedgerDateTimePicker`: a day and a time written on one ruled line, the figure the keys are on struck on the
  text colour, the rule doubling while the keys are in it; the calendar act at the line's end raises the month and the
  time in a sheet, where Done sets both. Each figure is a stop the arrows step and digits type; Done sets the day and
  the time at once, Cancel or Escape leaves the value as it was. Built on ui_core's `RawDateTimeField` and
  `RawDateTimePicker`. Where the day and the time do not fit on one line (large text, a narrow phone), the time goes
  under the day, and a day wider than the field breaks after a separator.
- New `LedgerTour` and `LedgerTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is a slip of the ledger's paper, Next the filled
  button. Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when the
  tour ends; a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and
  nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is
  exported with the parts.
- `LedgerScatterChart` and `LedgerHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- The months under `LedgerNetWorthChart`, `LedgerMonthBars` and `LedgerGoalChart` thin out evenly from the current one
  where they don't all fit, never one over the next.
- Counts on `LedgerTabs`, `LedgerChip`, `LedgerBadge`, `LedgerBell` and `LedgerSearchEntry` are written and read in
  the reader's digits (١٢ in Arabic).
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `LedgerMonthBars` with no bracket and no marks fills its plot, where it kept about 60 px empty over the bars; the
  name of a chart's topmost line stays inside the chart.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's marked row.
- `LedgerRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- A `LedgerChip`, `LedgerPill`, `LedgerTag` or `LedgerMoreLink` label wider than its line ends in an ellipsis; it ran
  past the edge.
- A `LedgerDisclosure`'s `note` shares the line with the title and wraps when it is long; a long note ran past the edge
  and pressed the title into a column one letter wide.
- `LedgerGauge`'s `paceLabel`, `startLabel`, `budgetLabel` and `endLabel` stay on the row, clear of each other, and end
  in an ellipsis when they are long.
- In a right-to-left language `LedgerComposer`'s padding and `LedgerWatermark`'s place mirror.

- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `LedgerToolbar` longer than its room scrolls with no scrollbar over its buttons.
- A `LedgerTabs` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower; it
  opened on the first tabs, the chosen one out of sight.
- Buttons, split buttons, chips, text, search and number fields, input groups, selects, multi-selects and their tags,
  the command palette's field and the date and time field grow with the reader's text. They kept close to their own
  height while the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that
  tell it from another. Each takes the room its line gains, so the controls of a row stay one height, and at the
  normal text size each is as tall as it was.
- Each step of a `LedgerTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `LedgerRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- A `LedgerRow` stands as tall as its lines in a loose box, and so does a `LedgerSwipeActions` round it: a swipe
  uncovers an action as tall as the row. In a box with room to spare (a page's middle, a preview) the row took all of
  it, and a swipe slid in a page-tall action.
- `LedgerField` takes `errorText`, written under it in the danger ink as a text field writes its error. Its typed line's
  rule turns to the danger red, and a control in its `child` (a checkbox, radios, a select, a date picker, any field)
  shows its own error state; a screen reader hears the field as invalid, the error as its hint.
- `LedgerRadio` takes `isError`: its ring and dot in the danger red, heard as invalid.
- `LedgerDatePicker`, `LedgerDateRangePicker` and `LedgerFileUpload` take `errorText`, written under them. A date
  picker's pills, or its calendar's closing rule, turn to the danger red; the range picker's months close on the danger
  rule; the file slip's dashes turn to the danger red. Each is heard as invalid.
- A `LedgerStepper` at its default figure size shows its `errorText`: the error under the sum in the danger ink, its
  rings in the danger red, heard as invalid with the error as its hint. Before, only a field-size stepper drew it, and
  a figure in a `LedgerField` in error showed nothing.
- `ledgerTotalRule` takes a `color`.

## 5.0.1

- Every part that takes a press answers the mouse pointer: its paper and its marks go a shade toward the text colour,
  lighter than a press, and a press goes as far past it as it goes on a touch screen. Before, only a filled button, a
  toggle and a few rows' marks changed.
- A button answers the pointer in its own ground, as it did: a filled one lifts a tenth toward its words. A ringed
  one's paper takes the pointer's wash as deep as any other part's; its wash was too faint to see.
- A split button's halves, a slider's and a range slider's knob and a day of a date range answer the pointer the same
  way. A day of a date range now shows a press.
- In an open select or menu, the option the keyboard is on is washed across its row, as under the pointer, and keeps
  the double rule under its words.
- A reorderable row's grip shows the keyboard's focus: the double rule under it. Tab reached the grip before and
  nothing showed.
- In the date range picker the keyboard's day wears the double rule under its round, as a focused day does in the
  calendar. It was drawn with a ring, which today wears already, so with the keys on today nothing showed.
- The calendar's days are one stop for the keyboard, as the range picker's months are: the arrow keys move the
  keyboard's day (Home and End to the week's ends, Page Up and Page Down by a month), which wears the double rule
  under its round, and Enter or Space picks it. Before, every day was a Tab stop of its own and the arrow keys moved
  nothing. A day's node still says its date, that it is a button and whether it is chosen.
- A held date picker's days say they are disabled and take no press. They said they could be pressed, and did nothing.
- On the web the slider shows its own cursor from the start. The browser's arrow showed over it until a part had
  been focused once.
- On the web a Tab onto the slider shows its double rule. The slider's node now says the focus and takes it; before,
  the browser's focus stood on the slider and nothing showed.

## 5.0.0

Ledger stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on ledger_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `ledger_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** ledger_ui depends on ui_core, lucide_icons_flutter and intl alone. An app that
  uses Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`LedgerApp` and `LedgerTheme` no longer install Material's and Cupertino's words.** Ledger's parts need none.
  An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  LedgerApp(
    currency: 'EUR',
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const NotesPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **`LedgerPageRoute` is no longer a `MaterialRouteTransitionMixin`.** It plays Ledger's motion as before, is a route's
  scope to a screen reader as before, and plays the page under it out as Material's did; it no longer has the mixin's
  `includeRouteSemantics`. A `LedgerPage`'s route is the same.
- **The `platform` of `LedgerApp` and `LedgerHost` is ui_core's `RawPlatformScope`.** Given one, the app or the host
  puts it in force below it, and Ledger's platform behaviour follows it: a scroll's physics and bar, a page's motion and
  its swipe back, and now a text field's handles, lens and menu and a tooltip's height too (4.x gave those the
  device's). Without one, the platform above it, else the device's. Gestures stay the device's. An app that read the
  host's platform reads `RawPlatformScope.of(context)`.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `LedgerThemeData`: `sealInk`, `hatchInk`, `face`, `serifFace` and `monoFace` (`sealColor`, `hatchColor`,
    `fontFamily`, `serifFontFamily` and `monoFontFamily`); on `LedgerThemeData.from`, `ink:`, `nightPaper:`, `nightInk:`
    and `nightAccent:` (`text:`, `darkPaper:`, `darkText:` and `darkAccent:`). The constructor takes `sealColor` and
    `hatchColor` as required and `LedgerThemeData.from` takes `text` as required, as 4.1 asserted one of each pair.
  - `LedgerChromeMetrics`: `sideAct`, `sideActText`, `sideActRingGap`, `sideActRing`, `toastAct`, `toastActPad`,
    `densityFloor` and `sealTurnInk` (`sideAction`, `sideActionText`, `sideActionRingGap`, `sideActionRing`,
    `toastAction`, `toastActionPadding`, `minimumControlHeight` and `plainSealTurn`).
  - `LedgerNavItem.act` and `actLabel` (`LedgerNavItem.action` and `actionLabel`); `LedgerSheetAct`
    (`LedgerSheetAction`, now the class itself), and `acts` on `LedgerActionSheet` and `LedgerActionSheet.show`
    (`actions`, now required).
  - `LedgerMediaGround` (`LedgerMediaBackground`), `LedgerStamp.ink` (`color`), `LedgerMoreLink.words` (`child`),
    `LedgerDelta.words` (`details`), `wordsOf` on `LedgerTextField` and `LedgerFilters` (`textStyleOf`) and
    `ledgerWidgetsWords` (`ledgerWidgetsLocalizationsDelegate`, itself deprecated in 5.0.0).
  - In `ledger_parts.dart`: `LedgerFace`, `LedgerStateFace`, `LedgerShellFace` and `LedgerOptionWords` (`LedgerSurface`,
    `LedgerStateSurface`, `LedgerShellDestination` and `LedgerOptionLabel`); `LedgerFaceStyle` (`LedgerSurfaceStyle`,
    now the class itself, with `foregroundColor` required); the `ink`, `ground`, `wash` and `washes` members
    (`foregroundColor`, `decoration`, `borderRadius` and `showsOverlay`); `LedgerImpression.ink` (`color`, now
    required); the `RawStyleOf` helpers `wordsOver`, `words` and `inked` (`textStyleOver`, `textStyleIn` and
    `themeOver`); `ledgerWordsOf`, `ledgerInk` and `ledgerInkedLine` (`ledgerTextOf`, `ledgerWithOpacity` and
    `ledgerStrokedLine`).
  - `ledgerMaterialWords` and `ledgerCupertinoWords` (deprecated in 4.1.0 as going in 5.0; `dart fix` has no replacement
    for them), with `ledgerPlatformWordsUnder`, which gave them: an app's own Material or Cupertino widgets take their
    delegates from the app, as above.

### Also in 5.0.0

- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- **Deprecated:** `ledgerWidgetsLocalizationsDelegate`, which ui_core's `RawWidgetsLocalizations.widgetsDelegate` now
  covers (`LedgerApp` gives it); `dart fix --apply` replaces it. It goes in 6.0.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `LedgerThemeData`: `sealInk` and `hatchInk` are `sealColor` and `hatchColor`; `face`, `serifFace` and
    `monoFace` are `fontFamily`, `serifFontFamily` and `monoFontFamily`; on `LedgerThemeData.from`, `ink:`,
    `nightPaper:`, `nightInk:` and `nightAccent:` are `text:`, `darkPaper:`, `darkText:` and `darkAccent:`.
  - `LedgerChromeMetrics`: `sideAct`, `sideActText`, `sideActRingGap`, `sideActRing`, `toastAct`, `toastActPad`,
    `densityFloor` and `sealTurnInk` are `sideAction`, `sideActionText`, `sideActionRingGap`, `sideActionRing`,
    `toastAction`, `toastActionPadding`, `minimumControlHeight` and `plainSealTurn`.
  - `LedgerNavItem.act` and its `actLabel` are `LedgerNavItem.action` and `actionLabel`; `LedgerSheetAct` is
    `LedgerSheetAction`, and `acts` is `actions` on `LedgerActionSheet` and `LedgerActionSheet.show`.
  - `LedgerMediaGround` is `LedgerMediaBackground`; `LedgerStamp.ink` is `color`; `LedgerMoreLink.words` is `child`;
    `LedgerDelta.words` is `details`; `wordsOf` is `textStyleOf` on `LedgerTextField` and `LedgerFilters`;
    `ledgerWidgetsWords` is `ledgerWidgetsLocalizationsDelegate`.
  - In `ledger_parts.dart`: `LedgerFace`, `LedgerFaceStyle`, `LedgerStateFace`, `LedgerShellFace` and
    `LedgerOptionWords` are `LedgerSurface`, `LedgerSurfaceStyle`, `LedgerStateSurface`, `LedgerShellDestination`
    and `LedgerOptionLabel`, with `ink`, `ground`, `wash` and `washes` as `foregroundColor`, `decoration`,
    `borderRadius` and `showsOverlay`; `LedgerImpression.ink` is `color`; the `RawStyleOf` helpers `wordsOver`,
    `words` and `inked` are `textStyleOver`, `textStyleIn` and `themeOver`; `ledgerWordsOf`, `ledgerInk` and
    `ledgerInkedLine` are `ledgerTextOf`, `ledgerWithOpacity` and `ledgerStrokedLine`.
- **Deprecated, going in 5.0:** `ledgerMaterialWords` and `ledgerCupertinoWords`: the look's parts no longer read them.
  Until 5.0 the app and the theme still give them to your own Material or Cupertino widgets; from 5.0 those take
  flutter_localizations' delegates.
- Dates, times and plain numbers come from ui_core's `RawWidgetsLocalizations`. `intl` stays for one thing: money in the app's currency, with the currency's symbol, its place and its minor digits for the reader's locale.
- The full-screen sheet page opens on a `LedgerPageRoute`, Ledger's own page route.
- The slider shows its focus as every other part does (ui_core's `RawFocusShown`): after a key, not after a click.
- The API docs use plain Flutter words: text colour, surface, typeface, background, overlay, border, action, light and dark mode.
- **Text fields on ui_core.** `LedgerTextField` and every Ledger part that takes typing are ui_core's `RawTextField`,
  with Ledger's own copy and paste menu (`LedgerTextContextMenu`: the menu's words on its paper, a pointer's row
  underlined, one line on a phone that pages what doesn't fit, a list on a desktop), selection handles
  (`LedgerTextSelectionControls`: a dot of the accent ink on a hairline stem) and lens (`LedgerTextMagnifier`), light
  and dark. The text, the caret and the rule are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Ledger.** `LedgerTheme` no longer puts a Material `Theme` under its parts: the menu's words, and
  the count a screen reader hears under a text area ("12 characters remaining", the real count in every language), come
  from ui_core's `RawWidgetsLocalizations`. Ledger's own routes (`LedgerApp`, `LedgerPageRoute`) change pages as before;
  an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: ledgerPageTransitions)`.
- **`LedgerApp` and `LedgerTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app gives
  none, they give an app's own Material or Cupertino widgets Material's and Cupertino's words, in the app's language
  where material_ui and cupertino_ui translate it. 5.0 stops giving them: an app that uses Material or Cupertino widgets
  adds their delegates itself.
- **Ledger's routes on their own.** `LedgerPageRoute` and a `LedgerPage`'s route lay the page down in Ledger's motion
  whatever theme stands above them, and `LedgerHost` no longer puts a Material `Theme` over the app's pages.
  `LedgerHost.platform` still sets a scroll's physics, a page's motion and its back gesture; a text field follows the
  device's platform. Ledger's dialogs, sheets, toasts and screens no longer stand on a Material.
- **material_ui and cupertino_ui until 5.0.** ledger_ui depends on ui_core ^3.2.0, lucide_icons_flutter, intl (money,
  above), material_ui (the page routes' `MaterialRouteTransitionMixin` and the deprecated `ledgerMaterialWords`) and
  cupertino_ui (the deprecated `ledgerCupertinoWords`), the two delegates `LedgerApp` and `LedgerTheme` give.

## 4.0.0

Ledger on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await ledgerLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** ledger_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing ledger_ui draws or does changes. Take `ledger_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no ledger_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **A typeface without its `capHeight` centres on Inter Tight's capitals.** ui_core 3.1 retires its table of known faces, so the theme no longer reads it: give the face's `capHeight` (`RawTypeface(family: 'Inter', capHeight: 0.727)`), or load it with `RawTypeface.fromAsset`, which reads it from the font file.
- **`ledger_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:ledger_ui/ledger_parts.dart`. `LedgerChromeMetrics`, `LedgerPage` and `LedgerSheetPage` keep their names and come from `package:ledger_ui/ledger_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `ledger_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`ledgerInventoryParts`, `ledgerInventoryFills`, `ledgerInventory`, `LedgerInventoryGallery`, `LedgerTabItem`, `LedgerPresentation` and `LedgerPreview` are gone.** An app's navigation is `LedgerAppShell`; the preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `LedgerHost(platform:)` and `LedgerApp(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the device's. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
- **A `LedgerPressable` in a group (`inMutuallyExclusiveGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.1

- A slider's cursor follows its state; an off date picker's wheels are off; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- 2.0: make Ledger yours; every part honours its style, as Material's do; the book's marks, as options on the theme;
  five presets, as code to copy; faces, glyphs, motion and extensions are the theme's; words as widgets; nothing is
  held to a band; colours as given; the composer's kind; words are widgets; `LedgerDensity` is ui_core's `RawDensity`.

## 1.0.0

- One palette in the package; glyphs are widgets; one choice takes a value; form fields; paper stays near the page;
  an app's own faces; one enum per meaning; one way to show an overlay; the banking demo's parts leave the package;
  glue leaves the main library; smaller removals; a carousel's arrows point the reading way.

## 0.10.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets; `ledger_host.dart`
  and `ledger_parts.dart` follow semantic versioning; a masthead's title breaks no word; terracotta's danger by day is
  a crimson with a rose wash, apart from its terracotta accent.

## 0.9.1

- Needs ui_core 0.8.7; `LedgerHost` takes a `density` beside its `palette` and `brightness`; `LedgerTextField`'s doc
  says what a form does to it.

## 0.9.0

- Needs ui_core 0.8.6; shapes an app can change, within Ledger's laws; a part's own corners; every part with an
  outline it takes a style for reads them; a palette changes the colours only; the gallery's Overview shows a slip and
  a button with corners of their own.

## 0.8.0

- Requires ui_core 0.8.2; `LedgerNavigationFrame` is `LedgerAppShell`, the name every look's shell takes; new
  `LedgerAppShell.branches`; `LedgerHost` and `LedgerMediaGround` are in `package:ledger_ui/ledger_ui.dart`, the one
  import an app needs; a control's `label` that was only spoken is `semanticLabel`; removed what 0.7.0 deprecated.

## 0.7.1

- By day `terracotta`, `indigo` and `verdigris` write in their accent's hue, so the presets read apart by their words.

## 0.7.0

- Requires ui_core 0.7.2; a sixth preset, `prussian`; `LedgerThemeData.from` builds the night of a day book;
  `LedgerSwipeActions` lays no paper of its own under its row.

## 0.6.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a multi-select's text entry under its tags is as tall as a tag, the touch
  floor; a multi-select's runs of tags stand in the field's line as one run does, centred.

## 0.5.0

- Needs ui_core 0.5.1; parameters take the names Flutter gives the same thing; removes the members deprecated since
  0.2.0 and 0.4.1, which the package no longer used; a multi-select's help and error are read on its field;
  diagnostics name `displayStringForOption` and `onSelectionChanged` as the parameters are named.

## 0.4.1

- Needs ui_core 0.4.1; the blank page's words stand on its rules; `LedgerEmptyState`'s green margin crosses the
  rules in one ink; `LedgerTextArea`'s hint and first line stand on its first line; a held filled button shows the
  press past its hover, with or without a pointer.

## 0.4.0

- Needs ui_core 0.4.0 and Flutter 3.47; `LedgerRadio` is a Flutter `RawRadio`; `LedgerTooltip` is Flutter's
  `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.3.3

- A pressed control stays where it is drawn; filled buttons no longer cast a shadow; the tab bar's Move disc no
  longer casts a shadow; a held menu command's underline thickens; deprecates `LedgerChromeMetrics.pressSink`, which
  the package no longer uses; the example bank is named Wren, and the test files are named for what they check.

## 0.3.2

- `LedgerStepper` and `LedgerPieChart` no longer assume money; `LedgerPieChart` speaks the reader's language.

## 0.3.1

- `LedgerTabs.children` displays swipeable pages and gives each panel its tab's accessible name;
  `LedgerStepper.format` formats quantities and their screen-reader values; `LedgerStepper(size:
  LedgerStepperSize.field)` is a form's number field.

## 0.3.0

- Needs ui_core 0.3.0; dialogs and sheets; the navigation frame; the split button's menu; the tooltip; shortcut
  keys; surfaces beside the side bar; right to left; symbols in a figure; updated the installation example to use
  `material_ui` and `cupertino_ui` on Flutter 3.50; changes in behaviour.

## 0.2.1

- Needs ui_core 0.2.1; reduce Motion on iOS calms Ledger too; counted words take their plural form;
  `LedgerDisclosure` opens and closes at once under Reduce Motion; from ui_core 0.2.1.

## 0.2.0

- The ordinary parts, in Ledger's hand; your own look per part; paper keeps a paper's corners; the money tones are
  documented as meaning, not decoration; any value in a segmented control or the filters; 30 languages; a field's list
  opens on its field; an open list shows its chosen option; typing goes on after Enter, in a browser too.

## 0.1.1

- A slider, the tab bar, its raised action and a select's label show the pointing hand; a text field's label the
  text cursor.

## 0.1.0

- First release; the theme; the parts.
