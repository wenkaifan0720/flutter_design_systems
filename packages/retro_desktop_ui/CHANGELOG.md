## 3.0.0

- **On ui_core 3.** retro_desktop_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own: retro_desktop_ui depends on `ui_core_host` and `ui_core_inventory` beside ui_core. Nothing retro_desktop_ui draws or does changes. Take `retro_desktop_ui: ^3.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **The imports your app changes.** `package:retro_desktop_ui/retro_desktop_host.dart` still carries the host layer (`package:ui_core_host/ui_core_host.dart` now) and `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` with it. An app that imported ui_core's `host.dart` or `inventory.dart` itself imports `package:ui_core_host/ui_core_host.dart` or `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.

## 2.1.1

- **A slider's cursor follows its state.** `RetroDesktopSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. Its track showed the grab cursor. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **The reorderable list grabs.** `RetroDesktopReorderableListView` shows the grab cursor over a grip and grabbing over the whole list while a row is dragged, as ui_core's list does. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `hovered` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.0

- **2.1: every style slot, and presets with range.** Additive: untouched, every part draws exactly as in 2.0 (the
  published goldens move by nothing).
- **Every part reads every slot that applies.** Each part draws the `RetroDesktopStyle` slots it has a place for,
  from its `style:`, then its slot on the theme, then the look's own: fixed, least and most size, shape, radius and
  corners, side, depth and shadows, padding, text style, icon size, cursor and the tap target. A check's, a radio's,
  a switch's, an avatar's, a rating's and a step's box take a fixed size; a group box, a progress bar, a day tile, a
  divider, a picture, a skeleton and a scale bar their sizes. A slot that can't apply to a part is named in its
  `style` doc ("`x` doesn't apply: ..."), and each doc still ends with what it reads.
- **The tap target is a floor.** `tapTargetSize` raises a part's reach and never takes it under the look's floor of
  40: a 13-point check keeps a 40 target. (2.0 let a smaller size, zero among them, shrink the reach to the face.)
- **Button strips are buttons.** `RetroDesktopButtonGroup`, `RetroDesktopToggleGroup` and
  `RetroDesktopSplitButton` draw their frame from the style's paint (fill, edge, side, shape, radius, corners, depth,
  shadows) over the button theme, and each segment takes the style, then the button theme, for its words, padding,
  sizes, alignment, foreground builder, cursor and tap target. The rules between segments take an app's side, its
  colour and width, as the frame does. The button theme's cursor, alignment and foreground builder no longer land on
  the frame itself.
- **States keep their signal under a plain side.** A plain `side` gives a line its width and shape in every state;
  a field in error keeps its ring in the words' ink, a checkbox its outer ring, a select its note, and a part turned
  off its half strength.
- **A held segment reads in a one-bit palette.** Where a palette's shade is its words' own ink (black and white by
  night), a held or chosen segment keeps the face's ground and shows by its turned-in bevel; its words were lost on a
  ground of their own colour.
