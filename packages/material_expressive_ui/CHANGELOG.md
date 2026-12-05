## 3.0.0

- **On ui_core 3.** material_expressive_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own: material_expressive_ui depends on `ui_core_host` and `ui_core_inventory` beside ui_core. Nothing material_expressive_ui draws or does changes. Take `material_expressive_ui: ^3.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **The imports your app changes.** `package:material_expressive_ui/material_expressive_host.dart` still carries the host layer (`package:ui_core_host/ui_core_host.dart` now) and `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` with it. An app that imported ui_core's `host.dart` or `inventory.dart` itself imports `package:ui_core_host/ui_core_host.dart` or `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.

## 2.2.0

- **Pinned to Compose material3 1.5.0 stable.** The tokens, springs and parts follow material3 1.5.0 (they followed 1.5.0-alpha29). The tokens are the same; what Compose changed in between moves here too:
  - A small toggle button presses to its size's pressed corner (the small button's pressed shape token, 8), where it drew 6.
  - A scroll field (`ExpressiveScrollField`) is 120 tall, its numbers 52 apart with both neighbours cut off at its edges; it was 200 tall with three numbers whole. The hour and minute of `ExpressiveTimeScroll` stay 120 tall, their numbers 52 apart where they stood 67 apart.
  - A range slider's handles, one on the other, part the way the drag goes: back moves the start, forward the end. A drag back stuck before.
  - A stepped slider (`ExpressiveSlider`, `ExpressiveVerticalSlider`, `ExpressiveRangeSlider`) lands on its steps exactly (0.3, not 0.30000000000000004), as Compose now snaps in value terms.
- **Touch targets are 48 by 48.** Every control's target is at least 48dp each way, as Compose's `minimumInteractiveComponentSize` makes it on every platform (it was 40). Faces keep their sizes; targets grow round them, so small controls (a checkbox, a radio and a switch, chips, icon buttons, a snackbar's action and close, an extra-small slider, a date's days, a toolbar's buttons, an app bar's icons) take more room: a top app bar's title starts 56 in after a navigation icon (it started 48 in), a chip row's lines stand 16 apart. A `RawTapTargetScope` still sets your own floor.
- **Reduce Motion cuts motion.** Under the platform's reduce-motion setting (`MediaQuery.disableAnimations`) every spring below `ExpressiveHost` lands at once, as Compose does when animations are off; it damped them before. Menus, dialogs, sheets and the search view open and close within a frame.
- **A drag handle shows Compose's state layer.** A bottom sheet's drag handle lays the hover, focus and press layers and the ripple over its box, as Compose's `clickable` handle does; it drew none. Keyboard focus still rings the bar.
- **A combobox with no match closes its menu.** `ExpressiveCombobox` hides its menu when nothing matches, as Compose's does. `emptyBuilder` shows a note instead; `ExpressiveCombobox.noResults` is the "No results" one it showed before.
- **Pressed groups keep their padding.** In a button group or a connected group, a pressed button's neighbours narrow only down to their labels on one line and keep their padding; they gave up padding, down to 4, to make room. In a group sized to its labels the neighbours have nothing to give, so the pressed button keeps its width and only its shape morphs; it widened before. An icon-only button still narrows as Compose's does, down to its glyph's box. A press never wraps or clips a neighbour's content, and never changes the group's height.
- **The inset focus ring matches Compose's.** A ring drawn inside a part (`focusInward`) is Compose's Inset Focus Ring: a 2dp `secondary` line on the edge over a 3dp `onSecondary` halo 1dp in, where it drew a 3dp line and, on a filled face, a band of the surface inside it.
## 2.1.1

- **A slider's cursor follows its state.** `ExpressiveSlider` (and `ExpressiveVerticalSlider`, and each handle of `ExpressiveRangeSlider`) shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. The handles showed the click cursor. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **A switch shows the click cursor on every platform.** `ExpressiveSwitch` shows the click cursor, and the arrow while off, as Material's `Switch` does (it showed the arrow off the web).
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.0

- **Every part reads every slot it draws.** Each part reads its `style`, then its theme slot, then Expressive's own,
  for every slot it draws: `fixedSize`, `minimumSize` and `maximumSize`; `shape`, `borderRadius` and `corners`;
  `side`, `elevation` and `shadows`; `padding`, `textStyle` and `iconSize`. Newly read: a checkbox's and a radio's own
  and most sizes and corners; a switch's and a slider's sizes, corners and lift; a text field's, a field frame's, a
  code field's and a file upload's sizes, corners, elevation and shadows; an avatar's and an avatar group's sizes,
  corners and shadows; page dots', a toggle group's, a colour picker's, a sheet's, a drag handle's, a pane divider's,
  a scroll area's, a timeline's, a menu bar's and an app bar's; a toggle group's corners and radius (its corners on
  the group's outer ones); a list section's shape, radius or corners on its rows' outer corners (and all round a
  chosen, focused or pressed row); a calendar's days' and a data table's rows' corners and radius; a stat's and a
  section header's elevation; a table's still rows (and a selected row keeps every slot); a still list row's
  elevation, shadows and sizes; a palette swatch's `iconSize`; a scaffold's, a list section's and a data table's
  `padding`. A `fixedSize` may draw a part smaller than a finger; its target stays 40 by 40. Each part's `style` doc
  lists what it reads and names the slots it can't draw. Left alone, every part draws as on 2.0.
- **Circles take corners.** A style's `corners` on a circle (an avatar, a slider's handle) draws as on a capsule; a
  library shape with no corners of its own stays as it is.
- **A plain side keeps the error colour.** In a text field, a field frame, a code field and a file upload, a `side`
  (or a file upload's `outline`) that is the same out of error now draws the error colour in error, at its own width;
  a side that resolves an error colour of its own draws it.
- **A plain side fades when disabled.** On every part that draws a `side` or an `outline` colour, one that is the
  same out of disabled now draws in a disabled part in its own colour faded as Expressive fades that part's edge (an
  outline or a switch's track to 12%; a checkbox's box, a radio's ring, a slider's handle and a filled field's
  indicator to 38%), at its own width, so a disabled part reads quieter than its enabled neighbour; it drew at full
  colour. In error and disabled, the faded side wins. A side that resolves a disabled value of its own draws it.
- **Presets stand apart.** In the README's presets, Reader and Vivid take corner families of their own and Ledger
  outlines its list rows as well as its cards: each preset differs in its colours and in its corners or edges.
- **For an app's own parts.** `expressiveFaceBounds` turns a style's minimum, maximum and fixed sizes into a face's
  constraints, `ExpressiveCastShadow` casts a style's elevation or shadows under any shape,
  `ExpressiveStateFace.componentStyle` passes a style's slots to its surface, and `expressiveStyleSide` and
  `expressiveStyleOutline` resolve a style's side and outline colour as the parts do, a plain one faded when disabled
  (by `expressiveDisabledOutlineOpacity`, 12%, unless an `opacity` is given).

## 2.0.0

- **Widgets in every slot.** Titles, labels, content and glyphs take Widgets, as Flutter's parts do: 114 String
  fields and 44 `IconData` fields across the parts become `Widget`s. A `Text` keeps the part's label metrics and any
  other widget is drawn under the label style; `ExpressiveIcon(ExpressiveSymbols.add)` keeps the glyph's fill spring,
  a plain `Icon`, an SVG or a picture is drawn as given. Text stays a String where a part measures, searches or speaks
  it: a select option's `label` (`labelWidget` now draws the row), a menu bar entry's label and shortcut, a chart's
  ticks, series and bands, and the labels only a screen reader hears. A button's label is its `child`, as Flutter's
  `ButtonStyleButton`'s; `ExpressiveToggleButton` takes one content slot, `label`; a count badge's words are
  `countLabel`.
- **Fields as Flutter's.** A text field takes `label`, `helper` and `error` widgets beside `labelText`,
  `helperText` and `errorText`, `prefix` and `suffix` widgets, a `textStyle`, and `validator`, `onSaved` and
  `autovalidateMode` for a `Form` around it; `ExpressiveStepProgress` takes a `labelBuilder`.
