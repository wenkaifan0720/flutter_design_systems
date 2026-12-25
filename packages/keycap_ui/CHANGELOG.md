## 5.4.0

### Added

- `KeycapThemeData.wellDepth`: how deep the wells are cut (a card's, a field's, a slider's slot, the socket round a key on
  a card), in logical pixels. 2 by default, as before; at 0 only the floor and its edge are left.

### Fixed

- `KeycapListTile.trailingText` stands under the title, whole, where it leaves the title no room for its longest word: a
  long e-mail address on a phone, or a shorter one at a large text size. The value ran off the row, and the title was
  gone. A row with room for both looks as it did. Asks for ui_core ^3.12.0.

## 5.3.2

- A page takes far less graphics memory in a web build without WebAssembly, and on a phone it scrolls more smoothly. The
  shade inside a key's dish is drawn another way and looks the same.

## 5.3.1

- A screen reader hears `KeycapInputGroup`'s name before the words of its add-ons. A labelled group read its unit first
  ("h, Budget").
- `KeycapTextMagnifier.configuration` shows the magnifier for the platform its field presents (`RawPlatformScope`), not
  the device's: an iPhone shown on a Mac has it as a finger drags the caret, and a Mac shown on an iPhone has none. Asks
  for ui_core ^3.9.0, whose text field reads its taps and drags the same way.

## 5.3.0

- `KeycapSearchField` is one text node, its entry's. The node round the field and its clear key said it was a text field
  too: a second one, unnamed, which on the web was a disabled input over the field.
- `KeycapMessageBubble` sets its sender's name on the bubble's edge, as the time under the run, rather than 12 in.
- `KeycapDateField`: a day in a form's well. It takes the text field's well, height and words' start and shows the day
  as `KeycapDatePicker` writes it with a calendar glyph at the end. A press opens the same calendar (a sheet on a
  phone). Among text fields it stands as one of them, where the picker's raised key stood out.
- `KeycapPageDots`: a page not showing is a well with a floor in the quiet ink's tone, at least 3:1 on the case and on a
  panel, day and night. The well's own shades vanished there (1.2:1 by night on a dialog, 2:1 by day).
- `KeycapSideNavigation`: the name at a sidebar's head stands in a band as tall as the app bar, on its middle as the
  bar's title is, so it reads on one line with the title of the page beside it. It stood at the column's top padding,
  out of line with the title.
