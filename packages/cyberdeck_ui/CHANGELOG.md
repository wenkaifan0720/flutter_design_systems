## 5.5.0

### Added

- `CyberdeckThemeData.lineGlow`: how strongly the edges glow under `lineStyle: CyberdeckLineStyle.glow`. 1 by default, as
  before; 2 is a wide neon tube, 0 the bare line. `CyberdeckCutBorder.glow` sets it for one outline.

### Fixed

- The calendar of a date, date range or date and time field scrolls inside its frame where the window is too short for
  it. On a phone on its side it showed a week or two, and the rest of the month was out of reach. It opens with the
  chosen day's week in view, or today's.
- `CyberdeckListTile.trailing` stands under the words, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter value at a large text size. The title broke inside its word beside it. A
  row with room for both looks as it did. Asks for ui_core ^3.12.0.

## 5.4.0

### Added

- `CyberdeckInputGroup.keyboardType`: the keyboard a phone shows for the group, such as the number keyboard for a
  figure. It always showed the text keyboard.

### Fixed

- `CyberdeckInputGroup`'s label names its text field for a screen reader, as a text field's label does. On the field a
  screen reader heard only the value.
- `CyberdeckMeter` puts its readout under its label where the two don't fit side by side. A long readout (German at
  twice the text size) overflowed the line.
- `CyberdeckTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`),
  not the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none.
  Asks for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `CyberdeckMessageBubble` draws a read message's ticks in the line colour, as the look's links, not the information
  blue the palette uses nowhere else.
- CyberdeckPageDots keeps one even gap round every dot: where the dots take a tap, the current page's longer dot had
  less room either side than the others, and the row stood off its centre.
- `CyberdeckScaffold.header` stands in a band as tall as an app bar's row, as far down, on its middle as the bar's title
  is, so the side column's name reads on one line with the page's title beside it.
- `cyberdeckCaps` sets a `Text.rich` in capitals span by span, its widgets as given, so a tab's name with a badge after
  it (`CyberdeckTabBar`) reads in the same capitals as one without, selected or not. A screen reader still hears each
  span as written.
- `CyberdeckFileUpload` centres its heading and help line as its glyph and key are: a help line that wraps keeps each
  line to the middle instead of the start.
- `CyberdeckDialog.capitals` (default true): false shows a `Text` title as written, for a name such as a file's, which
  is data and keeps its own case.
- `CyberdeckSelect`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker` and `CyberdeckTimePicker` wear the corner clamps
  `CyberdeckTextField` wears when `CyberdeckEffects.frameBrackets` is on, as its documentation says fields do, so the
  fields of one form share one frame.
- `CyberdeckFileUpload.dragging`: an app that takes drops sets it while a file is over the zone, and its dashes take the
  rail colour.

## 5.2.3

- `CyberdeckTagInput`'s field carries its label: on the field a screen reader hears what it is for (`labelText`,
  or the `label` widget's words), not only its placeholder, and the drawn label is silent so the name is said once.

## 5.2.2

- `cyberdeckLoadFonts` loads the Lucide icon font Cyberdeck's parts draw their glyphs in, as well as its faces, as
  `comicLoadFonts` does. A test that loads the faces drew each glyph as an empty box.

## 5.2.1

- Legends, chart labels and initials printed in capitals follow the language in force: a Turkish or Azerbaijani i keeps
  its dot (İ), and Greek capitals drop their accents. `cyberdeckCaps` reads it (a Text's own locale first). A screen
  reader hears the words as written. Asks for ui_core ^3.7.0.
- `cyberdeckLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.
- A screen reader says a name once, not twice, for a disclosure, a link, a breadcrumb, a menu's row, an avatar and a
  media plate without its picture. An avatar with a `semanticLabel` says that name without its initials.

## 5.2.0

