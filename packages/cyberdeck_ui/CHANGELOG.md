## 3.0.0

- **On ui_core 3.** cyberdeck_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own: cyberdeck_ui depends on `ui_core_host` and `ui_core_inventory` beside ui_core. Nothing cyberdeck_ui draws or does changes. Take `cyberdeck_ui: ^3.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **The imports your app changes.** `package:cyberdeck_ui/cyberdeck_host.dart` still carries the host layer (`package:ui_core_host/ui_core_host.dart` now) and `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` with it. An app that imported ui_core's `host.dart` or `inventory.dart` itself imports `package:ui_core_host/ui_core_host.dart` or `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.

## 2.2.0

- **Drive the carousel from your own pager.** `CyberdeckCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.1.3

- **A slider's cursor follows its state.** `CyberdeckSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.2

- Scrolling tabs keep their labels clear of the edge chevrons and show an ellipsis when a label exceeds the remaining width.

## 2.1.1

- A plain app side keeps the error colour and fades the app ink on disabled controls at the requested width. A state-specific side or edge can supply its own colour.

## 2.1.0

- **Every part honours its style.** Each part reads every `CyberdeckStyle` slot it draws: its size (`fixedSize`,
  `minimumSize`, `maximumSize`; a maximum under the part's own least caps it), its outline (`shape`, `borderRadius`,
  `corners`), `side`, `padding`, `textStyle`, `iconSize` and `depth` or `shadows`, the constants it drew with
  now its defaults. `style:` wins over the theme's slot, which wins over the look's own. A slot a part can't apply is
  named in its documentation (an app bar spans the window's top, square; a donut is a ring of arcs). An app that sets
  none of these draws exactly as on 2.0.0.
- **Choices and controls at an app's size.** `checkboxStyle`, `radioStyle` and `switchStyle` take a `fixedSize`
  (the switch's thumb grows with its track) and a `shape`; a control's height follows its style's `fixedSize` or
  `minimumSize`; a face drawn small keeps a touch target of 40 round it (`tapTargetSize` may raise it, never lower
  it).
- **Nested fills run concentric.** Under a shape an app gives a frame, the fills inside it run concentric: a
  segmented button's frame takes the shape and its chosen fill the frame's radius less its inset, a
  `CyberdeckDataFrame`'s chosen row likewise (`CyberdeckNest`), and an input group's prefix and suffix wells stay
  inside its rim (`cyberdeckInside`). A shape on the nested part's own `style:` still wins.
- **Helpers for an app's own parts** (in `cyberdeck_parts.dart`): `cyberdeckConstraints`, `cyberdeckFaceSize`,
  `cyberdeckSized`, `cyberdeckTarget`, `cyberdeckAround`, `cyberdeckShaped`, `cyberdeckShapeOr`, `CyberdeckNest`,
  `cyberdeckInside` and `CyberdeckInsideClipper`, the ones the parts use.
- **Presets with range** (example): each sets its own control height, checkbox, radio and switch sizes, and two give
  the checkbox a shape (Blueprint square, Salvage cut deep): Quiet ops 40 high, an 18 checkbox, a 42 by 22 switch;
  Blueprint square 20 checkboxes, a 48 by 24 switch; Salvage 52 high, a 28 checkbox, a 64 by 32 switch; Neon line 48
  high, a 24 checkbox, a 58 by 30 switch; Clean room a 22 radio, a 50 by 22 switch. Cyberdeck's own is unchanged. The
  README's "Sizes and shapes" shows the theme and one part.

## 2.0.0

- **2.0: make Cyberdeck yours.** Every value Cyberdeck draws is open, and a widget goes wherever words did. An app
  that sets nothing draws as on 0.3: the colours 0.3 picked by contrast are the default theme's own constants now.
- **The look's signature, as options on the theme.** `cutStyle:`, any of ui_core's `RawCornerStyle`s for every part
  (`.bevel`, the default, `.notch`, `.step`, `.concave`, `.round`, `.continuous`); `cuts:` gains
  `CyberdeckCuts.single`; `lineStyle:` gains `CyberdeckLineStyle.brackets`, `.rail` and `.glow`; `selection:`
  (`CyberdeckSelection.invert`, the default; `.underline`, a bar along the foot, and `.bracket`, a bracket the whole
  height of each end, each over a wash of the fill ink); `focusIndicator:` (`CyberdeckFocus.pips`, the
  default, `.outline`, `.bracket`, `.none`); `CyberdeckTextTheme.from(lettering: CyberdeckLettering(capitals:,
  condensed:, tracking:))`; and on `effects:`, `grid: CyberdeckGrid(kind:, pitch:, strength:, nodes:, bay:,
  scanlines:)` (`CyberdeckGridKind.lines`, `.dots`, `.crosshairs`, `.hex`, `.none`) and `stripes:
  CyberdeckStripes(angle:, width:, gap:, color:, under:)` for the hazard tape. Each lerps and takes part in `copyWith`
  and equality; the README's Make it yours shows them.
- **The look's edge as a border.** `CyberdeckCutBorder(style:, borderRadius:, line:)` and `CyberdeckDiamondBorder`,
  now in the main library, draw Cyberdeck's cut and edge on any `ShapeDecoration`. A style's `shape:` takes any
  `OutlinedBorder` on every part, the radio's diamond included, and is drawn in the theme's line style.
- **Words as widgets.** Every label, title, message and list of words takes widgets: a `Text` is set in Cyberdeck's
  lettering and centred on its capitals, any other widget is laid out as given, in the part's text style and icon
  colour. Fields add `label:`, `hint:`, `helper:` and `error:` widgets beside their strings; parts whose words a
  widget may carry take a `semanticLabel`; `CyberdeckTooltip` takes a `richMessage` beside `message`, now optional;
  `CyberdeckCommandPalette(empty:)` and `CyberdeckBreadcrumb(separator:)` take a widget; `CyberdeckRadioGroup`,
  `CyberdeckToggleGroup`, `CyberdeckReorderableList` and `CyberdeckTreeView` take an `itemBuilder`.
- **A style for every part.** `CyberdeckThemeData` gains a slot for each part that had none (`buttonGroupStyle`,
  `linkStyle`, `kbdStyle`, `calendarStyle`, `tableStyle`, `scaffoldStyle`, `tooltipStyle`, `chartStyle` and 45 more),
  and each of those parts takes `style:`; `CyberdeckMenuBar` takes `menuStyle:`. A style's `side:` sets its part's
  edge width as well as its colour, and `padding`, `minimumSize`, `textStyle` and `iconSize` reach every part. Each part's `style` doc, and each
  `show…` function's, ends with the slots it reads ("Reads only …").
- **Nothing is held to a band or moved to meet a ratio.** Corners, strokes, sizes and colours are drawn as given:
  `CyberdeckColors.from` keeps the fill and line it is given and tones the line's words to a set tone, and the focus
  marks take `colors.focusMark`. The look's laws live in its defaults and in the presets.
- **ui_core 2.0's ways in.** `from(typeface:)` and `CyberdeckTextTheme.from(typeface:)` take an app's face as one
  `RawTypeface` (`CyberdeckTextTheme.saira` is Cyberdeck's), handed on in a `RawTypefaceScope`. `glyphs:` draws every
  system glyph by role (`CyberdeckThemeData.lucide`, the default; `CyberdeckGlyph` names the look's own roles).
  `motion:` holds Cyberdeck's timings as `CyberdeckMotion` tokens of ui_core's `RawMotion` (`.standard`, `.off`),
  and `CyberdeckPageTransitionsBuilder(motion:)` takes one. `extensions:` carries an app's own tokens
  (`theme.extension<T>()`). A style reaches its part's `shadows`, `backgroundBuilder`, `foregroundBuilder`,
  `mouseCursor`, `iconColor`, `alignment`, fixed, minimum and maximum sizes, `tapTargetSize` and `motion`, and its
  `borderRadius` is cut in the theme's corner style. `CyberdeckButton.styleFrom` and `CyberdeckStateTones`. Menu
  entries, commands, split and swipe actions and table columns draw ui_core's `labelWidget`.
- **Five presets as code**, each a style and a palette: the style sets everything but the colours on whatever colours
  it is given, so it can be worn in any palette, and the palette gives the preset's own by day and by night. Quiet ops,
  Blueprint, Salvage, Neon line and Clean room keep Cyberdeck's laws (square corners or straight 45° cuts on a
  symmetric set of corners, single solid lines) and between them show every option that does; one block each in the README, all in the example's `lib/presets/cyberdeck_presets.dart`.
- **Painters for a part of your own.** `cyberdeckGridLineColor(colors, strength)`, `CyberdeckHazardPainter(stripes:)`,
  `CyberdeckHudGridPainter(kind:)` and `CyberdeckScanlinesPainter` in `cyberdeck_parts.dart`.
- **Smaller changes.** A cut radio (one given `corners` or a `shape`) shows its focus marks outside its edge, as
  every cut part does; a tag's words end in an ellipsis in a slot too narrow for them; the command palette's empty
  words are localised; a toast given a duration keeps it (0.3 held a toast to at least 4 s, and 10 s with an
  action: those stay the defaults), and `persist: true` keeps it until it is closed.
- Requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks). On a desktop, a `CyberdeckScrollArea` shows one scroll
  bar, the look's, under `CyberdeckApp` and under a `MaterialApp` with `CyberdeckHost`.

### Moving from 0.3

`dart fix --apply` moves a call of `cyberdeckContrast` to `RawPalette.contrastRatio` and `CyberdeckTheme.tapTargets` to
`RawTapTargets.fallback`. The rest change a type, a constructor's arguments or a static to a field, which no
data-driven fix can write, so the analyzer names every line to change.

- **Strings to widgets.** Wrap the words in `Text`:
  - `label:` on `CyberdeckDestination`, `CyberdeckSegment`, `CyberdeckTabFace`, `CyberdeckSplitButton`,
    `CyberdeckLink`, `CyberdeckTag`, `CyberdeckBadge`, `CyberdeckDivider`, `CyberdeckReadout`, `CyberdeckSelectItem`,
    `CyberdeckMenuItem`, `CyberdeckActionSheetItem`, `CyberdeckBreadcrumbItem`, `CyberdeckStep`, `CyberdeckSlider` and
    `CyberdeckMeter`; `CyberdeckFieldLabel`'s positional words, whose field `text` is now `label`.
  - `title:` on `CyberdeckAppBar`, `CyberdeckDialog`, `CyberdeckSheet`, `CyberdeckSideSheet`, `CyberdeckDisclosure`,
    `CyberdeckSectionHeader`, `CyberdeckBanner`, `CyberdeckEmptyState`, `CyberdeckStatusView`,
    `CyberdeckTimelineItem` and `CyberdeckFileUpload`, and on `showCyberdeckBottomSheet`, `showCyberdeckSideSheet`,
    `showCyberdeckActionSheet` and `showCyberdeckToast`.
  - `subtitle:`, `message:`, `value:`, `term:`, `time:`, `detail:`, `index:`, `shortcut:`, `centerLabel:`,
    `buttonLabel:` and `actionLabel:` on the same parts and on `CyberdeckListTile`, `CyberdeckDescriptionEntry` and
    `CyberdeckDonutChart`; `CyberdeckListHeader`'s `indexLabel:`, `titleLabel:` and `trailingLabel:`;
    `showCyberdeckToast`'s message.
  - `CyberdeckTabBar(tabs:)`, `CyberdeckTable(columns:, rows:)`, `CyberdeckWheelPicker(items:)` and
    `CyberdeckFileUpload(files:)` take lists of widgets: `tabs: [Text('Logs'), Text('Sync')]`.
  - Code that read words back reads the widget: `(tag.label as Text).data`.
- **`CyberdeckThemeData.shapeLimits`** is gone with the bands it set. Uneven `RawCorners` on a style are drawn as
  given: 0.3 mirrored them to keep the part symmetric, so give the symmetric corners you want.
- **`CyberdeckGrid`** is a class: `CyberdeckGrid.on`, `.faint` and `.off` stay, a `switch` on it reads `grid.kind`,
  and `CyberdeckGrid.values` is gone. `CyberdeckCuts` gains `.single` and `CyberdeckLineStyle` gains `.brackets`,
  `.rail` and `.glow`: an exhaustive `switch` on either adds their cases.
- **`cyberdeckBestInk`, `cyberdeckFocusInk` and `cyberdeckInksApart`** are gone with the contrast picks: a copied
  part reads `colors.onFill` and `colors.focusMark`, or sets its own ink. `cyberdeckGridLineColorFaint(colors)` is
  `cyberdeckGridLineColor(colors, 0.5)`.
- **`cyberdeckBorder` and `cyberdeckCut`** return an `OutlinedBorder` (a `CyberdeckCutBorder` unless a style gives
  its own shape), and `CyberdeckFace`, `CyberdeckPips`, `CyberdeckPipSpec`, `CyberdeckCornerClampsPainter` and
  `CyberdeckDashedBevelPainter` take one: a `RawCornerBorder` passed in still works.
- **`showCyberdeckToast(duration: null)`** no longer keeps a toast: pass `persist: true`.
- **`CyberdeckColors.from`** tones the line's words to tone 70 by night and 40 by day rather than until they read a
  set ratio, so for some lines `lineInk` moves: `copyWith(lineInk:)` keeps yours. A style's `side:` given for its
  colour now sets the edge's width too (`BorderSide`'s 1 is Cyberdeck's own stroke).
- **`CyberdeckTheme.tapTargets`** is gone: read `CyberdeckThemeData.tapTargets`, which each theme carries
  (`RawTapTargets.fallback` unless set, the same 40 by 40 for a finger and 24 by 24 for a pointer).
- **An app's face is one `RawTypeface`.** `CyberdeckThemeData.from(fontFamily:, fontPackage:, fontCapHeight:,
  fontFamilyFallback:)` and `CyberdeckTextTheme.from(family:, package:, capHeightFactor:, fontFamilyFallback:)` take
  `typeface: RawTypeface(family: 'Jost', package: 'my_fonts', capHeight: 0.7, fallback: ['Noto Sans'])`.
  `cyberdeckCapHeightFactor`, `CyberdeckThemeData.capHeightFactor` and `CyberdeckTextTheme.capHeightFactor` read
  `textTheme.typeface.capHeight` (`CyberdeckTextTheme.saira.capHeight`, 0.688, for Cyberdeck's own), and
  `CyberdeckTextTheme(capHeightFactor:)` takes `typeface:`.
- **`CyberdeckMotion` is a set of tokens on the theme.** The statics `CyberdeckMotion.state`, `.toggle`, `.strip`,
  `.pips` and `.travel` are fields of `CyberdeckMotion.of(context)` (the theme's, or `.off` under Reduce Motion),
  each a `RawMotion`: `RawMotion.durationOf(token)` and `RawMotion.curveOf(token)` give its time and
  curve, so `CyberdeckMotion.of(context, CyberdeckMotion.state)` is
  `RawMotion.durationOf(CyberdeckMotion.of(context).state)`. `CyberdeckMotion.curve` (always linear) is each
  token's own curve, and `CyberdeckMotion.raise`, which no part ran, is gone.
- **`CyberdeckEmptyState.icon`** may be null, and null draws the theme's `CyberdeckGlyph.empty`: code that reads it
  checks for null.

## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's. Its
  fixes come with it: a field's label shows the cursor its control shows (the text cursor over a text entry's label,
  as Material's does), and `RawDateField` and `RawTimeField` show the text cursor while they take input.
- `CyberdeckApp` and `CyberdeckApp.router`: an app on Cyberdeck alone, on Flutter's `WidgetsApp`, as `CupertinoApp` is
  Cupertino's. It takes `CupertinoApp`'s parameters (routes, router, title, locales, shortcuts, actions, scroll
  behaviour, restoration) with `theme`, `darkTheme`, `palette`, `brightness` and `effects`, and installs
  `CyberdeckHost` (theme, effects, toasts), Cyberdeck's page change for every page pushed by name (`CyberdeckPageRoute`,
  new and public, for `Navigator.push` and a `WidgetsApp`'s `pageRouteBuilder`), the body's type as the default text
  style, a scroll with Cyberdeck's flat bar on a desktop and a stretch on Android, ui_core's words, each language's
  reading direction, and English words for a text field's copy and paste menu in any language. The README's first app,
  the example and the gallery run on it and import no material_ui, and the install line adds cyberdeck_ui alone.
  `MaterialApp`, `CupertinoApp` or `WidgetsApp` with `builder: CyberdeckHost` keeps working.
- `CyberdeckHost`, and so `CyberdeckApp`, paints the theme's ground under the app: a page that paints none (a bare
  `Text`, a route mid-transition) reads on Cyberdeck's ground, not on the window's black. A tree row's and a segment's
  hover, focus and press wash their own surface instead of replacing it, so a row never shows what lies under it.
- **Breaking.** One palette ships, Cyberdeck's own, acid: `CyberdeckThemeData.of(brightness)`, named for a picker by
  `CyberdeckThemeData.defaultPalette`. `CyberdeckThemeData.palettes`, `.presets`, `.preset` and
  `CyberdeckColors.preset` are gone, with the five other palettes (ice, magenta, toxic, amber, flare): the docs site
  shows them as code to copy, built on the public API. `CyberdeckThemeData.fromPalette`, `CyberdeckApp(palette:)` and
  `CyberdeckHost(palette:)` take an app's own `RawNamedPalette`, its three swatches the fill, line and mark inks.
  README: "Palettes" is "Colour".
- **Breaking.** Icons are widgets, as Material's are: Cyberdeck draws no icons of its own. `CyberdeckDestination`'s
  `icon` and `selectedIcon`, `CyberdeckMenuItem.icon`, `CyberdeckActionSheetItem.icon`, `CyberdeckEmptyState.icon`,
  `CyberdeckLink.icon` and `CyberdeckToggleGroup.iconOf` take a `Widget` (an `Icon`, an SVG), sized and inked by
  the part; they took an `IconData`.
- **Breaking.** Cyberdeck's shape law, now written in `CyberdeckThemeData`'s documentation and held: a part's corners
  are symmetric (across the part, top for bottom, or about the middle). A style's `corners` that break it take
  their mirror across the part, or the start side's; before, a single corner could be cut alone.
- `CyberdeckThemeData(cuts:)`: which corners every part cuts, `CyberdeckCuts.all` (the default), `.top`, `.bottom`
  or `.diagonal`, mirrored right to left. `CyberdeckThemeData(lineStyle:)`: every part's edge
  `CyberdeckLineStyle.solid` (the default), `.dashed` or `.doubled`. Both go through `from`, `copyWith` and `lerp`.
- `CyberdeckThemeData.from(fontCapHeight:, fontFamilyFallback:)` and `CyberdeckTextTheme.from(capHeightFactor:,
  fontFamilyFallback:)`: an app's face centres labels on its own capitals, falls back to its own faces and then to
  Cyberdeck's Arabic face (before, an app's face lost the Arabic face), and takes the width axis, so a variable face
  with one condenses the capitals. `CyberdeckTextTheme.capHeightFactor` is new.
- `CyberdeckDialog(icon:)` stands a widget before the title in place of the diamond; `CyberdeckAppBar(leading:)` a
  widget at the bar's start in place of the back button.
- `showCyberdeckToast` keeps a toast at least 4 s, and at least 10 s with an action, whatever `duration` asks.
- **Breaking.** One name for a destructive act: `CyberdeckDialog`, `CyberdeckActionSheetItem` and `CyberdeckMenuItem`
  take `isDestructiveAction`, as `CyberdeckButton` and Cupertino's actions do; they took `isDestructive`.
- **Breaking.** A single choice says `value` and `onChanged`: `CyberdeckSegmentedButton(value:, onChanged:)`, as
  `CyberdeckRadioGroup`, `CyberdeckSelect` and `CyberdeckTabBar` do; it took `selected` and `onSelectionChanged`,
  the multi-choice names. `CyberdeckPageDots(count:, selectedIndex:, onChanged:)` takes the family's names for page
  dots; it took `current` and `onSelected`.
- **Breaking.** `CyberdeckMedia(image:, semanticLabel:)`: `image` is an `ImageProvider` (an `AssetImage`, a
  `NetworkImage`), cut to the frame's corners, the schematic plate showing while there is none or it fails to load;
  `semanticLabel` names it, as everywhere else in the look. It took `alt`, an `image` widget, and a `slotId` from an
  app builder's convention, now gone.
- **Breaking.** `CyberdeckColorPicker(value:, onChanged:)`: the colour is `value`, as a slider's is, and a null
  `onChanged` turns the picker off. It took `color`, and `onChanged` could not be null.
- **Breaking.** The main library is the parts an app places. Moved to `cyberdeck_parts.dart`: the controls' faces
  (`CyberdeckCheckFace`, `CyberdeckRadioFace`, `CyberdeckSwitchFace`, `CyberdeckTabFace`), `cyberdeckContrast` (ui_core's
  `RawPalette.contrastRatio` does the same), `cyberdeckRegisteredFamily` and the gallery's inventory
  (`CyberdeckInventoryGallery`, `cyberdeckInventory`).
- **Breaking** for a part of your own: the parts library's 41 `Deck` and `deck` names take the package's prefix
  (`DeckFace` is `CyberdeckFace`, `deckBorder` is `cyberdeckBorder`, `DeckHazardPainter` is `CyberdeckHazardPainter`,
  `DeckCachedHudGrid` is `CyberdeckCachedHudGrid`), and the typedef `DeckRadioFace` is `CyberdeckGroupRadioBuilder`.
- **Breaking.** A part's words follow the reader's language. Twelve were `String`s with an English default, heard and
  shown in English in every language; each is now `String?`. Null means the reader's word from
  `RawWidgetsLocalizations` (Arabic or German in an app in either), or no words where ui_core has none, and a string
  is shown as given:
  - `CyberdeckAppBar.backLabel` (null: the platform's word for back)
  - `CyberdeckCommandPalette.hintText` and `showCyberdeckCommandPalette(hintText:)` (null: the word for search)
  - `CyberdeckOtpField.semanticLabel` (null: the word for a one-time code)
  - `CyberdeckCombobox.hintText` (null: the word for search)
  - `CyberdeckDatePicker.hintText` (null: the words for choosing a date)
  - `CyberdeckCarousel.semanticLabel` and `CyberdeckRating.semanticLabel`
  - `CyberdeckSelect.hintText`, `CyberdeckTagInput.hintText` and `CyberdeckDateRangePicker.hintText` (null: no
    placeholder, as Material's DropdownMenu shows none)
  - `CyberdeckFileUpload.subtitle` (null: no line; the default was the example's own `CSV, JSON, or EPUB up to 10 MB`)
  - `CyberdeckFileUpload.buttonLabel` is required: no language has a word for it, so the app names its action, as it
    does a button's
- The words no parameter set follow the reader's language too: a pagination's and a carousel's previous and next
  buttons, each page's `3 of 10`, the page dots', and a time picker's name without a label.
- **Breaking.** `CyberdeckSwitchListTile` and `CyberdeckCheckboxListTile` take `title: Widget` and
  `subtitle: Widget?`, as Material's SwitchListTile and CheckboxListTile and Cyberdeck's own `CyberdeckListTile` do. The
  row's strong body face comes from a `DefaultTextStyle`, and a screen reader hears one switch or checkbox named by the
  row's words (the title, then the subtitle). Before, the title was a `String` and the subtitle a hint heard after a
  pause.
- A row in a `CyberdeckDataFrame` stands clear of its sides: `CyberdeckSwitchListTile`, `CyberdeckCheckboxListTile`
  and `CyberdeckRadioGroup`'s rows take a list row's inset there, their words and controls 16 in from both sides,
  where they touched the frame's edge and its corner clamps (since 0.1.0). The frame has no padding of its own, and
  its list rows already carried the inset. Among a form's fields the rows stand on the labels' edge, as before. The
  switch and checkbox rows take `contentPadding`, as Material's do. A test puts rows, fields and tiles in every
  frame and panel (data frame, card, dialog, bottom and side sheet, disclosure), left to right and right to left,
  and holds each 12 or more from both sides.
- `CyberdeckPaletteSwatch`: a palette as a settings choice shows it. It is a 40 by 16 cut plate of the palette's inks,
  the fill ink first and widest, edged and ruled in the ink of the words around it so every ink shows on any ground by
  night and by day, a chosen row's fill block too. It goes in a `CyberdeckRadioGroup`'s `secondaryOf`, a menu row or a
  segment, and says nothing to a screen reader (the row names the palette). The example's settings use it.
- The census of choices: `CyberdeckToggleGroup`, `CyberdeckSegmentedButton` and `CyberdeckChip` read as ui_core's
  `RawSegmentedButton` does (one choice as radios in a group, many as toggle buttons), with a test each.
- The main library re-exports the text input types Material's and Cupertino's text fields carry (`TextInputType`,
  `TextInputAction`, `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a `CyberdeckTextField`'s
  `keyboardType` and `textInputAction` need no import of `package:flutter/services.dart`.
- `CyberdeckBusRegistry`'s constructor is documented.

### Moving from 0.2

1. Raise the constraint to `cyberdeck_ui: ^0.3.0`.
2. Wrap a switch or checkbox row's words in a `Text` (`dart analyze` points at each; `dart fix` can't wrap an
   argument):

   ```dart
   // 0.2
   CyberdeckSwitchListTile(title: 'Sync to the cloud', subtitle: 'Every 15 minutes', value: sync, onChanged: setSync)
   // 0.3
   CyberdeckSwitchListTile(title: const Text('Sync to the cloud'), subtitle: const Text('Every 15 minutes'), value: sync, onChanged: setSync)
   ```

