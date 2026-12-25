## 5.4.0

### Changed

- The bundled typeface is Fluent2 Text, and the family's name with it: Selawik 1.01 with its "…" and "„" mended. An app
  that names the family itself writes `'Fluent2 Text'` for `'Selawik'`: in `Fluent2Typeface(family: 'Selawik')`, in
  `fluent2FontFamily('Selawik')`, and `packages/fluent2_design_ui/Fluent2 Text` in a `TextStyle.fontFamily`. An app that
  takes the typeface from the theme or `Fluent2ThemeData.face` changes nothing. The licence is the same, SIL Open Font
  License 1.1.

### Fixed

- Text cut short ends in three dots. The font file gave its "…" the width of one dot, and the other two were cut away; a
  low double quote („) lost one of its two marks the same way. Every letter's shape and width is as it was.

## 5.3.2

- `Fluent2FloatingActionButton` rides on the bar as the bar leaves for a page and comes back, and toasts stand above it rather than over it.
  Asks for ui_core ^3.10.1.

## 5.3.1

- `Fluent2TextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `Fluent2Composer`: Enter on a word still being composed (as Japanese is typed) ends the word, as the input method
  does, and sends nothing. It sent the unfinished word.
- `Fluent2SpinButton` keeps its editor as it takes the focus. With a `format`, the editor was built anew as the field
  took the focus, with a new node, and on the web the browser's focus left the field for the page.
- A chosen filled or brand tag (`Fluent2Tag`, `Fluent2TagGroup`, `Fluent2InteractionTag`) is the brand fill alone, as a
  chosen segment is; its brand stroke drew a lighter ring round it by night. An outline tag keeps its stroke.
- On Fluent's own light page, where its `neutralBackground3` well is the page's grey (#F5F5F5 on #F5F5F5), a segmented
  control's track, a filled tag and an unchosen circular tab are outlined in `neutralStroke1` (its hover and pressed
  steps on a tag and a tab), the stroke of Fluent's outline tag and default button, so they read as parts, not loose
  words. The track's outline takes no room. In dark mode and on a tinted page they draw as before.
- `Fluent2FileUpload.dragging`: an app that takes drops sets it while a file is over the zone, and the plane takes its
  hover shade and the hairline Fluent's brand stroke.

## 5.2.2

- A `Fluent2Select` in a popover (a filter popover's select) leaves the popover open under its list, and under its
  sheet on a phone, and the choice holds; so does a menu `Fluent2Menu.show` opens there, and a date or date-time
  picker's calendar. Picking an option closed the popover. Asks for ui_core ^3.8.0.

## 5.2.1

- An avatar's initials follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and Greek capitals drop
  their accents, each initial on its own. Asks for ui_core ^3.7.0. `fluent2Initials` takes an optional `locale` for it.
- A navigation drawer's account, a calendar's marked day, a chart's span, a required label, a tag's remove key and a
  breadcrumb's current page take their words from `Fluent2Localizations` (`accountSettings`, `markedDay`, `fromTo`,
  `requiredLabel`, `removeLabel`, `currentPage`), so an app words them in its language. With no words of the app's,
  another language gets ui_core's where it has them (3 bis 9, erforderlich, Entfernen).
- With no Fluent 2 words of the app's (`Fluent2Localizations.delegate` or none), another language hears ui_core's words
  for Fluent 2's own that ui_core has too: Back, Dismiss, Try again, More options, Remove, Select all, Notifications, a
  page's place, the pickers' titles, Previous and Next slide, the text menu (Cut, Copy, Paste, Select all, Look up,
  Search the web, Share, Scan text), a menu's name, the months and whole dates. An app's own words still win; English is
  unchanged.
- `fluent2LoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.
- Right to left, a calendar or a list wider than its field opens whole in the window. At 200% text in a narrow window
  an Arabic date field's calendar ran off the right edge.
- A message bar's error mark says ui_core's word for it in another language ("Fehler").
- `Fluent2NavigationRail`: a screen reader says a destination's name once, not again as its tooltip.

## 5.2.0

