## 2.0.5

- **The current page is a key, not a key turned off.** `TermPagination` told a screen reader that the page the reader is on was turned off, left it out of the focus order and showed the arrow over it. It now stays a key among its neighbours, as MUI's and USWDS's pagination keep it: a screen reader hears it as the current page, it takes focus and the click as they do, and a press on it changes nothing. It looks as it did.

## 2.0.4

- **A slider's cursor follows its state.** `TermSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. Its block showed the click cursor. A style's `mouseCursor` is read at `disabled` and `dragged`, and shows over the rule and the block alike.
- **The split view's divider holds one cursor.** `TermSplitView`'s divider shows ui_core's resize cursor (it showed the column-resize cursor, and a drag flickered between the two) and holds it for the whole drag. A style's `mouseCursor` still shows at rest.
- **Reorderable rows grow with their content.** A `TermReorderableList` row is at least a line (two under a finger) and grows with its words (a subtitle, large text) instead of running into the next row. Its handles show ui_core's grab cursor and grabbing for the whole drag, or a style's `mouseCursor` at each state.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.0.3

- Long tab labels end with an ellipsis before the scroll chevrons and keep their number in view.

## 2.0.2

- ASCII and custom glyph frames keep their bottom border and its labels below wrapped content when the height falls
  between grid lines.

## 2.0.1

- A screen reader hears which of `TermPageDots`' dots (with `onChanged`) is the page shown: that dot reads selected
  and the others not, as `TermPagination`'s pages do.

## 2.0.0

- **2.0: make it yours.** Every part takes a `style:` over its slot in the theme, and Terminal's signature elements
  are options on the theme with Terminal's own as the defaults. Untouched, every part draws as in 1.0 but for the
  three fixes below (a fill inside its brackets, a chosen chip's mark, a right-to-left pagination's chevrons). Needs
  ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).
- **Every part reads every slot that applies.** Each part draws the `TermStyle` slots it has a place for, from its
  `style:`, then its slot in the theme, then Terminal's own: fixed, minimum and maximum size, alignment, shape, border
  radius and corners, side, padding, text style, icon size, shadows, the tap target and the pointer's cursor. A
  style's outline draws round the part in place of its brackets or box lines, the press's fill inside it; shadows fall
  outside the part's shape, never through one with no fill. A slot that can't apply is named in the part's `style` doc
  (a pane's `depth`, a table's outline, a chart's side, a spinner's text style).