- **For parts of your own.** `retroDesktopStyleSizes` (a style's least, most and fixed sizes as constraints),
  `retroDesktopStyleBox` (the size a drawn part takes under them) and `retroDesktopShapeSet` (whether a style sets
  an outline of its own) are the reads Retro Desktop's parts use; `retroDesktopPartStyled` sizes the box it wraps by the style and
  takes `sized: false` for a part that sizes its own marks (a rating's stars).
- **Presets with range.** The example's presets differ in size as well as look: 13-point checks and radios in Teal
  desk, 12 in One-bit, 16 with controls at least 36 high in Workstation, 20 with controls at least 40 in Paper.
  Graphite is built fine as well as grey: a hairline bevel, 14-point checks and radios, the compact density and
  capsule tags.
- **Make it yours** in the README shows sizes and shapes set for the whole app on the theme and for one part by its
  `style:`.

## 2.0.0

Retro Desktop goes from 0.9 to 2.0: the 1.0 round below never shipped on its own, and 2.0 adds what makes the look an
app's own. From 2.0.0 a change that breaks an app comes only in a major release.

- **Everything the look draws is a setting.** Nothing is held to a range any more: a shape, a corner's cut, a side's
  width, a bevel's depth, a density's share, a stroke, a focus ring and a progress mark's size are drawn as given
  (0.9 snapped a style's `shape` to the pixel grid, capped a cut at 2 and a side at 2, and held density between a
  fifth less and a fifth more). `RetroDesktopShapes.onGrid` stays as a helper for an app that wants its own outline
  kept to the grid; the parts no longer call it.
- **Colours as given.** `RetroDesktopThemeData.from(primary:)` and `RetroDesktopThemeData(colors:)` use the colours
  you give: no colour is walked lighter or darker to reach a contrast ratio, and the theme's `readable` is gone.
  `RetroDesktopColors(chartTones:)` sets a chart's data inks as given; left out, they are five hues a fifth of the
  wheel apart at one tone (dark by day, light by night) where 0.9 walked each to a contrast. The six palettes of the
  look's own keep the inks 0.9 drew them in.
- **Words are widgets.** A title, label, message or note takes a `Widget`: a `Text` is drawn in the look's lettering
  (its own style merged over the part's), any other widget as given; the part's semantics read the text of a `Text`.
  Fields take `label`, `hint`, `helper` and `error` widgets beside their strings; `RetroDesktopTable`,
  `RetroDesktopDataTable`, `RetroDesktopTreeView`, `RetroDesktopToggleGroup`, `RetroDesktopChoices` and
  `RetroDesktopCombobox` take a builder for their cells, labels or options; `RetroDesktopTooltip` takes `content`.
  A router shell's `RetroDesktopTab` takes its glyph as a widget.
- **A theme and a style for every part.** Eighteen more part themes on `RetroDesktopThemeData` (`tagTheme`,
  `breadcrumbTheme`, `tableTheme`, `treeTheme`, `timelineTheme`, `calendarTheme`, `popoverTheme`,
  `menuBarTheme`, `scrollTrackTheme`, `scrollThumbTheme`, `scrollArrowTheme`, `statusTheme`, `groupBoxTheme`,
  `windowShadeTheme`, `ratingTheme`, `paginationTheme`, `colorPickerTheme`, `desktopTheme`), and a `style:` on
  every part, the signature parts and states among them; a part's style wins over its theme, its theme over the
  look's.
- **Every style says what it reads.** Each part's `style` ends its doc with the slots the part reads ("Reads only
  ..."). `RetroDesktopReorderableListView.style` was read nowhere (a no-op since it was added): it now draws the
  list's frame, its rows' ground (`fill`) and their words (`foreground`, `textStyle`).
- **An app's drawn glyph keeps its size.** A glyph an app draws with a builder (`RawGlyphs`) stands at the icon size
  in force, centred, where a part gives it a fixed cell: it was stretched to the cell, as an `Icon` never is.
- **Text styles by role.** `RetroDesktopThemeData(textStyles:)` takes a `RetroDesktopTextStyles`: a style of your own
  merged over any role of `textTheme` (chrome, small, sub, head, big, title, body, row, read, note, caption, meta,
  figure), with `copyWith`, `lerp` and equality.
- **Signature options.** On the theme, each over the appearance's own: `desktop` (dither, solid, checker, bricks,
  weave, a `RetroDesktopPattern.bitmap` of your own rows, a tiled `.image`), `titleBar` (pinstripes, band, gradient,
  dither or plain; the title centred or at the start; boxes or buttons), `bevel` (depth, hard or soft, in on press),
  `busy` (wristwatch or hourglass), `scrollArrows` (split, together or none), `strokes` and `focus`.
- **Presets as code.** `example/lib/presets/presets.dart` and the README's Make it yours build five themes from these
  settings (Teal desk, Graphite, One-bit, Workstation, Paper) for an app to copy; between them every option appears.

- **Glyphs by role.** `RetroDesktopThemeData(glyphs:)` takes ui_core's `RawGlyphs`: the look's own glyph for each role
  (the chevrons, close, check, sort, calendar, search, clear, the eye, the grip, busy and the rest) with yours merged
  over it, `RawGlyphs.icons({RawGlyph.close: myIcon})` for icons or a builder for any widget; a role that points
  mirrors right to left. `RetroDesktopGlyph(RawGlyph.close)` draws a role from the theme in a part of your own.
- **Faces as ui_core's `RawTypeface`.** `RetroDesktopTypeface(chrome:, body:, mono:)` takes a `RawTypeface` each (its
  family, package, fallback and cap height): words the look centres on a face stand on that face's own cap height.
- **Tokens of your own.** `RetroDesktopThemeData(extensions:)` carries an app's `RawThemeExtension`s, copied and
  lerped with the theme; `theme.extension<T>()` reads one.
- **Motion as ui_core's `RawMotion`.** `RetroDesktopMotion(press:, state:, move:, raise:, travel:, leave:)` takes a
  `RawMotion` each (`RawMotion.none`, `.timed(duration:, curve:)`, `.spring(...)`), still instant by default;
  `RetroDesktopMotion.of(context)` gives the `RetroDesktopTimings` they come to, a duration and a curve per role, all
  instant under Reduce Motion.
- **Every style slot drawn.** A part's `style:` (`RetroDesktopStyle`, ui_core's `RawStyle`, which
  `RetroDesktopStyle.from(fill:, foreground:, borderRadius:)` builds from plain values) now draws `iconColor`,
  `borderRadius` (cut in the look's corners, or rounding your own border in its own corner style), `maximumSize`,
  `fixedSize`, `alignment`, `mouseCursor`, `depth` (the bevel's width; 0 is flat), `shadows` (as given, by day and by
  night), `tapTargetSize` (on the buttons; `Size.zero` hugs the face), `motion` and the background and foreground
  builders.

### Moving from 0.9

1. Raise the constraint to `retro_desktop_ui: ^2.0.0`, and `ui_core: ^2.0.0` where the app names ui_core itself, and
   run `dart fix --apply` (the package's `lib/fix_data.yaml`). It renames `RetroDesktopHost(light:, dark:)` and
   `RetroDesktopPreview(light:, dark:)` to `theme:` and `darkTheme:` (and the fields),
   `RetroDesktopRangeSlider(semanticFormatterCallback:)` to `valueLabel:`, and `RetroDesktopInput` to
   `RetroDesktopTextField`.
2. **Wrap words in `Text`.** dart fix cannot wrap an argument, so the analyzer lists each one ("The argument type
   'String' can't be assigned to the parameter type 'Widget'"): `title: 'Save changes'` becomes
   `title: const Text('Save changes')`, and a list of words `tabs: ['One', 'Two']` becomes
   `tabs: const [Text('One'), Text('Two')]` (`RetroDesktopTabBar.tabs`, `RetroDesktopWindow.status`). The
   parameters: `RetroDesktopActionSheet` (`title`, `message`, `cancelLabel`), `RetroDesktopAlert` (`title`, `body`,
   `meta`), `RetroDesktopAmount` (`label`, `unit`), `RetroDesktopAppBar` (`title`, `subtitle`), `RetroDesktopBanner`
   (`title`, `message`), `RetroDesktopBigFigure` (`unit`), `RetroDesktopBottomSheet` (`title`), `RetroDesktopButton`
   (`label`), `RetroDesktopCard` (`title`), `RetroDesktopCheckRow` (`label`), `RetroDesktopChecklist` (`title`),
   `RetroDesktopChip` (`label`), `RetroDesktopDayTile` (`month`, `weekday`), `RetroDesktopDialog` (`title`,
   `message`), `RetroDesktopDialogAction` (`label`), `RetroDesktopDisclosure` (`title`, `subtitle`),
   `RetroDesktopDocument` (`title`), `RetroDesktopEmpty` (`title`, `body`), `RetroDesktopEmptyState` (`title`,
   `message`), `RetroDesktopErrorState` (`title`, `message`), `RetroDesktopFigureHero` (`title`, `unit`, `subtitle`),
   `RetroDesktopFlag` (`label`), `RetroDesktopGaugeBlock` (`endLabel`, `footStart`, `footEnd`), `RetroDesktopGroupBox`
   (`title`, `count`), `RetroDesktopHatchBars` (`spanWords`), `RetroDesktopHeroHeader` (`title`, `eyebrow`),
   `RetroDesktopLinearProgressIndicator` (`label`), `RetroDesktopLink` (`label`), `RetroDesktopListSection` (`title`,
   `footer`), `RetroDesktopListTile` (`title`, `subtitle`, `note`, `figure`), `RetroDesktopLoadingState` (`title`,
   `message`), `RetroDesktopMeter` (`label`), `RetroDesktopMonthHead` (`title`), `RetroDesktopPartHead` (`title`,
   `subtitle`), `RetroDesktopPictureCard` (`title`, `subtitle`, `figure`), `RetroDesktopPopover` (`label`),
   `RetroDesktopPopupButton` (`value`), `RetroDesktopRangeShape` (`unit`, `keyLabel`, `dry`, `wet`),
   `RetroDesktopRangeSlider` (`label`), `RetroDesktopReadingHead` (`title`, `subtitle`), `RetroDesktopSectionHeader`
   (`title`, `subtitle`), `RetroDesktopSegmentedButton` (`label`), `RetroDesktopSheet` (`title`), `RetroDesktopSlider`
   (`label`), `RetroDesktopSnackBar` (`message`, `title`, `actionLabel`), `RetroDesktopSpanBar` (`fromLabel`,
   `toLabel`, `startLabel`, `endLabel`), `RetroDesktopSplitButton` (`label`), `RetroDesktopStatusView` (`title`,
   `message`), `RetroDesktopSuccessState` (`title`, `message`), `RetroDesktopSwitchRow` (`label`),
   `RetroDesktopTabBar` (`tabs`), `RetroDesktopTag` (`label`), `RetroDesktopTaskRow` (`title`, `subtitle`, `time`),
   `RetroDesktopTreeBars` (`totalName`), `RetroDesktopWindow` (`title`, `info`, `infoEnd`, `infoFlag`, `status`),
   `RetroDesktopWindowShade` (`title`).
3. Icons: where a part took an `IconData`, wrap it: `icon: RetroDesktopGlyphs.book` is
   `icon: const Icon(RetroDesktopGlyphs.book)`; a function that gave one (`iconOf`) returns the `Icon`, and a router
   shell's `RetroDesktopTab(RetroDesktopGlyphs.folder, 'Files')` is `RetroDesktopTab(Icon(RetroDesktopGlyphs.folder),
   'Files')`.
4. Density and appearance: `RetroDesktopDensity.values` and a `switch` over the enum go; compare with the
   constants or read `share`. `RetroDesktopAppearance` is a class too (its title bar, bevel, focus ring, busy mark
   and scroll arrows open to `copyWith`): a `switch` over it needs a default branch.
5. Focus: `copyWith(focus:)` takes a `RetroDesktopFocusRing` (colour, width, gap, inside or outside, dotted), any of
   them drawn as given: `RetroDesktopFocusRing.platinum.copyWith(color: c)` is Platinum's ring in your colour.
6. **Your own colours.** A brand colour 0.9 darkened to read is used as given: give `from(primary:)` the shade you
   want to see, or set `colors.highlight` and `colors.onHighlight` yourself. A `surface` is used as given too: pass a
   lighter one where 0.9's lift was relied on.
7. **Your own shapes.** A style's `shape` or a theme's `shapes` that 0.9 snapped or replaced is drawn as given; to
   keep 0.9's outline, pass it through `RetroDesktopTheme.of(context).shapes.onGrid(shape, fallback)`.
8. The palettes: `RetroDesktopThemeData.presets`, `.palettes`, `.preset(id, brightness)`,
   `RetroDesktopTheme.preset` and the factories `lagoon()`, `berry()`, `marmalade()`, `slate()` and `lime()` are
   gone. Classic is `RetroDesktopThemeData.classic(brightness)` and `defaultPalette`. For another, copy its
   `RetroDesktopColors` from the docs site and pass `RetroDesktopThemeData(colors:)` by day and by night to
   `RetroDesktopApp(theme:, darkTheme:)` (or the host's); where the app stored a palette id it no longer offers, read
   it as `defaultPalette`. A theme's `id` is `classic` or `custom`.
9. Layout: `RetroDesktopColumn`, `RetroDesktopRow`, `RetroDesktopGridOf`, `RetroDesktopReach` and the other
   layout helpers, `RetroDesktopPressable`, `RetroDesktopHighlight`, `RetroDesktopOnHighlight`,
   `retroDesktopStates`, `retroDesktopTouchEditing` and `retroDesktopDeskWidth` are in
   `package:retro_desktop_ui/retro_desktop_parts.dart`; import it where a file of your own builds a part with them.
   The `Render*` classes are private but `RenderRetroDesktopColumn`, whose children carry
   `RetroDesktopColumnParentData`.
10. `RetroDesktopTab` is in `package:retro_desktop_ui/retro_desktop_host.dart`, with the host's pages.
11. `RetroDesktopInventoryGallery` and the example's "All components" page are gone: the gallery shows every part by
    kind. The text field's and text area's deprecated `initial` is gone: use `initialValue`.
12. An app on `MaterialApp` with `RetroDesktopHost` in its `builder` may move to `RetroDesktopApp` (the same
    parameters, and `theme`, `darkTheme`, `palette`, `brightness`, `density`) and drop material_ui; it need not.
13. A file that imported `package:flutter/services.dart` only for the text input types may drop it
    (`unnecessary_import`).
14. **Faces.** `dart fix --apply` turns `RetroDesktopTypeface(chromeFamily: 'Brand')` into
    `RetroDesktopTypeface(chrome: RawTypeface(family: 'Brand'))` (`bodyFamily` and `monoFamily` too). A read of
    `typeface.chromeFamily` is `typeface.chrome.family`.
15. **Motion.** A `Duration` given to `RetroDesktopMotion` is a `RawMotion`:
    `RetroDesktopMotion(state: Duration(milliseconds: 100))` is
    `RetroDesktopMotion(state: RawMotion.timed(duration: Duration(milliseconds: 100), curve: Curves.linear))` (0.9's
    curve; leave `curve` out for ui_core's ease). Its `enter`, `exit` and `standard` curves are gone: each role carries
    its own. `RetroDesktopMotion.of(context)` returns `RetroDesktopTimings`, whose durations read as before
    (`.state`); dart fix renames its `standard`, `enter` and `exit` to `stateCurve`, `raiseCurve` and
    `leaveCurve`.
16. **A field's words from before 0.5.** `label`, `hint`, `helper` and `error` on a field are widgets again in 2.0,
    so the 0.5 renames to `labelText`, `hintText`, `helperText` and `errorText` no longer run on them: where the
    analyzer finds a `String` there, write the `...Text` name or wrap the words in `Text`.

### From the 1.0 round

- **ui_core 2.0.** This release needs ui_core 2.0.0.
- **`RetroDesktopApp`: Retro Desktop's own app widget**, on Flutter's `WidgetsApp` as `CupertinoApp` is, with its
  parameters (`home`, `routes`, `RetroDesktopApp.router`, `locale`, `builder` and the rest) and Retro Desktop's
  own: `theme`, `darkTheme`, `palette`, `brightness` (null follows the device), `density` and `duration`. It
  mounts `RetroDesktopHost`, builds every named route as a `RetroDesktopPageRoute` (the page changes in place),
  gives the look's scroll bar, ui_core's words, Retro Desktop's dates and numbers, the direction of the app's language
  (an Arabic or Hebrew app reads right to left with no translations of its own) and the Material and Cupertino words a
  text field's menu reads. An app needs no MaterialApp and no material_ui import: the README installs
  `retro_desktop_ui` alone. `MaterialApp`, `CupertinoApp` or `WidgetsApp` with `RetroDesktopHost` in its
  `builder` works as before.
- **One scroll bar, the look's.** `RetroDesktopScrollBehavior`, which `RetroDesktopApp` installs, gives an app's own
  scroll views the theme's bar and no glow or stretch, so a list never shows Flutter's grey bar beside the look's.
- **One palette and your own.** The package carries Classic, `RetroDesktopThemeData.defaultPalette` and
  `RetroDesktopThemeData.classic(brightness)`, and the ways to build yours: `RetroDesktopThemeData.from(primary:)`
  for a brand's highlight, `RetroDesktopThemeData(colors:)` for every colour (Classic's `colors` with `copyWith`),
  and `RetroDesktopThemeData.fromPalette` for an app's own `RawNamedPalette`s in a palette menu. The five other
  palettes (lagoon, berry, marmalade, slate, lime) are code to copy on the docs site; the suite keeps checking them as
  an app's own colours. The README's Palettes section is now Colour.
- **A palette swatch.** `RetroDesktopPaletteSwatch(palette)` draws `RetroDesktopThemeData.defaultPalette` (or an
  app's own `RawNamedPalette`) beside its name in a settings choice: a little desk in the palette's colours, a
  platinum window toward its trailing corner with its title bar in the highlight, all in the look's one-pixel outline,
  so it keeps its edge on the page by day and by night. It takes an icon's size where it stands (the ambient
  `IconTheme`), so it goes in a list tile's `leading`, a menu row or a segment's icon, and mirrors right to left.
  The example's settings use it (they drew their own swatches) and the README's Colour section names it.
- **Icons are widgets**, as Flutter's `NavigationDestination` and `MenuItemButton` take them: every part that took an
  `IconData` for its glyph (a destination, a button group's item, a toggle's, a tag's, a banner's, a state view's, a
  menu item's, a tree's `iconOf` and the rest) takes a `Widget` (an `Icon`, an image, a mark of the app's own),
  drawn at the part's icon size in its ink. `RetroDesktopTab`, the host library's list of places, keeps its
  `IconData`.
- **`RetroDesktopDensity` is a class**, as Flutter's `VisualDensity` is: `standard`, `comfortable` and `compact`
  stay as constants, `RetroDesktopDensity(share)` takes any step between 0.8 and 1.2, and `adaptivePlatformDensity`
  is unchanged.
- **A style's shape is held to the pixel grid** (`RetroDesktopShapes.onGrid`): a `RetroDesktopBorder` cuts its
  corners by 0 to 2 whole pixels, a `CircleBorder` stays round, a `RoundedRectangleBorder` keeps corners of up to 8
  pixels, snapped to whole ones, in Platinum (square in Chisel), and a larger radius, a stadium or any other border
  gives the part its own shape back, where a stadium was drawn smooth and off the grid. A side keeps to 1 or 2 pixels.
- **The focus ring takes a colour, not a shape.** A theme's `copyWith(focusColor:)` sets the ring's colour (held to
  3:1 on the window's face); its geometry is the appearance's (Platinum's ring, Chisel's dotted rectangle).
- **A notice stays long enough to act on.** `showRetroDesktopSnackBar` stands 5 seconds, 10 with an action (time to
  reach it), unless given a `duration`; a pointer resting on it, the keyboard in it or a screen reader on one with an
  action keeps it, as before.
- **Focus shows for the keyboard only**, everywhere: a list table's row and a rating's star pressed with a pointer no
  longer ring themselves (they showed the ring until the focus left), as the buttons, rows and the button that raised
  a closed dialog already did.
- Every choice control announces as ui_core's `RawSegmentedButton` does, and a test holds each to it: a segmented
  button, `RetroDesktopChoices` and a one-choice toggle group read as radios in a group (checked, one of a mutually
  exclusive group), a many-choice toggle group and a chip as toggle buttons (selected or not). The segmented button
  and the choice tiles said only "selected".
- **`RetroDesktopColumn` grows with what it holds.** A column under a window that grew later (the settings window's
  Advanced disclosure opening) laid its rows past the window's foot by 6 pixels; it now takes its rows' height.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do.
- **A long label is never cut mid-word.** At any text size a tab stands no wider than its strip and its label ends in
  an ellipsis, as a tree row's and a list table row's do (a tab ran past the strip's edge, cut through a word); a
  screen reader hears each whole. List rows, menu items and a select's options wrap and grow with their words.
- **`RetroDesktopTag(style:)` and `RetroDesktopFlag(icon:)`**: a tag takes a `RetroDesktopStyle` as the other parts
  do, and a flag its own glyph.
- Each table's dartdoc says which to use: `RetroDesktopTable` for a few rows of facts, `RetroDesktopDataTable` for
  rows to sort and choose, `RetroDesktopListTable` for a file-browser list of documents.
- **Breaking: the main library is the parts an app places.** The five palettes, the look's layout stand-ins, the
  page generator's glue, the component inventory and the building blocks a copied part uses leave it; "Moving from
  0.9" lists each with what to use instead.

## 0.9.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0. retro_desktop_ui's libraries pass ui_core's on, so its renames
  reach an app through them: see Moving from 0.8.2.
- **The main library carries Flutter's widgets.** `package:retro_desktop_ui/retro_desktop_ui.dart` exports
  `package:flutter/widgets.dart`, as material_ui and cupertino_ui do: one import draws an app, and an import of the
  widgets beside it is unnecessary.
- **`retro_desktop_host.dart` and `retro_desktop_parts.dart` follow semantic versioning** with the main library, as
  ui_core 0.9.0's `host.dart` and `inventory.dart` do: a patch or a minor no longer moves a name in them.
- A labelled `RetroDesktopSelect` is heard once: its button says `labelText`, and the label drawn over it is now
  silent, where a screen reader read "Format" on the label and again on the button.
- `RetroDesktopRadio.secondary`: what shows after an option's label, on its line, as `RadioListTile.secondary` does
  (a palette's swatches). A screen reader hears the label alone, and a press on it chooses the option.

### Moving from 0.8.2

1. Raise the constraint to `retro_desktop_ui: ^0.9.0` and run `dart fix --apply`. In a file that imports
   `retro_desktop_ui.dart`, `retro_desktop_host.dart` or `retro_desktop_parts.dart` it makes ui_core 0.9.0's
   renames: `RadioGroupKeyboardFix` is `RawRadioGroupTraversal`, `RawTooltipFocusFix` is `RawTooltipFocusTrigger`,
   `TapTargetPadding` is `RawTapTargetPadding`, `RoutePresentation` and `RoutePresentationScope` are
   `RawRoutePresentation` and `RawRoutePresentationScope`, `RawForm(onSubmit:)` is `onSubmitted` and
   `RawFocusShown.focused` is `onFocusChange`.
2. By hand, where `dart analyze` points: the builder edits and the others ui_core's CHANGELOG lists under "Moving
   from 0.8" (a split button's `buttonBuilder` and a scroll area's `frameBuilder` take details and states,
   `setExpanded`, `RawChartTable`'s `xHeader`, `DisplayFormat`, `RawCalendarController.hovered` and
   `RawOtpField(semanticLabel: null)`).
3. Remove an `import 'package:flutter/widgets.dart';` that stands beside `retro_desktop_ui.dart`, and a
   `material_ui.dart` import in a file that uses nothing of Material's own: the analyzer calls them unnecessary now.

## 0.8.2

- On a desk a page's footer keys end where the page's window ends, under the form they act on; on a desk of windows
  (`RetroDesktopDesktop`), where its windows end. Since 0.8.1 they stood at the strip's end, on a 1440 desk 472 px past
  the window's edge. A phone, a full-bleed page and a sheet keep them at the strip's end.
- A page's own bar under `RetroDesktopAppShell` on a desk of windows keeps to its windows too: its actions ended past
  them, over the marks' rail or past one tile narrower than the desk.
- `RetroDesktopHost`: `density`, how much room the parts take in the themes it builds from its palette (by the
  platform when null). Its doc says which theme it gives by day and by night, and that the window's width picks the
  desk's or the phone's parts whichever theme it is.
- `RetroDesktopTextField`'s doc says what a `RawForm`'s `reset()` does to it: it clears the error and takes the text
  back to what the field first showed, the controller's text when the field was first built (or `initialValue`), undoing
  text typed or set in code since; to empty the field after a save, clear the controller after it.
- README: one list of localization delegates (ui_core's, Retro Desktop's and material_ui's), and that an app on
  material_ui needs no `flutter_localizations`. The example lists the same, now with
  `RetroDesktopLocalizations.delegate`, so its dates and numbers follow the app's locale, and its pubspec no longer
  lists `flutter_localizations`. The form clears after a save, and a line says how to check as the reader types
  (`autovalidateMode`).
- Docs: every property has a sentence of its own (the colours, the text styles, the fields' label, help and error,
  and the others that shared one).

## 0.8.1

- Requires ui_core 0.8.7.
- On a phone a bottom sheet (`showRetroDesktopBottomSheet`) stands on `RetroDesktopAppShell`'s strip and on a page's
foot, as the family's sheets do on ui_core's `RawBottomSheetRoute`, and a drag down closes it. It covered the strip,
and with a home-indicator inset it stood above the inset with the strip's foot showing under it. On a desk it still
opens as a window.
- In English a date field's day and `RetroDesktopFormat.mediumDate` read month first, "Oct 2, 2026", as the docs said
(ui_core 0.8.6 writes English dates so); British English and other languages keep their own order.
- A description list's glyphs stand in one column at the start of the labels' column, the labels still against their
values: each glyph stood just before its end-aligned label and stepped in and out with the labels' lengths.
- On a desk a page's footer holds its buttons at the strip's end, on the desk's margin, as on a phone: they ended at
the window's end, mid-strip on a wide desk.
- Under `RetroDesktopAppShell` on a desk a page's own bar leaves its title to the window the page stands in, whose
title bar says it: the title showed twice. A page's way back and its actions stay in its bar.
- A text field's, a text area's and an input's first words are their `initialValue`, Flutter's name
(`TextFormField.initialValue`); `initial` still gives them, deprecated, and `dart fix` moves it.
- Fields keep to a line that reads: a text, password, date or select field, the combobox and an input group stand at
most 520 wide (`RetroDesktopTextField.measure`), their label and note with them, at the start of a wider column. A
form across a desk's window ran its fields 890 wide. A search field still stands as wide as the list it searches.
- A segmented button's and a radio group's label is set as a list section's title is, as a group box's title headed
its buttons: a settings page's headings match. One field's label stays in the reading face.
- Docs: the host's section says how to offer the appearance (both themes built from the palette, `copyWith(appearance:
...)`); the form names `RawFormState.reset`, a text field's `initialValue` and `RetroDesktopFormat.mediumDate`; the
places name `modeForWidth` for a sidebar; the shape table says a part's own corners are fixed (ui_core 0.8.5's
corners: each appearance's pixel art).

## 0.8.0

- Requires ui_core 0.8.4.
- `RetroDesktopAppShell` and `RetroDesktopAppShell.branches`: the app's places and its pages through ui_core's
`RawAdaptiveShell`, at every width. Under `retroDesktopDeskWidth` the places stand in the phone's strip at the foot,
the current one lit like a pressed key, the `action` a square button in its middle, and each page draws its own menu
bar with the app's `brand`; on a desk the places are the menu bar's menus beside the `brand`, the `action`, `utility`
and `initials` at its end, and each page's own bar stands under it with its way back, its subtitle and its actions.
`modeForWidth` moves that width. A screen reader hears the places as tabs, the current one selected; the arrows move
along them, Enter or Space chooses one, and F6 moves to the page. `.branches` keeps a stack of pages for each place: a
page pushed on one keeps the menu bar while the phone's strip steps away, and back pops it. Notices stand above the
strip.
- `RetroDesktopAppAction` (icon, label, onPressed, accent), in the main library: the app's one act beside its places,
a square button in the middle of the phone's strip and an icon at the menu bar's end on a desk.
- **Breaking:** `RetroDesktopHost` moves to the main library (it left
`package:retro_desktop_ui/retro_desktop_host.dart`): the app's one mount, around its navigator (an app's `builder:`).
It takes a `palette`, one of `RetroDesktopThemeData.palettes` (the six presets as ui_core's `RawNamedPalette`s, for an
app's palette picker), and builds both appearances from it when `light` or `dark` is left out. A change of appearance
or palette is at once, as every Retro Desktop change of state is; an app that wants it to cross-fade gives a
`duration` (at once under Reduce Motion all the same).
- A text field checks itself in a `RawForm`: `validator`, `onSaved` and `autovalidateMode`, as Flutter's
`TextFormField`. An error draws the field's edge heavier and the warning sign before its words.
- `RetroDesktopDateField`: a day in a form, its box sunk as a text field's, showing the day in the one medium date
(`RetroDesktopFormat.mediumDate`: "Oct 2, 2026", in the device's language) or its `hintText` while `value` is null; a
press, Enter or Space opens the date dialog on the day shown. It stands as tall as a text field beside it, under a
finger the whole reach. In a `RawForm` a `validator` checks the day.
- In one column every field takes the column's width, as Material's fields do: a select and the combobox, from 600
wide up as below it (they stood at most 320 wide, at the column's start). A select standing alone (a toolbar's filter)
is given a width, as a pop-up menu keeps to its items.
- A select says it is expanded while its menu is open, as the combobox says its list is.
- A list row's name reads its status tag; a control at a row's end keeps its own semantics node and its own press (a
row's menu is reachable), and the rule above a row with an action runs under the action.
- A reorderable row shows its focus ring on Tab after a mouse moved over it before any key: it follows ui_core's
`RawFocusShown`.
- A title bar draws only the boxes that act: a window that can't close draws no close box, as the period's. A page's
subtitle stands in the info strip under its window's title. On a desk a page's own bar under the shell's menu bar and
its footer's buttons keep to the page's window, not the screen's ends; on a phone the footer's buttons stand at its
end too, as a dialog's. An app bar's way back stands 8 clear of its title. A description list draws its glyphs. Tags
are flat.
- Tags', chips', segments' and chart legends' glyphs scale with text.
- **Breaking:** a control's `label` is the words it draws; a name only a screen reader hears is `semanticLabel`.
Renamed on 32 widgets: `RetroDesktopButtonGroup`, `RetroDesktopToggleGroup`, `RetroDesktopChart`,
`RetroDesktopSparkline`, `RetroDesktopLineChart`, `RetroDesktopBarChart`, `RetroDesktopAreaChart`,
`RetroDesktopPieChart`, `RetroDesktopMedia`, `RetroDesktopIconButton`, `RetroDesktopCheckbox`,
`RetroDesktopChoiceBox`, `RetroDesktopTabBar`, `RetroDesktopSwitch`, `RetroDesktopScrollArea`,
`RetroDesktopResizable`, `RetroDesktopTreeView`, `RetroDesktopNavigationDrawer`, `RetroDesktopNavigationRail`,
`RetroDesktopPageDots`, `RetroDesktopMenu`, `RetroDesktopMenuBar`, `RetroDesktopListTile`, `RetroDesktopPicture`,
`RetroDesktopSurface`, `RetroDesktopBadge`, `RetroDesktopCircularProgressIndicator`, `RetroDesktopSkeleton`,
`RetroDesktopBreadcrumb`, `RetroDesktopPagination`, `RetroDesktopRating`, `RetroDesktopFileUpload`. `dart fix --apply`
moves a caller (the parameter and the field).
- **Breaking:** what 0.7.0 and 0.2.0 deprecated is gone: `RetroDesktopChromeMetrics.touchTarget` and
`retroDesktopReach` (read the floor in effect, `RawTapTargets.of(context).touch`, or
`RetroDesktopChromeMetrics.targetOf`), and `RetroDesktopThemeData.copyWith(motion:)` (`dart fix --apply` drops it;
Retro Desktop is instant, as the period was).
- Retro Desktop opens none of ui_core's `RawShapeScheme`: `RetroDesktopThemeData.shapes` says why in a table (corners
are a whole-pixel stair or square by the appearance, strokes are whole pixels, the bevels are pixel art per
appearance), and `appearance` is the choice it offers.
- The example is Shelf, one app to copy: the host by day, by night and with the system, the shell with three places, a
list with a pushed detail, a checked form with a date, a dialog, and settings with the six palettes. The gallery moved
to `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`).
- The README installs a whole app, mounts `RetroDesktopHost`, and builds an app from the shell, a list, a detail, a
form and settings.

## 0.7.1

- The light stands at the top start: the top left, and the top right under a right-to-left `Directionality`. Every
bevel, groove and drop shadow takes its light and shade from it, in both appearances (buttons, fields, segmented
buttons and toggles, sliders and their grips, a select's drop button, windows and their title boxes, group boxes,
toolbars, list rows and heads, folder tiles, gauges, scale and span bars, menus, dialogs and the rest), and a held
face's words and a held star sink away from it, so a part right to left is the mirror of itself left to right, through
a press as at rest. Before, the light stood at the top left in either direction and the shadows fell to the right. A
day tile's words keep to its face at the start, its sheets stepping out toward the end. Left-to-right drawing is
unchanged, but for a part an app draws under a horizontal flip (`Transform.flip(flipX: true)`), which now keeps its
light at the top left on the screen, as it is seen, where it turned round with the flip.
- `RetroDesktopPixelGrid` draws by the reading direction of its box (`direction`, `litFromRight`): `bevel` lights the
start, `grooveDown` cuts a groove with its shade toward the light, `fall` steps away from the light, and `lit` draws a
part lit from the top left as its mirror right to left. Right to left, an x halfway between two device pixels snaps to
the one toward the end, so a part lands on the grid as the mirror of itself. `RetroDesktopPixelPaint` gives its
painter the ambient `Directionality` (`RenderRetroDesktopPixelPaint.direction`), and `RetroDesktopPixelGrid.plain`
takes a `direction`. In `retro_desktop_parts`, `retroDesktopFall` gives the step away from the light for a direction
(the `width` a `retroDesktopBevelStep` takes), and `RetroDesktopSunkenPainter` takes a `textDirection`.
- Right to left, a `RetroDesktopSpanBar`'s mark stands with its middle on its value, as left to right. Before, it
stood a pixel off its mirror.
- The README's floor line names ui_core's touch floor, 40.

## 0.7.0

- Requires ui_core 0.7.2.
- Tap targets follow ui_core's floor (`RawTapTargets`). Under a finger a control reaches 40 square, ui_core's touch
floor; under a pointer the desk's rows and buttons stand at least 40 tall, or the pointer floor where it is taller. An
app's `RawTapTargetScope` sets both, and the floor follows the input rather than the platform: a Mac with a touch
screen (`input: RawInput.touch`) takes the touch floor, and an Android app driven by a mouse keeps the desk's. Before,
the look's own 48 under a finger and 44 under a pointer, chosen by platform.
- `RetroDesktopTheme` declares the floors it stands on, ui_core's (`RawTapTargets.fallback`), in a `RawTapTargetScope`
for its subtree, unless the app declared its own above it. Before, it declared none.
- On a phone, a window's close box reaches the touch floor in effect across the title bar's stripes, as its other
controls do; before, the default floor whatever the app's `RawTapTargetScope` declared.
- Deprecated: `RetroDesktopChromeMetrics.touchTarget` and `retroDesktopReach`, which name only the default touch
floor. Read the floor in effect, `RawTapTargets.of(context).touch`, or `RetroDesktopChromeMetrics.targetOf`. Both are
now getters, no longer constants.
- `RetroDesktopBreadcrumb` and `RetroDesktopToolbar` lay out as ui_core's chip groups (`RawChipGroup`): each part's
reach takes the room between the faces, so the crumbs and tools stand the look's spacing apart as drawn, and a trail
that wraps starts each line at its start edge. Before, each reach was added to the spacing, so the faces stood further
apart than the look's spacing, and a line of a wrapped trail that began with a link began further in.
- `RetroDesktopThemeData.from` derives its palette with ui_core's palette maths (`RawPalette`). The machine's grey
keeps the brand colour's hue at the period's lightness (no darker than tone 85 by day, no lighter than 34 by night);
the words, the highlight, the edges and the chart's tones each take the nearest tone of their own hue that reads on
every ground; and the highlight carries white words by day and black by night. Before, they were mixed toward the ink,
black or white, until they read.
- A sixth palette, lime: `RetroDesktopThemeData.lime()`, a sage grey on a lime-green desk with a deep lime highlight,
and a lime lamp over moss at night. `RetroDesktopThemeData.presets` lists the six, classic first.
- `RetroDesktopTypeface.fallback`: the families to draw a script the faces lack, given to every text style and to the
Material theme the look builds, as `ThemeData.fontFamilyFallback` does.
- Behind another window, a list table's selected row stays in sight by night: the machine's grey a step lighter than
the paper. Before, it took the pressed grey, which by night is the paper's own, and the row read as unselected.
- A description list's label and its value share a baseline. Before, the smaller label stood 2 pixels below its value.
- A date picker's and a time picker's titles are in the app's language (ui_core's `RawPickerWords`) where it is not
English. Before, they read "Choose a date" and "Choose a time" in every language.
- The README opens with a first app of ten lines; the example's Type and colour page shows the six palettes by day and
by night.

## 0.6.1

- A `RetroDesktopSegmentedButton`'s segments and a `RetroDesktopRadioGroup`'s options measure their words again when
the system's fonts change, so from 600, where the group keeps to its widest word, every word stands whole in the face
it is drawn in. A web app draws a script its faces lack (Arabic) in a face the browser fetches after the first frame,
and the group kept the width it had measured before that face came: an Arabic segment lost its last letter, "منخفضة"
reading "منخفض".

## 0.6.0

- Requires ui_core 0.6.0. The kit's names the look shows take ui_core 0.6.0's `Raw` names (`RawWidgetsLocalizations`
for `DesignLocalizations`, `RawCombobox` for `DesignCombobox`, and the rest); the old names still compile, deprecated,
and `dart fix` moves them.
- `RetroDesktopDialog` takes `constraints`, as Material's `Dialog` does: by default the window is at most 520 wide.
- `showRetroDesktopDatePicker`'s window is as wide as its month and the window's margins, with the month on its
middle. Before, on a desk the month took three fifths of a 520 window and the rest stood empty.
- A sheet raised by `showRetroDesktopBottomSheet` carries its close box alone in its title bar, on a desk too: a modal
sheet is neither zoomed nor shaded. Before, on a desk it carried zoom and collapse boxes that did nothing.
- A title bar without zoom and collapse boxes (a phone's window, a sheet) runs its stripes on to its end, as far in
from it as they start from the close box's side. Before, they stopped short where the boxes would stand, an empty
slot.
- A list that opens from a focused `RetroDesktopCombobox` hangs clear of the field's focus ring, on whichever side it
opens, as a `RetroDesktopSelect`'s does. Before, it covered the ring's foot.
- A notice from `showRetroDesktopSnackBar` sets its words and keys on one line when they fit, the keys at the line's
end; on a desk it is as wide as they need, up to 520, on its room's middle. A notice too long for one line keeps its
keys below its words, at the end. Before, the keys always stood on a row of their own, in a box 520 wide on a desk.
- On a phone a notice stands 12 in from the screen's sides, as a page's window does, so their edges line up. Before,
it stood 16 in.
- The note and success balloons on a notice or an alert turn their tails with the text, right to left.
- The day numbers in `RetroDesktopCalendar` (ui_core's calendar, `RawCalendarDayDetails.label`) and in
`RetroDesktopDatePicker` are in the app's digits: Arabic-Indic in Arabic. `RetroDesktopDatePicker` writes its month's
name and its weekdays in ui_core's words too (`DesignLocalizations.formatMonthYear` and `formatShortWeekday`), as
`RetroDesktopCalendar` does, so a month reads in one language and one set of digits. Before, they were the look's
English words and ASCII digits in every language.

## 0.5.0

- Needs ui_core 0.5.1.
- Field words take `InputDecoration`'s names: `label` is `labelText`, `hint` is `hintText`, `helper` (and
`RetroDesktopNumberField.note`, `RetroDesktopFormField.help`) is `helperText`, and `error` is `errorText`, on
`RetroDesktopTextField`, `RetroDesktopTextArea`, `RetroDesktopSearchField`, `RetroDesktopPasswordField`,
`RetroDesktopInputGroup`, `RetroDesktopInputOtp`, `RetroDesktopSelect`, `RetroDesktopRadioGroup`,
`RetroDesktopCombobox`, `RetroDesktopFormField`, `RetroDesktopNumberField`, `RetroDesktopInput` and
`RetroDesktopDateRangePicker`. `dart fix` renames them.
- `RetroDesktopInputOtp.obscure` is `obscureText`, as `TextField` names it. `dart fix` renames it.
- `RetroDesktopCheckRow.error` and `RetroDesktopPressable.error` are `isError`, as `Checkbox` names it. `dart fix`
renames them.
- `note` is `subtitle` on `RetroDesktopCheckRow`, `RetroDesktopSwitchRow`, `RetroDesktopRadio`,
`RetroDesktopListTableRow`, `RetroDesktopDisclosure`, `RetroDesktopSectionHeader`, `RetroDesktopPartHead`,
`RetroDesktopFolder`, `RetroDesktopFile`, `RetroDesktopFigureHero`, `RetroDesktopReadingHead` and
`RetroDesktopChoice`, as `ListTile` names it. `RetroDesktopListTile` keeps its `note`, the line under its `subtitle`.
`dart fix` renames them.
- `RetroDesktopPartHead.open` and `RetroDesktopTreeRow.open` are `isExpanded`, as `ExpansionPanel` names it. `dart
fix` renames them.
- `RetroDesktopDatePicker` and `showRetroDesktopDatePicker`: `first` and `last` are `firstDate` and `lastDate`, as
`showDatePicker` names them. `dart fix` renames them.
- `RetroDesktopTooltip.wait` is `waitDuration`, as `Tooltip` names it. `dart fix` renames it.
- `RetroDesktopScaffold.topBar` is `appBar`, as `Scaffold` names it, and `who` is `initials`, the two letters it
shows. `dart fix` renames them.
- `RetroDesktopThemeData.type` is `textTheme`, as `ThemeData` names it. `dart fix` renames it.
- `RetroDesktopChip.enabled` is `isEnabled`, as `FilterChip` names it. `dart fix` renames it.
- `RetroDesktopArrowButtonPainter.c` and `RetroDesktopDeskPainter.c` are `colors`. `dart fix` renames them.
- `RetroDesktopShapes.of` is `RetroDesktopShapes.forAppearance`: in Flutter an `of` takes a `BuildContext`. `dart fix`
renames it.
- `RetroDesktopColors.dark` and `RetroDesktopThemeData.dark` are `brightness`, a `Brightness`, as `ColorScheme` and
`ThemeData` name it; `RetroDesktopColors(brightness:)` and `copyWith(brightness:)` take one. Code that read the bool
compares with `Brightness.dark` instead.
- `RetroDesktopTextField.password` and `revealLabels` are gone: a password with its eye, its autofill hints and no
suggestions is a `RetroDesktopPasswordField`. A text field with `obscureText`, or one asking for a visible password,
takes no corrections or suggestions.
- The form wiring leaves the public API: `decorate`, `failureLine` and `nameOnly` on `RetroDesktopTextField`, and
`decorate` and `failureLine` on `RetroDesktopSearchField` and `RetroDesktopInputOtp`, are gone.
- `showRetroDesktopSnackBar` shows its notice in ui_core's toaster, in the new `RetroDesktopToaster` that
`RetroDesktopHost` installs above the navigator. A notice stands above `RetroDesktopNavigationBar` and a
`RetroDesktopScaffold`'s footer (ui_core's `RawToasterKeepClear`), following them as they come and go, and at the foot
on a page pushed over the bar. Before, it stood on the screen's foot, over the bar. A new notice still replaces the
one showing; F6 now takes the keyboard to it and back, and a swipe sideways dismisses it.
- `showRetroDesktopSnackBar`'s `bottom` is gone: a notice keeps clear of the bars by itself, and a bar of your own
does the same wrapped in `RawToasterKeepClear`. `dart fix` removes it.
- A `RetroDesktopCombobox`'s text input says whether its list is open (expanded), where a screen reader hears it.
- `RetroDesktopDatePicker(autofocus:)` focuses the chosen day when the picker appears; `showRetroDesktopDatePicker`
opens on it, so the arrows go on from there.
- A focused chosen day in `RetroDesktopDatePicker` and `RetroDesktopCalendar`, and a focused chosen row in
`RetroDesktopTreeView` and `RetroDesktopDataTable`, ring in the chosen words' colour, as a focused face already does.
Before, Platinum drew the ring in the highlight on the highlight, where it didn't show, and Chisel's dots stayed dark
on it.
- A field's help and its error are read on its text field in `RetroDesktopInputGroup`, `RetroDesktopSearchField`,
`RetroDesktopCombobox` and `RetroDesktopInputOtp`, as in `RetroDesktopTextField`: a screen reader heard the help
nowhere, and the error only apart from the field.
- `RetroDesktopSectionHeader`'s title is a heading to a screen reader, on a node of its own: under
`RetroDesktopScaffold` it was not a heading, and the words after it joined it.
- `RetroDesktopColorPicker` takes a `value` and an `onChanged`, as Flutter's pickers do, and its `controller` is
optional. Without one, the picker keeps a controller of its own, starts at `value`, moves to a new `value`, and
disposes it. A handed-in controller is still the caller's to dispose.
- `RetroDesktopCalendar` takes `firstDate`, `lastDate` and a `value`, and its `controller` is optional. Without one,
the calendar keeps a controller of its own for one day, chooses a new `value` and turns to its month, and disposes it.
Hand in a controller for a range or a set of days.

## 0.4.1

- A default `RetroDesktopButton` with no `onPressed` lays its highlight down and stands as a plain button out of use
in its grey ring, as it does in a window behind. Before, it kept a washed-out highlight face, so a button out of use
looked two ways.
- A destructive `RetroDesktopButton` carries the alerts' stop sign before its words, the look's own pixel picture, on
the face it would have anyway. Before, it carried a line caution glyph.
- `RetroDesktopDialogAction` takes `isDestructiveAction`. In the button row of a `RetroDesktopDialog` or
`RetroDesktopBottomSheet`, one destructive action that isn't the default stands apart at the row's start, at least 24
from the others, as the period's alerts set Don't Save. When the buttons stack, they keep their order.
- On a desk, a `RetroDesktopWindow` with `onClose` has a title bar as tall as one without, so two windows side by side
keep their titles level and the bar holds still as a closable window opens. Before, the close box's padded target made
the bar 7 taller. A finger's reach still grows the bar.
- `RetroDesktopGlyphs.signOut` turns with the text: in right-to-left text its arrow points out of the words, to the
left. It is now Lucide's `logOutDir`.
- `RetroDesktopDatePicker` and `showRetroDesktopDatePicker` take a `today`, as Material's `currentDate` does. The
calendar outlines that day. Before, it outlined the device's date, which could stand beside the chosen day and read as
a span.
- A list that opens under a focused `RetroDesktopSelect` hangs clear of the field's focus ring, so the ring stays
whole. Before, the list sat on the ring's foot.
- A `RetroDesktopChart` whose values are all zero stands on a scale from 0 to 1. Before, its scale ran from −1 to 1.
- On a phone, a `RetroDesktopColorPicker`'s hue and alpha strips reach 48 high, as every control does there, each
still drawn 14 high in the middle. Before, they reached 44. On a desk they keep 44.
- `RetroDesktopColors`, `RetroDesktopIllustrationColors`, `RetroDesktopChartSeries`, `RetroDesktopChart` and
`RetroDesktopShellAction` have const constructors. The lists they take (`tones`, `sky`, `values`, `series`, `labels`)
are kept as given, not copied, as Flutter's widgets keep theirs: don't change a list after handing it in.
- The example app opens a page from the shared link form only, `/#/text-fields?theme=dark&dir=rtl`. The older
`?page=…&night=1` form is gone.

## 0.4.0

- **Breaking:** stands on ui_core 0.4.0. Flutter 3.47 or later, as before.
- **Renamed:** the ui_core types in this package's API take ui_core 0.4.0's `Raw` names. For example,
`RetroDesktopMenuBar.menus` is a `List<RawMenuEntry>`, and `RetroDesktopDataTable.controller` is a
`RawDataTableController`. The old names still work as deprecated typedefs, and `dart fix --apply` renames them.
- `RetroDesktopRadioGroup` is built on Flutter's `RadioGroup`, with a `RawRadio` for each option. The keys work as
before. As with Flutter's `Radio`, a radio shows hover and focus while focus highlights are traditional (on a desktop,
or once a mouse or a key was used), so its focus also shows after a mouse click. On iOS and macOS an unchosen radio
reads as not selected.
- `RetroDesktopTooltip` is built on Flutter's `RawTooltip`. It shows on hover after its wait, on keyboard focus and on
a long press, and rises and falls on the look's spring, as before. Run the pointer along a row of controls, and each
tip waits its turn, as Flutter's do. Before, the next tip showed at once. A press hides a tip the pointer brought, as
Flutter's do; before, the tip stayed while the control was held. A finger held anywhere on the area the tip belongs to
shows it, as a resting pointer already did; before, only a finger held on the control itself did.
- When the buttons of a `RetroDesktopDialog` or a `RetroDesktopBottomSheet` don't fit in one row (long labels on a
phone, large text), they stand in one column at the trailing end, each as wide as the widest, the default one on top.
Before, the ones that didn't fit wrapped onto a row below.