- New `Fluent2Gauge`, `Fluent2Heatmap` and `Fluent2Scatter` on ui_core's `RawGauge`, `RawHeatmap` and `RawChart`
  (nearest picking), drawn as Fluent's gauge, heatmap and scatter charts. The gauge lays the brand's fill (with `low`,
  `high`, `optimum`: success, warning, danger by zone) over a flat neutral track, the reading in figures of one width,
  the scale's ends under the arc; one screen-reader node, no focus. The heatmap sets each value as a cell with 2 corners
  in a step of the brand (pumpkin through pale to the brand when the scale runs either side of zero), an empty cell as
  the neutral background in a fine stroke, a legend of five steps; the arrows move a cell at a time past empty ones, Home
  and End to a row's ends (with Control the grid's), the picked cell is outlined in the foreground and read on Fluent's
  card. The scatter sets each point as a marker in its series' data hue ringed in the surface, each series its own shape
  so colour is not the only channel; the nearest point is picked, Up and Down go between series; its series are ui_core's
  `RawChartSeries` (exported). Both take Fluent's focus ring after a key, `interaction` (`dragOnly` leaves a tap to a
  card) and `onShowTable`.
- New `Fluent2Tour` and `Fluent2TourStep` on ui_core's `RawTour`: a tour walks a screen a step at a time in Fluent's
  teaching popover on the brand fill, beside each part it points at, lit in a hole in the dialog's smoke (no arrow: the
  spotlight points). The dismiss at the title's end skips, Back and Next or Done stand at the end, and the step's place
  at the start; Next takes the first focus. `Fluent2TeachingPopover` keeps its look.
- New `Fluent2RulerPicker`, `Fluent2DialPicker` and `Fluent2DateTimePicker` on ui_core's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimePicker` and `RawDateTimeField`. The ruler slides a scale along an outline input's
  frame under the brand's selection pill: hairline ticks in the neutral strokes, a figure in Caption 1 under each long
  one, the value over it in Title 3 figures; a fling settles on a step. The dial is the slider bent into the gauge's
  open arc, its thumb on the rail, the value in the middle in Title 2 figures and the scale's ends under the arc's. Both
  take Fluent's focus ring after a key (the ruler round its frame, the dial round its thumb) and, in a field in error,
  the danger red. The date-time picker types a day and a time in one input, its calendar button opening the date
  picker's popover (a sheet on a phone) with the month, the time and Cancel and OK; a draft is committed once, and in a
  `Fluent2FormField` the field's label and error are its own.
- `Fluent2Accordion`'s headers move with Down and Up, round the ends, and Home and End, as Fluent's accordion
  navigates; they are headings (new `headingLevel`), and an open panel is a region named by its header.
- New `Fluent2CheckboxGroup<T>`: a box per option in a `Fluent2FormField`, the label over them and the validation line
  under; `selectAllLabel` adds Fluent's parent checkbox, mixed while only some are checked, the options 24 in.
  `direction: Axis.horizontal` lays them along a row. In error the group and each box are invalid.
- `Fluent2Toolbar` is one Tab stop: the arrows move within (mirrored right to left), Home and End go to the ends, and
  commands that don't fit fold into More, measured at their own size.
- New `Fluent2Icons.textBold`, `textItalic`, `textUnderline` and `textClearFormatting`, each with its filled form.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- `Fluent2Stat` stands on ui_core 3.5.0's `RawStat` where its label and value are `Text`s: a screen reader hears one
  node, the label as its name and the figure, the change (up or down, in words) and the caption as its value; it read
  one label of all of them. With `onPressed` the card is a button that says the same. Its figure shrinks to fit with
  its baseline, so tiles in a baseline row line up. A label or value of another widget reads as before.
- New `Fluent2MessageBubble`: a message as Fluent's chat sets it, theirs on the first layer, yours on the brand's
  second background, 4 round, `shadow2` in light; the sender over a run, the time and status (glyph and words) under
  it; a message that failed is edged in the danger stroke, says so and offers Try again. One sentence to a screen
  reader. On ui_core's `RawChatMessage`.
- New `Fluent2ContextMenu`: `RawMenuEntry` rows on Fluent's menu surface, opened at the pointer on a long press, a
  right click, Shift+F10 or the Menu key.
