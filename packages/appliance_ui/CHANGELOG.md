## 2.1.1

- **The current page is a key, not a key turned off.** `AppliancePagination` told a screen reader that the page the reader is on was turned off, left it out of the focus order and showed the arrow over it. It now stays a key among its neighbours, as MUI's and USWDS's pagination keep it: a screen reader hears it as the current page, it takes focus and the click as they do, and a press on it changes nothing. It looks as it did.

## 2.1.0

- **Drive the carousel from your own pager.** `ApplianceCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.0.3

- **A slider's cursor follows its state.** `ApplianceSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **A knob grabs while it turns.** `ApplianceKnob` shows grabbing for the whole turn, wherever the pointer goes.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.0.2

- **Choices a screen reader hears.** The time picker's AM and PM keys read as one choice of two, each a radio of
  the pair checked when chosen, as a toggle group's one choice reads; a pagination's current page and page dots'
  shown page read selected, as a navigation key's destination does. Nothing draws differently.

## 2.0.1

- A plain app side draws the danger colour on invalid fields and the native moulded rim or seam on disabled controls, at the app’s width. A side or edge that supplies a colour for that state takes precedence.

## 2.0.0

- **2.0: make Appliance yours.** Every value Appliance draws is open, and a widget goes wherever words did. An app
  that sets nothing draws exactly as on 1.0. This release needs ui_core 2.0.0.
- **Every part honours its style, as Material's do.** Each part reads its `style:`, then its theme slot, then
  Appliance's own, for every slot it draws: `fixedSize`, `minimumSize` and `maximumSize`; `shape`,
  `borderRadius` and `corners`; `side`, `depth` and `shadows`; `padding`, `textStyle` and `iconSize`. Radio
  keys, switch caps, slider caps, avatars and timeline rings stay round until a style gives them a shape. A fill
  nested in a group (a segment's block, a key in a toggle group's or a toolbar's strip, a list group's or a menu's
  row) stands
  concentric with the corners the group's style gives it unless its own `style:` gives it a shape. A
  `fixedSize` may draw a part smaller than a finger while its target stays 40 by 40; `tapTargetSize` raises it.
  A slot a part can't draw is named in its `style` doc. For an app's own parts, `ApplianceStyleFace` adds
  `sizeOf`, `boxOf`, `squareOf`, `sizeConstraints`, `constrain` and `rimOn`, and `applianceTapTarget` holds a
  part's target at the floor; `ApplianceBareField` takes a `textStyle`. Left alone, every part draws as before.
- **The look's signature, as options on the theme.** `texture: ApplianceTexture(kind:, strength:, scale:)`: the
  housing's plastic, `grain` (Appliance's own), `smooth`, `stipple`, `satin`, `ribbed` or `perforated`, or
  any `Decoration` (`ApplianceTexture.none` for smooth plastic). `moulding: ApplianceMoulding(travel:, seamWidth:,
  focusWidth:, light:)`: how far a key travels, how wide the parting lines and the focus light stand, how strong the
  light and shade are. `lamp: ApplianceLampStyle(form:, size:, glow:)`: a `dot`, `pill`, `ring`, `square` or
  `bar`. `knob: ApplianceKnobStyle(form:, mark:)`: `knurled`, `fluted` or `smooth`, a `line` or a `dot`.
  `display: ApplianceDisplayKind.lcd`, `.vfd` (figures that glow; give it dark glass) or `.eInk` (flat, nearly
  flush). Each lerps and takes part in `copyWith` and equality, and `ApplianceSurface` draws every part, and parts
  of an app's own, under them. The README's Make it yours shows them.
- **Every lamp form keeps clear of what it marks.** A pill or a bar in a navigation key's corner keeps to the room
  beside the glyph, drawn smaller where it would reach it; on a latching icon button or a page key it lies centred over
  the glyph or the number, as does a round or square lamp on a key rounded past its corner. In a well (a radio key, a
  switch cap, a step, a timeline entry, the status view, the refresh disc, a palette swatch) it keeps within the rim,
  and a segment stacks its legend when the lamp's length leaves the words no room. A round dot draws as before.
  `applianceLampFit(form, size, room)` fits a lamp in a part of an app's own the same way.
- **Words as widgets.** Every label, title and message takes a widget: a `Text` is drawn in Appliance's lettering,
  centred on its capitals; any other widget as given, in the part's text style and icon colour. A button's words are
  its `child:` (`ApplianceButton`, `.filled`, `.text`); the labels, titles, subtitles and messages of the list
  tile, list group, section header, field label, segment, tab, toggle option, split button, link, kbd, chip, tag,
  meter, crumb, step progress, destination, shell action, top bar, dialog, sheets and their actions, menu row, select
  item, knob option, swipe action, table column, timeline entry, disclosure, banner, badge, state plate, empty state,
  status view and drop zone are widgets.
- **Field words as widgets.** The text field, text form field, password field, input group, select, combobox, tag
  input, date pickers, field and field message add `label:`, `hint:`, `helper:` and `error:` widgets beside
  their strings; a `Text`'s words name the field to a screen reader when its string is null.
- **Cells, items and leading glyphs as widgets.** `ApplianceTable(cellBuilder:)`, the data table's, the tree's and
  the reorderable list's builders draw a cell or an item as any widget. `ApplianceSelectItem(leading:)` puts a glyph
  before an item's words, in the list and on the key; `ApplianceDialog(icon:)` stands one over the title.
- **Nothing is held to a band.** `ApplianceThemeData.shapeScheme` is drawn as given: any corner steps (square ones
  included) and any corner style. The scheme's corner `style` (round, bevel, notch, step, concave) moulds every face
  that doesn't outline itself, its light, shade, rim and focus light following; a face round end to end stays round.
  `ApplianceThemeData.shapeRanges` names the ranges Appliance's own design keeps to, for documentation and presets;
  nothing clamps to them.