## 0.3.3

- In Chisel, a focused radio's dotted rectangle stands round its label, a pixel clear of the words, as the PC drew it.
The radio's sunken disc keeps its bevel and its dot. Platinum's focus ring is unchanged.
- A radio group takes its keyboard from ui_core's shared radio group, as every look's does. Tab enters on the chosen
option, or on the first one you can choose, and a second Tab leaves the group. The arrow keys move and choose, wrap at
the ends and skip options that are out of use; in right-to-left text, Left moves forward. Home and End no longer jump
to the first or last option in a radio group. Use the arrows instead.
- Stands on ui_core 0.3.4.

## 0.3.2

- A chart's axes are measured again when a face arrives after the first frame, in the reader's locale. An Arabic
reader's values (on the web their digits come from a fallback face fetched after the first frame) read whole instead
of ending in "…٤", and the day letters under the chart are no longer clipped.

## 0.3.1

- Keyboard focus follows the rounded ends of Platinum button groups, toggles and split buttons. On parts joined to
their neighbours (folder tabs, the places on the menu bar, a number field's value) Platinum draws its focus ring
inside the part, clear of the next one.
- The zoom and shade glyphs stand on the middle of their Platinum title-bar boxes, and every window control is
centered on the device pixel grid. A window's title and its glyph stand on the same middle line as the boxes at every
pixel ratio.
- A chart's value axis is as wide as its widest value, so the values start at the chart's edge, in line with the words
and buttons around it.
- `RetroDesktopFormField` takes `mergeSemantics`, as ui_core's field does. Left null, the field reads what its control
brings: one control (a text field, a select, a switch) takes the field's name, help and error; several (radios, a
segmented button, chips, a row of boxes, a number field's value and its steps, a password and its Show button) keep
their own screen-reader nodes, so a tap with semantics on reaches the control tapped, not the field's first; and the
name is said once where the control already says it. A number field's value stands in a node of its own, so a tap
through the semantics tree on - or + no longer puts the keys in the value.
- Moving the pointer away from an open menu clears its title and row highlight immediately. The menu stays open for
another selection.
- Segmented controls and fields with prefixes or suffixes adapt to their labels at larger text sizes. Document and
window titles reflow when a fallback font loads. Amounts due stay visible while invoice columns scroll.
- A time picker names its hour, minute and AM/PM fields, and says AM and PM, in the app's language, from ui_core's
`DesignLocalizations` (they were English in every language). `RetroDesktopLocalizations.delegate` takes every locale:
a German or Arabic app that installs it no longer has Flutter's unsupported-locale warning, and its dates and numbers
follow the app's locale.
- List rows announce their subtitles, window titles are announced once per group, and step counts keep their reading
order in right-to-left layouts.
- The Papers example remembers saved contact details, disables document commands for an empty search, and keeps the
confirmation actions clear on phones.

## 0.3.0

Needs ui_core 0.3.0. Retro Desktop's parts take more of their behaviour from ui_core now and keep their pixels: the
same windows, bevels and faces, with ui_core's keys, screen-reader words and focus under them. Its motion is still
the period's: everything stands at once unless an app sets a time.

Breaking:

- `RetroDesktopWindowSizeClass` is gone. `RetroDesktopThemeData.window` is ui_core's `DesignWindowSizeClass`, on the
  same Material breakpoints, except that from 1600 wide it is `extraLarge` (Retro's `large` ran from 1200 up).
- `RetroDesktopTabBar` calls `onChanged` only when the tab changes. A press (or Enter) on the open tab, which called
  it again with the same index, does nothing now: ui_core's `DesignTabBar` reports changes only.
- `RetroDesktopNumberField` is a field you type in (ui_core's `DesignNumberField`). Up and Down step it, Page Up and
  Page Down step ten, and a held step button repeats; Left and Right move the caret in the number now, where they
  stepped it before. Its two step buttons are pressed, not tabbed to: the field is the one tab stop, its focus ring
  drawn inside its box so the buttons flush beside it never cover it.
- `RetroDesktopTooltip` is a `StatelessWidget` (ui_core's `DesignTooltip` holds the state).

Changes:

- `RetroDesktopTooltip` is ui_core's `DesignTooltip` in Retro's tooltip face. It still waits for the pointer to rest
  and stands at once. It now stays while the pointer moves onto it, closes on Escape, shows one at a time, and opens
  at once along a toolbar after the first.
- The gallery's menus spell their shortcuts with ui_core's `designShortcutLabel`, in the platform's order and the
  reader's words; in words on a Mac too ("Command+N"), since none of Retro's faces draws ⌘ ⌥ ⇧ ⌃.
- Menus light one row, as before: the row the keys moved to, or the one a moving pointer last crossed, never the row
  that happens to sit under a resting pointer as a menu opens from the keys.
- `RetroDesktopCombobox` takes `search` and `debounceDuration`. While an app's search is on its way the list says
  "Loading"; when it fails it says "Couldn't load results" and offers Try again, which the arrow keys reach and Enter
  runs. `options` may be left out with a `search`. "Loading" and "No results" stand as wide as the list, as its
  options do ("No results" shrank the list to its words before).
- `RetroDesktopRating` is ui_core's `DesignRating` under Retro's pixel stars: one tab stop instead of a button a star,
  the arrows a star at a time, Home none, End all, a digit that many, and a drag that sweeps across; a screen reader
  hears a slider it can step. Its focus ring stands round the stars. A tap on the stars already given still clears
  them, and the pointer resting on them still lights nothing.
- A chart's gridlines stand on ui_core's nice scale (`DesignLinearScale.nice`): round values of 1, 2 or 5 times a
  power of ten that hold the data.
- Dialogs (`showRetroDesktopDialog`) and the router's sheet pages ride ui_core's routes (`DesignDialogRoute`, and
  `DesignBottomSheetRoute` on a phone). A screen reader hears a dialog, Tab stays inside it, and focus returns to what
  opened it. A sheet page on a phone follows a finger that drags it down and goes with a fling, above the keyboard.
  They still stand at once, dim nothing behind them, and Escape still follows `escapeDismissible`.
- `RetroDesktopTabBar` is ui_core's `DesignTabBar` with Retro's folder tabs: one tab stop on the open tab, the arrows
  (mirrored right to left), Home and End, and a screen reader hears "Today 3, Tab 1 of 3". Tabs too wide for their
  room still scroll and show the look's arrows.
- In Platinum, a held or chosen segment at either end of a joined strip (`RetroDesktopToggleGroup`,
  `RetroDesktopButtonGroup`, `RetroDesktopSplitButton`) sinks into a well concentric with the strip's rounded frame:
  it meets the outline at the end as it does above and below, and its corners are the frame's less the outline. It
  was a square well that stopped a pixel short at the end. `retroDesktopHeldGround` takes the frame's `outline` and
  the well's `reach` for this; `retroDesktopBevelStep` paints one step of a bevel round any outline.
- Each gallery page, and `RetroDesktopPreview`, is its own semantics container, so a screen reader hears the gallery's
  side navigation and every section heading around a nested app.
- The review checks come from `ui_core_test`, a dev dependency.

## 0.2.1

Retro Desktop on ui_core 0.2.1.

- **Reduce Motion on iOS.** The look's motion stood still for Android's Remove animations and the web's
  `prefers-reduced-motion`, but not for iOS's Reduce Motion: Flutter reports that one only in dart:ui's accessibility
  features, not in `MediaQuery.disableAnimationsOf`. The look now reads all three through ui_core's
  `designReduceMotionOf`. With any of them on, `RetroDesktopMotion.of` gives every timing as zero, a page set to fade
  changes at once, and the kit composites' motion is still.
- **Focus goes back to what opened a popover.** Through ui_core 0.2.1, a `RetroDesktopPopover` or a
  `RetroDesktopCombobox`'s list gives focus back to the control that opened it as it closes. The combobox's list no
  longer opens again on that returned focus, so Android's back pops the page.
- **Tests in two tiers.** `flutter test --exclude-tags goldens,sweep` runs the everyday tier: every part, page and
  behaviour at representative sizes, by day and by night, right to left and at twice the text size. The exhaustive
  matrices (every width, mode, direction, platform and preset) are tagged `sweep` in `dart_test.yaml`, and
  `--exclude-tags goldens` still runs everything. The behaviour suite now runs in three files, a third of its 3,000
  cases each, so no single test process holds them all.

## 0.2.0

Retro Desktop on ui_core 0.2.0.

- **Fields, sheets and menus no longer crash in apps set to a language other than English; their built-in labels now
  follow the app's language.** In 0.1.0 a text field threw "No MaterialLocalizations found" in an app in German or
  Arabic, even one with `flutter_localizations`, whose words are Flutter's own, not those of `material_ui` and
  `cupertino_ui` that the look is drawn with. The look now loads their translations itself: a field's copy and paste
  menu and its selection handles read "Kopieren" in German and Arabic in Arabic, on Android and iOS, and English in a
  language they don't have.
- **Selecting text with the theme under your home page.** On iOS, a field's selection handles and menu build above
  the page, and threw "No Retro Desktop theme in scope" when `RetroDesktopTheme` sat under the app's `home` rather
  than in its `builder`. `RetroDesktopTheme.of` now gives the look's default (classic, by day) where no theme is
  above, as `Theme.of` does; `RetroDesktopTheme.maybeOf` still gives null there.
- **A tap lands where the control is.** The area a tap or click reaches, the box a screen reader outlines and the
  control's layout are now the same box (ui_core's `DesignTapTarget`): nothing is pressed past a control's edge any
  more, so a press near two controls goes to the one under it. Under a pointer a control is at least 24 wide and 44
  high; under a finger at least 48 by 48. A quiet button's outline is the box a tap reaches, not the face that hangs
  over its column's edge.
- **Calendars fit a phone.** A day is 44 wide under a finger, so a week fits a phone's window: no day hangs past its
  column where a tap couldn't reach it.
- **Night lighting.** By night a raised part is lit from the top left, as by day: its top and left edges were black
  and read as a hole. Pressed, its outline turns in with its bevel, dark above and left and lit below and right; it
  went flat grey all round.
- **Only the front window is active.** Under an alert, a dialog or a sheet, the window behind draws its title bar
  without stripes, its default button quiet (a grey ring round a plain face, in the same place) and its chosen row in
  grey, as any window behind does, so one default button answers Return. Closing the alert gives the front back; a
  menu leaves the window it drops from active. An alert that opens while a menu or a popover is open closes it, the
  focus in the alert, rather than standing over a menu with its row still lit.
- **Alerts and side sheets stand below the menu bar.** At twice the text size on a phone a tall alert covered the
  bar's last row; it now stands below the bar and scrolls if it must, and on a desk it stands where it did. A side
  sheet stood over the bar's end; it now stands 8 below the bar.
- **Pages change in place.** `RetroDesktopPageRoute` pushes a page the look's way: it stands in its place at once and
  pops the same way, where a `MaterialPageRoute` slid in from the side or zoomed, as the platform does (on a Mac, the
  Cupertino slide). For an app's own `MaterialPageRoute`s, `retroDesktopPageTransitions` is the look's page change on
  every platform, one map for Flutter's `ThemeData.pageTransitionsTheme` and material_ui's (the README's setup and
  "Pages change in place"); a Material page route pushed under `RetroDesktopTheme` in a `material_ui` app already
  changes this way.
- **Menus come and go at once.** A menu bar's menu, a split button's menu and a popover faded in over a quarter second
and
  lingered as long after their item was chosen (ui_core keeps a closing panel until its presence spring settles); they
  now stand whole in their first frame and are gone in the first frame after a choice, as the period's menus were.
- **An open list shows its choice.** In a select's list, a combobox's list and a menu with a choice (a menu bar's
  checked item), the chosen option stands in the held well, the darker grey with its bevel turned in, and carries its
  check; the row under the pointer or the keyboard takes the highlight bar. In 0.1.0 both were the highlight bar, and
  the chosen row lost its mark as soon as the pointer entered the list.
- **List and menu keys.** A combobox's list keys are ui_core 0.2.0's: the arrows go round, Page Up and Page Down jump,
  Down or Up on a closed list only opens it, an opened list starts on the choice and shows every option until you edit
  the words. A menu bar's menu goes to the item a typed letter starts. And a menu opened from the keyboard as an
  app's first input lights its row: the look followed the keys only once a menu asked, so that first key went unseen.
  In a combobox's list the pointer moves the one lit row and the keys go on from it, as in a select's list and the
  period's pop-up menus; a long list opens with its choice in view and keeps the lit row in view as the keys move it.
- **Enter in a combobox keeps the field.** Enter takes the lit option and the field keeps the focus, so you can type
  the next words at once, in a browser too. In 0.1.0 Enter took the option and the focus with it.
- **One lit row in a menu.** A menu bar's menu, a split button's menu and a `RetroDesktopMenuAnchor`'s menu light one
  row, the keys' or the pointer's, whichever moved last; the pointer moving over a row takes the keys' place, so the
  keys go on from the row it lit. With the pointer resting on one row while the keys moved to another, both were lit;
  and an anchor's menu opened from the keys under a resting pointer lost its keys' row. Opened by a click a menu still
  lights no row until the pointer or the keys move; opened by the keys, its first.
- **The back swipe on iOS.** A page pushed with `RetroDesktopPageRoute`, or a `MaterialPageRoute` under
  `retroDesktopPageTransitions`, pops with the edge swipe again on iOS (ui_core's
  `DesignSwipeBackPageTransitionsBuilder` round the look's change): the page follows the finger while it is held and
  still stands in place otherwise. The look's change in place had dropped the swipe Flutter's Cupertino slide carries.
- **Android's back closes what is open first.** A menu bar's menu, a split button's menu, a popover and a combobox's
  list close on back, the innermost first, and the page stays; the back after pops it. Before, it popped the page
  under them.
- **A phone's title bar has only its close box.** Off the desk a window is the screen, so its zoom and window-shade
  boxes did nothing; they are gone, and the stripes run evenly on both sides of the title.
- **The close box turns in** while it is held, as every pressed part does.
- **Table heads fit their words in every script.** On the web a column head in Hebrew was measured before its font
  arrived and drew cut to an ellipsis; a table now measures again when a font loads.
- **Large text.** A window's information strip keeps its count whole at large text sizes; its other fact moves to the
  next line instead of cutting the count short.
- **A bottom sheet is a window.** Its title and its close box stand in a title bar, striped while it is in front, as a
  side sheet's do, on a phone and on a desk; raised with `showRetroDesktopBottomSheet` and given a title but no
  `onClose`, its close box closes it. In 0.1.0 the title stood in the sheet's body beside a Close button, and a sheet
  given no `onClose` had no way out that showed. An action sheet stays a panel, its Cancel its way out.
- **Short sheets.** A sheet too short for a line of its content and its footer (while it opens, or on a short screen
  with the keyboard up) lets the footer scroll with the content, so its content always shows a line.
- **Desk icon names read whole at large text sizes.** A name broke inside a word ("Docu" over "ments"); an icon's
  name plate now grows with the text (`RetroDesktopDeskIcon.widthOf` gives a rail its width) and a name breaks only
  between words, on two lines at most. One that still can't fit stands on one line cut in its middle, as the Finder
  cut a long name ("Quarterly…ation"), and a screen reader reads it whole.
- **The scroll box keeps one length,** as the period's did (24 under a pointer, 44 under a finger), instead of growing
  and shrinking as a long list builds its rows.
- **One style for every look.** `RetroDesktopStyle` is now ui_core's `DesignStyle` under the look's name, with the
  same slots, and `RetroDesktopStyleOf` reads a part's layers at its states. Code that builds or passes a
  `RetroDesktopStyle` is unchanged.
- **Deprecated:** `RetroDesktopThemeData.copyWith(motion:)`. The look is instant, as the period was: its motion is
  part of the look, not a setting. Leave the argument out (`dart fix --apply` removes it); Reduce Motion is still
  honoured. It goes in 0.3.0.
- **What keeps the look, written down.** The README and the API docs now say which customisations stay Retro Desktop:
  a part's `shape` is the appearance's, drawn on the pixel grid (a stadium or a large radius is drawn smooth and off
  it); the desktop, paper, text and highlight colours are yours, while the machine's greys and the bevel and outline
  colours are steps of one bevel, retuned together or not at all. The README's hover example now gives Balloon Help (a
  tooltip) instead of a hover wash the period never drew.
- **Breaking:** `a.merge(b)` keeps each of `a`'s slots whole, as `ButtonStyle.merge` does. If `a` sets a slot for
  some states only (a fill for pressed, say), `b`'s value no longer shows in the other states: at rest the button
  shows its theme's fill, not `b`'s. To keep 0.1.0's result, where `b` filled in every state `a` left open, write
  `DesignStyle.layered([a, b])` in place of `a.merge(b)`.
- **30 languages.** Add `DesignLocalizations.delegate` to your app's `localizationsDelegates` (and
  `DesignLocalizations.supportedLocales` to its `supportedLocales`) and the parts speak your app's language, with its
  dates, digits and plurals. The Material and Cupertino words the parts' machinery needs come with the look, so an app
  needs nothing more for them.
- **`RetroDesktopSpacing`** names the look's spacing steps on its 2-pixel grid (`px`, `s2` … `s40`), for your own
  layouts to keep its rhythm; the theme declares the grid to ui_core (`DesignSpacingScope`).
- **In the inspector.** Every public widget lists the fields it was built with in Flutter's inspector and in a failing
  test's tree, those left at their defaults hidden.
- **Mistakes show in debug builds.** A value out of its range asserts: a selected index before the first, a text field
  or text of no lines, a negative indent or tree level, a scale of no divisions or no top.
- **Every example in the docs compiles and runs,** in the package's own tests.
- **Plumbing** (`retro_desktop_parts.dart`, outside semver). `RetroDesktopReach` is now a widget that builds ui_core's
  tap target, with `RetroDesktopReach.floor`; `RenderRetroDesktopReach` takes that floor and an alignment.
- **Example.** Papers finds documents as you type, asks before closing a document with unsaved changes, says when an
  order for printed copies fails, and speaks Hebrew right to left. Its windows on a desk are as tall as what they
  hold. On a tablet it tiles the documents list and the window in front side by side; a window alone keeps its desk
  width beside the desk's icons. The gallery runs in each of the 30 languages with
  Flutter's own words beside ui_core's, as an ordinary app does.

## 0.1.0

The first release of Retro Desktop: a pixel-era desktop UI for Flutter.

- **Theme.** `RetroDesktopTheme` and `RetroDesktopThemeData` with five presets (classic, lagoon, berry, marmalade,
  slate), each for day and night, and `RetroDesktopThemeData.from` for a palette from one brand colour. Two
  appearances, `RetroDesktopAppearance.platinum` (the classic Mac, the default) and `RetroDesktopAppearance.chisel`
  (the 95-era PC), each with its own corners, bevels, default button, pressed state, focus mark, title bar, checks,
  select, progress, slider and tabs. Density (`standard`, `comfortable`, `compact`, adapting to the platform when
  unset) and a replaceable typeface. `copyWith`, equality and `lerp`; `AnimatedRetroDesktopTheme`.
- **The era's pictures.** Alerts, banners, snack bars, error states and dialogs given a tone open with the
  period's alert pictures, drawn for this package in whole pixels; the spinner and the loading state show the busy
  pointer, the wristwatch in Platinum and the hourglass in Chisel; skeleton bars are the 50% checkerboard.
- **Styles.** A component theme for each part, set through the theme's `copyWith`, and a `style:` on each widget, both
  `RetroDesktopStyle`: fill, foreground, edge, overlay, side, shape, padding, minimum size, text style and icon size,
  each resolved by widget state.
- **Parts.** One `RetroDesktopButton` (default, destructive and text forms), icon, toggle and split buttons, button
  groups; text field, text area, password, search, number, code and file fields, input group, form field and combobox;
  checkbox, radio, switch, slider, range slider, stepper, segmented control, chips and rating; select, calendar, date
  and time pickers, date range and colour pickers; menu bar, menus, tabs, navigation bar and rail, breadcrumb,
  pagination and steps; lists, tables, data table, tree and reorderable list; cards, media, avatar groups and
  description lists; dialogs, sheets, action sheets, popovers, tooltips and snack bars; progress, banners, empty,
  loading and error states; line, bar, area and pie charts.
- **Built by the look's laws.** A part the period never had is made from its materials, or left out: a reordered row
  is dragged as a dotted outline to an insertion line, and nothing behind a dialog or a sheet is dimmed. Swipe actions,
  pull to refresh, carousels, toasts, hover cards and tag-style multi-select aren't in 0.1.0; the README's "How Retro
  Desktop is built" says what to use instead.
- **The desktop's own.** Windows on a woven desktop, a 12-column tiled desk from 1024 wide and a stack of windows on a
  phone, the menu bar, desktop marks, window shades, pixel art slots, gauges, calendars and figures.
- **Input and accessibility.** Shared keyboard, pointer and semantic activation; visible focus in each appearance;
  48-pixel touch and 44-pixel desktop targets; the user's text scale kept. Changes are instant, as the era's were:
  every timed change takes a `RetroDesktopMotion` duration, all zero by default, and Reduce Motion forces zero.
- **Localizations.** The words every look shares from ui_core's `DesignLocalizations` (translated by extending
  `DefaultDesignLocalizations`); the look's own words, English, from `RetroDesktopLocalizations`; dates and numbers
  through `intl`. Right to left mirrors every part.
- **Fonts.** Jersey 15, Atkinson Hyperlegible Next and Mono and the icon face bundled, loaded with
  `retroDesktopLoadFonts`.
- **Libraries.** `retro_desktop_ui.dart` for apps; `retro_desktop_parts.dart` for a component copied out to change;
  `retro_desktop_host.dart` for an app shell's host layer.
- **Example.** The live gallery: every part, six ordinary applications, the look's own pieces and a Customize panel.