3. Give each `CyberdeckFileUpload` its `buttonLabel` (`'Choose file'` was the default), and its `subtitle` if it
   showed the default line.
4. Code that passes the twelve words is unchanged. Code that reads one as a `String` now reads a `String?`. An app
   that relied on an English default now gets the reader's word, or no placeholder for a select, a tag input or a date
   range: pass the words to keep them.
5. An import of `package:flutter/services.dart` kept only for `TextInputType`, `TextInputAction` or
   `TextCapitalization` beside `cyberdeck_ui.dart` is now unnecessary (`unnecessary_import`): remove it.

6. `MaterialApp(builder: (context, child) => CyberdeckHost(child: child!))` keeps working. To drop Material, build
   `CyberdeckApp(home: ...)` instead and remove the material_ui import.
7. Palettes: `CyberdeckThemeData.preset('acid', brightness)` is `CyberdeckThemeData.of(brightness)`; a picker over
   `CyberdeckThemeData.palettes` offers `CyberdeckThemeData.defaultPalette` and the app's own. For ice, magenta, toxic,
   amber or flare, copy its code from the docs site and give its themes to `CyberdeckApp(theme:, darkTheme:)`.
8. Rename `isDestructive:` to `isDestructiveAction:` on `CyberdeckDialog`, `CyberdeckActionSheetItem` and
   `CyberdeckMenuItem`; `selected:` and `onSelectionChanged:` to `value:` and `onChanged:` on
   `CyberdeckSegmentedButton`; `current:` and `onSelected:` to `selectedIndex:` and `onChanged:` on
   `CyberdeckPageDots`; `color:` to `value:` on `CyberdeckColorPicker` (`dart analyze` points at each).
