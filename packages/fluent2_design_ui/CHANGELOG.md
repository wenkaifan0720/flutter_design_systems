## 2.2.0

- **Drive the carousel from your own pager.** `Fluent2CarouselView.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page (leave `initialItem` at 0 with one), and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.
- **A swiped row opens as Fluent's does.** `Fluent2SwipeActions` settles a slow swipe open past 40% of its panes' width, Fluent's threshold (ui_core 2.1.0's `RawSwipeActions.openFraction`); before, past half. A fling still settles the way it was flung.

## 2.1.0

- **Fluent's own ground by default.** The web page stands on Fluent's untinted neutral layer, `neutralBackground3` by day and `neutralBackground2` by night, as Fluent React's apps do, and every part draws Fluent's own tokens on it: a well `neutralBackground3` and its hover and pressed steps, a filled-darker field `neutralBackground3`, a disabled fill `neutralBackgroundDisabled`, a rail (a slider's, a progress bar's, a rating's empty stars) `neutralBackground6`, a brand tint `brandBackground2` and its steps, an informative badge `neutralBackground5`. 2.0 tinted the ground with the brand's palest shade and drew those parts as steps of ink over it. That tint is now an option, off by default: `tintedGround: true` on `Fluent2ThemeData`, `Fluent2ThemeData.from` and `copyWith` brings back 2.0's ground and its steps. The Windows flavour keeps Mica's ground either way.
- **Fluent's danger ink by night.** `statusDangerForeground1` in the dark themes is cranberry tint30, #DC626D, in every preset and every theme `Fluent2ThemeData.from` builds, as `@fluentui/tokens` sets it. 2.0 drew tint40, #EEACB2, the token Fluent sets for `statusDangerForeground3` alone.
- **A check box, a radio and a switch lay out as Fluent React's.** The indicator stands 8 in from the control's start (its margin), the words 4 past it, and with the label first the words start 8 in. The keyboard's focus ring wraps the whole control, indicator and words. 2.0 hung the indicator into its margin so it stood on the keyline.
- **A row of tabs keeps its first tab's inset.** The first tab's words stand its padding in from the row's start (6 small, 10 otherwise, and the words' 2), its indicator under them, as Fluent React lays them out. 2.0 hung the first tab into the margin so its words started on the keyline.
- **A chosen option and a checked menu item wear Fluent's check alone.** On the web flavour a selected option in a select, combobox, dropdown or multi-select list keeps its row clear and draws its check in `neutralForeground1`; a checked menu item draws its check in `neutralForeground2` and its steps, as Fluent React does. 2.0 laid a brand pill under the chosen row. The Windows flavour keeps WinUI's accent pill.
- **Fluent's sizes under a finger; the floor is yours.** Under a finger every control keeps Fluent's own size, a medium button 32 tall, a menu row 32, a check box's box 16 in its 8 of room, as Fluent React does on a phone. 2.0 grew each face and row a finger reaches to 40. `Fluent2Host` declares Fluent's floor, 24 by 24 for a finger and a pointer (`Fluent2Layout.tapTargets`, WCAG 2.2's target size minimum), and every target is at least that. Raise it for the whole app with the theme's `tapTargets` or for one subtree with a `RawTapTargetScope`: the faces, rows and targets a finger reaches grow to it (`Fluent2Layout.touchFace` and `Fluent2Layout.rowOf` give your own parts the same rule). `Fluent2ButtonLook.touchFloor` now defaults to 24. The README's Tap targets shows both.
- **An accordion's header is Fluent's 44 tall** (32 small), as Fluent React's; 2.0 drew 40.
- The notices name `@fluentui/tokens` 1.0.0-alpha.25 and the `@fluentui/react-*` packages `@fluentui/react-components` 9.75.3 takes. No value Fluent 2 draws changed between them.

### Moving from 2.0

Every change above is a default; nothing was removed. To keep 2.0's brand-tinted ground, set `tintedGround: true` on your theme. To keep 2.0's 40 by 40 floor under a finger, raise it on your theme:

```dart
Fluent2ThemeData.lapis().copyWith(
  tintedGround: true,
  tapTargets: Fluent2Layout.tapTargets.copyWith(touch: const Size.square(40)),
)
```

## 2.0.1

- **A slider's cursor follows its state.** `Fluent2Slider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. Its thumb showed the click cursor. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.0.0

- **2.0: make Fluent 2 yours.** Every value Fluent 2 draws is open, and a widget goes wherever words and glyphs did.
  An app that sets nothing draws exactly as on 1.0.
- **The look's signature, as options on the theme.** `Fluent2ThemeData` has a public constructor with every field,
  and `copyWith`, `lerp` and equality cover them all: `flavor`; `shapeScheme` with any corners in any
  `RawCornerStyle` (round, continuous, bevel, notch); `strokes` (`Fluent2Strokes`); `shadows` and
  `brandShadows` (`Fluent2Shadows.of(ambient, key)` builds Fluent's six elevations from two colours, and the new
  `Fluent2Shadows.flat` draws none); `typeRamp` (`Fluent2TypeRamp.from(face, scale:, titles:)`), `typeface` and
  `monoTypeface`; `spacing` (`Fluent2SpacingRamp.standard.scaled(f)`); `iconFill` (`Fluent2IconFill`);
  `motion` (`Fluent2MotionTokens.none` stills every ease); `acrylic` and `solidAcrylic`; `tapTargets`. A theme,
  its shadows, ramp and component themes lerp to their ends exactly at 0 and 1.
- **A theme slot and a style for every part.** `Fluent2ThemeData.components` (`Fluent2ComponentThemes`) holds a
  `Fluent2Style` for each part, and each part takes `style:`; a value resolves per state and falls through to the
  next layer when null.
- **Words and glyphs as widgets.** Every label, title and message takes a widget: a `Text` is drawn in Fluent's type
  on its face's middle and names its part to a screen reader; any other widget is laid out as given in the part's text
  style and icon colour. Every glyph takes a widget, `Fluent2Icon(Fluent2Icons.add)` or one of your own. A button's
  words are its `child`. Fields add `label:`, `helper:`, `hint:` and `validation:` widgets beside `labelText:`,
  `helperText:`, `hintText:` and `validationMessage:` (`Fluent2FormField`, `Fluent2TextFormField`,
  `Fluent2TextField`, `Fluent2PasswordField`, `Fluent2TextArea`, `Fluent2SearchBox`, `Fluent2SearchEntry`,
  `Fluent2InputGroup`, `Fluent2Composer`, `Fluent2MultiSelect`, `Fluent2Combobox`, `Fluent2DatePicker`). An item
  a list searches or types ahead through keeps its words and takes a widget beside them: `labelWidget` on a segment,
  a tab, an option and a segment bar's part, `titleWidget` on an accordion item and a timeline entry.
- **Nothing is held to a band.** A corner is drawn as given: 1.x held each to a band where it still read as Fluent.
  The look's laws live in its defaults and in the presets.