- `KeycapMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.
- `KeycapSwitchListTile` is one Tab stop: the row, which a screen reader hears as the switch. The switch at its end took
  the focus as a second stop that said nothing.

## 5.2.2

- `KeycapTimeline`: an entry's time stands at the end of its title's line while the title keeps room there for its
  longest word, and goes under the title when it doesn't (a time in words, Arabic at twice the text). It stood beside
  the title at its own width and ran up to 50 px past the entry. A title that wraps beside the time keeps 8 px from it.

## 5.2.1

- Legends and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and
  Greek capitals drop their accents. `keycapCaps` takes an optional `locale` for it (a Text's own locale first). A
  screen reader hears the words as written. Asks for ui_core ^3.7.0.
- `KeycapLocalizations`: Keycap's own words an app gives in its language: a timeline's states, a drop zone's key and a
  data table row's box (`doneLabel`, `underWayLabel`, `toComeLabel`, `chooseFileLabel`, `selectRowLabel`). An app's
  words name a row's box in its language even with no row label.
- `keycapLoadFonts`: a font file that can't be loaded is reported to `FlutterError` by name and the family's other files
  still load; it was dropped in silence, the family's others with it.
- A `KeycapSplitButton`'s menu is as wide as its widest row asks (200 to 320 px). It spread to the window's width.

## 5.2.0

- Keyboard focus is the backlight on every part, with no ring or border: light spills from under a key's foot, faint all round and full
  along its front, so it never closes into a line; a well is lit the same way; a row, a cell or a day with no cap of its own is lit through the floor;
  a link, a text key or a crumb is lit under its words. The light is the colourway's `focus` hue at a lamp's tone, in light
  mode as in dark (`keycapFocusLight`); a key in a socket fills its socket with it, and a key with no cap of its own (a place not
  chosen) is lit through its floor.
- An error no longer draws a red rim. A field's well stays a well: its message, its icon and a lamp glowing behind the
  icon say it. A key in error (a select, a checkbox, a radio, a date field's key) is in danger-tinted plastic.
- A key on a `KeycapCard`, a dialog or a sheet sits in a socket cut into it instead of standing on top of it. New
  `KeycapGroundScope` and `KeycapGround` say what the parts under them stand on; `KeycapWell` and `KeycapPanel` set
  it, and an app's own surface can. With no scope a part is on the plate, as before. `KeycapCap` and
  `AnimatedKeycapCap` take `seated` (true); false keeps a cap that rides a track (a thumb) out of a socket.
- `KeycapWell.borderColor` is now the light under the well's foot, not a line inside its rim.
- Deprecated `KeycapMetrics.focusWidth` and `KeycapMetrics.focusGap`: keyboard focus draws no band. Use `KeycapLit`
  or `keycapFocusLight`. They go in 6.0.0.
- New `KeycapAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `KeycapDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader hears
  its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `KeycapFieldset` and `KeycapCheckboxGroup<T>`: controls that answer one question share one legend, one note and
  one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- `KeycapToolbar` is one Tab stop, built on ui_core's `RawToolbar`: Tab lands on the control used last and the next
  Tab leaves, Left and Right (mirrored right to left) move between the controls, Home and End go to the ends. Before,
  Tab stopped on every control.
- `KeycapToolbar` takes `overflowBuilder`, which folds the keys that do not fit into a More key. Without it, a narrow
  toolbar's row of keys scrolls sideways instead of overflowing.
- New `KeycapStat`: a dashboard figure. Its label, the figure (`valueParts` sets units apart), the change
  (`delta`, `deltaUp`, and `deltaGood` where lower is better) and what it is measured against (`detail`), a
  sparkline of `history` and a `footnote`. A screen reader hears one node: the label as its name, and the figure, the
  change in words, the comparison and the footnote as its value. Built on ui_core's `RawStat`.
- `KeycapStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `KeycapMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `KeycapGauge`: a reading on an arc of small keys, lit in the reading's cap up to the reading, the figure in the
  middle. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do, and `valueFormat` writes the
  reading and the scale's ends with their unit (else a whole percentage of the scale). A screen reader hears one node:
  `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `KeycapHeatmap`: a grid of values as small keys in the chart's well, moulded in four steps from the well to the
  accent; the picked cell lit from under by the backlight. A mouse shows the cell under it, a tap holds one, a finger
  scrubs along a row; it is one Tab stop, the arrows move a cell at a time, Home and End go to a row's ends (with
  Control or Command, the grid's) and Escape lets go. A screen reader hears `semanticLabel` and a sentence about the
  data, or the picked cell, and Show data table when `onShowTable` is given; `highlight` marks the app's own cell.
  Built on ui_core's `RawHeatmap`.
- New `KeycapScatterChart`: points against two scales in the chart's well, a key per point; the picked one lit from
  under by the backlight. Each series has its own mark as well as its own ink. A mouse shows the nearest point, a tap
  holds one, a finger scrubs; it is one Tab stop, Left and Right step through a series' points and Up and Down move
  between series. A screen reader hears `semanticLabel` and a sentence about the data, or the picked point, and Show
  data table when `onShowTable` is given. Built on ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `KeycapRulerPicker`: a value picked on a ruler in the chart's well, ticks in the legend ink, the value over the
  scale and a slim key in the accent's cap over the middle. A drag moves the scale and a fling coasts onto a step. It is
  one Tab stop: the arrows step it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go
  to the ends, and a screen reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `KeycapDialPicker`: a value picked round a ring of small keys, as `KeycapGauge` reads one, the keys lit in the
  accent's cap up to the value and a round key at the value. A press or a drag points it at the pointer; the arrows,
  Page Up, Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's `RawDialPicker`.
- Keyboard focus on a heatmap, scatter chart, ruler picker or dial picker is Keycap's backlight: light spills from
  under the well's foot, and the ruler's key or the dial's round key is lit in it, with no line round the well. A
  heatmap's picked cell is lit from under in the gap round it, with no ring.
- New `KeycapDateTimePicker`: a day and a time typed in one well, a small calendar key at its end that lays the month
  and the time over the keyboard (in a sheet on a phone). Each figure is a stop the arrows step and digits type; OK
  sets the day and the time at once, Cancel or Escape leaves the value as it was. Built on ui_core's
  `RawDateTimeField` and `RawDateTimePicker`. Where the day and the time do not fit on one line (large text, a narrow
  phone), the time goes under the day, and a day wider than the field breaks after a separator.
