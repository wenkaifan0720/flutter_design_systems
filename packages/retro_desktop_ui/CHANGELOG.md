## 5.5.3

### Fixed

- `showRetroDesktopSheet` opens in the theme round the button that opens it. It took the app's, so a page or a part under
  a `RetroDesktopTheme` of its own opened a sheet in another one.

## 5.5.2

### Fixed

- A page scrolls more smoothly in a web build without WebAssembly: the steps of a square bevel are drawn as boxes, not as
  outlines. They look the same.

## 5.5.1

### Fixed

- A `RetroDesktopListTile` that presses, with an `action` or a control in `trailing`, lights up whole: its press, its
  highlight and its focus run under the control to the row's end. They stopped short of it. The control keeps the row's
  padding at its end.

## 5.5.0

### Added

- `RetroDesktopDateRangeField`: a range of days in a form field, as `RetroDesktopDateField` is for one day. The field
  shows the range ("Sep 7 – Dec 18, 2026"), and a press opens the range picker in a dialog, where Choose takes the range
  once both ends are set.

### Fixed

- A screen reader hears `RetroDesktopDisclosure`'s `subtitle` after its name. It was drawn but not read.
- A screen reader hears `RetroDesktopDateRangePicker`'s `labelText`, then the range. The picker had no name.

## 5.4.0

- `RetroDesktopNumberField`'s entry says whether it takes typing, as a text field's node does. Saying nothing of it, on
  the web it was a disabled input, which the browser's focus passed by while Tab stopped in the field.
- `RetroDesktopWindow` behind another keeps no close box, as its title bar's own rule says; it kept one on any window
  that could close.
- `RetroDesktopWindow`'s title stripes, on a window that closes but neither zooms nor folds, end as far from the bar's
  end as the close box starts from its start; they stopped 6 short, an empty slot where no box stands.
- `RetroDesktopSegmentedButton` and `RetroDesktopChip` set their words in the face a button's are, the system face; they
  stood in the reading face beside buttons and tabs.
- `RetroDesktopMenuBar` stands its trailing key as far in from the bar's end as its mark stands from its start; it stood
  4 from the end against 10.
- `RetroDesktopMessageBubble` sets its time on the bubble's edge, as the sender's name over the run, rather than 4 in.
- `RetroDesktopTimeField`: a time of day in a form, its box sunk as a text field's and as tall, the time on the device's
  clock with the clock glyph at its end; a press, Enter or Space opens the clock dialog. It checks itself in a
  `RawForm`. It and `RetroDesktopDateField` share one box.

## 5.3.2

