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