- **Every part reads its style's sizes, shapes and edge**, as Material's `ButtonStyle` does: `fixedSize`,
  `minimumSize` and `maximumSize` size its box; `shape`, `borderRadius` and `corners` its outline, an inner face (a
  switch's thumb, a radio's dot, a segment's plate) kept concentric inside; `side`, `depth` and `shadows` its edge;
  `padding`, `textStyle` and `iconSize` what stands inside. A control keeps the platform's tap target whatever its
  size, and `tapTargetSize` raises it (`Fluent2ButtonLook.tapArea`). Each part's `style` doc ends with the slots it
  reads; an avatar's `padding` and a slider's `textStyle` don't apply. `Fluent2MenuRowFace` takes a `textStyle`.
- **A state keeps its colour on your side.** An invalid field and a disabled button, check box, radio, switch, tag,
  tab or segmented strip keep their own colour on a plain `side` (or `edge`), drawn at that side's width and shape;
  a `WidgetStateProperty` that names the state gives it yours.
- **Five presets as code**, each leaning on different options: Desktop, Brand portal, Data desk, Editorial and Square,
  in the README's Make it yours and in the example's `lib/presets/fluent2_presets.dart`.
- On the desktop flavour an icon button is square at its height, its glyph inside it. 1.x gave it WinUI's content
  width, nothing for a glyph alone, so the glyph spilled over its neighbours.

### Moving from 1.x

Most of these change a type, so the analyzer names every line to change. `dart fix --apply` moves a button's label
to its child (`Fluent2Button('Save', ...)` becomes `Fluent2Button(..., child: Text('Save'))`, and so on for
`Fluent2ToggleButton`, `Fluent2CompoundButton`, `Fluent2MenuButton` and `Fluent2SplitButton`) and still makes the
earlier releases' renames, but for 0.5.0's `label`, `helper` and `hint` to `labelText`, `helperText` and
`hintText` on the fields: those names are now the widget slots.

- **Strings to widgets.** Wrap the words in `Text` (a nullable string `s == null ? null : Text(s)`):
  - `title:` on `Fluent2Menu`, `Fluent2TeachingPopover`, `Fluent2Dialog`, `Fluent2FormSection`, `Fluent2ListItem`,
    `Fluent2ListGroup`, `Fluent2SectionHeader`, `Fluent2ListSection`, `Fluent2MessageBar`, `Fluent2DescriptionList`,
    `Fluent2BottomSheet`, `Fluent2ActionSheet`, `Fluent2SheetHead`, `Fluent2Sheet`, `Fluent2ErrorState`,
    `Fluent2StatusView`, `Fluent2EmptyState`, `Fluent2Toast`, `Fluent2AppBar`;
  - `message:` on `Fluent2Dialog`, `Fluent2ActionSheet`, `Fluent2LoadingState`, `Fluent2ErrorState`,
    `Fluent2StatusView`, `Fluent2Toast`; `body:` on `Fluent2TeachingPopover`, `Fluent2TimelineEntry`,
    `Fluent2MessageBar`, `Fluent2EmptyState`; `subtitle:` on `Fluent2ListItem`;
  - `label:` on `Fluent2LabelBadge`, `Fluent2FloatingActionButton`, `Fluent2ProgressBar`, `Fluent2Tag`,
    `Fluent2InteractionTag`, `Fluent2Checkbox`, `Fluent2Divider`, `Fluent2FileUpload`, `Fluent2Spinner`,
    `Fluent2Radio`, `Fluent2RadioGroup`, `Fluent2Stat`, `Fluent2Switch`, `Fluent2Back`;
  - the positional words of `Fluent2Label`, `Fluent2InfoLabel`, `Fluent2Link`; `secondary:` on `Fluent2Persona`,
    `Fluent2CompoundButton`, `Fluent2Tag`, `Fluent2InteractionTag`, `tertiary:` on `Fluent2Persona`;
  - `aside:` and `footer:` on `Fluent2ListGroup`, `Fluent2SectionHeader` and `Fluent2ListSection`;
    `description:` and `footnote:` on `Fluent2FormSection`; `header:` and `description:` on `Fluent2CardHeader`;
    `caption:` on `Fluent2AppBar`; `value:`, `unit:` and `caption:` on `Fluent2Stat`; `value:` on
    `Fluent2ListItem`; `brand:` on `Fluent2NavigationDrawer`; `phase:` on `Fluent2StepProgress`; `hint:` on
    `Fluent2ProgressBar` and `Fluent2FileUpload`; `info:` on `Fluent2InfoLabel` and `Fluent2FormField`;
    `summary:` and `detail:` on `Fluent2BottomActionBar`; `time:` on `Fluent2TimelineEntry`; `prefix:` and
    `suffix:` on `Fluent2InputGroup`;
  - action words: `primaryLabel:` and `secondaryLabel:` on `Fluent2BottomActionBar` and `Fluent2TeachingPopover`,
    `actionLabel:` on `Fluent2Toast`, `Fluent2StatusView` and `Fluent2EmptyState`, `retryLabel:` on
    `Fluent2ErrorState`, `cancelLabel:` on `Fluent2ActionSheet`, `browseLabel:` on `Fluent2FileUpload`;
  - `Fluent2TabList(tabs:)` is a `List<Widget>`.
  - `showFluent2Toast`, `showFluent2ActionSheet` and `Fluent2TeachingPopover.show` keep their string words.
  - Code that read a label back as a string reads the widget: `(row.title as Text).data`.
- **Glyphs to widgets.** Wrap a glyph in `Fluent2Icon`: `icon: Fluent2Icons.add` becomes
  `icon: Fluent2Icon(Fluent2Icons.add)`, and so on for `selectedIcon:`, `checkedIcon:`, `openIcon:`, `filled:`
  (`Fluent2IconButton`), `prefixIcon:` and `suffixIcon:` (the text fields), `primaryIcon:`
  (`Fluent2BottomActionBar`) and `actionIcon:` (`Fluent2EmptyState`).
- **The bands are gone.** `Fluent2ThemeData.shapeLimits`, `fluent2HeldCorners`, `fluent2HeldRadii`,
  `Fluent2ButtonLook.heldCorners` and `Fluent2CornerReading.heldCorners` are removed with the bands they held; a
  copied part reads its corners as given.
- **A button's room reads its direction.** `Fluent2ButtonLook.padding(states, fallback, direction)` takes the
  `TextDirection` a style's directional padding is read for: pass `Directionality.of(context)`.

## 1.0.0

- **1.0.** Fluent 2's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. It
  needs ui_core 1.0.0 (and ui_core_test 1.0.0 in tests), the first stable ui_core, whose API is 0.9.0's.
- **The app.** `Fluent2App` (and `Fluent2App.router`) is a Fluent 2 app, as `CupertinoApp` is Cupertino's: a
  `WidgetsApp` with `Fluent2Host` over its navigator, its routes pushed on the new public `Fluent2PageRoute`
  (Fluent's push, iOS's swipe back), a hero controller, ui_core's words and Fluent's after the app's, and the words a
  text field's copy and paste menu reads in any language. It takes `CupertinoApp`'s parameters and the host's:
  `light`, `dark`, `brightness`, `density`, `flavor` and `customize`. The README, the example, the vendored
  template and the gallery run on it and import no Material; an app on `MaterialApp` keeps working with
  `Fluent2Host` in its `builder:`.
- **One scroll bar, Fluent's.** `Fluent2Host` installs `Fluent2ScrollBehavior`: on a desktop a scroll view the app
  builds itself shows Fluent's thin bar (6 wide in the accessible stroke, round ends, as `Fluent2ScrollArea` draws
  its thumb), never Material's or Flutter's grey one, under `Fluent2App` or a `MaterialApp`. A `Fluent2ScrollArea`
  shows its own bar alone: the app's scroll behaviour, Fluent's or Material's, draws none over it.
- A menu taller than the window scrolls in the room it opens in, the keys bringing the row they reach into view. Its
  rows ran off the window's foot.
- A `Fluent2Scaffold` whose `body` scrolls itself (a `ListView`, a `Fluent2ScrollArea`) asserts `scroll: false`,
  with the reason, where Flutter threw that a viewport had no height. The `scroll` doc says when to turn it off.
- `Fluent2ThemeData.from` gives a brand without a hue (a grey) words and links that read stronger than the quieter
  neutral words around them, so a chosen page still stands out by weight; a quiet part's glyph under the pointer
  (an outline tag's) holds 3:1 on the subtle hover and pressed fills.
- **A palette swatch.** `Fluent2PaletteSwatch(palette)` draws an app's `RawNamedPalette` beside its name in a settings choice: Fluent's colour swatch, a tile of the palette's ground at
  the control corner with its brand colour as a disc on it, as they show by day or by night, edged in the theme's
  accessible stroke (`edge`, the stroke round the radio beside it), so it keeps its edge on every ground (3:1 or more
  on the page, the cards and a selected row, in each palette by day and by night). It takes an icon's size where it
  stands (20 by default), goes in a `Fluent2Radio`'s `secondary`, and a screen reader hears the name beside it. The
  example's settings and the gallery's Foundations page use it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do: a field's `textInputAction` no longer needs a services import. A file that
  imported services for these alone may drop that import (`dart fix --apply` does: `unnecessary_import`).
- **A one-choice set reads as one.** A `Fluent2SegmentedButton`'s segments and a one-choice `Fluent2TagGroup`'s tags
  are read as radios, the chosen one checked, in a mutually exclusive group, as ui_core's `RawSegmentedButton` reads a
  one-choice set. They were buttons, selected or not, which a browser reads as the current item. A `multiple` tag
  group's tags and a toolbar's toggles read as before.
- A field in error keeps Fluent's danger stroke while it holds the focus, the brand underline growing over its bottom.
  The field a failed submit sends the focus to had shown its error only in the message under it until the focus left.
- At `Fluent2Density.compact` a text field's words start where a select's and a date field's do. The density took 4
  off the select's and the date field's start room but not the text field's, so a form's column of fields stood out of
  line by 4. A text field's room at a side with no slot now stands in its frame's padding, as theirs does: at the
  standard density nothing moves.
- A `Fluent2Select` with a value chosen is read by its name and its value ("Status, To read"), no longer with its
  prompt between them ("Status, Select an option, To read"). An empty select is still named by its prompt.
- By night Fluent 2's neutral well stands a step lighter than its ground, a raised grey strip as Windows 11 fills its
  controls, where it stood a step darker and read as a hole in the page: a segmented control's track, filled tags,
  filled circular tabs and neutral icon tiles among the parts drawn on it. Under the pointer it lifts, and pressed it
  sinks back toward its ground. By day nothing changes.
- `showFluent2Dialog` takes `isAlert`, as `Fluent2Dialog.show` does, and the docs name it the way to raise a dialog;
  `Fluent2Dialog.confirm(context, title:, confirmLabel: 'Delete', danger: true)` is its short form for a delete.
- A `Fluent2Tree` label longer than its row wraps and the row grows to hold it, as Fluent UI's tree item does. It
  stopped at one line with an ellipsis, which at 200% text cut the words mid-word. A row's words keep 4 clear of its
  top and bottom and 8 of its end, where its focus ring is drawn, so a one-line row at 200% text stands 48 tall.
- The README says how the example stands the open book beside the list (a `LayoutBuilder` returning a `Row` from
  720 wide; Fluent 2 has no list-and-detail widget) and which type a pane's `header` takes (`subtitle2`).
- **Breaking:** `Fluent2Form.onSubmit` is `onSubmitted`, the name `RawForm`, the text fields and Flutter's take.
- **Breaking:** five helpers the parts are built from leave the main library for the parts library
  (`fluent2_design_parts.dart`), where a copied component finds them: `fluent2ButtonThemeOf`, `fluent2OwnWidth`,
  `fluent2FlyoutFace`, `fluent2ProgressFill` and `fluent2ProgressTrack`.
- **Breaking:** `Fluent2Format` leaves the package. Its formats (`date`, `longDate`, `time`, `timeRange`, `day`,
  `ago`, `duration`, `bytes`, `count`, `plural`, `money` and the rest) wrote US English words and Western digits only,
  which a 1.0 that reads in 30 languages cannot offer an app, and no part of Fluent 2 printed through them. The
  example writes its dates through `RawWidgetsLocalizations.formatMediumDate`, and the gallery's Foundations page no
  longer lists the formats.
- **Breaking:** the other English-only formats leave too: `Fluent2Counter.grouped` (a counter now groups its figure
  through `RawWidgetsLocalizations.formatDecimal`, "1,284" in English, "1.284" in German) and
  `Fluent2DateBlock.spoken`, `weekdayOf` and `monthOf` (the block already said the app's words).
- **Breaking:** `Fluent2TaskStatus.spoken` and `Fluent2Presence.spoken` leave the enums: the words are
  `Fluent2Localizations`' new getters, one a status or a presence (`taskNotStarted`, `taskInProgress`, `taskDone`,
  `taskAtRisk`, `taskBlocked`, `taskCancelled`; `presenceAvailable`, `presenceAway`, `presenceBusy`,
  `presenceDoNotDisturb`, `presenceOffline`, `presenceOutOfOffice`, `presenceBlocked`, `presenceUnknown`), so a status
  glyph and a presence badge read in the app's language. `Fluent2Localizations` also gains `hasEvents` (a week strip's day with events, to a
  screen reader), which was English in the part. A subclass of `Fluent2LocalizationsEn` inherits the English; a class
  that implements `Fluent2Localizations` adds them.
