## 5.3.3

- A label that ends in an ellipsis keeps the feet of its letters: in buttons, menus, tables and steps. Its line cut them
  off. Labels that fit look as they did. Asks for ui_core ^3.12.0.

## 5.3.2

- A page scrolls more smoothly in a web build without WebAssembly, and takes far less graphics memory. The shade inside
  a sunken edge (a field, a well, a switch's slot) is drawn another way and looks the same.

## 5.3.1

- `GlossMeter` puts its figure under its label where the two don't fit side by side. A long figure (Arabic at twice the
  text size) overflowed the line.
- `GlossTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `GlossMessageBubble` sets its sender's name and its time on the bubble text's edge (its padding, the style's when it
  gives one); set 12 in, they stood 4 short of its words.
- GlossPageDots keeps one even gap round every dot: where the dots take a tap, the current page's longer dot had less
  room either side than the others, and the row stood off its centre.
- `GlossPageDots`: by night a page not shown is a socket with a lighter floor, at least 3:1 on the page and on a
  porcelain sheet such as a dialog's face (2.6:1 there before).
- `GlossDialog` takes its width from its style: a `fixedSize` or `maximumSize` width sets how wide it stands (a picture
  in a viewer, say), still a margin in from the screen's edges; `maxWidth` (440) stays the default. Its style read those
  sizes but stood 440 wide whatever they said.
- `GlossListTile.leadingSize` (default 24, a glyph's): the square `leading` stands in, larger for a thumbnail to make
  out. The title starts after it, and a `GlossWell` of such rows starts its rules where their titles do.
- `GlossFileDrop.dragging`: an app that takes drops sets it while a file is over the tray, and its well takes a focused
  field's edge and glow.

## 5.2.2

- `GlossTimeline`: an event's time stands at the end of its title's line while the title keeps room there for its
  longest word, and goes under the title when it doesn't (a time in words, Arabic at twice the text). It stood beside
  the title at its own width and ran up to 24 px past the event. A title that wraps beside the time keeps 8 px from it.

## 5.2.1

- An avatar's initials and a narrow `GlossBrand`'s letter follow the app's language: a Turkish or Azerbaijani i keeps
  its dot (İ), and Greek capitals drop their accents, each initial on its own. Asks for ui_core ^3.7.0.
- `GlossLocalizations`: Gloss's own words an app gives in its language, for now a file drop's key (`chooseFilesLabel`,
  English: Choose files). A file drop writes its files' sizes in the language's units outside English (1,5 MB, 1,5 Mo).
- `glossLoadFonts`: a font file that can't be loaded is reported to `FlutterError` by name and the family's other files
  still load; it was dropped in silence, the family's others with it.
- `GlossBreadcrumb`: a screen reader says a link's name once, not twice.

## 5.2.0

- An error draws no ring: a field, select, date, date-and-time and time picker, stepper window, ruler, checkbox and
  radio socket and drop zone in error keep the rim they have at rest and take a ruby gel under the glaze of their well,
  deepest toward its foot; under the keys the red light glows up from that foot. A message that could not be sent is
  set in the ruby gel instead of the jade, with no rim. An app's own `side` keeps its colour in error, where Gloss
  recoloured it ruby; `glossStateSide` (in `gloss_parts`) is deprecated and returns the style's side.
- A row's focus lights no edge: the list's, the table's, the tree's, the disclosure head's, the sidebar's and a link's
  take the row's even pale glaze, the gel's jade light glowing up from their foot; a chart's tray under the keys
  glows from its foot the same way instead of taking a jade edge. The chosen row in a list, a table or
  a tree and the sidebar's current place are the well's own floor lit, a jade gel level with it, no longer a pearl plate
  raised on it with its own shadow.
- New `GlossGround` and `GlossGroundScope`: what a part stands on (the page, a raised glazed tile or sheet, a well).
  Gloss's cards, dialogs, sheets, action sheets, popovers, hover cards and toasts set `glaze` and its list groups
  `well`; there a key is a dome in the same glaze and casts no second shadow on a sheet that already floats. With no
  scope above, a part stands on the page, as before; an app's own `shadows` are kept.
- New `GlossGauge`, `GlossHeatmap` and `GlossScatter` on ui_core's `RawGauge`, `RawHeatmap` and `RawChart` (nearest
  picking). The gauge sets a capsule of gel in a groove pressed into the porcelain, lit from inside, jade or (with
  `low`, `high`, `optimum`) amber a step from the good zone and ruby two steps from it, the reading in the middle and
  the scale's ends under the arc; one screen-reader node, no focus. The heatmap sets each value as a tile of gel in a
  step of jade (from lagoon blue through pale when the scale runs either side of zero) in a shallow well, an empty cell
  as a socket, a legend of five steps; the arrows move a cell at a time past empty ones, Home and End to a row's ends
  (with Control the grid's), and the picked tile swells, lit by the jade glow, under the tooltip's smoke capsule. The
  scatter sets each point as a bead of gel, each series its own shape so colour is not the only channel; the nearest
  point is picked, Up and Down go between series; its series are ui_core's `RawChartSeries` (exported). While the
  keyboard is on the heatmap or the scatter its well is edged in the focus jade and lit from its foot. Both take
  `interaction` (`dragOnly` leaves a tap to a card) and `onShowTable`.
- New `GlossTour` and `GlossTourStep` on ui_core's `RawTour`: a step at a time, each part lifted out of the scrim
  in a spotlight with the panel's corners and the popover's porcelain panel beside it (flipping when its side lacks
  room, mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next or Done as a
  text, pearl and jade key. Next takes the first focus, Tab stays in the card, Escape skips and the focus returns;
  each step is announced with its place.
- New `GlossRulerPicker`, `GlossDialPicker` and `GlossDateTimePicker` on ui_core's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimePicker` and `RawDateTimeField`. The ruler slides a scale along the slider's pressed
  well under a mark of its jade gel, fine ticks cut into the floor and a figure under each long one, the value over it in
  the headline's figures; a fling settles on a step. The dial is the slider's groove bent into the gauge's open arc, its
  gel filling to the value and its pearl bead riding the groove. Held by the keys the ruler's well lights jade from
  inside and the dial's bead takes the jade reflection; in error the gel turns ruby and the value takes the danger ink.
  The date-time picker types a day and a time in the date picker's well, the figure the keys hold on a jade bead, its
  pearl calendar bead opening the month, the time and Cancel and OK on a porcelain panel (a sheet on a phone); a draft
  is committed once.
