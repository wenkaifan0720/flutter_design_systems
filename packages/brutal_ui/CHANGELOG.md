## 5.3.4

### Fixed

- `showBrutalCommandPalette` opens in the theme round the button that opens it. It took the app's, so a page or a part
  under a `BrutalTheme` of its own opened a palette in another one.

## 5.3.3

### Fixed

- `BrutalFloatingButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.3.2

### Fixed

- A control in the `trailing` of a `BrutalListTile` that presses has a press of its own: held, it no longer turns the
  row dark. A screen reader reaches the row, then the control.
- A menu, a popover or a select's list opened from the end of a chosen `BrutalListTile` comes up in the page's colours.
  It came up in the row's: light in the dark theme, dark in the light one.

## 5.3.1

- `BrutalMeter`'s cells have an even rule between them at every pixel ratio, in a run of full cells too. Between full
  cells the rules came out faint, doubled or missing.
- `BrutalMeter` puts its figure under its label where the two don't fit side by side. A long figure (German at twice the
  text size) overflowed the line.
- `BrutalDateRangePicker` writes its range with short months, and a year both days share once: "Sep 7 – Dec 18, 2026".
  With the months in full it took two lines in a phone's field.
- `BrutalTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `BrutalCombobox` stands its mark in the middle of a square cell at the field's end, where a select's mark and a date
  field's calendar stand; on a desk it stood 4 further in.
- `BrutalListTile.leadingSize`: the side of the square its leading is seated in, 24 by default. A row of files gives a
  thumbnail 40 or more, which a person can make out; the 24 square drew one about 24 by 18.
- `BrutalFileDrop.dragging`: an app that takes drops sets it while a file is over the box, and its rule goes heavy, as
  under a pointer.
- `BrutalDatePicker`, `BrutalDateRangePicker`: the field stands as tall as a select and a text field beside it at every
  density (40 at compact, where it stood 44). Its one line keeps inside the control's height rather than adding its
  padding to it.

## 5.2.1

- Legends and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and
  Greek capitals drop their accents. `BrutalThemeData.letters` and `BrutalAvatar.initialsOf` take an optional `locale`
  for it. A screen reader hears the words as written. Asks for ui_core ^3.7.0.
- A busy button, a step progress, a timeline, a sparkline, an avatar group and a required field's mark take their words
  from `BrutalLocalizations` (`busyLabel`, `stepOf`, `doneLabel`, `currentLabel`, `toComeLabel`, `rangeLabel`, `andMore`,
  `requiredLabel`), so an app words them in its language. With no words of the app's, another language gets ui_core's
  where it has them (Wird geladen, Schritt 2 von 4, 3 bis 9, erforderlich), and a file drop writes sizes in the
  language's units (1,5 MB, 1,5 Mo).
- With no Brutal words of the app's, a data table's select-page box says ui_core's word for it in another language.
- A calendar's month that is too long for its cell takes a second line, and the header grows with it. At 200% text on a
  phone a date picker's "November 2026" lost its year, as a calendar's "September 2026" did.
- `brutalLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- New `BrutalAccordion<T>`: disclosures in one ruled slab, one or several open (`multiple`, `collapsible`), held by
  the caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up move between the
  headings, round the ends, Home and End to the first and the last; each is a heading to a screen reader.
- New `BrutalTour` and `BrutalTourStep` on ui_core's `RawTour`: a step at a time, each part cut out of the dim in a
  square spotlight ruled round as every box is, and the popover's raised box beside it (flipping when its side lacks
  room, mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next or Done as a
  text button, a button and the filled button. Next takes the first focus, Tab stays in the box, Escape skips and the
  focus returns; each step is announced with its place.
- New `BrutalRulerPicker`, `BrutalDialPicker` and `BrutalDateTimePicker` on ui_core 3.5.0's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`. The ruler slides its ticks in a ruled field under a
  block in the signal colour, the value in the headline's figures over it; a fling settles on a step. The dial bends
  the slider round an arc: its ruled track on its hard shadow, inked to the value, and its square thumb, which sinks
  while held. Both are sliders to a screen reader and step with the arrows, Page Up and Page Down, Home and End; inside
  a field in error they take the danger colour. The date-time picker is the date picker's field with figures to type
  (the one being typed turns over, ink for paper; the time moves under the day where both do not fit), and its calendar
  cell opens the month, an Enter time field, Cancel and OK on one panel: OK, or Enter in the time, commits both at once;
  Escape drops them.