- **Breaking: one palette in the package.** The package ships Fluent 2's own theme, `Fluent2ThemeData.lapis(brightness,
  [flavor])`, and the way to build another, `Fluent2ThemeData.from(brand:)`. The five other presets leave the
  package: `Fluent2ThemeData.iris`, `juniper`, `pumpkin`, `berry` and `flint`, the `palettes` list,
  `Fluent2ThemeData.preset` and `Fluent2Theme.preset`, and `Fluent2Host.palette`. The docs site keeps all six as
  code to copy, each a `Fluent2ThemeData.from` call; `Fluent2PaletteSwatch` and `RawNamedPalette` stay.
- **Breaking:** the members deprecated in 0.9.0 go, as that release said: `Fluent2Radius.small`, `medium`, `large`,
  `xLarge` and `x2Large`, and `Fluent2ChromeMetrics.layerRadius` and `sheetRadius`. `Fluent2Radius.none` and
  `circular` stay.
- **Breaking:** `Fluent2Gap` goes: a look ships no layout widgets of its own, and it was a `SizedBox` as tall as
  it was wide.
- **Breaking:** the main library no longer re-exports ui_core's inventory types (`RawInventory`, `RawInventoryEntry`,
  `RawInventoryRow`), which only a tool that lists the parts reads; `package:ui_core/inventory.dart` has them. And
  four helpers the parts draw with leave it for the parts library: `fluent2CornerOf`, `fluent2Rim`,
  `fluent2Initials` and `Fluent2MenuRowFace`.
- A toast stays 4 seconds, 10 with its action (was 3 and 6), long enough to read and to reach the action.
- Under `Fluent2Flavor.windows` a card themed apart from its page (a `Fluent2Theme` of the other brightness round
  it) lays WinUI's card fill over its own theme's ground. The fill is translucent, so a dark card on a light page
  showed the page through it under its white words (1.1:1), and a light card at night went grey.
- **Breaking (parts library):** the helpers the parts draw with are the parts library's files, as a copied part
  needs them: `sharedLight` and `sharedDark`, Fluent's shared palette, are `fluent2SharedLight` and
  `fluent2SharedDark`.

### Moving from 0.11

1. Raise the constraint to `fluent2_design_ui: ^1.0.0` (and `ui_core: ^1.0.0` where the app names
   ui_core itself) and run `dart fix --apply`. It renames `Fluent2Form`'s
   `onSubmit` to `onSubmitted`, where the form is built and where it is read.
2. A file that calls `fluent2ButtonThemeOf`, `fluent2OwnWidth`, `fluent2FlyoutFace`, `fluent2ProgressFill` or
   `fluent2ProgressTrack` imports `package:fluent2_design_ui/fluent2_design_parts.dart` (it carries the main library
   too). `dart fix` cannot move an import; `dart analyze` names each call.
3. Code that called `Fluent2Format` formats through `RawWidgetsLocalizations.of(context)`: `formatMediumDate(day)`
   for "Nov 9, 2026", `formatShortMonthDay`, `formatFullDate`, `formatMonthYear`, `formatShortWeekday`,
   `formatTimeOfDay`, `formatDecimal` and `formatPercent`; or keeps a copy of the English formats in its own code. The
   same goes for `Fluent2Counter.grouped` (`formatDecimal(value.round())`) and `Fluent2DateBlock.spoken`
   (`formatFullDate`).
4. Code that read `status.spoken` or `presence.spoken` reads the matching getter of
   `Fluent2Localizations.of(context)`: `taskDone` for `Fluent2TaskStatus.done.spoken`, `presenceAway` for
   `Fluent2Presence.away.spoken`.
5. An app on one of the five palettes copies its `Fluent2ThemeData.from` call from the docs site
   (wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/) and gives the two themes to
   `Fluent2App(light:, dark:)` or `Fluent2Host(light:, dark:)` where it gave `palette:`. `Fluent2ThemeData.preset('lapis',
   brightness)` is `Fluent2ThemeData.lapis(brightness)` (`flavor:` is its second argument), and a palette picker
   keeps its own list of `RawNamedPalette`s, as the example's settings do.
6. A corner read from `Fluent2Radius.small` to `x2Large` reads the theme's (`Fluent2Theme.of(context).radiusSmall`
   to `radius2XLarge`); `layerRadius` and `sheetRadius` read `radiusXLarge`.
7. `Fluent2Gap(size)` is `SizedBox.square(dimension: size)`, or `SizedBox(height: size)` in a column; a `Column`'s or
   `Row`'s `spacing:` spaces all its children at once.
8. A file that read the inventory types imports `package:ui_core/inventory.dart`; one that calls `fluent2CornerOf`,
   `fluent2Rim`, `fluent2Initials` or `Fluent2MenuRowFace` imports `fluent2_design_parts.dart`. `sharedLight` and
   `sharedDark` are `fluent2SharedLight` and `fluent2SharedDark` (`dart fix --apply` renames them).
9. To drop Material, replace `MaterialApp(builder: (context, child) => Fluent2Host(...))` with
   `Fluent2App(...)`, its `theme: ThemeData(...)` with nothing (the app pushes Fluent's pages itself), and
   `MaterialPageRoute` with `Fluent2PageRoute`. Nothing forces the move: `Fluent2Host` under a `MaterialApp`
   keeps working.

## 0.11.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0.
- **One import draws an app.** The main library re-exports `package:flutter/widgets.dart`, as material_ui and
  cupertino_ui do: `Widget`, `StatelessWidget`, `SizedBox` and the rest of Flutter's widgets layer come with
  `package:fluent2_design_ui/fluent2_design_ui.dart`. A file that imports both may drop its widgets import
  (`dart fix --apply` does: `unnecessary_import`).
- **The host and parts libraries follow semver** with the main library, as ui_core's `host.dart` and
  `inventory.dart` do from 0.9.0: `fluent2_design_host.dart` and `fluent2_design_parts.dart` no longer say they
  may change in any version. Until 1.0.0 a minor release may break any of the three, and says how to move. Both export
  what they did in 0.10.0.
- **Breaking:** the behaviours Fluent 2 passes on from ui_core take their 0.9.0 names: `RawRadioGroupTraversal`
  (was `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (`RawTooltipFocusFix`), `RawTapTargetPadding`
  (`TapTargetPadding`), and in the host library `RawRoutePresentation` and `RawRoutePresentationScope`
  (`RoutePresentation`, `RoutePresentationScope`), which the main library now carries too. `RawForm.onSubmit` is
  `onSubmitted` and `RawFocusShown.focused` is `onFocusChange`; `Fluent2Form.onSubmit` keeps its name. ui_core
  0.9.0's CHANGELOG lists its other changes.
- A select or a date picker in a labelled `Fluent2FormField` is heard once: one whose `semanticLabel` says the
  field's label is no longer read as "Format, Format". A required one still says it is required.

### Moving from 0.10

1. Raise the constraint to `fluent2_design_ui: ^0.11.0` and run `dart fix --apply`. It renames the five classes,
   `onSubmit` and `focused` above in every file that imports Fluent 2's main, parts or host library, and drops an
   import the main library now covers. It leaves a name in a `show` or `hide` list, in a `const` creation or an
   `is` test, in Markdown and in comments: rename those by hand, where `dart analyze` names each.
