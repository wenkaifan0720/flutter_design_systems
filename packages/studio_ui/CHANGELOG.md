## 2.2.0

- **Drive the carousel from your own pager.** `StudioCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.1.2

- **A slider's cursor follows its state.** `StudioFader` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. Its cap showed the click cursor. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.1

- The tab strip reveals the selected legend when it scrolls and shortens long legends with an ellipsis.

## 2.1.0

- **2.1: every style slot, and presets with range.** Additive: untouched, every part draws exactly as in 2.0 (the
  published goldens move by nothing).
- **Every part reads every slot that applies.** Each part draws the `StudioStyle` slots it has a place for, from its
  `style:`, then its slot on the theme, then the look's own: fixed, least and most size, shape, radius and corners,
  side, depth and shadows, padding, text style, icon size, cursor and the tap target. A checkbox's, a radio's, a
  switch's, a knob's, a lamp's, a meter's, a chip's, a rating's and a fader's body take a fixed size; fields, list
  tiles, tabs, menu bars and tables their least and most sizes; dialogs, sheets, toasts, popovers and tooltips their
  widths. A slot that can't apply to a part is named in its `style` doc ("`x` doesn't apply: ..."), and each doc
  still ends with what it reads.
- **Inner lines follow the outline.** A style's shape or radius on a switch, a fader or a range fader draws its slot
  in that outline; the window, the cap and the lit run inside stay concentric with it.
- **The tap target is a floor.** `tapTargetSize` raises a part's reach and never takes it under 40: a 20-point
  checkbox keeps a 40 target. (2.0 let a square key's reach shrink to its face.)
- **States keep their signal under a plain side.** A plain `side` gives a rim its width and shape in every state; a
  checkbox, field, input group, select or date field in error keeps its danger rim on it. A colour the style gives
  the error state itself is drawn.
- **A dark rubber pad keeps an even face.** A rubber pad's crown catches the light as far as its face is light: the
  graphite main key by day (and any dark pad) no longer carries a white sheen across its upper half, only its crisp
  top edge. Light pads draw as before. (In 2.0.0 too, with `key: StudioKeyForm.rubberPad`.)
- **For parts of your own.** `StudioStyleFace` gains `rimLight`, `frameOn`, `reliefOn`, `heightOf` and `within`,
  the reads Studio's parts use; `studioShadowed` takes a `side`; `studioTapFloor` and `studioCornerRadii` are new.
- **Presets with range.** The example's presets differ in size as well as hardware: 20-point choice keys, small knobs
  and a slim switch on the Broadcast desk and the Field recorder; 28-point keys, 56-point knobs and a 60 x 32 switch
  on the Valve amp; 30-point keys and a 64 x 34 switch on the Lab bench; big 52-high rubber pads and small knurled
  knobs on the Synth; a big 68-point volume knob, 56 x 22 toggles and 18-point keys on the Hi-fi.
- **Make it yours** in the README shows sizes and shapes set for the whole app on the theme and for one part by its
  `style:`.

## 2.0.0

Studio goes to 2.0: what makes the look an app's own. From 2.0.0 a change that breaks an app comes only in a major
release.

- **Everything the look draws is a setting.** Nothing is held to a range any more: corners, an outline a style gives
  (a bevel, a notch, a star), strokes, depths and `textureStrength` are drawn as given (1.0 held a style's corners to
  a band by step, a key from 4 to 10 and never a pill). `StudioThemeData.shapeLimits` stays as a suggestion for an
  app that wants to stay near the look; the parts no longer hold to it.
- **Colours as given.** `StudioThemeData.from(indicator:, finish:)` and `StudioThemeData(colors:)` use the colours
  you give: no word, rim or lamp edge is walked lighter or darker to reach a contrast ratio. The roles 1.0 walked
  (`lampEdge`, `onLitKey`, `onReadoutMuted`, `readoutLit`, `readoutDim`, a destructive key's legend, a lit tag,
  the chosen day) are stored colours; Studio's own palettes store what 1.0 drew, so the defaults look the same.
- **Words are widgets.** A label, title, message or note takes a `Widget`: a `Text` is drawn in Studio's lettering
  (its own style merged over the part's), any other widget as given; the part's semantics read a `Text`'s words.
  Fields take `label`, `hint`, `helper` and `error` widgets beside their strings; `StudioTabBar.tabs` and
  `StudioStepProgress.steps` take widgets; `StudioTooltip` takes `content`; `StudioSelect`, `StudioCombobox`
  and `StudioTagInput` take an `optionBuilder`, and `StudioTree` and `StudioToggleBank` a `labelBuilder`, that return widgets.
- **A theme and a style for every part.** `StudioThemeData.components` (`StudioComponentThemes`) holds a theme for
  each of 83 parts, the 43 of 1.0 and 40 more (`progressBar`, `lamp`, `readout`, `legend`, `menu`, `table`,
  `tree`, `carousel` and the rest), with `copyWith`, `merge` and `lerp`; every part takes a `style:` of its own,
  the widget's winning over the theme's.
- **Signature options.** On the theme, each a value with `copyWith` and `lerp`: `panel` (`StudioPanelMaterial`:
  brushed, anodised, bead blasted, matte plastic, powder coat, wood cheeks), `display` (`StudioDisplayTech`: glass,
  LCD, VFD, LED segments, OLED, seven-segment figures), `knob` (`StudioKnobForm`: standard, smooth, knurled, fluted,
  chicken head, skirted, encoder), `key` (`StudioKeyForm`: cap, a rubber pad's soft dome, a membrane's printed frame,
  a mechanical cap's dished top on sloping sides), `legend`
  (`StudioLegendPrint`: printed, engraved, backlit) and `lamp` (`StudioLampForm`: round, square, bar, ring, jewel).
  Left unset, each draws as 1.0.
- **Presets as code.** `example/lib/presets/presets.dart` and the README's Make it yours give six presets (Broadcast
  desk, Valve amp, Synth, Lab bench, Hi-fi, Field recorder) for an app to copy, each a name, a description, a style
  that names no colour of its own and its own light and finish; `presetTheme` builds one in its own colours or wears
  its style in any other. Between them every option appears.
- **Every style slot of ui_core 2.0.** A part's `style:` and its theme reach `iconColor`, `borderRadius` (a `shape`
  wins over it, it over `corners`), `maximumSize` and `fixedSize` beside `minimumSize`, `alignment`,
  `mouseCursor`, `depth` (the relief as a multiple of the look's, 0 flat), `shadows` (drawn as given in place of the
  cast shadow), `tapTargetSize`, `motion` and the `backgroundBuilder` and `foregroundBuilder`; `StudioStyle.from`
  builds a style from plain values.
- **Glyphs, face, motion, tap areas and tokens on the theme.** `glyphs` (a `RawGlyphs` set: `StudioGlyphs.roles`
  with an app's roles over them; `StudioGlyph(RawGlyph.close)` draws one, and the parts draw theirs through it),
  `typeface` (any `RawTypeface`; Barlow is `StudioTypeface.barlow`, itself one, and the theme puts it in a
  `RawTypefaceScope`), `motion` (`StudioMotion`: the press, toggle, detent, move, lamp and overlay springs),
  `tapTargets` and `extensions` (an app's own `RawThemeExtension`s, read with `theme.extension<T>()`), each in
  `copyWith`, `lerp` and `==`. `StudioTextTheme.copyWith` swaps one style of the scale.
- **Every style says what it reads.** Each part's `style` ends its doc with the slots the part reads ("Reads only
  ..."), so an app knows which settings reach a part before it sets them.
- **An app's drawn glyph keeps its size.** A glyph an app draws with a builder (`RawGlyphs`) stands at the icon size
  in force, centred, where a part gives it a fixed cell (a chip's cross, a field's end): it was stretched to the cell,
  as an `Icon` never is.

### Moving from 1.x

1. Raise the constraint to `studio_ui: ^2.0.0`, and `ui_core: ^2.0.0` where the app names ui_core itself, and run
   `dart fix --apply`: it renames `StudioSwipeAction(destructive:)` to `isDestructiveAction:` (and the field), as
   ui_core's and Flutter's actions name it.
2. **Wrap words in `Text`.** dart fix cannot wrap an argument, so the analyzer lists each one ("The argument type
   'String' can't be assigned to the parameter type 'Widget'"): `label: 'Save'` becomes `label: const Text('Save')`,
   `StudioButton('Save', ...)` becomes `StudioButton(const Text('Save'), ...)`, and a list of words
   `tabs: ['Notes', 'Chapters']` becomes `tabs: const [Text('Notes'), Text('Chapters')]`. The parameters:
   `StudioMenuEntry` (`label`), `StudioMenuRow` (`label`), `StudioReadout` (`unit`), `StudioLegend` (`text`),
   `StudioFieldLabel` (`text`), `StudioFieldMessage` (`helper`, `error`), `StudioFloatingKey` (`label`),
   `StudioKeyRowItem` (`label`), `StudioSplitKey` (`label`), `StudioMenuItem` (`label`), `StudioLink` (`label`),
   `StudioAppShell` (`brand`), `StudioDestination` (`label`), `StudioLoadingState` (`label`), `StudioErrorState`
   (`title`, `message`, `retryLabel`), `StudioButton` (`label`), `StudioCheckRow` (`label`, `note`), `StudioSegment`
   (`label`), `StudioSwipeAction` (`label`), `StudioDisclosure` (`title`), `StudioTableColumn` (`label`),
   `StudioDescription` (`term`, `detail`), `StudioTimelineEntry` (`title`, `time`, `detail`), `StudioTag` (`label`),
   `StudioStatusView` (`title`, `message`, `actionLabel`), `StudioBanner` (`message`, `title`, `actionLabel`),
   `StudioSectionHeader` (`text`), `StudioListGroup` (`header`, `footer`), `StudioListTile` (`title`, `subtitle`,
   `trailingText`), `StudioMenuBarMenu` (`label`), `StudioAppBar` (`title`), `StudioTabBar` (`tabs`), `StudioDialog`
   (`title`), `StudioSheet` (`title`), `StudioChip` (`label`), `StudioSheetAction` (`label`), `StudioCrumb` (`label`),
   `StudioStepProgress` (`steps`).
3. **Tab glyphs go in the tab.** `StudioTabBar(icons:)` is gone: put each glyph beside its words,
   `Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon), SizedBox(width: 6), Text('Notes')])`.
4. **Part styles live in `components`.** `StudioThemeData`'s 43 `xxxStyle` fields and constructor parameters are
   gone: read `theme.components.button` for `theme.buttonStyle` (each name loses its `Style`; `switchStyle`
   becomes `components.switchTheme`), and give them as `StudioThemeData(components: StudioComponentThemes(button:
   ...))`. `copyWith(buttonStyle: ...)` keeps working.
5. **A readout's and a legend's style is a `StudioStyle`.** `StudioReadout(style:)` and `StudioLegend(style:)` took
   a `TextStyle`: give `StudioStyle(textStyle: WidgetStatePropertyAll(yourStyle))`, or `foreground` for the colour
   alone.
6. **The face is a `RawTypeface`.** `StudioTypeface(capHeightFactor:)` is `capHeight:` (dart fix renames it and the
   field); the theme's `typeface` takes any `RawTypeface`, and `StudioThemeData.capHeightFactor` is null where a
   face gives no cap height (`RawCapCenter` then finds it).
7. **Motion is on the theme.** `StudioMotion`'s static springs (`pressStiffness`, `throwStiffness`, `moveStiffness`,
   `lampStiffness`, `overlayStiffness`, `dampingRatio`, `detentStiffness`, `detentDampingRatio`) are gone: read
   the roles on the theme, `StudioTheme.of(context).motion.press` (a `RawSpringMotion` with `stiffness` and
   `dampingRatio`); the throw is `toggle`. `AnimatedStudioSurface(stiffness:)` is `motion:`, any `RawMotion`.
8. **Tap areas are on the theme.** The static `StudioTheme.tapTargets` is gone: `StudioThemeData(tapTargets:)` sets
   them; null keeps an enclosing `RawTapTargetScope`'s, else ui_core's (40 by 40 for a finger).
9. **Field words keep their names.** 0.3.0's dart fix data renamed the fields' `label`, `hint`, `helper` and
   `error` to the `...Text` strings; 2.0 takes those names back as widgets, so that data is gone. A caller still on
   0.2's names moves by hand: `label: 'Name'` becomes `labelText: 'Name'`, or `label: const Text('Name')`.
10. **Colours are yours to keep readable.** A finish that 1.0 walked into contrast now draws as given; run ui_core_test's
   `DesignContrastCheck` over a screen in it if you want to check the words on it.

## 1.0.0

- **Needs ui_core 1.0.1**, the first stable ui_core at the patch whose scroll area turns off the app's own bar (one
  scroll bar to a view, below), and ui_core_test 1.0.1 for an app's checks. From here studio_ui
  follows semantic versioning: a breaking change waits for 2.0.0. This release's own breaking changes are listed
  under Moving from 0.9.0.
- **`StudioApp`: an app on Studio alone**, built on Flutter's `WidgetsApp` as `CupertinoApp` is, with
  `StudioApp.router` for a router's config. It installs Studio's theme by day and by night (`theme`, `darkTheme`,
  `brightness`, `density`), the toasts and the metal under every page, Studio's page change for routes and named
  routes, `StudioScrollBehavior` (a thin scroll bar in the slot's colour on a desktop, the stretch on Android), the
  words every part says (ui_core's 30 languages, Studio's own and the text selection menu's) and right-to-left reading
  in the languages written so. An app needs no material_ui: the README, the example, the gallery and Roomtone import
  studio_ui alone. `MaterialApp`, `CupertinoApp` or `WidgetsApp` with `StudioHost` in their `builder:` keeps
  working.
- **`StudioPageRoute`** pushes a page in Studio's way from any navigator: the next panel slides in on its rails, with
  iOS's swipe back round it.
- **One finish, and the app's own.** The package wears Studio's anodised finish (`StudioThemeData.light()` and
  `.dark()`), and `StudioThemeData.from(indicator:, finish:)` builds an app's own, held to the look's contrast by day
  and by night. The five other palettes leave the package for the docs site, where each is a `from()` call to copy.
- **`StudioPaletteSwatch`** shows a palette in a settings choice: its lamp lit on a raised plate of its metal, edged
  in the groove so it stands apart on any panel by day and by night, 36 × 20 to sit after a radio's words (a
  `StudioRadioGroup`'s `secondaryOf`), a menu row or a segment, and silent to a screen reader beside the name.
- **Words.** Twelve more `StudioLocalizations` words: a stepper's keys, a combobox's and a data table's empty lines,
  a data table's page choice, a split view's grip, a date field's and a range field's hint, a file drop's key, the
  command palette's hint and empty line, and a pagination's name. Every word a part takes as a parameter is a
  `String?`: null says the localized word, so an app in another language passes nothing.
- **A part's shape held to its band.** A style's `shape` (a stadium, a circle, a radius) is held to the band of the
  part's own corner step, as its `corners` are: a stadium asked of a key gives its roundest milled corner, never a
  pill, and a radius under the band's floor rounds up to it.
- **Parts for a copied part.** `studio_parts.dart` exports the helpers the parts draw with, which stood under `src/`
  where a part copied out of the package couldn't reach them: the corners (`StudioCornerShape`, `StudioCornerClipper`,
  `studioRadiiOf`, `studioBandOf`, `studioOuterCorners`, `studioKeyCorners`, `studioCornerRect`, `studioShadowed`),
  the control light (`StudioControlLamp`, `studioControlLight`, `studioLitFocus`, `studioUnpowered`), the field
  (`StudioFieldFrame`, `StudioMessageReveal`, `StudioStepperGlyph`), `StudioFocusLight`, `StudioStrip`,
  `StudioGroupPane`, `StudioPageMeasure`, `StudioTypeAhead` and `studioKeepInView`, `studioLabelStride`,
  `studioCurved`, `studioBrushShader`, and the names of Studio's faces (`studioFontFamily`, `studioFontPackage`,
  `studioRegisteredFamily`, `studioCapHeightFactor`). A part copied out of the package now compiles on the public API
  alone.
- **Tree rows at every depth**, checked by a test: a child row is as tall as a top row and padded as one, its slot
  (hover, focus, choice) starts after its step, 7.5 px clear of the engraved line, which now stands under the parent's
  wedge, and its words start 24 px further in, by day and by night, in either direction, at 200% text. A node's
  chevron turns before it mirrors: open, it points down in either reading direction (right to left, it pointed up);
  closed, toward the reading. A test reads every turning chevron (tree, disclosure, split key) from the pixels.
- **A long dialog scrolls**: `StudioDialog` is never taller than the window; its content scrolls between the title
  and the keys, which stay in view.
- **Motion.** A toast stays at least 4 s, one with an action at least 10 s (a shorter `duration` is lengthened;
  null keeps it until dismissed). The springs under a hover, a chosen row, a toggle's throw and a tab's lit bar
  settle (within 1%) in about 148 ms, a key's press in 142 ms, none overshooting: `StudioMotion.throwStiffness`,
  `moveStiffness` and `lampStiffness` are 2000.
- **An app's own glyphs and cells.** `StudioTabBar(icons:)` puts a glyph before each tab's name, inked as its
  legend; `StudioDataTable(cellBuilder:)` sets a widget of the app's own (a lamp, a tag) in a cell in place of its
  words.
- **One scroll bar to a view**, checked by a test on ui_core 1.0.1 under `StudioApp` and under `MaterialApp` with
  `StudioHost`: a scroll area wears its own slot and cap, and every other scroll view (an app's list, a menu, a
  select's and a combobox's options, the sheets, a long dialog, the table, the tree, the command palette) the app's
  scroll bar, Studio's thin slot under `StudioApp`.
- **Choice semantics**, checked by a test: a segmented button, a single-choice toggle bank and a radio group mark the
  chosen option checked in a mutually exclusive group, and a multi-choice toggle bank and the choice chips mark each
  option selected or not, as ui_core's `RawSegmentedButton` does.
- **Focus for the keyboard only**, checked by a test: a key a mouse opened a dialog from, and a list row a mouse
  dragged open, stay unlit until a key is pressed. The time drum's rim reads ui_core's keyboard-only focus alone.
- **Docs.** The README installs `studio_ui` alone and starts on `StudioApp` (with a note for a project from Flutter
  3.50's template), "Palettes" is "Colour" (the default, an app's own with `from()`, checking it with ui_core_test,
  the swatch), and the table lists `StudioApp`, `StudioPageRoute`, `StudioScrollBehavior` and
  `StudioPaletteSwatch`. The pub topic `skeuomorphism` takes `audio`'s place.

### Moving from 0.9.0

1. Raise the constraints to `studio_ui: ^1.0.0` (and `ui_core_test: ^1.0.1` if the app's tests use it) and run
   `dart fix --apply`. It imports `package:studio_ui/studio_parts.dart` where a file uses a part the main library no
   longer exports: `StudioListBezel`, `StudioMenuEntry`, `StudioMenuList`, `StudioMenuRow`, `StudioFacePainter`, `paintStudioFace`, `paintStudioFocusLight`, `StudioFieldLabel`, `StudioFieldMessage` (a list's bezel and rows, the face's painters, a
   field's label and message line, for a part of an app's own).
2. **Palettes.** `StudioThemeData.palettes`, `StudioThemeData.preset(id, brightness)` and `StudioHost(palette:)` are
   gone. Studio's own (`anodised`) is `StudioThemeData.light()` and `.dark()`, and the default. For another, build its
   two themes with `StudioThemeData.from` and give them to `StudioApp` or `StudioHost` as `theme:` and `darkTheme:`;
   the docs site has the five as code (cobalt is `StudioThemeData.from(indicator: Color(0xFF4DA3FF), finish:
   Color(0xFF2C5A8C), brightness: brightness)`; teal `0xFF2CD4C0` on `0xFF7FA8AC`, moss `0xFF7BD34F` on `0xFF5C6B45`,
   violet `0xFFB38CFF` on `0xFF5B4570`, graphite `0xFFDFE3E8` on `0xFF8E8E8E`). Moss built so is the unlifted olive by
   day. A settings choice keeps its list as `RawNamedPalette`s of the app's own and draws each with
   `StudioPaletteSwatch`.
3. **The shell.** `StudioAppShell` and `StudioAppShell.branches` take `destinations:`, a list of
   `StudioDestination`s (`StudioDestination(icon: Icon(LucideIcons.house), label: 'Home')`), in place of `tabs:`;
   `StudioTab`, `StudioPreview`, `StudioPresentation` and `StudioInput` were drip's own glue and are gone.
   `StudioShellAction.icon` is a `Widget`: wrap an `IconData` in `Icon(...)`.
4. **Fonts.** `studioFontPackage`, `studioFontFamily`, `studioRegisteredFamily` and `studioCapHeightFactor` come
   from `studio_parts.dart` (`dart fix` imports it), for a part of an app's own set in Studio's faces;
   `studioLoadFonts()` stays in the main library, and an app's text reads the theme's `typeface`.
5. **Words.** A word parameter typed `String` is `String?` now: code that read one back as `String` reads
   `?? ''`, and code that passed English to match the default may pass nothing.
6. **On MaterialApp.** Nothing changes for an app that keeps `MaterialApp` with `StudioHost` in its `builder:`; to
   drop material_ui, swap it for `StudioApp` (`theme`, `darkTheme` and `brightness` move from the host to the app,
   and `MaterialPageRoute` becomes `StudioPageRoute`).

## 0.9.0

- Needs ui_core 0.9.0, the API ui_core keeps for 1.0. studio_ui's libraries pass ui_core's on, so its renames reach an app through them: see Moving from 0.8.0.
- **The main library carries Flutter's widgets.** `package:studio_ui/studio_ui.dart` exports `package:flutter/widgets.dart`, as material_ui and cupertino_ui do: one import draws an app, and an import of the widgets beside it is unnecessary.
- **`studio_host.dart` and `studio_parts.dart` follow semantic versioning** with the main library, as ui_core 0.9.0's `host.dart` and `inventory.dart` do: a patch or a minor no longer moves a name in them.

### Moving from 0.8.0

1. Raise the constraint to `studio_ui: ^0.9.0` and run `dart fix --apply`. In a file that imports `studio_ui.dart`, `studio_host.dart` or `studio_parts.dart` it makes ui_core 0.9.0's renames: `RadioGroupKeyboardFix` is `RawRadioGroupTraversal`, `RawTooltipFocusFix` is `RawTooltipFocusTrigger`, `TapTargetPadding` is `RawTapTargetPadding`, `RoutePresentation` and `RoutePresentationScope` are `RawRoutePresentation` and `RawRoutePresentationScope`, `RawForm(onSubmit:)` is `onSubmitted` and `RawFocusShown.focused` is `onFocusChange`. `StudioForm` keeps its `onSubmit`.
2. By hand, where `dart analyze` points: the builder edits and the others ui_core's CHANGELOG lists under "Moving from 0.8" (a split button's `buttonBuilder` and a scroll area's `frameBuilder` take details and states, `setExpanded`, `RawChartTable`'s `xHeader`, `DisplayFormat`, `RawCalendarController.hovered` and `RawOtpField(semanticLabel: null)`).
3. Remove an `import 'package:flutter/widgets.dart';` that stands beside `studio_ui.dart`, and a `material_ui.dart` import in a file that uses nothing of Material's own: the analyzer calls them unnecessary now.

## 0.8.0

- Requires ui_core 0.8.8: a press on a `StudioRangeFader`'s track takes the keyboard's focus on the cap it moves, so the arrows after it move that cap (they moved the control focused before it); a sheet covers a page's foot and stands on the navigation bar only; a date field's calendar on a desk opens below the field where it fits; a toast without an action leaves after its time under a screen reader.
- **Dates can be cleared**: `StudioDatePicker.onChanged` is a `ValueChanged<DateTime?>` and `StudioDateRangePicker.onChanged` a `ValueChanged<StudioDateRange?>`. While the field holds a value, a Clear key under its calendar (ui_core's word, in the app's language) empties it: `onChanged` gets null and the calendar closes. A day or a span the form must have sets `clearable: false`. Migration: a callback that stored the value in a non-null variable either takes `null` (make the variable nullable) or passes `clearable: false` and reads `value!`; a function typed `(DateTime d)` becomes `(DateTime? d)`.
- Removed `StudioRadii` (deprecated in 0.7.0): read the theme's corner, `StudioTheme.of(context).radiusKey` and its siblings, which follow `shapeScheme`.
- **Focus on a press**: a `StudioFader` and a `StudioKnob` take the keyboard's focus when a pointer goes down on them, as Material's slider does, so the arrows move the one just touched (they moved the control focused before it, a palette's radios); the ring still waits for a key.
- **Popups named for their purpose**: a date field's and a range field's calendar is named "Select date" in the app's language (ui_core's `datePickerHelpText`), and a select's list leaves its name to its options, so a screen reader hears the field's label once ("Started", not "Started Started").
- **Swipe rows in a list group**: a `StudioSwipeRow` in a `StudioListGroup` is the group's row: at rest the group is one pane of glass with its rules, as with plain rows (each row was a plate of its own); dragged, the row slides over the glass and its key stands in the metal it leaves, inside the pane's round outline. The group clips its rows at its inner wall.
- **Switches keep their size**: a `StudioSwitch` in a form's column (in a `StudioFormField`, which names it) stands 52 × 28 at the line's start, and only the switch turns it; it stretched across the line. A widget test that taps `find.byType(StudioSwitch)` in a stretched column now taps the room beside it: tap the switch's `CustomPaint`.
- **Glyphs on the first frame**: `studioLoadFonts()` loads Lucide, the glyphs every part draws, with Barlow and the Arabic chart face; on the web the glyphs drew as boxes until it arrived.
- **The host** takes `density:`, the density of both brightnesses at every window width: `StudioHost(palette: palette, density: StudioDensity.compact, child: child!)`.
- **Docs**: the class pages open with the plain term (a button, a slider, a status dot, the navigation shell); the README notes that a new project already lists material_ui, shows a list with swipe rows, a labelled switch in the form, clearing a form after a save and when a field checks itself (`autovalidateMode`), how to move to another place or start a place fresh after an act, how to show a glyph that is on (the indicator's light), and registers every localizations delegate (no `flutter_localizations` dependency on material_ui); the example registers them too. `StudioTextFormField`'s doc says what `reset()` does with a controller. The gallery's corners tile and the README's snippet keep a shape the same side to side (the top pair one step, the bottom pair another).

## 0.7.0

- Requires ui_core 0.8.5.
- **Corners on the theme**: `StudioThemeData.shapeScheme` (ui_core's `RawShapeScheme`) holds Studio's milled radii, 3, 5, 6, 10 and 12 by default, so nothing moves at rest. It is held to `StudioThemeData.shapeLimits`: round only, a key from 4 to 10, each other step in its band, no stroke and no depth. Every part takes its corner from it, read as `radiusCap`, `radiusSmall`, `radiusKey`, `radiusDisplay`, `radiusPanel` and `radiusBank` (a bank of keys, concentric with them). A change eases across with the theme, at once under Reduce Motion; `copyWith`, `lerp`, `==` and `hashCode` see it.
- **A part's own corners**: a style's `corners` (ui_core's `RawCorners`) name a step per corner, start and end as the part reads, so they turn right to left: cut two diagonal corners, or round the top start alone. Studio holds each to its steps, extra small to extra large (a milled corner is never sharp, a key never a pill), and says so once in debug; a style's `shape` wins as given. A key row, a toggle bank, a segmented button and a split key take them on their outer corners only: the keys at the ends follow, concentric, and the joins stay. A sheet takes its top corners. The shadows of a dialog, a popover, a tooltip, a toast and a command palette, a sheet's clip and a file drop's dashed edge follow them. A press that changes a part's corners eases them.
- `StudioFace.corners` and `StudioFace.borderRadius` carry a face's own corners (`borderRadius` wins, as a shape does), and `StudioFace.resolveCorners(theme)` holds and draws them; `StudioFacePainter.textDirection` and `paintStudioFace(textDirection:)` lay them as the part reads.
- `StudioSkeleton.radius` is nullable: null is the theme's `radiusSmall`. A tag's plate, a meter's window and a progress bar's window follow the theme's `radiusCap`; they stood at 4, 3 and 4 whatever the theme.
- Deprecated `StudioRadii.cap`, `.small`, `.key`, `.display`, `.bank` and `.panel`: read the theme's corner (`StudioTheme.of(context).radiusKey`), which follows `shapeScheme`. They go in 0.8.0.

## 0.6.0

- Requires ui_core 0.8.3. `StudioAppShell.branches` and `StudioScaffold.branches` give each place a navigator of its own, on ui_core's `RawAdaptiveShell.branches`: a page pushed on a place keeps the rail or the side panel beside it, the phone's key bank steps away for it, back pops the place before it leaves it, and choosing the place again returns to its first page. The act stands over each place's first page.
- `StudioThemeData.palettes` lists the six palettes as ui_core's `RawNamedPalette`s (each its label, and its lamp and its metal as swatches for a picker); `StudioThemeData.presets` goes: read each palette's `id`. `StudioHost(palette:)` builds a palette's theme by day and by night, and the host moves to a new palette or brightness smoothly, the chassis too (at once under Reduce Motion).
- **Forms**: `StudioTextFormField` is a text field in a `StudioForm`, as `TextFormField` in a `Form` (`validator`, `onSaved`, `autovalidateMode`; a failed `StudioForm.submit` shows every error and focuses the first field that is wrong), on ui_core's `RawForm`. In a column every field takes the column's width.
- **Dates**: a date field and a date range field show a day as the day, its month short and the year ("Nov 3, 2026"), ui_core's medium date, in place of the full date with its weekday.
- Removed: `studioContrast` (deprecated in 0.5.0); `dart fix` writes ui_core's `RawPalette.contrastRatio`.
- `StudioShellAction` is Studio's own class, no longer a `ShellAction`; `StudioAppShell.action` and `StudioPreview.action` take it.
- **Pages**: `StudioScreen.maxWidth` (1200 by default) holds the bar's title and actions, the body and the footer's act to one centred column on a wide window, so a form's Save stands under its fields.
- **Rows**: a `StudioTag` at a row's end is read with the row's name; any other part there (a menu key) keeps its own node beside the row's. The end part takes its own width, up to two thirds of the line, and a long tag ellipsizes.
- **Tags**: a plain tag is unlit, its words neutral on the display's glass; a lit tag's words take the palette's lit legend on the readout's backlit glass, its lamp on. Each reads at 4.5:1 on its glass, and plain and lit stand apart by day as by night.
- **Destructive keys**: a destructive main key's cap is the graphite warmed by the danger light, apart from the main key and from the key beside it in both rooms, its legend reading at 4.5:1 (it read 3.7:1 by night); an ordinary destructive key's red legend reads at 4.5:1 on its cap.
- **Text size**: a row's leading glyph and an avatar under 40 px grow with the reader's text, up to 40; a tag's lamp stays 6 px.
- `StudioRadioGroup(secondaryOf:)` shows a widget after a choice's words, as `RadioListTile.secondary` does (a palette's swatches); a screen reader hears the words alone.
- The rail shows the app's whole name at its head, set smaller to fit, not its first letter.
- `LucideIcons` comes with `package:studio_ui/studio_ui.dart`, so an app's own glyphs match Studio's.
- The example is Takes, one app to copy (`example/lib/main.dart`): the host by day, by night or as the platform is, the shell with three places, a list with a pushed page, a form with a date, a dialog answered and settings with the six palettes, each with its colours beside its name. The gallery is `example/lib/gallery.dart`, and the example depends on pub.dev packages alone. The README builds an app from it, and every Dart block in it compiles after its install line.
- **Messages under fields**: a field's error or help line grows open as it fades in, and fades before it folds away, so the fields under it move rather than jump; under Reduce Motion it is there at once.
- **Rows**: a row's title eases to its hover and focus ink with the row's face; it switched in one frame. A latched icon key's glyph lights with the key, as its face does.
- **Focus after a mouse**: `StudioFader` and `StudioKnob` show their focus as ui_core's parts do (`RawFocusShown` on the focus itself): a Tab after a mouse that came before any other input (a trackpad on an iPad, a mouse on Android) lights it; it stayed unlit.

## 0.5.1

- By day the `moss` preset's metal stands two tones lighter, a pale anodised olive: at the silver's own tones the olive read as khaki. Every word reads at least as well as before (the lit legend and the focus ring stay at their 4.5:1 and 3:1), a key's top stays under white, and moss by night, the other presets and `StudioThemeData.from` are unchanged.
- The example's Home on a desk fills the screen as a rack does: the episode in progress on the whole player (readouts, scrubber, transport and speed) beside the latest episodes, then the drafts beside the shows the listener follows. It ended at 60% of a 1440 × 900 window.
- The example's Overview sets its pitch's name over the card, as the player's name stands over the player, so on a desk the two start on one line. The recorder's Mark and Discard keys stand one width, so the record key keeps the display's centre.

## 0.5.0

- Requires ui_core 0.7.2. Tap targets follow ui_core's tap floor, `RawTapTargets.of(context).floorOn()`: 40 × 40 at a finger, 24 × 24 at a pointer (Studio held 44 of its own). A sheet's drag handle, a reorderable row's grip and a range fader's caps read the floor; a tag's plate stands as tall as its field's line at a finger.
- A tag input's tags and `StudioBreadcrumb`'s crumbs space themselves with ui_core's `RawChipGroup`, so neighbouring targets meet rather than overlap.
- Five new presets, `cobalt`, `teal`, `moss`, `violet` and `graphite` (neutral steel under a cool white light, the one with no hue), join `anodised`, each by day and by night: `StudioThemeData.preset(id, brightness)`, listed in `StudioThemeData.presets`. The example's Foundations page shows all six.
- `StudioThemeData.from` derives its colours with ui_core's `RawPalette`: the legends, the lit legends, the glass's words and the focus ring meet contrast on the metal, the keys and the glass for any indicator and finish; a finish tints the metal (chroma 7 at most) and, fainter, the display glass, a dark finish keeps its night metal charcoal, and by day the readout glass keeps its brightness under a dark light. An indicator neither light nor dark words read on no longer asserts.
- By day the muted legends (`legendMuted`, `onDisplayMuted`), the lit legends (`litLegend`) and `dangerLegend` are a shade darker, to 4.5:1 on every metal; a time drum's unchosen figures read on lit glass.
- In a preset or a `StudioThemeData.from` theme, the words on the lit readout glass and the unlit lamps take the indicator's hue; they stayed the anodised amber-brown. A white or grey indicator keeps the set hue-free: ice glass under near-black figures by day, its own white on the dark glass by night. By day such a light can't be seen on the silver, so what is on shows in graphite ink (a lamp, a tab's bar, a latched key); the white shows where it lights through the dark, in a switch's or a fader's slot and on the graphite main keys, through the new `StudioColors.lightInDark`.
- A calendar's chosen day prints its figure at 4.5:1 on its lit slot under any light; under a dark light it printed white on the slot's mid tone.
- A navigation bar's keys grow with the text, so at twice the size a legend keeps clear of its key's foot.
- `StudioColors.copyWith` takes every colour.
- Removed `StudioMetrics.focusGap`, deprecated since 0.1.2: focus lights the face's own edge, with no gap.
- Deprecated `studioContrast`: use ui_core's `RawPalette.contrastRatio`, the same ratio. It goes in 0.6.0.

## 0.4.1

- A toast stands above `StudioScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons. It stood over the page's one action.