- New `BrutalCheckboxGroup<T>`: a box per option under one label, its help or error under them; `selectAllLabel` adds
  a box over the options, a bar while only some are checked. In error each box says it is invalid.
- New `value` and `headingLevel` on `BrutalDisclosure`; `BrutalDisclosureGroup` keeps its look on the shared accordion
  behaviour, its headers now headings.
- New `selected` on `BrutalButtonGroupItem`: a latched act takes the chosen fill. `BrutalButtonGroup` is a toolbar:
  one Tab stop, the arrows move within (mirrored right to left), Home and End go to the ends, and a screen reader hears
  a toolbar.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `BrutalStat`: one figure in a block, its name in capitals over it, the change a tag with an arrow and its
  sign (signal yellow when good, danger when bad, plain when flat, whichever way a rise counts: `increaseIsPositive`),
  the comparison quiet beside it, units set smaller on the figure's baseline (`valueParts`) and a square-barred
  history under it. One sentence to a screen reader ("Revenue, $12,400, up 12%, vs last month"); `onPressed` makes it
  one button saying the same. On ui_core 3.5.0's `RawStat`.
- New `BrutalMessageBubble`: a square slab per message, yours in lead ink at the end, theirs on the surface at the
  start, close together within a run (`RawChatMessage.runPositionsOf`), the sender over a run and its time and status
  in words under it; a message that failed says so in danger and offers Try again, as a button and as an action. One
  sentence to a screen reader. On ui_core's `RawChatMessage`.
- New `BrutalContextMenu`: a menu of `BrutalMenuItem`s on a long press, a right click, Shift+F10 or the Menu key, on
  ui_core's `RawContextMenu`.
- New `BrutalGauge`: a reading on a heavy arc drawn as Brutal draws a bar: the surface ruled in the text colour at
  the theme's rule width, on the hard shadow (mirrored right to left), filled to the reading in the blue block with a
  rule where the fill ends; with an HTML meter's `low`/`high`/`optimum` the fill takes blue, the signal or the danger
  block. One node to a screen reader. On ui_core's `RawGauge`.
- New `BrutalHeatmap`: square cells sharing the text colour's rules, the grid on the hard shadow, five steps of the
  blue block (pink under zero), a missing value crossed out on the paper; the picked cell turns to the signal and
  lifts on its own shadow, and a ruled block reads it. One tab stop, the arrows between cells, the theme's focus mark
  while the keys are on it. On ui_core's `RawHeatmap`.
- New `BrutalScatter`: ruled square blocks in the series' colours over a dashed grid with heavy axes; the picked block
  turns to the signal on its hard shadow over a dashed guide, and a ruled block reads it. Nearest-point picking, Up and
  Down between series. On ui_core's `RawChart`.
- Chart blocks take the block colours (blue, pink, lead, violet, signal) and stand on the theme's hard shadow,
  mirrored right to left; the grid rules dash; line points are edged blocks; the pie casts the same shadow.
- The line, area and bar charts and `BrutalPieChart` now pick: a pointer, a finger or the arrow keys pick a point, a
  group or a slice, and its figures show on a Brutal surface beside it. A pointer's pick sits down on its shadow as a
  pressed block does; the keyboard's stands up on a shadow cast in the focus colour (with the outline focus form, a
  ruled ring). A screen reader steps through the points.
- New `showTableToggle` and `labelHeader` on `BrutalLineChart`, `BrutalAreaChart`, `BrutalBarChart` and
  `BrutalPieChart`: a "Show data table" `BrutalDisclosure` under the chart opens its values as a table drawn in the
  look's table style, with `labelHeader` over the first column. A screen reader's "Show data table" action opens the
  same table whether or not the toggle is on.
- `BrutalHeatmap` names every second or third row where the reader's text is too large for them all, never one name
  over the next.
