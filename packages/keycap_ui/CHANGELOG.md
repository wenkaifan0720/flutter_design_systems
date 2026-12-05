## 3.0.0

- **On ui_core 3.** keycap_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own: keycap_ui depends on `ui_core_host` and `ui_core_inventory` beside ui_core. Nothing keycap_ui draws or does changes. Take `keycap_ui: ^3.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **The imports your app changes.** `package:keycap_ui/keycap_host.dart` still carries the host layer (`package:ui_core_host/ui_core_host.dart` now) and `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` with it. An app that imported ui_core's `host.dart` or `inventory.dart` itself imports `package:ui_core_host/ui_core_host.dart` or `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.

## 2.2.0

- **Drive the carousel from your own pager.** `KeycapCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.1.3

- **A slider's cursor follows its state.** `KeycapSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.2

- Errors keep their red outline at the app’s stroke width. Disabled keys and wells fade the app’s outline, and a state-specific side or edge can supply its own colour.

## 2.1.1

- **Fields and tooltips take their size.** `KeycapTextField`, `KeycapPasswordField` and `KeycapSearchField` draw
  their well at their style's `fixedSize` and under its `maximumSize` (beside `minimumSize`, as before), at the
  start of a form that stretches its fields; a well drawn under 40 keeps a touch target of 40 round it.
  `KeycapTooltip` takes `fixedSize`, `minimumSize` and `maximumSize`, its width cap yielding to them. An app that
  sets none of these draws exactly as on 2.1.0.

## 2.1.0

- **Every part honours its style.** Each part reads every `KeycapStyle` slot it draws: its size (`fixedSize`,
  `minimumSize`, `maximumSize`), its outline (`shape`, `borderRadius`, `corners`), `side`, `padding`, `textStyle`,
  `iconSize` and `depth` or `shadows`, the constants it drew with now its defaults. `style:` wins over the theme's
  slot, which wins over the look's own. A slot a part can't apply is named in its documentation. An app that sets none
  of these draws exactly as on 2.0.0.
- **Choices at an app's size.** New theme slots `checkboxStyle`, `radioStyle` and `switchStyle`, each over
  `toggleStyle`, take a `fixedSize` (the switch's key grows with its slot) and a `shape`; a face drawn small keeps a
  touch target of 40 round it (`tapTargetSize` may raise it, never lower it).
- **Nested fills run concentric.** Under a shape an app gives a well, the fills inside it run concentric: a
  `KeycapListGroup`'s chosen row and its focus band (`KeycapNest`), a `KeycapMedia` picture, a `KeycapDisclosure`'s
  head and a switch's slot round its key take the well's radius less the inset, never below 0. A shape on the nested
  part's own `style:` still wins.
- **Helpers for an app's own parts** (in `keycap_parts.dart`): `keycapConstraints`, `keycapFaceSize`,
  `keycapShaped`, `keycapStyledOutline`, `keycapWellStyle`, `keycapInset`, `keycapOutset`, `keycapRadii` and
  `KeycapNest`, the ones the parts use.
- **Presets with range** (example): Studio 44 high keys, 22 choices, a 48 by 24 switch; Arcade a 28 checkbox rounded
  as an arcade button is, a 28 radio, a 64 by 32 switch; Console 40 high, 20 choices, a 44 by 22 switch; Retro 52
  high, 26 choices, a 60 by 30 switch; Low profile a 22 checkbox in a laptop key's squircle, a 22 radio, a 50 by 26
  switch. Keycap's own and Typewriter are unchanged. The README's "Sizes and shapes" shows the theme and one part.

## 2.0.0

- **2.0: make Keycap yours.** Every value Keycap draws is open, and a widget goes wherever words did. An app that sets
  nothing draws as on 1.0: the colours 1.0 picked by contrast while painting are roles of the default theme now
  (`KeycapColors.dangerOnKey`, `inkOutside`, `hintOnKey`, `toastAction`), holding the same values.
- **The look's signature, as options on the theme.** `profile:` (`KeycapProfile.classic`, the default, `.lowSculpted`,
  `.oem`, `.sa`, `.dsa`, `.xda`, `.chiclet`, or your own walls, bounds and `KeycapDish`: `.cylindrical`, `.spherical`,
  `.flat`); `legend:` for a key button's words (`KeycapLegendPlacement.centred`, the default, `.topStart`,
  `.bottomStart`); `finish:` (`KeycapFinish.smooth`, the default, `.pbt`, `.abs`, or any `sheen` and `grain`);
  `backlight:` (`KeycapBacklight.accent`, the default, `.off`, `.under`, `.legends`, in any `color` at any
  `strength`); and `shapeScheme:` (`keycapShapeScheme`: 6, 8, 12 and 16, round), whose corners, in any of ui_core's
  `RawCornerStyle`s, every cap, well and panel draws. Each lerps and takes part in `copyWith` and equality; the
  README's Make it yours shows them.
- **A style reaches the cap.** A style's `shape:` (any `OutlinedBorder`), `corners:`, `side:` and `overlay:` reach keys,
  wells and panels; 1.0 read a cap's fill, foreground and edge alone. `KeycapFace` takes a `shape`, an `edgeWidth`, a
  `dish` and a `finish`, and `KeycapPanel` a `shape`. A cap's back wall takes a colour of its own
  (`KeycapCapColors(back:)`, `KeycapFace.back`), so a key set in a metal ring is metal all round; given none, it is the
  top's plastic catching the light, as on 1.0.
- **Words as widgets.** Every label, title, message and list of words takes widgets: a `Text` is set in Keycap's type
  and centred on its capitals as before, any other widget is laid out as given, in the part's text style and icon
  colour. Fields add `label:`, `hint:`, `helper:` and `error:` widgets beside their strings; parts whose words a widget
  may carry take a `semanticLabel`; `KeycapTooltip` takes a `richMessage` beside `message`, now optional; the charts,
  `KeycapCombobox` and `KeycapCommandPalette` take an `empty:` widget; `KeycapTree`, `KeycapReorderableList` and
  `KeycapRadioGroup` take an `itemBuilder`.