- A `RetroDesktopSelect`, or any menu `showRetroDesktopMenu` opens, in a popover (a filter popover's select) leaves
  the popover open under it, and the choice holds. Picking closed the popover and the select with it, so the choice
  was lost. Asks for ui_core ^3.8.0.

## 5.3.1

- `RetroDesktopTimeline`: a step's time stands at the end of its title's line while the title keeps room there for
  its longest word, and goes under the title when it doesn't (a time in words, Arabic at twice the text). It stood
  beside the title at its own width and ran up to 31 px past the step. A title that wraps beside the time keeps 8 px
  from it.
- `RetroDesktopFitRow`: its intrinsic height at a width is the height it lays out at that width, each child measured
  at the width the row gives it there. A label that wraps reported one line (20 px for 40), so an `IntrinsicHeight`
  round the row cut it and overflowed. It also gives a dry layout now.

## 5.3.0

- A part can read what holds it: `RetroDesktopWindowScope.maybeOf(context)` gives the window it stands in (active,
  compact), null outside one; `RetroDesktopInnerOutline.maybeOf(context)` the inner outline of the surface it sits flush
  in; `RetroDesktopRowGround.maybeOf(context)` the paper a list box's rows stand on, null on the window's face.
  `RetroDesktopInnerOutline`, `RetroDesktopRowPlace` and `RetroDesktopRowGround` are on the main library. An app's own
  host publishes itself with the same widgets, and the parts inside keep to it as to the look's own.
- Keeping to the holder (a window inside another window's body drawn inactive, a group's first and last rows taking its
  inner corners, bare media meeting a card's top corners) is a choice, `RetroDesktopMerge`: `separate` stands a part as
  it does alone. Choose it with a `RetroDesktopMergeScope` over a subtree or one part, or by kind in
  `RetroDesktopThemeData.merges` (`RetroDesktopMerges`: `RetroDesktopWindow`, `RetroDesktopListTile`,
  `RetroDesktopTaskRow`, `RetroDesktopMedia`). The nearest choice wins. A held row keeps the fill its ground gives it
  either way, for its contrast. In the parts library, `retroDesktopRowShape` and `retroDesktopEdgeShape` take the part's
  `kind`, so an app's own part built on them follows the same choice. Every default is as in 5.2.1, and nothing draws
  differently.

## 5.2.1

- `retroDesktopLoadFonts`: a font file that can't be loaded is reported to `FlutterError` by name and the family's other
  files still load; it was dropped in silence, the family's others with it. Asks for ui_core ^3.7.0.

## 5.2.0

- New `RetroDesktopAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`).
  Up and Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading
  at `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `RetroDesktopDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader
  hears its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `RetroDesktopFieldset` and `RetroDesktopCheckboxGroup<T>`: controls that answer one question share one legend,
  one note and one error, and a screen reader hears the legend as the group's name and the group invalid while it has
  an error. With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some
  are checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- `RetroDesktopToolbar` is one Tab stop, built on ui_core's `RawToolbar`: Tab lands on the control used last and the
  next Tab leaves, Left and Right (mirrored right to left) move between the controls, Home and End go to the ends.
  Before, Tab stopped on every control.
- `RetroDesktopToolbar` takes `semanticLabel`, the name a screen reader hears for its group.
- `RetroDesktopCheckRow` takes `mixed`: the grey mark, heard as mixed.
- A `RetroDesktopDisclosure`'s focus rectangle stands as far off the triangle as off the capitals above and below it (6
  px), reaching 3 past the column's keyline; the triangle stays on it.
- A `RetroDesktopIconButton` holds its glyph on the middle of its face: a letter, or an icon smaller than the face,
  stood in its top corner.
- New `RetroDesktopStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
  The look has no red: a change reads by its mark and its words.
- `RetroDesktopStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `RetroDesktopMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `RetroDesktopGauge`: a reading on a dial, as the period's control panels drew one: a sunken paper plate, tick
  marks and a 1 px needle from a raised hub. `low`, `high` and `optimum` split the scale into zones as an HTML meter's
  do, and `valueFormat` writes the reading and the scale's ends with their unit (else a whole percentage of the
  scale). A screen reader hears one node: `semanticLabel` (else `label`) and the reading. Built on ui_core's
  `RawGauge`.
- New `RetroDesktopHeatmap`: a grid of values as bevelled pixel tiles on a sunken paper plate; the picked cell framed
  in the highlight, its value in the look's tooltip. A mouse shows the cell under it, a tap holds one, a finger scrubs
  along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends (with Control or
  Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about the data, or the
  picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own cell. Built on
  ui_core's `RawHeatmap`.
- New `RetroDesktopScatterChart`: points against two scales as 4 px squares (solid, hollow, a cross) on a sunken paper
  plate; the picked one in the highlight. Each series has its own mark as well as its own ink. A mouse shows the
  nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series' points
  and Up and Down move between series. A screen reader hears `semanticLabel` and a sentence about the data, or the
  picked point, and Show data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `RetroDesktopRulerPicker`: a value picked on a ruler, 1 px ticks, the value over the scale and a platinum slider
  grip over the middle. A drag moves the scale and a fling coasts onto a step. It is one Tab stop: the arrows step it
  (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go to the ends, and a screen reader
  hears a slider. Built on ui_core's `RawRulerPicker`.
- New `RetroDesktopDialPicker`: a value picked round the gauge's paper dial, as `RetroDesktopGauge` reads one, the
  needle to the value with a platinum grip at its tip, its bevel turned in while held. A press or a drag points it at
  the pointer; the arrows, Page Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on
  ui_core's `RawDialPicker`.
- New `RetroDesktopDateTimePicker`: a day and a time typed in one sunk box, the figure the keys are on in the
  highlight as a clock's spin box shows it; the calendar button opens the date dialog with the time under the month.
  Each figure is a stop the arrows step and digits type; OK sets the day and the time at once, Cancel or Escape leaves
  the value as it was. Built on ui_core's `RawDateTimeField` and `RawDateTimePicker`. Where the day and the time do
  not fit on one line (large text, a narrow phone), the time goes under the day, and a day wider than the field breaks
  after a separator.
- New `RetroDesktopTour` and `RetroDesktopTourStep`: a short look round a screen, one part at a time. The page dims
  but for the part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the
  last step) and Skip; it goes above a part at the foot of the screen. The card is a raised window panel, Next the
  default button with its heavy ring. Next takes the focus, Tab stays in the card, Escape skips, and the focus goes
  back where it was when the tour ends; a screen reader hears the card as a dialog named by its title and step
  ("Search, Step 1 of 3") and nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's
  `RawTour`; `RawPopoverSide` is exported with the parts.
- The calendar's month head keeps its words whole at large text: "December" over "2026", never a word broken across
  two lines.
- `RetroDesktopScatterChart` and `RetroDesktopHeatmap` name as many ticks, columns and rows as fit with space between
  them, evenly, at any text size and in either reading direction, and a long series name takes a second line in the
  key.
- The names along a line, area or bar chart's foot keep a space between them, the last one included, and its scale
  has room for a value as long as "2 h 20 min".
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- The values beside a line, area or bar chart take at most half its width, and the axis of `RetroDesktopHatchBars`
  names as many values as stand clear of each other at the reader's text size.
- `RetroDesktopHeatmap`: the frame round the grid ends at the chart's own edge, where it reached 6 px past it; the
  markers of `RetroDesktopScaleBar` and `RetroDesktopSpanBar` stand inside the part.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's row taking the keys.
- Right to left, a month's day marks and the bars' well keep their spacing on the mirrored side.
- `RetroDesktopRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no
  two numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `RetroDesktopGauge` and a `RetroDesktopDialPicker` keeps its own size however long it is: it wraps
  onto a second line or ends in an ellipsis, and the two ends of the scale are written at one size.