- New `KeycapTour` and `KeycapTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is a keycap panel, its buttons keys (Next the
  accent key). Next takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when
  the tour ends; a screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and
  nothing under it. With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is
  exported with the parts.
- `KeycapContextMenu` takes `mergeSemantics`: what it holds and its Show menu are heard as one node, for a child that
  is one thing (a message, a file's tile); a `KeycapMessageBubble` in one reads as one sentence with Show menu as its
  action. `regionLabel` names the region a child of several parts stands in.
- `KeycapScatterChart` and `KeycapHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- A long series name takes a second line in every chart's key (it ran past the chart), and at large text the names
  along a chart's foot stand clear of its lowest value.
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- `KeycapHeatmap`: the well round the grid ends at the chart's own edge, where it reached 8 px past it.
- `KeycapRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `KeycapGauge` and a `KeycapDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis, and the two ends of the scale are written at one size.
- A `KeycapTag` label wider than its line ends in an ellipsis; it ran past the edge.
- `KeycapRulerPicker`'s well is drawn inside its own box.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `KeycapToolbar` longer than its room scrolls with no scrollbar over its keys.
- A `KeycapTabBar` that scrolls opens with the chosen tab in view, and keeps it there in a window made narrower; it
  opened on the first tabs, the chosen one out of sight.
- Buttons, toggle groups, steppers, text fields, input groups, comboboxes, tag inputs and the date and time fields
  grow with the reader's text. They kept close to their own height while the text doubled, so at 200% a tall letter
  lost its top or its tail, and an Arabic one the dots that tell it from another. Each takes the room its line gains,
  so the controls of a row stay one height, and at the normal text size each is as tall as it was.
- Each step of a `KeycapTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `KeycapRulerPicker` ends a little above its numbers at every text size; it all but touched the number
  it picked.

## 5.1.0

- By night an open list's highlighted row (a menu, a select, a combobox, an action sheet, the command palette) stands
  on a plate a step lighter than the panel. Before, it was 6 levels off the panel and hover, focus and press were hard
  to see. A shortcut at the row's end keeps 4.5:1 on it.
- By night the edge round a key, a well and a panel is lighter (`KeycapColors.dark.edge` is a third of white), so a
  checkbox, a switch's slot and a field stand 3:1 from the case, as Material's outlines do. They were under 2.2:1.
- `KeycapCheckbox` and `KeycapRadio` take `isError`; `KeycapRadioGroup`, `KeycapStepper` and `KeycapDropZone` take `errorText`, written
  under them as a `KeycapField` writes it. In error the key's or the well's edge, and its focus ring, take the danger
  text colour, and a screen reader hears the part as invalid.
- A `KeycapField` in error now marks the part inside it: a checkbox, a radio, a stepper, a text field, an input group, a
  code field, a select, a date picker, a combobox, a drop zone and a tag field each show the error on their own edge and are heard as
  invalid. Before, only the message under them showed it.

## 5.0.2

- A row on a page darkens further while it is held, so the press reads at a glance (`KeycapColors.pagePressed` is a
  shade deeper in both colourways).
- By night a held row off a page (in a well, or straight on the case) takes the page's pressed shade; its own was
  too near the case to see.
- A calendar's day sinks a small well under its figure while it is held; before, only its figure dimmed.
- The README says plainly that keys show no hover (a key is pressed or it is not) and that the hand cursor is what
  answers a pointer.
- A reorderable row's grip shows the keyboard's focus: the focus band round it, as round a key. Tab reached the
  grip before and nothing showed.

## 5.0.1

- A pressable list tile keeps a control at its end (a checkbox, a menu button) a node of its own, which a screen
  reader reaches apart from the row, as Material's `ListTile` does; the row's words still name the row. A switch row is
  still one node with its switch.

## 5.0.0

Keycap stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words under its
parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on keycap_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `keycap_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** keycap_ui depends on ui_core and lucide_icons_flutter alone. An app that uses
  Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`KeycapApp` and `KeycapTheme` no longer install Material's and Cupertino's words.** Keycap's parts need none.
  An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  KeycapApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const NotesPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `KeycapColors`: `ground`, `ink`, `inkMuted`, `inkDisabled`, `accentInk`, `dangerInk` and `inkOutside`
    (`background`, `text`, `textMuted`, `textDisabled`, `accentText`, `dangerText` and `textOutsideMonth`);
    `ground:` on `KeycapColors.from`, `KeycapThemeData.from` and `keycapStateSide` (`background:`). The
    `KeycapColors` constructor takes `background`, `text`, `textMuted`, `textDisabled`, `accentText` and
    `dangerText` as required, as 4.1 asserted one of each pair.
  - `KeycapFace` (`KeycapCapDecoration`, now the class itself), and `face:` on `KeycapCap` and
    `AnimatedKeycapCap` (`decoration:`, now required).
  - `KeycapWell`'s `floor`, `rim`, `rimWidth` and `rimStyle` (`backgroundColor`, `borderColor`, `borderWidth`
    and `outlineStyle`).
  - `KeycapMenuRow.lit` (`highlighted`), `words` on `KeycapSelectItem` and `KeycapDestination` (`labelText`),
    `KeycapTone.inkIn` (`colorIn`) and `KeycapRadioFace` (`KeycapRadioBuilder`).
  - In `keycap_parts.dart`: `keycapKeyFace`, `keycapFaceSize`, `keycapWordsOf` and `keycapWords`
    (`keycapKeyDecoration`, `keycapControlSize`, `keycapTextOf` and `keycapText`).