- **A theme for every part, a style on every part.** Each button kind has its own theme (`filledButtonTheme`,
  `tonalButtonTheme`, `outlinedButtonTheme`, `elevatedButtonTheme`, `textButtonTheme`, `iconButtonTheme`) over
  `buttonTheme`, and 18 more parts have one. Every visual part takes a `style`. A part theme or a style sets
  `backgroundColor`, `foregroundColor`, `outline` and `overlayColor` per state, the `side`, the `shape` or
  `corners`, `padding`, `minimumSize`, `textStyle` and `iconSize`; a widget's style wins over its kind's theme,
  that over `buttonTheme`, that over the theme. Each part's `style` doc ends with the slots it reads (`Reads only
  ...`, or `Reads every slot.`), and so does each `showExpressive...` function that takes one.
- **Material's colour options.** `ExpressiveThemeData.from(seed:)` takes Material's nine scheme variants
  (`ExpressiveSchemeVariant`), any contrast level from -1 to 1, and `harmonizeStatus`, which pulls the success and
  warning colours toward the seed. `ExpressiveThemeSpec.variant` is an `ExpressiveSchemeVariant`.
- **The theme's dials are drawn.** The shape scheme's corner `style` (round, continuous, bevel, notch, step,
  concave), `fullMaxRadius`, `stroke` and `depth` reach every part; they were ignored. A style goes to the
  containers: pills and circles (indicators, switches, avatars, chips set to full) stay round in every style, and the
  inward cuts (notch, step, concave) cut at most a third of a part's shorter side. State-layer opacities
  are a theme field (`stateLayers: ExpressiveStateLayers(...)`, where 0.10's `states` getter always gave Material's),
  and the text theme lays `overrides` over a role (weight, tracking, size, line height), the variable axes following.
- **No limits on the look.** Corners, density and contrast levels are drawn as given; nothing holds them to a band.
  A dialog with more than three actions, a card inside a card, a hero part outside a moment and a FAB menu of one
  item or of six no longer throw: Material's guidance for each is in the docs. `ExpressiveHeroMoment.debugCheck`
  and `ExpressiveFabMenu.debugCheckNoMenuBeside`, which threw, go with them.
- **Chart colours on the theme.** `ExpressiveChartColors` (`theme.chartColors`: band, series and the series on the
  band) holds the colours a chart draws. Baseline's are the ones 1.0 drew; a theme from a seed takes Material's roles
  as they are (the band in `primaryContainer`, the series in `primary` and `tertiary`), where 1.0 nudged them.
  Our Bloom and Ember palettes set their band by night in `secondaryContainer`: their vibrant primary containers are
  too bright for the series to read on.
- **A held press keeps its layer on Android.** Flutter's sparkle fades on its own 617 ms into a press, so a part held
  longer showed no pressed layer there; the pressed layer now holds under the sparkle while the finger is down (the
  ripple holds on the other platforms, as Compose's does).
- **Presets to copy.** The example carries five presets written with the public API (Ledger, Playground, Reader,
  Monochrome and Vivid), each a style and its own colours apart, so a style lays over any palette's theme; each
  within the look's laws (round corners in range, Material's outlines, elevation and state layers, springs). The
  README's "Make it yours" holds each as one block to copy.
- **Breaking:** `ExpressiveThemeData.shapeLimits` is `shapeRanges`, advice an app may keep to; nothing applies it
  (`dart fix` renames it). `contrastShortfalls` takes the `content` and `boundary` levels an app asks; it names
  none of its own.
- **Breaking:** `ExpressiveTextTheme` takes `display` and `text` faces (`RawTypeface`) where it took
  `displayFamily`, `textFamily`, `fontPackage` and `fontFamilyFallback`; `ExpressiveMotion` takes a `mode` where it
  took `reduceMotion`; `ExpressiveSpringToken` is ui_core's `RawSpringMotion` (`dart fix` renames it);
  `ExpressiveListTile`'s `tileColor` and `contentPadding` leave for its `style`'s `backgroundColor` and `padding`.
- **2.0.** Expressive's API is stable: from 2.0.0 a change that breaks an app comes only in a major release. It
  needs ui_core 2.0.0 (and ui_core_test 2.0.0 in tests).
- **ui_core 2.0's shared types.** The theme's `glyphs` (ui_core's `RawGlyphs`; `ExpressiveGlyphs.symbols` by default)
  hold the glyphs the parts draw of their own, by `RawGlyph` role: the back arrow, close, the chevrons, check,
  search, the sort marks, info to error. `merge` an app's own over them and every part draws it;
  `ExpressiveGlyph(role)` draws the theme's in a part an app builds. `extensions` (`RawThemeExtensions`) carries an
  app's own tokens on the theme, copied and lerped with it (`theme.extension<T>()`). The text theme's faces are
  `RawTypeface`s (`display`, `text`: family, package, fallback and cap height; `ExpressiveTextTheme.robotoFlex` and
  `ExpressiveTextTheme.jost` come with the package), and the theme puts them in a `RawTypefaceScope`, so a label
  centres on its own face's capitals. `ExpressiveMotion.mode` (`RawMotionMode`: `full`, `reduced`, `off`) follows
  the app's `RawMotionScope`, and `tokenOf` gives a `RawSpringMotion`.
- **Flutter's style slots.** A part theme or a style also sets `iconColor`, `borderRadius`, `maximumSize`,
  `fixedSize`, `alignment`, `mouseCursor`, `elevation`, `shadows`, `tapTargetSize`, `motion` (a `RawMotion`:
  a spring, a timed curve, none, or `RawMotion.fromAnimationStyle`) and a `backgroundBuilder` and `foregroundBuilder`,
  as Flutter's `ButtonStyle` does. `ExpressivePressable` and `ExpressiveSurface` draw every one, so a part built on
  them takes them too.
- **An app's shape draws as given.** The theme's corner scale keeps a part's body (pills and circles stay round in
  every style, and an inward cut goes at most a third of the shorter side: `ExpressiveCornerBorder.keepsBody`). A shape, a
  `borderRadius` or a cut an app passes to a part theme or a style draws as given, deeper than a third too, even where
  it splits a switch's thumb.
- **Joined shapes keep the theme's corner style.** A style's `corners`, a list's and an accordion's segments, a menu's
  groups and the rows lit inside them, and a message's bubbles drew round under a bevelled or notched scheme; they now
  take the scheme's style, so a fill inside a framed group follows the group's outer corners.
- **ExpressiveApp.** `ExpressiveApp` (and `ExpressiveApp.router`) is a `WidgetsApp` with Expressive installed, as
  `CupertinoApp` is Cupertino's: one import draws an app, with no Material app around it. It mounts an
  `ExpressiveHost` over its navigator, pushes every page on an `ExpressivePageRoute` (fade-forwards, and the slide with
  the edge swipe on iOS), scrolls as Material does, and gives every part its words: ui_core's
  `RawWidgetsLocalizations`, `ExpressiveLocalizations` and Material's for the pickers and fields, in each of
  Material's languages. It takes `WidgetsApp`'s parameters and Expressive's `theme`, `darkTheme`,
  `highContrastTheme`, `highContrastDarkTheme`, `brightness` and `density`. The example, the gallery and the README
  build on it, and the example no longer depends on material_ui.
- **Baseline in the package, and yours.** The package carries Material's baseline scheme
  (`ExpressiveThemeData.baseline(brightness)`), `ExpressiveThemeData.from(seed:)` for an app's own colours, and
  `ExpressiveThemeData.fromBaked(ExpressiveThemeSpec)` for a palette baked in another variant or with its own motion.
  The other five palettes (Slate, Bloom, Grove, Ember, Tide) are on the docs site's Colour page as `ExpressiveThemeSpec`
  records to copy; the package's tests run every part in all six, the five built with `fromBaked` as an app builds
  its own.
- **Breaking:** `ExpressiveThemeData.palettes`, `presets`, `defaultPreset`, `preset` and `fromPalette`, the
  `slate`, `bloom`, `grove`, `ember` and `tide` factories, `ExpressiveHost.palette`, and the parts library's
  `expressiveBakedThemes` and `expressiveDefaultThemeId` leave the package.
- **A snackbar with an action stays until it is answered.** `showExpressiveSnackBar` with an `actionLabel` and no
  `duration` stays up until its action or close button is tapped, as Compose's `showSnackbar` and Flutter's
  `SnackBar.persist` do (it left after 4 s); one asked to be `short` stays 10 s, long enough to read it and reach the
  action. A plain one stays 4 s, as before.
- **A scroll area shows one bar.** `ExpressiveScrollArea`'s track and thumb are its view's only bar: on a desktop the
  app's scroll behaviour no longer draws a second, default bar over the same view.
- **The parts library's widgets and `ExpressiveApp` describe every field** in the inspector and in a failing test's
  tree, a field at its default hidden.
- **The helpers Expressive's parts are built from are in the parts library.** A component copied out of the package
  compiles on public API alone: `material_expressive_parts.dart` now exports what the parts reach for, under the look's
  prefix: the gesture focus and ownership helpers (`ExpressiveGestureFocus`, `ExpressiveOwned`), the state faces,
  layers and styled content, the corner, density and width helpers, the snackbar host, the baked theme records
  (`ExpressiveBakedTheme` and its parts), the shape library and its graphics-shapes port, and Material's token value
  types (`ExpressiveDp`, `ExpressiveSp`, `ExpressivePercent`, `ExpressiveMs`, `ExpressiveCornerToken`,
  `ExpressiveCornersToken`, `ExpressiveTextStyleToken`, `ExpressiveSpringSpec` and the rest). Material's generated
  token tables stay inside the package as data; a copied component takes a copy of a table it reads.
- **A palette swatch.** `ExpressivePaletteSwatch(palette)` draws a palette (a `RawNamedPalette`) beside its name in
  a settings choice: the palette's primary as a disc in a ring of its surface, as they show by day or by night,
  edged in the theme's `outline` role so it keeps its edge on every ground. It takes an
  icon's size where it stands (the ambient `IconTheme`), so it goes in a row's `leading` (an `ExpressiveRadioOption`'s
  or an `ExpressiveListTile`'s), and a screen reader hears the name beside it. The example's settings use it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do: a field's `textCapitalization` or `textInputAction` no longer needs a services
  import. A file that imported services for these alone may drop that import (`dart fix --apply` does:
  `unnecessary_import`).
- **The type and shape keys come with the main library.** `ExpressiveTypeKey` and `ExpressiveShapeKey`, which
  `ExpressiveTextTheme.of`, `ExpressiveShapes.of`, `ExpressiveText.typeKey` and `ExpressiveAvatarSize.label` take or
  hold, were exported by the parts library alone, so an app on the main library could not name them. They now stand
  beside `ExpressiveColorRole`, `ExpressiveMotionKey` and `ExpressiveElevationLevel`.
- **Breaking:** four helpers the parts are built from leave the main library for the parts library
  (`material_expressive_parts.dart`), where a copied component finds them: `expressiveComponentStates`,
  `expressiveSettleTime`, `expressiveSparseTicks` and `expressiveLibraryShapeCubics`.
- **Breaking:** `ExpressiveFormat` and `DisplayFormat` leave the main library: their formats (`money`, `count`,
  `date`, `dayMonth`, `month`, `weekday`, `time`, `clock`, `relative`) write English words and Western digits only,
  which a 1.0 that reads in 30 languages cannot offer an app. `DisplayFormat` stays in the parts library, where the
  docked date picker prints its English date through it (another language gets its own short date, as before);
  `ExpressiveFormat`, its other name, is gone. The example writes its dates through
  `RawWidgetsLocalizations.formatMediumDate`, and the gallery's Foundations page no longer lists the formats.
- A carousel's next and previous pages are read in the app's words (`ExpressiveLocalizations.carouselPage`), as its
  current page was; they were English.

### Moving from 0.10

An app on 0.9 or older moves to 0.10 first: ui_core 2.0's `dart fix` no longer carries ui_core 0.9.0's renames (the
five classes, `RawForm.onSubmitted` and `RawFocusShown.onFocusChange` of "Moving from 0.9").

1. Raise the constraint to `material_expressive_ui: ^2.0.0` (and `ui_core: ^2.0.0` where the app names
   ui_core itself).
2. Build the app on `ExpressiveApp`: `ExpressiveApp(theme:, darkTheme:, brightness:, home:)` in place of
   `MaterialApp(builder: (context, child) => ExpressiveHost(...), ...)`; drop the material_ui import and
   `GlobalMaterialLocalizations` (give `supportedLocales: RawWidgetsLocalizations.supportedLocales` for ui_core's 30
   languages). An app that keeps its `MaterialApp` keeps `ExpressiveHost` in its `builder:`.
3. A palette other than Baseline: grow it with `ExpressiveThemeData.from(seed:)`, or copy its `ExpressiveThemeSpec`
   from the docs site's Colour page and build it with `ExpressiveThemeData.fromBaked(spec, brightness)`; hand the two
   themes to `ExpressiveApp(theme:, darkTheme:)` (or `ExpressiveHost(theme:, darkTheme:)`) where
   `ExpressiveHost(palette:)` took one. A stored palette id is the app's to map to its themes.
4. A snackbar with an action that should leave by itself passes `duration: ExpressiveSnackBarDuration.long`.
5. A file that calls `expressiveComponentStates`, `expressiveSettleTime`, `expressiveSparseTicks` or
   `expressiveLibraryShapeCubics` imports `package:material_expressive_ui/material_expressive_parts.dart` (it carries
   the main library too). `dart fix` cannot move an import; `dart analyze` names each call.
6. Code that called `ExpressiveFormat` or `DisplayFormat` formats through `RawWidgetsLocalizations.of(context)`:
   `formatMediumDate(day)`, `formatShortMonthDay`, `formatFullDate`, `formatMonthYear`, `formatShortWeekday`,
   `formatTimeOfDay`, `formatDecimal` and `formatPercent`; or imports the parts library for `DisplayFormat`'s
   English.
7. Wrap each String that went into a title, label or content slot in `Text('…')`, and each glyph in
   `ExpressiveIcon(…)` (or an `Icon`): `ExpressiveFilledButton('Save', onPressed: save)` becomes
   `ExpressiveFilledButton(child: Text('Save'), onPressed: save)`, `ExpressiveDialogAction(label: 'OK')` becomes
   `ExpressiveDialogAction(label: Text('OK'))`. `dart analyze` names each one.
8. A style meant for one button kind moves from `buttonTheme` to that kind's theme (`filledButtonTheme` and the
   rest): `buttonTheme` still reaches every kind that leaves its own unset.
9. An `ExpressiveThemeSpec` written by hand gives `variant: ExpressiveSchemeVariant.tonalSpot` where it gave
   `variant: 'tonalSpot'`.
10. `ExpressiveThemeData.shapeLimits` is `shapeRanges` and a theme's `states` is its `stateLayers` field
    (`dart fix --apply` renames both); a call of `contrastShortfalls()` passes its levels (`content:`,
    `boundary:`).
11. Corners, density or a contrast level outside the 0.10 bands are now drawn as given: keep them inside
    `ExpressiveThemeData.shapeRanges` to draw what 0.10 drew.
12. A text theme's families are faces: `ExpressiveTextTheme(displayFamily: 'Brand', textFamily: 'Brand',
    fontPackage: 'brand_fonts', fontFamilyFallback: fallback)` becomes `ExpressiveTextTheme(display: brand, text:
    brand)` with `const brand = RawTypeface(family: 'Brand', package: 'brand_fonts', fallback: fallback, capHeight:
    0.7)` (the face's cap height over its size); `copyWith(displayFamily:, textFamily:)` takes `display:` and `text:`
    the same way. `dart analyze` names each.
13. `ExpressiveMotion(reduceMotion: true)` becomes `ExpressiveMotion(mode: RawMotionMode.reduced)`, and
    `copyWith(reduceMotion:)` takes `mode:`; the `reduceMotion` getter stays. Reduce motion for a subtree with
    ui_core's `RawMotionScope(mode:)`.
14. `ExpressiveSpringToken` is `RawSpringMotion` (`dart fix --apply` renames the type): `tokenOf` gives one, read
    as before (`dampingRatio`, `stiffness`); a record `(dampingRatio: d, stiffness: k)` written by hand becomes
    `RawSpringMotion(dampingRatio: d, stiffness: k)`.
15. `ExpressiveListTile(tileColor: c, contentPadding: p)` becomes `ExpressiveListTile(style:
    ExpressiveComponentThemeData(backgroundColor: WidgetStatePropertyAll(c), padding: WidgetStatePropertyAll(p)))`,
    as every other part sets its own colours and padding.

## 0.10.0

- Needs ui_core 0.9.0 (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0.
- **One import draws an app.** The main library re-exports `package:flutter/widgets.dart`, as material_ui and
  cupertino_ui do: `Widget`, `StatelessWidget`, `SizedBox` and the rest of Flutter's widgets layer come with
  `package:material_expressive_ui/material_expressive_ui.dart`. A file that imports both may drop its widgets import
  (`dart fix --apply` does: `unnecessary_import`).
- **The host and parts libraries follow semver** with the main library, as ui_core's `host.dart` and
  `inventory.dart` do from 0.9.0: `material_expressive_host.dart` and `material_expressive_parts.dart` no longer say
  they may change in any version. Until 1.0.0 a minor release may break any of the three, and says how to move.
- **Breaking:** the parts library no longer exports the generated tables behind the palettes, the type metrics and
  the platform words, which change whenever they are regenerated: `expressiveBaselineTheme`, `expressiveSlateTheme`,
  `expressiveBloomTheme`, `expressiveGroveTheme`, `expressiveEmberTheme` and `expressiveTideTheme` (read a palette's
  baked theme from `expressiveBakedThemes`, `expressiveBakedThemes['ember']`, or build its theme with
  `ExpressiveThemeData.fromPalette`), `ExpressiveRobotoFlexMetrics` and `expressiveTextLayout` (the type scale's styles
  carry the metrics and line heights), and `expressiveMaterialWords` and `expressiveCupertinoWords`
  (`withPlatformWords`, which the host applies, supplies them).
- **Breaking:** the behaviours Expressive passes on from ui_core take their 0.9.0 names: `RawRadioGroupTraversal`
  (was `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (`RawTooltipFocusFix`), `RawTapTargetPadding`
  (`TapTargetPadding`), and in the host library `RawRoutePresentation` and `RawRoutePresentationScope`
  (`RoutePresentation`, `RoutePresentationScope`): `ExpressivePreview.presentation` takes a `RawRoutePresentation`.
  `RawForm.onSubmit` is `onSubmitted` and `RawFocusShown.focused` is `onFocusChange`. ui_core 0.9.0's CHANGELOG
  lists its other changes.
