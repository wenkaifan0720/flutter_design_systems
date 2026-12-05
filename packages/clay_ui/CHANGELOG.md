## 3.0.0

- **On ui_core 3.** clay_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own: clay_ui depends on `ui_core_host` and `ui_core_inventory` beside ui_core. Nothing clay_ui draws or does changes. Take `clay_ui: ^3.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **The imports your app changes.** `package:clay_ui/clay_host.dart` still carries the host layer (`package:ui_core_host/ui_core_host.dart` now) and `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` with it. An app that imported ui_core's `host.dart` or `inventory.dart` itself imports `package:ui_core_host/ui_core_host.dart` or `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.

## 2.2.1

- **The current page takes a click, as its neighbours do.** In `ClayPagination` the page the reader is on stays a key among its neighbours, as MUI's and USWDS's pagination keep it: a screen reader hears it as the current page, the pointer shows the click its neighbours show (it showed the arrow), and a press on it changes nothing. `ClayPageDots` keeps the shown page's dot the same way, under `ClayCarousel` too.

## 2.2.0

- **Drive the carousel from your own pager.** `ClayCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.1.3

- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.2

- Switching a running screen to or from Candy preserves its pill keys through the
  transition. Unbounded radii switch halfway while finite radii interpolate.

## 2.1.1

- Error outlines keep their danger colour at the app’s stroke width. Disabled outlines fade the app colour, and an outline that answers the state keeps its own colour.

## 2.1.0

- **Every part honours its style, as Material's do.** Each part reads its `style:`, then its theme slot, then
  Clay's own, for every slot it draws: `fixedSize`, `minimumSize` and `maximumSize`; `shape`, `borderRadius`
  and `corners`; `side`, `depth` and `shadows`; `padding`, `textStyle` and `iconSize`. A `fixedSize` is held
  within the style's own `minimumSize` and `maximumSize`, so a key, a field or a choice may draw smaller than a
  finger while its target stays 40 by 40; `tapTargetSize` raises it. A slot a part can't draw is named in its
  `style` doc. Charts, the rating's stars and the progress parts take `depth` and `shadows` as the clay does.
  Left alone, every part draws as before.
- **Nested fills follow their group's corners.** Under an outline a group's style gives it, a fill inside the group
  keeps the group's corners less its inset: a segmented button's thumb, a switch's ball, a button or toggle group's
  cells, a progress bar's fill, a slider's fill, a list group's, a menu's and a command palette's rows, a data table's
  rows, a pagination's keys, a menu bar's items, the dock's destinations and a disclosure's header in a group. Only a
  shape on the nested part's own `style:` overrides it. Under a shaped theme a list group's chosen row now follows the
  group's corners; Clay's own look is unchanged.

## 2.0.0

- **2.0: make Clay yours.** Every value Clay draws is open, and a widget goes wherever words did. An app that sets
  nothing draws exactly as on 1.0.
- **The look's signature, as options on the theme.** `relief: ClayRelief(light:, shade:, shadow:, softness:)`; `sheen:
  ClaySheen.satin`, `.matte` or `.gloss` (`ClaySheen(kind:, strength:)`); `shadowTint: ClayShadowTint.ofFill`,
  `.neutral` or `.color(color)`; `light:` from any direction, a `ClayLight(alignment)` or `ClayLight.angle(radians)`,
  with `ClayLight.topStart`, `.top` and `.topEnd` kept; `press: ClayPress.sink`, `.squash` or `.none`; and `edge:`, a
  line round every piece of clay. Each lerps and takes part in `copyWith` and equality, and `ClaySurface` draws every
  part, and parts of an app's own, under them. The README's Make it yours shows them.
- **Words as widgets.** Every label, title and message takes a widget: a `Text` is drawn in Clay's type, centred on its
  pill; any other widget as given, in the part's text style and icon colour. A button's words are its `child:`
  (`ClayButton`, `.filled`, `.text`, `ClayButtonFace`); `ClayTabBar.tabs` is a `List<Widget>`; the labels, titles,
  subtitles and messages of the button group, toggle, split button, link, segment, chip, swipe action, disclosure,
  description list, timeline, tag, meter, banner, state view, section header, group, list tile, top bar, destination,
  dialog and its actions, sheet action, menu item, select item, field label and crumb are widgets.
- **Field words as widgets.** The text field, text area, password field, input group, combobox, tag input, form
  field, search field, select, date pickers, time field, field decorator and field message add `label:`, `hint:`,
  `helper:` and `error:` widgets beside their strings, and pass them on.
- **Cells and items as widgets.** `ClayDataTable(cellBuilder:)`, `ClayTable(cellBuilder:)` and
  `ClayTree(itemBuilder:)` draw a cell or an item as any widget, in the row's words and ink.
- **Nothing is held to a band.** `ClayThemeData.shapeScheme` is drawn as given: any corner steps (square ones
  included), any corner style and any depth (1.x held them to bands and to continuous corners). A style's `corners`
  may be square. `ClayThemeData.from` keeps the accent it is given for the key, with Clay's ink or its light on it,
  whichever stands further; its text ink and focus rim are the accent's hue at the tone of Clay's own accent ink (1.x
  moved the key and walked both until they read at set ratios). The look's laws live in its defaults and presets.
- **Colours as given.** A colour an app sets is drawn as it is; nothing walks a tone at draw time. The few tones Clay's
  own palettes set for what they sit on are now `ClayColors` roles: `chosenInkSecondary` (a chosen row's second
  words), `risenInkSecondary` (a time's colon), `inkQuiet` (a calendar's days of the months beside),
  `wellAccentInk` (a menu's chosen words on its well) and `tagInks` (a tag's words by tone). Each falls back to its
  base colour in a palette of an app's own.
- **Tap targets on the theme.** `ClayThemeData(tapTargets:)`, 40 by 40 for a finger and 24 by 24 for a pointer
  unless given, reaches every part.
- **Any outline.** `ClayFace(shape:)` takes any `OutlinedBorder`, its light, shade and shadow following it, and
  `ClayFace(side:)` a line of its own (the theme's `edge` stays the default). A part's `style:` reaches it: a
  `shape` one radius can't draw (a bevel, a circular corner, a continuous rectangle) is drawn as given, `corners`
  that differ corner to corner draw a continuous corner of each step, and `side` (or the shape's own side) is the
  part's line.
- **Typeface, glyphs, motion and your own values on the theme.** `ClayThemeData(typeface:)` (and `from`, `clay`,
  `light`, `dark`) takes ui_core's `RawTypeface(family:, package:, fallback:, capHeight:)`, Rubik
  (`ClayThemeData.rubik`) unless given. `glyphs:` draws every part's glyph by role, Lucide (`ClayThemeData.lucide`)
  unless given, with Clay's own roles in `ClayGlyph`. `motion: ClayMotion(press:, lift:, slide:, color:, panel:)` holds
  Clay's springs as `RawMotion`s, `ClayMotion.off` none; Reduce Motion still wins. `extensions:` carries an app's own
  `RawThemeExtension`s, lerped with the theme and read with `ClayTheme.of(context).extension<T>()`.
- **The theme's corner style reaches every face.** `shapeScheme.corners.style` (round, bevel, notch, step, concave;
  continuous is Clay's own) cuts every piece of clay that doesn't outline itself, its light, shade and shadow following;
  a face round end to end (a ball, a pill, the dock) stays round. `ClayCornerClip` cuts what stands to a slab's edge or
  sits in a well the same way, so a framed group's first and last fills keep inside its outline, left to right and right
  to left.
- **A style's depth, shadows, cursor and sizes.** Every part that takes its clay from its style reads `depth` (0 lies
  flat, 1 as drawn, below 0 a well; `clayAtDepth`) and `shadows` (cast in place of the clay's own;
  `ClayFace(shadows:)`). The keys and the icon button read `mouseCursor`, `maximumSize`, `fixedSize`, `alignment` and
  `tapTargetSize` too, and the icon button its style's `shape`, `side`, `depth` and `shadows`.
  `ClayButton.styleFrom(fill:, foreground:, depth:, shadows:, shape:, ...)` makes a style from single values; its
  colours hold in every state, as Clay answers a press with its relief.
- **Five presets as code**, each a style and its own colours by day and by night: Matte stone (warm grey stone, low and
  matte), Puffy toy (royal blue on sky, the deepest and roundest), Studio lavender, Glossy candy (sugar pink on pale
  pink, glazed) and Paper cut (white card on cream paper, crisp dark shadows). `preset.theme(brightness)` draws one in
  its own colours and `preset.style(colors)` in any others, a brand's included; they live in the example
  (`example/lib/presets/clay_presets.dart`) and the README.
- **Each part says what its style reads.** Every `style` doc ends with the slots that part reads, and no other slot is
  read. A menu's `style` and `ClayThemeData.menuStyle` now reach the panel: `fill` tints it, as on a context menu
  (1.x read neither), and a select's open list takes `menuStyle` too.

### Moving from 1.x

Most of these change a type, which the analyzer points to. `dart fix --apply` makes the one move it can
(`ClayTheme.tapTargets`) and still makes the earlier releases' renames, but for 0.3.0's `label` to `labelText` (and
`hint`, `helper`, `error`) on the fields: those names are now the widget slots.

- **Words are widgets.** Wrap a string in `Text`: `ClayButton('Save', onPressed: save)` becomes
  `ClayButton(onPressed: save, child: const Text('Save'))`, `ClayListTile(title: 'Stoner')` becomes
  `ClayListTile(title: const Text('Stoner'))`, `ClayTabBar(tabs: ['Day', 'Week'])` becomes
  `ClayTabBar(tabs: const [Text('Day'), Text('Week')])`, and `ClaySectionHeader('Today')` becomes
  `ClaySectionHeader(Text('Today'))`, its words now read as `label` (was `text`), as `ClayFieldLabel`'s are. A
  field's `label:` string from before 0.3.0 is `labelText:` (`hintText:`, `helperText:`, `errorText:`).
- **`ClayLight` is a direction, not an enum.** `ClayLight.topStart`, `.top` and `.topEnd` read as before; a `switch`
  over them, `ClayLight.values` or `.name` go: compare with `==` or read `light.direction`.
- **A style's `shape` is drawn as given.** 1.x drew a `RoundedRectangleBorder` or a `ContinuousRectangleBorder` as
  Clay's continuous corner of its top radius, and any other outline as Clay's own; give a
  `RoundedSuperellipseBorder` (or a radius alone) for Clay's corner.
- **`ClayTheme.tapTargets` is gone:** read `ClayTheme.of(context).tapTargets`, or set `ClayThemeData(tapTargets:)`.
  `dart fix --apply` moves a read of the constant to `RawTapTargets.fallback`, its value.
- **`ClayThemeData.shapeLimits` is gone**, with the bands it held: a scheme is drawn as given. A scheme past 1.x's
  bands, or a style's square corners, now draws as written; take out what you relied on being held.
- **`ClayThemeData.from` keeps the accent.** A brand colour that 1.x moved (a brick, say) now fills the key as it is,
  and its text ink and focus rim take Clay's ink tone in its hue. Give `ClayColors`'s `copyWith(accent:, onAccent:,
  accentInk:, focus:)` for other tones.
- **An app's own colours are drawn as given.** 1.x lifted some of them where they sat (a chosen row's second words, a
  tag's words, a calendar's days of the months beside, a time's colon, a menu's chosen words, a night chart's lines
  and the chosen glyph of a sidebar) until they read at set ratios; set the new roles, or the colours themselves, to
  the tones you want.
- **A focused part's rim.** On the palette's strong colours (the accent, the danger, the success, the inverse) and
  the night ball, a focused part takes its words' ink as its rim; elsewhere the focus colour. Clay's own palettes draw
  as 1.0; 1.x chose by a contrast ratio for an app's own.
- **Typeface.** `ClayThemeData.from(fontFamily:, fontPackage:, fontFamilyFallback:, capHeightFactor:)`, the
  `fontFamilyFallback:` of `ClayThemeData.light`, `.dark` and `.clay`, and `ClayTextTheme.from(family:, package:,
  fontFamilyFallback:)` take one `typeface: RawTypeface(family:, package:, fallback:, capHeight:)`.
  `ClayThemeData.capHeightFactor` stays, read from it.
- **`ClayMotion` is the theme's.** Its constants (`pressStiffness`, `liftDamping` and the rest) go: read
  `ClayTheme.of(context).motion.press` (a `RawMotion`; `pressSpring` gives its damping and stiffness), or set
  `ClayThemeData(motion:)`.
- **A disabled key keeps its style's fill**, lying flat; 1.x drew it in plain clay whatever its style.

## 1.0.0

- **1.0.** Clay's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. This release
  needs ui_core 1.0.1, whose API is stable too.
- **`ClayApp`: Clay's own app widget**, on Flutter's `WidgetsApp` as `CupertinoApp` is, with its parameters
  (`home`, `routes`, `ClayApp.router`, `locale`, `builder` and the rest) and Clay's own: `theme`, `darkTheme`,
  `palette`, `brightness` (null follows the device) and `density`. It mounts `ClayHost`, gives every route Clay's
  page change (`ClayPageRoute`, now public, for `Navigator.push`), Clay's scroll bar, the default text style,
  ui_core's words, the direction of the app's language, and the Material and Cupertino words a text field's menu
  reads. An app needs no MaterialApp and no material_ui import: the README installs `clay_ui` alone. `MaterialApp`,
  `CupertinoApp` or `WidgetsApp` with `ClayHost` in its `builder` works as before.
- **One scroll bar, Clay's.** `ClayScrollBehavior`, which `ClayTheme` installs, gives an app's own scroll views a thin
  bar in Clay's ink on a desktop and the stretch on Android, never Material's bar or Flutter's grey one, under any app
  widget.
- **One palette and your own.** The package carries Clay's own palette, `ClayThemeData.defaultPalette`, and the ways
  to build yours: `ClayThemeData.from(accent:)` for a brand's key, `ClayColors.light()` or `.dark()` with `copyWith`
  for every colour, and `ClayThemeData.fromPalette` for an app's own `RawNamedPalette`s in a palette menu. The five
  other palettes (mint, sky, butter, peach, lavender) are code to copy on the docs site; the suite keeps checking them
  as custom palettes. The README's Palettes section is now Colour.
- **Icons are widgets**, as Flutter's `NavigationDestination` and `MenuItemButton` take them: `ClayDestination(icon:,
  selectedIcon:)`, `ClayButtonGroupItem.icon`, `ClayToggle.icon`, `ClaySwipeAction.icon`, `ClayTree(iconOf:)`,
  `ClayTag.icon`, `ClayBanner.icon`, `ClayStateView.icon`, `ClaySheetAction.icon`, `ClayMenuItem.icon` and
  `ClayCommand.icon` take a `Widget` (an `Icon`, an image, a mark of the app's own), drawn at the part's icon size in
  its ink. `ClayTab`, the host library's list of places, keeps its `IconData`.
- **A frequent control never lags a finger.** A check or a radio fills on `ClayMotion.colorStiffness` (2200, was 900
  and unused; they filled on the hover lift's 700), and a switch's or a tab's thumb slides on `slideStiffness` 1800
  (was 560): each settles within 150 ms, as a press already did; the suite holds all three.
- **`ClayDialog(icon:)`**: a glyph over the title, in the accent's ink, as Material's `AlertDialog.icon` stands.
- **A typeface's cap height.** `ClayThemeData.capHeightFactor` (and `from(capHeightFactor:)`, `copyWith`) is the face's
  cap height over its size, Rubik's 0.70 by default, which every label and title is centred by; give another face's
  so the words stay in the middle of their pills.
- **A toast stays long enough to act on.** `showClayToast` stands 4 seconds, 10 with an action (time to reach its
  key), unless given a `duration`; `persist: true` keeps it until it is dismissed.
- **A press settles within 150 ms** (`ClayMotion.pressStiffness` 2000, was 1100), so a quick run of presses never
  meets a key still squashing back.
- **A part turned off still reads.** By day `ClayColors.inkDisabled` is a step darker (`0xFF89869C`, was
  `0xFF9D99B2`), so a turned-off field's label and a turned-off key's words stand 2.6:1 on the ground, the clay and
  the well, as Material's turned-off words do on its surfaces; they read 2.1:1 on the well before. By night it
  already did.
- **Lit and chosen rows keep their words at 4.5:1.** A chosen list row's plate keeps its light faint by night, so
  its words stand clear of the lit edge (4.2:1 there before), and a select's chosen option keeps its accent words
  readable on the well that comes up under the pointer or the keys (4.4:1 before by day).
- **`ClayColorPicker.onChanged` is nullable**: null disables the picker, as it does the other controls.
- **A palette swatch.** `ClayPaletteSwatch(palette)` draws `ClayThemeData.defaultPalette` (or an app's own
  `RawNamedPalette`) beside its name in a settings choice: a ball of raised clay in the palette's accent, as it shows
  by day or by night. It is lit, shaded and casts its shadow as a key does, so it keeps its round on the page's clay by
  day and its lit edge stands apart from the dark ground by night. It takes an icon's size where it stands (the
  ambient `IconTheme`), so it goes in a `ClayRadioGroup`'s `leadingOf` (`leadingOf: ClayPaletteSwatch.new`), a
  menu row's or a list tile's `leading` or a segment's `icon`, and a screen reader hears the name beside it. The
  example's settings use it (they drew their own ball) and the README's palettes section names it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do. A file that imported services for these alone may drop that import
  (`unnecessary_import`).
- **Words in the reader's language.** `ClayOtpField` with no `semanticLabel` is heard as ui_core's
  `oneTimeCodeLabel` (it was "One-time code" in every language); a progress bar's and a ring's value as the reader's
  percentage ("42 %" in French; it was "42%"); and `ClayPageDots` as ui_core's `positionLabel`, its group "3 of 5"
  and each dot "2 of 5" (they were "Page 3 of 5" and "Page 2").
- **Words ui_core has none for come from `ClayLocalizations`**, English by default, which an app in another language
  gives through its `localizationsDelegates`: a file tray's key (`chooseFilesLabel`, "Choose files", under
  `ClayFileDrop.chooseLabel`, now `String?`) and an app shell's act given no words (`newActionLabel`, "New").
  They were English in every app.
- Every choice control announces as ui_core's `RawSegmentedButton` does, and a test holds each to it: a segmented
  button and a one-choice toggle group read as radios in a group (checked, one of a mutually exclusive group), a
  many-choice toggle group and a chip as toggle buttons (selected or not).
- **A many-choice toggle group took only one choice.** `ClayToggleGroup` with `multiSelectionEnabled` (its default)
  turned the toggle that was on off when another was pressed, and read as radios. Each toggle now turns on and off on
  its own, beside the others, as the bold and italic of an editor's toolbar do.
- The README answers the questions the last adopter test asked: how a page two deep goes back to its place's first
  page (`popUntil` on the branch's own navigator), what an empty list shows (`ClayStateView`), how a page lays out
  two keys, and when a yes-or-no answer on a form is a list tile with a switch rather than a `ClayFormField`.
- **Breaking:** the icons above are `Widget`s, and `showClayToast(duration: null)` is the default time (`persist: true`
  keeps a toast).
- **Breaking:** `ClayFileDrop.chooseLabel` is `String?`. Passing words is unchanged; code that reads the field
  handles null.
- **Breaking: the main library is the parts an app places.** The five palettes, the preview harness, a page
  generator's glue, the plural engine and the helpers a copied component uses leave it; "Moving from 0.7" lists each
  with what to use instead.

### Moving from 0.7

1. Raise the constraint to `clay_ui: ^1.0.0`, and `ui_core: ^1.0.1` where the app names ui_core itself. No `dart fix`
   is needed.
2. An app in a language other than English gives Clay's own words: a `LocalizationsDelegate<ClayLocalizations>`
   whose class overrides `chooseFilesLabel` and `newActionLabel`. Under English nothing changes.
3. A test that found a part by an old English default finds the reader's word: `ClayPageDots` reads "3 of 5" (was
   "Page 3 of 5") and each dot "2 of 5" (was "Page 2").
4. A file that imported `package:flutter/services.dart` only for the text input types may drop it.
5. An app on `MaterialApp` with `ClayHost` in its `builder` may move to `ClayApp` (the same parameters, and
   `theme`, `darkTheme`, `palette`, `brightness`, `density`) and drop material_ui; it need not.
6. The palettes: `ClayThemeData.presets`, `ClayThemeData.palettes`, `ClayThemeData.preset(name, brightness)` and
   `ClayColors.preset(name, brightness)` are gone. Clay's own is `ClayThemeData.defaultPalette`,
   `ClayThemeData.clay(brightness)` and `ClayColors.light()`/`.dark()`. For mint, sky, butter, peach or lavender,
   copy its `ClayColors` from the docs site (Clay's own with `copyWith`) and pass `ClayThemeData(colors:)` by day and
   by night to `ClayApp(theme:, darkTheme:)`; a stored palette id the app no longer offers falls back to
   `ClayThemeData.defaultPalette`.
7. `ClayPreview` and `ClayPresentation` (one page alone, in a preview frame) moved to `package:clay_ui/clay_host.dart`.
8. `ClayInput`, `ClayLoadingState` and `ClayErrorState` are gone: write `ClayTextField`,
   `ClayStateView(state: ClayState.loading)` and `ClayStateView(state: ClayState.error, ...)`.
9. `clayPlural`, `clayPluralCategory` and `ClayPluralCategory` are gone: give each counted phrase its plural forms
   in the app's own localizations (`intl`'s `Intl.plural` or ARB plurals).
10. The helpers a copied component uses moved to `package:clay_ui/clay_parts.dart`: `clayRegisteredFamily`,
    `clayCapHeightFactor`, `clayRadiusOf`, `clayChosenFill`, `clayContrast` (or ui_core's
    `RawPalette.contrastRatio`), `claySliceColor`, `claySeriesColor`, `ClayChevronRightPainter`, `ClayMenuReveal`,
    `ClayCheckMark`, `ClayRadioMark`, `ClayButtonFace`, `ClayPressDepth`, `ClayPageTransition` and `ClayGlyphSlot`. Import
    `clay_parts.dart` where a file names one.
11. `ClayColorPicker(onChanged:)` is nullable; code that reads the field handles null.
12. An icon given to a destination, a toolbar key, a toggle, a swipe action, a tag, a banner, a status view, a sheet
    action, a menu item or a command is a widget: write `icon: Icon(LucideIcons.sun)` where it said
    `icon: LucideIcons.sun`, and `iconOf: (node) => Icon(node.glyph)` for a tree.
13. `showClayToast(duration: null)` kept a toast until dismissed; write `persist: true`.

## 0.7.0

- **Requires ui_core 0.9.0**, the release that fixes ui_core's API for 1.0. The ui_core names this library passes on follow it: `RawRadioGroupTraversal` (was `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (was `RawTooltipFocusFix`), `RawTapTargetPadding` (was `TapTargetPadding`), `RawRoutePresentation` and `RawRoutePresentationScope` (were `RoutePresentation` and `RoutePresentationScope`), `RawForm(onSubmitted:)` (was `onSubmit:`), so `ClayForm(onSubmitted:)` too, and `RawFocusShown.onFocusChange` (was `focused`). `clay_host.dart` no longer passes on `MediaSlot` or `DisplayFormat`. ui_core's CHANGELOG lists the rest.
- **One import draws an app**: `package:clay_ui/clay_ui.dart` carries Flutter's widgets library (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do, so a page needs no import of its own for `Widget`, `StatelessWidget` or `Text`.
- **`clay_parts.dart` and `clay_host.dart` follow semantic versioning** with the main library, as ui_core 0.9.0's `host.dart` and `inventory.dart` do: a component copied out on the parts library keeps building on every 0.7.x.
- A status `ClayTag` whose fill shares the key's hue family (within 30° in CIELAB hue) carries its glyph before its word, a check for `success` and an alert for `danger`, which a screen reader does not hear: Mint's success, by day and by night, and Clay's danger beside its coral key. Its fill had differed from the key's tag mostly in depth (Mint's "Done" beside "Reading" by day, 4° apart in hue), so the two read as one green. A tag's own `icon` stands in for the glyph, and a key of your own (`ClayThemeData.from`) gives a status its glyph wherever its hue meets the status's. Sky, Butter, Peach and Lavender's tags are as before.
- At standard and comfortable density a sidebar's brand stands on the top bar's line, level with the page's title, as at compact: it had stood 4 px above it at standard and 2 px at comfortable. The places under it move down twice as far, 8 px at standard and 4 px at comfortable, as the brand now stands centred in a place's height.

### Moving from 0.6

1. Raise the constraint to `clay_ui: ^0.7.0` and run `dart fix --apply`: it renames ui_core's five classes, `RawForm(onSubmit:)` and `ClayForm(onSubmit:)`, and `RawFocusShown.focused` where a file imports `clay_ui.dart`, `clay_parts.dart` or `clay_host.dart`. ui_core's "Moving from 0.8" lists what it leaves to you (a name in a `show` list, a `const` creation, a builder of your own on `RawSplitButton` or `RawScrollArea`, `DisplayFormat`).
2. A file that imports `package:flutter/widgets.dart` beside `clay_ui.dart` may drop it: the analyzer calls it unnecessary (`unnecessary_import`).

## 0.6.5

- `ClayScreen`'s `footer` takes the page's width on a phone, as its docs said: an `Align` had let a single key stand at its own width at the foot's start (Save was 128 of 358 px at 390). From 600 wide, beside a rail or a sidebar, its keys keep their own width at the start of the page's column, as before, and now follow the body, as a form's submit follows its fields: right under the body's end while the body is shorter than the window (44 px under a form's last line), at the window's foot, with the page fading above them, once it is taller. At 1440 a short form's Save had stood 272 px under its last line, at the window's foot. With `scroll: false` the footer stays at the foot at every width; a sheet's is as before. A toast stands above a footer at the window's foot, and at the window's foot under one that follows a short body. The example's form takes its Save as the `footer` at every width.
- On a page with no text field, such as Settings, a `ClayFormField` takes `inset: false`, so its label and help start at its control's edge: the README's palette picker and the example's Settings do. Their labels had started 16 px in, where a text field's words start. `ClayFormField`'s docs and the README's forms section say when to use which; the default keeps a form's labels on one line with its fields' words, as before.
- Every two of `ClayTag`'s four tones stand at least 15 apart in CIEDE2000 (ΔE00) in all six palettes, by day and by night, and a law test holds it. Mint by day had drawn Done (`success`) and To read (`neutral`) 8.1 apart, and Reading (`accent`) and Done 6.5 apart, close enough to read as one; the closest pair of any palette had been 6.5, and is 15.0. 15 is nearly twice the 8.1 that read as one. The neutral fill keeps a quarter of the ground's colour, and accent, success and danger deepen from the well toward their hue until each stands 15 from the tones before it. The words stay at 4.5:1 or more on every fill.
- A `ClayIconTile` given no `tint` is moulded in its palette's own pastel, `ClayColors.paletteTint` (new): lilac in Clay's own and in Lavender; mint, sky, butter and peach in theirs; and for `ClayThemeData.from(accent:)`, the pastel nearest the accent's hue. It had stayed lilac under every palette. A tile given a tint keeps it, and `ClayIconTile.tint` still reads lilac for a tile given none.

## 0.6.4

- `ClayScreen.maxWidth` holds a page to a column of its own, from the start of the page's column: `ClayMetrics.readingWidth` (640) for a list or a form. Its `ClayTopBar` (the title, the actions, a large title and what stands under the bar) and its `footer` keep to the same column, and toasts keep clear of the footer there, so at 1440 the bar's actions end where the body ends, left to right and right to left. The bar had stood on the 1080 page column over a body the README and the example held to 640, and a detail page's Delete stood about 350 px past the content. Null keeps the page's column, as before, and a `fullBleed` page leaves it out. The example's pages and the README's form use it, in place of a 640 box in the body.
- Under a top bar, `ClayScreen`'s body starts 8 below the bar (`ClaySpacing.small`), where it started 24 below: the bar holds the room under its title itself. On a phone about 70 px of ground had stood between the title and a first group's header; it is about 50. A page with no bar starts 24 below the status bar, as before. It is not a large title's room: `ClayTopBar.large` draws its own.
- `ClayRadioGroup.leadingOf` puts a swatch or a glyph between a choice's cup and its words, decoration a screen reader does not hear. The README's palette picker and the example's Settings are a `ClayRadioGroup` of the six palettes, each by its colour and its name, so a screen reader hears one choice of six. They had been list rows with `selected`, which a screen reader heard as six buttons, against `RawNamedPalette`'s docs.
- The README names the date call the date fields write with, `RawWidgetsLocalizations.of(context).formatMediumDate` ("Oct 2, 2026"). It had named `MaterialLocalizations.of(context).formatMediumDate`, which writes "Fri, Oct 2", with the weekday and no year. A test holds the README's call to what `ClayDatePicker` shows.
- The README lists the three densities and what null means beside `ClayHost(density:)`, and says that the default follows the platform, not the window's width: compact on macOS, Windows and Linux, a narrow browser window included. It says that a project made on Flutter 3.50 already depends on `material_ui`, so pub's notice on `flutter pub add` is expected.

## 0.6.3

- Requires ui_core 0.8.8: a toast's focus is read from the focus manager, so on the web with its semantics on no toast stays up under a click; the desk calendar opens below its field, as overlays keep clear of the navigation only; a modal sheet covers a page's foot and stands clear of the shell's navigation bar alone; a slid swipe row is clipped along the swipe by the core, so `ClaySwipeRow`'s own clip, which cut the row on every side, is gone.
- `clayLoadFonts` loads the Lucide icon font Clay's parts draw their glyphs from, as well as Rubik. On the web a glyph had come up as an empty box until the font arrived, and stayed one on some loads until a reload.
- On a tablet and a desk (from 600 wide), `ClayScreen`'s `footer` keys stand at the start of the page's column, under the start of what the page holds, as wide as they are. They had stood at the column's far end: at 1440 the key of a 640 wide form stood about 700 px from it. A phone's footer is unchanged.
- `ClayScaffold`'s `brand` keeps its own size at the start of a sidebar's head, as it does in the middle of a rail's. The sidebar had stretched it across its width, so a square mark became a long bar with a small glyph in it. Its doc says how wide a rail and a sidebar are, with a snippet that shows the mark alone on a rail and the app's name beside it on a sidebar; the README's shell snippet has it too.
- A `ClayTag`'s status tones (accent, success and danger) take a third of their colour into the tag, where they took a fifth, so the four tones stand apart in every palette, by day and by night. In Mint by day a success tag, a neutral one and an accent one were three greens. A test holds every palette's four tag fills at least 10 apart.
- An open `ClayDatePicker` or `ClayDateRangePicker` names its month "Select date", from the app's localizations, where it had taken the field's label: a screen reader heard the label twice while the month was open.
- A tooltip on the key of a `ClayMenu` or a `ClayPopover` stays down while what the key opened is open. On the web with its semantics on (a screen reader, a browser's automation), a click reaches the key as the semantics tree's tap, and the tip it had shown, or was about to show, stood over the menu: at 390 in a right-to-left language it covered the menu's Delete.
- `ClayHost.density` sets how tight the controls stand, by day and by night, next to `palette` and `brightness`. The host's doc says how `theme`, `darkTheme`, `palette` and the window's width combine.
- `ClayTextField`'s doc says how a form resets a field with a controller: `reset()` takes the error away and restores the form field's `initialValue`, and leaves the controller's text as it is. To empty a form, call `reset()` and then clear the controllers.
- The README gives one list of localization delegates: `RawWidgetsLocalizations.delegate` (Clay's own words in 30 languages) and `GlobalMaterialLocalizations.delegates` from material_ui, with `RawWidgetsLocalizations.supportedLocales`. It says an app on material_ui needs no `flutter_localizations`. It had said that `DefaultRawWidgetsLocalizations.delegate`, which is English alone, gave the 30 languages. The example lists the same delegates, and its pubspec no longer lists `flutter_localizations`.
- The README's Forms section shows how to clear a form after a save, says how `ClayForm` checks fields as they are put right (Material's `autovalidateMode`), names the formatter a date field writes a day with (`formatMediumDate`), puts a switch in a `ClayFormField`, and says where the page's key stands from 600 wide. The requirements name ui_core ^0.8.8.

## 0.6.2

- Needs ui_core 0.8.7.
- A date field writes a chosen day in the app's locale, as Material's does (ui_core 0.8.6): English writes the month first, Oct 2, 2026, where it wrote 2 Oct 2026. British English and the other English regions Material speaks keep their own order when the app lists them in `supportedLocales`. The README says so.
- A `ClaySwipeRow` in a `ClayGroup` stays on the group's slab. The slab clips its rows at its round outline, so an open row's words and actions no longer stand past its corners. An action is a plate of clay level with the row, which a press dents. It had cast a shadow that the row's box cut square: a tinted rectangle round the Delete plate, over the groove. On a slab, the plates keep concentric with its corners, as a row's plate does.
- `ClaySelect`, `ClayDatePicker` and `ClayDateRangePicker` say their label once. They said it twice ("Date started, Date started"). A date field says a chosen day once, in full, as its value; it also said the short form in its name.
- A slider says its value as a whole percentage of its range by default, as Material's does. `ClaySlider.semanticFormatterCallback` and `ClayRangeSlider.semanticFormatterCallback` say so, and the README's Forms section shows how to say a count instead. The example's reading goal says "12 books" (it said "17%").
- The README's list section puts a `ClaySwipeRow` round each tile in the group.

## 0.6.1

- Needs ui_core 0.8.5.
- **A part's own corners.** A style's `corners` (ui_core's `RawCorners`) gives a part one step of the theme's scale on every corner: `ClayStyle(corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.extraLarge)))` rounds a card past its own large step, and `RawCorner.full` makes a key a pill. The step is the theme's, so it follows a rounder or a squarer scheme and its lerps. Clay opens one step on every corner (`ClayThemeData.shapeLimits.cornerFreedom` is `uniform`), because a piece of clay is one inflated volume that rounds evenly. An override whose corners differ (two diagonal cuts, one corner alone) is set aside, and a square step goes to the extra-small step, because clay holds no sharp corner. A debug build says so once. A style's `shape` still wins and is drawn as given.
- Every part with an outline of its own reads it: keys (`ClayButton`, `ClayButtonGroup`, `ClaySplitButton`), fields (`ClayTextField`, `ClaySelect`, `ClayDatePicker`, `ClayInputGroup`, `ClayNumberField`, `ClayOtpField`), `ClayFileDrop`, `ClayCard`, `ClayGroup`, `ClayDisclosure`, `ClayDisclosureGroup`, `ClayTable`, `ClayDataTable`, `ClayMedia`, `ClayBanner`, `ClayCarousel`, `ClayReorderableList`, `ClayDialog`, `ClayPopover` and `ClayCommandPalette`. A key group's and a split key's own keys keep concentric with the slab's corners. A group's rows keep concentric with the corners it is given. Corners that change with a state, such as a press, move there on Clay's press spring.

## 0.6.0

- Needs ui_core 0.8.4.
- **Breaking:** `ClayRadius` is gone. Clay's corner steps live on the theme, in `ClayThemeData.shapeScheme` (ui_core's `RawShapeScheme`), so an app can change them in one place. Read a step from the theme: `ClayRadius.small` is `ClayTheme.of(context).shapeScheme.corners.small`, `control` is `corners.medium`, `large` is `corners.large` and `extraLarge` is `corners.extraLarge`. `ClayThemeData.defaultShapeScheme` holds Clay's own steps (6, 9, 16, 24 and 32). `dart fix` can't make this move, because a step is now read from a theme rather than from a constant.
- Shapes an app can change, within Clay's laws (`ClayThemeData.shapeLimits`). Corners stay continuous. The bands are extraSmall 4–8, small 6–12, medium 12–20, large 18–30 and extraLarge 24–40. The relief's `depth` runs from 0.75 to 1.5: how soft and far the shadows fall, how deep the light and shade reach in, and how far a press sinks. Round parts stay stadiums and circles, and Clay draws no lines, so it opens no stroke. A value past its band is held to the band's end, with a note in debug builds. A table's rows and cells, a menu's rows and a picker's inner well follow their container's step. A change of shapes moves across with the rest of the theme.
- **Breaking:** `ClayAppShell`, `ClayTab` and `ClayShellAction` move to `package:clay_ui/clay_host.dart`, the host layer, and leave the main library. They frame one page that a host or a preview hands over. An app's own frame is `ClayScaffold` or `ClayScaffold.branches`. Code that uses them imports `clay_host.dart` beside `clay_ui.dart`.
- `ClayScaffold.branches` gives each place its own stack of pages. A page pushed with `Navigator.of(context).push` stands over its place. A phone's dock steps away while it stands (`hideBarOnPush`), and the rail or sidebar stays beside it. Back pops it, and choosing the place again goes back to its first page. `navigatorKeys` push onto a place from outside, and `backBehavior` says where back goes from a first page. `ClayScaffold.body` is null with branches.
- `ClayScaffold` draws a phone's dock through ui_core's adaptive shell, as it already drew the rail and the sidebar. A screen reader hears the dock as a tab bar, each place a tab with its position ("Tab 1 of 3"). The places are one tab stop: the arrows move along them, and Enter or Space chooses one. F6 moves between the dock and the page. With `showNavigation: false` the dock steps away on the shell's spring, at once under Reduce Motion (it had vanished in a single frame). The page's fade above the dock leaves with it.
- The example is Shelf, a reading list you can copy. `ClayHost` over `MaterialApp`, in the reader's appearance, palette and text size. `ClayScaffold.branches` with Books, Add and Settings. A page pushed for each book, a form that checks its answers, a dialog that asks before a book is deleted, a toast whose Undo brings the book back, and the settings with Clay's six palettes. The gallery moves to `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`).
- `ClayWell.radius` and `ClayMedia.radius` are nullable. Null takes the theme's step (was a fixed 16 and 24).
- Palettes for an app's settings: `ClayThemeData.palettes` lists the six as ui_core `RawNamedPalette`s, each with its day and night swatches, for a palette menu. `ClayThemeData.fromPalette` builds the theme for one, and `ClayHost.palette` takes the app's stored choice.
- `ClayHost` moves to a new theme over a moment (`AnimatedClayTheme`), as a Material app's theme change does: day to night, or one palette to another. Under Reduce Motion it changes at once.
- At large text, the rows of one list agree. Either every row puts its end beside its heading, or every row puts it below. On a phone at 160%, each row had decided for itself, so one list mixed the two.
- At desk widths, `ClayTopBar` and `ClayScreen`'s `footer` stand on the page's column, `ClayMetrics.pageWidth` (1080) wide, over the body they belong to. They had run the window's full width.
- A `ClayGroup`'s header, the grooves between its rows and its footer start where its rows' words start (`ClayListTile.inset`, 16), which is also where a form's labels and a field's words start, so a page has one edge down it. They had stood 4 further in. The same goes for `ClaySectionHeader`.
- `ClayFormField`'s label, error and helper start where the field's words start. `inset: false` lines them up with the field's edge instead, for a control that has no inset of its own.
- The status tones stand apart in every palette, by day and by night: danger by day is a rosier red (#F0577F, from #F2617A), apart from Clay's coral accent, and success by night is a leaf green (#B5E6A0, from #7FD8AE), apart from Mint's accent. A test holds every palette to ui_core_test's tone check.
- The example's gallery no longer imports ui_core_review, which pub.dev does not serve.
- A `ClayListTile`'s `leading` stays out of what a screen reader hears for the row: an avatar's monogram no longer says the title twice. A status tag at its end is still in the row's name.
- A `ClayGroove` is a cut whose lower lip catches the light: under the line runs a 1 px line of white, at 75 % by day (as a well's lit edge) and 8 % by night. By night a dark line alone sank into the dark ground (1.04:1), so a `ClayDescriptionList` on the page lost its rows; the lip reads there at 1.24:1. By day the lip lifts a groove on the ground beside its 1.11:1 line. On a slab of white clay it hardly shows, and the line reads as before.
- `ClayDescriptionList` sets a term and its description on one baseline. They were top-aligned, so the smaller term stood 2.5 px above the words it names.
- The sidebar's first place stands on the top bar's line, level with the page's title and its back ball: 10 below the top (it was 20, 10 lower than the bar's line).
- `ClayDatePicker` shows a medium date ("Nov 26, 2026"), and a screen reader hears it in full.
- `ClayIconButton` shows its `tooltip` on hover and on a long press, as Material's `IconButton` does, and the tooltip is the button's name. In tests, find it with `find.byTooltip`. A `ClayTooltip` above the navigator, where there is no overlay to draw in, still gives its child the name, without the bubble.
- A `ClayListTile` with a `trailing` control keeps that control as a node of its own, so a screen reader reaches it.
- `ClayTag`'s glyph grows with the text size.
- Through ui_core 0.8: a toast shown after a page pops stands above the phone's dock, as it did before the push. A desk's toast centres on the page beside the sidebar. A calendar opened low on a phone's page opens above its field, not over the dock.

## 0.5.0

- Six palettes, each by day and by night: `clay` (the default), `mint`, `sky`, `butter`, `peach` and `lavender` (`ClayThemeData.presets`, `ClayThemeData.preset`, `ClayColors.preset`). The example's Foundations shows them.
- Requires ui_core 0.7.1. Parts take ui_core's touch floor, 40 by 40 (was Clay's own 44), or an app's `RawTapTargetScope`: slider and rating slots, calendar days, tags and their remove keys, time-field figures, stacked segments, table headings and the desk menu bar. `ClaySplitView` asks ui_core which input the app is on.
- `ClayTagInput`'s tags and `ClayBreadcrumb`'s places lay out in `RawChipGroup`.
- Contrast: a calendar's days outside the month stand 3:1 in a quiet tone of their own (were 2.5:1 by day); a step still to come sits in a plain well and its figure reads 4.5:1 (was 2:1); `ClayTag`'s words and `ClayTimePicker`'s night colon read 4.5:1; a chosen `ClayListTile`'s second line, value, glyph and chevron read 4.5:1 by night (were 3.6:1); `ClaySidebar`'s chosen glyph stands 3:1 in any accent.
- `ClayThemeData.from` works out its colours with ui_core's `RawPalette` (`RawAccentRule.named`), and a dark brand accent's night chart line lifts to 3:1 in its own hue. Clay's own palette is unchanged.
- `fontFamilyFallback` on `ClayTextTheme.from` and every `ClayThemeData` factory.
- `clayContrast` is `RawPalette.contrastRatio`, with the same results.

## 0.4.2

- A press reads as a dent, as Clay's third law has it. A pressed part sinks 1.5 into the ground, its shadow fades out as it goes in, and its light and its lower trailing shade go. A shade comes up inside its top-leading edge, where the light was (mirrored right to left), and its lower trailing lip catches a little light, as a well's does. A pressed key had kept a shadow and a raised part's shading, and read as raised. This holds for every part a press sinks: keys, balls, rows, selects (an open select stays pressed in), pickers, chips and scrollbar thumbs.
- A toast stands above `ClayScreen`'s `footer`, as a `Scaffold` keeps a snackbar above its persistent footer buttons. It covered the page's Save key.
- `ClaySidebar` grows with the text size from its 264 width, as Material's extended rail grows to its labels, up to 360 (Material's navigation drawer) at twice the text. Its key, its places and its foot keep their words on one line. At the usual text size it stays 264 wide.
- Example: by night each palette swatch whose colour sinks into the dark ground (the clay and the six pastels) catches a soft light inside its top and leading edges, in its own hue, so they stand 3:1 from the ground; the light fades down the leading side, and the bottom and the trailing side stay in shade. The Overview's inflated volume is the night's risen clay, 1.8:1 from its card, where it had matched the card.

## 0.4.1

- At a large text size on a phone, parts keep their words whole and inside their shapes, following Material at the same size:
  - `ClayAvatar`'s initials and `ClayAvatarGroup`'s count keep their size at every text scale, as `CircleAvatar`'s do.
  - `ClayBadge`'s count grows with the text up to 1.3 times, as `NavigationBar` caps its labels. Its pill starts 12 inside its child's top end corner and a longer count runs on outward, as `Badge`'s does, rather than back over the child.
  - `ClayTag` and `ClayTagInput`'s tags grow taller with their words, as Material's chips do.
  - `ClayTable` keeps a numeric cell's figures on one line ("6 of 7"); a table too wide for the phone scrolls sideways.
  - `ClayListTile`: from 1.5 times the text size, on a row narrower than twelve of its words' ems (a phone's), the row's `trailing` or `trailingText` stands under its words at the row's end and the words take the row's whole width. A list's rows share their width, so they all do it or none do. On a wider row (a desk's pane) the end stays beside the words where both fit and a part too wide for that goes under them, as in 0.4.0. The chevron stays beside them.
  - `ClayProgressRing`'s child, `ClayPieChart`'s centre words and `ClayStepProgress`'s figures shrink when they must to stay inside their round.
  - `ClayCalendar` draws all of a month's days at one size, the size its widest day fits at, and its days grow to twice their size at most, as Material's day grid does.
  - `ClayTimePicker`'s columns widen with their figures, so AM and PM keep clear of the pill's ends.
  - `ClayTimeField`'s well and its pills grow taller with the figures, as a text field's well does, rather than cut them at the foot.
  - `ClayNavigationBar`'s place names keep clear of the chosen pill's round ends when they shrink to fit.
- Example: Today's ring card, the sparklines and the settings' profile set their side part above or below the words when the words would break beside it. A habit's month grows each day's ball with its number, up to 44, so two-figure days keep inside it.

## 0.4.0

- Requires ui_core 0.6.0, whose parts that still began with `Design` take `Raw` names (`DesignStyleOf` is `RawStyleOf`, `DesignDialogRoute` is `RawModalDialogRoute`). Clay's code and docs say the new names. The old names stay through ui_core 0.6 as deprecated aliases, and `dart fix --apply` moves an app's code.

## 0.3.0

- Needs ui_core 0.5.1.
- **Breaking:** parameters and fields take the names Flutter's widgets give the same jobs. `dart fix --apply` moves each call and read below; the old names are gone.
- Fields: `label`, `hint`, `helper` and `error` are `labelText`, `hintText`, `helperText` and `errorText`, as on `InputDecoration`: `ClayTextField`, `ClayInput`, `ClayTextArea`, `ClayPasswordField`, `ClayInputGroup`, `ClaySelect`, `ClayCombobox`, `ClayTagInput`, `ClayDatePicker`, `ClayDateRangePicker`, `ClayTimeField`, `ClaySearchField`, `ClayFileDrop`, `ClayFieldMessage`, `ClayCommandPalette` and `showClayCommandPalette` (and `ClayEntryText.hint` in `clay_parts.dart`). `ClayInput.obscure` is `obscureText`, as on `TextField`.
- `ClayHost` and `ClayPreview`: `light` and `dark` are `theme` and `darkTheme`, as on `MaterialApp`. `ClayPreview.activeIndex` is `selectedIndex`.
- `ClayAppShell`, `ClayScaffold`, `ClayNavigationBar`, `ClayNavigationRail` and `ClaySidebar`: `onSelected` is `onDestinationSelected`, as on `NavigationBar`. `ClayTabBar.onSelected` is `onTap`, as on `TabBar`.
- `ClayDialogAction`: `primary` and `destructive` are `isDefaultAction` and `isDestructiveAction`, as on `CupertinoDialogAction`. `ClayListTile.destructive` is `isDestructiveAction` too, as are `ClayMenuEntry.destructive` and `ClayMenuRow.destructive` in `clay_parts.dart`.
- `ClayIconButton.selected` is `isSelected` (`IconButton`), `ClayDisclosure.onChanged` is `onExpansionChanged` (`ExpansionTile`), `ClayStepProgress.current` is `currentStep` (`Stepper`), `ClayBadge.max` is `maxCount` (`Badge.count`), and `ClayRadioGroup.value` is `groupValue` (`RadioGroup`).
- `ClayPageDots`: `count`, `index` and `onChanged` are `pageCount`, `page` and `onPageChanged`, the names `ClayPagination` takes. `ClayPagination`: `count` and `onChanged` are `pageCount` and `onPageChanged` (`PageView`).
- `ClayTextTheme.of` is `ClayTextTheme.from`: in Flutter, `of` looks a value up from a `BuildContext`.
- A field's help and error are read with the field. The fields stand on ui_core's `RawInputDecorator` (`ClayFieldDecorator` in `clay_parts.dart`): the label, help and error are drawn as before, and a screen reader hears them on the field's own node rather than as words of their own after it. A password field's input is that node, beside its reveal key.
- `ClayCombobox` and `ClayTagInput` read as expanded while their list shows, and the combobox's chevron turns with it.
- A tag input holding tags reads its label, help and error on its typing line, as with none; each tag keeps its own name and remove action.
- A select's list opened from the keys puts the focus on its chosen option, and keeps it in view whether the keys or a pointer opened it. The focus stayed on the field.
- A toast stands above a phone's `ClayNavigationBar` dock rather than over its places, and at the screen's foot on a page pushed over the dock.
- A phone's bottom sheet is cut at the screen's foot: its slab, set below the foot to hide its lower corners, no longer paints past it.

## 0.2.1

- Needs ui_core 0.4.1. `ClayMenuItem.isDestructiveAction` reaches ui_core's `RawMenuEntry` in a context menu and a menu bar.
- `ClayPieChart`'s shares and `ClayMeter`'s percentage are written in the reader's digits (Arabic-Indic in Arabic), as the charts' values already were.
- `ClayCalendar` numbers its days in the reader's digits, and at a large text size shrinks them to keep inside their balls, so a row's days don't run together on a phone.
- `ClayCombobox` and `ClayTagInput` ring an option only after a key, as a select's list does: a list a tap or a click opened marks its chosen option alone (its words in the accent's ink and a check), and the pointer lights the row it is over. The ring showed on the chosen option at once, where it read as the keys' place.
- `ClayMenu` is as wide as its widest row, between 160 and 320, under its key. It spread across the window.
- A floating list (`ClayMenuReveal`: a select's, a menu's, a date picker's) and a tooltip are opaque from their first frame, as clay is. They faded in over about 120 ms, the page under them showing through their rows.
- `ClayDatePicker` and `ClayDateRangePicker` open their calendar on the side with more room, so it stays on a phone's screen.
- `ClayScaffold`'s body keeps its parts' semantics nodes apart: a field opened over a nested `Navigator`'s page keeps its focus.
- `ClayTable` and `ClayDataTable` never break a word inside a cell: where a column is narrower than its widest word (large text on a phone), the table scrolls sideways. A `ClayDataTable` heading also keeps to its line whole, with room for its sort arrow. At the usual text size they lay out as before.
- `ClayStepProgress` never breaks a step's name inside a word: a name with a word too wide for its cell lowers its own size to fit.
- A `ClayNavigationBar` place's name shrinks to fit whole, rather than lose its end to an ellipsis ("Settin…" at a large text size).
- `ClayButtonGroup`'s keys, where they don't fit their row, scroll inside the slab and are cut at its ends. They spilled past the slab, off a phone's screen right to left.
- `ClayWheelPicker`, `ClayTimePicker` and the other drums grow their rows with the text, so a row's figures keep clear of the next row's at a large text size. At the usual size a row is 40 high, as before.
- `ClayInputGroup`'s add-ons keep their words whole. They take their own width, the entry keeps a third of the well, and where large text leaves them too little their words print smaller. They were held to 45% each and cut ("…glasses").

## 0.2.0

- On ui_core 0.4.0, on Flutter 3.47 or later as before. The ui_core names Clay's API uses are 0.4.0's: `dart fix` renames them in an app. Clay draws and moves as before.
- Radio groups are Flutter's own. `ClayRadioGroup`, `ClaySegmentedButton` and a one-choice `ClayToggleGroup` are a `RadioGroup`, each choice a `RawRadio`, with ui_core's `RadioGroupKeyboardFix`. They take one Tab stop, on the choice, or on the first radio that can be chosen when the choice is turned off. Down and Right choose the next radio and Up and Left the previous one (Left and Right swap right to left), and Space chooses. A radio shows its focus rim after a click, as Flutter's radios do.
- `ClayRadio` is a `RawRadio`. In an app's `RadioGroup` it takes the group's choice; `groupValue` and `onChanged` are now optional, for a radio outside a group. It takes `enabled`. `ClayGroupRadio`, in `clay_parts.dart`, is one choice of a group.
- Toggle buttons read as buttons. A selected `ClayIconButton` and an on filter `ClayChip` say "button, selected", as Flutter's `IconButton(isSelected:)` does, not "switch, on".
- `ClayTooltip` is Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`. It shows when the pointer rests on the control, after a long press, or when the control takes the keys' focus. The tip springs in and out as before, and a screen reader still reads it with the control, on the control's own node.

## 0.1.1

- Charts in clay. The donut is made of pieces of pastel clay: a small gap of the ground between slices instead of a white stroke, ends rounded with continuous corners, a soft light inside each piece's top-leading edge and a shade inside its bottom-trailing edge, one soft shadow straight down in its own hue, and a hole pressed into the ground that holds the total. Each piece's area is exactly its share of the clay, so the gaps and round ends never change how big a share looks; a piece too small to round keeps square ends. When a value changes the pieces spring to their new shares without a jump, and the picked piece rises.
- Every series weighs the same. By day the first is the accent itself, and each other slice, bar and line takes its pastel's hue at the accent's lightness and strength, so no series looks more important and each is told by its hue; legends, labels and values carry the data. By night the accent leads and chalky pastels follow (`claySliceColor`, `claySeriesColor`). A line, its area and its legend's ball share one colour.
- An area lies under its line as a slab of pastel clay with rounded feet; lines and sparklines are coils lit along their top and shaded along their foot; a picked bar's band dents the ground as a well.
- Progress rings: the band is clay, lit and shaded as every part is, its round ends standing exactly at 0 and at its value, closing into a whole ring at 100%.

## 0.1.0

- First release. Clay's theme: a palette designed by day and by night, the Rubik type scale, spacing on a 4 pt grid, rounded shapes, calm spring motion and a density setting; `ClayThemeData.from` builds a brand's theme from one accent, keeping its words readable.
- The clay material: soft volumes with cached light and shade, wells pressed into the ground, a press that squashes a part into it, and a focus rim in the part's own shape. Every part takes a `style:` and has a slot in the theme.
- Actions and choices: keys, icon balls, links, button, toggle and split groups, checkboxes, radios and a radio group, switches, segmented buttons, chips, sliders and a range slider, ratings, and a file drop.
- Fields: text, password, search, number, code and grouped fields, a note with its count, selects, a combobox and a tag field; a field's label, help, error and count stand on the line its words start on.
- Pickers: a calendar, date and date-range fields, wheels, a time field and a colour picker.
- Navigation: the top bar, a floating dock, a rail and a sidebar under one adaptive scaffold, tabs, breadcrumbs, pagination, page dots, step progress, a menu bar and a command palette.
- Content: slabs of rows, cards, section heads, description lists, tables and a data table, timelines, avatars and their group, badges, tags, media, a carousel, disclosures, a tree, split panes, and reorderable, swipeable and refreshable lists.
- Over a page: dialogs, bottom, side and action sheets, menus, popovers, hover cards, tooltips, toasts and banners.
- Feedback: progress bars and rings, a spinner, skeletons, meters and state views (empty, loading, error, done).
- Charts: line, area, bar and pie charts and sparklines, their bars moulded in clay.
- An app frame: `ClayHost` over the navigator, `ClayScreen` round each page, `ClayPage` and `ClaySheetPage` for the routes, `ClayAppShell` with `ClayTab`s and one `ClayShellAction`, `ClayPreview`, `ClayLoadingState`, `ClayErrorState` and `ClayInput`.
- Keyboard and screen reader: radio groups, segmented buttons and one-choice toggle groups take one Tab stop and choose with the arrows, on ui_core's `DesignRadioGroup`; a radio keeps the focus node its caller gives it; checkboxes, radios, switches and rows that are one (`ClayListTile.checked`, `toggled`) say what they are and their state, never a button.
- Large text and right to left: rows keep their title's line and move a wide part under it, segments show their words alone, and every part mirrors.
- Page transitions with the iOS swipe back; plurals in the reader's language with `clayPlural`.