- New `CyberdeckGauge`, `CyberdeckHeatmap` and `CyberdeckScatter` on ui_core's `RawGauge`, `RawHeatmap` and
  `RawChart` (nearest picking), in the HUD's language. The gauge is a ring of flat, square-ended segments, those up to
  the reading lit in the fill (with `low`, `high`, `optimum`: success, warning, danger by zone), the reading in the
  figures and the label in the deck's lettering; one screen-reader node, no focus. The heatmap sets each value as a flat
  cell in a step of the first series' ink on a HUD panel, an empty cell as an empty slot, a legend of five steps; the
  arrows move a cell at a time past empty ones, Home and End to a row's ends (with Control the grid's). The scatter sets
  each point as the line chart's node, a shape per series, over dashed rules with solid axes and bracketed corners. The
  picked cell or node lights in the focus colour, bracketed, and a block of it reads the value; the deck's brackets mark
  the keys' place. Both take `interaction` (`dragOnly` leaves a tap to a card) and `onShowTable`.
- New `CyberdeckTour` and `CyberdeckTourStep` on ui_core's `RawTour`: a step at a time, each part cut out of the dim
  in a spotlight with a panel's cut corners, edged as a panel is, and the popover's cut panel beside it (flipping when
  its side lacks room, mirrored right to left), holding the step's place, its title and words, and Skip, Back and Next
  or Done as a text button, a button and the primary button. Next takes the first focus, Tab stays in the panel,
  Escape skips and the focus returns; each step is announced with its place.
- New `CyberdeckRulerPicker`, `CyberdeckDialPicker` and `CyberdeckDateTimePicker` on ui_core 3.5.0's
  `RawRulerPicker`, `RawDialPicker`, `RawDateTimeField` and `RawDateTimePicker`. The ruler slides a scale of vernier
  ticks and mono figures in a cut well under a needle of the fill ink capped with the slider's diamond; a fling settles
  on a step. The dial is the slider's rail bent round, its ticks outside it, to the slider's diamond thumb. Both are
  sliders to a screen reader and step with the arrows, Page Up and Page Down, Home and End; the focus sets the pips;
  inside a field in error they take the danger ink. The date-time picker types a day and a time in the time picker's
  well (the time moves under the day where both do not fit); its calendar key opens a panel with the month, an Enter
  time well, Cancel and OK: OK, or Enter in the time, commits both at once; Escape drops them.
- New `CyberdeckAccordion<T>`: disclosures in one cut panel with 1 px rules between, one or several open (`multiple`,
  `collapsible`), held by the caller (`expanded`, `onExpansionChanged`) or by itself (`initiallyExpanded`). Down and Up
  move between the headings, round the ends, Home and End to the first and the last; each is a heading to a screen
  reader.
- New `CyberdeckCheckboxGroup<T>`: a box per option under one label, its help or error under them; `selectAllLabel`
  adds a box over the options, mixed while only some are checked. In error each box says it is invalid.
- New `expanded`, `onExpansionChanged`, `value` and `headingLevel` on `CyberdeckDisclosure`. A screen reader now hears
  its header as expanded or collapsed (it said selected).
- New `semanticLabel` on `CyberdeckButtonGroup`, now a toolbar: one Tab stop, the arrows move within (mirrored right
  to left), Home and End go to the ends.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `CyberdeckStat`: one figure on a cut card, its label in the caption's capitals, the figure in the condensed
  figure face, the change a tag whose mark and text colour say good or bad news (whichever way a rise counts), a
  sparkline of its history, the footnote a read-out; `hero` puts it on the hero card. A figure too long for its card
  shrinks with its baseline, so stats in a baseline row line up. One sentence to a screen reader; with `onPressed` the
  card is a button. On ui_core 3.5.0's `RawStat`.
- New `CyberdeckMessageBubble`: a message on a flat cut block, theirs the surface on a rule, yours the fill text
  colour, close together within a run; the sender over a run in capitals, the time and status (glyph and words) under
  it as a read-out; a message that failed is edged in the danger text colour, says so and offers Try again. One
  sentence to a screen reader. On ui_core's `RawChatMessage`.
- `CyberdeckSparkline.interaction`: on a card that opens on a tap, `RawChartInteraction.hoverOnly` leaves the tap to
  the card (ui_core 3.5.0).