- `ExpressiveFormat` and `DisplayFormat` stay in the main library: they are Expressive's own copy of the English
  formats ui_core 0.8 carried, which ui_core's host library no longer exports. Same methods, same text.
- A select in a labelled `ExpressiveFormField` is heard once: an `ExpressiveSelect` whose `semanticLabel` says the
  field's label is no longer read as "Format, Format". That label is drawn silent and no longer takes a tap to the
  field's `focusNode`; a tap on the select opens it as before.
- Ember's error is a crimson, Material Theme Builder's Error core colour (#B3123F), apart from its burnt-orange primary by
  day and by night; its other roles are unchanged. Grove's success is green 800 unturned (harmonize off), so a success
  tag stands apart from a primary tag. The other four palettes are unchanged.

### Moving from 0.9

1. Raise the constraint to `material_expressive_ui: ^0.10.0` and run `dart fix --apply`. It renames the five classes,
   `onSubmit` and `focused` above in every file that imports Expressive's main, parts or host library. It leaves a
   name in a `show` or `hide` list, in a `const` creation or an `is` test, in Markdown and in comments: rename
   those by hand, where `dart analyze` names each.
2. Code that builds on ui_core's own parts takes ui_core 0.9.0's hand edits (its CHANGELOG, "Moving from 0.8"): a
   split button's `buttonBuilder` and a scroll area's `frameBuilder` read their details and states, a tree
   controller's `setExpanded` is `expand` and `collapse`, a chart table names its `xHeader`.

## 0.9.1

- On a tablet and a desk (from 600 wide), `ExpressiveScaffold`'s `footer` stands at the start of the page's column, as wide as its keys, an `expand` key too, under the start of what the page holds. It had spanned the window from margin to margin: at 1440 a form's "Save book" ran from 16 to 1424, far past its 640 column. A phone's footer is unchanged.
- `ExpressiveHost.density` sets how tight the controls stand, by day and by night, in whichever theme the host wears, next to `palette` and `brightness`. The host's doc says how `theme`, `darkTheme`, the high-contrast pair, `palette` and `brightness` combine, and that the window's width plays no part.
- `ExpressiveTextField`'s doc says what a form does with it: it is not a `FormField`, so a `Form`'s `reset()` and `validate()` pass it by and its text stays; clear its controller to empty it.
- The README gives one list of localization delegates: `RawWidgetsLocalizations.delegate` (30 languages), `ExpressiveLocalizations.delegate` and material_ui's `GlobalMaterialLocalizations.delegates`, with `RawWidgetsLocalizations.supportedLocales`, and says an app on material_ui needs no `flutter_localizations`. It had listed the English-only defaults. The example lists the same delegates. The Forms section empties the form after a save, says Expressive's fields need no `Form`, `validator` or `autovalidateMode`, and says where the footer stands on a desk.
- The Overview's "Corners of its own" tile and the README's example round a part's top corners one step and its bottom ones another, where they cut two diagonal corners.

## 0.9.0

- Needs ui_core 0.8.7.
- **Shapes an app can change, within Expressive's bands.** The corner steps live on the theme, in `ExpressiveThemeData.shapeScheme` (ui_core's `RawShapeScheme`): M3's 4, 8, 12, 16 and 28 (`ExpressiveThemeData.defaultShapeScheme`). The constructor and `copyWith` take an app's own scheme and hold each step to its band (`ExpressiveThemeData.shapeLimits`): extra small 0–8, small 4–12, medium 8–16, large 12–24 and extra large 20–36, so the scale keeps its order and extra large stays well above large, M3 Expressive's roundness contrast. A value past its band is held to the band's end, with a note in debug builds. `ExpressiveThemeData.shapes`, the ten steps the parts read, comes from the scheme (`ExpressiveShapes.fromScheme`), and a change of scheme moves across with the rest of the theme.
- **A part's own corners.** A style's `corners` (ui_core's `RawCorners`) gives a part a step of the theme's scale at each corner. For example, `ExpressiveComponentThemeData(corners: WidgetStatePropertyAll(RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none)))` cuts a button's two diagonal corners square. Expressive opens a step per corner (`shapeLimits.cornerFreedom` is `perCorner`), from square to extra large and full. Start and end follow the reading direction. Corners the style leaves unnamed keep the part's own. A style's `shape` still wins and is drawn as given.
- The buttons (each kind), toggle buttons, icon buttons, cards, list tiles, text fields and the code input, menus, the navigation indicator, the toolbar, the carousel's items, a skeleton and `ExpressiveSurface` read them. A joined part reaches only its outer corners (`ExpressiveOuterCorners`): a segmented button's or a connected group's ends, a split button's two halves, a menu group's first and last. A press still morphs a part's shape on its own spring, now through the corners it was given, frame by frame, with no snap.
- An expanded button (`expand: true`), button group or segmented button fills its column at every window width, as wide as the column's fields. From 600 wide it kept to at most 320 at the column's start, a ragged edge under 640-wide fields.
- A segmented button's `expand` is a `bool?`. Unset (the default), the segmented button fills a phone's column and, from 600 wide, keeps to its segments' own widths, as a lone filter does; it stood at least 320 wide. `expand: true` fills its column at every width, a form's choice as wide as its fields.
- `ExpressiveDockedDatePicker` raises its calendar beside its field, below where it fits and else above, never over the field; where neither side has room the calendar scrolls on the roomier side. A pick closes it, the field showing the day. It covered its own field mid-way down a phone and stayed open after a pick. `showExpressivePopover` and `ExpressivePopover` keep clear of their anchor the same way.
- A slider's value bubble slides in along the track to stay 8dp inside the window. At a phone's edge, at the end of its track, it was cut by the window.
- `ember` is on the vibrant variant, so its secondary roles stay in its orange family: its navigation indicator and a slider's inactive track were blue. Every preset keeps its secondary roles in its seed's family, by day and by night.
- **Breaking:** `ExpressiveThemeData`'s constructor is no longer `const`, because it holds the scheme to its bands, and it and `copyWith` take a `shapeScheme` where they took `shapes`. A scale outside the bands (all square, say) is held to them; a part that must be square says so on its style's `corners` or `shape`.
- **Breaking:** `ExpressiveSelect.wideMaxWidth` is gone with the 320 cap. Give a button a width of its own with a `SizedBox`.
- **Breaking:** an `ExpressiveRadioRow`'s, `ExpressiveCheckboxRow`'s or `ExpressiveSwitchRow`'s given `contentPadding` keeps the row, its highlight and its touch area inside the row's own box. The padding still measures to the control's mark, so `EdgeInsets.zero` keeps the mark on the column's edge, lined up with the fields above it; the highlight reached past the column's edges by the list's space.
- The gallery's Overview shows a button and a card with corners of their own. Foundations gives the corner steps from the theme.

## 0.8.0

- Requires ui_core 0.8.2.
- New `ExpressiveAppShell`, in the main library: the app's places on ui_core's `RawAdaptiveShell` at every width, the navigation bar under 600, the rail from 600 and the expanded rail from 1200. `ExpressiveAppShell.branches` keeps each place's own pages (`branches`, `navigatorKeys`, `backBehavior`): a page pushed on a place stands beside the rail, a phone's bar steps away for it (`hideBarOnPush`), back pops it, and choosing the place again goes back to its first page. The bar is one Tab stop, the arrows moving along it. An `action` (a FAB) floats over a phone's pages 16dp above the bar and heads the rail, and a snackbar stands above the bar and the action, as over a `Scaffold`'s.
- **Breaking:** `ExpressiveNavItem.fromTab` is gone: no part of the main library names a type from the host library. Write `ExpressiveNavItem(tab.icon, tab.label, selectedIcon: tab.selectedIcon)`.
- Palettes: `ExpressiveThemeData.palettes` holds the six presets as ui_core's `RawNamedPalette` (an id to store, a label to show, the primary and surface by day and by night); `ExpressiveThemeData.fromPalette` builds a theme from one, or seeds one from an app's own. `ExpressiveHost(palette:)` wears it by day and by night, and a change of palette or appearance moves across on the theme's motion.
- **Breaking:** `expressiveContrastRatio`, deprecated in 0.7.0, is gone; `dart fix --apply` writes ui_core's `RawPalette.contrastRatio`.
- **Breaking:** a docked date picker's field prints the medium date with its year in English, 3 Oct 2026 (`ExpressiveFormat.date`), never read as another day; it printed 10/03/2026. Another language keeps its short date. `ExpressiveFormat` is in the main library.
- **Breaking:** `ExpressiveSelect` and `ExpressiveCombobox` take their column's width at every window width, as a text field does (Material's `DropdownMenu` in a form). From 600 wide they stood at most 320, at the column's start. Give one a width of its own with a `SizedBox`.
- A list tile reads in its reading order: overline, headline, supporting text, then the trailing part (a tag read after the title it marks). It read the trailing part first.
- An icon button with a `semanticLabel` is named by it alone; its `tooltip` still shows on hover and long press. It was named twice.
- Tags keep their tones apart in all six palettes, day and night: `ExpressiveTone.neutral` is outlined in `outlineVariant` (Material's outlined chip), so no palette's grey matches it, and `ExpressiveTone.primary` wears the palette's own `primaryContainer`. It wore `secondaryContainer`, which slate's grey matched.
- `ExpressiveDescriptionList` sets a term on its value's first baseline from 600 wide. The smaller term stood 2.5 above the value's line.
- `ExpressiveRadioRow.leading` and `ExpressiveRadioOption.leading`: a part between the radio and the label, a palette's swatch beside its name.
- The example is Shelf, a reading list to copy: the host by day, by night or as the device is, in any of the six palettes; the shell with three places; a list with a pushed page; a form that checks its answers, with an optional date; a dialog popped with its answer; and the settings. The gallery is `example/lib/gallery.dart`.
- The README shows how to build an app: the mount, the shell, list to detail, forms, dialogs, the palette picker, and a table of the building blocks.

## 0.7.1

- `ExpressiveTextTheme.fontFamilyFallback`: the families that draw a script the look's faces lack, an app's own Noto Sans JP or Noto Sans Arabic say. Every style of the type scale names them, and so do the text an `ExpressiveTheme` sets and the Material theme `ExpressiveHost` lays under the parts, as Material's `ThemeData.fontFamilyFallback` does: on the web a face the app loads draws only where a style names it. Empty by default, so every style is as before. The look's faces keep their package's name; the fallback families are the app's and are not prefixed.
- A docked date picker's field writes the year bare, as Material's date field (`formatCompactDate`) does: Japanese and Chinese read 2026/9/18 and Korean 2026. 9. 18. It wrote the year said on its own, 2026年/9/18.

## 0.7.0

- Requires ui_core 0.7.2 (and ui_core_test 0.5.2 in tests).
- **Breaking:** touch targets take ui_core's touch floor, 40 by 40, for a finger and a pointer alike; they were Compose's 48. Buttons, icon buttons, chips, checkboxes, radios, switches, segments, sliders, a date picker's days, a time picker's period keys and a dialog's or a snackbar's actions stand at it, so a floating toolbar's actions stand 40 apart and an app bar's title 4dp after a 40dp navigation button. An app's `RawTapTargetScope` under the theme raises the floor. Compose's visual measures stay: a text field's 48dp icon slots, a menu's 48dp rows, a search bar's slots.
- **Breaking:** `ExpressiveMinimumInteractiveSize.size` is nullable, and null (the default) takes the floor at its context, `ExpressiveMinimumInteractiveSize.floorAt(context)`. `ExpressiveMinimumInteractiveSize.targets` is `static final`, no longer `const`.
- `ExpressiveChipRow`'s chips, input chips with them, and `ExpressiveMultiSelect`'s tags lay out in ui_core's `RawChipGroup`: their faces stand 8dp apart along a line and from line to line, the touch targets meeting in the room between them. Lines stood 24dp apart. The multi-select's entry keeps the rhythm on the line it shares with tags.
- The date picker's year grid ends above Cancel and OK when it opens. At 200% text on a phone its last row stood under them. Where the dialog scrolls, the grid now ends at the scroll's foot and the headline keeps its place; only where that would leave the grid under three rows does the dialog scroll, on Expressive's spatial spring.
- A time picker's period keys keep their words 4dp from the key's sides. At 200% text on a 390 phone the checked "AM" in `ExpressiveTimeInput` stood 2.9px from its left side.
- At large text a dialog's text actions stand as tall as a filled confirm beside them.
- A sixth preset, `tide` (`ExpressiveThemeData.tide`): a sea blue seed (#3D7EA0), tonal spot, Expressive motion, balanced. Every preset holds every contrast pair by day and by night, at standard and high contrast. The gallery's Foundations page shows the six.
- `expressiveContrastRatio` is deprecated: use ui_core's `RawPalette.contrastRatio`, the same WCAG ratio. It goes in 0.8.0.
- The README opens with the smallest app and links the docs and demo site.

## 0.6.2

- Requires ui_core 0.6.1.
- The time pickers write their figures in the app's digits, as Material's time picker writes its own (`formatHour`, `formatMinute`): in Arabic 09:05 is ٠٩ and ٠٥ on `ExpressiveTimePicker`'s selectors, `ExpressiveTimeInput`'s fields and `ExpressiveTimeScroll`'s wheels (Persian's ۰۹ and ۰۵), and the dial reads ١٢, ١ … ١١ and ٠, ٥ … ٥٥. A time field takes digits typed in Western or the app's digits alike. `ExpressiveScrollField` with no `itemLabel` writes its indexes the same way. English is as before.
- The date picker's year grid writes its years in the app's digits (Arabic's ٢٠٢٩), as Material's does (`formatYear`).
- `ExpressivePreview`'s status bar writes its clock on the app's clock, in its digits: Arabic's ٧:٣١, Persian's ۱۹:۳۱. English keeps 7:31.

## 0.6.1

- `ExpressiveHost` comes from `package:material_expressive_ui/material_expressive_ui.dart`, the one import an app needs, under the package's version promise. `material_expressive_host.dart` still exports it, so an app that imports it from there compiles as before.
- The date and time pickers' titles, modes, field labels and two of their errors speak the app's language where Material's pickers say the same words: an Arabic app's date picker is titled "اختيار التاريخ", not "Select date". They are the app's `MaterialLocalizations`' words (`GlobalMaterialLocalizations`, or the host's own when the app lists none); in English, and where the app gives `ExpressiveLocalizations` of its own, the words are as before.
- At 390 the date dialog's header divider runs edge to edge: where the dialog holds seven whole days the picker fills it, without the margin that left the divider 3dp short of each edge.
- The date picker's month stands on its header's start line, under the title and the headline, at every density; compact density (a desktop's) drew it 4dp before them.
- `ExpressiveCalendar`'s month arrows stand on its last two columns at every width (on a 400dp calendar they stood 14dp and 5dp off), as the date picker's do; where a column is narrower than a 48dp button the two stand side by side.
- `ExpressiveCalendar` heads its columns with the date picker's letters, Material 3's narrow S M T W T F S, where it wrote "Su Mo Tu".

## 0.6.0

- Requires ui_core 0.6.0, whose parts that still began with `Design` take `Raw` names (`DesignStyleOf` is `RawStyleOf`, `DesignDialogRoute` is `RawModalDialogRoute`). Material Expressive's code and docs say the new names. The old names stay through ui_core 0.6 as deprecated aliases, and `dart fix --apply` moves an app's code.
- The date pickers and `ExpressiveCalendar` number their days in the app's digits (Arabic's ٢٠, not 20), as Material's day picker does; their months and years already were. `ExpressiveCalendar` paints ui_core's `RawCalendarDayDetails.label`.
- The date and date range pickers' headline reads in the app's digits and month words (Arabic's ٢٠ نوفمبر ٢٠٢٦), as their calendar does; it was "20 Nov 2026" in every language. English keeps "20 Nov 2026".
- `ExpressiveTextField.hint` and `ExpressiveTextArea.hint` take a widget in place of `hintText`, as `InputDecoration.hint` does: drawn in the hint's style while the field is empty and its label minimized (an `ExcludeSemantics` round it keeps its words out of the field's name).
- The README's set-up puts `ExpressiveHost` in the app's `builder`, from `material_expressive_host.dart`: `showExpressiveSnackBar` needs it since 0.5.0. It names ui_core ^0.6.0.

## 0.5.0

- Needs ui_core 0.5.1.
- Parameters take the names Flutter gives the same thing. A field's words are named as `InputDecoration` names them: `labelText`, `hintText`, `helperText` and `errorText`. Each parameter's field takes the new name too. `dart fix --apply` makes every rename below; `material_expressive_ui`'s `lib/fix_data.yaml` holds them.
  - `light` → `theme`: `ExpressiveHost`, `ExpressivePreview`
  - `dark` → `darkTheme`: `ExpressiveHost`, `ExpressivePreview`
  - `highContrastLight` → `highContrastTheme`: `ExpressiveHost`
  - `highContrastDark` → `highContrastDarkTheme`: `ExpressiveHost`
  - `label` → `labelText`: `ExpressiveFormField`, `ExpressiveFileUpload`, `ExpressiveMultiSelect`, `ExpressiveSelect`, `ExpressiveCombobox`, `ExpressiveTextField`, `ExpressiveTextArea`, `ExpressivePasswordField`, `ExpressiveNumberField`
  - `help` → `helperText`: `ExpressiveFormField`
  - `error` → `errorText`: `ExpressiveFormField`
  - `supportingText` → `helperText`: `ExpressiveFileUpload`
  - `obscure` → `obscureText`: `ExpressiveInputOtp`
  - `count` → `pageCount`: `ExpressivePageDots`, `ExpressivePagination`
  - `selectedIndex` → `page`: `ExpressivePageDots`
  - `destructive` → `isDestructiveAction`: `ExpressiveSwipeAction`, `ExpressiveMenuItem`, `ExpressiveMenuBarEntry`, `ExpressiveDialogAction`
  - `today` → `currentDate`: `showExpressiveDatePicker`, `showExpressiveDateRangePicker`, as `ExpressiveDatePicker` names it
- Removes `ExpressiveLocalizations.hideSuggestions`, deprecated in 0.4.1: a combobox's arrow keeps the name Show suggestions open or closed. No `dart fix` moves it.
- `showExpressiveSnackBar` needs an `ExpressiveHost` inside the app, above its navigator: `MaterialApp(builder: (context, child) => ExpressiveHost(child: child!))`. Without one it throws a `FlutterError` that says so; 0.4.1 showed the snackbar in any app's root overlay.
- Snackbars show in ui_core's `RawToaster`, which `ExpressiveHost` mounts over the app. One shows at a time, in order, and the next enters once the last has faded, as Material's `ScaffoldMessenger` hands them on (0.4.1 cross-faded them). The fade and scale are 0.4.1's, frame for frame. A snackbar with an action stays up while a screen reader drives the device (`accessibleNavigation`); a pointer over it or the focus in it holds its time; F6 moves the focus to it and Escape dismisses it. Snackbars stand above every route, dialogs and sheets included.
- A snackbar keeps clear of what `RawToasterKeepClear` marks: the shell's bar, action and accessory, a screen's docked footer and bottom bar, and the keyboard. `ShellInsets` no longer moves it: a custom shell wraps its bar in `RawToasterKeepClear`. The parts' `ExpressiveDockedBand`, `expressiveDockedBandOf` and `expressiveClearDockedBand`, which measured a screen's docked band for the snackbar, are removed; no `dart fix` moves them.
- A field's help and error are read on the field, by ui_core's `RawInputDecorator`: a text field's, a text area's, a password field's, a select's and a combobox's. The field's node is the decorator's, over the whole field; the drawn line stays out of the tree. Beside a key of its own (a password's reveal, a combobox's toggle) the entry is still the field's node.
- A multi-select's entry says whether its list stands open (expanded or collapsed), as a combobox's does.
- A dialog's actions are laid out by ui_core's `RawActionBar`: side by side while they fit, else one column of one width with the confirming action on top. A filled action fills the column with its words in the middle; a text action's words stand at the column's end, where 0.4.1 stood each stacked action at its own width.
- The date picker dialog shows the whole week on a phone whose dialog holds seven whole days but not the container's 360 (390 and 393 wide among them). Its narrow margin gave the calendar less than seven days, so the calendar panned: Saturday and the next month's arrow stood cut off at the dialog's edge. The margin now gives way to the week; narrower than the week, the calendar pans as before.

## 0.4.1

- Needs ui_core 0.4.1.
- `ExpressiveMenuBarEntry` takes `destructive`: its label takes the `error` role, as an `ExpressiveMenuItem`'s does (ui_core's `RawMenuEntry.isDestructiveAction`).
- `ExpressiveDockedDatePicker` keeps its calendar 360dp wide under its field, as Compose's docked picker does. Before, on a wide window the calendar spanned the whole window.
- A list opened from a field (a select's, a combobox's) takes `ExposedDropdownMenu`'s shape, `MenuDefaults.shape` (extra-small corners), not a standalone menu group's large ones. Its corners no longer show the field under them.
- A select, a combobox and any field whose menu is open show their focus while it is open: the label and the 2dp indicator in `primary`, as Compose's exposed dropdown field does. `ExpressiveDockedDatePicker`'s field does the same while its calendar is open, and says it is expanded.
- A select's list as wide as a wide field marks its choice with the check at the row's end. Before, a row stopped laying out its content at 280dp, so the check stood short of the row's end.
- A read-only field that opens something (a select's, a date's) never selects its value as text: neither when it takes the focus on the web and desktop nor by a drag, as Flutter's `DropdownMenu` field that takes no typing.
- A combobox's arrow keeps the name Show suggestions open or closed; its expanded state says which. `ExpressiveLocalizations.hideSuggestions` is no longer read and is deprecated, to be removed in 0.5.0.
- `ExpressiveTooltip` merges its tip into its control's own semantics node (a button's, a link's), so a screen reader hears the control's name with its tip.
- `ExpressiveMenuItem` takes `destructive`: in a standard menu its label and icons take the `error` role.
- `ExpressiveErrorState` stands its glyph on a round `errorContainer` ground, as the empty state stands its own on a tonal one.
- `ExpressiveDialog` stands its actions in one row while they all fit, and otherwise stacks them all in one column, the confirm action on top, as Material's `AlertDialog` does. Before, three actions could wrap as two in a row with the third under them.
- `ExpressiveToggleButtonColors`, `ExpressiveCardColors` and `ExpressiveStatusColors` take `copyWith`, as Compose's colour classes take `copy`. `ExpressiveToggleButtonColors` compares by value.
- `ExpressiveDialogAction` takes `destructive`: a text action's label takes the `error` role, and a filled one fills in `error` under `onError`.

## 0.4.0

- Needs ui_core 0.4.0 and Flutter 3.47. `material_expressive_ui` re-exports ui_core, whose types now take `Raw` names (`DesignPressable` is `RawButton`). The old names stay through ui_core 0.4 as deprecated typedefs, and `dart fix --apply` renames them.
- `ExpressiveRadioGroup`, a one-choice `ExpressiveSegmentedButton` and a one-choice `ExpressiveToggleGroup` are Flutter's `RadioGroup`, each option a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside. They answer Tab and the arrows as before, `ExpressiveToggleGroup` Home and End too, and `ExpressiveRadioGroup` still reports its checked option when it is pressed again. On iOS and macOS an option also reads as selected, as Flutter's `Radio` does.
- A one-choice `ExpressiveToggleGroup` segment shows its press from Flutter's `RawRadio`, as Flutter's `Radio` does: a held press after the tap timeout, and no tap sound or haptic.
- A toggle button reads as a button, selected while on, as `IconButton(isSelected:)` does: `ExpressiveToggleButton`, `ExpressiveIconToggleButton`, a checkable `ExpressiveSplitTrailingButton`, the `ExpressiveFabMenu` button and a text field's reveal button. A segment of a many-choice segmented button reads the same way. Before, they read as switches.
- `ExpressivePressable.focusTarget` lays a widget that takes the keyboard focus over the pressable, as the radio groups lay their `RawRadio`. The pressable keeps its tap, ripple and state layers, and shows the focus while the target holds it.

## 0.3.4

- Stands on ui_core 0.3.4.
- Radio rows and single-choice segments select with all four arrow keys. Tab enters on the checked enabled option, or on the first enabled option if the checked option is disabled. Each group occupies one Tab stop in either text direction.

## 0.3.3

- A radio group is one Tab stop, as Flutter's `RadioGroup`: Tab lands on the chosen option, or the first enabled one while none is chosen, and the next Tab leaves the group. The arrow keys choose the next or previous option, skip disabled ones and wrap at the ends. Left and Right swap in right-to-left layouts.
- `ExpressiveTextField` and `ExpressiveTextArea` take `decorate`, which wraps the editable alone inside the field's node. A form that names its inputs passes its decorator there, so a screen reader reads the input's name and hint once and the reveal and clear buttons stay controls of their own. `ExpressiveFormField` reads its child as ui_core's `DesignField` does: one control takes the label, while several (a stepper's buttons and entry) keep their own nodes.
- A disabled text field is one disabled control to a screen reader: its label, input and supporting text sit in a single disabled node.
- A date picker caps its month label at 2× text, as Material's does, and keeps it whole on up to two lines without breaking a word; at 300% it broke mid-word. A month whose name is wider than its line ends with an ellipsis. A range picker's calendar caps its weekday letters, month headings and days at 1.3×, as Material's does, so its first month is no longer cut under the weekday row.
- `ExpressiveDockedDatePicker` prints its day as the app's language writes a short date, in its digits, as Material's date field does: an Arabic app read "11/20/2026". English keeps MM/DD/YYYY, and a `format` still wins.
- A time picker names its hour and minute fields and its AM/PM pair, and says AM and PM, in the app's language: from the app's `DesignLocalizations`, which ui_core speaks in 30 languages, unless the app supplies its own `ExpressiveLocalizations`. `ExpressiveLocalizations.delegate` takes every locale, so a German or Arabic app that installs it no longer gets Flutter's warning that no delegate supports its locale.

## 0.3.2

- A select no longer rebuilds every frame after its window widens past 600 px (0.3.1). A read-only value now decides whether it wraps while it is laid out, from the width it is given, rather than in a frame after.

## 0.3.1

- Switches keep the Material 52 × 32 dp track at every density. The thumb has an even 8 dp inset when off, 4 dp when on or showing an icon, and 2 dp when pressed. It moves without overshooting its end.
- Menus light one row at a time: the selected row gives its fill to the row under the pointer or the keys, and a select's chosen option keeps a check at its end. Lit and selected rows share one shape and sit 4 dp from each other and from the menu's edges at every density.
- A multi-select's suggestions open at the field's full width, 4 dp below it, or 4 dp above it when there is no room below. A chip reached with the keys draws its focus ring round the chip, inside the field.
- Multi-select fields, menu rows and banner actions leave an even margin around their rounded corners. Snackbar actions use square state layers inside the bar's small corners.
- Keyboard users can choose a clock value, reveal swipe actions, reorder a list from its handle and read a focused control's tooltip. Screen readers announce a split menu button's expanded state and a rating's current score.
- Calendar headings, selected field values and timeline entries wrap at larger text sizes. Navigation badges stay inside the bar and status headings keep whole words together when space allows.
- Navigation bars, rails and drawers cap their labels and badges at 1.3× text, as Material's navigation bar does. A date picker's header caps at 1.6× (1.4× while a date is typed) and its weekday letters at 2×, so at 300% text no label, count, date or letter is cut.
- An editable rating is as wide as its stars, not the column it stands in.
- Charts place points, tick labels and inspected values in reading order. Target bands and disabled menu commands have greater contrast. Meters preserve the order of the current value and its limit in right-to-left layouts.
- The Trip planner confirms before discarding edits and offers a clear action when a search has no matches.

## 0.3.0

Requires ui_core 0.3.0 or later in the 0.3 series.

- **Breaking** `ExpressiveWindowSizeClass` is gone: use ui_core's `DesignWindowSizeClass`, the same five classes at the
  same breakpoints (600, 840, 1200, 1600). `ExpressiveWindowSizeClass.ofWidth(w)` is
  `DesignWindowSizeClass.fromWidth(w)`, `.of(context)` is unchanged, and `minWidth` has no counterpart (compare
  classes by `index`).
  `ExpressiveTable.stackBelow` takes a `DesignWindowSizeClass`; the shell scaffold chooses its bar and rail by them.
- `showExpressiveDialog` raises ui_core's `DesignDialogRoute`, on the same spring: focus moves into the dialog and
  stays there (Tab from its last control comes round to its first), goes back to what held it when the dialog closes,
  and Escape closes it even where a tap on the scrim does not. A screen reader hears a dialog, named by its title.
- `ExpressiveMultiSelect` searches: `search` finds the suggestions for what is typed (a server's, say), once typing
  rests for `debounceDuration`. While a search runs the panel shows a menu row with a spinner, and a failed one shows a
  Try again row the arrows reach and Enter runs. Its words are ui_core's (`loadingLabel`, `searchFailedMessage`,
  `retryButtonLabel`).
- The menu bar's menus light their rows through ui_core 0.3.0's own highlight: a menu the pointer opened lights no
  row until a key or the pointer moves (Down lights the first, Up the last), as before, now without the look's own
  bookkeeping.
- A number field's step plays ui_core's `selectionChanged` haptic, which an app swaps or silences in a
  `DesignHapticsScope`.
- The example's menus write their shortcuts with ui_core's `designShortcutLabel`: ⌘ on macOS and iOS, Ctrl elsewhere,
  in the reader's words.
- A full-screen dialog swiped down on iOS and let go open, and a page or full-screen dialog whose Android predictive back
  is cancelled, keep the keyboard focus they had: Flutter's route lets go of it while the gesture runs and nothing gave
  it back, so Escape and the keys went to the page under it. ui_core 0.3.0 gives it back on its own routes; the look's
  own routes now do the same.
- A menu bar entry's `shortcut` reads in the order its keys are pressed in a right-to-left layout too ("⌘ N", not
  "N ⌘"). A menu row's `trailingText` is free text and keeps the row's direction, as Material's does.
