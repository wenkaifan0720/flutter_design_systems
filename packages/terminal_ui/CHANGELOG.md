## 5.4.2

- `TermListTile.trailing`: words too long for a line of their own under the title (an e-mail address on a phone) stand
  there whole, on as many lines as they need. They were cut to half the row, with the rest of the line empty.

## 5.4.1

### Fixed

- A `TermListTile` with an `action` lights up whole: its press and the keys' cursor run under the action to the row's
  end, as the chosen row's bar does. They stopped short of it.
- A `TermMenu`, `TermPopover`, `TermHoverCard` or `TermSelect` opened from the action of a chosen row comes up in the
  page's colours. It came up in the row's: light in the dark theme, dark in the light one.

## 5.4.0

### Added

- `TermAvatarGroup.semanticLabel`: what a screen reader hears for the group, in place of its names.

### Fixed

- A screen reader hears `TermDatePicker` and `TermDateRangePicker` once: the name, then the date. The date drawn in the
  field was read as well.
- A field keeps the focus and every key typed as its error or helper line comes and goes, on the web with a screen
  reader on. Keys were lost there, so a budget of "160" read "0".
- A screen reader no longer reads the bar ("│") between a `TermTextField`'s words and an add-on.
- `TermListTile` in a narrow row keeps the line breaks of a plain `Text` title or subtitle, as Material's `ListTile`
  does. It read each break as a space.
- `TermListTile` in a narrow row wraps its words in the room beside a leading `TermAvatar`. It took the avatar for one
  cell, so a long line was cut at the end.
- `TermListTile` in a narrow row puts a trailing `TermAvatar` or `TermAvatarGroup` on a line of its own where it doesn't
  fit beside the subtitle. It cut the subtitle.
- `TermMeter` puts its label on a line above the bar where the two don't fit side by side, as with larger text on a
  phone.
- `TermMeter` wraps a reading longer than its line.
- `TermTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `TermMessageBubble`: the sender's name and the time and status under it stand on the bubble's line, half a cell inside
  its box, where its fill starts and ends; at the box's edge a sent message's read mark ran half a cell past the fill.
- `TermTimeField`: its default help names the arrow keys that step it (`· ↑↓`) only where keys are shown
  (`termKeysShown`); under touch it gives the times it takes alone, as the look leaves keys out everywhere else.
- `TermPageDots`: another page's dot is the `hollow` ring, as wide as the shown page's disc (it was the `dot`, a 3 px
  speck). `TermGlyphs.dot` is a neutral note only.
- `TermBreadcrumb` prints its path evenly, a cell either side of each `/`: a short crumb's tap target, wider than its
  words, pushed only its own neighbour aside (`Tasks /Open studio/…`).
- `TermFileField.dragging`: an app that takes drops sets it while a file is over the box, and its frame doubles in the
  accent, as a field's does with focus.
- `TermNavigationBar`: where the names don't take equal cells, they stand the same number of cells apart, as near an
  even share as leaves a cell at each end, and the ends take the rest. An odd cell between two names read as a gap of
  its own (four places at 390 stood two cells apart, then one, then two).
- `TermNumberField` says on its node that Tab is on the number, so a screen reader follows the focus there and, on the
  web, the browser's focus goes there too. It took the focus and said nothing of it.

## 5.2.2

- `TermSplitButton`: the main half takes the room the arrow leaves, its label shortening with an ellipsis. It kept its
  label's width and ran 6 px past a 390 px screen in Arabic at twice the text.
- `TermTimeline`: a screen reader hears an entry's title by its words (`build passed`). It heard the title widget's
  description, `Text("build passed")`.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0.
- `termLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.
- `TermTag`: a screen reader says its words once, not twice.

## 5.2.0