- `RawMenuEntry` is exported with `CyberdeckContextMenu`, which takes it.
- HUD charts: the first series in the fill with its edge, dashed rules and 8 corner brackets, labels in capitals where
  the theme letters in capitals, the picked bar or point in the focus colour; columns 4 to 40 wide; nought draws a
  stub.
- Tab shows the deck's focus brackets round the bar or point the keys are on (the first before an arrow), and the
  donut outlines its slice; the picked reading shows on a block of the focus colour at the plot's far top.
- New `showTableToggle` and `labelHeader` on `CyberdeckLineChart`, `CyberdeckAreaChart`, `CyberdeckBarChart` and
  `CyberdeckDonutChart`: a "Show data table" `CyberdeckDisclosure` under the chart opens its values as a table drawn
  in the look's table style, with `labelHeader` over the first column. A screen reader's "Show data table" action
  opens the same table whether or not the toggle is on.
- The names along a chart's foot thin out evenly where they don't all fit, never one over the next, and stay inside
  the chart; `CyberdeckHeatmap`'s row names do the same at large text. A long slice name takes a second line in
  `CyberdeckDonutChart`'s key.
- `CyberdeckBadge` writes its count in the reader's digits (١٢ in Arabic).
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge. The words along the axes of a line, area or bar chart follow
  the reader's text size.
- A chart's values and `CyberdeckAvatarGroup`'s overflow count stand in the reader's digits.
- `CyberdeckRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no
  two numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `CyberdeckGauge` and a `CyberdeckDialPicker` keeps its own size however long it is: it wraps onto a
  second line or ends in an ellipsis.
- A `CyberdeckLink` wider than its line wraps; it ran past the edge.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- A `CyberdeckTabBar` takes another number of tabs; it threw when the number changed.
- Buttons, split buttons, toggle groups, segmented controls, text and number fields, input groups, selects and the
  date and time fields grow with the reader's text. They kept close to their own height while the text doubled, so at
  200% a tall letter lost its top or its tail, and an Arabic one the dots that tell it from another. Each takes the
  room its line gains, so the controls of a row stay one height, and at the normal text size each is as tall as it
  was.
- A `CyberdeckTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and
  Next always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the
  top of its words.
- The mark of a `CyberdeckRulerPicker` ends above its numbers; it ran into the number it picked.
- Where the labels along the foot of a `CyberdeckScatter` don't all fit, every second or every third stands, one step
  all along; they were left out unevenly.

## 5.1.0

- The select, the date and date-range pickers, the input group, the number field and the time picker close their well
  with the hatched "!" tab in error, as the text field always has.
- Every part that takes input shows an error: a part inside a `CyberdeckFormField` in error takes the danger rim and
  tab, the checkbox and each radio the danger rim, the file upload a danger dashed edge. New `errorText` on
  `CyberdeckNumberField`, `CyberdeckRadioGroup`, `CyberdeckTimePicker`, `CyberdeckDateRangePicker`,
  `CyberdeckFileUpload`, `CyberdeckCombobox` and `CyberdeckTagInput` shows the message under the part.
- The node the keyboard reaches says it is invalid: the textbox of a text field, password field, text area or input
  group, the select's and the date pickers' button, each radio and the file upload's choose button.
- Focus pips keep the focus colour in error, so focus reads against the danger rim, and every part keeps its focus as
  an error comes.
- Held under a finger, a breadcrumb link takes the text's ink, a page chip its press wash, and the disclosure header and
  tree rows a deeper wash. Under the pointer or held, a page chip and the split button's menu half show by night as
  by day.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.2

- A select's field, a date's and a date range's field, a calendar's day, a page's dot, a number field's steppers, a
  radio and a data table's rows and headings answer the pointer and a press: the part is outlined in the line's ink
  and takes the text's ink over it, deeper while pressed, as a checkbox's box does. Before, they showed nothing until
  the choice landed.
- A place of the navigation bar or rail is outlined under the pointer and a press, as a button is: its tint alone
  was hard to see.
