## 3.0.0

- **On ui_core 3.** comic_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own: comic_ui depends on `ui_core_host` and `ui_core_inventory` beside ui_core. Nothing comic_ui draws or does changes. Take `comic_ui: ^3.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **The imports your app changes.** `package:comic_ui/comic_host.dart` still carries the host layer (`package:ui_core_host/ui_core_host.dart` now) and `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` with it. An app that imported ui_core's `host.dart` or `inventory.dart` itself imports `package:ui_core_host/ui_core_host.dart` or `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.

## 2.2.1

- **Each slide sits on a panel, and the dots centre under the slides.** `ComicCarouselView` draws every item on Comic's panel, as `ComicCard` draws one: the card's ground behind it and the panel's rim round its cut, so a slide of words or a bare picture no longer floats on the page. The item still runs to the rim, so a `ComicPictureCard`, a `ComicPanel` or a `ComicMedia` keeps its one rim, the carousel's lying on its own. For that panel its `style` (over `cardStyle`) now reads `fill`, `side`, `edge`, `foreground` and `textStyle`. The page dots centre under the slides, as every look's do (they started at the item's edge), and on a wide window the step back and the step on stand at either end.

## 2.2.0

- **Drive the carousel from your own pager.** `ComicCarouselView.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page (leave `initialIndex` at 0 with one), and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.1.3

- **A slider's cursor follows its state.** `ComicSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. Its track showed the grab cursor. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.2

- Nested columns retain fractional natural heights when a tier measures and
  stretches its panels. Fractional list rows fit at large text sizes.

## 2.1.1

- Error outlines keep their signal colour at the app’s stroke width. Disabled outlines fade the app’s colour against the surface. A state-specific side or edge can supply its own colour.

## 2.1.0

- **2.1: every style slot.** Additive: untouched, every part draws exactly as in 2.0 (the published goldens move by
  nothing).
- **Every part reads every slot that applies.** Each part draws the `ComicStyle` slots it has a place for, from its
  `style:`, then its part theme in `ComicThemeData.components`, then Comic's own: fixed, minimum and maximum size,
  shape, border radius and corners, side, depth and shadows, padding, text style, icon size and the tap target. A slot
  that can't apply to a part is named in its `style` doc ("`x` doesn't apply: ..."). `tapTargetSize` raises a
  part's tap area and never takes it under the tap floor of 40.
- **A control's size sizes the control.** `checkboxStyle`, `radioStyle` and `switchStyle` (or a part's `style:`) set
  the box, each option's ring and the switch with `fixedSize`; in `ComicCheckRow`, `ComicSwitchRow` and
  `ComicRadioGroup` they size the control, not the row, and a box of 24 keeps a target of 40. A field's size slots
  size its frame, its label and its error line outside it: `ComicInputOtp`'s boxes stand as tall as asked,
  `ComicInputGroup`'s entry takes the size, and `ComicMultiSelect` takes the width with a height as its least, its
  chosen running onto more lines. A slider's and a range slider's size slots set its length, its height staying its
  words' and track's; each of `ComicAvatarGroup`'s faces takes the size, overlapping by a quarter of it.
  `ComicTabBar`'s size slots set the tabs' height, the trough's with it, never under the tap floor.
- **`ComicFormField` and `ComicResizable` take no size.** `minimumSize`, `maximumSize` and `fixedSize` don't apply:
  the control a form field labels reads them, and a resizable's panes take the room its parent gives.
- **Icon sizes and words.** `ComicCommand` reads `iconSize` (the search glyph and each command's);
  `ComicMultiSelect` reads `textStyle` (the typed and the chosen words) and `iconSize` (each chosen value's cross);
  `ComicBareEditor.textStyle` sets an editor's words over the look's field words.
- **The parts library.** `comic_parts.dart` adds the helpers the parts read their slots with (`comicSized`,
  `comicWidthSized`, `comicSideOf`, `comicWidthsOf`, `comicAsksSize`, `comicSizeOf`, `comicTargetSizeOf`,
  `comicPadded`, `comicTextStyled`, `comicIconSized`, `comicGivesOutline` and `comicBarDecoration`), so a copied part
  reads them as Comic's own do; `comicShapeOr` takes an optional theme and corner step, for a style's `corners`.
- **Nested corners stay concentric.** Under an app's outline, what stands in a frame keeps the frame's corners, each
  its radius less the inset, for a rounded, a beveled, a continuous and a superellipse outline alike: a segment in its
  band, a tab in its trough, a row in a menu, a list section or a command palette, a chosen value in a multi select, a
  split button's halves, a progress bar's run in its track.

## 2.0.0

- **2.0: make it yours.** Every part takes a `style:` and has a part theme in `ComicThemeData.components`, and the
  look's signature elements are options with Comic's own as the defaults. Untouched, every part draws exactly as in
  1.0: the published goldens move by nothing.
- **A style on every part.** Each part layers its own `ComicStyle` over its part theme, resolved per `WidgetState`:
  fill, foreground (words and marks), edge or side (rims and rules), shape, corners, padding, minimum size, text style
  and icon size, each where the part draws one. `ComicComponentThemes` takes Material's names (`filledButtonStyle`,
  `buttonStyle`, `textButtonStyle`, `iconButtonStyle`, `chipStyle`, `listTileStyle`...) and new families:
  `listSectionStyle`, `tableStyle`, `treeStyle`, `appBarStyle`, `navigationBarStyle`, `navigationRailStyle`,
  `navigationDrawerStyle`, `tabBarStyle`, `breadcrumbStyle`, `paginationStyle`, `stepProgressStyle`,
  `bannerStyle`, `toastStyle`, `popoverStyle`, `progressStyle`, `meterStyle`, `disclosureStyle`,
  `sectionHeaderStyle`, `tagStyle`, `dividerStyle`, `timelineStyle`, `chartStyle`, `panelStyle`, `captionStyle`,
  `balloonStyle`, `burstStyle`, `emptyStateStyle`, `scaffoldStyle`, `scrollAreaStyle`, `splitButtonStyle`,
  `fileUploadStyle` and `ratingStyle`, with `merge` and `lerp`. A part drawn as another (the cover as a panel, a
  status view as its states, a password field as a text field) hands its style to that part. `ComicButton.styleFrom`
  builds a style from plain values.
- **Content is widgets.** Titles, labels, messages, notes, captions, cells and the button's words are Widgets. A
  `Text` is lettered as before (display face, cap-centred, upper case where Comic letters); any other widget is laid
  out as given under the part's text style. Icons are Widgets. Data classes (menu items, crumbs, radios, segments,
  choices, select options, nav items, actions) keep their strings for screen readers and type-ahead and take a
  `labelWidget` (and `noteWidget`) beside them; the tab bar takes `tabWidgets`, the tree and the toggle group a
  `labelBuilder`.
- **Signature options.** `ComicThemeData.pen` (`ComicPen`: technical, brush, marker or nib, and a weight), `screen`
  (`ComicDots`, `ComicLines`, `ComicCrosshatch`, `ComicStipple` or `ComicScreen.flat`, each with its pitch),
  `print` (`ComicPrint`: the direction and depth of the offset print, its plate ink, a misregistration and a focus
  ink) and `focusForm` (`ComicFocusForm.pop` or `.ring`). Balloons take a form (`ComicBalloonBorder`: rounded,
  oval, cloud or jagged), bursts their points and spikiness, lettering an outline and a slant. Comic's own are the
  defaults.
- **Presets as code.** `example/lib/presets` holds five to copy: Daily strip, Saturday adventure, Studio press,
  Manga screentone and Noir pulp. Each has a name, a line on what it is, a style with no colours of its own
  (shapes, strokes, effects, type, density) and its own palette by day and by night, so a style dresses any palette.
  They keep to Comic's laws, and between them every option within those laws shows.
