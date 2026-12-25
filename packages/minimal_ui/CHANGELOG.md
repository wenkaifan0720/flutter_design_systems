## 5.3.1

### Fixed

- `MinimalCommand.show` opens in the theme round the button that opens it. It took the app's, so a page or a part
  under a `MinimalTheme` of its own opened a palette in another one.
- `MinimalListTile.meta` stands under the title, whole, where it leaves the title no room for its longest word: a long
  e-mail address on a phone, or a shorter one at a large text size. It ran off the row, and at large text it was cut. A
  row with room for both, and rows with a `metaWidth`, look as they did. Asks for ui_core ^3.12.0.

## 5.3.0

### Added

- `MinimalTreeView.selected`: the node the app keeps selected, such as the page open beside the tree. The tree follows
  it when it changes.

### Fixed

- A screen reader hears the words of `MinimalInputGroup`'s add-ons after its name. They were left out, so a figure in
  hours was read as a bare number.
- `MinimalMeter` puts its figure under its label where the two don't fit side by side. A long figure (German at twice
  the text size) overflowed the line.

## 5.2.3

- `MinimalDatePicker`'s and `MinimalTimePicker`'s row names itself in the row's own ink, as a switch row does; in the
  muted ink a live time read as one turned off.
- `MinimalTextField`, `MinimalTextArea`: the band that brings a box up to a finger's height reckons its air from one
  line's height, so a text area's label and help stand as far from its box as a field's do (6 against 10 at a touch).
- `MinimalFormRow`: a row holding a switch or a checkbox stands at the row height under a finger, as a row of words and
  a time row do: its air above and below stays round its words, and the control's target reaches into it (the row grew
  to 48 beside 44).
- `MinimalMessageBubble`: the time under a run's last message stands on the bubble's edge, under its start for one
  received and its end for one sent. It stood a few points in, lining up with neither the bubble nor the sender's name.

## 5.2.2

- A `MinimalSelect` in a popover (a filter popover's select) leaves the popover open under its list or its sheet,
  and the choice holds, as does any list `MinimalMenu.popover` opens there (a menu, a calendar). Picking closed the
  popover and the select with it, so the choice was lost. Asks for ui_core ^3.8.0.

## 5.2.1

- Legends and initials printed in capitals follow the app's language: a Turkish or Azerbaijani i keeps its dot (İ), and
  Greek capitals drop their accents. `MinimalAvatar.initialsOf` takes an optional `locale` for it. A screen reader hears
  the words as written. Asks for ui_core ^3.7.0.
- `MinimalLocalizations.keyName` and `notSet`: a shortcut's modifier keys and a property pill with no value, read aloud
  in the app's words. With none of the app's, another language hears ui_core's names for the keys, and a file row
  writes its size in the language's units, digits and decimal sign.
- On the web a screen reader can open a bar chart's data table ("Show data table", a button after the chart) where its
  bars are pressed (`onBarPressed`).
- On the web a screen reader hears a `MinimalSectionHeader` that folds its section as a button inside a heading, open
  or closed, and can press it. It was a bare heading there.
- A calendar's and a date picker's month that is too long for its line takes a second one. At 200% text on a phone
  "September 2026" was cut to "September 20…".
- `minimalLoadFonts`: a font file that can't be loaded no longer fails the future, so an app that waits for it before
  `runApp` starts, in the fallback face. The file is tried three times, then reported to `FlutterError` by name; the
  rest load.

## 5.2.0

- New `MinimalAccordion<T>`: disclosures as one set, several open at once or one at a time (`multiple: false`). Up and
  Down move between the headings, Home and End go to the first and last, and a screen reader hears each heading at
  `headingLevel`, expanded or collapsed. Built on ui_core's `RawAccordion`.
- `MinimalDisclosure` takes `value` (which section of an accordion it is) and `headingLevel`, and a screen reader
  hears its open content as a region named by its heading. It is built on ui_core's `RawDisclosure`.
- New `MinimalFieldset` and `MinimalCheckboxGroup<T>`: controls that answer one question share one legend, one note
  and one error, and a screen reader hears the legend as the group's name and the group invalid while it has an error.
  With `selectAllLabel`, a checkbox group's parent box checks or clears them all and shows mixed while some are
  checked. Built on ui_core's `RawCheckboxGroup` and `RawInputDecorator`.
- New `MinimalToolbar`: the controls that act on one thing on one line, one Tab stop. Left and Right (mirrored right
  to left) move between the controls, Home and End go to the ends, a turned-off control is passed over and a text
  field keeps its own arrows. `overflowBuilder` folds what does not fit into a More control. Built on ui_core's
  `RawToolbar`.
- `MinimalCheckbox` and `MinimalPressable` take `mixed`: the box shows a dash and a screen reader hears it mixed.
- A `MinimalDisclosure`'s hover, press and focus ring stand 12 past its title and chevron on each side, as far as above
  and below them; the words and the chevron stay on the column's keylines and the row's rule keeps its length. They
  touched the row's edges.
- A `MinimalIconButton` showing a letter (B for bold) centres it in its square and draws it in the button's ink, so
  a toggle shows on and off. The letter sat at the square's top start in the text's own colour.
- `MinimalStat` is built on ui_core's `RawStat` and takes `valueParts` (units set apart), `footnote` and
  `historySummary`; its `spark` is the stat's history. A screen reader now hears the label as the node's name and
  the figure, the change in ui_core's words and the detail as its value (before, one merged label).
  `MinimalLocalizations.trend` is deprecated: the change is said through ui_core's `RawWidgetsLocalizations`.
- `MinimalStat`'s figure shrinks to fit a narrow tile, its baseline with it (ui_core's
  `RawStatValue(fit: true)`), so a row of stats lined up by baseline stays on one line.