- **Checks, radios and switches, any size.** `checkboxStyle`, `radioStyle` and `switchStyle` (or a part's `style:`)
  set the box with `fixedSize` and its outline with `shape`, and a control's height is its style's `minimumSize`. The
  tap target stays at the theme's `tapTargets` floor, so a small box keeps a full target.
- **The part themes in one place.** `TermThemeData.components` (`TermComponentThemes`) holds each part's style;
  `copyWith(buttonStyle: ...)` and the rest still take them by their flat names.
- **Nested corners stay concentric.** Under an app's outline, what stands in a frame keeps the frame's corners less
  the inset, never below 0: a pane's list tiles, a menu's rows, the command palette's commands, a pane in a pane, a
  button group's buttons and a toggle band's chosen end. A shape on the nested part's own `style:` still wins.
- **Content is widgets.** Titles, labels, messages, footers and glyphs are Widgets: a `Text` takes Terminal's type and
  is cut by cells as before, and a screen reader hears its words; any other widget is laid out in the part's text
  style, on whole cells and lines. Fields take `label`, `hint`, `helper` and `error` widgets beside `labelText` and
  `hintText`; a widget label is cut into the frame's top line at its width. `TermSelectItem.child`,
  `TermTree.labelBuilder`, `TermToggleGroup.labelBuilder` and `TermTooltip.content` take widgets too. Strings stay
  where Terminal types or cuts by cell: table columns, chart series, toasts, palette titles, breadcrumb steps and the
  app's title.
- **Signature options on the theme.** `box` (`TermBoxSet`: a weight, single, doubled or dashed lines, square or
  rounded corners, or glyphs of your own cell by cell; `light`, `heavy`, `doubled`, `rounded`, `dashed`, `ascii`),
  `brackets` (`TermBracketSet`: square, round, angle, none or a pair of your own, per kind of part), `cursor`
  (`TermCursor`: block, bar, underline or outline, blinking or steady), `spinner` (`TermSpinnerFrames`: braille, dots,
  line, pulse or your own), `bars` (`TermBarGlyphs`: blocks, shades, ascii, braille, dots), `crt` (`TermCrt`: glow,
  scanlines, tint and vignette over the app; off by default), `glyphs` (`TermGlyphs`: every mark a part draws, by
  role), `motion` (`TermMotion`: the press, move, reveal and surface springs, the screen change and the caret's
  blink), `face` and `grid`, `tapTargets`, and `extensions` for an app's own tokens, lerped with the theme. Each is
  shown in the README's "Make it yours".
- **Colours as given.** `TermThemeData.from` and the palettes draw the colours you pass: no tone is darkened or
  lightened on the way. A face's advance, a grid's line height and an avatar's lines are no longer asserted.
- **Presets as code.** `example/lib/presets` holds five to copy, each a name, a line on what it is, a style with no
  colours of its own and its own palette by day and by night, so a style dresses any palette: Soft shell (rounded box,
  round brackets, a bar cursor, two-line controls), Mainframe (heavy box, a steady block, a quiet tube, screens that
  cut), Operator (doubled box, an underline cursor, braille, a tight grid), BBS (an ASCII box and marks, angle
  brackets) and Modern TUI (no brackets, faint filled buttons, thin bars). Terminal's own is as published.
- **The pointer's cursor is a slot like the rest.** A style's `mouseCursor` shows over every part that takes a press,
  from its `style:`, then its slot in the theme, then Terminal's own: a click over what presses, the arrow over what
  doesn't, a text cursor over a field and the resize arrows over a split view's rule. A part that takes no press of
  its own (a banner, a button group, a dialog's pane) names it in its `style` doc.
- **A fill stands clear inside its brackets.** A chosen chip's fill and a pressed radio's, switch's or button's kept
  no ground from round, angle, doubled or heavy brackets (a round bracket's ends reached into the words' cells, so a
  chosen chip's fill ran into its `(`; Soft shell's filled button touched both). Those brackets stand out until their
  ink keeps ground from the fill, the same on both sides, left to right and right to left, at every height; light
  square brackets (Terminal's own buttons and checkboxes) don't move. A test paints the fill and the brackets apart
  and reads the gap on every row for each preset, both ways.
- **A chosen chip's mark stands a cell in from its fill.** `( ✓ failed )`: the mark stood on the fill's start edge
  while the words ended a cell short of its end. Now a cell of fill leads the mark as one follows the words, left to
  right and right to left, and an unchosen chip holds its words in the middle, `(  failed  )`; a chip is a cell wider,
  the same chosen or not. A test reads the ground either side of the ink inside the fill for each preset, by day and
  by night, both ways.
- **Right to left, a pagination's chevrons point off their edges.** The previous page's points to the start (`›` right
  to left) and the next page's to the end; they pointed inward. A test reads their direction from the pixels in both
  directions, beside the tree's, the disclosure's, the select's and the tab bar's.
- **An error or a part turned off keeps its ink under an app's side.** A plain `side` (or `edge`) from the app gives a
  field's frame, a choice's or a button's brackets and a chip's outline their width and shape in every state, but an
  error keeps the danger ink and a part turned off its faded rule, as Material's InputDecorator keeps its error colour
  under a plain border. A side that answers the state itself (a `WidgetStateProperty`) is the app's ink for it. In
  the parts library, `termKeepsStateInk` and `termEdgeOf` read it, and `termSideOf` keeps the part's ink. A test
  draws each part in its state under a plain 2 px side and under one that is the state's ink, byte for byte.
- **A toggle group's rule is one cell everywhere.** The `│` between two choices took its glyph's measured width, a hair
  over a cell on Linux (9.00006 px at 15 px), so a strip of whole-size choices stood off its cells there. It takes one
  cell on every platform; nothing moves on the others. A test measures the rule and the strip.

### Moving from 1.x

`dart fix --apply` makes the moves that are renames: `TermStyleOf` is ui_core's `RawStyleOf`; `TermStroke` is
`TermBoxSet` and a theme's `stroke:` its `box:`; `TermBracketShape` is `TermBrackets` and a bracket painter's `shape:`
its `brackets:`; `TermToggleGroup`'s `selectFollowsFocus:` goes (it changed nothing). The rest by hand:
- A text slot takes a Widget: `TermButton(label: 'deploy')` is `TermButton(label: Text('deploy'))`. Given as a String,
  wrap it in `Text`: `TermDisclosure` (`title`), `TermDivider` (`label`), `TermTimelineEntry` (`title`),
  `TermSplitButton` (`label`), `TermLink` (`label`), `TermButton` (`label`), `TermIconButton` (`glyph`), `TermTag`
  (`label`), `TermChip` (`label`), `TermDialog` (`title`, `footer`), `TermConfirmDialog` (`title`, `message`),
  `TermSheet` (`title`, `footer`), `TermCombobox` (`prompt`), `TermSectionHeader` (`title`, `trailing`),
  `TermNavigationDestination` (`label`, `glyph`), `TermTopBar` (`title`, `subtitle`), `TermScreen` (`title`,
  `subtitle`), `TermSideBar` (`title`), `TermStatusLine` (`mode`), `TermBanner` (`message`, `title`), `TermEmptyState`
  (`title`, `message`, `glyph`), `TermSideSheet` (`title`, `footer`), `TermSheetAction` (`label`), `TermActionSheet`
  (`title`, `message`), `TermPopover` (`title`), `TermHoverCard` (`title`), `TermMenuItem` (`label`), `TermPane`
  (`title`, `trailing`, `footer`), `TermMeter` (`label`, `reading`), `TermCheckbox` (`label`), `TermRadio` (`label`),
  `TermSwitch` (`label`), `TermStatusView` (`title`, `message`), `TermTextField` (`prompt`), `TermScaffold` (`title`),
  the `title` and `message` of `showTermConfirmDialog` and `showTermActionSheet`, and in the parts library the `label`
  of `TermMenuRow`, `TermCellFace` and `TermBracketFace`. `TermTabBar(tabs: ['logs', 'env'])` is `TermTabBar(tabs:
  [Text('logs'), Text('env')])`.
- A theme's part styles: `theme.buttonStyle` is `theme.components.button`, and `TermThemeData.raw(buttonStyle: s)` is
  `TermThemeData.raw(components: TermComponentThemes(button: s))`; `copyWith` takes the flat names as before.
- Corners are the box set's: `TermThemeData.dark(corners: TermCorners.rounded)` is `TermThemeData.dark(box:
  TermBoxSet.rounded)`, and heavy with rounded corners `box: TermBoxSet(weight: 2, corners: TermCorners.rounded)`. In
  the parts library, `TermFramePainter(rounded: true)` is `TermFramePainter(box: TermBoxSet.rounded)`.
- `TermMotion.press`, `.move`, `.reveal`, `.surface`, `.screen` and `.caretHalfPeriod` are no longer statics: read the
  theme's, `context.termTheme.motion.press`; `TermMotion.standard` holds Terminal's own. `TermMotion.spinnerFrame` and
  `termSpinnerFrames` went: the theme's `spinner` (`TermSpinnerFrames`) holds the frames and their interval.
- `tone.glyph` is `tone.glyphOf(context.termGlyphs)`: the marks are the theme's.
- `TermInset` went: a pane's padding is an `EdgeInsetsGeometry`. `TermPane(padding: TermInset(start: 2, end: 2))` is
  `TermPane(padding: context.termGrid.cells(2))` (cells across, lines down), and `TermInset.zero` is
  `EdgeInsets.zero`, which `TermPane.list` takes by default.
- `TermThemeData.from` no longer darkens or lightens a colour, `accent` included: pass the tone you want drawn.
- In the parts library, `termWords` went (a part's words come from its widget; Terminal's own are
  `TermLocalizations.of(context)`), and `TermFieldFrame` is a `StatefulWidget`.
- A style's slots that 1.x left unread now draw (an outline, a side, shadows, a size, padding or a text style on parts
  that skipped them), `mouseCursor` among them: remove any you set that 1.x ignored.

## 1.0.1

- Requires ui_core 1.0.1 (ui_core_test 1.0.1 for the checks): on a desktop, a `TermScrollArea` shows one scroll bar,
  Terminal's, under `TermApp` and under a `MaterialApp` with `TermHost`; on ui_core 1.0.0 the app's own bar showed over
  it.
- `TermDisclosure`: closed, its mark points along the line in both reading directions: `▸` left to right, `◂`
  right to left (it showed `▸` in both), as `TermTree`'s does; open, `▾`. A test reads every chevron mark's
  direction from the pixels (tree, disclosure, select) in both directions.

## 1.0.0

1.0: from here a breaking change costs a major version.

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's. Its
  fixes come with it: a field's label shows the cursor its control shows (the text cursor over a text entry's label,
  as Material's does), and `RawDateField` and `RawTimeField` show the text cursor while they take input.
- `TermApp` and `TermApp.router`: an app on Terminal alone, on Flutter's `WidgetsApp`, as `CupertinoApp` is
  Cupertino's. It takes `CupertinoApp`'s parameters (routes, router, title, locales, shortcuts, actions, scroll
  behaviour, restoration) with `theme`, `darkTheme`, `palette` and `brightness`, and installs `TermHost` (theme,
  screen, toasts), Terminal's page change for every page pushed by name, the grid's words as the default text style, a
  scroll with Terminal's bar on a desktop and a stretch on Android, ui_core's and Terminal's words, each language's
  reading direction, and English words for a text field's copy and paste menu in any language. The README's first
  app, the example and the gallery run on it and import no material_ui, and the install line adds terminal_ui alone.
  `MaterialApp`, `CupertinoApp` or `WidgetsApp` with `builder: TermHost` keeps working.
- **Breaking.** One palette ships, Terminal's own: `TermThemeData.dark()` and `.light()`, named for a picker by
  `TermThemeData.defaultPalette`. `TermThemeData.palettes`, `TermThemeData.preset` and `TermThemeData.monochrome`
  are gone, with the five other palettes (harbor, dusk, mono, phosphor, amber): the docs site shows them as code to
  copy, built on the public API. `TermThemeData.fromPalette` and `TermApp(palette:)` take an app's own
  `RawNamedPalette`, its first swatch the accent; `TermThemeData.from` takes a whole `TermPalette`. README:
  "Palettes" is "Colour".
- **Breaking.** `TermCells` is gone: Terminal ships controls and a theme, and layout is Flutter's own. A `SizedBox`
  sized on the grid in force does what it did.
- **Breaking.** A part's words are `String?`: null takes the reader's words from `TermLocalizations` (Arabic or
  German in an app in either), and a string is shown as given. Before, each was a `String` with Terminal's English
  word as its default, swapped for the reader's only when it equalled that word, so an app that passed `'cancel'` in a
  German app saw `Abbrechen`. The 17: `TermSkeleton.semanticLabel`, `TermOtpField.semanticLabel`,
  `TermFileField.hintText`, `TermConfirmDialog.cancelLabel`, `TermActionSheet.cancelLabel`,
  `TermCombobox.emptyText`, `.loadingText`, `.searchFailedText` and `.retryText`, `TermTagInput.loadingText`,
  `.searchFailedText` and `.retryText`, `TermCommandPalette.hintText`, `.emptyText` and `.title`,
  `TermDatePicker.hintText` (null: the reader's date form) and `TermDateRangePicker.hintText`. The same parameters of
  `showTermConfirmDialog`, `showTermActionSheet` and `showTermCommandPalette` are `String?` too.
- **Breaking.** The main library is the parts an app places. Moved to `terminal_parts.dart`: the painters and faces
  the parts are drawn with (`TermFramePainter`, `TermRulePainter`, `TermBracketPainter`, `TermBracketShape`,
  `TermCursorPainter`, `TermBraillePainter`, `TermBlocksPainter`, `TermGap`, `termDoubleGap`, `termPaintCursor`,
  `termSpinnerFrames`, `TermTapTarget`, `TermStateSprings`, `TermCursorCells`, `TermCursorSpan`, `termStrokeWidth`,
  `termCursorInk`, `TermFieldFrame`, `TermFieldLine`, `TermMenuRow`, `TermMenuReveal`, `TermBracketBand`,
  `TermCellFace`, `TermBracketFace`, `TermSpring`, `TermStepper`, `termRowShade`, `termMatchRanges`, `termKeyLabel`,
  `termKeysShown`) and the gallery's inventory (`TermInventoryGallery`, `termInventory`). The font names
  (`termFontPackage`, `termFontFamily`, `termFallbackFontFamily`, `termRegisteredFamily`) are private:
  `TermFace.jetBrainsMono` says them.
- `TermThemeData(corners:)`: `TermCorners.square` (Terminal's own) or `TermCorners.rounded`, box drawing's arcs
  (`╭ ╮ ╰ ╯`) half a cell across on every frame, a raised pane's ground and an open list's field following them;
  through `.dark`, `.light`, `.from`, `copyWith` and `lerp`.
- A `TermTheme` of the other brightness from the one around it paints its own background under its subtree, so a
  night pane on a paper page reads (before, its words stood on the paper at 1.23:1).
- A press, an open list's reveal and a frame's move settle within 150 ms (to 1%): `TermMotion.press` and `.reveal`
  take stiffness 2200 (was 1600), `.move` 1600 (was 700).
- `showTermToast` keeps a toast at least 4 s, and at least 10 s with an action, whatever `duration` asks (null still
  keeps it until it is dismissed).
- **Breaking.** `showTermToast(context, ...)` shows a toast, as `showTermDialog` and the other overlays' functions
  do; the static `TermToaster.show` is gone.
- **Breaking.** `TermOtpField` takes `errorText`, as the look's other fields do, in place of `isError`: the words
  say what is wrong on the line under the code, after a `✗`, and every bracket turns the danger ink while it is
  given.
- `TermTree`: the keys' cursor starts after a row's guides, so a branch's line runs on unbroken past the row the
  keys are on, and the guides are drawn the row's whole height, so under a finger (rows two lines tall) they join
  from row to row. Right to left the branches turn towards the names and a closed node's mark points left; they
  turned away. A row at any depth is a top row's height; only where it starts moves.
- `TermPaletteSwatch`: a palette as a settings choice shows it, a three-cell screen in the palette's ground with its
  accent as the cursor's block, edged in the row's ink so it stands apart on every palette's ground by day and by
  night. It sits after a `TermRadio`'s words (`trailing`) or at the end of a `TermListTile`, and says nothing to a
  screen reader (the row names the palette). The example's settings use it.
- `TermChip` reads as a toggle button, selected or not, as `RawSegmentedButton`'s many and Material's `FilterChip`
  do. It read as a checkbox (checked), unlike the family's other choices. `TermToggleGroup` reads as
  `RawSegmentedButton` already: one choice as radios in a group, many as toggle buttons.
- The main library re-exports the text input types Material's and Cupertino's text fields carry (`TextInputType`,
  `TextInputAction`, `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a `TermTextField`'s
  `keyboardType` and `textInputAction` need no import of `package:flutter/services.dart`.

### Moving from 0.8

1. Raise the constraint to `terminal_ui: ^1.0.0`.
2. Code that passes these words is unchanged; code that reads one of the 17 fields above as a `String` reads a
  `String?` now (`dart analyze` points at each; no `dart fix` can choose the fallback for you). An app that passed
  Terminal's English word to get the reader's words (`cancelLabel: 'cancel'`) leaves it out now.
3. An import of `package:flutter/services.dart` kept only for `TextInputType`, `TextInputAction` or
  `TextCapitalization` beside `terminal_ui.dart` is now unnecessary (`unnecessary_import`): remove it.
4. The palettes, where `dart analyze` points: `TermThemeData.palettes` becomes a list of the app's own, starting
  with `TermThemeData.defaultPalette`; `TermThemeData.preset('standard', brightness)` is
  `TermThemeData.of(brightness)`; `preset` of harbor, dusk, mono, phosphor or amber is that palette's code from the
  docs site (its theme by day and by night, for `TermApp(theme:, darkTheme:)` or `TermHost`'s); and
  `TermThemeData.monochrome(brightness: b)` is the docs site's mono, `TermThemeData.of(b)` with its accent and
  tones in the words' ink (`copyWith(accent: t.foreground, onAccent: t.background, success: t.foreground, ...)`).
5. `TermCells(cols: c, lines: l, child: child)` becomes `SizedBox(width: context.termGrid.cols(c), height:
  context.termGrid.lines(l), child: child)`.
6. A name `dart analyze` no longer finds in `terminal_ui.dart` (a painter, a face, `TermSpring`, `TermStepper`,
  `termKeyLabel`, the inventory) is in `package:terminal_ui/terminal_parts.dart`: import it beside the main library,
  with `show` for what you use.
7. `termFontFamily` is `TermFace.jetBrainsMono.family`, `termFallbackFontFamily` is
  `TermFace.jetBrainsMono.fallback.first`, `termFontPackage` is `TermFace.jetBrainsMono.package`, and
  `termRegisteredFamily(family)` is `'packages/terminal_ui/$family'`.
8. `TermToaster.show(context, ...)` is `showTermToast(context, ...)`, with the same parameters.
9. `TermOtpField(isError: wrong)` is `TermOtpField(errorText: wrong ? 'that code is wrong' : null)`, the words your
  app's own.
10. Optionally, an app that has no other use for Material moves from `MaterialApp(builder: (context, child) =>
  TermHost(child: child!), ...)` to `TermApp(...)` with the same routes, and drops material_ui from its pubspec.

## 0.8.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps. **Breaking**, through the
  main library, which re-exports ui_core: its behaviours are named for what they do (`RawRadioGroupTraversal`, which
  goes round sibling `TermRadio`s in a `RadioGroup`, was `RadioGroupKeyboardFix`; `RawTooltipFocusTrigger`,
  `RawTapTargetPadding`, `RawRoutePresentation` and `RawRoutePresentationScope` the same), and the rest of ui_core
  0.9.0's list (its CHANGELOG, "Moving from 0.8").
- Every part that says a status by its colour says it in a glyph too, so it reads in a one-ink palette (mono, phosphor,
  amber): a toned `TermTag` writes its tone's glyph before its words (` ! prod `), a success, warning or error
  `TermBadge` before its count (` ✗ 3 `), and a `TermMeter` past `high` writes `!` after its reading, past `full` `✗`.
  A neutral tag and an info badge read as before.
- README on the family's template: desktop and phone pictures by day and by night, one install line and a first app.
  The example, Shelf, opens the first book beside the list on a wide window; on a phone a book has its own screen.
- The main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do: an
  app's `Widget`, `Text` and `Column` come with `import 'package:terminal_ui/terminal_ui.dart';`.
- `terminal_parts.dart` (for a component copied out of the package) and `terminal_host.dart` follow semantic
  versioning with the main library, as ui_core's `host.dart` and `inventory.dart` do from 0.9.0. They export what
  they exported in 0.7.3: every helper in `terminal_parts.dart` is one a copied component needs.

### Moving from 0.7

1. Raise the constraint to `terminal_ui: ^0.8.0` and run `dart fix --apply`: it renames ui_core's behaviours in
   every file that imports `terminal_ui.dart`, `terminal_parts.dart` or `terminal_host.dart`.
2. By hand, where `dart analyze` points: ui_core 0.9.0's CHANGELOG lists the rest (a split button's or a scroll
   area's builder, `RawTreeController.expand`, `RawChartTable.xHeader`, dates without `DisplayFormat`).
3. An import of `package:flutter/widgets.dart` beside `terminal_ui.dart` is now unnecessary (`unnecessary_import`):
   remove it, and `material_ui`'s too where a file uses none of Material's own names.

## 0.7.3

- `TermListTile`: in a narrow row a long title or subtitle (plain `Text`) wraps at whole words, a line more for
  each, as Material's `ListTile` does. A word longer than the line is cut after its last whole letter, with `…`,
  and a screen reader hears the words whole, once. Before, each kept one line, so at 200% text on a phone the books
  read `The Left…` and `Pride an…` and couldn't be told apart without opening them. Where the words wrap, the
  words at the end (a status, a time) stand after their last line if they fit there, else on a line of their own.
- `TermListTile.action` stands on the title's first line in a row of more than one line, its face at the top of its
  target. It stood centred on the row, between two lines.
- README, Languages: one list of delegates (material_ui's, ui_core's and Terminal's), and that an app on material_ui
  needs no `flutter_localizations`. Without `RawWidgetsLocalizations.delegate`, ui_core's words and figures stay
  English; the README said nothing needed setting up. The example lists the same delegates.
- README, Forms: clearing the form after a save, and checking as the reader types where Flutter's `Form` takes
  `autovalidateMode`.
- `TermHost`: its doc says which theme it gives by day and by night (`theme` and `darkTheme`, or the palette's),
  that the window's width plays no part, and that the grid is Terminal's density.

## 0.7.2

- Requires ui_core 0.8.7 (ui_core_test 0.6.3 for the checks).
- `TermNavigationBar`: a phone's window list stays one line as text grows, as Material's NavigationBar does. Its
  words grow with the reader's text to 1.3 times their size at most (the cap Material puts on its labels). Where the
  line can't hold every window's number and name, the names stand alone (`home  runs*`), then closer, a blank cell
  between each and the next, and where it can't hold those, the longest are cut first, after a whole letter,
  with `…`. Every window keeps its mark and stays a target
  40 dp or more each way, the current one's block a cell or more off the screen's edges, and a screen reader hears its whole name. Before, at 150% text on a phone, the third window
  went to a second line on its own.
- `showTermSheet` (and so `showTermActionSheet` and the y/N question at a phone's width) is on ui_core's bottom sheet
  route, as the family's sheets are. On a phone it stands on the window list and the status line, which show under
  the dimmed screen, and a tap on them closes it (it covered them). It still comes up in place in a very short fade,
  and no drag moves it.
- `TermMeter`: where its label, a cell of its bar and its reading don't fit on one line (a phone at 200% text), the
  reading takes the line under them, whole. It ran past the pane's edge.
- `TermListTile`: the end's words on a line of their own may take all of it. They kept half, so at 200% text on a
  phone `reading` showed as `read…`.

## 0.7.1

- Requires ui_core 0.8.5 (ui_core_test 0.6.2 for the checks).
- `TermScreen`: a screen's title line (a back key where its route can go back, heard as the platform's word for
  back), then its body, scrolling, at most `maxCols` cells wide at the screen's start (`TermScreen.formCols`, 72,
  for a desk's form). The example's screens are `TermScreen`s, and the README's list pushes one.
- `TermTopBar`: the title wins the line. Where neither the path nor its last steps fit beside it, the title stands
  alone, cut at its end where it must be, and a screen reader hears the path with it (the path took the title's
  place).
- A destructive action carries the danger's `✗` before its words: `TermButton` (plain and filled), a confirm's yes,
  a menu's, a context menu's and a sheet's entry (`TermMenuRow.danger`) and `TermBracketFace.danger`. In a palette
  of one ink (`mono`, `phosphor`, `amber`) the danger's ink is the words', so the glyph is what tells it apart; a
  screen reader hears the words alone.
- `TermListTile`: in a two-line row, where the subtitle and the words at the end don't both fit, the end's words take
  a third line of their own, at the end, as they go under the title of a row without a subtitle (an author at 150%
  text on a phone kept six to eight characters).
- The palettes' labels are lower case, as every word Terminal shows (`standard`, `harbor`, `dusk`, `mono`,
  `phosphor`, `amber`); their ids are unchanged.
- A part's corners stay fixed (ui_core's `cornerFreedom: fixed`); the README says so.

## 0.7.0

- Requires ui_core 0.8.1 (ui_core_test 0.6.1 for the checks).
- `TermHost`, the one mount, in the main library: the theme for the brightness in force (`theme` by day,
  `darkTheme` by night, or a `palette`'s; `brightness` pins one, null follows the device), the screen behind the
  app, the status bar's polarity and the toaster `TermToaster.show` needs. A change of appearance or palette blends
  across in 200 ms; under Reduce Motion it cuts.
- `TermScaffold.branches`: each place keeps its own stack of screens. A screen pushed on a place keeps the rail or
  the side pane beside it while a phone's window list (and the status line over it) steps away; back pops it, and
  choosing the place again goes back to its first screen (`navigatorKeys`, `backBehavior`, `hideBarOnPush`).
  `TermScaffold.body` is nullable for it. A shell across the top (`RawNavigationMode.top`) draws the window list.
- Palettes: `TermThemeData.palettes`, the six as ui_core's `RawNamedPalette` (an id to store, a label, swatches by
  day and by night), and `TermThemeData.fromPalette`, which takes one of them or an app's own. **Breaking:**
  `TermThemeData.presets` (the ids) goes; read `TermThemeData.palettes.map((p) => p.id)`.
- List rows: the row's width decides its lines, not the input. From `TermListTile.besideCols` (56) cells a row is
  one line, its subtitle a column beside the title; narrower (a phone, whatever the pointer) it is two lines. Under a
  finger it is two lines tall either way. The words at the end take at most half the row, and in a two-line row with
  a subtitle they stand at the end of the second line in every row, so a list's ends keep one column.
- A toggle group's brackets stand at their cells' outer third (`TermBracketPainter.stemAt`), so a chosen end cell's
  fill keeps clear of them.
- `TermDescriptionList`'s lines are each one grid line tall, whatever face draws a glyph (`★` in a fallback face
  took a row off the grid).
- `TermRadio.trailing`: cells after the label, one cell between, outside the cursor (a palette's ink as `██`), out of
  the radio's name.
- A date field low on a page brings itself up first, so its calendar opens under it rather than over the form above.
- `TermTextField`'s doc gives a form's check (`TextFormField`'s validator, the Terminal way).
- **Breaking:** `termContrast` goes (`dart fix` moves callers to `RawPalette.contrastRatio`); `termReadable` goes
  (`RawPalette.readableTone(color, on: [ground])`, or `TermThemeData.from`, which steps its accent itself);
  `TermLocalizations.confirmKeysHint` goes (a confirm dialog names its keys in its `[y/N]`): drop an override of it.
- The example is one app to copy, Shelf, a reading list (`example/lib/main.dart`): the host by day, by night or as
  the device is, the shell with three places, a list with a pushed screen, a form that checks its answers and a date,
  a question popped with its answer, and the settings with the six palettes, each shown by its name and its ink. The gallery moves to
  `example/lib/gallery.dart`.
- The README: install, the mount, "Build an app" (the shell, a list and its screens, forms, questions and toasts, the
  palette picker), and a building-blocks table.

## 0.6.1

- The README opens with a first app of twelve lines (`example/lib/minimal.dart`, which the example's analysis
  compiles); the fuller setup, which loads the fonts before the first frame, follows under Theme setup.
- Needs ui_core_test 0.5.3 for the checks.

## 0.6.0

- Needs ui_core 0.7.2 (ui_core_test 0.5.2 for the checks).
- Six palettes, each by day and by night: `TermThemeData.preset(id, brightness)` takes `standard` (Terminal's own,
  `TermThemeData.dark()` and `.light()`), `harbor` (a navy screen, a blue accent), `dusk` (a plum screen, a magenta
  accent) or one of three drawn in one ink, `mono` (`TermThemeData.monochrome`), `phosphor` (green) and `amber`;
  `TermThemeData.presets` lists them. Every role reads at 4.5:1 on the background and the surface, the frames at 3:1.
  The gallery's foundations page shows the six.
- `TermThemeData.from` steps an accent that reads under 4.5:1 on the background or the surface, lighter by night and
  darker by day in its own hue, where it asserted. A brand colour reads on the surface too: one that read on the
  background alone drew a pane's chosen words under 4.5:1.
- `termContrast` and `termReadable` are deprecated for ui_core's `RawPalette.contrastRatio` and
  `RawPalette.readableTone` (or nothing: `from` steps its accent itself). They go in 0.7.0. A disabled filled button's
  words are stepped by `readableTone` now, in their own hue: a shade off what they were, at 4.5:1 still.
- `TermGrid.widthOf` measures a run of letters no Terminal face draws (Arabic, the Indic scripts, Thai, ...) as the
  theme's face and its fallbacks draw it, rounded up to whole cells; it counted each letter a cell. A phone's window
  list in Arabic stood on two rows (45 cells, 405 px, at 390) where its names, drawn, fit on one. On the web the
  script's face arrives after the first frame: `TermTheme` builds what reads its grid again when the platform's fonts
  change, and `widthOf` measures the face that came.
- A tag input's tags, a `TermButtonGroup` and a `TermBreadcrumb` wrap as ui_core's `RawChipGroup`: the targets reach
  into the space between the faces. At a finger, faces narrower than a target stand closer, their targets meeting: two
  icon buttons stand 21 px apart (were 30). Words wider than a target, and every group at a pointer, stand as before.
- A `TermMedia`'s alt words, shown while its picture loads or where it fails, are the dim words stepped until they read
  at 4.5:1 on its shade (4.18:1 by night, 3.68:1 by day).
- A chosen `TermListTile`'s dim words (its subtitle) read at 4.5:1 on the row's shade where its pane is not the active
  one; they read 3.7:1 to 4.2:1. `termRowShade` is on whole 8-bit channels, the shade the screen draws.
- A `TermNavigationBar`'s window numbers, a `TermNavigationRail`'s and a `TermTabBar`'s are written in the reader's
  digits, as Terminal's dates and times are: an Arabic app's window list read "1:" beside its "٢٠ نوفمبر".
- The README links the docs site, Stint and the API reference.

## 0.5.2

- On a phone a toast stands a line clear of `TermScaffold`'s status line, which stands on the window list: the line is a bar there too, in the shell's bar with the window list, and the toasts stand above both. It stood on the line, over the page's last line (an editor's Save). The window list alone is still the tab bar, and at the widths with a rail or a side pane nothing moves.

## 0.5.1

- After a `TermMeter`'s blocks (and a `TermProgress`'s and a bar chart's), the first dot stands one dot gap from the blocks' end, the gap between two dots, whatever eighth of a cell the blocks end on. The dots follow the blocks at the cells' pitch, one for each cell the blocks leave, as before. On the cells' middles a dot after a part block stood up to a cell and a half from it (about 9 px against 5 between dots), and one after a whole block half a gap.

## 0.5.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`, `RawModalDialogRoute` and the rest).
  `dart fix --apply` renames them in an app (ui_core's `lib/fix_data.yaml` holds them); Terminal's code, docs and
  examples use the new names, the README's `RawWidgetsLocalizations` among them.
- A date picker's days are written in the app's digits by ui_core (`RawCalendarDayDetails.label`), as Terminal wrote them.
- A toast stands a line clear of `TermScaffold`'s status line where the line runs the screen's width at its foot (beside a
  rail or a side pane, or with no destinations), as it stands clear of a phone's window list. It stood on the line,
  over the page's last line (a detail pane's Save).
- A `TermTooltip` shows nothing over the `TermMenu` or `TermPopover` its control opened. A press by a screen reader,
  or by the web's semantics, left a resting pointer's tip to show over the open menu.
- A meter's and a progress bar's blocks stand on whole pixels: a fill ending part way into a pixel drew a soft line
  along its end.

## 0.4.0

- Needs ui_core 0.5.1.
- Under the app's shell or a toaster, a heading and the text after it are read as two nodes again, the heading as a header; ui_core
  0.5.0's keyboard shortcuts over the whole app merged them into one.
- While a page covers the shell's window list, a toast stands one line over the screen's foot, and over the list
  again as the page goes.
- Renames `termStroke` to `termStrokeWidth`: it differed from the `TermStroke` enum by case alone.
  `dart fix --apply` moves your code.
- Renames `TermCombobox.errorText` and `TermTagInput.errorText`, the words a failed search shows, to
  `searchFailedText`: a field's `errorText` is its error, as `InputDecoration`'s is. `dart fix --apply` moves your code.
- `TermDialog`, `TermSheet` and `TermConfirmDialog` lay their keys out with ui_core's `RawActionBar`: in one row
  while they fit, else stacked in one column of one width, the confirming key on top.
- A `TermButton` given more width than its words stands them in the middle, between its brackets; given less,
  its words wrap onto more lines and its brackets grow with them, as a Material button's label wraps, so an action
  is never cut short.
- `TermCombobox` and `TermTagInput` say on their input whether their list is expanded.
- `TermTagInput`'s help is read on its words' node, with tags or none, as a text field's is; it was drawn in
  its frame and read nowhere.
- `TermSelect` opens with the focus on its chosen option (none chosen: its first), and `TermDatePicker` and `TermDateRangePicker` on the
  chosen day, from the first frame.
- `TermDatePicker` and `TermDateRangePicker` ask for their whole month (`RawPopoverFit.whole`).
- `TermToaster` keeps one line between its toasts and the screen's foot, as at its top; the app's shell keeps them
  clear of its tab bar.
- A title cut into a pane's or a field's border that runs past its line ends in an ellipsis by its drawn width
  too (a script the face lacks, set in a wider fallback), never cut mid-letter, and is read whole.
- In a right-to-left app `TermDatePicker`'s and `TermDateRangePicker`'s value stands at the field's start, as every
  field's value does; it stood at the end, beside the `▾`.
- `TermAvatarGroup`'s count of the rest is isolated, so a right-to-left app shows `+3`, not `3+`.
- `TermNavigationBar` shares a phone's width in equal cells, as Material's `NavigationBar` does, so its names stand
  evenly along the line whatever their lengths, each still starting on the character grid.
- `TermDataTable` keeps a column as wide as its heading and, if it sorts, its arrow, as Material's `DataTable`
  does, so a sorted column's `↑` or `↓` is never cut off; over numbers the arrow stands before the heading, so its
  words still end over their numbers.
- A field paints its error state from `invalid`, so a field marked invalid with no error words shows it too.
- At twice the text on a phone nothing runs past its line:
  - `TermMeter`'s bar takes the whole cells its line leaves;
  - `TermRating` grows with the text only as far as its width holds;
  - `TermAvatarGroup` shows as many avatars as fit and counts the rest;
  - a `TermTextField`'s `prefixText` and `suffixText`, and `TermNumberField`'s unit, stay whole while they fit
    the line, the words typed having the rest, as Material's `InputDecorator` lays them out; when the add-ons
    alone run past the line, the longer is cut with an ellipsis rather than painted over the other, and keeps its
    first two letters;
  - `TermDataTable` scrolls sideways when its columns don't fit, as `TermTable` does, each column then as wide as
    its widest words, as Material's `DataTable` is; a cell longer than a width you give ends in an ellipsis;
  - `TermNavigationRail` scrolls when its destinations don't fit its height.
- terminal_parts: `TermTypeAhead.initial` goes. Give the row that should hold the keys `autofocus: true`; it takes
  the focus as the list mounts.

## 0.3.1

- Needs ui_core 0.4.1.
- `TermMenuBar` and `TermContextMenu` draw an entry marked `isDestructiveAction` in the danger ink.
- A raised pane (the command palette, a dialog, a sheet, an open list) stands on its ground out to its frame's outer
  line, no longer on a wider slab over the lines and words beside it. Words in its border blank what is under them,
  their cells past the line in the page's ground.
- `TermFramePainter.fill` covers the frame's inside out to its outer line and the cells of its border words; with
  `wordGround`, the words' cells past the line take that ground instead. `shadow` falls from the line.
- An open select or combobox keeps its field's frame or brackets on the list's ground.
- A focused text field's cursor blinks between a solid and a hollow block, so it always shows; under Reduce Motion it
  holds solid.
- `TermConfirmDialog` focuses its no as the default; its yes is an ordinary key, in the danger ink when it destroys.
  The question names its keys once, in `[y/N]`.
- Deprecates `TermLocalizations.confirmKeysHint`, which `TermConfirmDialog` no longer shows.
- A dialog's or a sheet's keys stand in one row when they fit, else one to a line at its end, as Material's
  `AlertDialog` stacks them.
- Adds `TermListTile.action`, a control after the row's end; the chosen row's bar runs under it.
- `TermLineChart`, `TermAreaChart` and `TermSparkline` read from the right in a right-to-left locale.
- `TermDatePicker` and `TermDateRangePicker` open their calendar above a field low on a phone when the month doesn't
  fit below, and scroll it when neither side holds it; it ran off the screen's foot.
- `TermSelect`'s list and the menus open above their field or button when the room under it is short of what they
  want; they kept to a sliver under it, as the look's own height cap hid their full height from the side choice.

## 0.3.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before. The ui_core
  types terminal_ui's API names take their new names: `DesignSplitAction`
  is `RawSplitAction`, `DesignOverlayInfo` is `RawPopoverInfo`,
  `DesignLocalizations` is `RawWidgetsLocalizations`, and so on.
  `dart fix --apply` moves your code.
- Radios of one choice stand in Flutter's `RadioGroup`, with ui_core's
  `RadioGroupKeyboardFix` round them, in place of ui_core's
  `DesignRadioGroup` (deprecated). Tab stops once, on the chosen radio (on
  the first that can be chosen while none is, or while the chosen one is
  turned off), and the arrows move and choose, Left and Right swapped right
  to left. A `TermRadio` in a group takes its `value` and `label`;
  `enabled: false` turns it off. One given `groupValue` or `onChanged`
  holds its choice itself, a Tab stop of its own, as before:

  ```dart
  // Before
  DesignRadioGroup<String>(
    options: const ['staging', 'production'],
    value: environment,
    onChanged: (value) => setState(() => environment = value),
    itemBuilder: (context, value, node, select) => TermRadio<String>(
      value: value,
      groupValue: environment,
      label: value,
      focusNode: node,
      onChanged: select == null ? null : (_) => select(),
    ),
  )

  // After
  RadioGroup<String>(
    groupValue: environment,
    onChanged: (value) => setState(() => environment = value),
    child: RadioGroupKeyboardFix<String>(
      child: Column(
        children: const [
          TermRadio<String>(value: 'staging', label: 'staging'),
          TermRadio<String>(value: 'production', label: 'production'),
        ],
      ),
    ),
  )
  ```
- A one-choice `TermToggleGroup` that can't be emptied (a segmented
  control) stands on `RadioGroup` too; Home and End still choose the first
  and the last segment.
- A radio is Flutter's `RawRadio` underneath, drawn as before. Its cursor
  shows for the keys only, as every other part's does.
- `TermTooltip` stands on Flutter's `RawTooltip`, drawn and moving as
  before: it opens half a second after the pointer arrives, on focus, and
  on a long press. A screen reader hears its message as the control's
  tooltip. Moving from one tooltip straight to the next now waits the half
  second again, as Flutter's `Tooltip` does.
- A `TermIconButton` given `selected`, and a password field's show and
  hide, read to a screen reader as a button that is selected or not, as
  `IconButton(isSelected:)` does, no longer as a switch.

## 0.2.5

- A text field's focus is its caret and its frame's one line, heavy in the
  accent (twice its stroke, as Material's outline goes from 1 to 2 px): the
  line no longer doubles round it. The same for a select, a tag input and a
  one-time code's cells. A doubled line is a pane's, for the pane the keys
  are in.
- A checkbox with an error prints a `✗` in the danger ink after its words,
  and keeps it when disabled (its brackets and words dim), so a locked box
  still says what is wrong with it.
- The pointer has a mark of its own, lighter than the keyboard's cursor and
  in ink alone: under it a button's, a glyph button's, a chip's, a
  checkbox's, a radio's and a switch's brackets take the accent (a filled
  button's, the words' ink), a slider's block takes the accent, and so do a
  tab's words. In a menu, the row the pointer moves to shows its words in
  the accent, and the first key puts the cursor on it.
- Radios of one choice are one Tab stop: Tab lands on the chosen radio (the
  first that can be chosen when none is), the arrows move and choose, round
  the ends and past one turned off, and a second Tab leaves. Group sibling
  `TermRadio`s with ui_core's `DesignRadioGroup` at the owner of their
  choice; each radio keeps the `focusNode` you give it.
- A one-choice `TermToggleGroup` that can't be emptied (a segmented control)
  is a group of radios too: the arrow keys always choose the segment they
  move to, all four of them, and Home and End choose the first and the last.
  `selectFollowsFocus: false` no longer keeps the arrows from choosing
  there. A toggle group whose choice can be emptied, or that takes several,
  works as before.
- Stands on ui_core 0.3.4.

## 0.2.4

- Charts write their figures in the reader's digits and separators, as the
  number field writes its value: a bar's value, a line or area chart's
  scale and readout, the points a screen reader hears, and a sparkline's
  reading (Arabic's `٢٫٥`, German's `2,5`). A figure of 1000 or more is
  grouped as the number field groups it (`1,482`).
- `TermGrid.widthOf` counts Arabic's letter mark (U+061C) as no cell, as it
  counts the other direction marks.

## 0.2.3

- A pressed tab tints its whole cell and leaves its words whole, as a pressed
  segment does, in place of a half fill rising from the foot across them.
- Terminal speaks Arabic and German as well as English. The words its parts
  say and write themselves now come from `TermLocalizations`, and follow
  the app's locale with nothing to set up: the pager, the page dots, the
  path, the steps, a tag's remove button, a table's page box, a file
  field's `browse`, a confirmation's question, its typed word and its keys,
  a sheet's `esc cancel`, the command palette's keys, a password field's
  `show` and `hide`, a refresh's words, a sparkline's reading and the
  colour picker's 16 names. The English defaults of words an app can pass
  (a dialog's `no`, a sheet's `cancel`, a search's `no match`,
  `searching`, `search failed` and `try again`, the command palette's
  title, hint and empty words, a skeleton's `loading`, a one-time code's
  name, a file field's `no file chosen`, a sheet's `esc close`) follow the
  locale too, unless the app gives its own. `TermLocalizations.delegate`, `forLocale` and
  `supportedLocales` are new. An app that implements `TermLocalizations`
  directly, rather than extending `DefaultTermLocalizations` as its docs
  say, implements the new words.

## 0.2.2

- Dates, times and the number field write their figures in the reader's
  digits (Arabic's Arabic-Indic ones), and the time field reads either
  those or ASCII ones. The date fields' hints, the time field's help line
  and the calendar's month arrows take ui_core's words for the reader's
  language; the time field's help and its error show the times it takes,
  `00:00–23:59`, instead of English words.
- The number field is one keyboard stop, as a spin button is: Up and Down
  step it, Home and End take it to its ends, and its `[-]` and `[+]` keys
  are the pointer's. A screen reader hears its name, its value and the
  values a step gives, in place of two keys named in English.
- A toggle group measures its choices' words as they are set before it
  puts them on one line, so words in a face other than the grid's (a
  script JetBrains Mono lacks) wrap instead of running past the line.
- Keyboard focus is now the cursor: an accent block over the focused
  part, its words and edge glyphs cut out of it, as a terminal shows a
  selection. It replaces the doubled brackets and focus rings on buttons,
  chips, toggles, tabs, checkboxes, radios, switches, sliders, ratings,
  rows, menus, links, crumbs, pages, calendar days and colour swatches.
  A chosen or filled part goes hollow, so chosen, pressed and focused
  read apart without colour. A checkbox, radio or switch puts its label
  under the cursor too, and a slider its whole rail. A select or date
  field also puts its value line under the cursor. A colour area takes it
  round its edge, and a line chart on its scale column. Text fields keep
  their doubled frame and caret. Focus shows only for the keyboard; a
  click never leaves it. The cursor glides in, and under Reduce Motion it
  (and a field's or pane's doubled frame) stands at once, with no fade. Against the part at rest, it changes at least a
  2 px line's area at 3:1 on every theme, night and paper, monochrome
  included. Page dots now show focus and a press.
- A calendar's days and weekdays grow with the system text size up to
  twice their size, as Material's calendar's do, so every day reads whole
  at 300%. A one-time code grows up to twice its size or the width it is
  given, whichever is smaller, so all its cells show on a phone. A bar
  chart's names and values grow up to 1.3 times their size, so its values
  stay on screen.

## 0.2.1

- Navigation destinations keep their names at large text sizes. Calendar
  highlights stay within their day columns, and date-range fields show both
  dates even when they need separate lines.
- Phone confirmation sheets start with the warning visible. Disabled
  filled buttons have readable labels on both the night and paper palettes.
- A typed confirmation's field stays whole beside the buttons while a long
  warning scrolls, and a dialog or sheet whose body is cut shows an arrow
  for the hidden part. Buttons stacked on a narrow sheet no longer leave a
  blank line between them.
- Slipway opens the run selected in the overview. At large text sizes the
  desk switches to a list with detail navigation when its panes no longer fit.
  The package title stays on one line on a phone.
- Deployment commands open the requested environment. The form requires a
  branch or commit, confirms production deployments, and discards edits on
  Cancel. Queued runs can be opened from the notification. Canceling an
  active run updates its status, steps, log and history.
- Progress bars leave room for the percentage, and toggle groups wrap
  their choices on narrow screens. Long confirmation titles wrap inside the dialog.
- Deleting a Slipway project removes it from Home, deployment targets and
  the run history, including its active run and logs.
- Requires `ui_core` 0.3.1.

## 0.2.0

Built on `ui_core` 0.3.0. Terminal's dialogs and sheets, tab bar, shell,
tooltip, rating and line and area charts take their behaviour from
`ui_core` (focus, keys, semantics, gestures) and keep Terminal's paint and
motion: they look as they did, and they do more. The constructors are
unchanged; the breaks below touch only code that told a dialog by its
route's type or held a tab bar's state.

### Breaking

- `showTermDialog`, `showTermSheet`, `showTermConfirmDialog` and
  `showTermActionSheet` push `ui_core`'s `DesignDialogRoute`, no longer
  Flutter's `RawDialogRoute`; the side sheet runs on a spring
  (`TermMotion.surface`, which keeps the 120 ms fade), as `ui_core` 0.3.0
  removed `DesignSideSheetRoute.transitionDuration`.
- `TermTabBar` is a `StatefulWidget` (it owns a `DesignTabController`),
  no longer a `StatelessWidget`. Its constructor is unchanged.

### Behaviour that changes

- A dialog or a sheet keeps Tab inside and gives the focus back to what
  opened it; Escape, Android's back and a tap outside close it through any
  `PopScope` in it. The y/N question is an alert to a screen reader.
- `TermTabBar` is one stop for Tab, on the current tab: the arrows move
  and choose (mirrored right to left), Home and End go to the ends, and a
  screen reader hears a tab and its place ("log, Tab 2 of 3").
- `TermScaffold`'s places (the window list, the rail, the side pane) are
  one stop, the arrows moving along them and Enter or Space going there;
  F6 moves between them and the page; a screen reader hears each place as
  a tab and the side pane as the navigation menu.
- `TermTooltip` shows on hover, on keyboard focus and after a long press;
  the pointer may rest on the tip, Escape hides it, one shows at a time.
- `TermRating` takes a drag across the marks and the digits (End all, Home
  none), with a step's haptic; a tap left of the first mark still gives
  none.
- `TermLineChart` and `TermAreaChart` are a stop: a pointer, a finger or
  the arrows pick a point (its column shaded, its value over the plot); a
  screen reader hears the data in a sentence, in the app's language, or
  the point picked, and steps through the points. A change of data springs.
- A key drawn by `TermKey.of` (`^K`) is heard in the reader's words
  ("Ctrl+K").
- A menu the pointer opened keeps the focus on itself (`ui_core` 0.3.0):
  the first Down shows the first row, as before, and Return or Space
  chooses nothing; Return no longer shows the first row.
- In `TermSplitButton`'s, `TermMenuBar`'s and `TermContextMenu`'s menus
  (`ui_core`'s rows) the pointer leaving the menu lights no row, and the
  next Down starts at the first. `TermMenu` keeps the last row the pointer
  was on, as before.

### Fixed

- `TermCombobox`'s list goes over a field with too little room under it
  (less than six lines, and more over it), as `TermSelect`'s does; at the
  foot of a screen it was held to the sliver under the field, its words
  cut off. `TermTagInput`'s still opens under.
- The caret of `TermTextField` (and every field on it) is the look's own
  block, on the cell after the words on every platform, behind the
  character it is on. On iOS and macOS it stood two pixels before its
  cell, over the last character's edge.
- Right to left, the words typed start on the cell the label and the hint
  do; they stood a cell inside (the room Flutter keeps for its caret). A
  line of words now runs to the frame's last cell, the caret past it.
- The keys' block on a chosen tab, window, rail item or menu row is in the
  ground's colour, cut out of the inverse cell; in the accent it was all
  but lost there (1.3:1 by night).
- Right to left, `TermBanner`'s title stands first, by its glyph, when the
  title and the message are in Latin letters.
- `TermNavigationBar`'s names stand on the character grid: the room left
  over is shared in whole cells.
- A double frame's sides are whole pixels, as its top and bottom are (a
  focused field, a dialog, a list's pane): they were astride two, at half
  strength.

### New, from ui_core 0.3.0

- `TermContextMenu`: a menu over a region, opened at the pointer by a
  right click or a long press, at the focus by Shift+F10 or the Menu key;
  its rows are `TermMenuBar`'s.
- `TermCombobox` and `TermTagInput` take `search` (looked up, async) and
  `debounceDuration`; while a search runs the list says `loadingText` by
  the spinner, and when it fails, `errorText` over a `retryText` row.
- `showTermDialog` and `showTermSheet` take `isAlert` and `semanticLabel`.
- `TermMotion.surface`, the spring a dialog, a sheet and a side sheet come
  up on.

The package page links to the live gallery, the API reference and the
source, and includes desktop and phone screenshots of Slipway.

## 0.1.1

- On iOS, Reduce Motion stills the look as Android's Remove animations and a
  browser's reduced motion do: a spring settles without overshoot, the caret
  stands as a steady block, the spinner holds, and a screen, a dialog, a
  sheet, a side sheet and the command palette come up at once. Flutter gives
  iOS's setting apart from `MediaQuery.disableAnimations`, which the look
  read alone; it now reads both, through `ui_core` 0.2.1's
  `designReduceMotionOf`, and follows the setting as it changes.
- What a screen reader hears for an avatar group follows the app's language
  and its plural forms: the words come from
  `TermLocalizations.avatarGroupLabel`, English by default ("1 person: …",
  "2 people: …"), and an app extends `DefaultTermLocalizations`, with a
  delegate, to word every form its language has. It said "1 people".
- The package's tests come in three tiers. `flutter test --exclude-tags
  goldens,sweep` is the one to run on every change: each matrix of widths,
  themes, directions and text sizes runs one case per screen or part in
  turn, so every width, both themes, right to left and twice the text are
  still met. `--tags sweep` runs the rest of those matrices, and
  `--tags goldens` the pictures (recorded on macOS), before a release.

## 0.1.0

- First release: 84 of `ui_core`'s 89 inventory components (actions,
  fields, pickers, choices and ranges, rows and collections, navigation,
  overlays, states and charts), drawn on one character grid, on
  `ui_core`'s behaviours; `termInventory` and `TermInventoryGallery`.
- `style:` on every part over its slot in `TermThemeData` (one a part, one a
  kind of button); a style sets colour and weight, never a size.
- `TermThemeData.from(palette, accentSlot:, accent:)` holds the accent to
  4.5:1 (`termReadable` pulls a colour until it does); `TermFace`,
  `TermStroke`, `AnimatedTermTheme`; the painters and faces public.
- `TermThemeData` with night, paper and monochrome presets, `copyWith`,
  `lerp` and value equality; `TermTheme` as an `InheritedTheme`.
- Tap floors on the lattice: one line under a pointer, two under a finger.
- Open lists by the keys: a select comes up on its chosen item, the arrows
  wrap, Home and End go to the ends, a typed letter jumps to the next item
  it starts, Return chooses and Escape gives the keys back to the field;
  menus walk the same way. The chosen item is the inverse bar; the pointer
  marks an item's words with the accent, and the keys add a block at its
  start (`TermListTile.option`). A combobox's and a tag input's list
  takes `ui_core`'s keys, and `isOptionEnabled` passes an option over.
- An open menu (`TermMenu`, `TermSplitButton`'s, `TermMenuBar`'s) has one
  current row, the keys': the pointer moving onto a row takes it there.
  Opened by the pointer it lights no row until the pointer or a key moves
  (the first Down shows the first row, Return chooses nothing unseen);
  opened by the keys it lights the first.
- A select's open list and a date field's calendar do the same: opened by
  the pointer, only the chosen row's bar or day reads current until a key
  (with nothing chosen, no row; the first Down shows the first). A date
  field's calendar opens with the keys on its chosen day, not on the
  month's arrow. A field's list (a select's, a combobox's, a tag input's)
  stands a cell inside its frame each side, as a menu does, its words a
  cell in from the field's.
- A press on a select or a date field focuses it, as a select does, so
  its list or calendar, closed by Escape or a choice, gives the focus back
  to the field (Return opens it again).
- A long select's or menu's list shows the row with the focus: the chosen
  one as it opens, the keys' row as it moves (past the end and round, or
  by a letter), scrolled no further than it takes.
- Right to left: a glyph button draws its glyph as given (a `>` stays
  `>`); a field whose words run their own way (code, a path) lays its
  prompt out that way too; the title line's steps read in order.
- `TermPageRoute` and `TermPageTransitionsBuilder`: screens change in a cut
  or a 120 ms fade in place; menus, dialogs and toasts come up where they
  stay. `TermTheme` sets it on `material_ui`'s theme;
  `termPageTransitions`, the same map, gives it to Flutter's own
  `MaterialPageRoute` through an app's `ThemeData`. Its iOS entry is
  `ui_core`'s `DesignSwipeBackPageTransitionsBuilder` round Terminal's
  change: a swipe from the screen's leading edge takes a page back.
- Return in a field that keeps the focus (a combobox's, a tag input's, the
  palette's search) keeps its input, so typing goes on in a browser too:
  they take it in `onEditingComplete`, which `TermTextField` now passes
  to Flutter's field, with no `onSubmitted`.
- `TermTimeField` holds a `TermTime` (an hour on a 24-hour clock and a
  minute, `copyWith` and value equality): no Material type in the API.
- Keys are written where a keyboard reaches the app and left out under
  touch (`termKeysShown`, from `DesignTapTargets`' input): a `TermKey`, a
  button's keys, a menu row's, the status line's and the rail's, and the
  keys in a palette's, dialog's, sheet's and toast's bottom line.
- JetBrains Mono and Liberation Mono bundled (SIL OFL 1.1).