- **Colours as given.** `ApplianceThemeData.from(signal:)` and `ApplianceColors.from(signal:)` fill the signal key
  with the colour as it is, its legend the print or white, whichever reads better; its words, focus light and display
  trace take its hue at Appliance's own tones. A colour an app sets is drawn as it is; nothing walks a tone at draw
  time. Two roles carry what 1.x walked to: `ApplianceColors.printQuiet` (a day outside the month) and
  `displaySignal` (a chart's first trace on the glass), each its base colour (`printMuted`, `signal`) when not
  given.
- **Any outline, any edge, any depth.** `ApplianceFace(shape:)` takes any `OutlinedBorder`, the plastic, light,
  shade, rim, edge and focus light following it; `edgeWidth` and `shadows` stand beside `edge`. A part's
  `style:` reaches its face: a `shape` one radius can't draw (a bevel, a notch) is moulded along its path, `side`
  is drawn at its width, `depth` sets how far the part stands out (1 raised, 0 level, -1 sunken) and `shadows` are
  cast in place of the moulded shade. `ApplianceButton.styleFrom(fill:, foreground:, side:, shape:, depth:, shadows:,
  ...)` and `ApplianceIconButton.styleFrom` make a style from single values; its colours hold in every state, as
  Appliance answers a press with its travel and light.
- **Each part's `style` doc names the slots it reads.** Every styled part ends its `style` doc with "Reads only
  ...", in RawStyle's slot order; a slot not named there is not read. An app bar's `fill` now tints its housing, as
  its doc said (`ApplianceHousing(color:)`).
- **More part themes, and a style on every part.** `ApplianceThemeData` adds `appBarStyle`, `tabBarStyle`,
  `sheetStyle`, `paginationStyle`, `treeStyle`, `sectionHeaderStyle`, `fieldLabelStyle`, `scrollAreaStyle`,
  `splitViewStyle`, `swipeActionsStyle`, `refreshStyle` and `reorderableListStyle`, each over the slot those
  parts shared before. The field label, field message, field, menu plate, scroll area, split view, reorderable list,
  swipe actions, refresh and scaffold take a `style:` of their own.
- **Typeface, glyphs, motion, tap targets and your own values on the theme.** `ApplianceThemeData(typeface:)` (and
  `from`) takes ui_core's `RawTypeface(family:, package:, fallback:, capHeight:)`, Barlow
  (`ApplianceThemeData.barlow`) unless given; `capHeightFactor` reads it. `glyphs:` draws every part's glyph by
  role (`ApplianceThemeData.ownGlyphs`: Appliance's painted cross, lens, chevrons, eye and up-down, Lucide for the
  rest). `motion: ApplianceMotion(press:, release:, snap:, lamp:, lid:, slide:)` holds Appliance's springs as
  `RawMotion`s, `ApplianceMotion.off` none; Reduce Motion still wins. `tapTargets:` sets the floors, 40 by 40
  for a finger and 24 by 24 for a pointer unless given. `extensions:` carries an app's own `RawThemeExtension`s,
  lerped with the theme and read with `ApplianceTheme.of(context).extension<T>()`.
- **Four presets as code**, each a style and its own colours by day and by night: Lab bench (smooth cool white, a
  cobalt signal, ring lamps, compact), Toy radio (stippled buttercup, violet, the roundest corners, pill lamps, smooth
  knobs), Mixing desk (graphite behind a perforated grille, red, bar lamps, compact) and Pocket calculator (satin
  putty, round keys, fine parting lines, square lamps, an e-ink readout). `preset.theme(brightness)` draws one in
  its own colours and `preset.style(colors)` in any others, a brand's included; they live in the example
  (`example/lib/presets/appliance_presets.dart`) and the README.

### Moving from 1.x

Most of these change a type, which the analyzer points to. `dart fix --apply` makes the one move it can
(`ApplianceTheme.tapTargets`) and still makes the earlier releases' renames, but for 0.3.0's `label` to
`labelText` (and `hint`, `helper`, `error`) on the fields: those names are now the widget slots.

- **Words are widgets.** Wrap a string in `Text`: `ApplianceButton(label: 'Add', onPressed: add)` becomes
  `ApplianceButton(onPressed: add, child: const Text('Add'))`, `ApplianceListTile(title: 'Kettle')` becomes
  `ApplianceListTile(title: const Text('Kettle'))`, `ApplianceSegment(value: 0, label: 'Day')` becomes
  `ApplianceSegment(value: 0, label: Text('Day'))` and `ApplianceStepProgress(steps: ['Cart', 'Pay'])` takes
  `const [Text('Cart'), Text('Pay')]`. A field's `label:` string from before 0.3.0 is `labelText:` (`hintText:`,
  `helperText:`, `errorText:`).
- **`ApplianceListTile.trailingText` is gone:** pass `trailing: const Text('£4.20')`; a trailing `Text` is set as
  the row's value.
- **`texture` is an `ApplianceTexture`:** `texture: true` is the default (`ApplianceTexture.grain`), `texture:
  false` is `ApplianceTexture.none`.
- **The typeface is a `RawTypeface`.** `ApplianceThemeData.from(fontFamily:, fontPackage:, capHeightFactor:)`
  becomes `from(typeface: RawTypeface(family:, package:, capHeight:))`, and `ApplianceTextTheme.from(colors,
  family:, package:, fallback:)` becomes `from(colors, typeface:)`. `capHeightFactor` is read from the typeface.
- **`ApplianceThemeData.shapeLimits` is gone**, with the bands it held: a scheme is drawn as given. A scheme past
  1.x's bands, or a style's square corners, now draws as written; `shapeRanges` names Appliance's own ranges.
- **The signal is kept as given.** A brand colour that 1.x walked to a deeper tone now fills the key as it is; pass
  the deeper one if you relied on it, or `ApplianceColors`'s `copyWith(signal:, onSignal:, signalInk:, focus:)`
  for other tones. `applianceContrast` is gone with the walks.
- **`ApplianceColors` has two more roles,** `printQuiet` and `displaySignal`; a palette built with the
  constructor takes `printMuted` and `signal` for them unless it gives its own.
- **Motion is the theme's.** The static records `ApplianceMotion.press`, `.release`, `.snap`, `.lamp`, `.lid`
  and `.slide` are fields of `ApplianceTheme.of(context).motion`, each a `RawMotion`.
- **`ApplianceMetrics.pressTravel`, `seamWidth`, `focusWidth` and `lampSize` are gone:** read
  `theme.moulding.travel`, `.seamWidth`, `.focusWidth` and `theme.lamp.size`. `ApplianceLamp.size` and
  `ApplianceControlLamp.size` are nullable: null takes the theme's lamp.
- **`ApplianceTheme.tapTargets` is gone:** read `ApplianceTheme.of(context).tapTargets`, or set
  `ApplianceThemeData(tapTargets:)`. `dart fix --apply` moves a read of the constant to `RawTapTargets.fallback`,
  its value.
- **`ApplianceGlyph` is gone:** the theme's `glyphs` draw every part's glyph (`ApplianceThemeData.ownGlyphs`);
  `RawGlyphs` swaps one.

## 1.0.0

- **1.0.** Appliance's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. This
  release needs ui_core 1.0.1, whose API is stable too.
- **`ApplianceApp`: Appliance's own app widget**, on Flutter's `WidgetsApp` as `CupertinoApp` is, with its parameters
  (`home`, `routes`, `ApplianceApp.router`, `locale`, `builder` and the rest) and Appliance's own: `theme`,
  `darkTheme`, `palette`, `brightness` (null follows the device) and `density`. It mounts `ApplianceHost`, raises
  every route in Appliance's page change (`AppliancePageRoute`, now public, for `Navigator.push`), scrolls with
  Appliance's bar, and gives the parts ui_core's words and the Material and Cupertino words a text field's menu reads.
  An app needs no MaterialApp and no material_ui import: the README installs `appliance_ui` alone. `MaterialApp`,
  `CupertinoApp` or `WidgetsApp` with `ApplianceHost` in its `builder` works as before.
- **One palette and your own.** The package carries Appliance's own palette, warm (`ApplianceThemeData.defaultPalette`),
  and the ways to build yours: `ApplianceThemeData.from(signal:, finish:)` for a brand's colour, `ApplianceColors.light`
  or `.dark` with `copyWith` for every colour, and `ApplianceThemeData.fromPalette` for an app's own
  `RawNamedPalette`s in a palette menu. The five other palettes (mint, butter, powder, blush, slate) are code to copy
  on the docs site; the suite keeps checking them as custom palettes. The README's Palettes section is now Colour.
