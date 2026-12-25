## 5.6.0

### Added

- A skill for coding agents, `frosted-ui-screens`: which part to use for what, their names and parameters, what makes a
  screen Frosted, and a checklist. `dart run skills@ get --skill frosted-ui-screens` puts it in your app.

### Changed

- `FrostedScaffold.maxWidth`: on a page with no sidebar beside it, the column of the bar, the body and the footer stands
  in the middle of the window. It stood at its start, the rest of a wide window empty. Next to `FrostedAppShell`'s
  sidebar it stays where it was.
- `FrostedKeyValue.valueWidget`: one that fills the width it is given takes the whole line, under the label.

### Fixed

- The date, date range, date and time and time dialogs can be used on a phone on its side: the title, the month and the
  buttons stand at the start, the days or the wheels beside them. The later weeks, Cancel and OK were out of view with
  nothing to scroll, so no date could be chosen in a window under 500 tall and no time in one of 360. A window both
  narrow and short scrolls the days between the title and the buttons.
- Turning the phone keeps the month shown.
- The date and time dialog stands over the on-screen keyboard. It covered the time being typed.
- The band of a chosen range is one even tone. In a window 320 wide darker lines stood between its days.
- `FrostedThemeData.opaqueMaterials` reaches every part. The rail, tables, tabs, toggle groups, a split button, toolbars,
  the wheel pickers' band, page numbers, the menu bar and keyboard keys let the page through and now stand on the solid
  colour too. The same colour is used when the platform asks for high contrast, so their words read there as well.
- A label that ends in an ellipsis keeps the feet of its letters: in buttons, chips, tab bars, rails, menus, trees,
  tables and names. Its line cut them off. Labels that fit look as they did.
- `FrostedSearchField`: words longer than the field keep the feet of their letters. Its line, and so its cursor, is as
  tall as every other field's, 19 instead of 16; the words stand where they stood.
- `FrostedValueRow`, `FrostedFormRow` and `FrostedKeyValue`: a value with no room beside its title stands under it,
  whole, on as many lines as it needs. A long e-mail address on a phone, or a shorter value at a large text size, ran off
  the row, broke the title into single letters or was cut short. Rows whose value has room look as they did.

## 5.5.2

### Fixed

- A page scrolls more smoothly in a web build without WebAssembly: a pane's rims, its light along the top and the clip
  round its shadow are drawn as round boxes, not as outlines. They look the same.
- Eased corners (`RawCornerStyle.continuous`) are plain round ones of the same radius in a web build without
  WebAssembly, where every eased outline slows a scroll. Apps and WebAssembly builds keep them eased.

## 5.5.1

### Fixed

- A `FrostedListTile` with an `action` lights up whole: its press, hover and focus run under the action to the row's
  end, as the chosen row's plate does. They stopped short of it.

## 5.5.0

### Added

- `FrostedDateRangeField`: a range of days in a form field, as `FrostedDateField` is for one day. The field shows the
  range ("Sep 7 – Dec 18, 2026"), and a press opens the calendar in a card, where OK takes the range once both ends are
  set.

## 5.4.0

- `FrostedComposer` sends from the keyboard: ⌘Enter or Ctrl+Enter hands the text to `onSend` as the send seat does, and
  Return still starts a line. A word still being composed (as Japanese is typed) stays with the input method. Only the
  mouse or a tap could send before.
- `FrostedDialog(actions: [])` ends at its content, its edge there as at its sides; it kept the gap over an empty act
  bar.
- `FrostedSwitch` reads as on by night: its knob is lit whole at the track's end over the act's tint at 40%, where at
  the glass's milk over a fifth of the tint it read as a switch turned off.
- `FrostedChip` draws an unchosen choice as an empty opening, its glass a step deeper by day, as a segmented track's; on
  plain glass the chosen white plate stood apart by its check alone. A chip that is no choice keeps the plain glass.
- FrostedPageDots keeps one even gap round every dot: where the dots take a tap, the current page's longer dot had less
  room either side than the others, and the row stood off its centre.
- A `FrostedButton` with `expand` in a footer keeps a control's measure (320) from 600 wide at the footer's end, where a
  button row's acts and the action bar's one act stand. It stood at the start and left the bar half empty.
- `FrostedPageDots` draws the dots not shown in the text colour at half strength, at least 3:1 on the page and on a
  surface in light and dark, in place of the strong hairline (1.3:1 in light).
- `FrostedTabBar.badges`: a badge after a tab's name, beside it, by the tab's index (a `FrostedBadge` counting what is
  new there). The tab keeps the width it takes chosen, and a screen reader hears the badge's label after the tab's name.
  An app had to pin a count over the bar's outer corner, far from the tab it counts.
- `FrostedCarouselView.stepsBesideDots`: previous and next stand either side of the dots under the slides, clear of
  them, for slides that are what is looked at (a picture in a viewer), which a key over their sides would cover. They
  stay at the ends, faded where no slide lies beyond, so the dots never move. By default the keys stand over the slides'
  sides as before.
- `FrostedButton`'s ink act out of use sets its word and glyph in the text colour at half strength on its faint glass
  (at least 3:1), in place of the quiet ink at full strength, which read as a glass act still in use.
- `FrostedFileUpload.acceptsDrops`: an app that takes no drops there (on a phone, say) sets it false, and the well
  offers Choose a file alone, with no "or drop it here".