- **A style for every part.** `KeycapThemeData` gains a slot for each part that had none (`spinnerStyle`,
  `skeletonStyle`, `statusViewStyle`, `emptyStateStyle`, `dividerStyle`, `contextMenuStyle`, `menuBarStyle`,
  `commandPaletteStyle`, `breadcrumbStyle`, `paginationStyle`, `stepProgressStyle`, `pageDotsStyle`, `toolbarStyle`,
  `kbdStyle`, `disclosureStyle`, `timelineStyle`, `treeStyle`, `reorderableListStyle`, `swipeActionsStyle`,
  `scrollAreaStyle`, `splitViewStyle`, `carouselStyle`, `refreshStyle`, `navigationRailStyle`, `sideNavigationStyle`,
  `screenStyle`, `pageTitleStyle`, `switchListTileStyle`, `mediaStyle`, `paletteSwatchStyle`, `dropZoneStyle`,
  `colorPickerStyle`, `wheelPickerStyle`), and each of those parts takes `style:`; `KeycapScaffold(style:)` reaches its
  bar, rail or column, and a menu's lit row takes its style's `overlay`. Each part's `style` doc ends with the slots
  it reads ("Reads only …").
- **Nothing is held to a band or moved to meet a ratio.** `KeycapColors.from` keeps the accent it is given (its legend
  white or ink, whichever stands further from it; its words and focus its hue at a set tone), and with
  `KeycapThemeData.from` takes `modifier:`, which tints the modifiers as `alpha:` tints the letter keys. A toast keeps
  the duration it is given (4 s, and 10 s with an action, stay the defaults), and `persist: true` keeps it until it is
  closed. The text-size caps are parameters: `maxTextScale` on `KeycapNavigationBar`, `KeycapNavigationRail` and
  `KeycapScaffold` (1.3) and on `KeycapAvatar`, `KeycapAvatarGroup` and `KeycapCalendar` (2); null lets the words grow
  in full. The tap floors are the theme's `tapTargets` (`RawTapTargets.fallback`, 40 and 24, by default).
- **Pictures of your own.** `KeycapAvatar(image:)` and `KeycapMedia(image:)` take any `ImageProvider`; the slot id is
  optional on `KeycapMedia`.
- **ui_core 2.0's ways in.** `from(typeface:)` and `KeycapTextTheme.from(typeface:)` take an app's face as one
  `RawTypeface` (`KeycapTextTheme.rubik` is Keycap's), handed on in a `RawTypefaceScope`. `glyphs:` draws every
  system glyph by role (`KeycapThemeData.lucide`, the default; `KeycapGlyph` names the look's own roles, and
  `keycapGlyph(context, role)` draws one). `motion:` holds Keycap's springs as `KeycapMotion` tokens of ui_core's
  `RawMotion` (`.standard`, `.off`; `press`, `release`, `latch`, `colour`, `panel`, `sheet` and `theme`), and
  `AnimatedKeycapCap(motion:)`, `KeycapSpringValue(spring:)` and `KeycapSpringColor(darken:, lighten:)` take one.
  `extensions:` carries an app's own tokens (`theme.extension<T>()`). A style reaches its key's `shadows` (cast on
  the case in place of its own), `depth` (how tall its walls stand and how far it travels; 0 is a flat key),
  `backgroundBuilder`, `foregroundBuilder`, `mouseCursor`, `iconColor`, `alignment`, fixed, minimum and maximum
  sizes, `tapTargetSize` and `motion`, and its `borderRadius` is cut in the theme's corner style; `KeycapFace` takes
  `depth` and `shadows`. `KeycapButton.styleFrom` tones plain colours the way a key's move (`KeycapStateTones`).
  `KeycapColors.from(ground:)` and `KeycapThemeData.from(ground:)` set the case, its wells, pages and words
  following it. Menu entries, commands, split and swipe actions and table columns draw ui_core's `labelWidget`.
- **Six presets as code**, each a style and a palette: the style sets everything but the colours on whatever colours
  it is given, by day or by night, so it can be worn in any palette, and the palette gives the preset's own, its case
  and its light among them. Studio, Arcade, Console, Retro, Low profile and Typewriter each stand on a case of their
  own (stone, near-black, slate, putty, silver and sand) and between them show every profile's dish, legend placement,
  finish and backlight; in the README and in the example's `lib/presets/keycap_presets.dart`.
- **A metal ring is metal.** A cap with a back wall of its own (`KeycapCapColors(back:)`, Typewriter's nickel ring)
  draws its front rim in its own colour, taking none from the cap's top.
- Requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks): on a desktop, a `KeycapScrollArea` shows one scroll bar,
  the look's, under `KeycapApp` and under another app with `KeycapHost`.

### Moving from 1.x

`dart fix --apply` moves `KeycapTheme.tapTargets` to `RawTapTargets.fallback` (a theme's own floors are
`KeycapTheme.of(context).tapTargets`). The rest change a type or remove a value, so the analyzer names every line to
change. Like ui_core 2.0's, Keycap's fix data drops what no longer applies: 0.3.0's field renames (`label:` to
`labelText:` and its kin) are gone, since `label:`, `hint:`, `helper:` and `error:` are 2.0's widget slots, and
ui_core's renames of 0.4.0 to 0.9.0 left with ui_core 2.0.

- **Strings to widgets.** Wrap the words in `Text`:
  - `label:` on `KeycapSegment`, `KeycapToggleOption`, `KeycapSplitButton`, `KeycapTag`, `KeycapChip` (positional),
    `KeycapCrumb` (positional), `KeycapDestination`, `KeycapSelectItem`, `KeycapSheetAction`, `KeycapTableColumn`,
    `KeycapMeter` (and `valueLabel:`), `KeycapKbd` (positional) and `KeycapDropZone` (and `buttonLabel:`, `hint:`);
    `legend:` and `subLegend:` on `KeycapLegendKey`; `KeycapFieldLabel`'s positional words, whose field `text` is now
    `label`.
  - `title:` on `KeycapListTile`, `KeycapSwitchListTile`, `KeycapAppBar`, `KeycapDialog`, `KeycapSheet`,
    `KeycapSideSheet`, `KeycapActionSheet`, `KeycapDisclosure`, `KeycapBanner`, `KeycapStatusView`,
    `KeycapEmptyState` and `KeycapTimelineEntry`, and on `showKeycapBottomSheet`, `showKeycapSideSheet`,
    `showKeycapActionSheet` and `showKeycapToast`.
  - `subtitle:`, `message:`, `trailingText:`, `value:`, `detail:`, `time:`, `cancelLabel:` and `actionLabel:` on the
    same parts; `KeycapListGroup`'s `header:` and `footer:`; `KeycapSectionHeader`'s and `KeycapPageTitle`'s positional
    words; `showKeycapToast`'s message; `KeycapWheelPicker`'s `separator:`.
  - `KeycapShortcut(keys:)`, `KeycapStepProgress(steps:)` and `KeycapTable(rows:)` take lists of widgets:
    `keys: [Text('Ctrl'), Text('N')]`; `KeycapDescriptionList(items:)` takes `({Widget term, Widget value})`.
  - `emptyLabel:` on the charts, `KeycapCombobox`, `KeycapCommandPalette` and `showKeycapCommandPalette` is `empty:`, a
    widget.
  - Code that read words back reads the widget: `(tag.label as Text).data`.