### Also in 5.0.0

- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves) come in
  ui_core's 30 languages, where 4.x gave them in English with each language's reading direction.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names and plain docs. Nothing breaks: every old name still works, marked deprecated, and `dart fix --apply`
moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `KeycapColors`: `ground` is `background`; `ink`, `inkMuted`, `inkDisabled`, `accentInk`, `dangerInk` and
    `inkOutside` are `text`, `textMuted`, `textDisabled`, `accentText`, `dangerText` and `textOutsideMonth`.
    `ground:` is `background:` on `KeycapColors.from`, `KeycapThemeData.from` and `keycapStateSide`.
  - `KeycapFace` is `KeycapCapDecoration`, and `face:` is `decoration:` on `KeycapCap` and `AnimatedKeycapCap`.
  - `KeycapWell`'s `floor`, `rim`, `rimWidth` and `rimStyle` are `backgroundColor`, `borderColor`, `borderWidth` and
    `outlineStyle`.
  - `KeycapMenuRow.lit` is `highlighted`; `words` is `labelText` on `KeycapSelectItem` and `KeycapDestination`;
    `KeycapTone.inkIn` is `colorIn`; `KeycapRadioFace` is `KeycapRadioBuilder`.
  - The helpers `keycapKeyFace`, `keycapFaceSize`, `keycapWordsOf` and `keycapWords` are `keycapKeyDecoration`,
    `keycapControlSize`, `keycapTextOf` and `keycapText`.
- The API docs use plain Flutter words: background, text colour, border, decoration, highlighted, light and dark mode.
- **Text fields on ui_core.** `KeycapTextField` and every Keycap part that takes typing are ui_core's `RawTextField`,
  with Keycap's own copy and paste menu (`KeycapTextContextMenu`: menu rows on a keycap plastic panel, one line on a
  phone, a list on a desktop), selection handles (`KeycapTextSelectionControls`: a small accent key on a stem) and
  lens (`KeycapTextMagnifier`), light and dark. The text, the caret and the well are as before.
- **A selection handle takes a drag anywhere in the 48 by 48 box round it, on iOS too.** On iOS a drag that started
  beside a selection's handle, off the drawn handle but inside that box (Material's touch floor), went to the field and
  left the selection as it was. The handle now stands in that box and the whole box takes the finger; it is drawn as
  before, and the caret's handle still leaves the text round it its taps. On Android Flutter already gave a handle
  that box.
- **No Material under Keycap.** `KeycapTheme` no longer puts a Material `Theme` under its parts: the menu's words, and a
  date range field's placeholder in a language other than English, come from ui_core's `RawWidgetsLocalizations`.
  Keycap's own routes (`KeycapApp`, `KeycapPageRoute`) change pages as before; an app on `MaterialApp` whose
  `MaterialPageRoute`s should too gives its `ThemeData` a `PageTransitionsTheme(builders: keycapPageTransitions)`.
- **`KeycapApp` and `KeycapTheme` keep Material's and Cupertino's words until 5.0.** As in 4.0.0, where the app gives
  none, they give an app's own Material or Cupertino widgets Material's and Cupertino's English words. 5.0 stops giving
  them: an app that uses Material or Cupertino widgets adds their delegates itself.
- **material_ui and cupertino_ui until 5.0.** keycap_ui depends on ui_core ^3.2.0 and lucide_icons_flutter, and on
  material_ui and cupertino_ui only for the words `KeycapApp` and `KeycapTheme` give.

## 4.0.0