- A `RetroDesktopTag` label wider than its line ends in an ellipsis; it ran past the edge.
- `RetroDesktopRulerPicker`'s well is drawn inside its own box.
- In a right-to-left language `RetroDesktopTaskRow`'s padding mirrors.
- A `RetroDesktopTabBar` whose tabs have come to fit (a wider window, a font that arrived) drops its arrows. They
  stayed until the tabs fitted beside them too.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `RetroDesktopDeskStrip`, or the end of a menu bar, longer than its room scrolls with no scrollbar over
  it.
- A `RetroDesktopTabBar` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower;
  it opened on the first tabs, the chosen one out of sight.
- A `RetroDesktopTabBar` narrower than 160 goes without its arrows: they left its tabs too little room for a name and
  its count, which overflowed.
- The words of a `RetroDesktopSegmentedButton` in a row stand whole: the room over and under them left less than their
  line, so a letter's tail and an Arabic letter's dots were cut. The control is as tall as it was.
- Each step of a `RetroDesktopTour` opens at the top of its words. After a long step that had been scrolled, the next
  one opened scrolled as far.
- The mark of a `RetroDesktopRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- A control inside a `RetroDesktopFormField` in error shows it: a text field's, date field's, select's, code
  input's, input group's or combobox's box takes the heavier edge, a checkbox the default button's ring, a radio
  group's radios their error. Each is heard as invalid. Before, only the field's note showed the error.
- A `RetroDesktopSelect` in error takes the heavier edge round its box, as a text field does. Only the note under it
  showed the error.
- Parts that take a value and had no error of their own now take `errorText`: `RetroDesktopNumberField`,
  `RetroDesktopDatePicker`, `RetroDesktopDateRangePicker`, `RetroDesktopTimePicker` and `RetroDesktopFileUpload`.
  The note with the warning sign stands under the part, its box takes the heavier edge, and a screen reader hears it
  as invalid, with the words as its hint.
- By night a held list row changes as it does by day: on a window's grey it darkens, and in a list box (a reorderable
  list's well) it lightens off the box's dark ground. Before, the held row took the window's own grey and nothing
  changed.
- By night a split view's bar shows its sides and its grip in the control line's grey, 3:1 from the window. They were
  under 2:1.

## 5.0.2

- A place in the app shell's strip, rail or sidebar shows the keyboard's focus: the ring inside the place, as a folder
  tab draws it, in the colour on the highlight where the place is lit. It took the focus and drew nothing.
- On the web a Tab onto the slider shows the ring round its thumb. The slider's node now says the focus and takes it;
  before, the browser's focus stood on the slider and nothing showed.
- A chart shows the focus its first Tab brings, whatever came before. After a pointer's press on a page since left,
  on a page with no other control, the chart missed the key that brought the focus and drew no ring until the next
  key.

## 5.0.1

- A screen reader reaches a text field or a search field inside a window, an alert or a box an app labels as a field
  of its own, named by its own words, as in 4.1. In 5.0 the window's node took the field in: one node that read the
  window's title and every line in it as the field's name and covered the whole window. A window keeps what it holds
  as nodes of their own, as a dialog's content does.

## 5.0.0

Retro Desktop stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on retro_desktop_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take
`retro_desktop_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** retro_desktop_ui depends on ui_core and lucide_icons_flutter alone. An app that
  uses Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`RetroDesktopApp` and `RetroDesktopTheme` no longer install Material's and Cupertino's words.** Retro Desktop's
  parts need none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its
  languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  RetroDesktopApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const ShelfPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
  `retroDesktopMaterialWords`, `retroDesktopCupertinoWords` and `retroDesktopPlatformWordsUnder` (in
  `retro_desktop_parts.dart`) are gone with them.