## 0.4.0

- Requires ui_core 0.6.0, whose parts that still began with `Design` take `Raw` names (`DesignStyleOf` is `RawStyleOf`, `DesignDialogRoute` is `RawModalDialogRoute`). Studio's code and docs say the new names. The old names stay through ui_core 0.6 as deprecated aliases, and `dart fix --apply` moves an app's code.

## 0.3.0

- Needs ui_core 0.5.1.
- Under a toaster, a heading and the text after it are read as two nodes again, the heading as a header; ui_core
  0.5.0's keyboard shortcuts over the whole app merged them into one.
- While a page covers a screen's navigation bar, a toast stands over the screen's foot, and over the bar again
  as the page goes.
- A field's words take Flutter's names: `label`, `hint`, `helper` and `error` are `labelText`, `hintText`,
  `helperText` and `errorText` on `StudioTextField`, `StudioPasswordField`, `StudioInputGroup`,
  `StudioCodeField`, `StudioFormField`, `StudioCombobox`, `StudioTagInput`, `StudioDatePicker`,
  `StudioDateRangePicker`, `StudioSelect`, `StudioInput`, `StudioSearchField` and `StudioFileDrop`.
  `dart fix --apply` moves your code.
- More of Flutter's names, each moved by `dart fix --apply`: `StudioInput.obscure` is `obscureText`;
  `StudioHost`'s and `StudioPreview`'s `light` and `dark` are `theme` and `darkTheme`, as `MaterialApp`'s;
  `StudioPreview.activeIndex` is `selectedIndex`; `StudioStepProgress.current` is `currentStep`, as
  `Stepper`'s.