- `FrostedSwitchRow`: stands at the row height, as a `FrostedValueRow` beside it does; the 8 px above and below stay
  round its words and the switch's target reaches into them (it stood 56 beside 52).
- `FrostedListTile.opensInPlace`: a row whose `onPressed` opens something on the page (a dialog, a viewer) is heard as a
  button, not a link.
- `FrostedSwitch`, `FrostedCheckbox`, `FrostedNavAction` and `FrostedNavigationBar`'s destinations say on their node
  that Tab is on them, so a screen reader follows the focus there and, on the web, the browser's focus goes there too.
  They took the focus and said nothing of it.

## 5.3.2

- A `FrostedSelect`, or any menu `FrostedMenu.show` opens, in a popover (a filter popover's select) leaves the popover
  open under it, and the choice holds. Picking closed the popover and the select with it, so the choice was lost. Asks
  for ui_core ^3.8.0.

## 5.3.1

- `FrostedTimeline`: a moment's time stands at the end of its title's line while the title keeps room there for its
  longest word, and goes under the title when it doesn't (a time in words, Arabic at twice the text). It stood beside
  the title and its meta at its own width and ran up to 6 px past the row. The meta now runs the row's width under
  them.
- `FrostedSplitButton.menuLabel`: what a screen reader calls the chevron and the menu it opens. Null says "More
  options" in the reader's language (ui_core's words); it was always "More".

## 5.3.0

- Every glass face tells what stands on it that it is glass, and which: `FrostedOnGlass.maybeOf(context)` gives a card's
  sheer glass, a section's pane, a sheet's or a dialog's slab or a bar's (`material`), null on the page.
  `FrostedOnGlass` is on the main library. An app's own host that draws glass wraps its content in one, and the parts
  inside stand on it as on the look's card.
- Standing on the glass (a glass face raised a step, with no blur of its own; a glass button shaded into it, with no
  shadow) is a choice, `FrostedMerge`: `separate` stands a part as on the page. Choose it with `merge` on
  `FrostedGlass`, with a `FrostedMergeScope` over a subtree or one part, or by kind in `FrostedThemeData.merges`
  (`FrostedMerges`: `FrostedGlass`, and `FrostedButton`, whose choice holds for its own glass too). The nearest choice
  wins. Every default is as in 5.2.1, and nothing draws differently.

## 5.2.1

- Swipe action words and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its
  dot (İ), and Greek capitals drop their accents. `frostedUpper` and `FrostedFormat.initials` take an optional `locale`
  for it. A screen reader hears the words as written. Asks for ui_core ^3.7.0.
- A week strip's day names, a date block's month and date, and a file's size follow the app's language: Frosted's own in
  English, ui_core's in another language (Okt and 1,5 MB in German), or the app's own month names when it gives Frosted
  words of its own. An avatar group's "and 3 more" is `FrostedLocalizations.namesAndMore`, so an app words it in its
  language.
- With no Frosted words of the app's (`FrostedLocalizations.delegate` or none), another language hears ui_core's words
  for Frosted's own that ui_core has too: Done, Try again, Notifications, Month, Select all, Loading, Back, Today,
  Previous and Next page, a page's and a step's place, Remove, a rating, the pickers' titles, Hour, Minute, AM and PM, a
  full and a medium date, One-time code, Resize, Hue and Opacity. An app's own words still win; English is unchanged.
- `frostedLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- Focus draws no line: the focused part's frost clears and the rim its glass already has catches a little more white
  light (by night at most about half white, never a hard white ring). A part with no rim of its own (a row, a link, a
  crumb, a header cell) takes the clearing alone, and a white key by night no longer takes a dark line inside its rim.
  The multi-select's highlighted tag clears like any pane instead of taking an outline in the accent, and its remove
  key draws no disc of its own: while the keys or a pointer are on the x, the tag's glass clears round it.
- The chosen segment, tab, toggle, navigation and sidebar item are the bar's own glass lit under the choice, level with
  it: no rim, no light along its top, no shadow, where they were a second raised plate on the bar.
  `FrostedChosenPlate.painted` is deprecated: the plate is always paint over the bar's glass.
- The ink act on a pane (a card, a dialog, a sheet, a bar) casts no shadow of its own; on the page it keeps it.
- The ink act shows the keys by the light along its top, and by night by a glow of the lit glass on what is behind it;
  a pointer leaves it be. A part with no rim of its own (a row, a crumb, a header, the carousel's slides) glows the
  same way by night under the keys, round its cleared glass. A select's and a drop zone's well clears under the keys
  as a field's does, by night too.
- New `FrostedAccordion<T>`: disclosures on the glass they stand on, a hairline between each two, one or several open
  (`multiple`, `collapsible`), held by the caller (`expanded`, `onExpansionChanged`) or by itself
  (`initiallyExpanded`). Down and Up move between the headings, round the ends, Home and End to the first and the last;
  each is a heading to a screen reader.
- New `FrostedTour` and `FrostedTourStep` on ui_core's `RawTour`: a tour walks a screen a step at a time, each part
  it points at lit in a hole in the dialog's scrim, the look's floating glass panel beside it with the step's place,
  its title and words, and Skip, Back and Next as the quiet, glass and ink acts; Next takes the first focus.
- New `FrostedRulerPicker`, `FrostedDialPicker` and `FrostedDateTimePicker` on ui_core's `RawRulerPicker`,
  `RawDialPicker`, `RawDateTimePicker` and `RawDateTimeField`. The ruler slides a scale along a field's recessed glass
  marked as a rule is along both its edges, a figure between each two long ticks, under a notch of the slider's accent
  at each edge, the value over it in the stat figures; a fling settles on a step. The dial is the gauge's glass tube bent to an open arc,
  filled to the value with the iris hue, the slider's white knob riding it. Held by the keys the ruler's frost clears
  and the dial's knob clears its frost and grows, as the slider's does; in error the glass takes the danger's tint, the
  hue turns coral and the value takes the over text colour. The date-time picker types a day and a time in a field's
  glass, the figure the keys hold on the selection's tint, its round calendar button raising the date picker's card
  with the month, the time and Cancel and OK; a draft is committed once.
- New `FrostedCheckboxGroup<T>`: a check per option under one label, each row one target, its help or error under
  them; `selectAllLabel` adds a check over the options, mixed while only some are checked. In error each check prints
  its mark in the over ink and says it is invalid.
- New `value` and `headingLevel` on `FrostedDisclosure`; an open disclosure is a region named by its title.
- A disclosure's heading and a checkbox group's row light a plate that stands past the card's keyline by the row's
  bleed (10), as a list row's does, so the words and the chevron or the check keep their keyline with equal room round
  them; the lit surface touched them. A row (a part lit from inside its edge: a list tile, a menu row, a nav or
  settings row, a heading) no longer sinks to 97% under a finger, which pulled its words about 10 in from their keyline:
  it keeps its size and its face steps further toward the middle than under a pointer (new `pressed` on
  `FrostedFocusRing` and `FrostedCleared`). Buttons and other faces still sink.
- `FrostedButtonGroup` is a toolbar: one Tab stop, the arrows move within (mirrored right to left), Home and End go to
  the ends. Acts too wide for their row (long words, large text) scroll along the capsule instead of spilling out of
  it.
- New `FrostedStat`: one figure on a glass tile, its label as the tile's eyebrow, the figure at 40 in figures of one
  width, the change on a tag (an arrow and the signed change, money in's green for good news and the danger red for bad,
  whichever way a rise counts: `increaseIsPositive`), a comparison, a sparkline of its `history` in the look's spectrum
  and a footnote. A figure too long for its tile shrinks with its baseline, so tiles in a baseline row line up. A screen
  reader hears one node: the label as its name, the figure, the change in words and the comparison as its value; with
  `onPressed` the tile is one link saying the same.
- New `FrostedMessageBubble`: a chat message on the tile's frosted glass (theirs) or in the act's ink (yours), rounded
  18, a run of one sender's messages close together, the sender over its first and the time and status under its last.
  A message that could not be sent is edged in the danger red, says "Not sent" and offers Try again (`onRetry`). One
  screen-reader node per message; wrap it in a `FrostedContextMenu` for Copy, Reply and Delete.
- A `FrostedFigure` is read as one stat, as ui_core's `RawStat` reads one: its caption as the name, the amount (and
  its note where it is drawn) as the value. It was one node of the caption and the amount run together. A caption, a
  `value` or a note other than plain `Text` is read as before.
- On ui_core 3.5.0: the accordion, the checkbox group and the toolbar stand on its new `RawAccordion`,
  `RawCheckboxGroup` and `RawToolbar`, and a disclosure on `RawDisclosure`.
- New `FrostedButton.quiet`, Material's text button in glass: its word alone on the page at rest, the glass act's pane
  forming under a pointer, the keyboard or a press and melting as they leave. It stands as tall as the other acts.
- One height scale for the controls: new `FrostedControlHeights` (small 32, medium 44, large 48) on
  `FrostedThemeData.controlHeights`, and the density moves all three together (4 a step). The buttons, the icon
  buttons, the text, password, search and number fields, the select, the date and time fields, the combobox and the
  segmented strip take the medium step; a small button, a small icon button and a chip the small one; a wide button and
  a large icon button the large one. A menu's or a select list's row takes the medium step, never under the 40 touch
  floor. A field now stands 44 tall at the standard density (it was 48 at every density).
- At the compact density (a desktop's by default) a pointer's target is the part's face, never under 24, as Material's
  desktop shrink-wraps its targets: it was 40, so a 36 button stood in a 40 band and a field could not line up with it.
  A 36 text field and a 36 button now share a top and a foot. A finger's target stays 40 at every density
  (`FrostedThemeData.tapTargetsAtDensity`); an app's own `tapTargets` are used as given. `FrostedChromeMetrics.segmentHeight` and `segmentFillHeight` are deprecated: the strip follows
  the scale.
- A menu, a select's list, a dialog, a sheet and a popover form their frost as they open and melt it as they close: the
  blur, the tint and the words grow together from none, never an Opacity over the blur, and the grow stays. Under
  `FrostedMotion.still` and Reduce Motion the frost stands whole at once. New `FrostedPresence` and the
  `presence` of `FrostedMaterialRecipe.clearedFilter` let an app's own panel do the same.
- A pointer over a part reads by day on glass: its face steps about 1.3:1 from rest (it was about 1.15:1). A switch's
  knob clears with its track under a pointer. Night is unchanged.
- By day a held value reads in ink: a checked box is an ink disc with a light tick, a switch that is on has an ink
  track, and the chosen segment stands on a deeper strip as the tab bar's chosen tab does. Night keeps its own reading.
- A field or a group out of use dims once as a whole, its label, words and options with it: a radio group, a labelled
  segmented button, an icon picker, a one-time code and a picker row too. Before, the label stayed at full strength or
  a part dimmed twice.
- A press lands in about 60 ms and its release eases out over `FrostedMotion.base`; `FrostedMotion.still` stills
  both.
- The keyboard's plate round a link's words takes the theme's smallest corner (6 in Frosted's own shapes); it was
  square.
- New `FrostedGauge`: a reading on a glass tube bent to an arc, its track the glass's well in a hairline ring, filled
  to the reading in iris under the tube's sheen; with an HTML meter's `low`/`high`/`optimum` the fill takes mint,
  apricot or coral. One node to a screen reader. On ui_core's `RawGauge`.
- New `FrostedHeatmap`: a rounded piece of glass to each cell, iris at one of five strengths (coral under zero), a
  missing value the bare well; the picked cell fills in full with a glow and a ring of the page, and a pane of glass
  reads it. One tab stop, the arrows between cells, Frosted's focus (the frost clears, the rim lights) while the keys
  are on it. On ui_core's `RawHeatmap`.
- New `FrostedScatter`: luminous dots in the category hues in a soft halo over a grid barely there; the picked point
  takes the end dot of Frosted's lines over a dashed rule, and a pane of glass reads it. Nearest-point picking, Up and
  Down between series. On ui_core's `RawChart`.
- Bars are glass tubes: a track tube the plot's height with its ring and the fill a capsule in it with a sheen; the
  picked bar's frost clears instead of dimming the rest.
- The line, area and bar charts and `FrostedPieChart` now pick: a pointer, a finger or the arrow keys pick a point, a
  tube or a slice, and a frosted slab beside it reads its figures. The keyboard's place clears as Frosted's focus does:
  the tube's frost thins and its rim catches the light, a slice stands wider with a hairline of light inside its edge,
  nothing drawn round them; a donut's hole reads the picked share. A screen reader steps through
  the points.
- New `showTableToggle` and `labelHeader` on `FrostedLineChart`, `FrostedAreaChart`, `FrostedBarChart` and
  `FrostedPieChart`: a "Show data table" `FrostedDisclosure` under the chart opens its values as a table drawn in the
  look's table style, with `labelHeader` over the first column. A screen reader's "Show data table" action opens the
  same table whether or not the toggle is on.
- The charts mirror on a right-to-left page: the first point stands at the right, the scale on the left, the arrow
  keys step in reading order, the readout sits after the pick and a pie runs counter-clockwise from twelve.
- The room beside a line, area or bar chart's scale grows with its values ("2 h 40 min"), which ran past the chart's
  edge.
- `FrostedHeatmap` names every second or third row where the reader's text is too large for them all, never one name
  over the next.
- `FrostedBadge` writes and reads its count in the reader's digits (١٢ in Arabic).
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge. The words along the axes of a line, area or bar chart follow
  the reader's text size.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a menu's row and the panel row that takes the
  keys.
- `FrostedRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole; a number the ruler's ends would cut is left out.
- The label in a `FrostedGauge` and a `FrostedDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis.
- A `FrostedChip` label wider than its line ends in an ellipsis; it ran past the edge.
- At large text Frosted's one-line fields (`FrostedTextField`, `FrostedSelect`, `FrostedDateField`, `FrostedCombobox`
  and the rest) grow with their words and keep them centred.
- A `FrostedSettingsGroup` without a title has as much room over its first row as under its last; one row alone sat
  low.
- In a right-to-left language the padding of `FrostedNavigationDrawer` and `FrostedPickerRow` mirrors.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `FrostedTabBar` longer than its room draws no scrollbar over its labels.
- The buttons at the foot of a dialog, a sheet or a date picker stand side by side again as soon as they fit: in a
  window made wider, at smaller text, with a shorter label. Once stacked they stayed stacked, and each change between
  the two showed one frame of the new layout with the old one's lettering.
- A `FrostedTabBar` that scrolls keeps the chosen tab in view, as it opens, as the choice moves and in a window made
  narrower, left to right and right to left; under Reduce Motion it goes there at once.
- On a desktop, a `FrostedButtonGroup` or a row of `FrostedFilterChipGroup` chips longer than its room scrolls with no
  scrollbar over its words.
- A `FrostedTabBar` grows with the reader's text, and a name that ends in an ellipsis keeps its foot (the tails of g
  and y, and of many Arabic letters), which its line cut.
- Tabs that share their row's width (`FrostedTabBar.expand`) share it by need: evenly, but a longer name takes the
  room it needs from the others, and names too long for the row together scroll along it. Two long names both ended in
  an ellipsis, some after the same letters.
- A `FrostedTabBar` takes another number of tabs; it threw when the number changed.
- `FrostedButtonGroup` grows with the reader's text, a `FrostedToggleGroup` too wide for its row scrolls along its
  strip (it spilled out of it), and where a `FrostedDateTimePicker`'s time stands under its day both lines keep clear
  of the field's edges. At 200% text an Arabic letter's tail or its dots crossed the edge.
- A `FrostedTour` step with more words than the window has room for scrolls them in its card, with Skip, Back and Next
  always in reach under them; they left the card, and on a phone on its side the window. Each step opens at the top of
  its words.
- Where the labels along the foot of a `FrostedScatter` don't all fit, every second or every third stands, one step
  all along; they were left out unevenly.

## 5.1.0

- New `errorText` on `FrostedNumberField`, `FrostedTimePicker`, `FrostedDatePicker` and `FrostedDateRangePicker`,
  drawn as a wrong field is: the message under the part in the over ink, and the danger's tint on its glass (the
  number's well, the time's band, behind the month of days).
- A `FrostedFormField` in error marks every part inside it: those four, the search field, the checkbox, the radio group
  and the file upload too.
- The node the keyboard reaches says it is invalid: each radio of a wrong group (its chosen dot printed in the over
  ink), the upload's Choose button, the number's well and the time's wheels.
- A tab or a navigation-bar destination held by a finger fades, as Frosted's pressables do; it drew nothing until lift.
- By night the focus on a solid act shows: the light stays on its rim with a line of the page's dark just inside.
- On ui_core 3.4.0: a part reads the error of the form field round it, and a field in error is announced as invalid
  (aria-invalid on the web).

## 5.0.1

- Every part answers a pointer. Under one, a part's frost clears a little, as before, and now its rim catches half the
  keyboard's light and its face takes one step toward the middle (white glass shades a little, dark glass and the main
  button lighten). Before, a pointer over a button, a chip, a tab, a segment, a checkbox, a switch, a day or a field
  on a plain ground showed nothing.
- A link and a breadcrumb's link answer in their words, which take the text colour under a pointer or a press; a page's
  dot swells under a pointer and sinks back, in the text colour, under a press. None showed either.
- A search field and the boxes of a one-time code answer a pointer as a text field does.
- A date picker's day clears its round bead under a pointer and the keyboard, not its whole cell.
- A slider's knob, a range slider's and a colour picker's swell a little under a pointer and further while the keyboard
  holds them. The keyboard showed nothing on a range slider's knob by day or on a colour picker's thumbs.
- A slider reached by the browser's Tab shows the keyboard's focus. `FrostedSlider` now tells a screen reader it takes
  focus and whether it holds it, as every other slider does; on the web its focus stayed with the browser and nothing
  was drawn.
- The grip of a reorderable list's row shows the keyboard on its second Tab stop: its round of the row clears and its
  dots take the text colour.
- The focused box of a one-time code lights its rim, and by day lifts, as a focused text field does.
- A rim half lit is half way to white. A faint dark rim passed through a grey line on its way to the keyboard's light.
- On ui_core 3.3.1. On the web a slider, a rating and the other parts a browser lays its own input over show their
  cursor, a calendar's days are no longer Tab stops of the browser's, and a one-time code takes what is typed as its
  page opens. A carousel, a scroll area, a rating and a chart show the keyboard's focus from its first key, and never
  a click's.

## 5.0.0

Frosted on ui_core alone, without Material: frosted_ui no longer depends on material_ui or cupertino_ui, `FrostedApp`
and `FrostedTheme` no longer install Material's and Cupertino's words, and the names 4.1.0 deprecated are gone. Nothing
Frosted draws changes. Frosted joins the family's 5.0, its one planned major: every breaking change is here.

### Moving from 4.x

Run `dart fix --apply` first, on 4.1 code: it moves every name 4.1.0 renamed to its 5.0 name. Run it while the app is
still on 4.1.1: a removed class named after `const` or `new` is one `dart fix` can't rename on 5.0. Then:

- **Material or Cupertino widgets of your own read their own words.** 4.x's `FrostedApp` and `FrostedTheme` gave
  material_ui's and cupertino_ui's localizations to an app that had none; 5.0's `FrostedApp` gives ui_core's words and
  Flutter's widget words (`RawWidgetsLocalizations.delegates`, in ui_core's 30 languages) only, and a Material or
  Cupertino widget under it (a `TextField`, a date picker, an action sheet) finds no words of its own. Such an app adds
  their delegates:

  ```dart
  import 'package:cupertino_ui/cupertino_ui.dart'
      show GlobalCupertinoLocalizations;
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  const FrostedApp(
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: ShelfPage(),
  )
  ```

  On a `WidgetsApp`, the same two go in its `localizationsDelegates`. Under a `MaterialApp` there is nothing to add:
  it gives its own.
- **No material_ui and no cupertino_ui.** frosted_ui depends on ui_core and lucide_icons_flutter; an app that used
  material_ui or cupertino_ui through frosted_ui names them in its own pubspec.
- **`FrostedScaffold`, `FrostedDialog`, `FrostedSheet`, `FrostedSheetCard`, `FrostedMenu` and `FrostedSnackBar` lay no
  Material under what they hold.** 4.x put a transparent Material round it, so a Material widget there (an `InkWell`, a
  `ListTile`) found one; 5.0 gives it the same text style and nothing else. Put a `Material(type:
  MaterialType.transparency)` round such widgets.
- **`FrostedPageRoute` and `FrostedPage`'s route are no longer Material routes** (`MaterialRouteTransitionMixin`). They
  move as before, and a Frosted page still moves out under a `MaterialPageRoute`, which hands its motion down; but a
  Material page under a Frosted push now stays still, where 4.x moved it out because the Frosted route counted as a
  Material one. An app that pushes Material routes beside Frosted's pushes `FrostedPageRoute` for its pages instead
  (`FrostedApp` already pushes it for every page it builds).
- **`FrostedHost(platform:)` and `FrostedApp(platform:)` are Frosted's own.** 4.x put a Material `Theme` with the
  platform round the app, and Frosted's parts read Material's `ThemeData.platform`, so an app's `MaterialApp(theme:
  ThemeData(platform: ...))` moved them too; 5.0 puts ui_core's `RawPlatformScope`, and Frosted's parts follow it alone:
  a control's tap target (the finger's or the pointer's, where an app's own targets tell them apart; Frosted's are 40
  for both), the page motion of `FrostedPageRoute` and `FrostedPage` and their swipe back on iOS, and a field's
  selection handles, its menu and its lens (the menu and the lens followed the device in 4.x). An app that names its
  platform in its `ThemeData` gives it to `FrostedHost(platform:)` or `FrostedApp(platform:)` too. What the device does
  itself does not follow it: the system back gesture, the soft keyboard, scrolling and Flutter's text-editing shortcuts
  stay the device's. The app's own Material widgets follow their `ThemeData.platform`.
- **The names 4.1.0 deprecated are gone** (`dart fix --apply` moves 4.1 code to the new ones): ink is foreground, colour
  or text: `FrostedHue.ink`, `inkDeep`, `inkQuiet` and `inkNote` are `foreground`, `foregroundDeep`, `foregroundQuiet`
  and `foregroundNote`; `FrostedPageInk` and `FrostedPageInkScope` are `FrostedPageForeground` and
  `FrostedPageForegroundScope`; `FrostedPartInk` is `FrostedPartContentStyle`, `FrostedChartInks` `FrostedChartColors`,
  `FrostedLabelInk` `FrostedLabelText` and `frostedInkOn` `frostedForegroundOn`; `FrostedThemeData.flowInk` and
  `toneInk` are `flowColor` and `toneTextColor`; the `ink` of the money, amount, percent, due-line, meter and
  segment-label parts is `color`. ground is background: `FrostedMediaGround` is `FrostedMediaBackground`,
  `FrostedMaterialRecipe.groundOver` is `backgroundOver` and `FrostedPageInkScope.ground` is `background`. wash is tint,
  glow or overlay: `FrostedGlassColors.wash` is `tint`, `FrostedSheens.frostWash` is `frostTint`, `FrostedLightWash` is
  `FrostedLightGlow` and `FrostedFace.wash` is `overlayColor`. face is glass, surface, variant or font family:
  `FrostedFace` is `FrostedGlass`; `FrostedPartFace`, `FrostedPressedFace`, `frostedPressableFace` and
  `frostedIconButtonFace` end in `Surface`; `FrostedCardFace` and `FrostedFacedCard` are `FrostedCardVariant` and
  `FrostedVariantCard`; `FrostedGlassColors.sheetFace` is `sheetGradient`; `FrostedThemeData.face` and `textFace` are
  `displayFontFamily` and `textFontFamily`; the `FrostedStyled.face` flag is `isSurface`, and `FrostedStyled.face()` is
  `FrostedStyled.surface()`. words is text, labels or localizations: `FrostedFieldWords` is `FrostedFieldLabels`,
  `FrostedSharedWords` is `FrostedSharedLocalizations`, `FrostedErrorWords` is `FrostedErrorText`, `FrostedAxisWord` is
  `FrostedAxisLabel`, and `frostedWords` and `frostedPlainWords` are `frostedText` and `frostedPlainText`. room is
  padding, space or area: `FrostedBleedRoom` is `FrostedBleedArea`, `FrostedChartAxisRoom` is `FrostedChartAxisSpace`
  and `FrostedFieldRoom` is `FrostedFieldLineBox`. `FrostedChromeMetrics` sizes and a few style helpers say what they
  size or resolve: `buttonSmallWord` is `buttonSmallFontSize`, `emptyWordsWidth` is `emptyTextWidth`, `heroHeaderRoom`
  is `heroHeaderClearance`, `FrostedEase.words` is `textStyle`, `FrostedStyleLayers.roomOr` is `constraintsOr`, and so
  on (`lib/fix_data.yaml` lists every one). The renamed classes are classes now, no longer typedefs.
- **`frostedMaterialWords` and `frostedCupertinoWords` are gone** (deprecated in 4.1.0), with no replacement: the
  delegates above are what an app with Material or Cupertino widgets gives.
- **Flutter's widget words come from ui_core, in its 30 languages.** 4.x's `FrostedApp` gave them in English, read right
  to left in Arabic, Persian, Hebrew, Pashto, Sindhi and Urdu; a reorderable list's actions, say, are now read in the
  reader's language. `FrostedApp` gives ui_core's `RawWidgetsLocalizations.delegates`; an app on a `WidgetsApp` with
  `FrostedHost` adds them to its `localizationsDelegates`.
- **Required again.** `FrostedHue(foreground:, foregroundDeep:)`, `FrostedSheens(frostTint:)`,
  `FrostedSheens.on(background:, text:)`, `FrostedGlassColors(tint:)`, `FrostedVariantCard(variant:)`,
  `FrostedDaysAxis(labels:)` and `FrostedPageForegroundScope.pageOf(background:)` are required, as their old names were
  in 4.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, less Material. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one. `lib/fix_data.yaml` lists every rename.

- **ink is foreground, colour or text:** `FrostedHue.ink`, `inkDeep`, `inkQuiet` and `inkNote` are `foreground`,
  `foregroundDeep`, `foregroundQuiet` and `foregroundNote`; `FrostedPageInk` and `FrostedPageInkScope` are
  `FrostedPageForeground` and `FrostedPageForegroundScope`; `FrostedPartInk` is `FrostedPartContentStyle`,
  `FrostedChartInks` `FrostedChartColors`, `FrostedLabelInk` `FrostedLabelText` and `frostedInkOn`
  `frostedForegroundOn`; `FrostedThemeData.flowInk` and `toneInk` are `flowColor` and `toneTextColor`; the `ink` of
  the money, amount, percent, due-line and segment-label parts is `color`.
- **ground is background:** `FrostedMediaGround` is `FrostedMediaBackground`, `FrostedMaterialRecipe.groundOver` is
  `backgroundOver` and `FrostedPageInkScope.ground` is `background`.
- **wash is tint, glow or overlay:** `FrostedGlassColors.wash` is `tint`, `FrostedSheens.frostWash` is `frostTint`,
  `FrostedLightWash` is `FrostedLightGlow` and `FrostedFace.wash` is `overlayColor`.
- **face is glass, surface, variant or font family:** `FrostedFace` is `FrostedGlass`; `FrostedPartFace`,
  `FrostedPressedFace`, `frostedPressableFace` and `frostedIconButtonFace` end in `Surface`; `FrostedCardFace` and
  `FrostedFacedCard` are `FrostedCardVariant` and `FrostedVariantCard`; `FrostedGlassColors.sheetFace` is
  `sheetGradient`; `FrostedThemeData.face` and `textFace` are `displayFontFamily` and `textFontFamily`; the
  `FrostedStyled.face` flag is `isSurface`, and the `FrostedStyled.face()` constructor is `FrostedStyled.surface()`.
- **words is text, labels or localizations:** `FrostedFieldWords` is `FrostedFieldLabels`, `FrostedSharedWords` is
  `FrostedSharedLocalizations`, `FrostedErrorWords` is `FrostedErrorText`, `FrostedAxisWord` is `FrostedAxisLabel`,
  and `frostedWords` and `frostedPlainWords` are `frostedText` and `frostedPlainText`.
- **room is padding, space or area:** `FrostedBleedRoom` is `FrostedBleedArea`, `FrostedChartAxisRoom` is
  `FrostedChartAxisSpace` and `FrostedFieldRoom` is `FrostedFieldLineBox`.
- `FrostedChromeMetrics` sizes and a few style helpers say what they size or resolve: `buttonSmallWord` is
  `buttonSmallFontSize`, `emptyWordsWidth` is `emptyTextWidth`, `heroHeaderRoom` is `heroHeaderClearance`,
  `FrostedEase.words` is `textStyle`, `FrostedStyleLayers.roomOr` is `constraintsOr`, and so on.
- **Text fields on ui_core's `RawTextField`**, with a lens of Frosted's own (`FrostedTextMagnifier`) where 4.0.0 showed
  the platform's. `FrostedTextContextMenu` takes ui_core's words, in the app's language. A bar too wide for the screen
  pages, where 4.0.0 wrapped it onto a second line.
- A `FrostedPage` and a `FrostedPageRoute` move Frosted's way whatever the app's `ThemeData` names.
- **`FrostedTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Frosted's colours and
  a `PageTransitionsTheme(builders: frostedPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `frostedMaterialWords` and `frostedCupertinoWords`. `FrostedApp` and `FrostedTheme`
  still install Material's and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds
  flutter_localizations' delegates itself.
- A full-screen `FrostedSheetPage` pushes a `FrostedPageRoute`, the route `FrostedApp` pushes for every page, in place
  of a `MaterialPageRoute`.
- The API docs use plain Flutter words: background, foreground, text colour, tint, overlay, padding. The glass keeps
  its own: a rim of light, lit, the ink act.

## 4.0.0

Frosted on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await frostedLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** frosted_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing frosted_ui draws or does changes. Take `frosted_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no frosted_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`frosted_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:frosted_ui/frosted_parts.dart`. `FrostedChromeMetrics`, `FrostedAccount`, `FrostedAccountScope`, `FrostedAccountMarks`, `FrostedBell` and `FrostedSheetPage` keep their names and come from `package:frosted_ui/frosted_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `frosted_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`frostedInventory`, `FrostedInventoryGallery`, `FrostedPresentation` and `FrostedPreview` are gone.** The preview and the component checklist have no replacement.
- **A preview tells the host its platform.** `FrostedHost(platform:)` and `FrostedApp(platform:)` take the `TargetPlatform` whose behaviour the app follows (scroll physics, text selection, back gestures); null follows the ambient `Theme`'s, which is the device's unless the app's theme names one. Before, the host read it from a preview frame round it: a preview that draws one platform's phone on another device passes it now.
- **A `FrostedPressable` in a group (`inMutuallyExclusiveGroup: true`) given no `checked` is announced as an unchecked radio**, where a screen reader heard it with no checked state before. Pass `checked:` to say which one is chosen.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.2

- A slider's cursor follows its state; reorderable rows grow with their content; drags hold their cursor (ui_core
  2.0.3).