- **The host's `platform` is a ui_core `RawPlatformScope`.** `RetroDesktopHost(platform:)` and
  `RetroDesktopApp(platform:)` put it in force below: a control's reach, a text field's handles, magnifier and menu,
  and the page change (iOS's swipe back) follow it, as every ui_core part does. With no `platform` the parts follow the
  `RawPlatformScope` above, else the device's. They no longer read Material's `ThemeData.platform` or the scroll
  behaviour's platform: a preview that sets `ThemeData(platform:)` sets the host's `platform` instead. Gestures
  (scroll physics, a drag's slop) stay the device's.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `RetroDesktopFaceScale` (`RetroDesktopSurfaceScale`, now the enum itself); `RetroDesktopColors`'
    `controlFace`, `highlightFaceTop`, `highlightFaceMiddle` and `highlightFaceBottom` (`controlSurface`,
    `highlightSurfaceTop`, `highlightSurfaceMiddle` and `highlightSurfaceBottom`, now required in its constructor);
    `RetroDesktopTypeface.faces` (`typefaces`); `RetroDesktopPattern.ink` (`color`);
    `RetroDesktopTitleBar.lit` (`highlighted`); `RetroDesktopBarNote.words` (`text`);
    `RetroDesktopHatchBars.spanWords` (`spanLabel`).
  - In `retro_desktop_parts.dart`: `RetroDesktopTooltipFace` and `RetroDesktopWords`
    (`RetroDesktopTooltipSurface` and `RetroDesktopSlotText`); `retroDesktopWidgetsWords`
    (`retroDesktopWidgetsLocalizationsDelegate`); `RetroDesktopReach.floor` (`minimumSize`);
    `RetroDesktopBeside.minWords` (`minTextWidth`); `RetroDesktopArtPainter.inks` (`colors`); the `rim` of
    `retroDesktopJoinedRing` (`outlineWidth`); the `hintWords` of the parts' text entry (`hintWidget`);
    `retroDesktopCheckFace`, `retroDesktopWordsOr`, `retroDesktopFace`, `retroDesktopFaceRim`,
    `retroDesktopButtonFaceHeight`, `retroDesktopSmallButtonFaceHeight`, `retroDesktopMenuRowLit`,
    `retroDesktopLitRow` and `retroDesktopHeldGround` (`retroDesktopCheckSurface`, `retroDesktopTextOr`,
    `retroDesktopSurface`, `retroDesktopEdgeWidth`, `retroDesktopButtonSurfaceHeight`,
    `retroDesktopSmallButtonSurfaceHeight`, `retroDesktopMenuRowHighlighted`, `retroDesktopHighlightRow` and
    `retroDesktopHeldWell`).
- **Deprecated, to go in 6.0:** `retroDesktopWidgetsLocalizationsDelegate` (in `retro_desktop_parts.dart`): ui_core
  gives the same words in its 30 languages. `dart fix --apply` replaces it with
  `RawWidgetsLocalizations.widgetsDelegate`.

### Also in 5.0.0

- A `RetroDesktopPage`'s page is a new screen to a screen reader: its route scopes its semantics, as a
  `MaterialPageRoute` and `RetroDesktopPageRoute` do. In 4.x a push or a pop of a router's page was not heard as a
  move to another screen.
- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- A screen reader reads a form's text field as one node over its whole frame, with its error as a node of its own,
  as Material's `TextFormField`.

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `RetroDesktopColors`: `controlFace` and `highlightFaceTop`, `highlightFaceMiddle` and `highlightFaceBottom` are
    `controlSurface` and `highlightSurfaceTop`, `highlightSurfaceMiddle` and `highlightSurfaceBottom`, in `copyWith`
    too.
  - `RetroDesktopTitleBar.lit` is `highlighted`; `RetroDesktopPattern.ink` is `color`, in `RetroDesktopPattern.bitmap`
    too; `RetroDesktopHatchBars.spanWords` is `spanLabel`; `RetroDesktopBarNote.words` is `text`;
    `RetroDesktopTypeface.faces` is `typefaces`.
  - `retroDesktopWidgetsWords` is `retroDesktopWidgetsLocalizationsDelegate`.
  - In `retro_desktop_parts.dart`: `RetroDesktopTooltipFace`, `RetroDesktopWords` and `RetroDesktopFaceScale` are
    `RetroDesktopTooltipSurface`, `RetroDesktopSlotText` and `RetroDesktopSurfaceScale`; `retroDesktopCheckFace`,
    `retroDesktopFace`, `retroDesktopFaceRim`, `retroDesktopButtonFaceHeight`, `retroDesktopSmallButtonFaceHeight`,
    `retroDesktopMenuRowLit`, `retroDesktopLitRow` (its `lit` is `highlighted`), `retroDesktopHeldGround` and
    `retroDesktopWordsOr` are `retroDesktopCheckSurface`, `retroDesktopSurface`, `retroDesktopEdgeWidth`,
    `retroDesktopButtonSurfaceHeight`, `retroDesktopSmallButtonSurfaceHeight`, `retroDesktopMenuRowHighlighted`,
    `retroDesktopHighlightRow`, `retroDesktopHeldWell` and `retroDesktopTextOr`; `RetroDesktopReach.floor` is
    `minimumSize`; `RetroDesktopBeside.minWords` is `minTextWidth`; `RetroDesktopArtPainter.inks` is `colors`;
    `retroDesktopBareEditor(hintWords:)` is `hintWidget`; `retroDesktopJoinedRing(rim:)` is `outlineWidth`.
- **Deprecated, going in 5.0:** `retroDesktopMaterialWords` and `retroDesktopCupertinoWords`: the look's parts no longer
  read them. Until 5.0 the app and the theme still give them to your own Material or Cupertino widgets; from 5.0 those
  take flutter_localizations' delegates.
- No `intl`: `RetroDesktopLocalizations` formats dates, numbers and percentages with ui_core's
  `RawWidgetsLocalizations`, with no `initializeDateFormatting`. A calendar day's accessible name is ui_core's full
  date, with its weekday ("Friday, November 6, 2026"); a range calendar's readout shows its days as the look's date
  field does ("Nov 6, 2026").
- A chart shows its focus ring only when the keyboard moved the focus there, as every other part does.
- The parts hear of a window resize when the window class changes, not at every pixel: `RetroDesktopTheme` sets the
  theme for the window once, where it stands.
- `RetroDesktopWell` is a face to ui_core's keyline checks in its own right, with no marker around it.
- The API docs use plain Flutter words: text colour, surface, typeface, background, edge, light and dark mode.
- **Text fields on ui_core.** `RetroDesktopTextField` and the fields built on it (search, combo box, pickers) stand on
  ui_core's `RawTextFormField` and `RawTextField`, with Retro Desktop's own copy and paste menu, selection handles and
  lens as before. On a phone the menu is one line that pages what doesn't fit, turned by a chevron at either end, where
  it scrolled sideways. The text, the caret and the box are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Retro Desktop.** `RetroDesktopTheme` no longer puts a Material `Theme` under its parts: a field's
  caret and selection take the look's colours from `DefaultSelectionStyle`, and the menu's words come from ui_core's
  `RawWidgetsLocalizations`. Retro Desktop's own routes (`RetroDesktopApp`, `RetroDesktopPageRoute`) change pages as
  before; an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: retroDesktopPageTransitions)`. A `Scaffold` under the theme takes Material's
  background, no longer the desktop's colour.
- **Platforms.** A part's reach and the menu's layout follow the host's platform (`RetroDesktopHost.platform`, else the
  app's scrolling platform, which a `MaterialApp`'s theme sets), as before. A text field's gestures, handles and lens
  follow the device's platform, as ui_core's `RawTextField` does.
- **`RetroDesktopApp` and `RetroDesktopTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the
  app gives none, they give an app's own Material or Cupertino widgets Material's and Cupertino's words, in the app's
  language where material_ui and cupertino_ui translate it. 5.0 stops giving them: an app that uses Material or
  Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** retro_desktop_ui depends on ui_core ^3.2.0 and lucide_icons_flutter, and
  on material_ui and cupertino_ui only for the deprecated `retroDesktopMaterialWords` and `retroDesktopCupertinoWords`,
  the two delegates `RetroDesktopApp` and `RetroDesktopTheme` give.

## 4.0.0

Retro Desktop on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await retroDesktopLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** retro_desktop_ui depends on `ui_core` alone. Take `retro_desktop_ui: ^4.0.0`. Nothing retro_desktop_ui draws or does changes.
- **A typeface without its `capHeight` centres on the reading face's (Atkinson Hyperlegible Next) capitals.** ui_core 3.1 retires its table of known faces, so the theme no longer reads it: give the face's `capHeight` (`RawTypeface(family: 'Inter', capHeight: 0.727)`), or load it with `RawTypeface.fromAsset`, which reads it from the font file.
- **`retro_desktop_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:retro_desktop_ui/retro_desktop_parts.dart`. `RetroDesktopChromeMetrics`, `RetroDesktopChromeScope`, `RetroDesktopPage` and `RetroDesktopSheetPage` keep their names and come from `package:retro_desktop_ui/retro_desktop_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `retro_desktop_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **`retroDesktopInventoryHeights`, `retroDesktopInventory`, `RetroDesktopInventoryGallery`, `RetroDesktopTab`, `RetroDesktopShellAction`, `retroDesktopAppAction`, `RetroDesktopPresentation` and `RetroDesktopPreview` are gone.** An app's navigation is `RetroDesktopAppShell`; the preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `RetroDesktopHost(platform:)` and `RetroDesktopApp(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the device's. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
- **A `RetroDesktopPressable` in a group (`inGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

- **Pictures from an `ImageProvider`.** `RetroDesktopMedia(slotId:)` is `image:` (an `AssetImage` or a `NetworkImage`, say), with `placeholder:` standing in while it loads, when it fails or when it is null. `RetroDesktopPictureCard(slotId:)` is `image:`; a card with neither `image` nor `art` shows the system's mark. `MediaSlotImage` is gone too.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.1.1

- A slider's cursor follows its state; the reorderable list grabs; drags hold their cursor (ui_core 2.0.3).

## 2.1.0

- 2.1: every style slot, and presets with range; every part reads every slot that applies; the tap target is a
  floor; button strips are buttons; states keep their signal under a plain side; a held segment reads in a one-bit
  palette; for parts of your own; presets with range; make it yours.

## 2.0.0

- Retro Desktop goes from 0.9 to 2.0; everything the look draws is a setting; colours as given; words are widgets; a
  theme and a style for every part; every style says what it reads; an app's drawn glyph keeps its size; text styles
  by role; signature options; presets as code; glyphs by role; faces as ui_core's `RawTypeface`; tokens of your own.

## 0.9.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets;
  `retro_desktop_host.dart` and `retro_desktop_parts.dart` follow semantic versioning; a labelled `RetroDesktopSelect`
  is heard once.

## 0.8.2

- A page's own bar under `RetroDesktopAppShell` on a desk of windows keeps to its windows too;
  `RetroDesktopTextField`'s doc says what a `RawForm`'s `reset()` does to it.

## 0.8.1

- Requires ui_core 0.8.7; fields keep to a line that reads.

## 0.8.0

- Requires ui_core 0.8.4; `RetroDesktopAppShell` and `RetroDesktopAppShell.branches`; `RetroDesktopAppAction` (icon,
  label, onPressed, accent), in the main library; a text field checks itself in a `RawForm`; in one column every field
  takes the column's width, as Material's fields do; a list row's name reads its status tag.

## 0.7.1

- The light stands at the top start; `RetroDesktopPixelGrid` draws by the reading direction of its box (`direction`,
  `litFromRight`); the README's floor line names ui_core's touch floor, 40.

## 0.7.0

- Requires ui_core 0.7.2; tap targets follow ui_core's floor (`RawTapTargets`); `RetroDesktopBreadcrumb` and
  `RetroDesktopToolbar` lay out as ui_core's chip groups (`RawChipGroup`); `RetroDesktopThemeData.from` derives its
  palette with ui_core's palette maths (`RawPalette`); a sixth palette, lime.

## 0.6.1

- A `RetroDesktopSegmentedButton`'s segments and a `RetroDesktopRadioGroup`'s options measure their words again
  when the font they are drawn in arrives.

## 0.6.0

- Requires ui_core 0.6.0; `RetroDesktopDialog` takes `constraints`, as Material's `Dialog` does; the day numbers in
  `RetroDesktopCalendar` (ui_core's calendar, `RawCalendarDayDetails.label`) and in `RetroDesktopDatePicker` are in
  the app's digits.

## 0.5.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `RetroDesktopInputOtp.obscure` is `obscureText`,
  as `TextField` names it; `RetroDesktopCheckRow.error` and `RetroDesktopPressable.error` are `isError`, as `Checkbox`
  names it; `RetroDesktopPartHead.open` and `RetroDesktopTreeRow.open` are `isExpanded`, as `ExpansionPanel` names it.

## 0.4.1

- `RetroDesktopDialogAction` takes `isDestructiveAction`; `RetroDesktopGlyphs.signOut` turns with the text;
  `RetroDesktopDatePicker` and `showRetroDesktopDatePicker` take a `today`, as Material's `currentDate` does; a
  `RetroDesktopChart` whose values are all zero stands on a scale from 0 to 1.

## 0.4.0

- `RetroDesktopRadioGroup` is built on Flutter's `RadioGroup`, with a `RawRadio` for each option;
  `RetroDesktopTooltip` is built on Flutter's `RawTooltip`.

## 0.3.3

- A radio group takes its keyboard from ui_core's shared radio group, as every look's does; stands on ui_core 0.3.4.

## 0.3.2

- A chart's axes are measured again when a face arrives after the first frame, in the reader's locale. An Arabic
reader's values (on the web their digits come from a fallback face fetched after the first frame) read whole instead
of ending in "…٤", and the day letters under the chart are no longer clipped.

## 0.3.1

- Keyboard focus follows the rounded ends of Platinum button groups, toggles and split buttons;
  `RetroDesktopFormField` takes `mergeSemantics`, as ui_core's field does; moving the pointer away from an open menu
  clears its title and row highlight immediately.

## 0.3.0

- Needs ui_core 0.3.0; `RetroDesktopWindowSizeClass` is gone; `RetroDesktopTabBar` calls `onChanged` only when the
  tab changes; `RetroDesktopNumberField` is a field you type in (ui_core's `DesignNumberField`); `RetroDesktopTooltip`
  is a `StatelessWidget` (ui_core's `DesignTooltip` holds the state).

## 0.2.1

- Retro Desktop on ui_core 0.2.1; reduce Motion on iOS; focus goes back to what opened a popover; tests in two
  tiers.

## 0.2.0

- Retro Desktop on ui_core 0.2.0; selecting text with the theme under your home page; a tap lands where the control
  is; calendars fit a phone; night lighting; only the front window is active; alerts and side sheets stand below the
  menu bar; pages change in place; menus come and go at once; an open list shows its choice; list and menu keys.

## 0.1.0

- The first release of Retro Desktop; the era's pictures; built by the look's laws; the desktop's own; input and
  accessibility.