- A field's label, help and error are ui_core's `DesignField` (`RawInputDecorator`): a screen reader hears them on
  the field's control, and an error where the platform makes no announcements. An `errorText` of `''` marks the
  field invalid with no words under it, as `InputDecoration`'s does.
- `StudioDialog` lays its keys out with ui_core's `RawActionBar`: in one row while they fit, else stacked in one
  column of one width, the main key on top.
- `StudioCombobox` and `StudioTagInput` say on their input whether their list is expanded.
- `StudioSelect` opens with the focus on its chosen option (none chosen: its first), and `StudioDatePicker` on its
  chosen day, from the first frame.
- `StudioDatePicker` and `StudioDateRangePicker` ask for their whole month (`RawPopoverFit.whole`).
- At twice the text on a phone a `StudioSectionHeader`'s legend wraps within its line, leaving its groove a
  stub, rather than run past the line's end. `StudioLegend.maxLines` (one by default; null wraps) sets it.

## 0.2.1

- Needs ui_core 0.4.1.
- A field on a route of a navigator in `StudioScaffold`'s body keeps its focus on the web when a list opens over it;
  on a phone a combobox took a second tap.
- By night, glass set into the metal (a display's pane, a field's window) reflects the room under its top lip and
  lights the wall inside its lower lip, so it reads as recessed.