9. `CyberdeckMedia`: rename `alt:` to `semanticLabel:`, and give the picture as a provider:

   ```dart
   // 0.2
   CyberdeckMedia(alt: 'Cover', image: Image.asset('assets/cover.webp'))
   // 0.3
   CyberdeckMedia(semanticLabel: 'Cover', image: const AssetImage('assets/cover.webp'))
   ```

10. Code that uses a face, `cyberdeckContrast`, `cyberdeckRegisteredFamily` or the inventory adds
    `import 'package:cyberdeck_ui/cyberdeck_parts.dart';` (or calls `RawPalette.contrastRatio`). A part of your own
    built on the parts library renames its `Deck` names to `Cyberdeck` and its `deck` names to `cyberdeck`.
11. Wrap each icon given to a destination, a menu item, an action sheet item, an empty state, a link or a toggle
    group in an `Icon` (`dart analyze` points at each):

    ```dart
    // 0.2
    CyberdeckDestination(icon: LucideIcons.library, label: 'Books')
    // 0.3
    CyberdeckDestination(icon: Icon(LucideIcons.library), label: 'Books')
    ```

12. A style that cut one corner alone, or two uneven ones, now draws them symmetric (a debug build says so once):
    give the mirror corner too, or pick a theme-wide `cuts` pattern.