- New `MinimalMessageBubble`: one message of a conversation. A sender's run (`position`) reads as one block,
  the sender's name stands over the first incoming message, and the time and what became of yours (`status`:
  sending, sent, delivered, read, not sent) under the last; `onRetry` adds a Try again button to a message that was
  not sent. A screen reader hears one sentence per message and Try again as its action. Built on ui_core's
  `RawChatMessage`; `RawChatRunPosition`, `RawChatStatus` and `RawStatValuePart` are exported with the parts.
- New `MinimalGauge`: a reading on a hairline arc, the reading a thin arc of ink over it, the figure in the middle;
  colour only in the zones called worse. `low`, `high` and `optimum` split the scale into zones as an HTML meter's do,
  and `valueFormat` writes the reading and the scale's ends with their unit (else a whole percentage of the scale). A
  screen reader hears one node: `semanticLabel` (else `label`) and the reading. Built on ui_core's `RawGauge`.
- New `MinimalHeatmap.grid`: a grid of values as squares in four steps from the muted grey to the foreground (below
  zero, the same steps as outlines); the picked cell ringed, its value in a card. `MinimalHeatmap` itself (the
  contribution grid) keeps its API and is read the same way: a picked day says its weekday, week and level ("Mon, Week
  3: Kept") in `MinimalLocalizationsEn`'s `heatmapWeek`, `heatmapWeeks` and `heatmapLevel`, which an app's translation
  overrides. A mouse shows the cell under it, a tap holds one, a finger scrubs along a row; it is one Tab stop, the
  arrows move a cell at a time, Home and End go to a row's ends (with Control or Command, the grid's) and Escape lets
  go. A screen reader hears `semanticLabel` and a sentence about the data, or the picked cell, and Show data table
  when `onShowTable` is given; `highlight` marks the app's own cell. Built on ui_core's `RawHeatmap`.