- A disabled key, lit key, icon or transport key, checkbox, radio, segment, stepper key or chip sits flush with the
  panel: its lift and shadow fade with its legend.
- An open list (`StudioSelect`, `StudioCombobox`, a menu, `StudioCommandPalette`, a date picker's calendar) stands
  in a 2 px metal rim; `StudioListBezel` takes 2 px more on each side for it. By night the rim is the caps' lit
  aluminium, at least 3:1 from the glass inside and under it, so a list over a field reads as a plate above it. A
  combobox's or tag input's list stands as clear of its field as a select's, above or below it; it hung flush.
- `StudioCombobox` opened by a pointer marks its value as `StudioSelect` does, and lights a row only after a key or
  a pointer move.
- A calendar's today keeps its lamp lit when it is also the chosen day; it went out.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47. `studio_ui` re-exports ui_core, whose types now take `Raw` names (`DesignPressable` is `RawButton`). The old names stay through ui_core 0.4 as deprecated typedefs, and `dart fix --apply` renames them.
- `StudioRadioGroup` and `StudioSegmentedButton` are Flutter's `RadioGroup`, each radio a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside. They answer Tab, the arrows, Home and End as before. A radio shows its focus as Flutter's `Radio` does.
- `StudioTooltip` is Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`. It fades on Flutter's tooltip timing, and each tooltip along a row of keys waits its half second.
- The record key reads as a button, selected while it records, as `IconButton(isSelected:)` does. It read as a switch.

## 0.1.5

- Keyboard focus and hover brighten existing lamps, fader marks and tab indicators. Text fields and displays light their inner lip. A menu command lights its legend on focus and depresses while held.
- A focused part whose lamp is already lit shows focus on its edge, since a brighter lamp would barely show: by day a latched key, checked checkbox, chosen radio or selected navigation item brightens its amber rim to full strength, and by day and night a chosen radio, an on switch's cap, a lit key, a playing or recording transport key and a destructive key (its red legend already lit) light their rim the same way. A focused chip lights its rim too, selected or not, and leaves its lamp to show only whether it is selected.
- Stands on ui_core 0.3.4 and uses ui_core_test 0.1.4 for qualification. `StudioRadioGroup` is built on ui_core's `DesignRadioGroup`, over Flutter's `RadioGroup`. Tab enters at the checked option, or at the first option that can be chosen when the checked one is turned off or nothing is chosen. A turned-off option that is chosen still reads as checked. The arrows, Home and End choose as before.
- `StudioSegmentedButton` reads as a group of radios, the latched key checked. Tab reaches the bank once, at its latched key, where each key was a Tab stop before. The arrows latch the next or the previous key and wrap at the ends; Home and End still latch the first and the last.
- A selectable `StudioDataTable` row reads as a checkbox, checked when selected, from ui_core 0.3.4's `DesignDataTable`. It read as a button as well.

## 0.1.4

- Bar, line and area charts draw Arabic day names and axis digits with the bundled Noto Sans Arabic face. The charts measure labels in the reader’s locale and repaint when additional script fonts arrive.
- Requires ui_core 0.3.3 and uses ui_core_test 0.1.3 for qualification.

## 0.1.3

- A time drum reads hours then minutes, left to right, in a right-to-left language too, as a clock does and Material's time picker keeps it: in Arabic the hours stood on the right of the minutes before. Tab reaches the hours first and the arrows follow what is on screen.
- A screen reader names a time drum's drums in the reader's language, from ui_core's words: "Stunde" and "Minute" in German, "ساعة" and "دقيقة" in Arabic, after the picker's own name when it has one. They said "hours" and "minutes" in English in every language before, and an unnamed picker called itself "Time".
- `StudioRadioGroup`: radios and their words, one choice, the whole row a radio's target. Tab reaches the group once, at its choice, and the next Tab leaves it; the arrows choose the next or the previous and wrap (mirrored right to left in a row), Home and End its ends, as Flutter's `RadioGroup` does. A screen reader hears a radio group of radios, in a `StudioFormField` too, whose label names the group while each radio keeps its own node. The gallery's radios are one.
- A radio, a checkbox and a check row read as Flutter's do: a checkable (in a mutually exclusive group, for a radio), not a button as well.
- A `StudioListTile`'s `trailingText` takes its own width, up to under half the row, and the title the rest: before, the value's slot took half the row's room however short it was, so a title wrapped early beside a date. A long value still ends in an ellipsis.
- A chart's scale steps by round figures, on ui_core's scale (1, 2 or 5 times a power of ten, the top rounded up): a five-hour week reads 0, 1, 2, 3, 4, 5, where it read 0, 1.3, 2.5, 3.8, 5 (always four steps to a rounded top).
- A chart's labels thin evenly when they crowd: every other one, or every third..., by their own widths, no two closer than a word's space (a week at 200% keeps Mon, Wed, Fri, Sun, where it kept Mon, Wed, Fri and Sat with Fri and Sat touching). The scale's figures thin the same way, from 0 up. Where there is room for only two, they are the first and the last: Mon and Sun, and the scale's 0 and its top.
- A `StudioFormField` left to choose (`mergeSemantics` null) reads its child by what it brings to the semantics tree, on ui_core 0.3.2's `DesignField`, where it went by the child's type: one control is one node named by the label, and any group keeps each control's own node and tap. A group that names itself, a segmented button named as its field, is read once, where it read the field's label twice.

## 0.1.2

- A stepper's keys stand as tall as its readout at every text size (44 px keys beside a 48 px readout at 200% before), both growing with the figures, and the readout keeps the row's height in a taller box instead of stretching to fill it.
- Every part shows keyboard focus as lit studio gear does: its own edge lights amber, 3 px hugging its outline with no gap, and a soft amber glow spills round it, in place of a ring drawn apart from it. Keys in a bank (a selector, a toolbar, the key bank) light just inside their own edge; a tab lights round its words; the graphite key's light is deepened by day to read over its shadow. `StudioMetrics.focusWidth` is the lit edge's width (3); `focusGap` is deprecated. `paintStudioFocusLight` paints the same light for a part that paints its own face. A text field's window lights the same edge while it has the typing, however it got it, as well as its rim.
- A date field's calendar matches its field's width up to a month's comfortable width (seven days at a key's widest slot, about 390 px); under a wider field it keeps that width from the field's leading edge.
- A select and a combobox show one indicator at their end: Studio's pair of wedges, up and down.
- A select grows with the reader's text size, as a text field does, so its words are never cut at 200%.
- On a wide screen the app's name at the head of the side panel sits on the line of the page title beside it, in a band as tall as the app bar, and the panel's keys start under that band.
- By day a readout is pale glass lit amber from behind, as a backlit LCD is, under dark figures; by night it stays dark glass under glowing figures. `StudioColors.litReadout`, `readoutLit`, `readoutDim` and `readoutGlow` give a custom readout the same light. A brand's figures are kept at 4.5:1 on the glass in both rooms, and its dim trace at 3:1.
- A dialog's actions stand in one row while their labels fit. When they do not, they stack full width at one height, the main action first and a quiet Cancel last, instead of falling into uneven rows at the trailing edge.
- The figures a part sets itself are in the reader's digits and separators (Arabic-Indic in Arabic; a chart's scale reads 1,500 in English), as a calendar's heading is: a calendar's days, a time drum's hours and minutes, a stepper's count, a badge's count, a pager's figures, a file's upload percentage, and a chart's scale and ring total. A stepper's `format` still sets its own words.
- `StudioCheckRow`: a checkbox and its words as one target and one spoken control, with an optional note under the words.
- A form field holding a group of controls (a row, column or wrap of them, a segmented choice, a stepper, a toggle bank, a range fader, a tag input, a time picker's drums) keeps each control's own node and tap, and its label names the group. Before, with semantics on (a screen reader, or a browser that turned them on), a tap on any of them went to the first. `StudioFormField.mergeSemantics` is now null by default and decides by the child; true and false still force it.

## 0.1.1

- Recorder transport and confirmation buttons show the entire destructive action at large text sizes.
- Segmented filters and zoom keys follow the system text size. File-tree rows and date fields grow to show long labels and dates, including the year.
- Count badges reserve space for their digits and surrounding icons. Disabled buttons have stronger daylight contrast.
- Line, bar and area chart axes follow the system text size and skip tick labels that would overlap. The fader light follows the inner curve of its slot.
- Tag chips and banner actions sit evenly inside their curved frames. Selected navigation and filter keys keep an even inset as their legends depress. Use `AnimatedStudioSurface.inBank` for a custom key mounted in a recess.
- Date and date-range fields respond to hover and press. Their calendar opens on the side with room for a whole month and scrolls when neither side has enough, so large text never cuts off its last week.
- A date field's calendar is as wide as the field and lines up with both its edges; under a field narrower than a month it keeps a month's width from the field's leading edge. It sits in one frame, and its days keep a key's proportions when the month spreads wide.
- The chosen day, and a range's first and last days, are lit in their slot: by day a pale amber slot under a dark figure, by night an amber figure in dark glass. Days inside a range keep a legible figure by day.
- A focused checkbox, date field or calendar day lights its own edge in amber with a soft glow, in place of a ring drawn around it.
- Roomtone's overview uses a smooth surface behind its introduction.
- Roomtone exports its full-length reference take as MP3 or stereo WAV, with the selected bitrate and optional chapter markers. Share copies a link that opens the episode.
- Roomtone's player advances at the selected speed. Selecting a chapter seeks to its start, and each episode has its own chapters. Scheduled episodes show their date and time. Signing out hides the listener’s account, drafts and library.
- The example gallery keeps the punctuation of its English descriptions in right-to-left layouts.

## 0.1.0

- First release. The theme (a bright room and low light, three densities, a brand factory for the indicator and the
  finish), the material (`StudioSurface` and its three depths under one light from the top, the cached brushed grain,
  `StudioLamp`, `StudioReadout`, `StudioGroove`, `StudioLegend`) and the everyday parts: `StudioButton` (plain, `.lit`
  and `.text`), `StudioIconButton`, `StudioTransportKey`, `StudioTextField`, `StudioSelect`, `StudioCheckbox`,
  `StudioRadio`, `StudioSwitch`, `StudioSegmentedButton`, `StudioFader`, `StudioKnob`, `StudioMeter`, `StudioListGroup`,
  `StudioListTile`, `StudioSectionHeader`, `StudioPanel`, `StudioDisplay`, `StudioAppBar`, `StudioTabBar`,
  `StudioNavigationBar`, `StudioNavigationRail`, `StudioSideNavigation`, `StudioScaffold`, `StudioDialog`,
  `showStudioBottomSheet` and `StudioToaster`.
- The app frame: `StudioHost` (the theme, the toaster and the chassis above the navigator), `StudioScreen` (a page's
  brushed panel, margins, column, bar, footer and keyboard), `StudioPage` and `StudioSheetPage`, `StudioAppShell` with
  `StudioTab`s and a `StudioShellAction` (the graphite floating key), `StudioLoadingState`, `StudioErrorState`,
  `StudioInput` and `StudioPreview`. `StudioAppBar.autoLeading` gives a pushed page its back key and a sheet its close.
- `studioPageTransitions`: Studio's page change for an app's own `ThemeData`, iOS's swipe back kept round it.
- Buttons take their words first, as Flutter's text does: `StudioButton('Publish', onPressed: publish)`.
- Tokens beside `StudioSpacing`: `StudioIconSizes` (glyph sizes), `StudioMetrics.tablet` and `.desk` (where a phone's
  key bank turns a rail, and a rail the side panel), and `StudioMetrics.lip`, `.lampDrop` and `.smallAvatar` (the
  optical values, each with why).
- Every control a finger reaches is at least 44 by 44 under it (a day in the calendar, a tree's row, a menu bar's
  titles, a tag's cross), as `DesignTapTargets` declares. `StudioFormField(mergeSemantics: false)` names a group (a
  segmented choice, radios) instead of joining one control.
- Counts are plurals: `StudioLocalizations` (with `DefaultStudioLocalizations`, English, and its `delegate`) words a
  table's rows ("1 row", "2 rows"); its chosen rows use ui_core's `selectedRowCountTitle`, and a rating's value its
  `positionLabel`. An app in another language extends it with its plural forms.
- Reading is on glass: `StudioDisplay` pads 16 when given no padding (a pane of rows passes its own), and the banner,
  the file drop and the status view's well are glass.
- By day an unlit lamp is pale smoked glass, never a dark dot beside a lit one; by night its bezel, and an unlit
  star's edge, catch the light at 3:1 on the metal (`StudioColors.lampEdge`), so either still reads as a lamp. An
  unchecked checkbox's cap is blank.
- A side sheet's title and close key stand on its body's keylines, and a `StudioAppBar`'s `bottom` (its tabs) in the
  bar's content column, under the title and the actions.
- `StudioPreview` stands its app in a semantics container of its own, so a screen reader still reaches what the page
  holding it painted first.
- Large text and narrow columns: a segment's or a key bank's legend, and a data table's head, is set smaller rather
  than cut; a table's figure stays on one line at its column's end; a readout's figures run left to right in every
  language.
- A file's row takes a glyph by its kind (audio, image, video, text).
- One light from the top: a recess is shaded under its top lip, and a pane of glass sits deeper than a slot. By day
  a latched key is backlit (`StudioFace.backlitIf`); by night the grain is finer and the lit key's edge catches the
  light.
- `StudioStatusView` is a pane of glass, its glyph lit in a readout window; `StudioTag` is a small backlit legend
  window; a disabled field is unlit glass; `StudioFileDrop(multiple: false)` lets one file take the tray's place.
- The desk's side panel is the rack's key column: its places are keys set in a recess, the chosen one latched in and
  lit. A list row's chosen lamp stands at its end.
- By day a latched cap is backlit with a lit rim; by night the main key is the palest graphite cap on the bar.
- `StudioScrollArea` shows its slot whenever there is more to scroll, and its frame no longer shades the glass (a
  clear face casts nothing). A line chart's plot is inset so its first and last labels clear the scale and the
  glass's edge. A readout's unit stands a thin space from its figure.
- By day a latched cap keeps its tone and shows its light as a lit rim and glow; day glass is its own material, pale with a faint green-grey tint, a shade under the metal. A
  meter's clipping zone shows dark red while unlit; a swiped row slides whole as glass; the avatar's initials are
  sized to the disc; by night a switch's unlit lens is fainter; chart step labels stand clear of the base figure.
- A swipe row's action key stands whole in the metal and is uncovered as the row slides; a disabled field's words are
  in the disabled ink, its hint too.
- Every doc example is compiled and run (test/doc_examples_test.dart, ui_core's template).
- A face set in a well follows the well's inner wall: a swipe row's glass, at rest and as it slides, and the metal it
  uncovers have the corners of the display it stands in (its radius less the recess), so the wall keeps its width
  round the corners, and the key it uncovers stands whole a gap in from the row's edge, either side and right to
  left. A lifted row in a reorderable list and a colour picker's picture are concentric with their wells; a wheel
  or time picker's rows fade into the housing without covering its wall. test/corners_test.dart checks every face,
  fill and clip on every page and screen against the well round it.
- Built on ui_core 0.3.0 (`ui_core: ^0.3.0`): Studio paints, ui_core behaves. `showStudioDialog` runs on its dialog
  route (focus moves in and back, Escape closes it; `isAlert` for a question asked before something is lost: the scrim
  does not close it and a screen reader hears an alert). `showStudioBottomSheet`, `showStudioActionSheet` and
  `StudioSheetPage` run on its sheet route: a drag takes the drawer down with the finger, and the finger slot is a
  handle a press or Down closes. The side sheet runs on Studio's drawer spring. `StudioTabBar`, and `StudioScaffold`'s
  key bank, rail and side panel, are one tab stop each, the arrows moving along them, each place a tab ("Library, Tab
  2 of 3"); F6 moves between the places and the page. The wheel and time pickers (typing jumps to a row), the rating
  (a digit sets it, a drag sweeps across; a press on the last lit lens still takes it back) and the tooltip (on
  keyboard focus at once, on a long press, one at a time) are ui_core's.
- `StudioCombobox` and `StudioTagInput` take `search` (options found as the typing rests, `debounceDuration`) and say
  while they look, and when a search fails, with Try again.
- `StudioKbd.shortcut(SingleActivator(...))` shows a shortcut a cap a key, in the platform's order and the reader's
  words.
- The review checks are ui_core_test's (`ui_core_test: ^0.1.0` in `dev_dependencies`).
- The pub.dev page: the homepage is the live gallery, with the issue tracker, topics and five screenshots, and the
  README opens with Roomtone at 1440 px and 390 px, the links, the install and a quick start that runs.