- Columns round all four corners (radiusSmall, at most half the height); nought draws a 2 stub.
- Fluent's focus indicator moves from round the chart to round the point, slice or bar the keys are on (the first
  before an arrow).
- `Fluent2BarChart` without `onHighlight` now picks: a pointer, a finger or the arrow keys pick a bar, drawn full as a
  highlighted one. A screen reader hears the chart's name, then each bar and its value.
- New `showTableToggle` and `labelHeader` on `Fluent2LineChart`, `Fluent2AreaChart`, `Fluent2BarChart` and
  `Fluent2PieChart`: a "Show data table" accordion under the chart opens its values as a table drawn in the look's
  table style, with `labelHeader` over the first column. A screen reader's "Show data table" action opens the same
  table whether or not the toggle is on.
- A long series name takes a second line in a line or area chart's key; it ran past the chart. `Fluent2Heatmap` names
  every second or third row where the reader's text is too large for them all, never one name over the next.
- `Fluent2BarChart`'s bars stand on one base line in every script.
- `Fluent2Badge` and the notifications bell write their counts in the reader's digits (١٢ in Arabic).
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- The last point's ring in a line or area chart stays inside the chart.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's lit row.
- `Fluent2RulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `Fluent2Gauge` and a `Fluent2DialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- In a right-to-left language the padding of an assistant's `Fluent2Composer` mirrors.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `Fluent2TabList` longer than its room draws no scrollbar over its labels.
- In light mode a chosen list row, tree item, table row, destination, page number, subtle toggle button or subtle card
  is darker than one under the pointer on the page too, where the two had the same fill. On a white card it is Fluent's
  `subtleBackgroundSelected`, as before.
- A `Fluent2TabList` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower.
  Choosing a tab scrolls the row alone; it scrolled the page round it too.
- Buttons (toggle, menu and split ones too), segmented controls and the frame every field stands in grow with the
  reader's text. They kept close to their own height while the text doubled, so at 200% a tall letter lost its top or
  its tail, and an Arabic one the dots that tell it from another. Each takes the room its line gains, so the controls
  of a row stay one height, and at the normal text size each is as tall as it was. A button of an icon alone keeps its
  size.
- A `Fluent2Tour` step with more words than the window has room for scrolls them in its card, with Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- Where the labels along the foot of a `Fluent2Scatter` don't all fit, every second or every third stands, one step
  all along; they were left out unevenly.

## 5.1.0

- New `invalid` on `Fluent2Checkbox`, `Fluent2RadioGroup` and `Fluent2DateRangePicker`, as the other parts have: the
  box's and each radio's stroke turn the invalid input's red, and a red stroke rounds the range picker's months. A
  `Fluent2FormField` whose validation is an error does the same to them, to the search box and to the file upload.
- The node the keyboard reaches says it is invalid: the editor of a text field, text area, search box, input group,
  combobox, multi-select and spin button, the button of a select, date picker and time picker, the checkbox and each
  radio. `Fluent2FieldEditor` and `Fluent2FieldButton` take `isError` for this.
- Right to left, the pager's and a submenu row's chevrons point the right way; they pointed inward.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- A subtle part shows the pointer on the page. A table's row and heading, a page's number, a list's row, a tree's
  row, a tab, a subtle button and the rest take Fluent's `subtleBackgroundHover` and `subtleBackgroundPressed` as
  the steps they are from white, laid over what stands under them: Fluent's grey on a card, as before, and the same
  step darker on the page. Before, the hover grey was the web page's own #F5F5F5 and did not show there. A chosen
  row, tab or page number draws as before: Fluent's own tokens, lighter under the pointer.
- A calendar's day takes Fluent's calendar tints: `brandBackgroundInvertedHover` under the pointer,
  `brandBackgroundInvertedPressed` pressed, and the chosen day `brandBackgroundInvertedSelected`, a step deeper,
  each with the static ink, as Fluent's CalendarDayGrid draws them. A date range's days take the same under the
  pointer and a press. Before, a day showed nothing under the pointer on the page.
- A table's row is under the pointer on its select cell too, as Fluent's TableRow is anywhere in it.
- A button, a text field, a dropdown's and a date's field, a spin button's stepper, a tab, a menu's row and a page's
  number out of use show the not-allowed cursor, as Fluent's do. A checkbox, a radio, a switch and a slider out of
  use keep the arrow.