## 0.2.0

- Requires ui_core 0.9.0, the API ui_core 1.0 keeps. **Breaking**, through the main library, which re-exports ui_core: its behaviours are named for what they do (`RawRadioGroupTraversal`, which a `CyberdeckRadioGroup`'s arrows go round by, was `RadioGroupKeyboardFix`; `RawTooltipFocusTrigger`, `RawTapTargetPadding`, `RawRoutePresentation` and `RawRoutePresentationScope` the same), and the rest of ui_core 0.9.0's list (its CHANGELOG, "Moving from 0.8").
- The main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do: an app's `Widget`, `Text` and `Column` come with `import 'package:cyberdeck_ui/cyberdeck_ui.dart';`.
- `cyberdeck_parts.dart` (for a part copied out of the package) and `cyberdeck_host.dart` follow semantic versioning with the main library, as ui_core's `host.dart` and `inventory.dart` do from 0.9.0. They export what they exported in 0.1.1: every helper in `cyberdeck_parts.dart` (the cut, the label, the radio group's traversal) is one a copied part needs.
- The README is on the family's template: desktop and phone pictures by night and by day, one install line (with lucide_icons_flutter) and a first app, what material_ui is, reading the theme, and the corner brackets at rest set apart from the keyboard's focus. The example, Shelf, opens the first book beside the list on a wide window.