- New `TermAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `TermDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader hears
  its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `TermFieldset` and `TermCheckboxGroup<T>`: controls that answer one question share one legend, one note and one
  error, and a screen reader hears the legend as the group's name and the group invalid while it has an error. With
  `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are checked.
  Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `TermToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right to
  left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text field
  keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- A pressed `TermDisclosure` title's inverse-video block reaches half a cell past the words on each side, as the
  keyboard's cursor does; it hugged the words.
- New `TermStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
- `TermStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `TermMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `TermGauge`: a reading as a bar of blocks on the screen's cells, the reading in brackets in the zone's ink, the
  scale's ends under it. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do, and
  `valueFormat` writes the reading and the scale's ends with their unit (else a whole percentage of the scale). A
  screen reader hears one node: `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `TermHeatmap`: a grid of values on the screen's cells, a shade glyph per cell (░ ▒ ▓ █ by value, zero a dim
  dot); the picked cell in the accent, its value in brackets. A mouse shows the cell under it, a tap holds one, a
  finger scrubs along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends
  (with Control or Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about
  the data, or the picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own cell.
  Built on ui_core's `RawHeatmap`.
- New `TermScatterChart`: points against two scales in braille dots on dim dotted rules; the picked one a block cell,
  its values in brackets. Each series has its own mark as well as its own ink. A mouse shows the nearest point, a tap
  holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series' points and Up and Down move
  between series. A screen reader hears `semanticLabel` and a sentence about the data, or the picked point, and Show
  data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `TermRulerPicker`: a value picked on a ruler set on the grid, a 1 px rule a cell, a whole line tall where a number
  stands, the value over the scale and the block cursor over the middle. A drag moves the scale and a fling coasts onto
  a step. It is one Tab stop: the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps,
  Home and End go to the ends, and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `TermDialPicker`: a value picked on a ring of braille dots drawn in the screen's cells, dim on the track and lit
  up to the value, the picked cell in inverse video and the reading in brackets in the middle, in inverse video while
  the keyboard's focus is on it. It grows with the text, as the cells do. A press or a drag points it at the pointer;
  the arrows, Page Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's
  `RawDialPicker`.
- New `TermDateTimePicker`: a day and a time typed as a terminal takes them (`2026-12-14 09:30` in the reader's
  order), the figure the keys are on in the cursor's block; a `[▾]` at the line's end opens the month as `cal` prints
  it and the time under the field. Each figure is a stop the arrows step and digits type; OK sets the day and the time
  at once, Cancel or Escape leaves the value as it was. Built on ui_core's `RawDateTimeField` and `RawDateTimePicker`.
  Where the day and the time do not fit on one line (large text, a narrow phone), the time goes under the day, and a
  day wider than the field breaks after a separator; the frame takes the lines.
- `TermFieldFrame` takes `grows`: a child that wraps onto more lines than `lines` (the date-time field's) gets them,
  the frame growing by whole lines.
- New `TermTour` and `TermTourStep`: a short look round a screen, one part at a time. The page dims but for the part a
  step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step) and Skip;
  it goes above a part at the foot of the screen. The card is a raised pane titled with the step ("Step 1 of 3"), Next
  the filled button. Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was
  when the tour ends; a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3")
  and nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is
  exported with the parts.
- `TermContextMenu` takes `mergeSemantics`: what it holds and its Show menu are heard as one node, for a child that is
  one thing (a message, a file's tile); a `TermMessageBubble` in one reads as one sentence with Show menu as its
  action. `regionLabel` names the region a child of several parts stands in.
- `TermCalendar`'s text grows with the reader's only as far as a day's two figures and half a cell fit a seventh of
  the month, as Material's calendar's does: in a narrow month at large text no day is cut to one figure. Its head
  takes a second line for the year rather than losing it.
- `TermScatterChart` and `TermHeatmap` name as many ticks, columns and rows as fit with space between them, evenly, at
  any text size and in either reading direction, and a long series name takes a second line in the key.
- `TermLineChart`'s two names under the plot share the line at large text, the last one wrapping rather than running
  past the edge.
- `TermBadge` writes and reads its count in the reader's digits (١٢ in Arabic).
- On the web (CanvasKit and skwasm), a frame drawn round an outline (its style's `shape`, `borderRadius` or corners)
  ran its line through its title and its note: the gaps cut for them came back uncut. The line now keeps clear of them
  on every renderer. Every release since 2.0.0 had this fault.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `TermScatterChart`: each point, and each series' mark in the key, fills a cell of the grid (a half block, a braille
  cell, an open block), where it was a dot no bigger than the ones its rules are drawn with.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's row taking the keys.
- `TermRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- A `TermDialPicker`'s label ends in an ellipsis inside the ring when it is long; it ran over the ring. The value and
  the ends of its scale stand clear of each other.
- A `TermTag` or `TermChip` label wider than its line ends in an ellipsis; it ran past the edge.
- `TermPane`'s frame closes at the foot of its box; with content that was no whole number of lines tall it stopped
  short of it.
- `TermSectionHeader`'s `trailing` words take up to half the line and end in an ellipsis; long ones ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web: what takes
  its size from its text (a table's column, a box as wide as its words) follows the font that arrives after the first
  frame, as the cell grid already did.
- On a chosen `TermListTile`'s inverse bar every colour reads: a ticked `TermCheckbox` in its `action` stood at 2.5:1 in
  the light theme, its brackets too under a pointer. The accent and the status colours take the nearest tone of their
  own that reads as text on the bar, in every palette, and what stands in `leading` and `trailing` (a `TermTag`, say)
  turns with the row as its `action` does.
- On a desktop, a `TermTabBar` longer than its room draws no scrollbar over its labels; half a line high, it hid them
  for a moment each time a chosen tab was scrolled into view. A `TermToolbar` draws none either.
- Each step of a `TermTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.

## 5.1.0

- Every part that takes a value can now show an error. `TermNumberField`, `TermCombobox`, `TermTagInput`,
  `TermFileField` and `TermTimeField` take `errorText`, and `TermRadio` takes `isError`, as a checkbox does. They
  draw it as a field's error: the frame line or the value in the danger colour, a `✗` and the message, and a screen
  reader hears them as invalid. A number in error keeps a `✗` after it while it has the keyboard.
- `TermCombobox.errorText` and `TermTagInput.errorText` are the field's error, as 0.4.0 meant when it renamed the
  search failure's words to `searchFailedText`. `dart fix` no longer renames an `errorText` on these two: code from
  before 0.4.0 that still passes the search failure as `errorText` renames it to `searchFailedText` by hand.
- These parts, the checkbox, and the text, select and date fields now show the error of a field around them (any field
  built on ui_core's `RawInputDecorator`). Before, they showed their own error only.
- A select's and a date field's value line goes under the keyboard's cursor alone: the label in the frame's top line
  and the help or error in its bottom line stay drawn. The cursor's block covered all three lines before.
- A select and a date field show a press under a finger at once: the value line fills in as a key's face does. They
  showed nothing until the list or the calendar opened.
- A `TermMenuBar` name held under a finger or the pointer shows in inverse video at once, as a held destination does
  and as the name shows once its menu opens on lift. Under a finger it showed nothing until the menu opened.

## 5.0.1

- The pointer's mark, the accent on a part's brackets or words, is drawn on the parts that showed none: a toggle
  group's and a pagination's cells, the windows of a navigation bar, a rail's and a side bar's rows, a menu bar's
  names, page dots, a disclosure's title, a list row and a tree row that take a press, a table's sorting headings and
  its boxes, a calendar's days, a colour picker's swatches, a tag's `×`, and the brackets of a split button, a
  select and a date field.
- A link and a crumb, already in the accent, turn to the text's colour under the pointer (a crumb underlined), so
  the pointer shows on them too.
- A held calendar day, a held swatch and a table's held boxes are in inverse video, as a held button is.
- A chosen tab and a navigation bar's current window switch to inverse video in one frame. The fill no longer rises
  from the foot of the cell, which struck through the words half-way.
- A reorderable row's grip shows the keyboard's focus, the cursor over it, and takes the accent under the pointer.
  Tab reached the grip before and nothing showed.
- A scroll area shows the keyboard's focus: the cursor down its bar, the bar's cells in the accent for the length of
  the area with the track's rule cut out of them and a heavier cut where the thumb is, as a split view's divider
  shows it. It stands there whether or not the bar shows, and when there is nothing to scroll. Tab reached the area
  before and nothing showed.

## 5.0.0

Terminal stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on terminal_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `terminal_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** terminal_ui depends on ui_core alone. An app that uses Material or Cupertino
  widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`TermApp` and `TermTheme` no longer install Material's and Cupertino's English words.** Terminal's parts need
  none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  TermApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const DeployPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `TermFace` (`TermFont`, now the class itself), `TermThemeData`'s `face` parameters and getter (`font`),
    `TermGrid.forFace` (`forFont`), `TermNavigationDestination.words` (`labelText`).
  - In `terminal_parts.dart`: `TermFaceAlign`, `TermShellFace`, `TermFaceStates`, `TermCellFace` and
    `TermBracketFace` (`TermTapTargetAlign`, `TermShellDestinationBuilder`, `TermPressableStates`,
    `TermCellLabel` and `TermBracketLabel`, the first three now the classes themselves);
    `TermShellDestinationBuilder`'s `face` (`builder`, now required); `TermFramePainter.wordGround`
    (`textBackground`); `TermCursorCells.inkOf` and `TermFieldCursor.inkOf` (`textColorOf`); `termWordsOf`,
    `termHoverInk`, `termTapFloor`, `termCursorInk`, `termFrameGround`, `termFaceSize`, `termKeepsStateInk`,
    `termGround` and `termGroundAs` (`termTextOf`, `termHoverTextColor`, `termMinTapTargetSize`,
    `termCursorTextColor`, `termFrameBackground`, `termControlSize`, `termKeepsStateColor`, `termBackground`
    and `termBackgroundAs`).
  - `TermKeyFocus` (in `terminal_parts.dart`): read ui_core's `RawFocusShown`, as Terminal's own parts have
    since 4.1.0. `dart fix` has no rename for it: the two are different shapes.

### Also in 5.0.0

- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view at a large text size it ran past the bottom.

## 4.1.0

Plain names, plain docs. Nothing breaks: every old name still works, marked deprecated, and `dart fix --apply` moves
your code to the new one.

- **Renamed** (the old names are deprecated):
  - `TermFace` is `TermFont` (a monospace font and its advance); `TermThemeData.face` is `font`, in `copyWith`,
    `raw`, `from`, `dark` and `light` too; `TermGrid.forFace` is `forFont`.
  - `TermNavigationDestination.words` is `labelText`.
  - In `terminal_parts.dart`: `TermCellFace` and `TermBracketFace` are `TermCellLabel` and `TermBracketLabel`;
    `TermFaceAlign`, `TermShellFace` (its `face` is `builder`) and `TermFaceStates` are `TermTapTargetAlign`,
    `TermShellDestinationBuilder` and `TermPressableStates`; `TermFramePainter.wordGround` is `textBackground`;
    `TermCursorCells.inkOf` and `TermFieldCursor.inkOf` are `textColorOf`; `termFrameGround`, `termTapFloor`,
    `termCursorInk`, `termHoverInk`, `termFaceSize`, `termKeepsStateInk`, `termGround`, `termGroundAs` and
    `termWordsOf` are `termFrameBackground`, `termMinTapTargetSize`, `termCursorTextColor`, `termHoverTextColor`,
    `termControlSize`, `termKeepsStateColor`, `termBackground`, `termBackgroundAs` and `termTextOf`.
- **Deprecated:** `TermKeyFocus`. Terminal's radios and toggle groups show their focus through ui_core's `RawFocusShown`, as every other part does.
- `TermTheme` reads only the text scale, and the parts that sort by width or keep clear of the keyboard read only those, so a resize rebuilds less.
- The API docs use plain Flutter words: text, colour, background, font, light and dark mode.
- **Text fields on ui_core.** `TermTextField` and the command palette's field are ui_core's `RawTextField`, with
  Terminal's own copy and paste menu (`TermTextContextMenu`: a pane of lower-case words, one line on a phone, a list
  on a desktop), selection handles (`TermTextSelectionControls`: blocks on Android, square-topped bars on iOS) and
  lens (`TermTextMagnifier`), light and dark. The text, the caret and the frame are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Terminal.** `TermTheme` no longer puts a Material `Theme` under its parts: the menu's words come
  from ui_core's `RawWidgetsLocalizations`, in 30 languages. Terminal's own routes (`TermApp`, `TermPageRoute`) change
  screens as before; an app on `MaterialApp` whose `MaterialPageRoute`s should too gives its `ThemeData` a
  `PageTransitionsTheme(builders: termPageTransitions)`, as the docs show.
- **`TermApp` and `TermTheme` keep Material's words until 5.0.** As in 4.0.0, `TermApp` gives an app's own Material or
  Cupertino widgets Material's and Cupertino's English words, and `TermTheme` gives Material's where the app gives
  none. 5.0 stops giving them: an app that uses Material or Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** terminal_ui depends on ui_core ^3.2.0, and on material_ui and
  cupertino_ui only for the words `TermApp` and `TermTheme` give.

## 4.0.0

Terminal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await termLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** terminal_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing terminal_ui draws or does changes. Take `terminal_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no terminal_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`terminal_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:terminal_ui/terminal_parts.dart`. Nothing else it carried has a replacement. `terminal_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`termInventory` and `TermInventoryGallery` are gone.** The component checklist has no replacement.

- **Pictures from an `ImageProvider` only.** `TermMedia(slotId:)` is gone: give `image:` an `AssetImage` or a `NetworkImage`; with none, the shade shows the `alt` words. `MediaSlotImage` is gone too.

## 2.0.5

- The current page is a key, not a key turned off.

## 2.0.4

- A slider's cursor follows its state; the split view's divider holds one cursor; reorderable rows grow with their
  content; drags hold their cursor (ui_core 2.0.3).

## 2.0.3

- Long tab labels end with an ellipsis before the scroll chevrons and keep their number in view.

## 2.0.2

- ASCII and custom glyph frames keep their bottom border and its labels below wrapped content when the height falls
  between grid lines.

## 2.0.1

- A screen reader hears which of `TermPageDots`' dots (with `onChanged`) is the page shown: that dot reads selected
  and the others not, as `TermPagination`'s pages do.

## 2.0.0

- 2.0: make it yours; every part reads every slot that applies; checks, radios and switches, any size; the part
  themes in one place; nested corners stay concentric; content is widgets; signature options on the theme; colours as
  given; presets as code; the pointer's cursor is a slot like the rest; a fill stands clear inside its brackets.

## 1.0.1

- Requires ui_core 1.0.1 (ui_core_test 1.0.1 for the checks).

## 1.0.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's;
  `TermApp` and `TermApp.router`; a press, an open list's reveal and a frame's move settle within 150 ms (to 1%);
  `TermChip` reads as a toggle button, selected or not, as `RawSegmentedButton`'s many and Material's `FilterChip` do.

## 0.8.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps; README on the family's
  template; the main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and
  cupertino_ui do.

## 0.7.3

- The README's Languages and Forms sections.

## 0.7.2

- Requires ui_core 0.8.7 (ui_core_test 0.6.3 for the checks).

## 0.7.1

- Requires ui_core 0.8.5 (ui_core_test 0.6.2 for the checks); a destructive action carries the danger's `✗` before
  its words; a part's corners stay fixed (ui_core's `cornerFreedom: fixed`).

## 0.7.0

- Requires ui_core 0.8.1 (ui_core_test 0.6.1 for the checks); `TermHost`, the one mount, in the main library; list
  rows; `TermTextField`'s doc gives a form's check (`TextFormField`'s validator, the Terminal way); the example is one
  app to copy, Shelf, a reading list (`example/lib/main.dart`); the README.

## 0.6.1

- The README opens with a first app of twelve lines (`example/lib/minimal.dart`, which the example's analysis
  compiles); the fuller setup, which loads the fonts before the first frame, follows under Theme setup.
- Needs ui_core_test 0.5.3 for the checks.

## 0.6.0

- Needs ui_core 0.7.2 (ui_core_test 0.5.2 for the checks); six palettes, each by day and by night; a tag input's
  tags, a `TermButtonGroup` and a `TermBreadcrumb` wrap as ui_core's `RawChipGroup`; the README links the docs site,
  Stint and the API reference.

## 0.5.2

- On a phone a toast stands a line clear of `TermScaffold`'s status line.

## 0.5.1

- After a meter's, a progress bar's or a bar chart's blocks, the first dot stands one dot gap from their end.

## 0.5.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a `TermTooltip` shows nothing over the `TermMenu` or `TermPopover` its control
  opened; a meter's and a progress bar's blocks stand on whole pixels.

## 0.4.0

- Needs ui_core 0.5.1; renames `termStroke` to `termStrokeWidth`; renames `TermCombobox.errorText` and
  `TermTagInput.errorText`, the words a failed search shows, to `searchFailedText`; `TermDialog`, `TermSheet` and
  `TermConfirmDialog` lay their keys out with ui_core's `RawActionBar`.

## 0.3.1

- Needs ui_core 0.4.1; `TermMenuBar` and `TermContextMenu` draw an entry marked `isDestructiveAction` in the danger
  ink; an open select or combobox keeps its field's frame or brackets on the list's ground; `TermConfirmDialog`
  focuses its no as the default.

## 0.3.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; a one-choice `TermToggleGroup` that can't be emptied
  (a segmented control) stands on `RadioGroup` too; a radio is Flutter's `RawRadio` underneath, drawn as before;
  `TermTooltip` stands on Flutter's `RawTooltip`, drawn and moving as before.

## 0.2.5

- Radios of one choice are one Tab stop; a one-choice `TermToggleGroup` that can't be emptied (a segmented control)
  is a group of radios too; stands on ui_core 0.3.4.

## 0.2.4

- `TermGrid.widthOf` counts Arabic's letter mark (U+061C) as no cell, as it counts the other direction marks.

## 0.2.3

- Terminal speaks Arabic and German as well as English.

## 0.2.2

- The number field is one keyboard stop, as a spin button is; keyboard focus is now the cursor.

## 0.2.1

- Navigation destinations keep their names at large text sizes; phone confirmation sheets start with the warning
  visible; slipway opens the run selected in the overview; deployment commands open the requested environment;
  progress bars leave room for the percentage, and toggle groups wrap their choices on narrow screens.

## 0.2.0

- Built on `ui_core` 0.3.0; `showTermDialog`, `showTermSheet`, `showTermConfirmDialog` and `showTermActionSheet`
  push `ui_core`'s `DesignDialogRoute`, no longer Flutter's `RawDialogRoute`; `TermTabBar` is a `StatefulWidget` (it
  owns a `DesignTabController`), no longer a `StatelessWidget`; `TermTabBar` is one stop for Tab, on the current tab.

## 0.1.1

- The package's tests come in three tiers.

## 0.1.0

- First release; `TermThemeData.from(palette, accentSlot:, accent:)` holds the accent to 4.5:1 (`termReadable` pulls
  a colour until it does); `TermThemeData` with night, paper and monochrome presets, `copyWith`, `lerp` and value
  equality; tap floors on the lattice; open lists by the keys.