- A switch's thumb turns colour with its track, on the same curve. Before, the thumb turned white at once and
  stood on a track still pale for the first third of the move.
- The grip of a reorderable list's row takes Fluent's focus indicator while the keyboard holds it. The row's Tab stop
  showed nothing.
- A resizable's divider shows its grip, and the focus indicator round it while the keyboard holds it. Both were laid
  out as thin as the divider's hairline, and neither showed.
- A slider is one Tab stop on the web. Its node says it takes the focus and takes it when the browser's Tab or a
  screen reader gives it: before, the browser stopped on the slider twice, once with no focus indicator.
- A slider alone on a web page shows its hand and its grab cursor from the start. It showed the arrow until some
  control had taken the focus.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Fluent 2 on ui_core alone, without Material: fluent2_design_ui no longer depends on material_ui or cupertino_ui,
`Fluent2App` and `Fluent2Theme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are
gone. Nothing Fluent 2 draws changes. Fluent 2 joins the family's 5.0, its one planned major: every breaking change is
here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `Fluent2App` and `Fluent2Theme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `Fluent2App` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const Fluent2App(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: InboxPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** fluent2_design_ui depends on ui_core and lucide_icons_flutter; an app that
  used material_ui or cupertino_ui through fluent2_design_ui names them in its own pubspec.
- **`Fluent2Scaffold`, `Fluent2Dialog`, `Fluent2SheetCard`, the menus and `Fluent2Toast` lay no Material under what they
  hold.** 4.x put a transparent Material round it, so a Material widget there (an `InkWell`, a `ListTile`) found one;
  5.0 gives it the same text style and nothing else. Put a `Material(type: MaterialType.transparency)` round such
  widgets.
- **`Fluent2Host(platform:)` and `Fluent2App(platform:)` are Fluent 2's own.** 4.x put a Material `Theme` with the
  platform round the app, and Fluent 2's parts read Material's `ThemeData.platform`, so an app's `MaterialApp(theme:
  ThemeData(platform: ...))` moved them too; 5.0 puts ui_core's `RawPlatformScope`, and Fluent 2's parts follow it
  alone: a control's tap target (padded for a touch), the page motion of `Fluent2PageRoute` and `Fluent2Page` and their
  swipe back on iOS, the scroll physics and a desktop's scroll bar, and a field's selection handles. An app that names
  its platform in its `ThemeData` gives it to `Fluent2Host(platform:)` or `Fluent2App(platform:)` too. What the device
  does itself does not follow it: the system back gesture, the soft keyboard and Flutter's text-editing shortcuts stay
  the device's. The app's own Material widgets follow their `ThemeData.platform`.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): `Fluent2ButtonFace`,
  `Fluent2BadgeFace`, `Fluent2TagFace` and `Fluent2FieldFace` are `Fluent2ButtonColors`, `Fluent2BadgeColors`,
  `Fluent2TagColors` and `Fluent2FieldColors`, and `face` on `Fluent2ButtonLook` and `Fluent2ButtonBox` is `colors`;
  `fluent2FieldFace` and `fluent2FlyoutFace` are `fluent2FieldColors` and `fluent2FlyoutColors`; `Fluent2OptionFace`,
  `Fluent2MenuRowFace`, `Fluent2TabFace` and `Fluent2PaneItemFace` end in `Surface`; `Fluent2PressFace` is
  `Fluent2PressTarget`, `Fluent2ChoiceFace` is `Fluent2ChoiceFocusRing`, `faceAlignment` is `childAlignment`,
  `Fluent2Layout.touchFace` is `controlExtent` and `fluent2FaceSize` is `fluent2IndicatorSize`; the `ink` of
  `Fluent2ToneColors` and of the button, badge and tag colours is `foreground`; `Fluent2PartInk` is
  `Fluent2PartContentStyle` (its `words` is `textStyle`); `fluent2PlaceholderInk`, `fluent2ChosenInk` and
  `fluent2EasedInks` are `fluent2PlaceholderColor`, `fluent2ChosenColor` and `fluent2EasedColors`; `Fluent2MediaGround`
  is `Fluent2MediaBackground`, `Fluent2ThemeData.tintedGround` is `tintedBackground`, `Fluent2Layer.groundOf` is
  `backgroundOf`, the charts' `ground` is `background`, and `fluent2OnTintedGround` and `fluent2SolidGround` end in
  `Background`; `fluent2Rim`, `fluent2StateRim` and `fluent2KeepsRim` are `fluent2Border`, `fluent2StateBorder` and
  `fluent2KeepsBorder`; `Fluent2WinRim`, `Fluent2WinRimPainter` and `Fluent2ButtonBox.rim` are
  `Fluent2WinElevationBorder`, `Fluent2WinElevationBorderPainter` and `elevationBorder`; `sideRoom` and `glyphRoom` are
  `sidePadding` and `iconOnlyPadding`, `Fluent2HangRoom` is `Fluent2HangingIndent`, and `touchFloor` and `tapFloorOf`
  are `minTapTargetSize` and `minTapTargetOf`; `fluent2Words`, `fluent2OwnWords`, `fluent2WordsWidth`,
  `fluent2TouchWordsLine` and `fluent2OwnWord` are `fluent2Text`, `fluent2OwnTextStyle`, `fluent2TextWidth`,
  `fluent2TouchTextLine` and `fluent2LocalizedString`, `menuItemWordsInset` is `menuItemTextInset`, and
  `fluent2WellWash` is `fluent2WellOverlay`. The renamed classes are classes now, no longer typedefs.
- **`fluent2MaterialWords` and `fluent2CupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the
  delegates above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x's `Fluent2App` gave them in English, read right
  to left in Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu; a reorderable list's actions, say, are now read in the
  reader's language. `Fluent2App` gives ui_core's `RawWidgetsLocalizations.delegates`; an app on a `WidgetsApp` with
  `Fluent2Host` adds them to its `localizationsDelegates`.