## 2.0.1

- Corners in the README; a state keeps its colour on your side, under test.

## 2.0.0

- 2.0: make Frosted yours; the look's signature, as options on the theme; the theme's corner style reaches every
  pane; a theme slot and a style for every part; every part honours its style as Material does; nested corners run
  concentric with their frame; words and glyphs as widgets; fields take widgets beside their words.

## 1.0.0

- A palette swatch; the text input types come with the main library; a one-choice set reads as one; the parts' own
  words come from the app's language; a search field may leave its hint out; a shortcut's modifiers are read in the
  app's language; the app; one scroll bar; a long menu scrolls; a dialog's words scroll.

## 0.9.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a tag's words say which tone it is by their colour in
  every palette.

## 0.8.3

- Requires ui_core 0.8.7; `FrostedTextFormField`'s doc says how a form resets a field with a controller; the README
  gives one list of localization delegates.

## 0.8.2

- Requires ui_core 0.8.5; a part's own corners; a part of several pieces takes them on its outer corners and keeps
  its joins; new `FrostedThemeData.shapeScheme`; new `FrostedHost.density`; new glyphs.

## 0.8.1

- Requires ui_core 0.8.3; `FrostedChromeMetrics.footerFade` is deprecated.

## 0.8.0

- Requires ui_core 0.8.2; new `FrostedAppShell`, the app's frame in the main library, on ui_core's
  `RawAdaptiveShell.branches`; new `FrostedRadio.suffix`; a field turning wrong, or right again, eases where it
  changed in one frame; removed `FrostedThemeData.cobalt`, deprecated in 0.7.0.