- `ExpressiveInventoryGallery` names a ui_core behaviour under a part only when the part paints it ("ExpressiveDialog
  · on DesignDialogRoute"). It named one for every behaviour row, so thirteen parts that keep Expressive's own (the
  split button, combobox, range slider, date range picker, command palette and others) read as built on ui_core's.

## 0.2.1

- Reduce Motion includes iOS's: Expressive stands on ui_core 0.2.1, whose `designReduceMotionOf` reads iOS's Reduce
  Motion as well as Android's Remove animations and the web's `prefers-reduced-motion`. On an iPhone with Reduce
  Motion on, springs used to run as designed; now spatial springs are critically damped, effects become a short fade,
  the loading and progress indicators and the skeleton's pulse hold still, and the splash fades instead of handing
  off. The indicators and the pulse follow it both ways while shown. Needs `ui_core: ^0.2.1`.
- Counted words take their plural form: a time picker says "1 hour" and "1 minute" (not "1 hours", "1 minutes"), a
  code field "Code, 1 character", a one-step indicator "The step is done". `ExpressiveLocalizations` hands each of
  these the count, so a translation words every count its own way (Arabic's one, two, few and many among them).
- The package's tests come in tiers: `flutter test --exclude-tags goldens,sweep` meets every kind of check once
  (each preset, mode, setting, width, direction and text scale, each part's behaviours) and leaves the rest of
  each matrix to `sweep`; `flutter test` runs them all. No test process passes 4 GB (the gallery walks peaked at
  10 GB), and `media_test.dart` no longer fails in `tearDownAll` when it runs sharded.

## 0.2.0

- Fields, sheets and menus no longer crash in apps set to a language other than English; their built-in labels now
  follow the app's language.
- Pressing and holding in a field no longer crashes when `ExpressiveTheme` sits under the app's `home` rather than in
  its `builder`: the theme a dialog, menu or magnifier carries over adds nothing to their layout, and a field's
  Copy and Paste menu brings its own words, in the app's language, wherever the theme sits.
- **Breaking** `ExpressiveComponentThemeData.merge` keeps its own slots and fills the rest from the other style, as
  `ButtonStyle.merge` and ui_core's `DesignStyle.merge` do; the other style used to win. Where the other should win,
  write `other.merge(style)`, or `ExpressiveComponentThemeData.layered([other, style])` for the old fall-through state
  by state. `layered` is new, as ui_core's `DesignStyle.layered`.
- `ExpressiveThemeData.from(seed:)` takes Material's `contrastLevel`: 0 (standard, the default, as
  `ColorScheme.fromSeed`) or 1 (high). It was pinned to 1, so a seed's scheme is now standard contrast unless asked:
  pass `contrastLevel: 1` for the earlier colours. Any other level fails an assert in a debug build and takes the
  nearer of the two in a release build: words stay at 4.5:1 on every surface, under a state layer too, which a reduced
  level breaks, and so does Material's medium level, whose light containers take a dragged row's words to 3.7:1.
- Every preset comes at standard and high contrast: `ExpressiveThemeData.preset(id, brightness, contrastLevel: 1)`.
  `baseline`, Compose's fixed scheme, takes its high level from its seed. Medium is left out for the reason above, and
  the README no longer promises three levels.
- `ExpressiveHost` follows the platform's high-contrast setting (`MediaQuery.highContrastOf`) as `MaterialApp` does:
  it wears `highContrastLight` and `highContrastDark` when given, else the default preset at high contrast when it was
  handed no theme. A part outside any theme does the same.
- Pages no longer fly in across the whole window on macOS, Windows, Linux or the web: an `ExpressivePage` pushes with
  the look's fade-forwards (a 96 dp travel and a fade, the page beneath moving 96 dp the other way) on every platform
  but iOS, which keeps the Cupertino slide and its edge swipe. `ExpressiveHost`'s theme names a page transition for
  every platform, so an app's own `MaterialPageRoute` or go_router `MaterialPage` pushes the same way instead of falling
  back to Flutter's default (a full-width slide on macOS, a zoom on Windows and Linux); on Android they keep Flutter's
  fade-forwards and predictive back. An app on Flutter's own `MaterialApp` names the same map,
  `expressivePageTransitions` (new, in the main library), in its `ThemeData`, since Flutter's `MaterialPageRoute` reads
  only that theme: `ThemeData(pageTransitionsTheme: const PageTransitionsTheme(builders: expressivePageTransitions))`,
  as the README's setup does.
- A combobox's suggestions, a non-modal `ExpressiveMenu` and a split button's menu close when a route is pushed over
  their page (an alert, a dialog, a sheet), on its navigator or another, and leave the focus to it; before, they
  stayed open under it and were still open once it was gone. `ExpressiveBackHandle(closeWhenCovered: true)` does the
  same for an overlay of the app's own.
- A select's or combobox's menu (`matchAnchorWidth`) is as wide as its field and wider only as far as its widest
  option needs, up to the 280 dp a menu item may be, from its first frame; in a narrow field, long options used to
  wrap onto two lines.
- A combobox holding an option's label (one chosen, or set by the app) offers every option when it opens again, that
  one marked by the row's fill as a select marks its choice; it used to filter down to the one option, unmarked.
- The keys in an open select, combobox or menu: a list opened from a key (Enter, Space, Down or Up) starts on its
  chosen option, else its first; Down and Up move at once and wrap, Home and End go to the ends, and a typed letter
  goes to the next option it starts; Enter chooses and closes, Escape closes and gives the focus back to the field.
  The arrows work right after a pointer opened the list too, counting from the chosen option. A long list opens with
  its chosen option in view (in its middle, as far as it scrolls), and the keys keep their option in view.
  `ExpressiveMenuController.focusChosenItem` is new.
- One lit row in every menu (an overflow or context menu, a split button's, a grouped or vibrant one, a select's list,
  an `ExpressiveMenuBar` menu): the pointer moving over a row lights it on the hover layer, and in a menu that holds the
  focus the keys go on from that row; the keys light their row with the focus indicator alone (3dp `secondary`, inside
  the row, no fill under it). Either puts the other's light out, so a menu no longer shows the keys' ring on one row and
  the pointer's fill on another. A menu the pointer opened lights no row until the pointer or a key moves (a menu bar's
  menu used to ring its first row, and a menu opened under a resting pointer lit that row); one a key opened lights its
  first, or its chosen. A menu on a page lights the row under the pointer without taking the focus.
  `ExpressivePressable.focusRing` is new.