- **No clamps, no contrast walk.** Corners, stroke, print depth and density are drawn as given; a see-through fill or
  overlay draws without an assert. `ComicThemeData.from` prints the inks it is given and sets words on a fill in
  black or white, whichever stands farther from it. An ink Comic derives (the focus print, words on a muted fill or
  on a coloured ground, a chart's faint series) is the more readable of its candidates, with no ratio to reach; an
  ink the app sets is drawn as given. Comic's own colours keep 1.0's pixels as constants.
- **A palette's night is its own.** `ComicThemeData.fromPalette` prints the night from the palette's
  `darkSwatches` (1.0 printed both appearances from the day's).
- **Shapes and motion** are on `ComicThemeData` and `copyWith`. `ComicMotion.none` cuts every move, and an app's
  `RawMotionScope` of `RawMotionMode.off` or `reduced` gives it to every part, as Reduce Motion does.
- **On ui_core 2.0.** The faces are `RawTypeface`s (`ComicTypeface.bangers` and `ComicTypeface.shantellSans`, each
  with its cap height) in a `RawTypefaceScope`, so a label centres by its own face's capitals, an app's font too.
  `ComicThemeData.glyphs` (a `RawGlyphs`, `ComicGlyphs.roles` unless given) draws the close key, chevrons, checks,
  steps, the password eye and the tones' marks by role: an app's roles stand in Comic's parts. `tapTargets` takes
  the tap floors (`comicTapTargets`: 40 for a finger and a pointer) and `extensions` an app's own tokens, lerped with
  the theme. A style's 2.0 slots draw where a part has them: `mouseCursor`, `depth` and `shadows` (the print under
  a raised part), `tapTargetSize`, `borderRadius`, `iconColor`, and on the buttons `fixedSize`, `maximumSize`
  and `alignment`; `ComicStyle.from` builds the state tones from one colour. `ComicSplitAction` takes a
  `labelWidget` and a `leading` glyph. The line and crosshatch screens are ui_core's `RawPattern`.
- **Every style is read where its doc says.** `ComicMoreLink`, `ComicIndicia` and `ComicMedia` took a `style`
  that nothing read: a more link now draws its `foreground` and `textStyle`, an indicia the same, and a media
  picture its `fill` (the ground until it loads), `side` (the contour) and `shape`, `borderRadius` or
  `corners`. Slots their docs named and nothing drew now draw too: `ComicMenuBar`'s `padding`,
  `ComicRangeSlider`'s and `ComicWheelPicker`'s `textStyle`, and `ComicTreeView`'s `foreground` and
  `textStyle` (through `ComicMenuRowFace`'s new `foreground` and `textStyle`). Each styled part's `style`
  doc ends with the slots it reads ("Reads only ...").

### Moving from 1.x

`dart fix --apply` makes the moves marked *(fix)*.

- A text slot takes a Widget: `ComicButton('Pow')` is `ComicButton(child: Text('Pow'))`; a title, label, message,
  note or caption given as a String is wrapped in `Text`. `ComicLink`, `ComicBalloon` (and its `by`),
  `ComicSplitButton`, `ComicTimelineEntry` (title, time, body), `ComicDescriptionItem` and `ComicTable`'s columns
  and cells too.
- `ComicTab`'s icon is a Widget: `ComicTab(ComicGlyphs.home, 'Home')` is `ComicTab(Icon(ComicGlyphs.home), 'Home')`.
- `ComicThemeData.copyWith(filledButtonTheme: s)` and the other `*Theme` parameters and getters move to
  `components`: `copyWith(components: theme.components.copyWith(filledButtonStyle: s))`.
- `ComicComponentThemes` takes Material's names *(fix)*: `actButton`, `lineButton` and `quietButton` are
  `filledButtonStyle`, `buttonStyle` and `textButtonStyle`; `switchTheme` is `switchStyle`; every other field
  gains `Style` (`card` is `cardStyle`, `timePicker` is `timePickerStyle`), in the constructor and `copyWith` too.
- `comicThemeWith(t, shapes: s, motion: m)` is `t.copyWith(shapes: s, motion: m)`.
- `ComicThemeData.shapeLimits` is gone: corners, stroke and depth draw as given.
- `ComicThought(style:)` and `ComicPanelHead(style:)` take a `ComicStyle`: `style: TextStyle(...)` is
  `style: ComicStyle(textStyle: WidgetStatePropertyAll(TextStyle(...)))`.
- `ComicLabel.words`, `ComicTag.word` and `ComicIndicia.words` are `label`, `label` and `child`, each a Widget.
- `comicFlatInk` and `comicDisabledWordsContrast` are gone with the asserts they served: a see-through fill or
  overlay draws as given.
- `ComicThemeData.from` no longer darkens or lightens an ink to a ratio: pass the inks you want drawn. In an app's
  palette, the focus print, the words on a muted fill and a chart's faint series are the more readable of their
  candidates: set the ink in `ComicColors` (`copyWith(colors:)`) to keep another.
- `ComicThemeData.fromPalette` prints the night from `darkSwatches`: a palette whose night swatches repeat its
  day's draws as in 1.0.
- `ComicTypeface` holds two `RawTypeface`s: `ComicTypeface(display: 'Mine', displayCapHeight: .7)` is
  `ComicTypeface(display: RawTypeface(family: 'Mine', capHeight: .7))`, and `ComicTypeface.app(display: d, text: x)`
  is `ComicTypeface(display: RawTypeface(family: d), text: RawTypeface(family: x))`; `typeface.displayPackage` and
  `displayCapHeight` are `typeface.display.package` and `typeface.display.capHeight`.
- `ComicTapTarget` is gone: `ComicTapTarget.targets` is `comicTapTargets`, and an app's own floors go in
  `ComicThemeData(tapTargets: ...)` (or a `RawTapTargetScope` above the theme, as before).
- `ComicMotion.still` is `ComicMotion.none` *(fix)*.
- ui_core 2.0's own renames reach Comic's parts where they take its types: `RawSwipeAction(destructive:)` is
  `isDestructiveAction:` (ui_core's `dart fix` makes it).

## 1.0.0

- **1.0.** Comic's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. This release
  needs ui_core 1.0.1, whose API is stable too.
- **`ComicApp`: Comic's own app widget**, on Flutter's `WidgetsApp` as `CupertinoApp` is, with its parameters
  (`home`, `routes`, `ComicApp.router`, `locale`, `builder` and the rest) and Comic's own: `theme`, `darkTheme`,
  `palette`, `brightness` (null follows the device) and `density`. It mounts `ComicHost`, gives every route Comic's
  page change (`ComicPageRoute`, now public, for `Navigator.push`), the default text style, ui_core's words, Comic's
  own, the direction of the app's language, and the Material and Cupertino words a text field's menu reads. An app
  needs no MaterialApp and no material_ui import: the README installs `comic_ui` alone, and the example and its
  gallery run on `ComicApp`. `MaterialApp`, `CupertinoApp` or `WidgetsApp` with `ComicHost` in its `builder`
  works as before.
- **One print run and your own.** The package carries Comic's own palette, Offset (`ComicThemeData.defaultPalette`,
  `ComicThemeData.offset(brightness)`), and the ways to build yours: `ComicThemeData.from(primary:)` for a brand's
  colour, `ComicThemeData.offset(brightness).colors.copyWith` for every colour, and `ComicThemeData.fromPalette` for
  an app's own `RawNamedPalette`s in a palette menu. The five other print runs (reprint, newsstand, pulp, sunday,
  cosmic) are code to copy on the docs site; the suite keeps checking them as custom palettes. The README's Palettes
  section is now Colour.
- **Icons are widgets**, as Flutter's `NavigationDestination` and `MenuItemButton` take them: `ComicNavItem.icon`,
  `ComicAppAction.icon`, `ComicButton(icon:)`, `ComicIconButton`'s icon, `ComicChip.icon`,
  `ComicButtonSegment.icon`, `ComicButtonGroupItem.icon`, `ComicCaption.icon`, `ComicPanel.captionIcon`,
  `ComicTag.icon`, `ComicSheetAction.icon`, `ComicMenuItem.icon`, `showComicToast(icon:)`, `ComicTally.yoursIcon`,
  `ComicSplash.captionIcon`, `ComicEventPanel.whenIcon` and `ComicReply.icon` take a `Widget` (an `Icon`, an
  image, a mark of the app's own), drawn at the part's icon size in its ink. A swipe action's, a menu bar entry's and
  a command's `data` may be a widget too, beside an `IconData`.
- **A toast stays long enough to act on.** `showComicToast` stands 4 seconds, 10 with an action (time to reach its
  key), unless given a `duration`.
- **A tab bar's sliding mark settles within 150 ms** (stiffness 2000, was 1600), as every press of Comic's does, so a
  quick run of taps never meets the mark still moving.
- **The first frame has Comic's words.** `ComicLocalizations.delegate` loads at once; an app that listed it drew
  nothing on its first frame while it loaded.
- **`comic_parts.dart` carries what a part is built from**, each named for Comic: `ComicRowFrame`, `ComicRowReach`,
  `ComicRowLights`, `ComicRowLit`, `ComicRowGroup`, `ComicRowMark`, `ComicRingInClip`, `ComicPopInside`,
  `ComicCapLabel`, `ComicLettered`, `ComicSwipeRuleAnchor`, `ComicGlyphSlot` and the geometry (`comicPolar`,
  `comicPolyPath`, `comicBurstPoints`, `comicStrokePaint`, `comicFillPaint`), so a copied part compiles in an app
  as it stands.
- **A palette swatch.** `ComicPaletteSwatch(palette)` draws `ComicThemeData.defaultPalette` (or an app's own
  `RawNamedPalette`) beside its name in a settings choice: the palette's colours as they print by day or by night,
  side by side in an inked square. Its edge is `ComicColors.nightLine`, the contour by day and the lit line by night,
  so the night ground's swatch keeps its edge on the night page (an edge in `outline` is black there and vanished).
  It takes an icon's size where it stands (the ambient `IconTheme`), so it goes in a `ComicRadio`'s `leading`, a
  menu row's or a list tile's `leading` or a segment's `icon`, and a screen reader hears the name beside it. The
  example's settings use it (they drew their own `Swatches`) and the README's palettes section names it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do. A file that imported services for these alone may drop that import
  (`unnecessary_import`).
- **Figures in the reader's language.** A slider's value and a progress bar's and a ring's are the reader's percentage
  (`formatPercent`: "42 %" in French; they were "42%"); a `ComicBadge`'s count is drawn and heard in the reader's
  digits (`formatDecimal`); `ComicPageDots`, a choosing row of dots and `ComicStepProgress` are heard as ui_core's
  `positionLabel`, "3 of 5" (they were "3 / 5"), a step's phase joined to it by the reader's list separator; and
  `ComicDateField` shows its day as the reader's `formatMediumDate` (it was "14 Mar 2026" in every language).
- **A swiped row keeps the list's rules whole.** In a `ComicListSection` a row slid open by `ComicSwipeActions`
  carried the rule above it along, so the rule broke off at the slid edge and the keys started under it, and the list
  looked torn while they showed. The rule now stays where the row rests, mid-swipe as open, and the keys stand under
  it.
- **A chosen segment is heard as chosen.** `ComicSegmentedButton`'s segments read as radios in a radio group, the
  chosen one checked, as ui_core's `RawSegmentedButton` reads with one choice; they were plain buttons, the chosen one
  marked only "current" on the web. Every choice control now announces as `RawSegmentedButton` does, and a test holds
  each to it: a segmented button and a one-choice toggle group as radios in a group, a many-choice toggle group and a
  filter chip as toggle buttons (selected or not).
- **A field takes a tap wherever it is outlined.** A press on a `ComicTextField`'s label, or on the help or error
  under it, focuses the field, under the text cursor, so a form field round it (a validator's, or an app's own
  `FormField`) is reached wherever a screen reader outlines it. A `ComicFormField`'s label, which focuses its
  control, shows the click cursor.
- `ComicColors` says which colour is for what in a small part of an app's own: the page, a panel's fill, words,
  rules, the contour and the line that reads on any ground.
- The README answers the questions the last adopter test asked: `flutter pub add comic_ui` is enough on a Flutter 3.50
  project, the comic's words in Flutter's terms (a place, the act, a print run, the night issue, the masthead), a whole
  form with its key, a validator and its submit, a dialog whose buttons pop the route with their answer (they don't
  close it on their own), and how a mark only some rows have keeps its room (`Visibility.maintain`).
- **A rating always has a name.** `ComicRating.semanticLabel` is `String?`: null names the stars with ui_core's
  `ratingLabel`, the reader's word for "Rating", or, in a labelled `ComicFormField`, with the field's label alone.
  It was a `String` whose empty default gave a rating standing alone no name at all.
- **A drawing's inks are one value.** The sixteen inks `ComicColors` carried for drawings (`sun`, `hill`, `lake`, `pine`,
  `snow`, `smoke`, `wood`, `chili` and the rest), which no part draws with, are `ComicColors.scene`, a
  `ComicSceneInks`. A `ComicColors` written out in full may leave them out and takes them from its roles, so an app
  that brings every colour of its own writes only those its parts read.
- **Breaking:** the icons above are `Widget`s.
- **Breaking:** the drawing inks are under `ComicColors.scene`.
- **Breaking: the main library is the parts an app places.** The five print runs, a page generator's glue
  (`ComicTab`), `ComicInput`, the render objects behind the layouts and two unused constants leave it, and the copy-out
  helpers take Comic's name; "Moving from 0.9" lists each with what to use instead.
- **Breaking:** `ComicFormat` is gone. Its dates, times and figures were English in every language, and no part used
  it; the reader's own words are `RawWidgetsLocalizations`'s formats.

### Moving from 0.9

1. Raise the constraint to `comic_ui: ^1.0.0`, and `ui_core: ^1.0.1` where the app names ui_core itself.
2. Replace `ComicFormat` with the reader's words, `final words = RawWidgetsLocalizations.of(context);`:
   `ComicFormat.time(at)` → `words.formatTimeOfDay(RawTimeOfDay.fromDateTime(at))` (`range`: the two joined by an en
   dash), `.day` → `words.formatFullDate`, `.date` and `.dayShort` → `words.formatMediumDate`, `.month` →
   `words.formatMonthYear`, `.count` → `words.formatDecimal`, `.sum` → `words.formatDecimal(value, fractionDigits:
   2)`. `dayWord`, `badge`, `length`, `dash`, `minus` and `dot` have no ui_core word: write them in the app's own
   language. `dart analyze` names each use.
3. A test that read a figure in English reads the reader's: "3 of 5" for page dots and steps (was "3 / 5"), the
   percentage from `formatPercent`, and a date field's day from `formatMediumDate`.
4. A file that imported `package:flutter/services.dart` only for the text input types may drop it.
5. Code that read `ComicRating.semanticLabel` as a `String` reads a `String?`; one that passed `semanticLabel: ''`
   to give a lone rating no name leaves it out, and the rating is heard as "Rating" in the reader's language.
6. An app on `MaterialApp` with `ComicHost` in its `builder` may move to `ComicApp` (the same parameters, and
   `theme`, `darkTheme`, `palette`, `brightness`, `density`) and drop material_ui; it need not.
7. The print runs: `ComicThemeData.presets`, `ComicThemeData.palettes`, `ComicThemeData.preset(id, brightness)`,
   `ComicTheme.preset` and `ComicThemeData.reprint()` to `.cosmic()` are gone. Comic's own is
   `ComicThemeData.defaultPalette` and `ComicThemeData.offset(brightness)`. For reprint, newsstand, pulp, sunday or
   cosmic, copy its `ComicColors` from the docs site and pass `ComicThemeData.offset(brightness).copyWith(colors:)`
   by day and by night to `ComicApp(theme:, darkTheme:)`; a stored palette id the app no longer offers falls back to
   `ComicThemeData.defaultPalette`.
8. An icon given to a destination, an act, a button, a chip, a segment, a group's item, a caption, a panel's caption,
   a tag, a sheet action, a menu item, a toast, a tally, a splash, an event panel or a reply is a widget: write
   `icon: Icon(ComicGlyphs.plus)` where it said `icon: ComicGlyphs.plus`, and `ComicIconButton(Icon(ComicGlyphs.bell),
   ...)`.
9. A copied part that named a helper from `comic_parts.dart` takes its new name: `CapLabel` → `ComicCapLabel`,
   `Lettered` → `ComicLettered`, `PopInside` → `ComicPopInside`, `RowMark` → `ComicRowMark`, `RingInClip` →
   `ComicRingInClip`, `RowLights`, `RowFrame`, `RowGroup`, `RowReach`, `RowLit` → `ComicRowLights`,
   `ComicRowFrame`, `ComicRowGroup`, `ComicRowReach`, `ComicRowLit` (`RenderRowReach`, `RenderRowLit` →
   `RenderComicRowReach`, `RenderComicRowLit`), `polar`, `polyPath`, `burstPoints`, `strokePaint`, `fillPaint` →
   `comicPolar`, `comicPolyPath`, `comicBurstPoints`, `comicStrokePaint`, `comicFillPaint`; the files moved from
   `lib/src/comic/internal/` to `lib/src/comic/parts/`.
10. `ComicInput` is gone: write `ComicTextField`. `ComicTab` was a page generator's; write `ComicNavItem`.
11. `RenderComicColumn`, `RenderComicEqualRow`, `RenderComicFitRow`, `RenderComicAutoRow`, `RenderComicSplit` and
    `RenderComicBeside` are private: place `ComicColumn`, `ComicEqualRow`, `ComicFitRow`, `ComicAutoRow`,
    `ComicSplit` and `ComicBeside`. `comicDisabledDotPitch` and `comicDisabledDotRadius`, which no part read, are
    gone; `comicScrimPitch` and `comicScrimRadius` are in `comic_parts.dart` only.
12. `ComicColors.currentUserDot`, which no part read, is gone: a panel that's yours is filled with `currentUserTint`.
13. The drawing inks moved under `ComicColors.scene`: `colors.sun` → `colors.scene.sun`, and so `skyDot`, `sunDot`,
    `hill`, `lake`, `lakeDot`, `pine`, `snow`, `flake`, `smoke`, `wood`, `chili`, `shadow`, `potDot`, `amber` and
    `highlight`. `ComicColors(...)` and `copyWith` take them as `scene: ComicSceneInks(...)`, or leave them out.


## 0.9.0

- **Requires ui_core 0.9.0**, the release that fixes ui_core's API for 1.0. The ui_core names this library passes on
  follow it: `RawRadioGroupTraversal` (was `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (was
  `RawTooltipFocusFix`), `RawTapTargetPadding` (was `TapTargetPadding`), `RawRoutePresentation` and
  `RawRoutePresentationScope` (were `RoutePresentation` and `RoutePresentationScope`), `RawForm(onSubmitted:)` (was
  `onSubmit:`) and `RawFocusShown.onFocusChange` (was `focused`). `comic_host.dart` no longer passes on `MediaSlot`
  or `DisplayFormat`. ui_core's CHANGELOG lists the rest.
- **The open book turns like a page.** `ComicPanelSwitcher` (new) changes a pane in place as Comic changes a page:
  its new child drawn whole and revealed over the old one from the reading start behind a hard ink rule in 160 ms,
  the old one standing under it, taking no press and not heard; a cut under Reduce Motion, and no wipe when the child
  stays the same widget. In the example on a desk the open book stands in one, keyed by its book: choosing another
  book wipes its form in, where the form had snapped to the next book in one frame. A save keeps the pane. The
  gallery's Navigation page shows it under tabs, in "A pane that changes".
- The README opens with four pictures of the example, on a 1024 desktop and a 375 phone, by day and by night, and
  follows the family's order: one install line, a first app, making it yours and good to know. On a wide window the
  example opens the first book beside the list, its Remove in the open book's bar.
- **One import draws an app**: `package:comic_ui/comic_ui.dart` carries Flutter's widgets library
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do, so a page needs no import of its own for
  `Widget`, `StatelessWidget` or `Text`.
- **`comic_parts.dart` and `comic_host.dart` follow semantic versioning** with the main library, as ui_core 0.9.0's
  `host.dart` and `inventory.dart` do: a component copied out on the parts library keeps building on every 0.9.x.
  The README said the parts library could change between releases.
- **Breaking:** `comicPlainReach`, `comicMarkedLetterReach` and `comicReachingSignReach`, the lettering's reach
  measured from the bundled fonts, leave `comic_parts.dart`: a table measured again whenever the fonts change is no
  promise. The lettering helpers that read it stay.
- A rating in a labelled `ComicFormField` is heard once: a `ComicRating` whose `semanticLabel` says the field's
  label is no longer read as "Score, Score". `ComicRating.semanticLabel` is optional: in a labelled field, leave it
  out and the field's label names it.
- Pulp's and Newsstand's danger is a crimson, apart from the act's red: an error or a Delete no longer reads like a
  Save or a link in those two red-act palettes (Newsstand's danger and its act's words were ΔE 7 apart). The other
  palettes keep the look's danger.
- A fact tag or caption is the contour's ink lettered in paper by night too, as by day: by night it was a lit control,
  near the plain paper beside it.

### Moving from 0.8

1. Raise the constraint to `comic_ui: ^0.9.0` and run `dart fix --apply`: it renames ui_core's five classes,
   `RawForm(onSubmit:)` and `RawFocusShown.focused` where a file imports `comic_ui.dart`, `comic_parts.dart` or
   `comic_host.dart`. ui_core's "Moving from 0.8" lists what it leaves to you (a name in a `show` list, a `const`
   creation, a builder of your own on `RawSplitButton` or `RawScrollArea`, `DisplayFormat`).
2. A file that imports `package:flutter/widgets.dart` beside `comic_ui.dart` may drop it: the analyzer calls it
   unnecessary (`unnecessary_import`).
3. A copied part that read `comicPlainReach`, `comicMarkedLetterReach` or `comicReachingSignReach` keeps a copy of
   the table (`lib/src/comic/parts/lettering_reach.dart` in this release) in the app.

## 0.8.3

- `ComicSegmentedButton.expandedInsets`, Material's `SegmentedButton` name: given, the trough fills the width it stands in less those insets, the segments sharing it alike while the widest label fits, so the choices of one settings column (Appearance's System, Light and Dark over Density's Compact, Comfortable and Standard) end on one edge. Past that the row gives as a hugging one does, and a stack takes the full width. Null hugs the segments, as before; in an unbounded row it hugs. The README's settings example and the example's Appearance fill their column.
- A day the calendar doesn't offer, in `ComicDatePicker`, `ComicCalendar` and the range picker, is a tint of the words' ink: it stands 6.8 to 8.2:1 off the days that can be chosen by day and 4.6 to 5.1:1 by night, in every palette, where Material's disabled day (its ink at 38%) stands 6.1 and 3.8. Printed in the second ink and screened, it stood 2.0 to 3.5:1 off them in the picker and 1.3:1 in the calendar. It reads on its page at 2.2 to 3.1:1, as Material's does at 2.3 and 2.9. Today's dot on such a day takes the same tint.
- `ComicAppShell.brand` says when it shows: from 1024 wide at the masthead's start, and at a sidebar's head; on a phone or a tablet on the bar of a page whose `ComicAppBar` has no `title` or `logo`, a titled page lettering its own title there, as Material's `AppBar` does. It said a phone's page bar letters it, which no titled page did.
- README: a table of tones for statuses beside the Books example, whose tags take theirs (To read `ComicSpeaker.plain`, Reading `currentUser`, Done `fact`); a `ComicSwipeActions` snippet with `data: ComicGlyphs.trash2`; the settings example with Appearance and Density in one column, both `expandedInsets: EdgeInsets.zero`; a `ComicSwitchRow` standing alone in the form example with `isFirst: true`, and why; when the brand shows on a phone; a Formatting row under Building blocks (`ComicFormat`: `date`, `time`, `dot`, `dash`). `ComicSwipeActions`' doc example names its glyph.

## 0.8.2

- Requires ui_core 0.8.8. Through it a sheet raised over `ComicAppShell` stands on the tab bar and covers a page's footer, the page's to the barrier; a toast with no action leaves after its time under the web's semantics; a press on a slider takes the focus.
- `comicLoadFonts` loads the Lucide icon font Comic's glyphs come from, as well as Bangers and Shantell Sans, so on the web no icon comes up as an empty box while the font is on its way.
- `ComicSegmentedButton` stands in one row while its labels fit side by side whole: the room beside each label gives alike, down to 8 a side, before the segments stack. At 390 a density row of Compact, Comfortable and Standard stacked into three full-width rows, 144 tall, where Compact, Comfortable and Roomy stood in one; both stand in one row now. Labels that don't fit even then stack as before, at the reader's text size, and a label never shrinks. The doc says what is measured: the labels' own widths, glyphs included, at the reader's text size.
- `ComicHost.density` sets how tight the controls stand, by day and by night, next to `palette` and `brightness`. The host's doc says how `light`, `dark`, `palette`, `density` and the window's width combine: a theme given whole is used as it is, and the window's width sets the type under any theme. `light` and `dark` have a sentence each.
- `ComicTextField.required`: the mark beside the label and the words after its name, said as a required `ComicDateField` is. It checks nothing; a `validator` does.
- A `ComicTooltip` that says its control's own label again is heard once: the top bar's Back with the tooltip "Back" was "Back, Back" on a screen reader. A tooltip with words of its own stays the control's tooltip.
- `ComicGlyphs.star`, `ComicGlyphs.heart` and `ComicGlyphs.bookmark`, for a favourite.
- `ComicTextField`'s doc says what a form's `reset()` does with a controller: the field's initial value is the controller's text when the field was first built, as Material's `TextFormField` takes it, and `reset()` writes it back. To empty a form, call `reset()` and then clear the controllers. A test holds it beside Material's own field.
- Docs: every property has a sentence of its own (`ComicSwitchRow.value` and `isFirst`, `ComicListTile.subtitle` and `note`, `selected` and `isDestructiveAction`, `ComicAppBar.leading` and `logo`, `ComicPanel.bleed` and `compact`, `ComicColors`' inks and 100 more had shared one). `ComicSwitchRow.isFirst` says a row standing alone draws a hairline above itself unless it is set. `ComicDensity` describes both its steps and names `standard` the roomiest preset. `ComicTag` has a table of tones for statuses. `showComicBottomSheet` says its sheet stands on the tab bar under `ComicHost`, and over the bar with `ComicTheme` alone.
- README: one list of localization delegates under Mount ComicHost (`RawWidgetsLocalizations.delegate`, `ComicLocalizations.delegate` and material_ui's `GlobalMaterialLocalizations.delegates`), with no `flutter_localizations` on material_ui; `density` on the host and how given themes combine; a Flutter 3.50 project already has material_ui; clearing a form after a save, and `autovalidateMode`; `ComicSelect` is no form field; `ComicRow` is a grid row, and a run of buttons takes `Wrap` or `ComicFitRow`; the palette picker's swatch square is the app's to copy. The corners snippet rounds a card's top corners over a square foot.
- The example loads Comic's fonts before `runApp`, as the README does, and no comment in it says `flutter_localizations` gives Material's words. The gallery's own-corners tile rounds a card's top corners and its button's, the foot square, where it rounded two opposite corners and a single one.

## 0.8.1

- Requires ui_core 0.8.6.
- A part's own corners: a style's `corners` (ui_core's `RawCorners`, exported here with `RawCorner`) gives one part a step of Comic's corner scale at each corner, as `ComicThemeData.shapeLimits` allows: any of none to large per corner (`RawCornerFreedom.perCorner`); a full or extra large corner stands at large, and a debug build says so once. Start and end mirror right to left. A style's `shape` still wins, as given. Buttons, icon buttons, links, fields, the date and code fields, checkboxes, choice boxes, chips, the switch, sliders, segmented buttons, number fields, cards, panels, wells, captions, badges, dialogs, sheets, menus, snack bars, tooltips and the date picker take it; a segmented button and a number field shape their outer corners, their cells following. A focus ring and a wash follow the corners, and a change of corners with a state morphs. Comic's own corners are square, so a step shows once the scheme rounds it. The radio, the avatar and balloons keep their round shapes.
- The switch and the range slider draw an outline whose corners name a start and an end (they stopped with an error).
- The gallery's Overview shows a card and a button with corners of their own.
- A desktop page reads in a column: `ComicScaffold.maxWidth`, 880 by default (`ComicScaffold.readableWidth`), on the masthead's start keyline, and the page's title, its actions and its footer's act end where the column ends. A form takes `maxWidth: 640`; a board of panels side by side takes the whole frame (`maxWidth: double.infinity`); `fullBleed` still takes the window. A page that scrolls itself keeps the column too. A phone's page is unchanged. The column took the whole frame (a form's fields 1312 wide at 1440), and a column an app capped itself left the page's actions at the window's edge.
- A list row's `trailing` status in a widget of the app's own (a `StatusTag` that builds a `ComicTag`) is read with the row's name and lit with the row's hover and press, as a `ComicTag` given straight is. It was taken for a control: it kept a node of its own, read in capitals, and the row's wash stopped short of it. An app's own widget that holds a control (a button, a field) still stands beside the row with its own node and press.
- A `ComicTag` reads its word as written ("To read"); its capitals are only its lettering.
- Toasts and snack bars stand in one toaster that `ComicHost` holds above the navigator: one raised on a place of `ComicAppShell.branches` stays in sight when the place changes, and one raised from the root stands above the tab bar, as one raised on a page stands above its footer and the keyboard. A new toast takes the place of the one standing. They rose in the navigator they were raised on: a place's toast went with its place, and the root's covered the tab bar. Without a `ComicHost` they rise in the navigator's overlay as before.
- The day's screen behind a dialog or a sheet is a quiet tone, as the night's is: the words' ink let down to stand 1.8:1 off newsprint, its dots only darkening, so the lettering under them stays whole. Dots in the words' full ink turned the page behind into noise.
- Docs: `ComicListTile.leading`, `ComicEmptyState`'s picture and the cover's art name parts comic_ui ships (they named drawings only the catalog has); `ComicScaffold` says a place's first page under `ComicAppShell` gives its `ComicAppBar` too, as the README does; `ComicSegmentedButton` says to letter its label with `ComicFormField`; `ComicMeter` says its `max` is drawn only as the bar's length; `ComicListTile.isFirst` says why a list can't tell. The example's pages use `maxWidth` in place of a column of their own.

## 0.8.0

- Requires ui_core 0.8.4.
- **Breaking:** `ComicThemeData.shapeScheme` (ui_core's `RawShapeScheme`) is the one place an app sets Comic's corners, the ink's weight and the print's depth, each held to Comic's band (`ComicThemeData.shapeLimits`; a value past a band stands at its end): corners round only, extra small and small 0 to 8, medium 0 to 12, large 0 to 16, extra large not drawn; stroke 2 to 4; depth 0.5 to 1.5. Comic's own is `comicShapeScheme`: square, a 2.5 rim, the print as drawn. The stroke moves every rim, rule and the focus ring in proportion; the depth moves a control's print, a raised panel's plate and the focus lift. `ComicStrokes` is removed with `strokes:` on `ComicThemeData()` and `copyWith`: `strokes: ComicStrokes.bold` becomes `shapeScheme: comicShapeScheme.copyWith(stroke: 4)` (a 4 rim, as bold was). `ComicThemeData.shapes` is read from the scheme. A theme change animates them with the rest (`AnimatedComicTheme`).
- Words in a right-to-left script (Arabic, Hebrew) on a lettered part (a page's title, a button, a tab) are set in the text face, as the lettering's docs said: the lettering face stayed first in their family list, and an engine drew their letters as its missing-glyph boxes (the docs' Stint in Arabic showed its titles and buttons as solid boxes).
- The page dots and the slider show their focus on Tab after a mouse moved over them before any key (an iPad's trackpad, a mouse on Android): they follow ui_core's `RawFocusShown` from their focus, not Flutter's highlight mode, which a mouse that connects first turns without telling them.
- A page changes by a panel wipe: the page pushed is drawn whole at full ink and revealed from the reading start behind a hard ink rule in 160 ms, and wiped back in 110 ms as it pops (`ComicPageTransitionsBuilder`, `comicPageTransitions`); under Reduce Motion it is a cut. It was a cut everywhere, so on a desk, where the masthead or the rail stays, a pushed page appeared in one frame with nothing moving.
- **Breaking:** `ComicNavigationBar.action` is a `ComicAppAction` (icon, label, onPressed, accent), from the main library; it was the host library's `ShellAction`. `ComicAppAction(icon: ..., label: 'New', onPressed: add)` replaces `ComicShellAction(icon: ..., label: 'New', onPressed: (context) => add())`.
- **Breaking:** a control's `label` is the words it draws; a name only a screen reader hears is `semanticLabel`. Renamed on 44 widgets: `ComicListTile`, `ComicPanel`, `ComicListSection`, `ComicCarouselView`, `ComicStars`, `ComicRating`, `ComicCircularProgressIndicator`, `ComicLinearProgressIndicator`, `ComicSkeleton`, `ComicChart`, `ComicLineChart`, `ComicSparkline`, `ComicNavigationDrawer`, `ComicTabBar`, `ComicPageDots`, `ComicNavigationRail`, `ComicBreadcrumb`, `ComicPagination`, `ComicSendButton`, `ComicSegmentedButton`, `ComicBackButton`, `ComicLoadingState`, `ComicStatusView`, `ComicPopover`, `ComicHoverCard`, `ComicWheelPicker`, `ComicMenuBar`, `ComicCommand`, `ComicScrollArea`, `ComicResizable`, `ComicTreeView`, `ComicButtonGroup`, `ComicToggleGroup`, `ComicPressable`, `ComicIconButton`, `ComicMedia`, `ComicBadge`, `ComicAvatarGroup`, `ComicAreaChart`, `ComicBarChart`, `ComicCheckbox`, `ComicSwitch`, `ComicChoiceBox`, `ComicPerson`. `dart fix --apply` moves a caller (the parameter and the field).
- **Breaking:** what 0.2.0 deprecated is gone. `ComicThemeData.copyWith(shapes:)` and `copyWith(motion:)`: `dart fix --apply` drops them (the corners come from `shapeScheme`, and Comic's motion turns to cuts under Reduce Motion by itself). `ComicShapes.rounded`: no fix; `shapeScheme` rounds the corners within Comic's bands, and one part takes its own corner through its style's `shape` (`ComicButton(style: ComicStyle(shape: ...))`).
- `ComicAppShell` and `ComicAppShell.branches`: the app's places and its pages through ui_core's `RawAdaptiveShell`, at every width. On a phone the places are the tab bar at the foot, `action` a key in the act's colour in its middle; from 600 wide a rail of glyphs down the start, the act at its head; from 1024 wide they are the masthead's links, the app's `brand` at its start and the act at its end, and a page's way back and its actions stand beside its title at the head of its column (no bar of its own under the masthead). A screen reader hears the places as tabs, the chosen one selected ("Tab 1 of 3"); the arrows move along them, Enter or Space chooses one, F6 moves to the page. `.branches` keeps a stack per place: a pushed page keeps the masthead while the tab bar steps away, and back pops it. A toast or a snack bar raised from a page stands above the tab bar. `modeForWidth` picks a rail (`ComicNavigationRail`'s stops) or a sidebar (`ComicNavigationDrawer`'s rows) for the widths an app wants them at.
- The example is an app to copy (`example/lib/main.dart`, Shelf): `ComicHost` with light, dark or the platform's appearance and a palette, `ComicAppShell.branches` with three places, a list that pushes a page and its dialog, a form that checks its fields with a `ComicDateField`, and settings, in the device's language (ui_core's 30; right to left in Arabic or Hebrew); on a desk its list, a book's page and its form keep to one column 720 wide. The gallery of every part runs with `flutter run -t lib/gallery.dart`.
- The README builds an app: `ComicHost` as the one mount (light, dark or the platform's, and a palette), a list and its page, a dialog that pops with its answer, a checked form with a date, the palette picker and `ComicAppShell`; a Building blocks table names the class for each component; it says where the rest of Lucide comes from and how a test finds words Comic letters in capitals. Every Dart block in it compiles as written (ui_core_test's `DesignReadmeCheck`).
- A `ComicSelect`, a `ComicSelectField`, a combobox and a multi-select take their column's width at every width, as Material's fields do (they stood at most 320 wide from 600 up). A slider's and a range slider's track meets the column's edges; the knob's centre still stops `ComicSlider.inset` in.
- `ComicTextField` takes `validator`, `onSaved` and `autovalidateMode`, as `TextFormField` does: inside a `Form` (ui_core's `RawForm`) it checks with the form, shows the error under the field and takes the focus when it is the first one wrong.
- `ComicDateField`: a date in a form, its value nullable: the day with its year (`ComicFormat.date`), or the hint while there is none; a press raises the calendar. It takes `validator`, `onSaved`, `firstDate` and `lastDate`.
- `ComicFormat.date`: one medium date with the year, "14 Mar 2026".
- A `ComicListTile` with a control at its end (a switch, a menu button) keeps the control's own node, so a screen reader reaches the row's menu; the row's name reads its tag; the row's rule reaches under the end column.
- `ComicNavigationDrawer` stands its own `width` beside the page in a `Row` (it took the whole width and blanked the page); a parent that bounds the width sets it.
- On a desktop a page's top bar keeps its words to the page's column, as the title at its head does.
- A tag's glyph, a chip's, a segment's and a chart legend's scale with text; a person's monogram scales with text up to 2x, its letters inside its ring.
- A calendar's days past `firstDate`/`lastDate` read in the secondary ink under the disabled screen; days that can be chosen read in the text ink (they were both secondary).
- A `ComicDescriptionList` side by side sets each term and its value on one baseline.
- `ComicThemeData.palettes`: the six print runs as ui_core's `RawNamedPalette`s, ids the presets' ('offset' … 'cosmic'), each with its act, captions, group ink and page as swatches by day and by night, for an app's palette picker. `ComicHost(palette: ...)` builds both appearances from one, and `ComicThemeData(palette: ..., brightness: ...)` gives its theme with any knob set, as `ThemeData()` does. A new palette or appearance blends: every colour of the page lerps to it.
- `ComicHost` is in the main library (`package:comic_ui/comic_ui.dart`), as the one mount an app needs above its navigator; it was in `comic_host.dart`. An app that imported `comic_host.dart` only for it can drop that import.
- `ComicGlyphs.book`, `ComicGlyphs.edit` and `ComicGlyphs.settings`.
- `ComicSpeaker`'s documentation names its values (it named the old lamp, ink, you, shade and paper) and says each follows the print run.
- `ComicSegmentedButton.semanticLabel` is optional: in a `ComicFormField` the field's label names the group.
- A control in a `ComicFormField` is heard with the field's label once: a switch, a checkbox, a choice box or a quiet slider named as the field is does not say it again, and a segmented button is a group whose segments keep their own nodes (they were merged into the field's one node).
- The masthead's places stand still as the choice moves: a link not chosen keeps the chosen one's rim, clear (each place after the chosen one moved 2.5 px).
- Lettering's hard print falls down and toward the end in RTL too, as a control's print does: to the left (it fell to the right, past the start of a logo or a title).
- `ComicNavigationBar`'s act stands on the tabs' glyph line and word line, a key in the act's colour, where it rose 5 px above them.
- The slider and the page dots show their focus as a browser's `:focus-visible` does (ui_core's `RawFocusShown`): after a key, not after a click, which on the web focused them and left the ring on.
- `RawForm` and `RawFormState` (ui_core) come with the main library, for a form's submit: `ComicTextField`'s and `ComicDateField`'s `validator` check under it.
- `ComicRadio.leading`: a picture of the choice between its mark and its name, such as a palette's swatches; a screen reader hears only the label. The example's and the README's palette picker show each palette's swatches beside its name.


## 0.7.1

- By day the six print runs read apart on any screen, not only on the cover: their gutters, panels and captions differ where offset, reprint, newsstand and sunday read alike. Reprint prints on seafoam stock with pale seafoam panels and apricot captions (lemon by night, as before). Newsstand sets white panels on a cool grey rack, its act a hot red (`0xFFFF3B3F`, was the red-orange `0xFFFF5233`) and its captions cyan (`0xFF7FD8F2`, was marigold; marigold still by night), as the switches that are on, the chosen options and the notices are. Sunday's panels are pale blue on soft blue stock and its act is mint (`0xFF5CCB8A`, was coral), so no two runs' acts are both a warm red. Offset, pulp and cosmic are unchanged; each run's words still read on all its grounds.
- `ComicPageDots` stand their marks one gap apart face to face, the current page's longer mark too: its neighbours stood 7 nearer it than the others stood to each other.
- A multi-select's chosen tag stands its words as far in from its start as its cross from its end (they stood 8 in against the cross's 11).
- A multi-select's `hintText` shows in the typing row while it is empty, under the chosen tags too, until `maxTags` are chosen: the row under the tags read as an empty band.
- The example's Foundations page shows the six print runs six across on a desk, each its run's panel on its gutter.

## 0.7.0

- Requires ui_core 0.7.2. Comic's tap floor is ui_core's finger floor, 40 by 40, under a finger and a pointer alike (it was 48 under a finger and 44 under a pointer): Comic's faces are drawn for a thumb on every platform. Faces drawn larger keep their size (a button and a field stand 48); what stood on the floor (a slider's thumb, a pager's dots, a breadcrumb's links, a context menu's items, a rating's stars) stands on 40. A `RawTapTargetScope` above the theme still sets an app's own. `ComicTapTarget.target`, `ComicTapTarget.touchTarget`, `ComicChromeMetrics.target` and `ComicChromeMetrics.touchTarget` are removed: read `ComicTapTarget.targetOf(context)`.
- `ComicChoices` on a wide screen, a multi-select's chosen tags and `ComicBreadcrumb` stand their faces their gap apart, their targets reaching into the room between (ui_core's `RawChipGroup`): two rows no longer stand the gap and the targets' slack apart.
- A `ComicBreadcrumb` that wraps starts every run on the trail's keyline: a step after the first leads with its separator, so a wrapped run starts with the chevron where the first step's words start and none ends on one. A wrapped run started 8 in, after a chevron left at the end of the run above.
- A sixth edition, `ComicThemeData.cosmic()`: an electric-violet act, a cyan group and acid-lime captions, by night on deep space. `ComicThemeData.presets` names the six; the example's Foundations page shows them side by side.
- `ComicThemeData.from` takes `caption` and `shade` as optional: with the act alone it takes the offset's process yellow and a group ink whose hue stands apart from the act. By night its grounds take the group's hue, as the editions' own do (they were a neutral near-black); by day a dark `background` becomes light stock in its hue. Its act- and group-coloured words read on the paper of a balloon or a caption too, not only on the page.
- Colours that must read are walked to a readable tone by ui_core's `RawPalette.readableTone` (Material's colour space, hue kept): a disabled control's words, the focus colour of an edition whose words read too faint for it, and the kit's tokens.
- In a language other than English a date or time picker's title is ui_core's (`RawPickerWords`: Select date, Select time, in the app's language) where it was Comic's English; in English it stays "Choose a date" and "Choose a time", and a `title` of the app's own still wins.
- A `ComicSwipeActions` command's panel is at least its words' width and inset, so at large text its words keep their inset from the panel's edges.
- Under large text a one-line field, and what stands as tall as a field (a select, segments, tabs, the pager and the stepper), is as tall as its words need (`comicWordsRoom`): at compact density, where the 40 floor would let a field stand 40 and cut into Shantell Sans's glyphs at 130% text, it stands 44.
- Removed, deprecated since 0.2.0 to 0.3.4: `comicEmanataLength`, `comicEmanataWeight`, `comicEmanataGap` and `comicEmanataSpread`; the `ComicStrokes(...)` constructor, `ComicStrokes.copyWith` and `ComicStrokes.look` (use `ComicStrokes.standard` or `ComicStrokes.bold`; `dart fix --apply` renames `look`); `ComicTypeface`'s `scale` (follow the platform's text scaling; `dart fix --apply` removes it); `ComicLocalizations`' `hour`, `minute`, `period`, `am` and `pm` (ui_core's `DesignLocalizations` says them in its 30 languages).
- The README opens with a whole app in 12 lines and links the docs and Stint.

## 0.6.2

- Requires ui_core 0.6.1.
- A `ComicTimePicker` writes its hours and minutes in the app's digits (Arabic's ٩ and ٠٥, Persian's ۹ and ۰۵), with ui_core's `formatDecimal` and `formatMinute`, as Material's time picker does, on either clock. Before, they were ASCII digits in every language. English reads as before.
- A `ComicTimePicker` keeps its hour left of its minutes in every language, as Material's time picker keeps them (a time reads ٩:٠٥ in Arabic too); AM or PM keeps its place on the reading side. Before, right to left put the minutes left of the hour.
- A `ComicPagination` too narrow for its numbers says where it stands in the app's language and digits (ui_core's `positionLabel`: Arabic's "٦ من ١٢"), as Material's `pageRowsInfoTitle` does; so do its page buttons' spoken names and a `ComicCarouselView`'s slides. Before, they said "Page 6 of 12" in every language. English still does.
- `ComicFormat`'s documentation says its shapes and digits are English in every language, and points to `RawWidgetsLocalizations.formatTimeOfDay` for an app's own time.

## 0.6.1

- A snack bar's action is the act (`ComicButton.filled`), as a Material `SnackBarAction` takes the accent; its dismiss stays a plain key. Before, the action and the dismiss looked alike.
- A `ComicDatePicker`'s chosen day writes its number heavy, as a `ComicCalendar`'s and a `ComicDateRangePicker`'s chosen days do. Before, it was the other days' weight.

## 0.6.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests).
- Types take ui_core 0.6.0's names: each `style` parameter and style field is a `RawStyle` (it was `DesignStyle`); `comicStyleOf` and `comicRim` give a `RawStyleOf`; the charts' (`ComicChart`, `ComicLineChart`, `ComicAreaChart`, `ComicBarChart`, `ComicSparkline`) `valueFormat` is a `RawChartValueFormat`, `ComicScrollArea.visibility` a `RawScrollbarVisibility`, `ComicThemeData.window` a `RawWindowSizeClass`, `ComicTapTarget.targets` a `RawTapTargets`, `ComicTreeView.controller` a `RawTreeController` and `comicInventory` a `RawInventory`; `ComicPopover.anchorBuilder` takes a `RawOverlayAnchor`, and `ComicDialogRoute` extends `RawModalDialogRoute`. ui_core keeps each old name but `DesignInventory` as a deprecated alias of the same type, and `dart fix --apply` moves them all.
- At night the chosen day of a `ComicDatePicker`, a `ComicCalendar` or a `ComicDateRangePicker`, and the chosen row of a `ComicWheelPicker`, carry the night line round their dark edge: the edge reads on the yellow and the cream on the night page. The dark edge alone was lost against the page.
- A `ComicCalendar`'s and a `ComicDateRangePicker`'s days meet on one rule, as a `ComicDatePicker`'s do: each resting day draws its top and start, and its end or foot where no day of the month follows. Where two days met, their two outlines stood a double rule.
- A calendar writes its days in the app's digits, as Material's does: `ComicCalendar` and `ComicDateRangePicker` by ui_core's `RawCalendarDayDetails.label`, `ComicDatePicker` by `RawWidgetsLocalizations.formatDecimal`. In Arabic the 20th reads ٢٠, not 20.
- A `showComicSnackBar` announcement with no title keeps its action and dismiss at the end of the message's line, as a Material `SnackBar` does, while the words fit beside them or the actions take at most a quarter of a phone's bar. Past that they stand on a line under the words. On a phone they always stood under the words, so "Changes saved" and its dismiss made a tall box.

## 0.5.1

- `showComicDatePicker`'s dialog is as wide as its calendar, as Material's is: on a wide screen it left an empty strip of paper at the month's end.
- A `ComicCombobox`'s list stands clear of its field, opened below it or above it, with a strip of paper between the two: their prints met, doubled at the end and notched the corner.
- The chosen day of a `ComicDatePicker` or a `ComicDateRangePicker`, and the chosen row of a `ComicWheelPicker`, keep a dark edge on their yellow at night: the cream rim all but vanished there.
- The screen of dots behind a modal no longer punches holes in the words under it. By day its dots print in the page's own lettering ink (`ComicColors.scrim`). At night the page is first dimmed under its dark ground, then screened in quiet navy dots that leave its lettering whole and keep it darker than the dialog over it.
- A `ComicDatePicker`'s rules are one weight: where two days met, their two outlines stood a double rule.
- In Comic's menus and lists, the row the keys or the pointer are on carries an ink rule at its start, so a keyboard user finds it at a glance: a faint wash alone told it from its neighbours.

## 0.5.0

- Needs ui_core 0.5.1.
- **Breaking:** parameters and fields take the names Flutter's widgets give the same jobs. `dart fix --apply` moves each call and read below; the old names are gone.
- Fields: `label`, `hint`, `helper` and `error` are `labelText`, `hintText`, `helperText` and `errorText`, as on `InputDecoration`: `ComicTextField`, `ComicInput`, `ComicTextArea`, `ComicSearchField`, `ComicPasswordField`, `ComicInputGroup`, `ComicSelect`, `ComicSelectField`, `ComicCombobox`, `ComicMultiSelect`, `ComicFormField`, `ComicFileUpload`, `ComicInputOtp`, `ComicReply`, `ComicCommand` and `showComicCommand`. `ComicSelectField.note`, `ComicNumberField.note` and `ComicFormField.help` are `helperText`, and `ComicTextField.prefix` is `prefixText`.
- `ComicMultiSelect.labelOf` is `displayStringForOption`, as on `Autocomplete`. `ComicRadioGroup`: `label` and `value` are `labelText` and `groupValue` (`RadioGroup`).
- `showComicDatePicker`, `showComicDateRangePicker` and `showComicTimePicker`: `confirm` and `cancel` are `confirmText` and `cancelText`, as on `showDatePicker`.
- `ComicToggleGroup`: `onChanged`, `multiple` and `allowEmpty` are `onSelectionChanged`, `multiSelectionEnabled` and `emptySelectionAllowed`, as on `SegmentedButton`.
- `ComicTabBar.onChanged` is `onTap` (`TabBar`). `ComicPageDots` and `ComicPagination`: `count` and `onChanged` are `pageCount` and `onPageChanged` (`PageView`).
- `ComicIconButton.selected` is `isSelected` (`IconButton`). `ComicListTile.destructive` and `ComicSheetAction.destructive` are `isDestructiveAction`, as on `CupertinoActionSheetAction`.
- `ComicTextSelectionControls.of` is `ComicTextSelectionControls.forPlatform`: in Flutter, `of` looks a value up from a `BuildContext`.
- **Breaking, no fix:** `ComicThemeData.lerp` is static and takes both themes, as `ThemeData.lerp` does: write `ComicThemeData.lerp(a, b, t)` for `a.lerp(b, t)`. The old call no longer compiles.
- **Breaking:** `ComicChart`, `ComicLineChart`, `ComicAreaChart`, `ComicBarChart` and `ComicSparkline` take ui_core's `valueFormat` in place of `format`, which is gone (no fix moves it: the two are different kinds of value). For `format: (v) => '${v.round()} h'`, pass `valueFormat: const DesignChartValueFormat(suffix: ' h', fractionDigits: 0)`, or `DesignChartValueFormat.custom` for words of your own. Left unset, the figures are whole numbers, as before. The format writes the value axis, the plate and what a screen reader hears in the reader's digits.
- `ComicCombobox`'s and `ComicMultiSelect`'s text input reads as expanded while its list shows and collapsed once it closes, as a combo box does. The combobox's chevron points up while its list shows.
- `showComicDatePicker` puts the keys on the chosen day (else today, or the nearest day allowed), so the arrows walk the month from there; they started on the dialog's first button. `ComicDatePicker.autofocus` does the same for a calendar on a page.
- `ComicFormField` paints its error state from ui_core's `RawInputDecorator` (`invalid`) and draws the decorator's own error line, so on a platform that takes no announcements the error is still heard as it appears, from that line's live region. Comic drew a line of its own, kept out of the semantics tree.
- A `ComicDialog`'s actions are laid out by ui_core's `RawActionBar`, as every look's are: in a row at the end while they fit, else one above another, each as wide as the dialog, the confirming one on top. Comic laid them out the same with its own bar.
- A snack bar or a toast raised from a `ComicScaffold` page with a `footer` stands above the footer, as a `Scaffold` keeps a snackbar above its footer; it used to cover the page's one action. (Comic raises them in the navigator's overlay, where ui_core's `RawToasterKeepClear` can't reach, so the scaffold tells them where its footer is.) Inside a `ComicShell` they already stood above the tab bar.
- `ComicSectionHeader`'s title is a header to a screen reader (its own node, flagged as a header; the note after it reads apart). It used to read as plain words.

## 0.4.1

- Needs ui_core 0.4.1.
- A `ComicMenuBar` item marked `isDestructiveAction` (ui_core 0.4.1's `DesignMenuEntry`), a Delete say, sets its
  words in the danger tone, as Comic's other menus set a destructive row's.
- A modal's page behind is screened in Ben-Day dots again, not dimmed by a flat grey wash: solid dots that cover as
  much of the page as `ComicColors.scrim`'s alpha would darken it, swelling in with the route. The page's colours
  stay their own between the dots, so a yellow tab under a dialog no longer turns mustard. `ComicColors.scrim` is a
  quarter black by day and a third by night, so the dots stand apart.
- `ComicCombobox` ends in the select's chevron, at the same place, so it reads as a field that opens a list.
- A `ComicCombobox` whose `initialValue` is an option's words starts on that option, taken: opened, it offers
  every option with that one chosen, not only the one it holds.
- An empty `ComicTextField`'s caret stands before its hint, not over the hint's first letter: while the caret shows,
  the hint moves in past it, clear by a letter's space. At rest it stands where a select's value does.
- A chosen `ComicListTile` keeps its words on the list's line: its yellow plate reaches past them at either side
  (beside a row's action, at its start only), where it used to step them in 8 px from every other row's.
- A `ComicDialog` whose actions don't fit in a row stacks them as one column, each as wide as the dialog, the
  confirming one on top. They used to keep their own widths at the end, a ragged stack.
- `showComicDatePicker` on a phone shows the whole month: its seven columns narrow to 40 to fit the dialog, as
  Material's calendar's days do, where Sunday's column was cut off.
- A chart's figures, on its axis and in what a screen reader hears, are the reader's: Arabic-Indic digits on an
  Arabic page, grouped as the locale groups. `ComicSparkline` says its range in the page's language.
- `ComicLetteringStyle` is a value, as `TextStyle` is: two with the same `outline` and `layers` are equal and hash
  alike.

## 0.4.0

- Stands on ui_core 0.4.0, on Flutter 3.47 or later as before. The ui_core types comic_ui's API names take their
  new names (`DesignTableController` is `RawDataTableController`, `DesignSheetEdge` is `RawSheetEdge`, and so on);
  `dart fix --apply` moves your code.
- `ComicRadioGroup` is Flutter's `RadioGroup`, each option a `RawRadio`, in place of ui_core's `DesignRadioGroup`,
  which ui_core 0.4.0 deprecates. It looks and moves as before and answers the same keys: one Tab stop, arrows that
  choose, and a tap that puts the focus on the option, the chosen one too. On iOS and macOS a screen reader now also
  hears each option as selected or not, as Flutter's `Radio` reads.
- `ComicTooltip` stands on Flutter's `RawTooltip`. A tip no longer shows at once when another closed less than
  300 ms before: each waits its own delay.
- A password field's show and hide reads as a button, selected while the password shows, as
  `IconButton(isSelected:)` does. It used to read as toggled.
- A `ComicToggleGroup` with `multiple` reads each of its toggles the same way, a button selected or not: it
  stands on ui_core 0.4.0's `RawSegmentedButton`. They used to read as toggled.

## 0.3.6

- A `ComicMenu` row shows the keyboard's focus as Comic's other parts do: a hard print inside its outline, along
  its bottom and end. The pointer's row keeps the plain tint.
- In a `ComicMenu` the pointer opened, the first Tab lights the row the keys stand on, as an arrow does. It used to
  move the focus to the next row with nothing shown.
- `ComicRadioGroup` takes its keys from ui_core's `DesignRadioGroup`, over Flutter's `RadioGroup`, and answers them
  as before: one Tab stop, at the choice or else the first option that can be chosen; arrows that choose as they
  move, wrap and pass an option that is off, Left going on right to left. Holding an arrow now repeats it, and an
  arrow onto the option already chosen no longer reports it again.
- Stands on ui_core 0.3.4.

## 0.3.5

- At 300% text a time picker's labels stay whole. Its words grow at most twice with the reader's text, as Material's
  time picker's, and its selects stand in a row only while each label fits its select on one line; else they stack.
  In a desk column "Minute" broke mid-word ("Minut / e").
- A closed select holds its value on one line and ends it with an ellipsis where it outgrows the field, as Material's
  `DropdownMenu`; its name and whole value are still read, and the open menu lists the value whole. At 300% text
  "Thursday" broke mid-word ("Thur / sday"). Where the value used to wrap whole onto a second line (at 200% text on a
  phone, "Standard delivery"), it now ends with an ellipsis, as Material's does.
- A tag input's tag stands on one line and ends with an ellipsis where it outgrows the field, as Material's chips'
  labels. At 300% text in a desk column a long tag overflowed its row.
- The example gallery's side nav grows wider when the reader's text makes a page's name outgrow it, so the names wrap
  only between words. At 300% text "Overview" broke mid-word ("Overvie / w").

## 0.3.4

- At 300% text a date picker's and a calendar's days fit. Their numbers grow at most twice with the reader's text,
  as Material's calendar on a phone: a `ComicDatePicker`'s grid no longer outgrows a phone and scrolls sideways, and
  a `ComicCalendar`'s numbers no longer fill their cells to the rules. The month's name grows at most twice too, as
  Material's calendar header: larger, "November" and "September" broke mid-word between the arrows.
- A wrapped heading's marks no longer cut into the line above. The lettering sets its lines 0.95 of its size apart,
  room enough for its plain capitals, but its accents, rings and Vietnamese tones reach higher. A heading whose
  letters carry them (French, Spanish, Nordic, German, Vietnamese) gets the least leading its own marks need, the
  same between all its lines, in `ComicLetters`, the parts' titles and `ComicLettering`. English keeps its leading.
- `ComicTimePicker` says its hour, minute and half of the day in the app's language: ui_core's
  `DesignLocalizations` words (`timePickerHourLabel`, `timePickerMinuteLabel`, `timeFieldDayPeriodLabel` and the
  AM and PM abbreviations), in its 30 languages. It said them in English in every one. In English the half of the
  day is named "AM/PM". `ComicLocalizations`' `hour`, `minute`, `period`, `am` and `pm` are deprecated, and a
  subclass no longer needs to give them.
- `ComicLocalizations.delegate` supports every locale, as ui_core's does. It supported English alone: a German or
  Arabic app that installed it met Flutter's warning that a delegate leaves out its locale, and the delegate was
  skipped. In another language it loads Comic's English words with the ones ui_core shares (Dismiss, Try again,
  Delete, a rating, the months and weekdays, a time's hour and minute) in that language, and
  `ComicLocalizations.of` does the same where no delegate is installed. `ComicLocalizations.forLocale` gives them.

## 0.3.3

- At large text sizes, three parts keep their words whole. A `ComicWheelPicker` row's words grow with the reader's
  text until their line fills the row (twice their size at the default height), so at 300% the rows no longer
  overlap and the band no longer cuts the chosen value. A `ComicShares` scale's words grow at most 1.3 times, as
  Material's slider label, and wrap only between words. A calendar's weekday initials grow at most twice, as
  Material's calendar, and never touch.

## 0.3.2

- Keyboard focus is Comic's own pop instead of an outline ring: the focused part lifts up and toward the start off a
  hard ink print of its outline, and its words stay on a plain fill. Rows, tabs and segments that stand edge to edge
  show the print inside their outline instead of lifting. A slider's knob grows and lifts off its print. The print's
  ink reaches 3:1 on the ground around it in every preset, by day and by night, and Reduce Motion shows it at once.
  A combobox's or multi-select's list starts on its field as the focus lifts it, its words on the field's.
- `comicEmanataLength`, `comicEmanataWeight`, `comicEmanataGap` and `comicEmanataSpread` are deprecated: Comic no
  longer draws focus emanata.
- `ComicSelectField` takes a `label`, shown above its box in the field-label style, and a `semanticLabel`. A screen
  reader names the select by it and reads the value after the name; the menu still opens from the box.
  `ComicSelect`'s label is its field's spoken name too.

## 0.3.1

- Hover and press give controls a plain ink tint, and a link's words darken under it to stay readable. Disabled
  buttons keep readable lettering on one solid fill.
  Panels, modal backdrops and lettering on illustrated covers keep patterns clear of words.
- Escape clears the inspected chart point even when another control has keyboard focus. Chart figures keep
  English and Arabic counts in reading order. A bar list's figures share one column, so a larger value never
  draws a shorter bar.
- Opening a page with a fixed tab strip keeps its initial scroll position.
- On a phone at twice the text size, the date picker shows all seven weekdays. Segments stack when their
  labels need more room, select values wrap, and bottom navigation leaves space between captions.
- The checkout and delivery examples validate the fields before confirming an order or saving details.
- Gallery buttons that open dialogs and sheets leave room for the keyboard focus outline when they wrap.
- Selected tags and message actions follow the corners of their enclosing field or bar with even spacing.
- Arabic gallery navigation, examples, chart data and dates use Arabic labels. Headings, card and sheet titles,
  menu bar items and action labels use a heavier fallback for Arabic and Hebrew lettering. Carousel cards grow to fit translated text.
- Pressable list tiles include the subtitle in their accessible name. Numeric range captions keep the lower price
  before the upper price in right-to-left layouts.
- In copied components, use `ComicScreened(muteFill: false)` in place of `ComicScreened(dots: false)` to retain
  the original fill colour.

## 0.3.0

Needs ui_core 0.3.0. Comic's parts take their behaviour from ui_core now and keep their print: the same panels, inks
and pops, with ui_core's keys, screen-reader words, focus and springs under them.

Breaking:

- `ComicWindowSizeClass` is gone. `ComicThemeData.window` is ui_core's `DesignWindowSizeClass`, on the same
  Material breakpoints, except that from 1600 wide it is `extraLarge` (Comic's `large` ran from 1200 up).
- `ComicTabBar` calls `onChanged` only when the tab changes. A press on the chosen tab, which called it again with
  the same index, does nothing now: ui_core's `DesignTabBar` reports changes only.

Changes:

- Menus light one row. In a menu bar's or a split button's menu, ui_core 0.3.0 lights the row the pointer moved over
  last or the one the keys moved to, and none in a menu the pointer opened until one of them moves. Comic's own quiet
  menu, which did this before, is gone.
- `ComicTooltip` is ui_core's `DesignTooltip` in Comic's balloon. It still waits 400 ms and stands under its
  control. It now stays while the pointer moves onto it, closes on Escape, shows one at a time, and opens at once along
  a toolbar after the first.
- `ComicKbd.shortcut(activator)` and `ComicKbd.labelOf(context, activator)` take a shortcut's keys from ui_core, in
  the platform's order and the reader's words. Comic spells them in words on a Mac too ("Shift+Command+N"), since its
  typefaces draw none of ⌃ ⌥ ⇧ ⌘.
- `ComicCombobox` takes `search` and `debounceDuration`, and `ComicMultiSelect` takes `debounceDuration`. While an
  app's search is on its way, both say "Loading"; when it fails, they say "Couldn't load results" and offer Try again,
  which the arrow keys reach.
- Dialogs and bottom sheets ride ui_core's routes. They open and close on springs: a dialog still pops in with a
  short bounce, and a sheet stops at its edge. A screen reader hears a dialog, and focus returns where it was. A
  bottom sheet now follows a drag down and a fling puts it away, and a `ComicBottomSheet` hands its scroll over to
  that drag. Under Reduce Motion both still cut, never fade. The router's sheet page on a desktop now pops in as a
  dialog does; before, it faded.
- The command palette keeps its field's focus when Enter runs a command, on the web too.
- A screen reader hears the page around a `ComicPreview`. Its app now stands in a semantics container of its own:
  on material_ui's `MaterialApp`, which puts none round its navigator, the preview's barrier hid what the page
  showed before it.
- `ComicTabBar` is ui_core's `DesignTabBar` in Comic's trough. It has one tab stop, arrows (mirrored right to left),
  Home and End. A screen reader hears "Saved, Tab 2 of 3". The thumb moves on a spring.
- `ComicWheelPicker` is ui_core's `DesignWheelPicker` on Comic's drum. Page Up and Page Down step five, typing jumps
  to a value, a snap springs, and each row that crosses the band ticks.
- `ComicChart` picks, steps and reads its points through ui_core's `DesignChart`. Up and Down move between series,
  Home and End go to the ends, and a screen reader steps point by point.
- The review checks come from `ui_core_test`, a dev dependency.

The pub.dev page opens with a picture of Comic, links to the live gallery, the API reference and the other looks, and a
quick start. The README's Material snippets stand on `material_ui`, Flutter's Material from 3.50, where `ComicTheme`
already gives a pushed `MaterialPageRoute` Comic's cut; the example and the tests import it too.

## 0.2.1

Needs ui_core 0.2.1.

- Reduce Motion on iOS calms Comic too. Flutter puts iOS's Reduce Motion in dart:ui's
  `AccessibilityFeatures.reduceMotion`, not in `MediaQuery.disableAnimationsOf`, which was all Comic read, so on an
  iPhone with Reduce Motion on, Comic's presses, eases and loops still ran. Comic now reads ui_core's
  `designReduceMotionOf`, which also covers Android's Remove animations and the web's `prefers-reduced-motion`.
  `ComicMotion.of` and `ComicMotion.durationOf` give cuts under any of them. The progress burst, the progress bar and
  the skeleton stop looping, and when the setting changes while one runs, it stops or starts at once.
- From ui_core 0.2.1: a menu or popover its anchor opened gives the focus back to the anchor as it closes, and Home
  and End in a menu keep the row they reach in view.
- The tests run in tiers. `flutter test --exclude-tags goldens,sweep` is the everyday run. It keeps a case of every
  matrix: each part, page and setting at least once, on a phone's touch and a desk's pointer. The rest of each
  matrix (every platform, width, mode, corner family and edition) is tagged `sweep`, and `flutter test` runs every
  tier. The behaviour checks are split into three files (the parts as drawn, the parts styled, the example pages), so
  they run side by side.

## 0.2.0

Comic draws its states in its own ink now: nothing on the page is see-through.

- Hovering a part lays Ben-Day dots on it and pressing swells them. A disabled part is screened, not faded: an ink fill
  (a filled or danger button, a ticked box, a chosen chip) becomes a Ben-Day screen of that same ink on the paper, a
  dot every 7 at every size, and its words, icons and lines stay solid in one screened ink that keeps 3:1 against the
  dots by day and by night. A part with no ink fill is screened back toward the paper, opaque.
- Buttons stand on a hard offset print and sink onto it when pressed: the filled and outlined buttons, the danger and
  split buttons, and icon buttons with a rim. Dialogs, snack bars and toasts stand on a plate.
- A dialog's, sheet's or side sheet's backdrop is a dot screen over the page that swells in as it opens. Give your own
  modal routes the same with `ComicScreenedRoute`, or draw it with `ComicScreenScrim`.
- The keyboard's focus ring goes round a part and its print, with emanata ticks at its corners.
- `ComicPageDots` with `onChanged` is one control: press a mark to go to its page, step with the arrow keys, Home and
  End for the ends; a screen reader adjusts it as a slider.
- The split button's menu pops in instead of fading.
- In an open list (a select's, a menu's, a menu bar's, a combobox's) the chosen option is printed in the caption's flat
  yellow beside its check; 0.1.0 gave the yellow to the row the pointer or the keys were on and marked the chosen one
  with the check alone. That row, the one Enter takes, now wears the hover's light dots on the card, so it never reads
  as a second choice or a divider; on the chosen row the dots print in the caption's ink. A combobox checks the option
  it took while its field holds its words, and a tree's picked row keeps the yellow, without a check.
- A select takes the keys as a desktop select does. Down opens it, as Enter and Space do, on the chosen option (the
  first when none is). In the list the arrows wrap, Home and End go to the ends, and a typed letter jumps to the next
  option it starts (letters typed in a run spell the start). Enter chooses and Escape dismisses, and either way the
  focus goes back to the field, after a pointer opened it too. Its field tells a screen reader whether the list is
  open: expanded while it's up, collapsed otherwise.
- A combobox's and a tag input's list (ui_core 0.2.0's own keys): Down or Up on a closed list opens it without moving,
  on a combobox's option taken (else the first), and shows every option until the words are edited, where 0.1.0's
  combobox opened nothing on an empty field; the arrows wrap. A menu bar's menu jumps to a typed letter, as a select's
  list does. `ComicCombobox.isOptionEnabled` and `ComicMultiSelect.isOptionEnabled` mark options that can't be taken:
  in the secondary ink, passed over by the keys, the pointer and Enter. Their list keeps one highlight, the pointer
  moving it and the keys going on from it (ui_core's `highlightFollowsPointer`, on), as a native menu's does: the
  pointer's row and the keys' wear the same dots, and two would read as two current options. A long list opens with
  its value in view, and Android's back closes an open list or popover before it pops the page. `ComicCombobox.maxOptions` caps the matches of
  typed words alone. Enter keeps the focus in a combobox and in a tag input, for the next tag, where Flutter's done
  dropped it (`ComicBareEditor.onEditingComplete` for an editor of your own), and keeps the field's text input, so a
  browser goes on taking the typing after Enter (a field told of a submit restarts its input, and the web's restarted
  input took none: give an editor that keeps its focus `onEditingComplete`, not `onSubmitted`). A menu row's shortcut
  stands with its capitals on the row's middle.
- Every open menu (a select's list, an overflow menu, a menu bar's menu, a split button's) has one current row. The
  pointer moves it: a row the pointer moves over takes the focus, and the keys go on from there, so the pointer's row
  and the keys' never read as two. A menu the pointer opened lights no row until the pointer moves over one or a key
  is pressed: the first Down, Home, Enter or Space lights the first row (a select's, its value) and does nothing
  else, where it moved past it or took it. A menu the keys opened (Enter, Space, Down) lights the first.
- A page change is a cut on every platform: a page pushed or popped stands in its place, whole, in its first frame,
  where Flutter's default slid or zoomed it in from the side. `ComicTheme` gives it to the routes it reaches, Comic's own
  pages among them; give `comicPageTransitions` to your `MaterialApp`'s `PageTransitionsTheme` and the
  `MaterialPageRoute`s you push cut too, as the example does (the README shows the line). comic_ui's own theme is
  material_ui's, which Flutter's `MaterialPageRoute` never reads; the one map fits both Materials. On iOS the edge
  swipe still takes a page back, the page following the finger: the map wraps the cut there in ui_core's
  `DesignSwipeBackPageTransitionsBuilder` (`ComicPageTransitionsBuilder` alone takes no swipe).
- A `ComicTier` lays its panels across from 600 up, a tablet's width as a desk's, in the 16 gutter; 0.1.0 reflowed it as
  on a phone up to 1024, so a tablet showed a phone's stretched column. Its `phone` layout holds under 600 alone, as
  its documentation said, and a column under 130 still reflows.
- Every control stands on the design kit's tap target: the box it takes in a layout, the area a tap reaches and the
  box a screen reader outlines are now the same. Comic's floors stay 48 by 48 for a finger and 44 by 44 for a pointer;
  declare others with a `DesignTapTargetScope` above `ComicTheme`. A bare checkbox, the rating's stars, a month's
  arrows, the back button, a carousel's first arrow and the breadcrumb trail's first step keep their faces on the
  column's keyline, the target growing away from it (`ComicIconButton.targetAlignment` for your own). **Breaking:** an
  icon button or checkbox narrower than the floor now takes the floor's width in a row, where 0.1.0 let its target
  stand outward over its neighbours. Pick touch or pointer floors with `DesignTapTargetScope`, no longer with
  Material's `materialTapTargetSize`.
- `ComicFormField` round a group of choices or radios lets a screen reader reach each choice on its own; it read the
  whole group as one button. `group` says so for a group of your own.
- A tap anywhere in a text field's frame focuses it, beside its words too, and a focus ring inside a panel keeps plain
  corners where the panel's edge would cut its ticks.
- `ComicSpace`, the spacing scale on a 4-point grid. Every part takes its gaps and insets from it; a few moved by a
  point or two to sit on the grid.
- `ComicBrand` and `ComicNavItem` live in their own library, still exported from `comic_ui.dart`, so a bar copied out
  of the package keeps reading them.
- `ComicStyle` and `ComicStyleOf` are now the design kit's `DesignStyle` and `DesignStyleOf` under Comic's names. The
  slots and calls are the same, so your code builds as it was, and a style made for another look on the same kit
  works here too.
- Fields, sheets and menus no longer crash in apps set to a language other than English; their built-in labels
  now follow the app's language.
- The parts' shared words come in 30 languages. Add `DesignLocalizations.delegate` to your app's
  `localizationsDelegates`, and its `supportedLocales` to yours, and they follow the reader's language.
- The command palette's backdrop is the dot screen too; it was a flat dim.
- At large text sizes a button is never narrower than its longest word, and a timed row's time never breaks. On a
  phone, the cover's balloon moves under the burst rather than break a word, and the splash's note wraps before the
  burst. A note box's hint wraps over its lines.
- The example gallery reads in Arabic when it runs right to left, on every everyday screen.
- Comic's lettering falls back to its text face for a script the display face lacks, so Arabic and other scripts show
  instead of empty boxes. A tilted stamp takes the room its corners reach, and the cover's date box stacks under the
  issue and price at large text on a phone.
- On the web, lettering laid out before a fallback font arrived kept its empty boxes; it lays out again when the
  system's fonts change, as Flutter's own text does. Words in a right-to-left script are lettered in the text face,
  the burst's words over and under its number too: the display face's slanted "!" sat over the script's last letter.
- A burst keeps its words off its outline: they fit with a little of the fill between them and the star's edge,
  checked along each line and not only at its corners, where a valley between two spikes could cut in.
- By night the modal screen is printed in the night's cream line (`ComicColors.scrim`): a reverse screen that knocks
  the black ground back, as black dots knock the paper back by day. Black dots on the night's black screened nothing
  but the cream words, and cut those into pieces.
- By night `ComicTextField(onPaper: true)` stands on the night card in cream, as every field does; it stayed on day
  paper with its cream rim lost in its fill.
- A phone's tab bar whose tabs need more than its row (at large text) holds its rim at the row's ends and scrolls the
  tabs inside it, each at its own width, so the next tab shows, cut by the rim; the chosen tab is scrolled into view.
  The rim used to scroll away with the last tab, and nothing showed there was one.
- At large text on a phone, the cover's last box above the date runs to the row's end, where bare art showed through.
- `ComicTheme.of` gives Comic's default theme (Offset, by day) when no `ComicTheme` is above, as `Theme.of` does;
  `ComicTheme.maybeOf` still answers null. Selecting text on iOS no longer throws when your `ComicHost` sits under
  `home` rather than in the app's `builder`.
- Every part describes the values it was built with in Flutter's inspector and in a failing test's widget tree, its
  defaults hidden.
- A value out of its range now asserts in debug builds: a field of no lines, a number field that steps by nothing,
  progress past 1, a review of more than five stars, a badge or count below zero.
- Every example in the API docs is compiled and run by the package's tests.
- `comicInventory`'s calendar, data table, tree view and scroll area specimens dispose the controllers they make; they
  made a new one on every build and never disposed it.
- The internal render boxes `ComicPressFace`, `RenderComicPressFace`, `RenderComicOutward` and `RenderComicRowReach` left
  `comic_parts.dart`, the copy-out parts library, which may change in any version.
- Customising keeps Comic a comic. Deprecated, each still working until a later version removes it:
  - `ComicShapes.rounded` and `ComicThemeData.copyWith(shapes:)`: Comic is square, with only speech and heads round.
    Give one part its own corner through its style's `shape`.
  - `ComicThemeData.copyWith(motion:)`: Comic's motion is a quick cut and a small pop. Reduce Motion still turns it
        into cuts (`ComicMotion.still`) by itself.
  - `ComicTypeface.scale` and the `scale:` of its constructors and `copyWith`: the platform's text scaling serves
    readers without breaking the lettering. `dart fix --apply` removes the argument.
  - Strokes come in two steps, `ComicStrokes.standard` (the look's own contours, a theme's default) and
    `ComicStrokes.bold`. The `ComicStrokes(...)` constructor with free widths and `ComicStrokes.copyWith` are
    deprecated; `ComicStrokes.look` is now `ComicStrokes.standard`, and `dart fix --apply` renames it.
- A part whose style gives a see-through fill or overlay asserts in debug builds, naming law 1 (flat opaque inks). It is
  an assert, not a clamp: a release build draws the colour as given.
- Flutter's own widgets under Comic (a text field's selection, a Material part an app adds) set their words in the
  theme's text face, so a `ComicTypeface` you give reaches them. 0.1.0 always used Shantell Sans.
- The example gallery's Customize panel no longer offers rounded corners or a type scale.
- The example gallery follows a link the browser pushes after it starts (an address you edit, or Back to the
  opening link) in place; it threw, having no named route for it. At a desk, the splash's cabin stands clear of its
  title.
- The 0.1.0 notes said every part takes a `style:`. The parts that do are buttons, fields, choices, the pickers,
  surfaces, raised surfaces, avatars and badges, and the README lists them. The README no longer promises `Widget`
  slots beside the `String` labels.

## 0.1.0

First release of Comic: a Flutter design system that draws an app as a page of a printed comic.

- Five print editions (offset, reprint, newsstand, pulp, sunday), each with a day and a night issue, and
  `ComicThemeData.from` for an edition in your own colours. `ComicTheme` installs under MaterialApp, CupertinoApp or
  WidgetsApp; `AnimatedComicTheme` moves between themes.
- Everyday parts: `ComicButton` (outlined, `.filled`, `.text`, and `isDestructiveAction` on each), icon and send
  buttons, links, text fields, text areas, search, one-time codes, selects, comboboxes, checkboxes, radios, switches,
  sliders, segmented buttons, chips (`ComicChip.filter`, removable with `onDeleted`), steppers, date and time pickers,
  file upload.
- Pages and navigation: scaffold, app bar, navigation bar, rail and drawer, tabs, breadcrumbs, pagination, carousel.
- Lists and containers: list sections and tiles, switch and check rows, cards, panels in tiers, data tables,
  disclosure groups.
- Raised surfaces: dialogs, bottom sheets, action sheets, menus, popovers, tooltips, snack bars and toasts, each with a
  `showComic...` function that handles focus, dismissal and Escape.
- Status and data: badges, tags, avatars and avatar groups, progress, skeletons, empty, loading and error states,
  ratings; line, area and bar charts (`ComicChartType`), pie charts, sparklines.
- Comic's own: speech and thought balloons, captions, the burst, sound effects, Ben-Day dots, covers and splashes.
- Every change of a part's state animates in Comic's motion (a quick cut, a short pop): presses sink onto their print,
  fills, rims and words move to their new state, the focus ring inks in, and day turns to night. Reduced motion
  switches at once.
- Per-state styles (`ComicStyle`) for every part, above its component theme.
- Flutter's conventions: `value` and `onChanged` on every control (a null callback disables it), an optional
  `focusNode` and `autofocus` on every part with one focus target, an optional `controller` on every field, and
  Flutter's names (`initialValue`, `maxLines`, `firstDate`, `destinations`, `isError`, `waitDuration`).
- Keyboard focus and activation, screen-reader labels, roles and states, 48 by 48 touch targets, text scaling,
  right-to-left layouts and English words through `ComicLocalizations`.
- Bundled Bangers and Shantell Sans; `ComicGlyphs` on Lucide icons.
- `comic_parts.dart`: the tokens, painters and helpers the parts are built from, for copying a part into your app.