- `BrutalBadge` writes its count in the reader's digits (١٢ in Arabic).
- A scatter chart or a heatmap measures its words again when a font arrives, so on the web the names beside its scale
  stay inside the card from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's row and a select's option taking the
  keys.
- `BrutalRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `BrutalGauge` and a `BrutalDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- A `BrutalChip` label wider than its line ends in an ellipsis; it ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `BrutalButtonGroup`, `BrutalToggleGroup` or `BrutalMenuBar` longer than its room scrolls with no
  scrollbar over its cells.
- A `BrutalTabBar` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower; it
  opened on the first tabs, the chosen one out of sight.
- Buttons, split buttons, button and toggle groups, segmented controls, steppers, text, search and number fields,
  selects, tag inputs and the date and time fields grow with the reader's text. They kept close to their own height
  while the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it
  from another. Each takes the room its line gains, so the controls of a row stay one height, and at the normal text
  size each is as tall as it was. A `BrutalSheet`'s title wraps onto up to three lines; it was cut to one.
- A `BrutalTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- The mark of a `BrutalRulerPicker` ends above its numbers; it ran into the number it picked.
- Where the labels along the foot of a `BrutalScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- Every part that takes input shows an error: a part in a `BrutalFormField` in error draws its rule red as a text
  field does (text, password, search and group fields, the code field, select, combobox, tag input, date and range
  pickers, stepper, time picker, checkbox, each radio and the file box), and its control says it is invalid. New, all
  optional: `errorText` on `BrutalStepper`, `BrutalTimePicker` and `BrutalFileDrop`, shown under the part.
- A part keeps the keyboard's focus as its error comes.
- A finger held on a tag's cross turns its cell over, as every Brutal press does; it drew nothing while held.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- Every part answers a resting mouse pointer. A part on a hard shadow (a button, a framed icon button, a slider's
  thumb, a pressable block) slides half way into it, and the press takes it home. A flat part's rule goes heavy: a
  field, a select, a date field, a chip, a checkbox, a radio and a switch take a second rule round them; a segment, a
  tab, a row, a day, a navigation destination and every other cell take a rule inside their edges, as a menu's row
  already did; a text button's and a link's rule doubles. Before, only a menu's and a select's rows showed the pointer.
- A held text button turns over: its rule rises behind its words. It only thickened before, to the 4 px the pointer
  now draws.
- A date field held down turns its glyph's cell over, a data table's page box turns over with the head's other cells,
  and a page's dot is drawn half way to the current page's block under a pointer or a press. None of them answered a
  press.
- A switch cuts from one ink to the other and only its thumb moves: it no longer fades through a grey on the way. A
  quick tap on a switch or a checkbox turns it over once; it turned back for a moment before it settled.
- The grip of a reorderable list's row shows the keyboard's bar inside its lower edge, as any cell does. The row's Tab
  stop showed nothing.
- A stepper's number takes the rule a cell of a ruled group takes under the pointer, as the keys beside it do, and
  a code field's rule goes heavy, as a text field's. Before, both showed the pointer's text cursor alone.
- A breadcrumb's link takes a link's heavy rule under the pointer. It is bare words at rest and showed nothing.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Brutal on ui_core alone, without Material: brutal_ui no longer depends on material_ui or cupertino_ui, `BrutalApp` and
`BrutalTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing
Brutal draws changes. Brutal joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `BrutalApp` and `BrutalTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `BrutalApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const BrutalApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: EventsPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** brutal_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through brutal_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `BrutalFace` is
  `BrutalSurfaceDecoration` (a class now, no longer a typedef); `BrutalColors.ink` and `inkMuted`, and their parameters,
  are `foreground` and `textMuted`; `BrutalColors.wordsOn` is `textOn`; `BrutalThemeData.ruleInk`, `shadowInk`,
  `focusInk` and `focusInkOn` are `ruleColor`, `shadowColor`, `focusColor` and `focusColorOn`; `BrutalTextTheme.inFace`
  is `inTypeface`; `BrutalSurface.face` and `AnimatedBrutalSurface.face`, and `face:`, are `decoration`;
  `brutalToSides(keepsRoom:)` is `keepsTextClear:`; `brutalWordsOf` is `brutalTextOf`; `brutalWidgetsWords` is ui_core's
  `RawWidgetsLocalizations.widgetsDelegate` (below).
- **`brutalMaterialWords` and `brutalCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the
  delegates above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew and Urdu; a reorderable list's actions, say, are now read in the reader's language.
  `brutalWidgetsLocalizationsDelegate` is now ui_core's `RawWidgetsLocalizations.widgetsDelegate` and is deprecated for
  it (`dart fix --apply` moves it); it goes in 6.0.