## 0.7.0

- Requires ui_core 0.7.1; removed `FrostedBreakpoints.touchHitTarget` and `FrostedBreakpoints.minHitTarget`; new
  `FrostedThemeData.fontFamilyFallback` (constructor, `from`, `copyWith`); colours are walked with ui_core's
  `RawPalette`; six palettes; the time and date pickers show no English title in another language.

## 0.6.3

- Requires ui_core 0.6.1; a chosen day in a grid casts no drop shadow; by night `FrostedDialog` and the cards
  `showFrostedDatePicker` and `showFrostedTimePicker` raise wear their rim lit from above; `FrostedThemeData.from`
  changes colour only.

## 0.6.2

- Months side by side each title their month over its own grid; a range's band runs on at a row break.

## 0.6.1

- Today is one mark in every view; by day `FrostedDialog` and the card `showFrostedDatePicker` raises wear the
  glass's lit rim.

## 0.6.0

- Requires ui_core 0.6.0 and says its `Raw` names (`RawStyleOf`, `RawModalDialogRoute`); a calendar's year in the
  app's digits.

## 0.5.0

- Needs ui_core 0.5.1; parameters take the names Flutter gives the same thing; removes the members deprecated since
  0.2.0 and 0.3.4, which nothing in the package read or drew; a field's help and error are read on the field; a
  dialog's and a sheet's acts stand on ui_core's `RawActionBar` (the parts' `FrostedActBar`).