- New `GlossAccordion<T>`: disclosures in one glazed well, one or several open (`multiple`, `collapsible`), held by
  the caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up move between the
  headings, round the ends, Home and End to the first and the last; each is a heading to a screen reader.
- New `GlossCheckboxGroup<T>`: a checkbox per option under one label, its help or error under them; `selectAllLabel`
  adds a box over the options, mixed while only some are checked. In error each socket turns ruby and says it is
  invalid.
- New `value` and `headingLevel` on `GlossDisclosure`; `GlossDisclosureGroup` keeps its look on the shared accordion
  behaviour, its headers now headings.
- New `selected` on `GlossButtonGroupItem` (a latched key stays down) and `semanticLabel` on `GlossButtonGroup`, now a
  toolbar: one Tab stop, the arrows move within (mirrored right to left), Home and End go to the ends.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `GlossStat`: one figure on a porcelain card, the change an enamel tag with its arrow in success or danger
  (whichever way a rise counts), a jade sparkline of its history; a figure too long for its card shrinks with its
  baseline, so stats in a baseline row line up. One sentence to a screen reader; with `onPressed` the card is a button
  that settles into the page. On ui_core 3.5.0's `RawStat`.
- New `GlossMessageBubble`: a message on a glazed bead, theirs white pearl, yours the jade gel, close together within
  a run; the sender over a run, the time and status (glyph and words) under it; a message that failed is rimmed in
  the danger colour, says so and offers Try again. One sentence to a screen reader. On ui_core's `RawChatMessage`.