- The field being typed in takes the line's ink and a heavier stroke with its pips, as a select's field does.
- The keyboard's pips stand round a page's dot and a data table's heading that sorts; neither showed focus.
- The remove mark of a tag input's chip shows the hand.
- A wheel picker shows the keyboard: pips stand at the corners of the band its choice stands in. It showed nothing.
- A calendar's day is pipped only while the calendar holds the keyboard. The pips stood on the chosen day at rest,
  so Tab onto the calendar, a date picker's or a date range's changed nothing.
- A number field's number, a field with add-ons and a code's boxes take the text field's tint under the pointer.
  Before, they showed the pointer's text cursor alone.
- A carousel shows the keyboard's pips at its frame's cut corners while the keys hold its slides. Its first Tab stop
  showed nothing.
- The grip of a reorderable list's row is pipped while the keyboard holds it. Only its dots took the focus colour,
  too small a mark to find.
- A scroll area shows the keyboard: pips stand at its corners and its thumb lights while the keys hold it. Its Tab
  stop showed nothing.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.1

- A text field, a search field or an input group inside a banner, an app bar's actions or a box an app labels is a
  node of its own for a screen reader, named by its own words, as every other control is. The box's node took it in,
  with the box's words as its name.

## 5.0.0

Cyberdeck on ui_core alone, without Material: cyberdeck_ui no longer depends on material_ui or cupertino_ui,
`CyberdeckApp` and `CyberdeckTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated
are gone. Nothing Cyberdeck draws changes. Cyberdeck joins the family's 5.0, its one planned major: every breaking
change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `CyberdeckApp` and `CyberdeckTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `CyberdeckApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const CyberdeckApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: ShelfHome(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** cyberdeck_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through cyberdeck_ui names them in its own pubspec.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `CyberdeckColors.ground`,
  `ink`, `inkMuted`, `inkFaint` and `lineInk` are `background`, `text`, `textMuted`, `textFaint` and `lineText`;
  `CyberdeckInsideClipper.rim` is `borderWidth`; `CyberdeckPipSpec.faceInset` is `surfaceInset`;
  `CyberdeckPips.onFaceColor` is `onSurfaceColor`; `CyberdeckSelectItem.words` is `effectiveSemanticLabel`;
  `cyberdeckChosen(restInk:)` is `restColor:`; `cyberdeckStateEdge(ground:)` and `cyberdeckStateSide(ground:)` are
  `background:`; `cyberdeckAppRim`, `cyberdeckFaceSize`, `cyberdeckFocusOnFace`, `cyberdeckButtonFace`, `cyberdeckWords`
  and `cyberdeckWordsOf` are `cyberdeckAppBorder`, `cyberdeckIndicatorSize`, `cyberdeckFocusColorOn`,
  `cyberdeckButtonColors`, `cyberdeckText` and `cyberdeckSemanticLabelOf`; `CyberdeckButtonFace` is
  `CyberdeckButtonColors`; and `CyberdeckCheckFace`, `CyberdeckRadioFace`, `CyberdeckSwitchFace`, `CyberdeckTabFace` and
  `CyberdeckFace` are `CyberdeckCheckIndicator`, `CyberdeckRadioIndicator`, `CyberdeckSwitchIndicator`,
  `CyberdeckTabSurface` and `CyberdeckSurface` (classes now, no longer typedefs).
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x gave them in English, read right to left in
  Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu; a reorderable list's actions, say, are now read in the reader's
  language.
- **Required again.** `CyberdeckColors(background:, text:, textMuted:, textFaint:, lineText:)` and
  `cyberdeckChosen(restColor:)` are required, as their old names were in 4.0.

### Also

- A page a `CyberdeckPageRoute` or a `CyberdeckPage` raises is a route scope for screen readers, as a
  `MaterialPageRoute`'s is; in 4.x it was not.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view at a large text size it ran past the bottom.

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated): `CyberdeckColors.ground` is `background`, `CyberdeckColors.ink` is
  `text`, `CyberdeckColors.inkMuted` is `textMuted`, `CyberdeckColors.inkFaint` is `textFaint`,
  `CyberdeckColors.lineInk` is `lineText`, `CyberdeckInsideClipper.rim` is `borderWidth`, `CyberdeckPipSpec.faceInset`
  is `surfaceInset`, `CyberdeckPips.onFaceColor` is `onSurfaceColor`, `CyberdeckSelectItem.words` is
  `effectiveSemanticLabel`, `cyberdeckChosen(restInk:)` is `restColor:`, `cyberdeckStateEdge(ground:)` is
  `background:`, `cyberdeckStateSide(ground:)` is `background:`, `cyberdeckAppRim` is `cyberdeckAppBorder`,
  `cyberdeckFaceSize` is `cyberdeckIndicatorSize`, `cyberdeckFocusOnFace` is `cyberdeckFocusColorOn`,
  `cyberdeckButtonFace` is `cyberdeckButtonColors`, `cyberdeckWords` is `cyberdeckText`, `cyberdeckWordsOf` is
  `cyberdeckSemanticLabelOf`, `CyberdeckCheckFace` is `CyberdeckCheckIndicator`, `CyberdeckRadioFace` is
  `CyberdeckRadioIndicator`, `CyberdeckSwitchFace` is `CyberdeckSwitchIndicator`, `CyberdeckTabFace` is
  `CyberdeckTabSurface`, `CyberdeckFace` is `CyberdeckSurface` and `CyberdeckButtonFace` is `CyberdeckButtonColors`.
- The API docs use plain Flutter words: background, text colour, surface, indicator, overlay.
- **Text fields on ui_core's `RawTextField`**, with Cyberdeck's own selection menu (`CyberdeckTextSelectionMenu`),
  handles (`CyberdeckTextSelectionControls`) and lens (`CyberdeckTextMagnifier`), where 4.0.0 showed Material's and
  Cupertino's. The menu speaks the app's language (ui_core's words), where 4.0.0 said English.
- **`CyberdeckTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` a
  `PageTransitionsTheme(builders: cyberdeckPageTransitions)` if you want Cyberdeck's.
- `CyberdeckApp`, `CyberdeckHost` and `CyberdeckTheme` still install Material's and Cupertino's words for your own
  Material and Cupertino widgets; 5.0 stops, and an app with them adds flutter_localizations' delegates itself.

## 4.0.0

Cyberdeck on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await cyberdeckLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** cyberdeck_ui depends on `ui_core` alone. Take `cyberdeck_ui: ^4.0.0`. Nothing cyberdeck_ui draws or does changes.
- **`cyberdeck_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:cyberdeck_ui/cyberdeck_parts.dart`. Nothing else it carried has a replacement. `cyberdeck_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **`cyberdeckInventory` and `CyberdeckInventoryGallery` are gone.** The component checklist has no replacement.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- Scrolling tabs keep their labels clear of the edge chevrons and show an ellipsis when a label exceeds the remaining width.