## 0.4.1

- Needs ui_core 0.4.1; `FrostedCombobox` opens its list where ui_core's combobox opens it; an app's leak-tracked
  test that opens a Frosted menu stays leak free; a combobox's open list is its own glass; `showFrostedDialog` dims
  and softens the page under its dialog, as `FrostedDialog.show` does; `FrostedMenuItem` takes `destructive`.

## 0.4.0

- Needs ui_core 0.4.0 and Flutter 3.47; `FrostedRadioGroup` and a one-at-a-time `FrostedToggleGroup` are Flutter's
  `RadioGroup`, each option a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside; `FrostedTooltip` is Flutter's
  `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.3.4

- Chosen glass stays glass; rims are thin and neutral; glass has no dark edge; an invalid field keeps its neutral
  rim; by day, keyboard focus also lifts the part; a pointer over the credit card clears it a little; `frosted_parts`
  adds `frostedLift`, the day lift's shadows for a part built outside the package; deprecated, to be removed in 0.4.0.

## 0.3.3

- `FrostedFocusRing` takes `hovered`, the lighter clearing under a pointer; deprecated, drawn by nothing and to be
  removed in 0.4.0; stands on ui_core 0.3.3 and ui_core_test 0.1.3.

## 0.3.2

- `FrostedLocalizations.delegate` now serves every locale.

## 0.3.1

- Keyboard focus now lights the glass instead of ringing it; `FrostedFormField` keeps each control of a group in its
  own semantics node, under the field's label; `FrostedButton.destructive` is glass tinted with the theme's danger
  hue; harbor Activity now searches merchants, categories, accounts, transaction status and amounts.

## 0.3.0

- Frosted 0.3.0 stands on ui_core 0.3.0; `FrostedRating` can be cleared; `FrostedTooltip` is a `StatelessWidget` and
  `FrostedTabBar` a `StatefulWidget`; in `package:frosted_ui/frosted_parts.dart`; the checks Frosted's own tests ran
  from `ui_core` are in `ui_core_test` (a dev dependency).

## 0.2.1

- Frosted 0.2.1 stands on ui_core 0.2.1; iOS's Reduce Motion now calms Frosted; an insight's visit dots no longer
  say "1 visits"; from ui_core 0.2.1.

## 0.2.0

- Frosted 0.2.0 stands on ui_core 0.2.0; fields, sheets and menus no longer crash in apps set to a language other
  than English; the words every look shares (Cancel, Close, Today, ...) come from ui_core in 30 languages; every
  control is a finger's target; shadows are whole; large text; spacing on a 2-point grid.

## 0.1.1

- Filter chips (`FrostedFilterChipGroup`) no longer slide a chosen plate across the gaps between them;
  `FrostedSlider` shows the click cursor under a mouse, over its whole track and its thumb; more parts show their
  cursor under a mouse.

## 0.1.0

- First release of Frosted as a package; `FrostedThemeData` shaped like Material's; `FrostedDensity` (standard,
  comfortable, compact), following the platform until set (compact on macOS, Windows and Linux); tokens for your own
  parts.