- **Required again.** `BrutalColors(foreground:, textMuted:)`, `BrutalSurface(decoration:)`,
  `AnimatedBrutalSurface(decoration:)` and `brutalToSides(keepsTextClear:)` are required, as their old names were in
  4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `BrutalColors.ink` is `foreground`, `BrutalColors.inkMuted` is
  `textMuted`, `BrutalThemeData.ruleInk` is `ruleColor`, `BrutalThemeData.shadowInk` is `shadowColor`,
  `BrutalThemeData.focusInk` is `focusColor`, `BrutalThemeData.focusInkOn` is `focusColorOn`, `BrutalColors.wordsOn`
  is `textOn`, `BrutalTextTheme.inFace` is `inTypeface`, `BrutalSurface.face` is `decoration`,
  `AnimatedBrutalSurface.face` is `decoration`, `brutalToSides(keepsRoom:)` is `keepsTextClear:`, `brutalWordsOf` is
  `brutalTextOf`, `brutalWidgetsWords` is `brutalWidgetsLocalizationsDelegate` and `BrutalFace` is
  `BrutalSurfaceDecoration`.
- **Text fields on ui_core's `RawTextField`**, with Brutal's own selection menu (`BrutalTextSelectionMenu`), handles
  (`BrutalTextSelectionControls`) and lens (`BrutalTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`BrutalTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Brutal's colours and a
  `PageTransitionsTheme(builders: brutalPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `brutalMaterialWords` and `brutalCupertinoWords`. `BrutalApp` and `BrutalTheme`
  still install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- The 2.0.0 typeface fix completes again: `dart fix` moves `BrutalTypeface.spaceGrotesk` to
  `BrutalThemeData.spaceGrotesk` and `capHeightFactor` to `capHeight`, importing `brutal_parts.dart` for
  `RawTypeface`.
- `BrutalRating` shows its focus mark as the last input decides (ui_core's `RawFocusShown`), and follows a change of
  input without a rebuild.
- The API docs use plain Flutter words: foreground, text colour, background, decoration, typeface.

## 4.0.0

Brutal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await brutalLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** brutal_ui depends on `ui_core` alone. Take `brutal_ui: ^4.0.0`. Nothing brutal_ui draws or does changes.
- **`brutal_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:brutal_ui/brutal_parts.dart`. Nothing else it carried has a replacement. `brutal_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **`BrutalPresentation`, `BrutalPreview`, `BrutalTab` and `BrutalInventory` are gone.** An app's navigation is `BrutalAppShell`; the preview and the component checklist have no replacement.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- A disabled control fades a plain app outline toward the paper colour, at the supplied width; pagination and
  interactive page dots announce the current page as selected.

## 2.1.1

- Error and disabled outlines keep their state colour at the width of an app's plain side. A state-specific side or edge can supply its own colour.

## 2.1.0

- Every part honours its style, as Material's do; nested fills follow their group's corners.

## 2.0.0

- 2.0: make Brutal yours; the look's signature, as options on the theme; words as widgets; three more part styles;
  nothing is held to a band; the focus mark's colours; any number of block colours; a data table's cells as widgets;
  five presets as code; a framed group's fills take its corners; a switch's track grows with a heavier rule.

## 1.0.0

- `BrutalApp`: Brutal's own app widget; a tree row grows with its words; a tree row is marked from its own indent;
  one scroll bar, Brutal's; one palette and your own; icons are widgets; the shell takes destinations; a frequent
  control never lags a finger; `BrutalColorPicker.onChanged` is nullable.

## 0.8.0

- Requires ui_core 0.9.0; one import draws an app; `brutal_parts.dart` and `brutal_host.dart` follow semantic
  versioning.

## 0.7.2

- Requires ui_core 0.8.7; `BrutalTextField`'s doc says what a form's `reset()` does with it.

## 0.7.1

- Requires ui_core 0.8.6; `BrutalColors.lead` names the lead block's colour, which a palette recolours (peach in
  Zine, yellow in Riso).