Keycap on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await keycapLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 3.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core alone.** keycap_ui depends on `ui_core` alone. Take `keycap_ui: ^4.0.0`. Nothing keycap_ui draws or does changes.
- **`keycap_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:keycap_ui/keycap_parts.dart`. Nothing else it carried has a replacement. `keycap_parts.dart` no longer exports the host library or the component checklist, which have no replacement either.
- **Pictures from an `ImageProvider` only.** `KeycapAvatar(slotId:)` and `KeycapMedia(slotId:)` are gone, and the media slot (`MediaSlotImage`) with them: give `image:` an `AssetImage` or a `NetworkImage`. With none, an avatar prints the initials and a picture shows its `placeholder`.

## 3.0.0

- On ui_core 3; the imports your app changes.

## 2.2.0

- Drive the carousel from your own pager.

## 2.1.3

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.1.2

- Errors keep their red outline at the app’s stroke width. Disabled keys and wells fade the app’s outline, and a state-specific side or edge can supply its own colour.

## 2.1.1

- Fields and tooltips take their size.

## 2.1.0

- Every part honours its style; choices at an app's size; nested fills run concentric; helpers for an app's own
  parts; presets with range.

## 2.0.0

- 2.0: make Keycap yours; the look's signature, as options on the theme; a style reaches the cap; words as widgets;
  a style for every part; nothing is held to a band or moved to meet a ratio; pictures of your own; six presets as
  code; a metal ring is metal; requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks).

## 1.0.0

- One colourway in the package, and yours; a face's fallbacks; a colourway swatch; toasts stay long enough to read;
  a press settles within 150 ms; a tree's rows are a finger's target; a dialog's words scroll; a scroll area shows one
  bar; the text input types come with the main library; figures in the reader's digits.

## 0.7.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0; one import
  draws an app; the host and parts libraries follow semver; a select or a date picker in a labelled `KeycapField` is
  heard once; a warning tag is told from a tag with no tone.

## 0.6.3

- Requires ui_core 0.8.8 (ui_core_test 0.6.3 for the checks); `KeycapTextField`'s doc says what `reset()` does with
  a controller.

## 0.6.2

- `KeycapTooltip` opens no tooltip over a key whose menu or popover is open, so Escape closes the menu.

## 0.6.1

- Requires ui_core 0.8.5 (ui_core_test 0.6.2 for the checks); `KeycapSwitch`, `KeycapCheckbox` and `KeycapRadio`
  keep their own size in any parent, as Material's do; `KeycapColors.info`, a note's ink, stays apart from the
  accent's words in every colourway; a part's corners stay fixed.

## 0.6.0

- Requires ui_core 0.8.2; `KeycapScaffold` stands on ui_core's `RawAdaptiveShell` at every width;
  `KeycapColors.info`, the information tone, and `KeycapTone.inkIn`; `KeycapTextField` takes `validator`, `onSaved`
  and `autovalidateMode`, as `TextFormField` does; a date, range or time field reads its label once.

## 0.5.0

- Six colourways, each by day and by night; requires ui_core 0.7.1; `KeycapTagInput`'s tags and `KeycapBreadcrumb`'s
  places lay out in `RawChipGroup`; `KeycapThemeData.from` and `KeycapColors.from` work out their colours with
  ui_core's `RawPalette` (`RawAccentRule.named`).

## 0.4.3

- `KeycapTimePicker`'s wheels keep hours before minutes right to left too, as Material's time picker does.

## 0.4.2

- Requires ui_core 0.6.1.

## 0.4.1

- A toast stands above `KeycapScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons, and as it already stands above `KeycapScaffold`'s tab bar. It stood over the page's keys.

## 0.4.0

- Requires ui_core 0.6.0; `KeycapLegendKey`'s value reads at 4.5:1 on its key by night too (4.8:1; it was 4.4:1).

## 0.3.0

- Needs ui_core 0.5.1; `KeycapScaffold`, `KeycapNavigationBar`, `KeycapNavigationRail` and `KeycapSideNavigation`;
  `KeycapListTile`, `KeycapSheetAction` and `KeycapMenuRow`.

## 0.2.1

- Needs ui_core 0.4.1; `KeycapMenu`, `KeycapContextMenu` and `KeycapMenuBar` print an entry marked
  `RawMenuEntry.isDestructiveAction` in the danger ink; charts and `KeycapMeter` write their figures in the reader's
  digits (Arabic-Indic in Arabic); `KeycapCalendar` numbers its days in the reader's digits too.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47; `KeycapTooltip` is Flutter's `RawTooltip`, with ui_core's
  `RawTooltipFocusFix` and `RawTooltipPlacement`.

## 0.1.0

- First release; dates and values; lists and layout; overlays and feedback; ready for the world; requires ui_core
  0.3.4.