## 2.1.1

- A plain app side keeps the error colour and fades the app ink on disabled controls at the requested width. A state-specific side or edge can supply its own colour.

## 2.1.0

- Every part honours its style; choices and controls at an app's size; nested fills run concentric; helpers for an
  app's own parts; presets with range.

## 2.0.0

- 2.0: make Cyberdeck yours; the look's signature, as options on the theme; the look's edge as a border; words as
  widgets; a style for every part; nothing is held to a band or moved to meet a ratio; five presets as code; painters
  for a part of your own; smaller changes; requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).

## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's;
  `CyberdeckApp` and `CyberdeckApp.router`; `CyberdeckHost`, and so `CyberdeckApp`, paints the theme's ground under
  the app.

## 0.2.0

- Requires ui_core 0.9.0, the API ui_core 1.0 keeps; the main library exports Flutter's widgets
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do; the README is on the family's template.

## 0.1.1

- The bar chart mirrors in RTL; a dialog's diamond stays on its title's first line when the title wraps; nothing of
  the phone bar shows on a pushed page once the bar has stepped away; a control in a labelled `CyberdeckFormField` is
  heard once.

## 0.1.0

- Initial release of `cyberdeck_ui` on `ui_core` `^0.8.8`; six night-first palettes, each with a designed day
  edition.