- **Required again.** `Fluent2ButtonBox(colors:)`, `Fluent2ButtonLook.box(colors:)` and `foreground:` of
  `Fluent2ToneColors`, `Fluent2ButtonColors`, `Fluent2TagColors` and `Fluent2BadgeColors` are required, as their old
  names were in 4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).
- The menu over a selection stays on the screen: in a short view it ran past the bottom.

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one. `lib/fix_data.yaml` lists every rename.

- **face is colors, surface or target:** `Fluent2ButtonFace`, `Fluent2BadgeFace`, `Fluent2TagFace` and
  `Fluent2FieldFace` are `Fluent2ButtonColors`, `Fluent2BadgeColors`, `Fluent2TagColors` and `Fluent2FieldColors`
  (`Fluent2ButtonLook.face` and `Fluent2ButtonBox.face` are `colors`; `fluent2FieldFace` and `fluent2FlyoutFace` are
  `fluent2FieldColors` and `fluent2FlyoutColors`); `Fluent2OptionFace`, `Fluent2MenuRowFace`, `Fluent2TabFace` and
  `Fluent2PaneItemFace` end in `Surface`; `Fluent2PressFace` is `Fluent2PressTarget`, `Fluent2ChoiceFace` is
  `Fluent2ChoiceFocusRing`, `faceAlignment` is `childAlignment`, `Fluent2Layout.touchFace` is `controlExtent` and
  `fluent2FaceSize` is `fluent2IndicatorSize`.
- **ink is foreground or colour:** the `ink` of `Fluent2ToneColors` and of the button, badge and tag colours is
  `foreground`; `Fluent2PartInk` is `Fluent2PartContentStyle` (its `words` is `textStyle`); `fluent2PlaceholderInk`,
  `fluent2ChosenInk` and `fluent2EasedInks` are `fluent2PlaceholderColor`, `fluent2ChosenColor` and
  `fluent2EasedColors`.
- **ground is background:** `Fluent2MediaGround` is `Fluent2MediaBackground`, `Fluent2ThemeData.tintedGround` is
  `tintedBackground`, `Fluent2Layer.groundOf` is `backgroundOf`, the charts' `ground` is `background`, and
  `fluent2OnTintedGround` and `fluent2SolidGround` end in `Background`.