- **A green or red brand never reads as a status.** `ApplianceThemeData.from(signal:)` with a signal within 30° of
  the ready lamp's green or the danger lamp's red turns that lamp 40° away from it, at a tone that still reads (4.5:1
  for danger's words, 3:1 for the ready lamp), so a bank's green key and the ready lamp no longer look alike.
- **Destinations take widgets for their icons**, as Flutter's `NavigationDestination` does: `ApplianceDestination(icon:,
  selectedIcon:)` and `ApplianceShellAction(icon:)` take a `Widget` (an `Icon`, an image, a badge of the app's own),
  drawn at the bar's icon size and colour. `ApplianceTab`, the host library's list of places, keeps its `IconData`.
- **A typeface's cap height.** `ApplianceThemeData.capHeightFactor` (and `from(capHeightFactor:)`, `copyWith`) is the
  face's cap height over its size, Barlow's 0.7 by default, which every key centres its legend by; give another face's
  with `fontFamily:` so the legends stay centred.
- **`ApplianceTextFormField(style:)`** styles the well over the theme's text field style, as `ApplianceTextField(style:)`
  does.
- **A toast stays long enough to act on.** `showApplianceToast` stands 4 seconds, 10 with an action (time to reach
  its key), unless given a `duration`; `persist: true` keeps it until it is dismissed.
- **Keys settle faster.** A key's release and a selector's snap settle within 150 ms, as its press does, so a quick run of presses never meets a key still moving. So does a lamp, a tick or a print changing colour (`ApplianceMotion.lamp` 1200 to 2200); a theme's change keeps its slower fade.
- **A tree's rows stand alike at every depth.** Each row is a control's height at least and grows with large text, so
  at 200% the words stay inside the row and its highlight (they spilled over its top); the highlight clears the
  guide line at every depth, by day and by night, in either direction.
- **A time picker follows the reader's clock.** `ApplianceTimePicker.twentyFourHour` left null (now the default)
  follows the device's 24-hour setting, then the language's clock: 12 hours in American English, 24 in German. It
  was always 24 hours.
- **`AppliancePagination.onChanged` is optional**: null shows the pages with every key off, as the other controls do.
- **`ApplianceMedia` stands without a picture**: with no `image`, its floor and `placeholder` show.
- **A palette swatch.** `AppliancePaletteSwatch(palette)` draws `ApplianceThemeData.defaultPalette` (or an app's
  own `RawNamedPalette`) beside its name in a settings choice: a finish sample, a chip of the palette's plastic with
  its signal lit as a lamp in it, as they show by day or by night. Its parting line and the shade it casts are the
  theme's, so it keeps its edge on the housing, a faceplate or a latched row, by day and by night, however close its
  plastic is to that ground. It takes an icon's size where it stands (the ambient `IconTheme`), so it goes after a
  radio option's words (`ApplianceRadioGroup(secondaryOf: AppliancePaletteSwatch.new)`), in a menu row's `leading`
  or in a segment's `icon`, and a screen reader hears the name beside it. The example's settings and the gallery's
  finishes use it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do: a field's `textCapitalization` or `textInputAction` no longer needs a services
  import. A file that imported services for these alone may drop that import (`unnecessary_import`).
- **Words in the reader's language.** A part's own words were English defaults typed `String`. Each is now
  `String?`: null says ui_core's `RawWidgetsLocalizations` word in the app's language, and words given show as given.
  `ApplianceSearchField.semanticLabel` ("Search") and `.clearLabel` ("Clear"), `ApplianceOtpField.semanticLabel`
  ("One-time code"), `ApplianceRating.semanticLabel` ("Rating"), `ApplianceBanner.closeLabel` ("Close"; was
  "Dismiss"), `ApplianceActionSheet.cancelLabel` and `showApplianceActionSheet(cancelLabel:)` ("Cancel"),
  `ApplianceCombobox.emptyLabel` ("No results"; was "Nothing matches"), `ApplianceCommandPalette.hintText` ("Search";
  was "Type a command"), its `emptyLabel` ("No results"; was "No command matches") and
  `showApplianceCommandPalette(hint:)`, `ApplianceDatePicker.hintText` and `ApplianceDateRangePicker.hintText`
  ("Select date"; were "Choose a day" and "Choose the days"), `ApplianceSplitView.semanticLabel` ("Resize") and the
  four charts' `emptyLabel` ("Empty"). `ApplianceStepper.decreaseLabel` and `.increaseLabel` left null name the keys
  by what the stepper counts and the signed step in the reader's digits ("Servings −1", "Servings +1"; were
  "Decrease Servings" and "Increase Servings"). Words that had no parameter come from the reader's words too:
  the calendar's previous and next month keys, a carousel's and a pagination's previous and next page keys, a page's
  position ("3 of 9", with its figures in the reader's digits) and a chart's loading lamp.
- **Words ui_core has none for come from `ApplianceLocalizations`**, English by default, which an app in another
  language gives through its `localizationsDelegates`: a drop zone's key (`chooseFileLabel`, "Choose a file", under
  `ApplianceDropZone.buttonLabel`, now `String?`), a password field's label (`passwordLabel`, "Password", under
  `AppliancePasswordField.labelText`), a breadcrumb's and a pagination's group names (`breadcrumbLabel`,
  `paginationLabel`, under their `semanticLabel`, now `String?`), a data table's select boxes (`selectPageLabel`,
  `selectRowLabel`), a donut chart's "Total" (`totalLabel`) and a time column's step keys (`stepLabel`, "More hours").
  They were English in every app.
- **Focus shows for the keyboard only.** `ApplianceRating`'s frame and a chart's window (line, area, bar and donut)
  lit their ring whenever they held the focus, so a part the reader had tabbed to stayed ringed once they took up the
  pointer; now, as on every other Appliance part, the ring shows only while the keyboard is in use.
- **A tap reaches what a screen reader outlines.** A date or date range picker opens from a press on its label too,
  as a field's label focuses the field; a press anywhere in the combobox's, the tag input's or the command palette's
  well (its lens and its inset included) puts the caret in it; the time picker's figures show the grab cursor they
  drag with.
- Every choice control announces as ui_core's `RawSegmentedButton` does, and a test holds each to it: a segmented
  button and a one-choice toggle group read as radios in a group (checked, one of a mutually exclusive group), a
  many-choice toggle group and a latching chip as toggle buttons (selected or not).
- **Breaking:** `ApplianceForm(onSubmit:)` is `onSubmitted`, as `RawForm` and Flutter's text fields name it
  (`dart fix` renames it).
- **Breaking:** `AppliancePreview` and `AppliancePresentation` leave the main library for the host library
  (`appliance_host.dart`), beside the rest of the host layer: an app frames itself with `ApplianceScaffold`; the
  preview frames one page for a docs site or a test.
- **Breaking:** the words above that were `String` are `String?`. Passing words is unchanged; code that reads one of
  these fields handles null.
- **Breaking:** `ApplianceDestination.icon`, `.selectedIcon` and `ApplianceShellAction.icon` are `Widget`s;
  `ApplianceRating.onChanged` is a `ValueChanged<double>`, as its `value` is; `ApplianceTimePicker.twentyFourHour` is
  `bool?`; `ApplianceSwipeActions` takes `ApplianceSwipeAction`s; `showApplianceToast(duration: null)` is the default
  time, and `persist: true` keeps a toast.
- **Breaking: the main library is the parts an app places.** The five palettes, the generated pages' stand-ins, the
  media slots a page generator fills and the helpers a copied part uses leave it; "Moving from 0.8" lists each with
  what to use instead.

### Moving from 0.8

1. Raise the constraint to `appliance_ui: ^1.0.0` (and `ui_core: ^1.0.1` where the app names ui_core itself) and
   run `dart fix --apply`: it renames `ApplianceForm(onSubmit:)` to `onSubmitted`.
2. A file that names `AppliancePreview` or `AppliancePresentation` imports
   `package:appliance_ui/appliance_host.dart`. `dart fix` cannot add an import; `dart analyze` names each use.
3. An app in a language other than English gives Appliance's own words: a
   `LocalizationsDelegate<ApplianceLocalizations>` whose class overrides its words (`chooseFileLabel`, `passwordLabel`,
   `breadcrumbLabel`, `paginationLabel`, `selectPageLabel`, `selectRowLabel`, `totalLabel`, `stepLabel`).
4. A test that found a part by an old English default finds the reader's word: "Servings +1" (was "Increase
   Servings"), "Close" (was "Dismiss"), "No results" (was "Nothing matches" and "No command matches"), "Search" (was
   "Type a command"), "Select date" (was "Choose a day"), "3 of 9" (was "Page 3 of 9").
5. A file that imported `package:flutter/services.dart` only for the text input types may drop it.
6. An app on `MaterialApp` with `ApplianceHost` in its `builder` may move to `ApplianceApp` (the same parameters,
   and `theme`, `darkTheme`, `palette`, `brightness`, `density`) and drop material_ui; it need not.
7. The palettes: `ApplianceThemeData.palettes`, `ApplianceThemeData.preset(id, brightness)` and
   `ApplianceColors.preset(name, brightness)` are gone. Appliance's own is `ApplianceThemeData.defaultPalette`,
   `ApplianceThemeData.light()`/`.dark()` and `ApplianceColors.light`/`.dark`. For mint, butter, powder, blush or
   slate, copy its palette from the docs site (a `RawNamedPalette` for `ApplianceThemeData.fromPalette`, or its
   `ApplianceThemeData.from(signal:, finish:)`) and pass the themes to `ApplianceApp(theme:, darkTheme:)` or
   `ApplianceHost(light:, dark:)`; a stored palette id the app no longer offers falls back to
   `ApplianceThemeData.defaultPalette`.
8. A destination's or a shell action's icon is a widget: write `icon: Icon(LucideIcons.house)` where it said
   `icon: LucideIcons.house` (and `selectedIcon:` the same way).
9. `ApplianceRating(onChanged:)` receives a `double` (a whole number of stars): `(stars) => setState(() => rating =
   stars)` with a `double rating`, or `stars.round()` where the app keeps an `int`.
10. `ApplianceSwipeActions`' actions are `ApplianceSwipeAction(label:, onPressed:, isDestructiveAction:)` where they
    were `RawSwipeAction(label:, onPressed:, destructive:)`.
11. `showApplianceToast(duration: null)` kept a toast until dismissed; write `persist: true`.
12. `ApplianceTimePicker` without `twentyFourHour` follows the reader's clock; pass `twentyFourHour: true` to keep 24
    hours everywhere.
13. `ApplianceLoadingState` and `ApplianceErrorState` are gone: write `ApplianceStatusView(status:
    ApplianceStatus.working, title: ...)` and `ApplianceStatusView(status: ApplianceStatus.error, title: ...,
    message: ...)`. `ApplianceInput` is gone: write `ApplianceTextField`.
14. `ApplianceAvatar(slotId:)`, `ApplianceAvatarGroup(slotIds:)` and `ApplianceMedia(slotId:)` (the media slots
    a page generator filled) are gone: pass an `ImageProvider` (`AssetImage`, `NetworkImage`) as `image`.
15. `ApplianceTab` (one place as a preview declares it) moved to `package:appliance_ui/appliance_host.dart`, beside
    `AppliancePreview`; an app's own places are `ApplianceDestination`s.
16. The helpers a copied part uses (the corners, the control lamp, the field frame, the menu painting, the spring, the
    status plate, the type-ahead) are in `package:appliance_ui/appliance_parts.dart`, as they always were for a
    copy; nothing in the main library changed for them.

## 0.8.0

- **Requires ui_core 0.9.0**, the release that fixes ui_core's API for 1.0. The ui_core names this library passes on
  follow it: `RawRadioGroupTraversal` (was `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (was
  `RawTooltipFocusFix`), `RawTapTargetPadding` (was `TapTargetPadding`), `RawRoutePresentation` and
  `RawRoutePresentationScope` (were `RoutePresentation` and `RoutePresentationScope`), `RawForm(onSubmitted:)` (was
  `onSubmit:`) and `RawFocusShown.onFocusChange` (was `focused`); a split button's and a scroll area's builders take
  ui_core's details. ui_core's CHANGELOG lists the rest. `ApplianceForm` keeps `onSubmit`.