- New `GlossContextMenu`: `RawMenuEntry` rows on Gloss's porcelain menu panel, opened at the pointer on a long press,
  a right click, Shift+F10 or the Menu key.
- Bars are gel capsules in wells; the series gels come from the theme's jade turned round the wheel, each 3:1 on its
  well.
- The line, area and bar charts and `GlossPieChart` now pick: a pointer, a finger or the arrow keys pick a point, a
  capsule or a slice, and a pearl tag beside it reads its figures. The picked gel catches the light as any Gloss part
  does (the keyboard's in full, a pointer's softer) and glows at its edge, under the keys an Aqua-like halo in the
  focus colour; a bead and a slice swell, and the donut's
  middle reads the picked slice. A screen reader steps through the points.
- New `showTableToggle` and `labelHeader` on `GlossLineChart`, `GlossAreaChart`, `GlossBarChart` and `GlossPieChart`:
  a "Show data table" `GlossDisclosure` under the chart opens its values as a table drawn in the look's table style,
  with `labelHeader` over the first column. A screen reader's "Show data table" action opens the same table whether or
  not the toggle is on.
- `GlossHeatmap` names every second or third row where the reader's text is too large for them all, never one name
  over the next.
- A scatter chart or a heatmap measures its words again when a font arrives, so on the web the names beside its scale
  stay inside the card from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- A pie chart's groove stays inside the chart.
- `GlossRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `GlossGauge` and a `GlossDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- A `GlossChip` label wider than its line ends in an ellipsis; it ran past the edge.
- In `GlossTour`'s card Skip stands on Next's centre line at large text too.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `GlossButtonGroup` or `GlossToggleGroup` longer than its room scrolls with no scrollbar over its keys.
- Buttons, split buttons, button and toggle groups, segmented controls, steppers, chips, text, search and number
  fields, input groups, selects, tag inputs and the date and time fields grow with the reader's text. They kept close
  to their own height while the text doubled, so at 200% a tall letter lost its top or its tail, and an Arabic one the
  dots that tell it from another. Each takes the room its line gains, so the controls of a row stay one height, and at
  the normal text size each is as tall as it was.
- A `GlossTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- Where the labels along the foot of a `GlossScatter` don't all fit, every second or every third stands, one step all
  along; they were left out unevenly.

## 5.1.0

- New `errorText` on `GlossStepper`, `GlossRadioGroup`, `GlossTimePicker` and `GlossFileDrop`, drawn as a wrong
  field is: the message under the part in the danger colour, and a ruby rim on the stepper's window, the time's well,
  each radio's socket and the drop's well.
- A `GlossFormField` in error marks every field inside it the same way: text fields, select, combobox, one-time code,
  search, checkbox, date pickers and the four above.
- The node the keyboard reaches says it is invalid: each radio of a wrong group, the stepper's count, the drop's Choose
  button and the time's drums. A wrong select that holds focus takes the red light inside, as a wrong text field does.
- A field keeps the keyboard's focus as its error comes.
- By night a pressed row lights instead of darkening, so the press shows on the dark glass. By day nothing changes.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- A pointer and the keyboard light a part's glaze from inside, from its foot, as a focused field and a focused row
  already lit: softly under a pointer, stronger and further up the face while the keyboard holds it. A pale part
  lights in the focus colour and a gel in its own. Before, both showed only a thin reflection along the top, which
  was hard to find on a pearl key, a chip, a tab, a segment, a checkbox, a switch, a link or a plain icon. A pale
  part's crown keeps its body colour; no ring is drawn.
- The places of a navigation bar and a rail answer a pointer and the keyboard: the place's pocket lights. Neither
  showed anything.
- A flat part sinks into its surface while held: a page's number, a toggle group's item, a month's day, a plain icon,
  a link. They showed nothing while held.
- A page's dot lights jade under a pointer and the keyboard, and is pressed deep while held.
- The keyboard shows on a rating's last star, on a time picker's drum and a wheel picker's lens (they light), and on
  a colour picker's beads (the bead held turns from pearl to gel).
- The grip of a reorderable list's row shows the keyboard on its Tab stop: the panel under it lights and its dots
  take the text colour.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Gloss on ui_core alone, without Material: gloss_ui no longer depends on material_ui or cupertino_ui, `GlossApp` and
`GlossTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing Gloss
draws changes. Gloss joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `GlossApp` and `GlossTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `GlossApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const GlossApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: ShelfPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** gloss_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through gloss_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `GlossMetrics.rimRoom` is
  `borderPadding`, `GlossMetrics.frameRim` is `frameBorderWidth`, `glossSocketRim` is `glossSocketBorderColor`,
  `GlossButton.isWordsOnly` is `isTextOnly`, `glossRowPlate(lit:)` is `highlighted:` and `glossRowGlaze(lit:)` is
  `highlight:`.