- **rim is border:** `fluent2Rim`, `fluent2StateRim` and `fluent2KeepsRim` are `fluent2Border`, `fluent2StateBorder`
  and `fluent2KeepsBorder`; Windows' `Fluent2WinRim`, `Fluent2WinRimPainter` and `Fluent2ButtonBox.rim` take WinUI's
  name, the elevation border.
- **room, floor and words:** `sideRoom` and `glyphRoom` are `sidePadding` and `iconOnlyPadding`, `Fluent2HangRoom` is
  `Fluent2HangingIndent`, `touchFloor` and `tapFloorOf` are `minTapTargetSize` and `minTapTargetOf`, `fluent2Words`,
  `fluent2OwnWords`, `fluent2WordsWidth`, `fluent2TouchWordsLine` and `fluent2OwnWord` are `fluent2Text`,
  `fluent2OwnTextStyle`, `fluent2TextWidth`, `fluent2TouchTextLine` and `fluent2LocalizedString`, `menuItemWordsInset`
  is `menuItemTextInset`, and `fluent2WellWash` is `fluent2WellOverlay`.
- **Text fields on ui_core's `RawTextField`**, with Fluent 2's own selection handles (`Fluent2TextSelectionControls`)
  and lens (`Fluent2TextMagnifier`), where 4.0.0 showed Material's and Cupertino's. `Fluent2FieldContextMenu` takes
  ui_core's words in a language Fluent 2 has none of its own for.