- An `ExpressiveSplitButton`'s menu takes the keys as every menu does: opened from a key, its first row takes the
  focus; Down and Up move and wrap, from the row the pointer lit when no row holds the focus yet; Home and End go to
  the ends; Escape, or a row that closes it, gives the focus back to the chevron (Down used to scroll the page, and
  the focus was lost when the menu closed).
- An `ExpressiveFabMenu` lights one item, as every menu does: the pointer moving over an item lights it and, with the
  keys among the items, takes their focus there, so they go on from it; the keys' item alone shows the focus
  indicator (the pointer's item and the keys' used to be lit at once). Escape closes it on any route, as Back does
  (only a route that took Escape as a dismissal closed it). Closing it with the focus on an item gives the toggle the
  focus back, so Enter opens it again (the focus used to be lost).
- `showExpressiveMenu` closed with nothing chosen (Escape, a tap outside, Back) gives the focus back to what opened it,
  even a button the pointer pressed, so Enter opens it again (the rail's add menu lost the focus).
- Enter in an `ExpressiveMultiSelect` adds a value and the field keeps the focus for the next; Enter in an
  `ExpressiveCombobox` tells `onSubmitted` and the field keeps the focus. Both take Enter as `onEditingComplete`, never
  `onSubmitted`: Flutter restarts the text input of a field that has `onSubmitted` and keeps the focus, and in a
  browser the restarted input takes no typing. Before, Enter took the focus away from both (a click for each tag).
- An open menu's rows tell a screen reader their boxes as drawn: the popup's scale-in moved only their pixels, so
  the boxes a screen reader (and the web's semantics) read stayed those of the animation's first frame, smaller and
  off their rows.
- Enter opens an `ExpressiveMenu` from its anchor in a browser, as Space does (the web maps Enter to a button's press
  alone, and the anchor took only the general one).
- A menu's rows stand 4dp clear of its container on every side, at every density: at the compact density of a desktop
  the 2dp above and below them fell to nothing, so the first row's ring met the container's top and its corner cut it,
  and the last row's fill ran into the bottom. A one-group menu scrolls its rows inside that inset, its container and
  corners standing still (it used to scroll the container away).
- `ExpressiveMultiSelect` offers a disabled option dimmed, as a select does, and its keys pass over it; neither a tap
  nor Enter takes it (it used to be left out of the suggestions). Its suggestions' keys go round past the ends, and on a
  closed list Down only opens it; the pointer moves its highlight (`highlightFollowsPointer`), so a list never shows two
  rows lit; an `ExpressiveMenuBar` menu goes to the item a typed letter starts (ui_core 0.2.0's `DesignTagInput` and
  `DesignMenuBar`).
  Typing filters again. Its options are the select's chosen-or-not items, so its list reads as a select's does.
- A context menu opened by a long press (`ExpressiveMenuTrigger.longPress`) no longer tells a screen reader it is a
  collapsed control that a tap expands (a tap opens nothing); it says a long press shows its menu.
- A brand's typeface reaches every part: `type.copyWith(textFamily: 'Inter')` no longer looks for Inter inside this
  package and silently falls back. `ExpressiveTextTheme.fontPackage` now names the package of an app's own faces and
  is null by default (the app's assets); the faces this package bundles, Roboto Flex and Jost, always come from it.
  `copyWith` takes `fontPackage`. Flutter's own widgets under `ExpressiveHost` (a Material list tile, a tooltip) wear
  the theme's text face, where they wore a fixed Roboto Flex.
- **Breaking** A standalone `ExpressiveLink` keeps the 48 dp touch target every control does, so it now lays out 48 dp
  tall. A link inside a sentence (`ExpressiveLink.span`) takes none, as WCAG 2.5.8 exempts a target in running text.
- Touch targets are ui_core's `DesignTapTarget`: the area a tap reaches, the control's layout and the box a screen
  reader outlines are one. `ExpressiveTheme` declares the look's floors (`DesignTapTargetScope`): 48 dp for a finger
  and for a pointer, as Compose keeps `minimumInteractiveComponentSize` on every platform.
- `ExpressivePressable.tapTargetAlignment` and `ExpressiveMinimumInteractiveSize.alignment` stand a control on the
  edge a keyline holds, its target growing away from it. The number field's stepper uses it: its circles stay on the
  row's edges.
- A screen reader outlines only what a tap reaches: a search bar's box ends at its trailing actions, an input chip's
  ends at its remove target (a node of its own, so a multi-select tag is no longer one chip-wide Remove button), and
  a text field is its own node over its container, so a field in a list row no longer takes in the row's words.
  `ExpressiveOutsideOutline` keeps a part out of the pressable round it.
- The whole slot of a bare field (input group, multi-select, search field) takes a tap, not just its line of text.
- A menu item's focus ring stands inside the item, so the menu's clip no longer cuts it.
- Checkbox, radio and switch rows with supporting text are two-line list items (72 dp, 10 dp above and below), so
  larger text grows them with room round them.
- No word breaks in the middle at 200% text: tables stack their rows when a column's words do not fit, and the
  gallery's labels wrap between words.
- The gallery's right-to-left mode shows the trip planner in Arabic, the components' own words (dates, the date
  picker, Clear, Search) included.
- No dp or colour literal is left in the components: each size is a token or a named constant.
- A split button's halves are a 48 dp target each, one screen reader node each; a tap above or below a half, inside
  the 48 dp band, presses that half.
- A row whose highlight bleeds to the screen's edges (a selection row in a padded page) is outlined by a screen reader
  at the row, where a tap reaches, not at the highlight.
- `focusNode` and `autofocus` on the time picker's mode toggle, `ExpressiveDisclosure`, `ExpressiveFileUpload` and
  `ExpressiveScrollField`, as on every other interactive part.
- Under Reduce Motion, effects (colour, opacity) settle in a short fade with no overshoot; movement keeps its own
  stiffness without the bounce.
- A select's or combobox's field is its own screen reader node, as a text field is, saying whether its menu is open;
  its supporting text is read as its own line.
- A chip in a multi-select reads as its words, with Remove as an action on it, not as a disabled button; its remove
  target is a button of its own.
- Tab walks a navigation rail or bar as one group: on a wide window the keyboard no longer alternates between the
  rail and the page row by row.
- At large text a tab whose label shrinks to keep its word whole stands as tall as the label prints, not as tall as
  the unshrunk label.
- The gallery's overview, everyday dialog, tabs, card grid and feedback states read Arabic right to left, as the
  trip planner does.
- In the gallery, Tab reaches every control on a page and brings it into view: from the rail or the app bar into a
  page scrolled past its top (Flutter's Tab scrolls only forward, which left the focus above the window), and on
  into the sections a reference page builds only as they scroll into view (Tab went to the rail instead).
- On the web, Tab goes on from an `ExpressivePreview` to the page around it. Its page stood on its app's own
  navigator, which hands focus out of the browser window at its last control, so the page's controls after the
  preview could not be reached by keyboard.
- An `ExpressivePreview` reads in the language of the page it stands in, as it already read in its direction: its
  parts' own words (an error state's Try again, a dialog's Cancel) were its own app's English.
- A tab with an icon and a label printed smaller to keep its word whole stands tall enough for both.
- The words ui_core shares come in its 30 languages when an app loads `DesignLocalizations.delegate`; a menu bar's
  name and a menu's barrier label are among them (the menu bar now reads "Menu bar").

- Built on ui_core 0.2.0.
- Every public widget and style class describes itself in Flutter's inspector and in a failing test's widget tree:
  each field it was built with, the ones at their defaults left out.
- A value a part cannot take fails an assert where it is made, in a debug build: a slider's value outside its `min`
  and `max`, a range slider whose `start` passes its `end`, a negative `selectedIndex` on a navigation bar, tab bar or
  shell scaffold, an `ExpressiveResizable` fraction outside 0 to 1, a chart domain upside down or stepping by
  nothing, a multi-select whose `maxValues` allows none.
- A chart no longer keeps its labels' text layouts after each paint, a bottom sheet's route disposes the controller
  it made, and a snack bar still showing when its app goes away takes its overlay entry with it.
- The examples in the API docs are compiled and run by the package's tests.

## 0.1.1

- A mouse over a slider (`ExpressiveSlider`, `ExpressiveRangeSlider`, `ExpressiveVerticalSlider`) now shows the
  click cursor over the whole slider, its track as well as its handle, as Material's slider does. A disabled slider
  keeps the cursor of what it sits on.
- A text field shows the text cursor over the whole field, its container and label as well as the line you type in.
  A read-only field that opens something when clicked (a select, a date field) shows the click cursor.
- The time picker's dial and its scrolling hour and minute fields show the click cursor, as a slider does.
- A carousel's page dots and a select's suggestions arrow show the click cursor on the web, as the package's buttons
  do. In a desktop app they show the platform's arrow, as Flutter's own buttons do.
- The chips in a multi-select show the field's text cursor, since a click there goes to the field; their remove glyph
  keeps the click cursor.

## 0.1.0

First release: an independent Flutter implementation of Material 3 Expressive, ported from Jetpack Compose
`material3` 1.5.0-alpha29 and held to Compose's own renders. Not affiliated with or endorsed by Google.

- Material's names and Flutter's words. Components are named as Material names them (`ExpressiveButton`,
  `ExpressiveTextField`, `ExpressiveNavigationBar`, `ExpressiveSnackBar`, `ExpressiveLinearProgressIndicator`, ...)
  and take the parameters a Flutter developer expects: `onPressed`, `value`/`onChanged`, `selectedIndex`/
  `onDestinationSelected` over `destinations`, a button's `child`, a list tile's `onTap` and `tileColor`, `hintText`,
  `helperText`, `obscureText`, `title`/`subtitle`, `currentDate`. A part without its handler is disabled, as in
  Flutter, with no separate `enabled` flag; every interactive part takes `focusNode` and `autofocus`. Every public
  member has a dartdoc.
- `ExpressiveTheme` is the whole install, in the `builder:` of a `MaterialApp`, `CupertinoApp` or `WidgetsApp`, an
  `InheritedTheme`. `ExpressiveThemeData` has `of`, `copyWith`, `lerp`, diagnostics and a factory per preset;
  `AnimatedExpressiveTheme` springs from one theme to the next as Compose animates colour.
- Five presets baked from their seeds by material-color-utilities (baseline, slate, bloom, grove, ember), each light
  and dark at standard, medium and high contrast, and `ExpressiveThemeData.from(seed:)` for an app's own colour.
  Success and warning tones (`theme.status`), harmonised to each preset's seed, on `ExpressiveBanner` and
  `ExpressiveTag`.
- Component themes with Flutter's slots: `ExpressiveComponentThemeData` holds `backgroundColor`, `foregroundColor`,
  `outline`, `overlayColor`, `side`, `shape`, `padding`, `minimumSize`, `textStyle` and `iconSize`, each a
  `WidgetStateProperty`. A `shape` takes any `OutlinedBorder`, the shape library's `ExpressiveMaterialShapeBorder`
  among them, and morphs when it changes. The shape scale, `ExpressiveDensity` (Flutter's steps, adaptive by
  default), the motion scheme and the type families.
- The look in its own material: the thirty-five library shapes for avatars, pictures, indicators and image
  placeholders (an unloaded picture is two seeded library shapes on its tone, not a grey box); charts with
  round-capped 4 dp lines, shape points and a band on the extra-large corner; skeletons on the large corner in
  `secondaryContainer`; the loading indicator's seven shapes; wavy progress; the button group that widens the
  pressed button.
- `ui_core`'s shared inventory: 83 of its 89 rows live, each under the shared name (`Expressive<Stem>`), and
  `expressiveInventory` answers every row. The other six say what Material uses instead: a keyboard key, a command
  palette, a tree view, an action sheet, a hover card and a wheel picker are not Material components (a number
  wheel is `ExpressiveScrollField`, a word wheel the select, an action sheet's rows a bottom sheet's list).
- On `ui_core`'s behaviours, painted in Material's states: `ExpressiveToggleGroup`, `ExpressivePasswordField`,
  `ExpressiveInputGroup`, `ExpressiveFormField`, `ExpressiveMultiSelect`, `ExpressiveMenuBar`,
  `ExpressiveCalendar`, `ExpressiveColorPicker`, `ExpressiveDataTable`, `ExpressiveSheet` (the side sheet),
  `ExpressiveScrollArea` and `ExpressiveResizable`. The data table's state (`DesignTableController`,
  `DesignTableColumn`, ...) comes with the package's one import.
- Drawn whole from Expressive's parts where Material has none: `ExpressiveTimeline`, `ExpressiveDescriptionList`,
  `ExpressiveStatusView`, `ExpressiveLineChart`, `ExpressiveAreaChart`, `ExpressiveBarChart`, `ExpressivePieChart`,
  `ExpressiveSparkline` and `ExpressiveNavigationDrawer`.
- Accessibility: every control has a semantics role and name and takes focus and the keyboard; Material's focus
  ring, concentric with the part's corners (inside parts that sit flush); state layers in the part's own shape;
  every target at least 48 dp (Compose's `minimumInteractiveComponentSize`) with the face at its own size. A
  checkbox, radio or switch without a handler is disabled at full size, as in Flutter's own controls.
- Right to left, large text and other scripts: every part mirrors under a right-to-left `Directionality` (start and
  end, `EdgeInsetsGeometry`), lays out at 200% text, and draws Arabic, Hebrew, Chinese, Japanese, Devanagari and Thai
  in the platform's fallback fonts. Built-in words are English; dates and numbers are English-only in this release.
- Three libraries: `material_expressive_ui.dart` for an app's screens; `material_expressive_host.dart` for its frame
  (`ExpressivePage`, `ExpressiveSheetPage`, `ExpressiveFullScreenDialogPage`, `ExpressiveShellScaffold`, the
  preview frame and the inventory), on any `Navigator` with no router package; `material_expressive_parts.dart`,
  everything the components are drawn with, for a component you copy into your app. The parts library's generated
  token and behaviour classes keep Compose's names (`ButtonSmallTokens`, `AlertDialogBehavior`, ...); everything
  hand-written carries the `Expressive` prefix.
- The words a component says by itself, English built in: the shared ones from `ui_core`'s `DesignLocalizations`
  (translated once for every look by extending `DefaultDesignLocalizations`), the look's own in
  `ExpressiveLocalizations` (its delegate, or `ExpressiveLocalizationsScope` for a subtree); `firstDayOfWeek` starts
  the date pickers' and the calendar's weeks.
- `ExpressiveCombobox` says when nothing matches (`emptyBuilder` for your own words); `ExpressiveMenuNote` is that
  line, for any menu.
- An example app built on the package: an overview, a trip planner (home, a plan form, a shared list, a packing
  checkout and settings) and every exported widget live, its destinations in the navigation rail or the modal
  drawer. Customize re-themes every page.
- Roboto Flex and Jost (SIL OFL 1.1) and a Material Symbols Rounded subset (Apache-2.0) bundled.