- A select or a date picker in a labelled `ApplianceField` is heard once: one whose `semanticLabel` says the
  field's label is no longer read as "Format, Format". A required one still says it is required.
- The danger by day is a crimson, a step from Material's error red, so the warm finish's orange signal words stay
  apart from it, as they already did by night (the two stood ΔE 12.3, 13 degrees apart). Every finish keeps it apart
  from its signal.
- **Removed** `ApplianceMetrics.panelRadius`, `.keyRadius`, `.wellRadius`, `.smallKeyRadius`, `.troughRadius` and
  `.lidRadius`, and `ApplianceMenuPlate.radius` and `.rowRadius`, deprecated in 0.7.0: read the theme's corner,
  which follows its `shapeScheme`.
- **One import draws an app**: `package:appliance_ui/appliance_ui.dart` carries Flutter's widgets library
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do, so a page needs no import of its own for
  `Widget`, `StatelessWidget` or `Text`.
- **`appliance_parts.dart` and `appliance_host.dart` follow semantic versioning** with the main library, as ui_core
  0.9.0's `host.dart` and `inventory.dart` do: a component copied out on the parts library keeps building on every
  0.8.x.
- `appliance_parts.dart`: a menu shortcut's caps are `ApplianceMenuShortcut` (was `MenuShortcut`), and a submenu's
  chevron is private to the menu row (was `MenuChevron`).

### Moving from 0.7

1. Raise the constraint to `appliance_ui: ^0.8.0` and run `dart fix --apply`: it renames ui_core's five classes,
   `RawForm(onSubmit:)` and `RawFocusShown.focused` where a file imports `appliance_ui.dart` or
   `appliance_parts.dart`. ui_core's "Moving from 0.8" lists what it leaves to you (a name in a `show` list, a
   `const` creation, a builder of your own on `RawSplitButton` or `RawScrollArea`).
2. Replace a removed corner with the theme's: `ApplianceMetrics.keyRadius` is
   `ApplianceTheme.of(context).radiusKey`, and `panelRadius`, `wellRadius`, `smallKeyRadius`, `troughRadius` and
   `lidRadius` are `radiusPanel`, `radiusWell`, `radiusSmallKey`, `radiusTrough` and `radiusLid`.
   `ApplianceMenuPlate.radius` is `radiusTrough`, and `.rowRadius` that less `ApplianceSpacing.tight`.
3. A file that imports `package:flutter/widgets.dart` beside `appliance_ui.dart` may drop it: the analyzer calls it
   unnecessary (`unnecessary_import`).