- A `Fluent2Page` moves Fluent 2's way whatever the app's `ThemeData` names, as a `Fluent2PageRoute` does.
- **`Fluent2Theme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Fluent 2's colours and
  a `PageTransitionsTheme(builders: fluent2PageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `fluent2MaterialWords` and `fluent2CupertinoWords`. `Fluent2App` and `Fluent2Theme`
  still install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- A full-screen `Fluent2SheetPage` pushes a `Fluent2PageRoute`, the route `Fluent2App` pushes for every page, in place
  of a `MaterialPageRoute`.
- The keyboard focus ring follows ui_core's `RawFocusShown`, as the other parts' rings do.
- The API docs use plain Flutter words: background, foreground, text colour, padding, border, overlay.

## 4.0.0

Fluent 2 on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await fluent2LoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** fluent2_design_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing fluent2_design_ui draws or does changes. Take `fluent2_design_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no fluent2_design_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`fluent2_design_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:fluent2_design_ui/fluent2_design_parts.dart`. `Fluent2ChromeMetrics`, `Fluent2Account`, `Fluent2AccountScope`, `Fluent2Bell`, `Fluent2Page`, `Fluent2SheetPage` and `Fluent2ShellInsets` keep their names and come from `package:fluent2_design_ui/fluent2_design_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `fluent2_design_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`fluent2InventoryHeights`, `fluent2Inventory`, `Fluent2InventoryGallery`, `Fluent2Presentation`, `Fluent2Preview`, `fluent2ActionOf`, `Fluent2ShellTab` and `fluent2OnMedia` are gone.** An app's navigation is `Fluent2AppShell`; the preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `Fluent2Host(platform:)` and `Fluent2App(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the ambient `Theme`'s, which is the device's unless the app's theme names one. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
- **A `Fluent2Pressable` in a group (`inGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

## 2.2.0

- Drive the carousel from your own pager; a swiped row opens as Fluent's does.

## 2.1.0

- Fluent's own ground by default; Fluent's danger ink by night; a check box, a radio and a switch lay out as Fluent
  React's; a row of tabs keeps its first tab's inset; a chosen option and a checked menu item wear Fluent's check
  alone; Fluent's sizes under a finger; the floor is yours; an accordion's header is Fluent's 44 tall.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- 2.0: make Fluent 2 yours; the look's signature, as options on the theme; a theme slot and a style for every part;
  words and glyphs as widgets; nothing is held to a band; every part reads its style's sizes, shapes and edge; a state
  keeps its colour on your side; five presets as code.

## 1.0.0

- The app; one scroll bar, Fluent's; a palette swatch; the text input types come with the main library; a one-choice
  set reads as one; at `Fluent2Density.compact` a text field's words start where a select's and a date field's do;
  breaking: one palette in the package; breaking (parts library).

## 0.11.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a select or a date picker in a labelled `Fluent2FormField`
  is heard once.

## 0.10.0

- A Windows 11 flavour.

## 0.9.1

- A part's own corners; the host; a page's acts on a desk; a control's name heard once.

## 0.9.0

- Requires ui_core 0.8.4; corners on the theme; `Fluent2Pressable.radius`, `Fluent2PressFace.radius`,
  `Fluent2FocusRing.radius` and `Fluent2Flyout.radius` are nullable; deprecated `Fluent2Radius.small`, `.medium`,
  `.large`, `.xLarge` and `.x2Large`, `Fluent2ChromeMetrics.layerRadius` and `.sheetRadius`.

## 0.8.0

- Requires ui_core 0.8.3; the host; list rows; text size; the example; the README; radio groups; messages under
  fields.

## 0.7.0

- Requires ui_core 0.7.2; removed `Fluent2Layout.touchHitTarget`, `Fluent2Layout.minHitTarget` and
  `Fluent2ChromeMetrics.menuItemTouch`; new `Fluent2ThemeData.fontFamilyFallback` (`from`, `copyWith`);
  `showFluent2DateRangePicker` lets go of its calendar controller when its dialog closes; six palettes.

## 0.6.2

- Requires ui_core 0.6.1.

## 0.6.1

- `Fluent2DateBlock` and `Fluent2WeekStrip` say their weekdays and months in the app's words and digits.

## 0.6.0

- Requires ui_core 0.6.0.

## 0.5.0

- Needs ui_core 0.5.1; a field's words take Flutter's names; a dialog from 480 wide and a sheet's foot lay their
  buttons out with ui_core's `RawActionBar`; `Fluent2Combobox` and `Fluent2MultiSelect` say on their input whether
  their list is expanded.

## 0.4.1

- Needs ui_core 0.4.1; adds `Fluent2ListItem.action`, a control after the row's end; `Fluent2Combobox` and
  `Fluent2MultiSelect` ring an option only after a key, as `Fluent2Select` does; adds `Fluent2Button.danger`, for an
  act that loses something (Delete, Discard), and `danger` on `Fluent2Dialog.confirm`.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; an on/off `Fluent2IconButton` (`selected` set) and a
  `Fluent2ToggleButton` read as Flutter's `IconButton(isSelected:)` does.

## 0.3.4

- Stands on ui_core 0.3.4; labelled switches, checkboxes, and radio buttons draw their keyboard focus ring around
  the label and indicator; tab enters radio and single-choice toolbar groups once; checkboxes, switches, and
  selectable table rows each announce a single control role.

## 0.3.3

- `Fluent2FormField` builds on ui_core 0.3.2's `DesignField` (this release needs ui_core 0.3.2); a form field's info
  label no longer reads the label a second time.

## 0.3.2

- The password visibility button now responds to Tab, Space and Enter; line and area chart callouts size to their
  series names and values; data grid cells wrap long values; the disabled composer wraps its placeholder and uses a
  higher-contrast text color.

## 0.3.1

- Touch menu and list rows fill their 48 px targets. Selected rows have a
  consistent 4 px inset on all sides.
- Actions in a single-line message bar have 12 px of padding on touch devices.

## 0.3.0

- Requires ui_core 0.3.0 for keyboard navigation, screen reader support, focus handling, and route transitions;
  `showFluent2Sheet` no longer takes `transitionDuration`; `Fluent2WindowClass` is gone; `Fluent2Tooltip` and
  `Fluent2Rating` are now `StatelessWidget`s (each builds ui_core's part); dialogs and sheets.

## 0.2.1

- Reduce Motion on iPhone and iPad; counts in any language; from ui_core 0.2.1.

## 0.2.0

- Breaking: tap targets take room; any language; `Fluent2Theme.of` falls back; a `style:` on the themed parts; the
  menu theme reaches every menu; page motion of its own; heard once, with their state; deprecated: a free acrylic and
  free elevations; `Fluent2Colors.fromMap` is an expert's escape; thirty languages; toolbar groups; hover cards.

## 0.1.0

- First release; seven presets; navigation and pages; fonts and glyphs.