- New `MinimalScatterChart`: points against two scales as 4 px dots on hairline rules, a second series a square, a
  triangle, a diamond rather than a colour; the picked one larger with hairline guides. Each series has its own mark
  as well as its own ink. A mouse shows the nearest point, a tap holds one, a finger scrubs; it is one Tab stop, Left
  and Right step through a series' points and Up and Down move between series. A screen reader hears `semanticLabel`
  and a sentence about the data, or the picked point, and Show data table when `onShowTable` is given. Built on
  ui_core's `RawChart`.
- Heatmaps and scatter charts take `interaction`: `RawChartInteraction.dragOnly` or `hoverOnly` lets a tap reach
  a card that holds the chart. `RawChartSeries`, `RawChartPoint`, `RawChartPointRef`, `RawChartFormat`,
  `RawChartValueFormat`, `RawChartInteraction` and `RawHeatmapCell` are exported with the parts.
- Needs ui_core ^3.5.0.
- New `MinimalRulerPicker`: a value picked on a ruler, hairline ticks, the value over the scale and a 2 px line in the
  foreground over the middle. A drag moves the scale and a fling coasts onto a step. It is one Tab stop: the arrows step
  it (mirrored right to left), Page Up and Page Down `majorEvery` steps, Home and End go to the ends, and a screen
  reader hears a slider. Built on ui_core's `RawRulerPicker`.
- New `MinimalDialPicker`: a value picked round the gauge's hairline arc, as `MinimalGauge` reads one, the arc heavier
  up to the value and a slider's thumb at the value. A press or a drag points it at the pointer; the arrows, Page Up,
  Page Down, Home and End step it, and a screen reader hears a slider. Built on ui_core's `RawDialPicker`.
- New `MinimalDateTimePicker`: a day and a time typed in one box, as a text field stands beside it; its calendar
  button opens the month and the time in a popover (in a sheet on a phone's width). Each figure is a stop the arrows
  step and digits type; OK sets the day and the time at once, Cancel or Escape leaves the value as it was. Built on
  ui_core's `RawDateTimeField` and `RawDateTimePicker`. Where the day and the time do not fit on one line (large text,
  a narrow phone), the time goes under the day, and a day wider than the field breaks after a separator.
- New `MinimalTour` and `MinimalTourStep`: a short look round a screen, one part at a time. The page dims but for the
  part a step points at (`target`), and a card beside it says what it does, with Back, Next (Done on the last step)
  and Skip; it goes above a part at the foot of the screen. The card is the kit's panel, Next the primary button. Next
  takes the focus, Tab stays in the card, Escape skips, and the focus goes back where it was when the tour ends; a
  screen reader hears the card as a dialog named by its title and step ("Search, Step 1 of 3") and nothing under it.
  With Reduce Motion the hole moves at once. Built on ui_core's `RawTour`; `RawPopoverSide` is exported with the
  parts.