4. In a component copied out on `appliance_parts.dart`, `MenuShortcut` is `ApplianceMenuShortcut`; `MenuChevron` is
   private (a submenu's row draws it: `applianceMenuEntryRow`).

## 0.7.1

- Requires ui_core 0.8.7: English dates in the calendars and date fields read month first ("Nov 9, 2026"), a phone's key strip stays while a select, a date picker or a sheet is open, and a sheet stands on it.
- **Glyphs on the first frame**: `applianceLoadFonts()` loads Lucide, the glyphs every part draws, with Barlow; on the web the glyphs drew as empty boxes until the font arrived.
- **The host** takes `density:`, the density of both brightnesses at every window width: `ApplianceHost(palette: palette, density: RawDensity.compact, child: child!)`. Its doc says how `light:` and `dark:` combine with `palette:` (a theme given stands in for that brightness; the palette builds the other) and that the window's width changes neither.
- **Docs**: the class pages open with the plain term (a card, a radio button, a bottom navigation bar, the adaptive navigation shell, a badge), then the moulded part. `ApplianceScreen` says that its body scrolls unless `scroll: false`, which parts stand on a faceplate and which on the housing (a description list stands on the housing as it is), and that a form reads best at `maxWidth: 640`. `ApplianceTextFormField`'s doc says what `reset()` does with a controller, and how to mark a field required (in an `ApplianceField(required: true)`). `ApplianceSwipeActions` says its actions' flag is `destructive`, where Appliance's keys say `isDestructiveAction`. `ApplianceSlider` shows how to print its value. The README registers every localizations delegate in one snippet and says that on material_ui no `flutter_localizations` dependency is needed (the example registers them too), shows clearing a form after a save, when a field checks itself (`autovalidateMode`), a required mark and a form's measure, and names the package's licence as BSD-3-Clause, as its LICENSE says (it said MIT). The gallery's corners tile and the README's snippet keep a shape the same side to side (the top pair one step, the bottom pair another).

## 0.7.0

- Requires ui_core 0.8.5.
- **Corners on the theme**: `ApplianceThemeData.shapeScheme` (ui_core's `RawShapeScheme`) holds Appliance's moulded radii, 6, 10, 12, 14 and 16 by default, so nothing moves at rest. It is held to `ApplianceThemeData.shapeLimits`: round only, a key from 6 to 14, each other step in its band, no stroke and no depth. Every part takes its corner from it, read as `radiusSmallKey`, `radiusKey`, `radiusWell`, `radiusTrough`, `radiusPanel` and `radiusLid`. A change eases across with the theme (under Reduce Motion a short change with no swing); `copyWith`, `lerp`, `==` and `hashCode` see it.
- **A part's own corners**: a style's `corners` (ui_core's `RawCorners`) name a step per corner, start and end as the part reads, so they turn right to left: cut two diagonal corners, or round the top start alone. Appliance holds each to its steps, extra small to extra large or a capsule end (a moulded corner is never sharp), and says so once in debug; a style's `shape` wins as given. A toolbar, a toggle group, a split button, a segmented button, a tab bar and a stepper take them on their outer corners only: the keys at the ends follow, concentric (a selector's block as it comes to either end), and the joins stay. A sheet takes its top corners, a side sheet those of its inner edge. The shadows of a dialog, a sheet, a menu, a tooltip and a toast follow them, and so does what a part holds: a picture, a carousel's slides, a colour area, an input group's words, a menu's rows. A press that changes a part's corners eases them. Lamps, knobs, radio keys, switches, slider caps and avatars keep their own forms.
- `ApplianceFace.corners` and `ApplianceFace.borderRadius` carry a face's own corners (`borderRadius` wins, as a shape does), and `ApplianceFace.resolveCorners(theme, direction)` holds and draws them; `paintApplianceFace` takes a `textDirection`. `ApplianceStyleFace.on(face, corners: false)` leaves a face's corners as they are.
- **Lists**: `ApplianceListGroup` clips its rows to its plate's corners, so a row a swipe slides aside stays inside the plate (its words and glyph slid out onto the housing). `AppliancePanel(clip: true)` clips to the corners the plate is drawn with, a style's own included.
- **Toasts**: a toast stands above an `ApplianceScreen`'s footer, and above a phone's key strip under it (after a save it covered the footer's Delete key).
- **Readme**: the Navigation section shows `ApplianceScaffold.branches` with a page pushed in a place, and says how back, choosing a place again, the side panel's header, `navigatorKeys` and a form on a place's first page behave.
- Deprecated `ApplianceMetrics.panelRadius`, `.keyRadius`, `.wellRadius`, `.smallKeyRadius`, `.troughRadius` and `.lidRadius`, and `ApplianceMenuPlate.radius` and `.rowRadius`: read the theme's corner (`ApplianceTheme.of(context).radiusKey`), which follows `shapeScheme`. They go in 0.8.0.

## 0.6.0

- Requires ui_core 0.8.3.
- **The frame**: `ApplianceScaffold` stands on ui_core's `RawAdaptiveShell` at every width: a phone's key strip, the rail from 600, the side panel from 1024. A phone's places are tabs that say which is chosen (they were plain buttons). With `.branches` each place keeps its own pages; a pushed page keeps the rail or side panel beside it while a phone's key strip steps away, and choosing a place again returns to its first page. `ApplianceShellAction` is Appliance's own act.
- **Palettes**: `ApplianceThemeData.palettes`, the six finishes as ui_core's `RawNamedPalette` (an `id` to store, a `label` to show, swatches by day and by night), replace the `presets` list of names; `ApplianceThemeData.preset(id, brightness)` builds one and `ApplianceHost(palette:)` builds both appearances from one, easing between them.
- **Tones**: no finish's signal is green or red, so the ready and danger lamps stay apart from it in all six, by day and by night (mint's signal is teal, Reading and Done read apart; ui_core's `DesignToneCheck`).
- **Forms**: `ApplianceForm` and `ApplianceTextFormField`, a text field in a form as `TextFormField` in a `Form` (`validator`, `onSaved`, `autovalidateMode`), on ui_core's `RawForm`; a failed `ApplianceForm.submit` focuses the first field in error. Any other control takes part through ui_core's `RawFormField`: `ApplianceDatePicker` and `ApplianceRadioGroup` take a `focusNode` for it.
- **Dates**: `ApplianceFormat.date(context, day)` writes a day as the date field does, a medium date with its year in the app's language ("Nov 23, 2026" in English), for a page that shows the same day (the gallery's detail read "Monday, 23 November 2026" beside the field's "Nov 23, 2026").
- **List rows**: the end slot takes its own width up to two thirds of the row, so a long tag ellipsizes rather than overflowing (it overflowed at 390). A tag is said as written and stays in the row's name; an avatar repeating the title stays out of it; a control at the row's end keeps its own node.
- **The page's measure**: `ApplianceScreen` holds its app bar and its footer to the body's `maxWidth`, so on a wide window the title and the footer's keys line up with the content (the title stood at the window's edge).
- **Keys**: a focused filled key's rim glows a pale lamp-light; the faint line under its words after a press, which read as a link, is gone.
- **Text size**: a tag's lamp, a row's glyph, a menu row's glyph, a chip's glyph, a key's glyph beside its legend and an avatar up to 40 grow with the reader's text, as the words beside them do; a larger avatar is a portrait and keeps its size, and its initials fill the disc at either.
- **Radios**: `ApplianceRadioGroup(secondaryOf:)` shows a widget right after an option's words, as `RadioListTile.secondary` does (a palette's swatches); a screen reader hears the words alone.
- **Icons**: `LucideIcons` comes with `package:appliance_ui/appliance_ui.dart`.
- **The example** is one app to copy, `example/lib/main.dart`: Shelf, a reading list with three places, a list with a pushed page, a form that checks itself, a dialog and settings with the six finishes, each with its colours beside its name. The gallery and Larder are `example/lib/gallery.dart`.
- **The README** builds an app: forms, rows, the page's measure, the alert dialog, the palette picker and the example; every Dart block compiles.
- **Switches**: `ApplianceSwitch` keeps its slot's size at the start of a line that stretches its children (an `ApplianceField`); it was drawn across the line.
- **Messages under fields**: a field's error or help line grows open as it fades in, and fades before it folds away, so the fields under it move rather than jump; under Reduce Motion it is there at once.
- **Selects in a form**: an `ApplianceSelect` in an `ApplianceForm` spans the form's column, as the fields beside it do; it stopped at 320 on a wide window. Alone it still stops there.
- **Switches' marks**: the exposed I or O stands midway in the room the cap leaves bare; it stood against the cap.
- **Rows**: a row's title eases to its hover and focus ink with the row's face; it switched in one frame.
- **The top bar's keys**: an icon key an app puts at the bar's end stands 40 square, as the way back at its start does (it stood 48 beside it); an app's own `iconButtonStyle` size still wins.
- **The side panel's brand** stands on the top bar's title line, the app's act under it (it stood lower, out of line with the page's title).

## 0.5.0

- Six finishes, each by day and by night: `warm` (the default), `mint`, `butter`, `powder`, `blush` and `slate` (`ApplianceThemeData.presets`, `ApplianceThemeData.preset`, `ApplianceColors.preset`). The example's Foundations shows them, and its colour swatches show again (they had shrunk to a hairline).
- Requires ui_core 0.7.2. Parts take ui_core's touch floor, 40 by 40 (was Appliance's own 48 under a finger), or an app's `RawTapTargetScope`: a slider's cap (was 44 on every input), a reorderable row's grip, a sheet's grip and every key and row that stood at the floor. A calendar's days stay 44.
- `ApplianceTagInput`'s tags and `ApplianceBreadcrumb`'s places lay out in `RawChipGroup`. A tag's remove key stands in the floor's target (was 48 under a finger), so a tag is 8 narrower and more of them fit a run; the runs keep the field's row, 44. A breadcrumb's runs stand 40 tall (were 48 under a finger).
- Below 600 wide, `ApplianceDatePicker` and `ApplianceDateRangePicker` open in a sheet titled Select date (`RawPickerWords`, in the app's language), the month the sheet's width; from 600 they open on a plate as before. On a phone the plate had opened narrower than the field, over the labels round it.
- A calendar's days outside the month read 2.9:1 in a quiet tone of their own (were 1.9:1 by day).
- `ApplianceThemeData.from` and `ApplianceColors.from` work out their colours with ui_core's `RawPalette` (`RawAccentRule.named`): the signal's words read 4.5:1 on the housing, a faceplate, a well and a key, its focus 3:1 on the housing and a faceplate, and muted words keep 4.5:1 on every plastic; a `finish` keeps its night plastic a tinted graphite, never brown. A toast's action takes the nearest tone of the signal that reads on the toast. By day a chart's first trace is the signal itself, or its nearest tone that stands 3:1 on the display (was the signal's words, deeper and duller). `applianceContrast` is `RawPalette.contrastRatio`.
- Warm reads better. By day the signal's words are a tone deeper, so a link on the housing reads 4.5:1 (was 2.9:1), and the focus a tone deeper, 3:1 on the housing (was 2.65:1). By night the signal's words and muted words (a field's hint, a caption) are a hair lighter and read 4.5:1 on a key (were 4.2:1).

## 0.4.0

- Requires ui_core 0.6.0. The kit's names the look shows take ui_core 0.6.0's `Raw` names (`RawWidgetsLocalizations` for `DesignLocalizations`, `RawStyleOf` for `DesignStyleOf`, `RawChartValueFormat` for `DesignChartValueFormat`, and the rest); the old names still compile, deprecated, and `dart fix` moves them.
- Under a finger a calendar's day is as tall as the look's floor, 48 on a phone (`RawTapTargets`), in `ApplianceCalendar` and the date pickers' plates; with a mouse it stays 44.
- The day numbers in `ApplianceCalendar` and the date pickers come from ui_core's calendar (`RawCalendarDayDetails.label`), in the app's language and digits: Arabic-Indic in Arabic.
- `ApplianceDatePicker` and `ApplianceDateRangePicker` open their plate from the label and the key together: opened above, the plate stands over the label rather than on it; opened below, it still hangs from the key.
- A chart's day labels stand under the glass, the first and last no longer running under the scale's figures at its side.
- At large text a key grows with its words, as Material's buttons do: `ApplianceButton` (not `ApplianceButton.text`) and the keys of `ApplianceToggleGroup`. Before, a desktop key held its words on its foot at text scale 2.
- When `ApplianceToggleGroup` runs its keys onto a second row, the rows stand as far apart as the keys in a row. Before, the second row stood three times as far.

## 0.3.0

- Needs ui_core 0.5.1.
- Field words take `InputDecoration`'s names: `label` is `labelText`, `hint` is `hintText`, `helper` is `helperText`, `error` is `errorText`, on `ApplianceTextField`, `AppliancePasswordField`, `ApplianceSearchField`, `ApplianceInputGroup`, `ApplianceSelect`, `ApplianceCombobox`, `ApplianceTagInput`, `ApplianceDatePicker`, `ApplianceDateRangePicker`, `ApplianceInput`, `ApplianceFieldMessage` and `ApplianceCommandPalette`, as `ApplianceField` already names them. `dart fix` renames them.
- `ApplianceListTile`, `ApplianceMenuRow` and `ApplianceSheetAction`: `destructive` is `isDestructiveAction`, as Flutter names it. `dart fix` renames it.
- `ApplianceMenuRow`: `chosen` is `selected`, as Flutter names it. `dart fix` renames it.
- `ApplianceInput`: `obscure` is `obscureText`, as Flutter names it. `dart fix` renames it.
- `ApplianceSlider`: `valueText` is `semanticFormatterCallback`, as `Slider` names it: only a screen reader hears it. `dart fix` renames it.
- `AppliancePreview`: `activeIndex` is `selectedIndex`, as Flutter names it. `dart fix` renames it.
- `ApplianceTime` goes: `ApplianceTimePicker` takes ui_core's `RawTimeOfDay(hour:, minute:)`, whose `replacing` is `ApplianceTime.copyWith`. `dart fix` makes the move.
- `ApplianceThemeData.of(brightness)` is `ApplianceThemeData.from(brightness: brightness)`, the same theme, and `ApplianceTextTheme.of` is `ApplianceTextTheme.from`: in Flutter `of` looks a value up in a `BuildContext`. `dart fix` makes the move.
- `ApplianceTab` takes its `key` by name, `ApplianceTab(icon, label, key: ...)`, as every widget does. A positional key no longer compiles; the analyzer offers to name it.
- `ApplianceSheetPage(drawer:, fullScreen:)` is `ApplianceSheetPage(size:)`, an `ApplianceSheetSize` (`standard`, `drawer`, `fullScreen`), one choice where two flags could contradict.
- `ApplianceThemeData.h1` and `ApplianceThemeData.body` go: read `textTheme.title` and `textTheme.body`.
- `ApplianceMetrics.focusGap` and `ApplianceMetrics.focusRadius` go, deprecated since 0.1.2: focus lights the part's own rim.
- `ApplianceRadio` reads the `RadioGroup` above it, as Flutter's `Radio` does: its `groupValue` and `onChanged` move to a `RadioGroup<T>` round the radios, which gives them one Tab stop and the arrow keys. `ApplianceRadio.enabled` turns one radio off.
- `ApplianceChip.enabled` goes: a null `onSelected` puts a chip out of use, as `FilterChip`'s does. `selected` may be null: a chip given neither `selected` nor `onSelected` is shown only, as `Chip` is, and one given `selected` latches, as `FilterChip` does.
- `ApplianceTagInput.enabled` goes, and `onChanged` may be null: a null `onChanged` puts the field out of use.
- `ApplianceScrollArea`, `ApplianceCalendar` and `ApplianceColorPicker` take an optional `controller`: with none, each makes its own and disposes it, and a controller handed in is never disposed. The scroll area hands its own to its child as the `PrimaryScrollController`; the calendar's chooses one day, 1900 through 2100. `ApplianceColorPicker.onChanged` says each new colour.
- `ApplianceCombobox` and `ApplianceTagInput` say on their text input whether their list is open, as a select's key does.
- `ApplianceDatePicker` and `ApplianceDateRangePicker` open their month whole: on a phone, a field low on the screen opens it above rather than in a strip that scrolls.
- `ApplianceDialog`'s keys and the footer keys of `ApplianceSheet` and `ApplianceSideSheet` stand on ui_core's `RawActionBar`: side by side while they fit, else one column of one width, the main key on top. A sheet's footer stacks where it squeezed its keys before.
- Every field reads its label, help and error on its control's own node (ui_core's `RawInputDecorator`), the error announced as it appears, and a select's or a date picker's key is named by its field. `ApplianceFieldMessage(parts)` draws a decorator's `helper` and `error`; `ApplianceFieldMessage(helperText:, errorText:)` no longer compiles: put the control in an `ApplianceField`.
- On a phone a toast stands above `ApplianceScaffold`'s key strip, and at the screen's foot while a page covers the strip.
- `ApplianceToggleGroup` runs its keys onto a second row of the strip when large words no longer fit one.
- A key's words run onto a second line, centred, where one line can't hold them (an ellipsis cut them before).
- Charts write their values with ui_core's `DesignChartValueFormat`: the scale at its decimals, the readout at the value's own (up to three), and the scale takes the room its widest figure needs.
- `ApplianceMedia` takes an `image` (an `ImageProvider`), shown over `slotId` when both are given; `slotId` is optional when there is an image.

## 0.2.1

- Stands on ui_core 0.4.1. A menu entry marked `isDestructiveAction` (Delete, Remove) prints its words in the danger ink, in `ApplianceMenu`, `ApplianceContextMenu` and `ApplianceMenuBar`, as an action sheet's destructive row does. An all-zero chart counts up from zero, its bars flat on the floor; it was scaled from −1 to 1.
- `ApplianceCombobox` carries the select's up-and-down legend at its end, so it reads as a field that opens a list. A tap on the legend opens the list.
- A disabled key stands level and matte with grey words, never brighter than a key in use. It kept its raised, lit body and looked pressable. This covers `ApplianceButton` and its filled form, `ApplianceIconButton`, a stepper's key at its bound, the toggle strip, chips, tags, the date field's key and the select. `ApplianceFace.asDisabled` gives the same face to a part of your own.
- `ApplianceErrorState` stands on the faceplate of `ApplianceEmptyState`. Its display window reads a fault code (`reading`, "Err" by default) and a lamp lit in the danger colour stands beside its heading. It was a red bead in a halo on the bare housing.
- `ApplianceStepper` writes its value in the reader's digits (Arabic-Indic in Arabic) and takes `valueText` for a value with its unit ("45 min"), which a screen reader hears too. Chart figures and a donut's shares are in the reader's digits as well.
- An empty chart's idle window keeps its dashes at one size, so a 134 px chart holds its words at text scale 2. It overflowed on a phone.
- A screen reader hears an `ApplianceListTile`'s trailing control (a row's menu key) as a button of its own, beside the row's. The row's node took the control's name.
- In a combobox and a tag field, the row the pointer or the keys are on sits down as a pressed key, as it does in a select. It was underlined in orange. Menu commands still light their legend and sink only while held.
- An open list's plate casts a lid's shade, close round its edge and soft under it, so words it half covers at its corners sink into shade. They showed as a stray mark.
- A `Navigator` in `ApplianceScaffold`'s body keeps a semantics node per route, as the app's own navigator does, so on the web a tap on a combobox on a pushed page keeps the focus it gives. A list opening over the page made a node above it, and the browser blurred the field.
- A selected `ApplianceChip` with no `onSelected` stays latched down and reads as selected, disabled, as a disabled `FilterChip` does. It showed as a chip that is not selected.
- A chosen part out of use keeps its lamp lit in the disabled print, as `ApplianceRadio` does: an `ApplianceChip`, an `ApplianceSegmentedButton` segment, an `ApplianceSwitch`, an `ApplianceToggleGroup` key and the AM/PM key of `ApplianceTimePicker`. Its lamp went out, as an unchosen part's does.
- `ApplianceAvatar` takes an `image` (an `ImageProvider`, such as a `NetworkImage`), shown over `slotId` when both are given.
- `ApplianceThemeData.copyWith(colors:)` recolours the text theme and keeps its family, package and sizes. It rebuilt the text in Barlow, dropping a family set through `ApplianceThemeData.from(fontFamily:)`.
- `ApplianceChevronPainter` has a const constructor.
- The example app resolves from pub.dev alone: it imported `ui_core_review`, which is not published, for a review overlay.

## 0.2.0

- Needs ui_core 0.4.0 and Flutter 3.47. `appliance_ui` re-exports ui_core, whose types now take `Raw` names (`DesignPressable` is `RawButton`). The old names stay through ui_core 0.4 as deprecated typedefs, and `dart fix --apply` renames them.
- `ApplianceRadioGroup` and `ApplianceSegmentedButton` are Flutter's `RadioGroup`, each radio a `RawRadio`, with ui_core's `RadioGroupKeyboardFix` inside. They answer Tab, the arrows, Home and End as before. A radio shows its focus as Flutter's `Radio` does.
- `ApplianceTooltip` is Flutter's `RawTooltip`, with ui_core's `RawTooltipFocusFix` and `RawTooltipPlacement`. It fades on Flutter's tooltip timing, and each tooltip along a row of keys waits its half second.
- When an `ApplianceDialog`'s keys do not fit side by side (long labels, large text), they stack, each as wide as the dialog, the main one on top. They stood in a staircase of their own widths at the end, the main one at the foot.
- A latching `ApplianceIconButton`, an `ApplianceChip` and the password field's eye read as a button, selected while latched, as `IconButton(isSelected:)` does. They read as switches.

## 0.1.5

- Hover and keyboard focus brighten the fitted pilot lamps, legends and bezels. The orange action key lights its legend. Menu commands depress only while held.
- A part whose lamp is already lit (a chosen selector position or radio) shows keyboard focus by lighting its inner bezel, since a brighter lamp would barely show. A switch and a chip light their bezel on focus too, on or off, and their lamp shows only whether they are on or selected.
- Stands on ui_core 0.3.4 and uses ui_core_test 0.1.4 for qualification. `ApplianceRadioGroup` is built on ui_core's `DesignRadioGroup`, over Flutter's `RadioGroup`. Tab enters at the checked option, or at the first option that can be chosen when the checked one is turned off or nothing is chosen. A turned-off option that is chosen still reads as checked. The arrows, Home, End and Space choose as before.
- `ApplianceSegmentedButton` reads as a group of radios, the chosen position checked. Tab reaches the selector once, at its choice, where each position was a Tab stop before. The arrows choose the next or the previous position and wrap at the ends, and the focus moves with the choice; Home and End still choose the first and the last.
- The component inventory's radio group specimen is an `ApplianceRadioGroup`, read as two radios. It was two list rows, each read as a button holding a radio.
- A selectable `ApplianceDataTable` row reads as a checkbox, checked when selected, from ui_core 0.3.4's `DesignDataTable`. It read as a button as well.

## 0.1.4

- Date pickers show the month, digits and date order from the reader’s ui_core localization. For example, 20 November 2026 reads «٢٠ نوفمبر ٢٠٢٦» in Arabic. Date ranges use the same words and show both years when they cross New Year.
- Requires ui_core 0.3.3 and uses ui_core_test 0.1.3 for qualification.

## 0.1.3

- A time picker speaks the reader's language, from ui_core's words: a screen reader names its figures "Stunde" and "Minute" in German, "ساعة" and "دقيقة" in Arabic ("Hour" and "Minute" in English, where they were "Hours" and "Minutes"), and its keys for the halves of the day read "ص" and "م" in Arabic. They were English in every language before.
- `ApplianceTimePicker.semanticLabel` is a `String?`, null by default: with none, the field round the picker names it with its label, where the picker called itself "Time" in English in every language. A `String` passed as before still names it.
- A time picker's figures are in the reader's digits (Arabic-Indic in Arabic), as Material's time picker sets its hours: they are text in the display window, not a segment display.
- An `ApplianceField` holding a time picker keeps each figure's and key's own node and tap, as it does a stepper's, and its label names the picker. Before, a screen reader's tap on the PM key went to the field's one node.
- `ApplianceRadioGroup`: preset keys and their words, one choice, the whole row a key's target. Tab reaches the group once, at its choice, and the next Tab leaves it; the arrows choose the next or the previous and wrap (mirrored right to left in a row), Home and End its ends, Space chooses, as Flutter's `RadioGroup` does. A screen reader hears a radio group of radios, in an `ApplianceField` too, whose label names the group while each radio keeps its own node. The gallery's preset keys are one.
- A radio and a checkbox read as Flutter's do: a checkable (in a mutually exclusive group, for a radio), not a button as well.
- An `ApplianceListTile`'s `trailingText` takes its own width, up to under half the row, and the title the rest: before, the value's slot took half the row's room however short it was, so a title wrapped early beside a date (a four-word task name wrapped beside its due date in a 390 px list). A long value still ends in an ellipsis.
- An `ApplianceField` left to choose (`mergeSemantics` null) reads its child by what it brings to the semantics tree, on ui_core 0.3.2's `DesignField`, where it went by the child's type: one control is one node named by the label, and any group keeps each control's own node and tap. A group that names itself, a selector named as its field, is read once, where it read the field's label twice.

## 0.1.2

- A field holding a group of controls (a row, column or wrap of them, a selector, a stepper, a toggle group, a range slider, a tag input) keeps each control's own node and tap, and its label names the group. Before, with semantics on (a screen reader, or a browser that turned them on), a tap on any of them went to the first. `ApplianceField.mergeSemantics` is now null by default and decides by the child; true and false still force it.
- `ApplianceStepper` takes a `step` (one by default): each press moves the number by it, a step past a bound stops at the bound, and a key at its bound stands disabled.
- By day the display windows (charts, readouts, the time picker, the stepper's figure, code cells, badges, toasts and tooltips) are a pale LCD with dark figures, as on a clock radio; by night they stay smoked glass with lit figures. Chart traces on the LCD are inks that read at 3:1 or more, and the scale's figures at 4.5:1.
- Keyboard focus lights the part's own rim from inside, as a backlit key's edge glows, in place of a ring drawn around it. It reads at 3:1 or more against the part at rest, day and night; on the signal key the rim takes the legend's ink, and on a lit switch the ink by day and white by night. A text button or a link, with no face of its own, lights a plate just beyond its words (`ApplianceFace.focusReach`), so the light crosses no letter. `ApplianceMetrics.focusWidth` is the lit rim's width (2.5); `focusGap` and `focusRadius` are deprecated. `applianceFocusLight` gives a part that paints its own focus the same light.
- A stepper's window is as tall as its keys and wide enough for the longest number it can show, at any text size.
- Each position of a slide selector has its lamp just before its glyph and words, as a chip does (stacked in a narrow space, beside its glyph or over its words); the chosen one's is lit.
- A switch's slot lights in the signal when it is on, so on and off read at a glance; the cap's place and the bar and ring marks still say it without colour.
- On the day's LCD a toast's action reads at 4.5:1, and a tooltip stands off the panel in a dark bezel with a soft shadow.
- Large text, as Material copes with it: a time picker's figures and a calendar's days grow with the text up to twice their size, as Material's time picker's and calendar's do, their cells and keys with them, so the figures show whole and the keys stand clear; a calendar's weekdays keep apart. A date field and a chip grow with their words, so a date or a chip's descenders are never cut. A strip's and a rail's key names and badges grow up to 1.3x, as Material's navigation bar labels do. Stacked over its words in a narrow space, a selector position's lamp stands just above them.

## 0.1.1

- A selected radio keeps its lamp centred. Toolbar keys and tag-input keys fit the corners of their recesses.
- The light inside a fader or progress bar now stops the same distance from the end as from the sides.
- The toast glass follows its bezel. Toast keys and the banner close key sit evenly inside their frame and animate when pressed or focused.
- Confirmation buttons, navigation keys, delivery stages and timeline timestamps make room for larger text.
- Chart axes follow the system text size. Range sliders accept a `semanticFormatterCallback` for values such as prices.
- Empty-state messages are shown on a smooth panel, and their number display grows with the text. Product cards wrap availability badges below the price when space is limited.
- Appearance selectors keep their full labels at large text sizes. Disabled key labels have stronger light- and dark-theme contrast.
- Larder's account settings edit the name, address and saved card. Help opens delivery information and a local message form. Signing out hides the account and purchase history.
- Shop prices and filters respect the tax display preference. Checkout itemizes tax, and payment retries and receipts use the submitted delivery details and masked card number.

## 0.1.0

- Initial release with light and dark themes, form controls, responsive navigation, dialogs, sheets and interactive charts.
- Includes the Larder example app.