- **`glossMaterialWords` and `glossCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the delegates
  above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x's `GlossApp` gave them in English, read right
  to left in Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu; a reorderable list's actions, say, are now read in the
  reader's language. `GlossApp` gives ui_core's `RawWidgetsLocalizations.delegates`; an app on a `WidgetsApp` with
  `GlossHost` adds them to its `localizationsDelegates`.
- **Required again.** `glossRowPlate(highlighted:)` and `glossRowGlaze(highlight:)` are required, as `lit:` was in 4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `GlossMetrics.rimRoom` is `borderPadding`, `GlossMetrics.frameRim` is
  `frameBorderWidth`, `glossSocketRim` is `glossSocketBorderColor`, `GlossButton.isWordsOnly` is `isTextOnly`,
  `glossRowPlate(lit:)` is `highlighted:` and `glossRowGlaze(lit:)` is `highlight:`.
- **Text fields on ui_core's `RawTextField`**, with Gloss's own selection menu (`GlossTextSelectionMenu`), handles
  (`GlossTextSelectionControls`) and lens (`GlossTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`GlossTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's default
  colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Gloss's colours and a
  `PageTransitionsTheme(builders: glossPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `glossMaterialWords` and `glossCupertinoWords`. `GlossApp` and `GlossTheme` still
  install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- The API docs use plain Flutter words: border, surface, background, text colour, highlighted, light and dark mode.

## 4.0.0

Gloss on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await glossLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** gloss_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing gloss_ui draws or does changes. Take `gloss_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no gloss_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`gloss_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:gloss_ui/gloss_parts.dart`. Nothing else it carried has a replacement. `gloss_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`GlossTab`, `glossShellActKey`, `GlossShellAction`, `GlossPresentation`, `GlossPreview` and `GlossInventory` are gone.** An app's navigation is `GlossAppShell`; the preview and the component checklist have no replacement.

- **Plain names.** A face is a surface's decoration and ink is a text colour; `dart fix --apply` makes each rename:

| 2.x | 4.0.0 |
| --- | --- |
| `GlossFace` | `GlossSurfaceDecoration` |
| `GlossSurface(face:)`, `AnimatedGlossSurface(face:)`, `GlossEntryWell(face:)`, `GlossGlazePointerSurface(face:)`, `.face` | `decoration` |
| `glossEntryFace`, `glossKeyFace`, `glossPanelFace`, `glossStyledFace` | `glossEntryDecoration`, `glossKeyDecoration`, `glossPanelDecoration`, `glossStyledDecoration` |
| `paintGlossFace` | `paintGlossSurface` |
| `glossToneInk`, `glossBeadInk` | `glossToneColor`, `glossBeadColor` |
| `GlossColors.ink`, `inkSecondary`, `inkDisabled`, `jadeInk` | `text`, `textSecondary`, `textDisabled`, `jadeText` |

## 2.1.1

- **A press let go after its part is gone stays quiet.** A glazed part that lights under the pointer (`GlossGlazePointerBuilder` and `GlossGlazePointerSurface`, under the text fields, the rating's stars, the carousel and the scroll area) no longer calls `setState` after it is disposed when a pointer lifts after the part has left the tree, as when the press closes the sheet the part sits in. Debug builds reported it as an error.

## 2.1.0

- **Drive the carousel from your own pager.** `GlossCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.0.1

- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.
- **The chosen segment takes a click.** `GlossSegmentedButton`'s chosen segment shows the click cursor, as its other segments and Material's `SegmentedButton` do, where it showed the arrow. A turned-off control still shows the arrow.

## 2.0.0

- Pass content as widgets; Dart fix migrates the unnamed button, section header and trailing value; rename
  `GlossListTile.trailingText` to `value` and wrap its previous string in `Text`; supply motion tokens on
  `GlossThemeData.motion` and tap floors on `GlossThemeData.tapTargets`; a gel's middle uses the given colour.

## 1.0.0

- An app's own text reads in Gloss's ink; one theme in the package, and yours; toasts stay long enough to read; a
  palette swatch; the text input types come with the main library; figures in the reader's digits; words from ui_core;
  a shell act without words wears its glyph; the dialog's and the toast's part themes take hold.

## 0.8.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a list row keeps its start keyline at every text size; a
  swiped row stops at its well's wall.

## 0.7.1

- A row's action, swiped open, is a Gloss key: the danger key's ruby gel (jade for one that keeps), its glaze, its rim and its lens, raised in the strip the row uncovers. It stands 4 px in from the strip's edges with its corners concentric with the well's, as a row's plate does, so in a well's first and last row it follows the well's corners; its shadow falls below it. It was a flat, square block with a dark rim, filling the strip. Its words fade in as the strip opens, never cut at its sides. The row's words still slide under the well's edge.
- `GlossSwipeRow` says how a pointer and the keys reach its actions. The swipe is touch's shortcut; a pointer finds the same actions in the row's own "…" `GlossMenu`; from the keys, with focus on the row, the arrow toward its start shows its end actions and focuses the first. The README's "Row actions" shows the pattern, and the example's book rows carry it: Delete behind a swipe and, from the rail's width up, in each row's menu, both asking first.
- The README shows a `glossPlural` call; says that Gloss parts follow the ambient text scale and that a text-size setting goes in the app's `builder`, above `GlossHost`, with a slider that shows its value in its field's label; gives a palette swatch to copy (`PaletteSwatch`, the example's too); and holds a form to a readable width on a desk. Its requirements name ui_core ^0.8.8.

## 0.7.0

- Requires ui_core 0.8.8; a tag's four tones stand apart in every palette, by day and by night;
  `GlossHost(density:)` sets how tight the controls stand, by day and by night, over the theme's own.

## 0.6.1

- A part's own corners; a part of several pieces takes them on its outer corners and keeps its joins;
  `GlossGlazeHighlight.corners` gives a glaze's own corners, as `GlossFace.corners` gives a face's; a split key right
  to left is round at its ends, as left to right.

## 0.6.0

- The phone's bar is ui_core's tab bar; `GlossTab`, `GlossShellAction`, `GlossPreview` and `GlossPresentation` move
  to `package:gloss_ui/gloss_host.dart`; `GlossTagTone.jade` is `GlossTagTone.accent` (`dart fix` renames it); every
  field takes its column's width; `GlossFormat.mediumDate` writes a day in the reader's language.

## 0.5.1

- A `GlossCheckbox` with `isError` rims its socket in ruby; a `GlossTextField`'s words start 8 px after its
  `prefixIcon`, as in `GlossSearchField`; by night a disabled `GlossSwitch`'s bead sinks halfway to the page, as a
  disabled key does.

## 0.5.0

- Requires ui_core 0.7.2 (and ui_core_test 0.5.2 in tests); six gels on the same porcelain, each by day and by
  night; `GlossThemeData.from`'s `finish` tints the porcelain and pearl toward its hue at the look's own tones;
  `GlossTagInput`'s tags and `GlossBreadcrumb`'s places lay out in ui_core's `RawChipGroup`.

## 0.4.1

- A toast stands above `GlossScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons. It stood over the page's one gel key.

## 0.4.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests); types take ui_core 0.6.0's names; a calendar writes its
  days in the app's digits (ui_core's `RawCalendarDayDetails.label`), as Material's does.

## 0.3.1

- Right to left, Gloss's light comes from the right, the reading start.

## 0.3.0

- Needs ui_core 0.5.1; `GlossHost` and `GlossPreview`; `GlossAppShell`, `GlossScaffold`, `GlossNavigationBar`,
  `GlossNavigationRail` and `GlossSidebar`; `GlossTextTheme.of` is `GlossTextTheme.from`.

## 0.2.1

- Needs ui_core 0.4.1; `GlossDatePicker` and `GlossDateRangePicker` open their calendar where the whole month fits;
  the charts give their figures in the reader's digits (Arabic-Indic on an Arabic page); `GlossLineChart`,
  `GlossAreaChart` and `GlossBarChart` take a `valueLabel`.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47; `GlossRadioGroup` and `GlossSegmentedButton` are Flutter's `RadioGroup`,
  each radio a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside; `GlossTooltip` is Flutter's `RawTooltip`,
  with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.1.5

- Invalid text fields keep their recessed glaze and display the error below; menu, select and combobox rows grow to
  fit large text, including letters with descenders; chrome bars reuse their speckled texture across repaints; stands
  on ui_core 0.3.4 and uses ui_core_test 0.1.4 for qualification.

## 0.1.4

- Keyboard focus sharpens the reflection on glazed controls. Pale surfaces keep their body color in daylight and colored glazes deepen slightly. Recessed fields catch the light on their lower inner edge. Pointer hover gives a softer reflection and pressing a control shifts it. Reduce Motion makes these changes immediate.

## 0.1.3

- A time picker speaks the reader's language, from ui_core's words; a radio, a checkbox and a data table's
  select-all box read as Flutter's do; a chart's labels thin evenly when they crowd.

## 0.1.2

- A stepper's pearl beads stand as tall as its readout (40 px beads beside a 48 px readout before), and both grow with the text, so its words stay whole in the window at 200% and 300%.
- Keyboard focus is a soft halo of jade round the glazed part, as Aqua's was, in place of a ring standing 2 px off it: a band of light against the part's edge that fades into a glow, and the part's highlight brightens. A part with no room round it (a list row, a menu's, a select's or a combobox's row, a position in a slot or a bank, a card's frame) glows inward from its own edge (in white on a chosen segment's jade, where jade would not show); a text button or a link, with no glaze, lights a faint plate just beyond its words. The band reads at 3:1 or more against the part unfocused over a 2 px perimeter, by day and night: by day the focus jade is deeper (`0xFF0C7A54`, 4.4:1 on the page), and `GlossThemeData.from` keeps a brand's at 4:1. `paintGlossHalo` and `GlossFocusHalo` (with an optional `color`) give a part of one's own the same light. `GlossMetrics.focusWidth` is the band's width (3), `focusReach` the glow's (6); `focusGap` is deprecated.
- A form field holding a group of controls (a row, column or wrap of them, a segmented choice, a stepper, a toggle group, a range slider, a tag input, a time picker) keeps each control's own node and tap, and its label names the group. Before, with semantics on (a screen reader, or a browser that turned them on), a tap on any of them went to the first. `GlossFormField.mergeSemantics` is now null by default and decides by the child; true and false still force it.

## 0.1.1

- Date and date-range panels scroll on short screens; line, area, and bar charts scale their axis labels; the pie
  chart places its legend below the ring when labels need more width; the range slider's track meets both handles at
  the minimum and maximum; at large text sizes, list rows measure their trailing control.

## 0.1.0

- Added `GlossHost`, `GlossScreen`, and `GlossScaffold` for app setup and layout; added dialogs, sheets, menus,
  toasts, tooltips, and `glossPageTransitions` for navigation; integrated keyboard navigation, screen reader labels,
  and reduced-motion behavior through `ui_core` 0.3.0.