### Moving from 0.1

1. Raise the constraint to `cyberdeck_ui: ^0.2.0` and run `dart fix --apply`: it renames ui_core's behaviours in every file that imports `cyberdeck_ui.dart`, `cyberdeck_parts.dart` or `cyberdeck_host.dart`.
2. By hand, where `dart analyze` points: ui_core 0.9.0's CHANGELOG lists the rest (a split button's or a scroll area's builder, `RawTreeController.expand`, `RawChartTable.xHeader`, dates without `DisplayFormat`).
3. An import of `package:flutter/widgets.dart` beside `cyberdeck_ui.dart` is now unnecessary (`unnecessary_import`): remove it, and `material_ui`'s too where a file uses none of Material's own names.

## 0.1.1

- The bar chart mirrors in RTL: the first bar stands at the reading start, the value axis at the reading start's side.
- The date picker and the date range picker open above their field, and above its label, when the calendar doesn't fit below it on a phone.
- A tooltip hides while its control is pressed and while the menu or popover it opens is open, so it never covers the menu.
- The combobox's and the tag input's open lists stand off their field and inside the panel's edge, as the select's does.
- The status strip's readouts ellipsize (the key first) in a narrow column, with the full words to the screen reader.
- A dialog's diamond stays on its title's first line when the title wraps.
- `CyberdeckListTile.action`: a control after the row's end with its own press and its own screen-reader node.
- Nothing of the phone bar shows on a pushed page once the bar has stepped away.
- A control in a labelled `CyberdeckFormField` is heard once: the label and the help or error drawn round it are silent and the control's node says them, where a screen reader read the label on its own and again on the control. A slider, a switch, a rating or a segmented button that names itself in the label's words is heard once too. A labelled `CyberdeckSelect`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker`, `CyberdeckTimePicker` or `CyberdeckNumberField` says its label once, on its control.
- The date pickers and the select say their value once, as their value, not in their name too.
- The night HUD grid's lines and reticles are lower, so a line beside a figure never reads as one of its strokes.
- `CyberdeckScaffold.header` takes the title style in capitals, so `Text('Shelf')` reads as the column's title.
- Keyboard focus pips take the words' ink (or the line's ink for words, where the words' ink is near the rest ink too) wherever the focus ink is the ink controls' corner locks carry at rest or near it: by night, and Ice and Amber by day. Focus never reads as rest.
- `CyberdeckSlider.label`: the value over the thumb while it is held, as Material's `Slider.label`.
- `CyberdeckRadioGroup.secondaryOf`: a widget after each option's words, as Material's `RadioListTile.secondary`; the example's palette setting shows each palette's swatches with it.
- Docs: the README's install names `lucide_icons_flutter` and `material_ui` and the release's version, and gains a section on reading the theme; `CyberdeckMeter`, `CyberdeckSegmentedButton`, `CyberdeckScaffold.navigatorKeys` and the switch and checkbox rows say more.

## 0.1.0

- Initial release of `cyberdeck_ui` on `ui_core` `^0.8.8`: flat, boxy cyberpunk controls with 45° bevelled corners sized to each part (`4`, `6`, `10`, `16`, `18`), condensed capitals, inverted fill-ink selection, and keyboard-only corner-pip focus.
- Full component coverage (88 of 89 inventory components, with `FloatingActionButton` deliberately absent in favor of flat bar/footer primary actions): actions, form inputs and locale-aware date/time/color pickers, adaptive navigation (`CyberdeckScaffold` bar/rail/sidebar, breadcrumbs, pagination, steps, command palette, menu bar), ruled data frames, tables, trees, timelines, dialogs, bottom sheets standing on the shell's navigation bar only on phones (covering a page's footer, or standing on the screen's foot when the bar is hidden; centered dialogs on tablet and desktop), side sheets, action sheets, menus, popovers, tooltips, toasts, banners, spinners, skeletons, meters, and five chart types.
- Six night-first palettes, each with a designed day edition: Acid, Ice, Magenta, Toxic, Amber, and Flare (`CyberdeckThemeData.palettes`), plus brand generation via `CyberdeckThemeData.from`.
- `CyberdeckEffects` on `CyberdeckThemeData.effects` and `CyberdeckHost.effects` with three presets (`full`, `quiet`, `plain`) and seven independent layer knobs (`grid`, `frameBrackets`, `connectors`, `hazardStripes`, `rulerTicks`, `sectionIndices`, `readoutCasing`), while keeping the identity core and all contrast, touch-target, and RTL invariants intact.
- Per-part corner customization via `RawStyle.corners` (`RawCorners`) held to `CyberdeckThemeData.shapeLimits` (`cornerFreedom: perCorner`, steps `none` to `extraLarge`), with `style.shape` taking precedence and the diamond radio preserving its fixed geometry.
- Works under `MaterialApp`, `CupertinoApp`, and `WidgetsApp`, across phone, tablet, and wide desk layouts (`1200+` two-column and list-detail views), LTR and Arabic RTL (bundled Noto Kufi Arabic), up to 200% text scale, and Reduce Motion.