- `MinimalMenu` with `MinimalMenuTrigger.longPress` (a context menu) takes `mergeSemantics`: what it holds and its
  Show menu are heard as one node, for a child that is one thing (a message, a file's tile); a `MinimalMessageBubble`
  in one reads as one sentence with Show menu as its action. `regionLabel` names the region a child of several parts
  stands in.
- `MinimalScatterChart` and `MinimalHeatmap` name as many ticks, columns and rows as fit with space between them,
  evenly, at any text size and in either reading direction, and a long series name takes a second line in the key.
- A long series name takes a second line in a line or area chart's key, and `MinimalBarChart`'s names thin out evenly
  where they don't all fit, the highlighted bar's always shown; both ran over their neighbours or past the chart.
- Counts on `MinimalTabBar`, `MinimalFilter`, `MinimalChip` and `MinimalBadge` are written and read in the reader's
  digits (١٢ in Arabic).
- A chart measures its words again when a font arrives, so on the web the names beside its scale stay inside the card
  from the first load.
- A chart in a box too small for it, down to one of no size, no longer throws or overflows: its plot gets shorter
  first, and what still does not fit is cut at the edge.
- A pie's key wraps a long name and grows its shares with the reader's text, where it cut both.
- On a touch screen in a web build, the hover the browser sends as a finger lifts (Flutter passes it on as a touch's
  hover, and no exit follows it) no longer moves or keeps a highlight: a rating's hover after a press.
- `MinimalRulerPicker` numbers its long ticks only as close as the widest number allows, at every text size, so no two
  numbers meet, and draws each one whole.
- The label in a `MinimalGauge` and a `MinimalDialPicker` keeps its own size however long it is: it wraps onto a second
  line or ends in an ellipsis, and the two ends of the scale are written at one size.
- Text in a script the package doesn't bundle (Arabic, Japanese) lays out right on the first load on the web. The
  browser fetches that script's font after the first frame, and a part that measures its words kept the width from
  before it came, so a tab or a segment could cut or break them until something rebuilt it. Every part now measures
  again as the font arrives, once, and nothing is added to other frames.
- On a desktop, a `MinimalTabBar` longer than its room draws no scrollbar over its labels.
- A `MinimalTabBar` that scrolls shows the chosen tab as it opens and in a window made narrower, and right to left
  too, where it stopped short of the tab; the tab stands clear of the strip's faded ends, and only the strip scrolls,
  not the page round it.
- On a desktop, a `MinimalMenuBar`, `MinimalToolbar` or `MinimalFilterBar` longer than its room scrolls with no
  scrollbar over its controls.
- Every control grows by the same line of text at the reader's text size, `MinimalButtonGroup` and
  `MinimalSplitButton` included, so a row of them stays one height and no letter is cut: at 200% the group and the
  split button cut theirs, and Arabic lost its dots. The head of a dialog and a sheet grows with its title, which was
  cut too.
- Each step of a `MinimalTour` opens at the top of its words. After a long step that had been scrolled, the next one
  opened scrolled as far.
- The mark of a `MinimalRulerPicker` ends above its numbers; it ran into the number it picked.

## 5.1.0

- Every part that takes a value can now show an error. This covers a select, a checkbox, a radio, a radio group, the
  date, time and date-range pickers, a number field and a file upload, and matches how shadcn/ui marks a control
  `aria-invalid`. Set `invalid` and the part draws its border in the destructive colour (a select's rule, the
  square or circle of a checkbox or radio) and its focus ring too, and a screen reader hears it as invalid. Set
  `errorText` and the part also prints the message under itself, as a form field does. A checkbox and a bare radio
  take only `invalid`.
- These parts now show the error of the form field around them, as the text fields already did. That form field can be
  a `MinimalFormField` or any field built on ui_core's `RawInputDecorator`.
- The date pickers keep the destructive colour when they get keyboard focus. Before, the ring's colour replaced it.
- In a code that is wrong, the box for the next figure keeps the destructive colour, as a focused text field does.
  Before, it turned to the ring's colour.
- `MinimalPressable` and `MinimalPressFeedback` take `invalid`, for a part of your own built on them.

## 5.0.1

- Controls answer the pointer as shadcn/ui's do. A bare or a bordered button, a chip, a toggle, a navigation item, a
  row, a day and the parts like them take the accent tint under the pointer, and a filled button stands at 90%. An
  idle tab's words take the text colour, and a link's underline firms. A checkbox, a radio, a switch and a text field
  stay as they are, as shadcn/ui's do, and an open menu's row keeps the muted fill it had. A part's `overlay` style
  still replaces the tint.
- A slider's thumb wears shadcn/ui's ring under the pointer, and the page dots take the tint and show a press.
- Buttons and the controls like them keep the arrow cursor, as shadcn/ui's do; a link shows the hand. A slider's
  track and the page dots keep the click cursor, and a thumb its grab.
- A day in the date picker no longer says it can be focused. The days are reached with the arrow keys from the
  grid's one stop; on the web the browser made each a Tab stop of its own, where nothing showed.
- On the web the slider is one Tab stop and shows its ring there. Its node now says the focus and takes it; before, the
  browser stopped twice, once with nothing shown.

## 5.0.0

Minimal stands on ui_core alone: no material_ui or cupertino_ui in the package, and none of their words or widgets
under its parts. Every name deprecated in 4.x is gone; `dart fix --apply` on 4.1 moves your code first.

### Moving from 4.x

Run `dart fix --apply` on minimal_ui 4.1.1 first: it renames what 4.1.0 renamed. Then take `minimal_ui: ^5.0.0`. `dart fix` leaves a renamed name in an import's `show` or `hide`: rename it
there by hand.

- **No material_ui or cupertino_ui.** minimal_ui depends on ui_core and lucide_icons_flutter alone. An app that uses
  Material or Cupertino widgets adds `material_ui` or `cupertino_ui` to its own dependencies.
- **`MinimalApp` and `MinimalTheme` no longer install Material's and Cupertino's words.** Minimal's parts need
  none. An app that puts Material or Cupertino widgets under the look gives their words itself, in its languages:

  ```dart
  import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

  MinimalApp(
    // Material's, Cupertino's and Flutter's widgets words.
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('de')],
    home: const InboxPage(),
  )
  ```

  With Cupertino widgets alone, `GlobalCupertinoLocalizations.delegates` from cupertino_ui. An app on `MaterialApp`
  or `CupertinoApp` already has them in English; it adds the same delegates for its other languages.
- **No Material under Minimal's surfaces.** `MinimalScaffold` is no longer a Material `Scaffold`, and Minimal's
  sheets, dialogs, menus and toasts are no longer `Material`s: a Material widget that needs a `Material` above it
  (`TextField`, `InkWell`, `ListTile`) on a Minimal page brings its own,
  `Material(type: MaterialType.transparency, child: ...)`. `Scaffold.of`, a `ScaffoldMessenger`'s snack bars and a
  `Scaffold`'s drawers don't reach a `MinimalScaffold`: use `showMinimalSnackBar` and `MinimalAppShell`. A
  `MinimalScaffold` keeps what the Material one gave it: the page's background, the room above the keyboard and, on
  iOS and macOS, a tap on the status bar scrolling the page to its top.
- **`MinimalPageRoute` is a `PageRoute`,** no longer Material's `MaterialRouteTransitionMixin`. It moves as before.
  A `MinimalScaffold` in Material's `showModalBottomSheet` lays out as a page; show it with `showMinimalSheet`.
- **Removed, deprecated in 4.1.0** (`dart fix --apply` on 4.1 renames each):
  - `MinimalColors` and `MinimalThemeData`: `primaryInk`, `successInk`, `warningInk`, `destructiveInk` and `rim`
    (`primaryText`, `successText`, `warningText`, `destructiveText` and `borderWidth`);
    `MinimalTextTheme.reinked` (`recolored`).
  - `MinimalGround` and `MinimalGroundScope` (`MinimalBackground`, `MinimalBackgroundScope`), `ground:` on
    `MinimalPage` and `MinimalNavItem.iconOnly` (`background:`), `MinimalCard.groundOf` (`backgroundOf`).
  - In `minimal_parts.dart`: `MinimalTableGround`, `MinimalTableGroundRow`, `MinimalFace`, `MinimalTabFace`,
    `MinimalRailFace`, `MinimalSidebarFace`, `MinimalRingRoom` and `MinimalGroundFill`; `minimalGround`,
    `minimalTapFloor`, `minimalBandFloor`, `minimalFieldWordsStart`, `minimalWords`, `minimalLineAir`,
    `minimalPressInk`, `minimalDirectionWords` and `minimalMissingWords`; the `face`, `ink`, `ground` and `wash`
    parameters (`backgroundColor`, `foregroundColor`, `gapColor` and `overlayColor`).
  A removed class named after `const` or `new` is one `dart fix` can't rename on 5.0: run it on 4.1.1.

### Also in 5.0.0

- Minimal's push, a field's selection handles and lens, and the status bar's tap follow the platform an app puts in
  force with ui_core's `RawPlatformScope`, as ui_core's own parts do; with none, the device's. The status bar's tap
  is ui_core's `RawStatusBarScrollToTop`.
- Flutter's widgets words (what a screen reader hears for a text field's actions, a reorderable list's moves)
  come in ui_core's 30 languages, where 4.x gave them in English.
- **Deprecated:** `minimalWidgetsLocalizationsDelegate`, now ui_core's `RawWidgetsLocalizations.widgetsDelegate`
  (`MinimalApp` gives it). `dart fix --apply` moves it; it goes in 6.0.
- Needs ui_core ^3.3.0.

## 4.1.1

- A tap or a long press anywhere on a text field (its label, the room round its text, the edge of its frame, the
  message under it) focuses it with the caret where it lands, as on Material's `TextField`. It took the focus away,
  or on a desktop or the web selected all the text (ui_core 3.2.1).

## 4.1.0

Plain names, plain docs, tidier runtime. Nothing breaks: every old name still works, marked deprecated, and
`dart fix --apply` moves your code to the new one.

- **Renamed** (the old names are deprecated):
  - `MinimalColors` and `MinimalThemeData`: `primaryInk`, `successInk`, `warningInk` and `destructiveInk`
    are `primaryText`, `successText`, `warningText` and `destructiveText`; `rim` is `borderWidth`.
    `MinimalTextTheme.reinked` is `recolored`.
  - `MinimalGround` is `MinimalBackground`, `MinimalGroundScope` is `MinimalBackgroundScope`, and `ground:`
    is `background:` on `MinimalPage` and `MinimalNavItem.iconOnly`. `MinimalCard.groundOf` is `backgroundOf`.
  - In `minimal_parts.dart`: `MinimalTableGround` and `MinimalTableGroundRow` are `MinimalTableBackground` and
    `MinimalTableBackgroundRow`, `MinimalFace` is `MinimalAnimatedBox`, `MinimalTabFace`, `MinimalRailFace` and
    `MinimalSidebarFace` are `MinimalTabCell`, `MinimalRailCell` and `MinimalSidebarRow`, `MinimalRingRoom` is
    `MinimalFocusRingClipper`, `MinimalGroundFill` is `MinimalBackgroundFill`; the helpers `minimalGround`,
    `minimalTapFloor`, `minimalBandFloor`, `minimalFieldWordsStart`, `minimalWords`, `minimalLineAir`,
    `minimalPressInk` and `minimalDirectionWords` are `minimalBackgroundColor`, `minimalTapTargetHeight`,
    `minimalBandTapTargetHeight`, `minimalFieldTextStart`, `minimalText`, `minimalLinePadding`,
    `minimalPressColor` and `minimalWidgetsLocalizationsDelegate`; `face`, `ink`, `ground` and `wash`
    parameters are `backgroundColor`, `foregroundColor`, `gapColor` and `overlayColor`.
- **Text fields on ui_core's `RawTextField`**, with Minimal's own selection menu (`MinimalTextSelectionMenu`), handles
  (`MinimalTextSelectionControls`) and lens (`MinimalTextMagnifier`), where 4.0.0 showed Material's and Cupertino's. The
  menu's words are ui_core's, in the app's language.
- **`MinimalTheme` no longer installs a Material `Theme`.** Material widgets of your own under it wear Material's
  default colours and font, and a `MaterialPageRoute` moves Material's way; give your `ThemeData` Minimal's colours and
  a `PageTransitionsTheme(builders: minimalPageTransitions)` if you want them.
- **Deprecated, going in 5.0:** `minimalMissingWords`. `MinimalApp` and `MinimalTheme` still install Material's
  and Cupertino's words; 5.0 stops, and an app with Material or Cupertino widgets adds flutter_localizations'
  delegates itself.
- `MinimalThemeData.from` keeps the last 16 themes it built instead of every one ever asked for, so a colour picker
  driving it no longer grows memory.
- The reorder grip, the date picker's keyboard day, the rating and the charts show their focus ring as every other
  part does (ui_core's `RawFocusShown`): after a key, not after a click.
- `MinimalPageRoute` plays Minimal's own push without reading Material's page transitions theme.
- The API docs use plain Flutter words: background, text colour, surface, overlay, minimum tap target, border.

## 4.0.0

Minimal on ui_core alone: pictures from an `ImageProvider`, every public name with the look's prefix, and nothing
of the preview, the shell or the component checklist in the package.

An app needs no `await minimalLoadFonts()` before `runApp`: Flutter registers the package's fonts as the app starts,
on the web before the first frame. The function stays for widget tests, which draw text in a test font until they
load them.

### Moving from 2.x

Run `dart fix --apply` first: it makes the renames below. Then:

- **On ui_core 3, and on it alone.** minimal_ui moves to ui_core 3.1 and depends on `ui_core` alone. Nothing minimal_ui draws or does changes. Take `minimal_ui: ^4.0.0`, and `ui_core: ^3.1.0` if your app names ui_core itself. There is no minimal_ui 3.0.0: this release skips it to keep the family's looks on one major.
- **`minimal_host.dart` is gone.** The three ui_core names it carried, `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets`, come from `package:ui_core/ui_core.dart` (add `ui_core` to your dependencies) or `package:minimal_ui/minimal_parts.dart`. `MinimalChromeMetrics`, `MinimalHitTarget`, `MinimalRouteChrome`, `MinimalShellInsets`, `MinimalGround` and `MinimalGroundScope` keep their names and come from `package:minimal_ui/minimal_ui.dart`: drop the host library's import. Nothing else it carried has a replacement. `minimal_parts.dart` no longer exports the host library or the component checklist, which have no replacement either, nor have ui_core's own `host.dart` and `inventory.dart`, which ui_core 3 dropped. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.
- **`MinimalPresentation` and `MinimalPreview` are gone.** The preview has no replacement.

- **Pictures from an `ImageProvider`.** `MinimalMedia.photo(image)` and `MinimalAvatar(photo:)` show a photograph, Minimal's placeholder (or the initials) standing while it loads and if it fails. The media slots belonged to the preview host and leave the package: `MinimalMedia.media`, `MinimalAvatar(media:)`, `MinimalMediaImage`, `MinimalMediaSource` and `MinimalMediaReference` are gone; give a part an `AssetImage` or a `NetworkImage` instead.

## 2.1.0

- Drive the carousel from your own pager.

## 2.0.1

- A slider's cursor follows its state; drags hold their cursor (ui_core 2.0.3).

## 2.0.0

- A style on every part; the theme's knobs; words and glyphs are widgets; a field's box is its `style`; lists build
  widgets; the typeface is two `RawTypeface`s; sizes a style can set; an app's colours are drawn as given; presets to
  copy; no limits on the corners; `MinimalApp`, on WidgetsApp, as CupertinoApp is; one palette, and yours.

## 0.10.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0; the main library carries Flutter's widgets;
  `minimal_host.dart` and `minimal_parts.dart` follow semantic versioning; a control in a labelled `MinimalFormField`
  is heard once.

## 0.9.1

- Glyphs on the first frame; the host.

## 0.9.0

- Requires ui_core 0.8.7; corners on the theme; a part's own corners; deprecated `MinimalThemeData(shapes:)` and
  `copyWith(shapes:)`.

## 0.8.0

- Requires ui_core 0.8.3; text size; tabs with panels; any control in a form; `MinimalRadioOption.secondary` shows a
  widget after the label, as `RadioListTile.secondary` does (a palette's swatches); the example is Shelf, one app to
  copy (`example/lib/main.dart`); messages under fields; the bar's keylines; tags and select rows.

## 0.7.0

- Requires ui_core 0.7.1; deprecated `MinimalLayout.minHitTarget`, `MinimalLayout.pointerHitTarget` and
  `MinimalChromeMetrics.sheetBar`; small reading marks meet contrast; page info and spoken positions use ui_core's
  `positionLabel` (Arabic: "٦ من ١٢"); `MinimalTypeface.fallback` names fallback font families for every text style.

## 0.6.0

- Requires ui_core 0.6.0, whose `Design*` names are `Raw*` now (`RawTapTargets`, `RawInventoryEntry`,
  `RawModalDialogRoute` and the rest); a calendar writes its days in the app's digits (`RawCalendarDayDetails.label`).

## 0.5.0

- Needs ui_core 0.5.1; field words take `InputDecoration`'s names; `MinimalComposerStyle` is
  `MinimalComposerVariant`, and `MinimalTextTheme.of` is `MinimalTextTheme.from`; `MinimalThemeData.lerp` is static,
  `MinimalThemeData.lerp(a, b, t)`, as `ThemeData.lerp` is.

## 0.4.1

- Stands on ui_core 0.4.1; a `MinimalIconButton` without `onPressed` dims as `MinimalButton` does; `MinimalBarChart`
  takes `format` for the value a screen reader hears; a `MinimalSparkline` of zeros lies along its foot;
  `MinimalDensity.copyWith` replaces either step, as `VisualDensity.copyWith` does.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before; `MinimalSelectionGroup` is a radio group too; radios
  that draw their own rows group in Flutter's `RadioGroup`.

## 0.3.5

- `MinimalRadioGroup` takes its keys from ui_core's `DesignRadioGroup`, over Flutter's `RadioGroup`, and answers
  them as before; stands on ui_core 0.3.4.

## 0.3.4

- A time's figures and a calendar's days are in the reader's digits.

## 0.3.3

- `MinimalLocalizations.delegate` loads Minimal's words for every locale; `MinimalRadioGroup` works from the
  keyboard as Flutter's `RadioGroup` does.

## 0.3.2

- At large text sizes a date picker's value grows with the text.

## 0.3.1

- A focused field shows focus by its own edge; menu highlights fill the entire touch row and follow custom menu
  corners; snack-bar actions and banner close buttons sit evenly inside the message outline; keyboard focus outlines
  the reorder grip; escape dismisses an empty command palette on the first press.

## 0.3.0

- Built on ui_core 0.3.0; `MinimalMenuItem.shortcut` and `MinimalMenuEntry.shortcut` are a
  `MenuSerializableShortcut`, no longer a `String`; `MinimalSheet.pageRoute` and the action sheet build ui_core's
  `DesignBottomSheetRoute`, no longer Flutter's `ModalBottomSheetRoute`; a dialog opens with focus on its safe answer.

## 0.2.1

- Built on ui_core 0.2.1; reduce Motion now includes iOS's; a heatmap's label said "1 of 1 days kept", and in
  English whatever the app's language; an avatar group's "Ana, Ben and 3 more" was English in every language; from
  ui_core 0.2.1; the tests come in three tiers.

## 0.2.0

- Built on ui_core 0.2.0; fields, sheets and menus no longer crash in apps set to a language other than English;
  page routes move Minimal's way under `MinimalTheme` alone, on every platform; an open list shows its choice at a
  glance, as Minimal shows every choice; a combobox's and a multi-select's list keys are ui_core's.

## 0.1.0

- First release of Minimal as a package; the theme; the knobs; the parts; behaviour from ui_core; every size of
  screen; states at idle size; text entry built one way; sign-in buttons; the host library; Geist and Geist Mono
  bundled (SIL OFL 1.1), loaded by `minimalLoadFonts()`.