- **`backlight:`** is a `KeycapBacklight`: `true` is `KeycapBacklight.accent` (1.0's light) and `false` is
  `KeycapBacklight.off`.
- **A style's `shape`, `corners`, `side` and `overlay`** now reach keys and wells: a style shared with parts that set
  them changes the keys too; leave them out of it to keep 1.0's keys.
- **`KeycapColors.from(accent:)`** uses the accent as given: 1.0 moved it in tone until its legend read. Pass the shade
  you want.
- **A toast's `duration`** is used as given: 1.0 lifted one under 4 s (10 s with an action). Pass none for those.
- **`KeycapMedia.slotId`** is a `String?`, and the parts library's `KeycapMenuRow` and `KeycapValueCap` take a widget
  label.
- **An app's face is one `RawTypeface`.** `KeycapThemeData.from(fontFamily:, fontPackage:, fontFamilyFallback:)` and
  `KeycapTextTheme.from(family:, package:, fallback:)` take `typeface: RawTypeface(family: 'Inter', package:
  'my_fonts', capHeight: 0.728, fallback: ['Noto Sans'])`. A copied part's `RawCapCenter` reads the cap height from
  the scope `KeycapTheme` sets (`KeycapTextTheme.rubik.capHeight`, 0.7, for Keycap's own).
- **`KeycapMotion` is a set of tokens on the theme.** The statics `KeycapMotion.press`, `.release`, `.latch`,
  `.colour`, `.panel` and `.sheet`, records of a damping ratio and a stiffness, are fields of
  `KeycapTheme.of(context).motion`, each a `RawMotion` (`RawMotion.spring(dampingRatio: 1, stiffness: 3000)` for a
  press); `KeycapMotion.springOf(token)` gives any token's spring. `KeycapSpringValue.spring`,
  `KeycapSpringColor.darken` and `.lighten` take a `RawMotion`.
- **ui_core 2.0's names.** `RawSwipeAction(destructive:)` is `isDestructiveAction:`, an input decorator's `invalid`
  is `isError`, and a shell destination's icon is a widget.

## 1.0.0

- **1.0.** Keycap's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. It needs
  ui_core 1.0.0 (and ui_core_test 1.0.0 in tests), the first stable ui_core, whose API is 0.9.0's.
- **KeycapApp.** `KeycapApp` (and `KeycapApp.router`) is a `WidgetsApp` with Keycap installed, as `CupertinoApp` is
  Cupertino's: one import draws an app, with no Material app around it. It mounts a `KeycapHost` over its navigator,
  pushes every page on a `KeycapPageRoute` (Keycap's page motion, the iOS swipe back included), and gives every part
  its words (ui_core's `RawWidgetsLocalizations`) and each language its reading direction. It takes `WidgetsApp`'s
  parameters and Keycap's `theme`, `darkTheme`, `brightness` and `density`. The example, the gallery and the
  README build on it. `KeycapPage` takes `fullscreenDialog`, `arguments` and `restorationId`, as `MaterialPage`
  does.
- **One colourway in the package, and yours.** The package carries Keycap's own, classic
  (`KeycapThemeData.light()`, `dark()`, `of(brightness)`), and `KeycapThemeData.from` for colours of your own.
  `KeycapThemeData.presets`, `KeycapThemeData.palettes`, `KeycapThemeData.preset`, `KeycapColors.preset` and
  `KeycapHost.palette` leave it. The other five colourways (retro, sage, rose, lilac, ocean) are on the docs site as
  code to copy, each built through `from`, which the package's tests run every part in.
- **A face's fallbacks.** `KeycapThemeData.from(fontFamilyFallback:)` names the faces for the scripts an app's face
  lacks (its Arabic or CJK face), with or without `fontFamily`; it took `copyWith(textTheme: KeycapTextTheme.from(colors,
  fallback:))`.
- **A colourway swatch.** `KeycapPaletteSwatch(palette)` draws a colourway (a `RawNamedPalette`) beside its name in
  a settings choice: a key's square banded in the colourway's keys (the accent, the modifier, the alpha) as they
  show by day or by night, edged in the theme's supporting ink (`inkMuted`) so it keeps its edge on every ground
  (3:1 or more against the case, a well, a page, a chosen row and a panel, by day and by night). It takes an icon's
  size where it stands (the ambient `IconTheme`, else 24), so it goes in a `KeycapListTile`'s `leading` or where an
  icon goes; a screen reader hears the name beside it. The example's settings use it.
- **Toasts stay long enough to read.** `showKeycapToast` holds a toast 4 seconds at least, 10 with an action key,
  long enough to read it and reach the key; a shorter `duration` is held to that (null still keeps it until closed).
- **A press settles within 150 ms.** A key's return, a latch and a colour change ride a stiffer critically damped
  spring (`KeycapMotion.release`, `latch` and `colour` at 2200, were 1700, 1300 and 1400): each comes within 1% of
  where it goes by about 142 ms, where they took up to 195. A press (`KeycapMotion.press`, 3000) already did.
- **A tree's rows are a finger's target.** A `KeycapTree` row is 40 tall at least at every density (at compact, a
  desktop's, it stood 36) and grows with its words, and its disclosure is a 40 square, the family's least target.
- **A dialog's words scroll.** A `KeycapDialog` shown with `showKeycapDialog` whose words are taller than the screen
  scrolls them between its title and its keys, which stay on the screen; the words ran off its foot. Shown at rest in
  a page it takes its words' height, as before.
- **A scroll area shows one bar.** On a desktop the app's scroll behaviour drew its own bar beside
  `KeycapScrollArea`'s slot and cap; the scroll area now turns it off for its view, under `KeycapApp` and under a
  `KeycapHost` in another app.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as
  material_ui's and cupertino_ui's text fields do: a field's `textCapitalization` or `textInputAction` no longer
  needs a services import (`dart fix --apply` drops one that showed only these: `unnecessary_import`).
- **Figures in the reader's digits.** A badge's count and its "99+", an avatar stack's "+3", a page key's number, a
  step's number, and a progress bar's and a spinner's share are written through ui_core's `formatDecimal` and
  `formatPercent`, as the pickers' digits already were: Arabic's digits in Arabic. English reads as before.
- **Words in the reader's language.** A one-time code field's name (`KeycapOtpField.semanticLabel` when null) is
  ui_core's `oneTimeCodeLabel`. In another language than English, an empty date picker says ui_core's
  `datePickerHelpText`, a time picker its `timePickerDialHelpText` and a range picker Material's
  `dateRangePickerHelpText`; a table's select-all box is heard as Material's `selectAllButtonLabel`, a row's box
  as the row's name, a carousel's keys as ui_core's `previousPageTooltip` and `nextPageTooltip`, and an avatar
  stack's rest as "+3". English keeps Keycap's words ("Choose a day", "Select every row on the page", "Previous
  slide", "and 3 more").
- **Retyped:** `KeycapDatePicker.hintText`, `KeycapDateRangePicker.hintText` and `KeycapTimePicker.hintText` are
  `String?`; null gives the words above. An app that passed its own words is unchanged.
- `KeycapDropZone.buttonLabel` is a `String?`: null is "Choose a file", as before; give the key's words for what it
  chooses (Add a photo, Choose a recipe card), in the app's language.
- **The helpers Keycap's parts are built from are in the parts library.** A part copied out of the package to make
  your own compiles on public API alone: `keycap_parts.dart` now exports what the parts reach for, the small key
  (`KeycapSmallKey`), the springs a value and a colour ride (`KeycapSpringValue`, `KeycapSpringColor`), a group's
  radios (`KeycapGroupRadios`, `KeycapGroupRadio`), a row's toggle (`KeycapRowToggle`) and a list's type-ahead
  (`KeycapTypeAhead`).
- **Breaking: the main library keeps to what an app builds with.** The building blocks a copied part reaches for
  leave `keycap_ui.dart` for `keycap_parts.dart`, the library for customising a copied part: `KeycapToggleKey`,
  `KeycapRowKey`, `KeycapValueCap`, `KeycapMenuReveal`, `KeycapMenuPanel`, `KeycapMenuRow`, `KeycapStyleFace`,
  `keycapLatchTravel`, `keycapKeepInView`, `showKeycapSheet` (`showKeycapBottomSheet` is the one entry point an app opens a sheet by),
  and the font's `keycapFontPackage`, `keycapRegisteredFamily` and `keycapCapHeightFactor`. `KeycapCap`,
  `KeycapWell`, `KeycapPanel` and `keycapKeyFace`, for a part of your own in the look, stay.
- **Breaking:** `keycapContrast` leaves the package: ui_core's `RawPalette.contrastRatio` measures the same. The
  gallery's part inventory (`keycapInventory`, `keycapInventoryHeights`) leaves it too, and
  `KeycapThemeData.h1` and `body`, generated pages' names, give way to `textTheme.title` and `textTheme.body`.
  `KeycapThemeData.capHeightFactor` gives way to `keycapCapHeightFactor` (in `keycap_parts.dart`), the one name
  for the face's cap height.
- **Breaking: glyphs are widgets.** Every part that shows an app's glyph takes a `Widget` (an `Icon`, an SVG, a
  painted mark), sized and inked through `IconTheme`, where it took `IconData`, as its buttons and icon buttons
  already did: `KeycapDestination.icon`, `KeycapToggleOption.icon`, `KeycapChip.icon`, `KeycapDropZone.icon`,
  `KeycapTag.icon`, `KeycapStatusView.icon`, `KeycapEmptyState.icon`, `KeycapSheetAction.icon`, `KeycapSmallKey.icon`
  and `KeycapTree.iconOf`. The host's `KeycapTab` keeps `IconData`, as ui_core's `ShellAction`.
- **Breaking: a keycap's corners are the look's.** A `RoundedRectangleBorder` in a style's `shape` rounded a key's
  face but not its walls or its focus band, and a well's floor but not its rim, which the README's "corners are
  fixed" did not say. A key's and a well's corners now hold to Keycap's profile whatever `shape` or `corners` a
  style gives; a well takes its own `radius`.
- **Breaking:** `KeycapSideSheet.side` (an `AxisDirection`) is `edge`, a `RawSheetEdge` as `showKeycapSideSheet`
  takes: `start` or `end` of the reading direction, so a sheet stands on the same side of the text in Arabic as in
  English.
- **Breaking:** `KeycapRangeSlider.semanticFormatterCallback` is `valueText`, as `KeycapSlider`'s, and
  `KeycapOtpField.isError` is `invalid` (`dart fix --apply` renames both). `KeycapKbd`'s `label` is a `String`:
  a key cap with no words to print had nothing to show.

### Moving from 0.7

1. Raise the constraint to `keycap_ui: ^1.0.0` (and `ui_core: ^1.0.0` where the app names ui_core itself).
2. Build the app on `KeycapApp`: `KeycapApp(theme:, darkTheme:, brightness:, home:)` in place of
   `MaterialApp(builder: (context, child) => KeycapHost(...), theme: ThemeData(pageTransitionsTheme: ...))`; drop the
   material_ui import and `GlobalMaterialLocalizations` (give `supportedLocales: RawWidgetsLocalizations.supportedLocales`
   for ui_core's 30 languages). An app that keeps its `MaterialApp` keeps `KeycapHost` in its `builder:`.
3. A colourway other than classic: build it with `KeycapThemeData.from` and hand the two themes to
   `KeycapApp(theme:, darkTheme:)` (or `KeycapHost(theme:, darkTheme:)`); the docs site's Colour page has retro, sage,
   rose, lilac and ocean as code to copy. A stored colourway id is the app's to map to a theme.
4. Code that uses a name listed above as leaving the main library imports `package:keycap_ui/keycap_parts.dart` (it
   holds the main library too); `showKeycapSheet(context: c, builder: b)` is
   `showKeycapBottomSheet(context: c, builder: b)` where the builder's sheet is the whole panel.
5. Wrap each glyph handed to a part in an `Icon`: `KeycapDestination(icon: const Icon(LucideIcons.notebook), label:
   'Notes')`; a tree's `iconOf` returns one (`iconOf: (node, open) => Icon(node.glyph)`). `dart analyze` names each
   place ("The argument type 'IconData' can't be assigned to the parameter type 'Widget?'").
6. `KeycapSideSheet(side: AxisDirection.right)` is `KeycapSideSheet(edge: RawSheetEdge.end)` (left-to-right; `left`
   is `start`).
7. Run `dart fix --apply` for `semanticFormatterCallback` and `isError`. Replace `keycapContrast(a, b)` with
   `RawPalette.contrastRatio(a, b)`, `theme.h1` / `theme.body` with `theme.textTheme.title` /
   `theme.textTheme.body`, and `theme.capHeightFactor` with `keycapCapHeightFactor` (from `keycap_parts.dart`).
8. Code that read a date or time picker's `hintText` as a `String` reads a `String?`.

## 0.7.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0.
- **One import draws an app.** The main library re-exports `package:flutter/widgets.dart`, as material_ui and
  cupertino_ui do: `Widget`, `StatelessWidget`, `SizedBox` and the rest of Flutter's widgets layer come with
  `package:keycap_ui/keycap_ui.dart`. A file that imports both may drop its widgets import (`dart fix --apply` does:
  `unnecessary_import`).
- **The host and parts libraries follow semver** with the main library, as ui_core's `host.dart` and
  `inventory.dart` do from 0.9.0: `keycap_host.dart` and `keycap_parts.dart` no longer say they may change in any
  version. Until 1.0.0 a minor release may break any of the three, and says how to move. Both export what they did in
  0.6.3.
- **Breaking:** the behaviours Keycap passes on from ui_core take their 0.9.0 names: `RawRadioGroupTraversal` (was
  `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (`RawTooltipFocusFix`), `RawTapTargetPadding`
  (`TapTargetPadding`), and in the host library `RawRoutePresentation` and `RawRoutePresentationScope`
  (`RoutePresentation`, `RoutePresentationScope`), which the main library now carries too. `RawForm.onSubmit` is
  `onSubmitted` and `RawFocusShown.focused` is `onFocusChange`. ui_core 0.9.0's CHANGELOG lists its other changes.
- A select or a date picker in a labelled `KeycapField` is heard once: one whose `semanticLabel` says the field's
  label is no longer read as "Format, Format". A required one still says it is required.
- A warning tag is told from a tag with no tone: a warning prints in the words' own ink, so a `KeycapTag` with
  `tone: KeycapTone.warning` and no `icon` now carries the warning glyph, as a banner does. `tone`'s doc said the
  untoned tag prints in the muted ink; it prints in the words' ink, and the doc now says so.
- `KeycapRadioGroup.secondaryOf`: what shows after a choice's words, as `RadioListTile.secondary` does (a palette's
  swatches). A screen reader hears the words alone, and a press on it chooses the choice.

### Moving from 0.6

1. Raise the constraint to `keycap_ui: ^0.7.0` and run `dart fix --apply`. It renames the five classes,
   `onSubmit` and `focused` above in every file that imports Keycap's main, parts or host library, and drops an
   import the main library now covers. It leaves a name in a `show` or `hide` list, in a `const` creation or an
   `is` test, in Markdown and in comments: rename those by hand, where `dart analyze` names each.
2. Code that builds on ui_core's own parts takes ui_core 0.9.0's hand edits (its CHANGELOG, "Moving from 0.8"): a
   split button's `buttonBuilder` and a scroll area's `frameBuilder` read their details and states, a tree
   controller's `setExpanded` is `expand` and `collapse`, a chart table names its `xHeader`.

## 0.6.3

- Requires ui_core 0.8.8 (ui_core_test 0.6.3 for the checks). On a phone a date's sheet covers the page's foot and
  stands on the navigation bar, as a modal sheet does; it stopped above the foot, the dimmed Save key showing under
  it. A swiped row is cut at its start, so its title no longer shows on the well's wall.
- `KeycapSegmentedButton`: keys too wide for one row reflow onto as few rows as hold them, the rows balanced (four
  keys: two and two; five: three and two), and below 600 each row shares the row's width. Before, they wrapped as
  they came: a Density row at 390 (Auto, Compact, Comfortable, Standard) stood three and one, the first
  row short of the edge and Standard alone. A row that fits stays one row.
- `KeycapScreen`: a hairline under its top bar shows while the page is scrolled under it, as Material's app bar
  marks a scrolled page; at the top the bar and the page stay one surface. Before, scrolled rows were cut straight
  off at the bar's edge, with nothing to show more lay above.
- `KeycapListGroup`: the rules beside a lit (selected) row run wall to wall, as its tint does. They were inset, so
  the tint showed a 1 px step at each end.
- `KeycapHost`: `density`, how tight the keys stand in the themes it builds from its palette (by the platform when
  null). Its doc says which theme it gives by day and by night.
- `keycapLoadFonts` loads the Lucide icon font the parts draw with, as well as Rubik, so no icon arrives late.
- `KeycapTextField`'s doc says what `reset()` does with a controller: it clears the errors and the field's saved
  value; the text stays the controller's, so to empty the field, clear the controller.
- README: one list of localization delegates (ui_core's and material_ui's), and that an app on material_ui needs no
  `flutter_localizations`; the example lists the same. The form clears after a save, and a line says how to check
  as the reader types (`autovalidateMode`).

## 0.6.2

- `KeycapTooltip`: over a key whose menu or popover is open, no tooltip opens at all (it had opened an empty one).
  On Flutter 3.50, whose `RawTooltip` dismisses open tips before anything else hears Escape, the empty tip took
  the first Escape after a pointer came back over the key, and the menu stayed open. The key keeps its focus, press
  and hover as the tooltip comes and goes. As before, a mouse resting on the key when its menu closes brings no
  tooltip back until it leaves and returns, and a screen reader still hears the key's name. Its docs say where
  it goes over a menu's or a popover's key: in their `builder`, round the key.

## 0.6.1

- Requires ui_core 0.8.5 (ui_core_test 0.6.2 for the checks).
- `KeycapSwitch`, `KeycapCheckbox` and `KeycapRadio` keep their own size in any parent, as Material's do: under a
  `KeycapField` in a stretching column (the README's form) each stands at the field's start, and only its own key
  takes a press. A switch had stretched to the column's width, its key stopping a key's width along the slot.
- `KeycapColors.info`, a note's ink, stays apart from the accent's words in every colourway: the classic's cobalt, or
  the ocean's teal where the key itself is cobalt or near it (classic, lilac). A note (a tag, a banner, a toast in
  `KeycapTone.info`) had been drawn in the accent's ink in five colourways, so it read as a link or a choice. A brand's
  theme from `KeycapThemeData.from` takes the same rule.
- A part's corners stay fixed: a style's `corners` (ui_core 0.8.5's `RawCorners`) leaves them as they are, since a
  keycap's profile is the look.
- The README's form shows a switch in its field, and its colours section says which tones stay apart from what.

## 0.6.0

- Requires ui_core 0.8.2.
- **Breaking:** `KeycapSelect.maxWideWidth` is removed: a select, a date, range and time field take their column's width at every width, as a text field does (they stood at most about 336 wide from 600 up), so a form's fields stand on one edge. A date field's month keeps seven days' width, at the field's start.
- **Breaking:** `KeycapCalendar.dayExtent` is removed, as 0.5.0 said: read `RawTapTargets.of(context).touch`. `dart fix` has no move for it, since the floor needs a `BuildContext`.
- `KeycapScaffold` stands on ui_core's `RawAdaptiveShell` at every width: the row of places under 600, the rail to 1024, the side column past it (`KeycapScaffold.modeFor`; `modeForWidth` picks others). On a phone a screen reader hears the places as tabs, the current one selected (they were plain buttons there). `KeycapScaffold.branches` keeps a stack per place: a pushed page keeps the rail or the side column while the phone's row steps away, and back pops the place's stack (`navigatorKeys`, `backBehavior`, `hideBarOnPush`).
- `KeycapHost.palette` builds both appearances from one of `KeycapThemeData.palettes`, the six colourways as ui_core's `RawNamedPalette`s (id, label, and the accent, a modifier and an alpha as swatches by day and by night) for an app's colourway picker.
- `KeycapColors.info`, the information tone, and `KeycapTone.inkIn`: a note's ink stays apart from a success's, the accent's and a warning's in every colourway (in sage the info tone was the success green); tags and banners read it.
- `KeycapScreen`'s footer stands on the body's column (`maxWidth`, at the page's start), so a form's Save key ends where its fields do; on a desk it stood at the window's far edge.
- `KeycapTextField` takes `validator`, `onSaved` and `autovalidateMode`, as `TextFormField` does: in a `RawForm` (or a `Form`) it checks with the form, its error under it with the well's edge in the danger colour, and takes the focus when it is the first one wrong.
- `KeycapFormat.date`: one medium date with the year in the reader's language, "Nov 14, 2026" in English, as the date field writes its day.
- A date, range or time field reads its label once: the label names the field, and `semanticLabel`, when given, replaces it (both were read).
- On a phone a menu, a popover and a hover card keep inside the page's margin (they opened 8 px from the screen's edge).
- By night, a destructive key's words and a date, range or time field's hint read 4.5:1 on their key in every colourway: they take the nearest tone of the danger ink and of the quiet ink that reads there (3.7:1 at worst before).
- A glyph beside a key's words, a tag's and a segment's glyph grow with the reader's text, and a `KeycapAvatar`'s face with its letters up to twice its side.
- The example is an app to copy (`example/lib/main.dart`, Shelf): `KeycapHost` with light, dark or the platform's appearance and a colourway, `KeycapScaffold.branches` with three places, a list that pushes a page and its dialog, a form that checks its fields with a date, and settings showing each colourway's swatches, in the device's language; on a desk its list and form keep to one column 720 wide. The gallery (Jotter and every part's page) runs with `flutter run -t lib/gallery.dart`.
- The README builds an app: the install line names `lucide_icons_flutter` beside `material_ui`; `KeycapHost` as the one mount, a list and its page, a dialog that pops with its answer, a checked form with a date, the colourway picker and `KeycapScaffold.branches`; a Building blocks table; labels and density stated. Every Dart block in it compiles as written (ui_core_test's `DesignReadmeCheck`).

## 0.5.0

- Six colourways, each by day and by night: `classic` (the default), `retro`, `sage`, `rose`, `lilac` and `ocean` (`KeycapThemeData.presets`, `KeycapThemeData.preset`, `KeycapColors.preset`). The example's Foundations shows them.
- Requires ui_core 0.7.1. Parts take ui_core's touch floor, 40 by 40 (was Keycap's own 48 under a finger and 44 elsewhere), or an app's `RawTapTargetScope`: calendar days, a slider's cap, page dots' strip (was 44), a reorderable row's grip and the close key in a sheet's head. `KeycapCalendar.dayExtent` is deprecated: read `RawTapTargets.of(context).touch`.
- `KeycapTagInput`'s tags and `KeycapBreadcrumb`'s places lay out in `RawChipGroup`: a tag input's runs stand 40 apart (were 48 under a finger), and a run of tags sits as far in from the well's top as from its start.
- Below 600 wide, `KeycapDatePicker`, `KeycapDateRangePicker` and `KeycapTimePicker` open in a sheet, the month and the wheels the sheet's width; from 600 they open over the keyboard as before. On a phone the month had opened narrower than the field, over the labels round it.
- `KeycapTimePicker`'s AM and PM keys share a row of their own above the done key, each half its width (they had stood at their words' widths beside the done key).
- A calendar's days outside the month stand 3:1 in a quiet tone of their own (were 2.4:1 by day).
- `KeycapThemeData.from` and `KeycapColors.from` work out their colours with ui_core's `RawPalette` (`RawAccentRule.named`): the accent's words read 4.5:1 on the case, the wells, the pages, a chosen row and the panels; a cream `alpha` tint keeps its night alphas a warm graphite. A toast's action takes the nearest tone of the accent that reads on the toast. `keycapContrast` is `RawPalette.contrastRatio`.

## 0.4.3

- `KeycapTimePicker`'s wheels keep hours before minutes, left to right, under a right-to-left `Directionality` too, as Material's time picker keeps them and as the key above them reads the time ("٩:٠٥"). In Arabic the hour's wheel stood on the right, so the chosen row read "٠٥ : ٩" under a key reading ٩:٠٥. The half day's keys keep the reading side. Left-to-right drawing is unchanged.

## 0.4.2

- Requires ui_core 0.6.1.
- `KeycapTimePicker` writes its time and its wheels' hours and minutes in the app's digits, through ui_core's `formatHour` and `formatMinute` (`RawTimeFormatting`), as Material's time picker does through `MaterialLocalizations.formatHour`: in Arabic 09:05 reads ٠٩:٠٥ on the 24-hour face and ٩:٠٥ ص on the 12-hour one, in Persian ۹:۰۵. They were written in Western digits in every language. The face is still the platform's choice (`MediaQuery.alwaysUse24HourFormat`), and on the 12-hour face the hour is the hour of the half day in every language. English reads as before.
- `KeycapPagination`'s page keys write their pages in the app's digits (ui_core's `formatDecimal`), as their spoken names and a phone's "3 of 12" already did.

## 0.4.1

- A toast stands above `KeycapScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons, and as it already stands above `KeycapScaffold`'s tab bar. It stood over the page's keys.

## 0.4.0

- Requires ui_core 0.6.0. The kit's names the look shows take ui_core 0.6.0's `Raw` names (`RawWidgetsLocalizations` for `DesignLocalizations`, `RawCalendarController` for `DesignCalendarController`, `RawOverlayAnchor` for `DesignOverlayAnchor`, and the rest); the old names still compile, deprecated, and `dart fix` moves them.
- Under a finger a calendar's day is as tall as the look's floor, 48 (`KeycapTheme.tapTargets`), so the month's grid closes up, in `KeycapCalendar` and the date pickers; with a mouse it stays 44.
- The day numbers in `KeycapCalendar` and the date pickers come from ui_core's calendar (`RawCalendarDayDetails.label`), in the app's language and digits, as before.
- A `KeycapTooltip` on the key that opens a `KeycapMenu` or a `KeycapPopover` stays away while the menu is open, so a pointer back over the key no longer lays its name over the menu's rows.
- `KeycapLegendKey`'s legend takes a second line where one can't hold it (a long legend in Arabic on a phone), the key growing by it, its icon on the first line and its value standing clear below it. Before, it was cut short. Keys in a row that should stand equally tall take the row's height (`IntrinsicHeight` and `CrossAxisAlignment.stretch`), as Material's cards do.
- `KeycapLegendKey`'s value reads at 4.5:1 on its key by night too (4.8:1; it was 4.4:1): it stands a quarter of the way from the legend's ink to the key's top, not three tenths.

## 0.3.0

- Needs ui_core 0.5.1.
- **Breaking:** parameters and fields take the names Flutter's widgets give the same jobs. `dart fix --apply` moves each call and read below; the old names are gone.
- Fields: `label`, `hint`, `helper` and `error` are `labelText`, `hintText`, `helperText` and `errorText`, as on `InputDecoration`: `KeycapTextField`, `KeycapPasswordField`, `KeycapInputGroup`, `KeycapSelect`, `KeycapCombobox`, `KeycapTagInput`, `KeycapDatePicker`, `KeycapDateRangePicker`, `KeycapTimePicker`, `KeycapSearchField`, `KeycapFieldMessage`, `KeycapCommandPalette` and `showKeycapCommandPalette`. `KeycapInputGroup`'s `prefix` and `suffix` are `prefixText` and `suffixText`.
- `KeycapHost`: `light` and `dark` are `theme` and `darkTheme`, as on `MaterialApp`.
- `KeycapScaffold`, `KeycapNavigationBar`, `KeycapNavigationRail` and `KeycapSideNavigation`: `onSelected` is `onDestinationSelected`, as on `NavigationBar`.
- `KeycapListTile`, `KeycapSheetAction` and `KeycapMenuRow`: `destructive` is `isDestructiveAction`, as on `CupertinoDialogAction` and `RawMenuEntry`.
- `KeycapIconButton.selected` is `isSelected` (`IconButton`), `KeycapStepProgress.current` is `currentStep` (`Stepper`), and `KeycapRadioGroup.value` is `groupValue` (`RadioGroup`). `KeycapDisclosure`'s `open`, `initiallyOpen` and `onChanged` are `expanded`, `initiallyExpanded` and `onExpansionChanged` (`ExpansionTile`).
- `KeycapPageDots`: `count`, `index` and `onChanged` are `pageCount`, `page` and `onPageChanged`, the names `KeycapPagination` takes. `KeycapPagination.onChanged` is `onPageChanged` (`PageView`).
- `KeycapTextTheme.of` is `KeycapTextTheme.from`: in Flutter, `of` looks a value up from a `BuildContext`.
- **Breaking:** `KeycapMenu.destructive`, deprecated in 0.2.1, is removed, with no `dart fix`: mark the entry instead, `RawMenuEntry(isDestructiveAction: true)`.
- Every field stands in `KeycapField`, on ui_core's `RawInputDecorator`: the label over it and the help or error under it are drawn as before, and a screen reader hears the help and error on the field's own node, not as words of their own after it. A password field's input is that node, beside its reveal key.
- `KeycapField.invalid` marks a field wrong without words, and an empty `errorText` on a field does the same: a screen reader hears it invalid and the help stays hidden; a text field's rim takes the danger ink.
- `KeycapCombobox` and `KeycapTagInput` read as expanded while their list shows, and the combobox's chevron turns on the panel's spring as it opens and closes.
- A tag input holding tags reads its label, help and error on its typing line, as with none; each tag keeps its own name and remove action.
- A date picker opened from the keys puts the focus on its chosen day. It stayed on the field.
- `KeycapDialog`'s keys and `KeycapSheet`'s footer stand in ui_core's `RawActionBar`, laid out as in every look: side by side while each fits at its own width, else stacked as wide as the panel, the confirming key on top. Whether they fit is read from their words at the reader's text size.
- A toast stands above a phone's `KeycapNavigationBar` in `KeycapScaffold` rather than over its places, and at the screen's foot on a page pushed over the bar.
- A chart writes its figures at its scale's decimals, in the reader's digits (ui_core's `DesignChartValueFormat`), and its value axis is as wide as its widest tick at the reader's text size. The axis was measured from the data's lowest and highest values, so a wider tick could be cut.

## 0.2.1

- Needs ui_core 0.4.1.
- `KeycapMenu`, `KeycapContextMenu` and `KeycapMenuBar` print an entry marked `RawMenuEntry.isDestructiveAction` in the danger ink. `KeycapMenu.destructive`, a set of labels, is deprecated: mark the entry instead.
- `KeycapCombobox` and a row's `KeycapValueCap` end in the select's chevron, so every field that opens a list carries one sign.
- A dialog's keys that don't fit in one row (long words, large text) stack, each as wide as the panel, the main key on top. They stood as a staircase of different widths at the panel's end.
- Charts and `KeycapMeter` write their figures in the reader's digits (Arabic-Indic in Arabic): a chart's scale, readout, total and shares, and a meter's percentage. `valueText` still takes over, for units.
- `KeycapCalendar` numbers its days in the reader's digits too. At a large text size its figures shrink to keep inside their cell, so a row's days no longer run together on a phone.
- An open list (`KeycapMenuReveal`: a select's, a menu's) is opaque from its first frame. It faded in over about 60 ms, the field below showing through its rows.
- A key that does nothing stands as a level, matte plate: no dish, rim, walls or shadow, so it no longer reads as one to press. `KeycapFace.sculpt` sets how much of the moulding shows.
- `KeycapDatePicker` and `KeycapDateRangePicker` open their calendar on the side with more room, so it stays on a phone's screen.
- A text area's hint (`KeycapTextField` with `maxLines` over 1) wraps over its lines as its words would. It was cut to one line with an ellipsis, so a large text size left "What goes in this f…".
- A disabled `KeycapTextField`'s hint fades to the disabled ink with its label and well.
- A `KeycapListTile` that opens a choice never breaks its title inside a word: when the title's longest word and the value cap don't fit side by side (large text on a phone), the cap goes under the title. At the usual size it stays at the row's end.
- A `KeycapListTile`'s chevron points to the row's end in right to left too.
- `KeycapPageDots` by night: a page not showing is drawn in the plastic's wall shade, lighter than the case, as by day it stands off it. It was a shade the case hid.
- A `KeycapDonutChart` legend line starts with its swatch on either reading side, a gap before the label, centred on the first line of words. Right to left, an English label carried it to the label's far side.
- `KeycapScaffold`'s body keeps its parts' semantics nodes apart: a field opened over a nested `Navigator`'s page keeps its focus.
- `KeycapSectionHeader` keeps to one line, and takes two at a larger text size, as a list row's title does. A long header was cut to its first words at 200%.
- `KeycapInputGroup`'s add-ons keep their words whole. They take their own width, the entry keeps a third of the well, and where large text leaves them too little their words print smaller. They were held to a quarter each and cut ("…htt").
- A `KeycapMenuRow`'s words come before its end: where the words and a shortcut don't fit side by side (large text on a phone), the shortcut prints smaller. A command palette cut its command's name beside a whole shortcut.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47. `keycap_ui` re-exports ui_core, whose types now take `Raw` names (`DesignPressable` is `RawButton`). The old names stay through ui_core 0.4 as deprecated typedefs, and `dart fix --apply` renames them.
- `KeycapRadioGroup`, a one-choice `KeycapSegmentedButton` and a one-at-a-time `KeycapToggleGroup` are Flutter's `RadioGroup`, each key a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside. They answer Tab and the arrows as before, and a row that may be left empty still lets its chosen key up on a press. A radio shows its focus and its press as Flutter's `Radio` does, and on iOS and macOS a key also reads as selected.
- `KeycapTooltip` is Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`. It fades on Flutter's tooltip timing, and each tooltip along a row of keys waits its half second.
- A latching `KeycapIconButton`, a selectable `KeycapChip` and a password field's reveal key read as buttons, selected while on, as `IconButton(isSelected:)` does. Before, they read as switches.

## 0.1.0

- First release: controls as keycaps on a mechanical keyboard, in day and night colourways on Rubik. Keys you press
  are sculpted caps that travel when pressed; what you read sits in wells cut into the case, and large reading and
  writing areas are light pages; menus, dialogs and sheets are flat panels laid over the keyboard.
- Keys: alpha, modifier and accent keys, printed and square keys, latching keys, two-legend keys, keyboard
  shortcuts, split buttons, toggle groups and toolbars.
- Fields: text fields, search, password, input groups with add-ons, one-time codes, number steppers, selects,
  comboboxes, tag inputs, chips, a colour picker and a drop zone.
- Choices: checkboxes, radios, switches and switch rows, segmented buttons and tab bars, whose legends reflow rather
  than cut short.
- Dates and values: a calendar, date, range and time pickers, sliders, range sliders, ratings and wheel pickers.
- Lists and layout: list groups and rows, cards, tables and data tables, trees, timelines, disclosures, carousels,
  reorderable lists, swipe actions, pull to refresh, split views and scroll areas.
- Navigation: the top bar, the phone's bar, the tablet's rail and the desktop's side column, breadcrumbs,
  pagination, step progress and page dots.
- Overlays and feedback: dialogs, bottom and side sheets, menus, context menus, a menu bar, a command palette,
  popovers, hover cards, tooltips, toasts, banners, progress bars, spinners, meters, skeletons, empty and status
  views; avatars, badges, tags, media, description lists and charts (line, area, bar, donut, sparkline).
- Ready for the world: right to left, text at 200%, a screen reader and the keyboard; calm motion that respects
  Reduce Motion. Checkboxes, radios and switches read as Flutter's do, not as buttons. A radio group, a one-choice
  segmented button and a one-at-a-time toggle group are each one Tab stop, at the choice; the arrows choose the next
  or the previous option, wrap, pass over options that are off and run the other way right to left, as Flutter's
  `RadioGroup` does.
- Requires ui_core 0.3.4.