2. Code that builds on ui_core's own parts takes ui_core 0.9.0's hand edits (its CHANGELOG, "Moving from 0.8"): a
   split button's `buttonBuilder` and a scroll area's `frameBuilder` read their details and states, a tree
   controller's `setExpanded` is `expand` and `collapse`, a chart table names its `xHeader`.

## 0.10.0

- **A Windows 11 flavour**: `Fluent2Flavor.windows` draws WinUI 3's Fluent in place of the web's: `Fluent2Host(flavor: Fluent2Flavor.windows)`, `Fluent2ThemeData.preset(id, brightness, flavor:)`, `copyWith(flavor:)` and `Fluent2ThemeData.from(flavor:)`; `Fluent2Flavor.adaptivePlatformFlavor` picks it on Windows. The web flavour stays the default and draws as 0.9.1 did. On Windows: Mica's fallback ground (a clear ground lets a window plugin's Mica show), layers and cards on WinUI's fills in its card stroke, Segoe UI Variable by name (`Fluent2Typeface.windows`, Selawik behind it), controls 32 tall in WinUI's elevation strokes, corners 4 in the page and 8 over it (`Fluent2ThemeData.windowsShapeScheme`), menus and flyouts on acrylic (rows clear at rest, the glyph column kept), a chosen list row with ListView's accent pill at its start, WinUI's toggle switch, check box, radio button, slider, text box, accent button, navigation pane pill, InfoBar, TeachingTip and content dialog, at WinUI's durations (83, 167 and 250 ms). A theme's own typeface, corners, density and styles still apply on top.
- **Docs**: `shapeLimits` and the README no longer say Windows 11 rounds a control 8: it rounds a control 4 and what floats over the page 8. The README names the microsoft-ui-xaml MIT notice; its text is in `THIRD_PARTY_NOTICES/`.

## 0.9.1