## 0.7.0

- Requires ui_core 0.8.2; `BrutalAppShell` stands on ui_core's `RawAdaptiveShell` at every width; `BrutalTextField`
  takes `validator`, `onSaved` and `autovalidateMode`, as `TextFormField` does; a `BrutalListTile`'s `leading` is
  decoration, out of the row's name; a chip's, a segment's and a button's glyph grow with the words beside it.

## 0.6.1

- Requires ui_core 0.7.2; `BrutalThemeData.copyWith(typeface:)` keeps the typeface's fallback when its family is the
  theme's own.

## 0.6.0

- Requires ui_core 0.7.1; `BrutalTagInput` and `BrutalBreadcrumb` wrap in ui_core's `RawChipGroup`; six palettes,
  each designed by day and by night; the focus ink is the signal's nearest tone that holds 3:1 on its ground;
  `brutalContrast` is deprecated.

## 0.5.3

- `BrutalPagination` shows a page where its ellipsis would have stood for that one page alone.

## 0.5.2

- Requires ui_core 0.6.1.

## 0.5.1

- `BrutalDatePicker`'s and `BrutalDateRangePicker`'s calendar drops in a panel of its own, as a menu does.

## 0.5.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests); types take ui_core 0.6.0's names; a calendar writes its
  days in the app's digits (`RawCalendarDayDetails.label`), as Material's does; keyboard focus marks a field's lower
  edge in the look's accent, as on `BrutalTextField`.

## 0.4.1

- The calendar's header is a row of its day grid; a toast stands as every raised Brutal surface does.

## 0.4.0

- Needs ui_core 0.5.1; `BrutalCombobox` and `BrutalTagInput`; `BrutalHost` and `BrutalPreview`; `BrutalAppShell`,
  `BrutalScaffold`, `BrutalNavigationBar`, `BrutalNavigationRail` and `BrutalSideNavigation`; `BrutalTextTheme.of` is
  `BrutalTextTheme.from`; a `BrutalDialog`'s actions are laid out by ui_core's `RawActionBar`.

## 0.3.1

- Needs ui_core 0.4.1; `BrutalDatePicker` and `BrutalDateRangePicker` open their calendar where the whole month
  fits; a `BrutalSegmentedButton` that hugs its words stands on whole pixels, so its rules are crisp;
  `BrutalLineChart`, `BrutalAreaChart` and `BrutalBarChart` take a `valueLabel`.

## 0.3.0

- `BrutalRadio` is built on Flutter's `RawRadio`; `BrutalSegmentedButton`'s cells are the radios of a Flutter
  `RadioGroup`; `BrutalTooltip` is built on Flutter's `RawTooltip`.

## 0.2.3

- Stands on ui_core 0.3.4; keyboard focus marks one edge of a control with a solid accent block; a disabled checkbox
  with a validation error keeps a warning square beside it; the slider thumb sinks on pointer down and rises after
  release or cancellation; `BrutalSegmentedButton` is one radio group, as Flutter's `RadioGroup` is.

## 0.2.2

- `BrutalFormField.mergeSemantics` is now `bool?` and defaults to null; tables never break a figure or a word.

## 0.2.1

- Calendar popovers scroll when the available height is short; step progress displays the steps in a vertical list
  when their names would be cut off; line, area and bar charts scale the axis labels with the system text size; large
  app bar titles use the available height above the bottom rule.

## 0.2.0

- Built on ui_core 0.3.0; `BrutalStepper.decreaseLabel` and `increaseLabel` are gone; `BrutalTabBar` is a
  `StatefulWidget` (it holds ui_core's tab controller) and `BrutalMenuPanel` a `StatelessWidget`; a menu a pointer
  opened lights no row, as before, and its surface holds the keys.

## 0.1.1

- Needs ui_core 0.2.1; reduce Motion on iOS calms Brutal too; from ui_core 0.2.1.

## 0.1.0

- First release; the app frame; buttons take their words first, as Flutter's text does.