- Requires ui_core 0.8.7 (a phone's tab bar stays while a popup is open, and a sheet stands on it; the calendars write English dates month first).
- **A part's own corners**: a part's `style` takes `corners` (ui_core's `RawCorners`), a step per corner, start and end as the part reads; `Fluent2ThemeData.shapeLimits` lets every corner go its own way (`RawCornerFreedom.perCorner`), as Fluent sets its radius tokens corner by corner. Each step is drawn in the theme's radius and held to its band. A button, a card, a tag, a badge, a check box, a radio, a switch, an avatar, a field, a segmented button, a menu, a tooltip, a toast, a dialog and a sheet take it; a split button, an interaction tag and a segmented button take it on their outer corners and keep their joins; the focus ring, the press and the clip follow, and a change of state eases. A style's `shape` wins over its `corners`. The gallery's Foundations page shows a card with its top corners a step rounder over a square foot, and a capsule button: the top pair one step, the bottom pair another, the same side to side.
- **Corners held at every way in**: `Fluent2ThemeData.from(shapeScheme:)` holds the corners to `shapeLimits` as `copyWith` does; a blend between two themes is not held again.
- **The host** takes `density:`, the density of both appearances at every window width (`Fluent2Host(palette: palette, density: Fluent2Density.compact, child: child!)`), and `customize:`, which changes both appearances' themes further as built from the palette (their corners, their typeface), so a palette picker keeps the change.
- **A page's acts on a desk**: on a wide window a `Fluent2Scaffold.footer`'s acts stand in the page's column, not at the window's far corner: under a form (a `Fluent2FormSection` body, or a column of sections) they end where the form's 560 measure ends, under another page where the content column's 1120 ends. At 1440 a form's Save stood at 1416, 832 past the form's end at 584. The band and its hairline still span the window; a phone's footer is unchanged.
- **A control's name heard once**: a `Fluent2Tooltip` whose message repeats its `Fluent2IconButton`'s `semanticLabel` leaves the message out of the semantics, so the top bar's Back is heard "Back", as Material's `IconButton` says it; a screen reader heard "Back, Back". A message that adds words is still the control's tooltip; `Fluent2Tooltip(excludeFromSemantics: true)` leaves out any, as Material's `Tooltip` does.
- **Localizations**: the README's snippet registers all three delegates (`RawWidgetsLocalizations.delegate`, `Fluent2Localizations.delegate`, `...GlobalMaterialLocalizations.delegates`) and says that on material_ui an app needs no `flutter_localizations` dependency; the example registers the same, and its pubspec lists no `flutter_localizations`.
- **Forms**: `Fluent2TextFormField`'s doc says what `reset()` does with a controller (it restores the controller's text from the field's last build) and how to empty a form; the README shows clearing a form after a save, and when a field checks itself (`autovalidateMode`). The behaviour is unchanged.
- **Fonts**: a test holds `fluent2LoadFonts()` to every face the parts draw with, both icon faces with Selawik; it already loaded them.
- **Docs**: `Fluent2Density.comfortable` is Flutter's name, one step tighter than `standard`; a positive step is roomier. `Fluent2Scaffold.footer` and the README's forms say where a form's acts go on a place's first page, and name `Fluent2Form.reset`.

## 0.9.0

- Requires ui_core 0.8.4.
- **Corners on the theme**: `Fluent2ThemeData.shapeScheme` (ui_core's `RawShapeScheme`) holds Fluent's radius tokens, `borderRadiusSmall` to `borderRadius2XLarge` (2, 4, 6, 8 and 12 by default, so nothing moves at rest), held to `Fluent2ThemeData.shapeLimits`: round only, a control from 2 to 8, each step in its band; no stroke and no depth. Every part takes its corner from it (read as `radiusSmall` to `radius2XLarge`), and a change eases across with the theme. `Fluent2ThemeData.from` takes `shapeScheme` too.
- `Fluent2Pressable.radius`, `Fluent2PressFace.radius`, `Fluent2FocusRing.radius` and `Fluent2Flyout.radius` are nullable: null is the theme's `radiusMedium`. `Fluent2Avatar.squareRadius`, `Fluent2ButtonMetrics.radiusOf`, `Fluent2Card.radiusOf` and `Fluent2Badge.radiusOf` take the theme as an optional last argument. `fluent2PaintArrow` takes its `corner` from the caller (required; it was `Fluent2Radius.medium`), so a bubble's arrow keeps clear of the theme's corner.
- Deprecated `Fluent2Radius.small`, `.medium`, `.large`, `.xLarge` and `.x2Large`, `Fluent2ChromeMetrics.layerRadius` and `.sheetRadius`: read the theme's corner (`Fluent2Theme.of(context).radiusMedium`), which follows `shapeScheme`. They go in 0.10.0.

## 0.8.0

- Requires ui_core 0.8.3.
- **`Fluent2AppShell`**, the app's frame, on ui_core's `RawAdaptiveShell`: the places in a tab bar under 640 wide, the pane's rail under 1024, the navigation pane from there. With `.branches` each place keeps its own pages; a pushed page keeps the rail or pane beside it while a phone's tab bar steps away; choosing a place again returns to its first page. `Fluent2ShellAction` is its one act: a floating button on a phone's first page, the rail's head, the pane's button under its header. `Fluent2Host` is in the main library.
- **The host** mounts the toaster, so a toast stands above a tab bar with no setup. `Fluent2Host.darkData` is `dark`.
- **Palettes**: `Fluent2ThemeData.palettes`, the six as ui_core's `RawNamedPalette` (an `id` to store, a `label` to show, swatches by day and by night), replace the `presets` list of names; `Fluent2ThemeData.preset(id, brightness)` builds one and `Fluent2Host(palette:)` builds both appearances from one.
- **Removals**: `Fluent2ThemeData.clover` (deprecated in 0.7.0; `dart fix` names juniper) and `Fluent2ThemeData.contrast` (`dart fix` writes ui_core's `RawPalette.contrastRatio`).
- **Labels**: a label only a screen reader hears is `semanticLabel` on `Fluent2NavigationRail`, `Fluent2Pagination`, `Fluent2PageDots`, `Fluent2PasswordField`, `Fluent2InputGroup`, `Fluent2RangeSlider`, `Fluent2TimePicker`, `Fluent2WheelPicker`, `Fluent2Popover`, `Fluent2DataGrid`, `Fluent2CarouselView`, `Fluent2IconButton`, `Fluent2TableRow`, `Fluent2Table`, `Fluent2Menu`, `Fluent2Avatar`, `Fluent2Breadcrumb`, `Fluent2TagGroup`, `Fluent2Badge`, `Fluent2TabList`, `Fluent2Tree`, `Fluent2Select`, `Fluent2Combobox`, `Fluent2SpinButton`, `Fluent2IconTile`, `Fluent2Rating`, `Fluent2Card`, `Fluent2MultiSelect`, `Fluent2SegmentBar`, `Fluent2FieldButton`, `Fluent2TextField`, `Fluent2TextArea`, `Fluent2SearchBox`, `Fluent2Skeleton`, `Fluent2SegmentedButton`, `Fluent2Composer`, `Fluent2DatePicker`, `Fluent2Toolbar`, `Fluent2ToolbarGroup`, `Fluent2ToolbarToggleGroup`, `Fluent2CompletionCheck`, `Fluent2LineChart`, `Fluent2AreaChart`, `Fluent2PieChart`, `Fluent2Sparkline`, `Fluent2BarChart`, `Fluent2Slider`, `Fluent2Pressable`, `Fluent2Menu.show` and `showFluent2Menu`; a drawn label (a switch's, a checkbox's, a radio group's, a button's) stays `label`. `dart fix --apply` renames them.
- **Forms**: `Fluent2TextFormField` is a text field in a `Fluent2Form`, as `TextFormField` in a `Form` (`validator`, `onSaved`, `autovalidateMode`; a failed `Fluent2Form.submit` focuses the first field in error and its error is read as the field's). In a `Fluent2Form` or a `Fluent2FormSection` a select, a combobox and a date field take the column's width, as a text field does; one alone (a toolbar's filter) keeps its own, 250 to 320. A date field prints a medium date with its year ("Nov 26, 2026").
- **Tones**: warning is Fluent's marigold amber (as Windows' caution is) and severe Fluent's orange, so danger, severe and warning read as red, orange and amber in all six palettes, by day and by night (ui_core's `DesignToneCheck`). By night the informative badge sits a step over the ground in the third ink, the quietest badge rather than a near-black one with the loudest words; its tint sits as deep as the other tints.
- **List rows**: the end slot (`trailing`, with a `value` before it) takes its own width up to two thirds of the line, so a long tag ellipsizes rather than overflowing and pushing the title out (it overflowed by 586 px at 390). An avatar repeating the row's title stays out of the row's spoken name ("Piranesi", not "Piranesi, Piranesi"); a status tag stays in it. A pressable row stands the tap floor itself and takes no tap target round it. A control at a row's end (a share button) keeps its own node, so a screen reader reaches it apart from the row, through ui_core's `mergeSemantics` opt-out, which `Fluent2Pressable(mergeSemantics:)` passes on.
- **Descriptions**: a `Fluent2DescriptionItem`'s `child` (a status badge) keeps its own width at the start of the value's column; it stretched across the row.
- **Cards**: a pressable `Fluent2Card`'s footer buttons keep their own nodes; the card no longer merges them into its name ("Q3 plan.docx, Kai Tanaka edited 2h ago, Share" was one node, the Share button out of reach). The card takes no tap target round it.
- **Text size**: a tag's glyph, a list row's glyph and an avatar up to 40 (its initials stepping up Fluent's type with it) grow with the reader's text, as the words beside them do; a larger avatar is a portrait and keeps its size.
- **Radios**: `Fluent2Radio(secondary:)` shows a widget after the words, as `RadioListTile.secondary` does (a palette's swatches); a screen reader hears the label alone.
- **The example** is one app to copy, `example/lib/main.dart`: Shelf, a reading list with three places, a list with a pushed page, a form that checks itself, a dialog and settings with the six palettes, each with its colours beside its name. The gallery is `example/lib/gallery.dart`.
- **The README** builds an app: the install line every snippet compiles after, the host mount by day, by night or as the platform is, the shell, a list and its page, forms, dialogs and toasts, the palette picker, and a table of the building blocks.
- **Radio groups**: `Fluent2RadioGroup.label` is drawn over the group as a `Fluent2Label`, as its doc said; it was only spoken. In a `Fluent2FormField` the field draws the label.
- **Messages under fields**: a `Fluent2FormField`'s error or help line grows open as it fades in, and fades before it folds away, so the fields under it move rather than jump; under Reduce Motion it is there at once.
- **Selects**: a select's list fades and slides in from its field and fades out before it goes, as Fluent 2's menus and popovers do; on a wide window it came and went in one frame.

## 0.7.0

- Requires ui_core 0.7.2. Every target's floor is ui_core's 40 by 40 (WCAG 2.2's minimum) under a finger, on every platform; it was 48, and a pointer's rows 44. Under a pointer a control's own target stays 24.
- Removed `Fluent2Layout.touchHitTarget`, `Fluent2Layout.minHitTarget` and `Fluent2ChromeMetrics.menuItemTouch`; read `Fluent2Layout.hitTargetOf(context)` (the floor in force, from `RawTapTargets`).
- `Fluent2TagGroup`'s and `Fluent2MultiSelect`'s tags stand their gap apart, their targets reaching into the room between (ui_core's `RawChipGroup`): two runs of tags no longer stand the gap and the targets' slack apart.
- New `Fluent2ThemeData.fontFamilyFallback` (`from`, `copyWith`): families every step of the type ramp falls back on (a typeface of your own too), and so the host's words and every part's.
- The time and date pickers' titles and a `Fluent2TimePicker`'s prompt are Fluent 2's English only in English or in the app's own words; in another language they are ui_core's ("Uhrzeit auswählen"). The range picker, which ui_core has no word for, shows no title there and is named a dialog. A `Fluent2Dialog` with an empty `title`, and a `Fluent2Sheet` likewise, draws no head.
- `showFluent2DateRangePicker` lets go of its calendar controller when its dialog closes.
- Six palettes: lapis (the default), iris, juniper, pumpkin, berry and flint. `Fluent2ThemeData.clover` is deprecated and leaves `presets`: its brand is Fluent's success green, so a primary read as a success. `preset('clover', ...)` still builds it. The example's Foundations page opens on the six.
- Removed `Fluent2ThemeData.copyWith`'s `acrylic`, `shadows` and `brandShadows`, deprecated since 0.2.0 (`solidAcrylic` gives the acrylic's opaque fallback); `dart fix` drops `shadows` and `brandShadows`.
- flint marks a choice by weight: its brand inks (a chosen page or tab, a link, the brand's words) are its strongest, near black by day and near white by night. A chosen page read quieter than the others by night.
- `Fluent2ThemeData.contrast` is deprecated; use ui_core's `RawPalette.contrastRatio` (the same ratio).
- A range's chosen days under a finger are 36 on their 40 cell, as the date picker's, so two weeks' bands stand apart.
- A `Fluent2ListItem`'s chevron ends its ink on the row's end, with a switch's track and a value's words; its box hangs 5 past.
- At 200% text under a finger a one-line field and a spin button keep a hairline over and under their words.
- The README opens with a whole app in 12 lines and links the docs and Stint.

## 0.6.2

- Requires ui_core 0.6.1.
- `Fluent2TimePicker` writes its times in the app's digits, as Material's time picker does (ui_core's `formatHour` and `formatMinute`): Arabic's ٩:٣٠ م, or ٢١:٣٠ on the 24-hour clock, in the field and its list. `showFluent2TimePicker`'s hour and minute wheels say ٢١ and ٠٥. English is unchanged ("9:30 PM", "21:30", "21", "05").
- `showFluent2TimePicker` keeps its hour wheel left of the minutes in a right-to-left app, as a time is written (٢١:٠٥) and as Material's time picker keeps them; before, the wheels mirrored and the chosen row read minutes then hour.

## 0.6.1

- `Fluent2DateBlock` and `Fluent2WeekStrip` say their weekdays and months in the app's words (ui_core's localizations, as Material's date header reads `MaterialLocalizations`), and are read as the whole date in them: Arabic names and digits in an Arabic app. In English a weekday is ui_core's short name, as the calendar's heads say it ("Fr", was "Fri"), and a day is read "Friday, 20 November 2026" (was "Friday, November 20"). `Fluent2WeekStrip`'s day numbers are in the app's digits too, as the date block's are. The English helpers `Fluent2DateBlock.weekdayOf`, `monthOf` and `spoken` stay.
- `Fluent2DateRangePicker` heads its month and weekdays in the app's language (ui_core's `formatMonthYear` and `formatShortWeekday`, the same Arabic names as `Fluent2Calendar`'s): `Fluent2Localizations.monthYear` and `weekdaysShort` take ui_core's words unless the app gives Fluent 2 words of its own. English is unchanged ("November 2026", "Su" to "Sa").
- A range's band in `Fluent2DateRangePicker` runs unbroken where the month's columns fall on a fraction of a pixel; before, a lighter line of the page showed at each day's edge (at 1440, at 2x).

## 0.6.0

- Requires ui_core 0.6.0. The kit's names the look shows take ui_core 0.6.0's `Raw` names (`RawWidgetsLocalizations` for `DesignLocalizations`, `RawCalendarController` for `DesignCalendarController`, `RawOverlayAnchor` for `DesignOverlayAnchor`, and the rest); the old names still compile, deprecated, and `dart fix` moves them.
- Under a finger a day in `Fluent2Calendar`, the date picker and `Fluent2DateRangePicker` is as tall as Fluent's 48 target (`Fluent2Layout.touchHitTarget`) where the month is narrower than seven of it, so the grid closes up; its width stays a seventh of the month. Before, such a day was 46 tall.
- The day numbers in `Fluent2Calendar`, the date picker and `Fluent2DateRangePicker` come from ui_core's calendar (`RawCalendarDayDetails.label`), in the app's language and digits: Arabic-Indic in Arabic. `Fluent2DateBlock`'s day is in the app's digits too.
- A `Fluent2BarChart` value too wide for its column (a length in Arabic on a phone) takes a second line, whole, breaking between one figure and its unit and the next ("4 h" over "45 m"), never inside a pair; every column then keeps two lines for its value so the bars stay on one scale. Before, it was cut short.

## 0.5.0

- Needs ui_core 0.5.1.
- Under a toaster, a heading and the text after it are read as two nodes again, the heading as a header; ui_core
  0.5.0's keyboard shortcuts over the whole app merged them into one.
- While a page covers a screen's footer, a toast stands over the screen's foot, and over the footer again as
  the page goes.
- A field's words take Flutter's names: `Fluent2FormField`'s `label` is `labelText` and its `helper` is
  `helperText`; the `hint` of `Fluent2TextField`, `Fluent2TextArea`, `Fluent2PasswordField`, `Fluent2SearchBox`,
  `Fluent2SearchEntry`, `Fluent2InputGroup`, `Fluent2Combobox`, `Fluent2MultiSelect`, `Fluent2DatePicker` and
  `Fluent2Composer` is `hintText`. `dart fix --apply` moves your code. A control's own `label` stays: it is the
  name a screen reader says where no `Fluent2FormField` draws one, as `Fluent2IconButton.label` is.
- `fluent2CssShadow`, `fluent2EasedInks`, `fluent2BarAllowance`, `Fluent2BadgeFace`, `Fluent2TagFace` and the
  button's faces (`Fluent2ButtonFace`, `Fluent2ButtonLook`, `Fluent2ButtonBox`, `Fluent2ActsFill`) leave
  `fluent2_design_ui.dart` for `fluent2_design_parts.dart`: they build a part of your own in Fluent's grammar, and a
  page never places them. Import `fluent2_design_parts.dart` where you use them.
- A dialog from 480 wide and a sheet's foot lay their buttons out with ui_core's `RawActionBar`: side by side while
  they fit (a phone's sheet foot sharing its width), else stacked in one column of one width, the primary on top.
  They ran past the dialog's or the sheet's edge with long words or large text. Under 480 a dialog stacks its
  buttons as before.
- `Fluent2Combobox` and `Fluent2MultiSelect` say on their input whether their list is expanded.
- A field with a button at its end (`Fluent2PasswordField`'s reveal) reads its label, help and error on its text
  entry, the button a node of its own in it, as Material's text field with a suffix button. They were read on a
  group round both.
- A `Fluent2Toaster`'s toasts stand over a screen's footer and an action bar, as a toast raised without a toaster
  does; they stood over their buttons.

## 0.4.1

- Needs ui_core 0.4.1.
- Adds `Fluent2ListItem.action`, a control after the row's end; the row's fill runs under it.
- `Fluent2Combobox` and `Fluent2MultiSelect` ring an option only after a key, as `Fluent2Select` does.
- Adds `Fluent2Button.danger`, for an act that loses something (Delete, Discard), and `danger` on
  `Fluent2Dialog.confirm`.
- Charts write and announce their figures in the reader's digits, Arabic-Indic in Arabic.
- At a large text size a `Fluent2ListItem`'s subtitle shows all its words; it was cut after two lines.
- `Fluent2ShellAction` has a const constructor.
- Adds `lerp`, `==` and `hashCode` to `Fluent2Colors` and `Fluent2SharedColors`; `Fluent2ThemeData` compares its
  shared palette by value and blends it in `lerp`.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before. The ui_core types fluent2_design_ui's API names take their new names (`DesignOverlayPlacement` is `RawPopoverPlacement`, and so on); `dart fix --apply` moves your code.
- `Fluent2RadioGroup` and a one-choice `Fluent2ToolbarToggleGroup` stand on Flutter's `RadioGroup`, each option a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` round them, in place of ui_core's `DesignRadioGroup` (deprecated). Their API, their look and their keys are unchanged: Tab enters once, on the chosen option or else the first that can be chosen (also while the chosen one is turned off); the arrows choose in reading order, skip disabled options, wrap, and swap Left and Right right to left; Home and End still move along a toolbar group. On iOS and macOS a screen reader also hears an option as selected or not, as Flutter's `Radio` reads.
- An on/off `Fluent2IconButton` (`selected` set) and a `Fluent2ToggleButton` read as Flutter's `IconButton(isSelected:)` does: a button, selected or not. They used to read as a button toggled on or off, as a switch does. A `Fluent2ToolbarToggleGroup` with `multiSelectionEnabled` reads its toggles the same way.
- `Fluent2Tooltip` stands on Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` (the keyboard's focus shows it) and `RawTooltipPlacement` (where it goes), in place of ui_core's `DesignTooltip` (deprecated). It looks, moves and reads as before, its arrow aimed at the control. One difference: along a toolbar, each tip now waits its 250 ms; ui_core's tooltip showed the next one at once.

## 0.3.4

- Stands on ui_core 0.3.4.
- Labelled switches, checkboxes, and radio buttons draw their keyboard focus ring around the label and indicator.
- Tab enters radio and single-choice toolbar groups once. Arrow keys select in reading order, skip disabled options, and wrap.
- Checkboxes, switches, and selectable table rows each announce a single control role.

## 0.3.3

- A spin button grows with the system text size, as a text field does, so its
  value is no longer cut at the bottom at 200%; its stepper buttons take the
  field's height.
- `Fluent2FormField` builds on ui_core 0.3.2's `DesignField` (this release
  needs ui_core 0.3.2). One control in a field, such as a text field, a
  switch or a slider, is still one accessibility node with the field's
  label, help and error. A spin button's entry and steppers, a range
  slider's thumbs and a group of choices keep their own nodes under the
  label. With a screen reader on, a click on a spin button's stepper now
  steps it instead of landing on the field. The label is read once. The
  new `mergeSemantics` argument, null by default, forces one node (`true`)
  or a group (`false`).
- A text field with a button at its end (a password field's reveal button,
  a search field's clear button) keeps an accessibility node as large as
  its frame inside a form field or with a validation message, rather than
  the 20-pixel line of its words, so it meets the 44 and 48 pixel touch
  target sizes.
- A form field's info label no longer reads the label a second time: the
  field says it once, and the info button says "Information about" it.
- A time picker's hour and minute and the AM and PM marks are ui_core's
  words in the app's language (Arabic's ساعة and ص, German's Stunde), where
  they were English in every language. `Fluent2Localizations.of` takes them
  from the `DesignLocalizations` in force; an app's own words still win.

## 0.3.2

- The password visibility button now responds to Tab, Space and Enter.
- The calendar shows the full month and year and scales day numbers with the
  system text size. Opening a date popover focuses the calendar. Escape closes
  it and returns focus to the field.
- Line and area chart callouts size to their series names and values.
- Data grid cells wrap long values. When the column headings need more space,
  the table scrolls horizontally.
- The disabled composer wraps its placeholder and uses a higher-contrast text color.
- In the gallery, website addresses retain their order in right-to-left layouts,
  Arabic progress captions keep quantities with their units, and confirmation
  dialogs cover the gallery controls.

## 0.3.1

- Touch menu and list rows fill their 48 px targets. Selected rows have a
  consistent 4 px inset on all sides.
- Actions in a single-line message bar have 12 px of padding on touch devices.

## 0.3.0

Requires ui_core 0.3.0 for keyboard navigation, screen reader support, focus handling, and route transitions.

Breaking:

- `showFluent2Sheet` no longer takes `transitionDuration`: ui_core's side sheet moves on a spring
  (`dampingRatio`, `stiffness`). It travels in Fluent's gentle 250 ms, as before.
- `Fluent2WindowClass` is gone: use ui_core's `DesignWindowSizeClass` (exported here), on the same Material
  breakpoints, which from 1600 wide says `extraLarge`. Compare classes by `index`.
- `Fluent2Tooltip` and `Fluent2Rating` are now `StatelessWidget`s (each builds ui_core's part); code that named their
  `State` types no longer compiles.

Changes:

- **Dialogs and sheets.** `Fluent2Dialog.show` uses a `DesignDialogRoute`: it rises from .95 and
  fades in on a spring that settles in Fluent's 250 ms; focus moves in, Tab stays inside, and the focus goes back where
  it was. `Fluent2Dialog.confirm` is an alert dialog to a screen reader (`show` takes `isAlert`). A phone's bottom
  sheet (`Fluent2Sheet.show`, the router's sheet page, `showFluent2BottomSheet`) is a `DesignBottomSheetRoute`: it
  follows a drag down, a fling puts it away, its scroll hands over to that drag, and it lifts with the keyboard; a page
  sheet rests at Fluent's 90%. On a wide window the sheet page's drawer is ui_core's side sheet. Under Reduce Motion
  these routes now fade briefly (about 150 ms) where they cut before.
- **`Fluent2Tooltip` is ui_core's `DesignTooltip`** in Fluent's bubble. It still waits 250 ms and stands above its
  control, 4 from it, and its arrow now points at the control even where the bubble is pushed along the edge. It stays
  while the pointer moves onto it, closes on Escape, shows one at a time, and opens at once along a toolbar after the
  first.
- **`Fluent2TabList` is ui_core's `DesignTabBar`** in Fluent's tabs: one tab stop, the arrows along the row (mirrored
  right to left), Home and End, tabs out of use skipped; a screen reader hears "Files, Tab 2 of 3". The indicator
  slides on a spring that settles in Fluent's 300 ms. Its hang, its fit to the reader's text size and its scrolling
  are unchanged.
- **`Fluent2Rating` is ui_core's `DesignRating`.** Home or 0 now clears it to no stars; the keys and the drag are
  ui_core's.
- **`Fluent2SpinButton` is ui_core's `DesignNumberField`.** A step lands on a multiple of `step`; Page Up and Page Down
  go to the next multiple of ten steps; the field shows its error state while its words are no number; the step buttons are no longer tab stops
  (the field's arrows step). `format` still shows the value in its own words while the field is at rest.
- **`Fluent2WheelPicker` is ui_core's `DesignWheelPicker`** on Fluent's band: Page Up and Page Down step five, typing
  jumps to a value, and a snap springs.
- **The charts pick and read their points through ui_core.** `Fluent2LineChart` and `Fluent2AreaChart` are
  `DesignChart`s, `Fluent2PieChart` a `DesignPieChart`, each drawn by Fluent's painter: one tab stop, the arrows step
  point by point (Up and Down between lines), Home and End go to the ends, Escape lets go, and a screen reader steps
  through the points. The values spring from one set to the next.
- **A search's states.** `Fluent2Combobox` and `Fluent2MultiSelect` take `search` and `debounceDuration`. While an
  app's search is on its way the list shows a spinner and "Loading"; when it fails it says "Couldn't load results"
  and offers Try again, which Down reaches.
- **`Fluent2Kbd.shortcut(activator)`** writes an app's shortcut as ui_core does: the platform's order and the reader's
  words ("Ctrl+Shift+N"), Apple's symbols on macOS and iOS.
- **From ui_core 0.3.0.** A menu opened by a click lights no row until the pointer or the keys move; Enter in a
  combobox keeps the field's focus on the web.

Fixed:

- Right to left, a line or bar chart's value card opens to the crosshair's left, toward the reading direction, where
  it opened to the right and covered the points still to read.
- A listbox option that is both chosen and the keyboard's active one draws its focus ring over the brand pill at its
  leading edge, as a menu's row does; the pill used to cut the ring.
- A tab list's indicator stands over the tabs, as Fluent's does, so a focused tab's ring no longer covers it; it
  darkens with the chosen tab under the pointer and the press, and keeps to the tab's face in a column.
- `Fluent2Preview`'s app stands in a semantics container of its own: the route under it no longer hides the heading
  an app places above the preview from a screen reader.

The package homepage links to the live gallery. The README includes screenshots and a quick start using `material_ui`.

## 0.2.1

- **Reduce Motion on iPhone and iPad.** iOS's Reduce Motion now calms Fluent 2 as Android's Remove animations and the
  web's prefers-reduced-motion do: every change of state, every push and pop is a cut, the spinner, progress bar and
  skeleton hold still, and a swiped row lands at once. Flutter carries iOS's switch outside `MediaQuery`, so
  `Fluent2Motion.on` reads it through ui_core's `designReduceMotionOf`, and the moving parts stop and start as it
  flips. Requires `ui_core: ^0.2.1`.
- **Counts in any language.** A rating's spoken score ("Rated 4 out of 5, 1 rating") and an avatar group's ("Ana, Kai
  and 3 more") now come from `Fluent2Localizations` (`ratedOutOf`, `ratingsCount`, `ratingValue`, `namesAndMore`), each
  given its count, so a language picks its own plural form. They have English bodies, so a language written for 0.2.0
  still builds.
- **From ui_core 0.2.1.** A menu or list that a button opened gives the focus back to that button as it closes; a
  combobox's list no longer opens again when the focus comes back to its field (Android's back then leaves the page);
  Home and End in an open list keep the row they reach in view.

## 0.2.0

- **Breaking: tap targets take room.** Every control stands in a target at least 48 square under a finger and 24
  under a pointer (ui_core's `DesignTapTarget`, as Material pads its tap targets), so the area a tap reaches, the box a
  screen reader outlines and the layout are one, and neighbours no longer reach into each other's taps. Under a finger
  a control smaller than 48 now lays out 48 (a check box row, a tag, a standalone link); on a desk a control takes clicks
  on its own face, where 0.1 reached 44 round it. Wrap an app's controls in a `DesignTapTargetScope` to raise either
  floor.
- **Any language.** Fields, sheets and menus no longer crash in apps set to a language other than English; their
  built-in labels now follow the app's language (a field's menu reads "Kopieren" in German), from Material's and
  Cupertino's own translations, with English for a language they lack. `Fluent2Localizations.delegate` now loads in
  any locale, in English until an app gives Fluent 2 words of its own.
- **`Fluent2Theme.of` falls back.** With no Fluent 2 theme above, it gives the default preset's light theme, as
  `Theme.of` does, and `maybeOf` gives null: a text selection's handles and menu, which build in the root overlay
  above a theme placed under `home:`, no longer throw on iOS.
- **A `style:` on the themed parts.** The slider, tab list, dialog, bottom sheet, menu, a field's list surface, toast,
  tooltip, label badge and avatar take a `style:` that wins over their component theme, as the buttons, check box,
  radio, switch, segmented control, card, list item and tag do. So does every field: the text field, text area,
  search box, select, combobox, spin button, date picker and tag picker each take a `style:` over the text field
  theme. `Fluent2Style` and `Fluent2StyleOf` are now ui_core's `DesignStyle` and `DesignStyleOf` under the same
  names, so a style written for one look reads the same in another; code that builds a `Fluent2Style(...)` is
  unchanged.
- **The menu theme reaches every menu.** `Fluent2ThemeData.menuTheme` now styles `Fluent2Menu`, which drew a fixed
  surface, and a neutral `Fluent2Popover` or `Fluent2Flyout` (its fill, ink and stroke), as it already styled the
  menus inside the split button and the menu bar. The brand and inverted popovers keep Fluent's own faces.
- **Page motion of its own.** A page the look pushes (a `Fluent2Page` in go_router, a sheet's page) now moves as
  Fluent 2 moves one: it fades in over the page it leaves, which holds still, travelling 20 px from the reading end in
  250 ms, and a pop runs it back in 200 ms; a full-screen dialog rises 20 px from below. Before, on macOS and the web a
  page slid in from a window's width away, and on Windows and Linux it zoomed. On iOS the same push plays, and a
  swipe from the screen's leading edge still pops the page, following the finger (ui_core's swipe back round it).
  Reduce Motion makes a push and a pop cuts. The routes your app pushes itself (a
  `MaterialPageRoute`) read your app widget's theme: give it `fluent2PageTransitions` as its
  `pageTransitionsTheme` (the README shows how) and they move the same way; `Fluent2PageTransition` does it for a route
  you build yourself.
- **Heard once, with their state.** A list row you can press no longer reads its title, subtitle and value twice to
  a screen reader. A check row, a selectable card and a table's select boxes now say whether they are checked at the
  same stop as their name, as a check box does, rather than at a nameless stop before it.
- **Deprecated: a free acrylic and free elevations.** `Fluent2ThemeData.copyWith(acrylic:)`, `copyWith(shadows:)` and
  `copyWith(brandShadows:)` are deprecated and go in a later release. Fluent's acrylic and its shadow ramp stay
  Fluent's: a brand-tinted acrylic spends the brand on what floats, and a flat or hard shadow loses the layers'
  depth. `dart fix` removes `shadows:` and `brandShadows:`, and the theme keeps the preset's elevations. In place of
  an acrylic recipe, `copyWith(solidAcrylic: true)` stands the acrylic's opaque fallback in for the blur everywhere,
  which is Fluent's own reduce-transparency fallback, for a device that should not pay for the blur or a reader who
  needs a steady ground.
- **`Fluent2Colors.fromMap` is an expert's escape.** Its docs now say that it sets Fluent's alias tokens raw and holds
  no contrast; `Fluent2ThemeData.from(brand:)` builds a brand's colours with contrast held.
- **Thirty languages.** Add `DesignLocalizations.delegate` to an app's `localizationsDelegates` and the words every
  look shares (Cancel, Close, Today, the calendar's months, "2 of 5") speak the app's language, among the 30 in
  `DesignLocalizations.supportedLocales`. A text field in a language the app has no Material words for still works.
- **Toolbar groups.** `Fluent2ToolbarGroup` gathers related commands under one name, and
  `Fluent2ToolbarToggleGroup` with `Fluent2ToolbarToggle` holds toggles that choose one or many, as Fluent's
  ToolbarGroup, ToolbarRadioGroup and ToolbarToggleButton do: the button group and toggle group of other kits.
- **Hover cards.** `Fluent2Popover(openOnHover: true)` opens a card when the pointer rests on its trigger and closes it
  a moment after the pointer leaves (`mouseLeaveDelay`), as Fluent's Popover does.
- **A ring with a value.** `Fluent2Spinner(value:)` draws WinUI's determinate progress ring, easing to each new value,
  and a screen reader hears it as a percentage: a meter for storage used or a goal reached.
- **Text fields take a tap anywhere on their frame**, not only on their line of words: the field takes focus and the
  caret goes where you tapped. The same holds for a combobox and for a tag picker's input beside its tags.
- **Form fields and groups.** A radio group, segmented control, toolbar toggles or tags inside `Fluent2FormField` are
  named as a group, and each choice keeps its own place for a screen reader. From 600 px wide, a field's control is
  outlined at its own width.
- **Hover and press you can see on any ground.** By day, the subtle grey under a pointer or a press (a subtle button, a
  list or tree row, a tab, a navigation item, a calendar day) darkens whatever it sits on, so it shows on the tinted
  page and on a card alike, and a press is always darker than a hover.
- **A tablet's navigation down the side.** From 640 wide (a tablet, or a narrow desktop window) the app's
  navigation is the nav pane folded to its rail of glyphs down the start edge, its hamburger opening it, as Fluent's
  iPad apps keep their tabs down the side; a select, a date field or a menu there opens its list as a popover on the
  field, its rows still a finger's height, as Fluent's iPad apps open their pickers; and a sheet raised there stands
  no wider than the desktop's dialog, centred over the window's foot. Before, a phone's tab bar, its pickers' bottom
  sheets and its sheets stretched across the tablet's width, and a landscape tablet's popover rows stood a pointer's
  32 tall under a finger.
- **The back button closes what is open first.** On Android, the system back closes an open list first (a select's
  or a date field's popover over a large window, a combobox's or a multi-select's list, the focus staying in the
  field) and keeps you on the page; the next back goes back a page. Before, the first went back a page.
- **Typing on after Enter, in a browser too.** Enter in a combobox takes its option, and Enter in a multi-select adds
  its option, while the field keeps the focus and the same text input, so the next letters go into it. Before, Enter
  restarted the field's text input, and in a browser the restarted input could miss the typing that followed.
- **The choice you made, at a glance.** In every list that opens (a select's popover and its phone sheet, a
  combobox's list, a menu with a choice), the chosen option now wears Fluent's selected-item fill in the brand, the
  brand's selection pill at its leading edge and its check in the brand, rather than a small grey check alone. The
  pointer over another option still shows only the neutral grey, and the keyboard's focus only its ring, so neither
  reads as a second choice. A select whose options have glyphs shows the chosen option's glyph before its words and
  keeps that column while its prompt shows, so its words line up with the list's. A select's list is the field's width,
  wider only for its widest option: a narrow field at a window's edge no longer opens a list that juts past it. An
  option's second word (a count) stands at its row's end rather than midway along it.
- **Lists you can drive from the keyboard.** A select's list (its popover and its phone sheet) and a menu opened from a
  control now put the focus on the chosen option, or the first, as they open, whether a key or a pointer opened them.
  Down and Up move round the list and wrap, past options out of use; Home and End go to its ends; a typed letter goes
  to the next option it starts; Enter chooses and Escape closes, the focus back on the field or the control. Before,
  the arrows moved by position and could leave the list for the field under it. A combobox's and a multi-select's
  lists go round the same way, past options out of use, and a combobox opened on its choice lists every option, its
  choice marked, until you edit the words; a choice by Enter keeps the focus in the combobox. Before, the arrows
  stopped at the ends and could land on an option out of use, and a combobox listed only its own choice. A long list
  opens with its choice in view, though it stands near the end, and the option the keys light stays wholly in view as
  they move, round the ends too; before, a select's list opened at its top and its focus could move out of sight.
- **One lit row in a menu.** A menu a control opens, a split button's menu and a field's menu light one row at a time,
  as Fluent's menus do. Opened by a click, a menu lights no row until the pointer or a key moves; before, on a desktop
  its first or checked row wore the focus ring at once. Opened by a key, the row in focus wears the ring. The pointer
  over a row lights it and takes the focus there, so the arrows go on from it; a key then rings its own row and puts
  the pointer's grey out until the pointer moves. A split button's menu keeps its rows 4 inside its stroke, as the
  other menus do; they stood 1 closer.
- **A composer that makes room.** Once a draft runs past one line beside the attach and emoji commands, the words take
  the whole width and the commands and the send move to a row beneath them, as Teams does.
- **Large text.** A tab row that scrolls grows with the reader's text size, as one that fits already did; a phone top
  bar keeps room above and below a page name that runs to two lines.
- **Desktop page column.** The page's column, up to 1120 wide, now lines up with the head's margin when the window is
  only a little wider than the column, rather than stopping just short of it.
- **Message bars.** A multi-line message keeps its glyph and dismiss on its first line, at any text size.
- **Phone top bar at large text.** With two or more glyph commands, the bar folds them into one More menu before the
  page's name runs on or shrinks.
- **Motion.** A radio's dot grows in as it is chosen and shrinks away as another is; tree and table rows ease their
  fills between rest, hover and press. Reduce Motion still cuts every one.
- **Right to left.** The navigation pane keeps clear of the screen's safe area on its start side. A teaching tip's
  step count ("2 of 3") now comes from the app's localizations, so another language orders it.
- **The inspector.** Every widget and theme class lists the settings it was built with in Flutter's inspector and in
  a failing test's widget tree; a setting left at its default stays hidden.
- **Values out of range stop early.** In a debug build, a value outside its range fails at once with a message
  instead of drawing wrong: a rating or progress past its max, a negative badge count or chart segment, page dots past
  their count, a slider with a zero step, a spinner's value outside 0 to 1, an avatar group that shows no faces.
- **Docs you can trust.** Every example in the API docs is compiled and run by the package's tests. The date range
  picker's and colour picker's examples now show the controller as the app's own, made and disposed by the app.
  `Fluent2BarGutter` is exported beside `Fluent2BarBand`, so a bar placed outside a screen can keep the screen's
  margins.
- **Type without tracking.** Fluent 2's words now draw with no letter spacing, as Fluent's type tokens specify. Under
  a Material ancestor they took Material's 0.25, so a word stood a little wider than Fluent draws it. Most lines of
  text move slightly, so golden images of an app's own screens need updating.
- **Fixes.** Calendar days on a phone no longer reach into their neighbours' taps; a swipe row shows the click cursor
  while it stands open, and cuts its sliding face only at its start and end, so a focus ring or shadow above and below
  stays whole; a section header's aside ("3 meetings") wraps as a whole; a split button's halves and an interaction
  tag's two parts are each their own target, and a screen reader names each. A toast shown without a `Fluent2Toaster` now leaves
  with its app instead of keeping its timer running. A combobox's field and a slider are each one node a screen reader
  outlines at the size a tap reaches, named, rather than a bare line or rail inside it. A calendar's days and their
  numbers sit on whole pixels at any width. Toolbar groups keep to their own width, and at a large text size their
  commands run on to a second line instead of past the screen's edge. A dialog, sheet, menu or popover leaves no
  animation behind when it closes, and a chart no longer keeps the text it measured. A scroll area whose bar always
  shows gives the bar a gutter of its own, so a tap at a row's edge reaches the row rather than the bar. A select's
  list, a date or time picker's popover and a field's popover now close when an alert, dialog or sheet is pushed over
  them, on their own navigator or the app's root one, leaving the focus to it; before, they stayed open under it and
  were still open once it was gone.
- **Example.** The gallery's right-to-left mode now reads in Arabic, with the parts' own words in Arabic too (ui_core's
  for the words every look shares), and the
  inventory marks the button group, toggle group, hover card and meter rows as present. Ten everyday screens
  (`example/lib/everyday_screens.dart`) open the gallery's sample app, top bar, dialog, sheet, states, composer and
  menu pages as an app would show them. On a desktop, the sheet and toast specimens stand at their own widths and the
  top bar specimens on the screen's margin.

## 0.1.0

First release: an independent Flutter implementation of Fluent 2, not affiliated with or endorsed by Microsoft.

- **Theme.** `Fluent2Theme` and `Fluent2ThemeData` with Fluent's alias tokens by their spec names (from
  `@fluentui/tokens` 1.0.0-alpha.24, MIT), the shared palette, the brand ramp, the type ramp, acrylic and shadows;
  `AnimatedFluent2Theme`; `Fluent2ThemeData.from(brand:)` for your own brand colour, held to 4.5:1 for words and 3:1
  for edges; a density (`standard`, `comfortable`, `compact`) and a typeface setting; a component theme per part
  (`Fluent2Style`).
- **Seven presets**, each in light and dark: `lapis` (Fluent's web blue, the default), `iris`, `juniper`, `clover`,
  `pumpkin`, `berry` and `flint`.
- **Components** on Fluent's measures: buttons (with split, toggle and compound buttons and menu buttons), links,
  text fields, text areas, password and search boxes, spin buttons, selects, comboboxes, tag groups, check boxes,
  radios, switches, sliders and range sliders, segmented buttons, ratings, file drop zones, date and time pickers, a
  calendar and a week strip, cards, list items and grouped lists, a tree, a data grid, tabs (`Fluent2TabList`),
  breadcrumbs, a toolbar, an accordion, avatars and persona rows, badges and presence, tags and interaction tags,
  message bars, toasts, tooltips, popovers, menus, dialogs, sheets and drawers, a spinner, progress and segment bars,
  skeletons, stats, charts, a carousel, resizable panes, swipe actions, pull to refresh, an activity feed and empty,
  error and success states. Parts Fluent never drew are built from its own laws (the README's "How Fluent 2 is
  built").
- **Navigation and pages**: a scaffold and top bar, a phone tab bar and a desktop navigation pane.
- **Motion**: every change of state eases the part's whole face (fills, strokes, inks, a card's shadow) over Fluent's
  durations and curves, turning mid-way without a jump; day to night eases every token; `Fluent2Eased` for your own
  parts. Reduce Motion cuts.
- **Accessibility**: Fluent's two-tone focus ring, screen-reader names and values on every control, 44 and 48 px touch
  targets, right-to-left layouts, text scaling to 2.0 and Reduce Motion.
- **Fonts and glyphs**, bundled: Selawik (SIL OFL 1.1) as the text face and a subset of Fluent UI System Icons (MIT).
- **Example**: the gallery, every component on its page in every preset, light and dark, with a sample app's screens.
