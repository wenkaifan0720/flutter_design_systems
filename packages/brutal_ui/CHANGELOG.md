## 3.0.0

- **On ui_core 3.** brutal_ui moves to ui_core 3.0, where the scaffold the looks share and the component checklist are packages of their own: brutal_ui depends on `ui_core_host` and `ui_core_inventory` beside ui_core. Nothing brutal_ui draws or does changes. Take `brutal_ui: ^3.0.0`, and `ui_core: ^3.0.0` if your app names ui_core itself.
- **The imports your app changes.** `package:brutal_ui/brutal_host.dart` still carries the host layer (`package:ui_core_host/ui_core_host.dart` now) and `RawRoutePresentation`, `RawRoutePresentationScope` and `RawShellInsets` with it. An app that imported ui_core's `host.dart` or `inventory.dart` itself imports `package:ui_core_host/ui_core_host.dart` or `package:ui_core_inventory/ui_core_inventory.dart` and adds that package. `ShellInsets` is `RawShellInsets`: `dart fix --apply` renames it where it is used; an import that names it (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators.

## 2.2.0

- **Drive the carousel from your own pager.** `BrutalCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.1.3

- **A slider's cursor follows its state.** `BrutalSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.1.2

- A disabled control fades a plain app outline toward the paper colour, at the supplied width. Explicit state colours still win.
- Pagination and interactive page dots announce the current page as selected. Previous and next remain navigation actions.

## 2.1.1

- Error and disabled outlines keep their state colour at the width of an app's plain side. A state-specific side or edge can supply its own colour.

## 2.1.0

- **Every part honours its style, as Material's do.** Each part reads its `style:`, then its theme slot, then
  Brutal's own, for every slot it draws: `fixedSize`, `minimumSize` and `maximumSize`; `shape`, `borderRadius`
  and `corners`; `side`, `depth` and `shadows`; `padding`, `textStyle` and `iconSize`. A `fixedSize` may
  draw a part smaller than a finger while its target stays 40 by 40; `tapTargetSize` raises it. A slot a part can't
  draw is named in its `style` doc. For an app's own parts, `BrutalStyleFace` adds `sizeOf`, `boxOf`,
  `squareOf`, `sizeConstraints`, `constrain`, `outlineIn` and `formCell`, and `brutalTapTarget` holds a
  part's target at the floor. Left alone, every part draws as before.
- **Nested fills follow their group's corners.** A group's style outline now shapes its frame and cuts its cells, as
  the theme's shape did: a segment, a stepper's key, a cell of a toggle or button group, a list group's, a select's
  or a menu's row and a disclosure in a group take the group's corners, and a command palette's row and a switch's
  thumb stand concentric with their frame, their radius the frame's less the inset. Only a shape on the nested
  part's own `style:` overrides it; `brutalNestedOutline` and `BrutalNest` do the same for an app's own groups.
  Under a shaped theme a switch's thumb now follows its track's corners; Brutal's own square look is unchanged.

## 2.0.0

- **2.0: make Brutal yours.** Every value Brutal draws is open, and a widget goes wherever words did. An app that sets
  nothing draws exactly as on 1.0.
- **The look's signature, as options on the theme.** `shadow: BrutalShadow(offset:, color:, fill:, spacing:, angle:)`
  with `BrutalShadowFill.solid`, `.hatched`, `.striped`, `.dotted` and `.outline` (a pattern's `weight` is the
  rule's width unless given), and `BrutalShadow.none`;
  `borderColor:` and `borderLine:` (`BrutalBorderLine.single` or `.double`) beside `borderWidth:`; `shape:`, any
  `OutlinedBorder`, for every part, its shadow and the frames round lists, tables and rows of cells; `press:`
  (`BrutalPress.sink`, `.lift`, `.none`); `lettering:` (`BrutalLettering.upper`, `.asWritten`); and
  `focusStyle: BrutalFocusStyle(form:, color:, width:, gap:)` (`BrutalFocusForm.bar`, `.outline`, `.none`). Each
  lerps and takes part in `copyWith` and equality; the README's Make it yours shows them.
- **Words as widgets.** Every label, title and message takes a widget: a `Text` is drawn in Brutal's type and
  lettering, any other widget as given, in the part's text style and icon colour. Fields add `label:`, `hint:`,
  `helper:` and `error:` widgets beside their strings, and `BrutalSelect`, `BrutalCombobox`, `BrutalFormField`
  and the date pickers pass them on.
- **Three more part styles.** `BrutalThemeData.dialogActionStyle`, `.formFieldStyle` and `.brandStyle`, with
  `style:` on `BrutalDialogAction`, `BrutalFormField` and `BrutalBrand`. A style's `side:` now sets its part's
  rule width as well as its colour.
- **Nothing is held to a band.** `borderWidth` and the shadow's offset are drawn as given (1.x held them to 2 to 4 and
  2 to 8). `BrutalThemeData.from` keeps the signal it is given, with `BrutalColors.wordsOn(signal)` on it, and takes
  any block colour (1.x moved the signal, and refused a block, until black or white words read on it at a set
  ratio). The look's laws live in its defaults and in the presets.
- **The focus mark's colours.** `BrutalColors.focusOnLight` and `.focusOnDark` colour the mark on light and dark
  grounds: Brutal's own palettes keep 1.0's deeper orange on white, and any other signal is used as given.
- **Any number of block colours.** `BrutalColors(blocks:)` and `copyWith(blocks:)` give the blocks a part picks
  from (an avatar by its name); `blocks` reads the named four unless given.
- **A data table's cells as widgets.** `BrutalDataTable(cellBuilder:)` draws a cell as any widget, in the row's
  words and ink; `cell` still gives its words.
- **Five presets as code**, each leaning on different options: Ledger, Billboard, Newsprint, Pop sticker and
  Blueprint, in the README and in the example's `lib/presets/brutal_presets.dart`. Each is a style (a function of
  `BrutalColors` giving the theme) and its own colours by day and by night, so a style also takes colours not its
  own: `stickerStyle(BrutalThemeData.from(signal: brand).colors)`.
- **A framed group's fills take its corners.** Under a rounded or chamfered `shape:`, a chosen segment, an on toggle,
  a held key in a button group, the current or held page, a table's head and chosen first and last rows, a menu's
  lit first and last rows and a field's suggestions are cut to the group's outline, right to left too.
  `BrutalSurface(clipBehavior:)` and `AnimatedBrutalSurface(clipBehavior:)` cut an app's own group the same way,
  with the rule drawn over its cells.
- **A switch's track grows with a heavier rule**, so its thumb keeps its size; under a fully round theme shape a check
  box only rounds its corners.
- **On ui_core 2.0**, with its shared types:
  - `typeface:` is a `RawTypeface(family:, package:, fallback:, capHeight:)`, and `BrutalThemeData.spaceGrotesk` the
    look's own. A face given no `capHeight` is centred by the height ui_core knows for its family, else the platform
    face's.
  - `glyphs:` (`RawGlyphs`) holds every glyph the parts draw: back, close, the chevrons, check, search, clear,
    calendar, the sort arrows, the drag handle, a notice's tone, and Brutal's own `BrutalGlyph` roles (previous,
    next, pull, date range, empty, retry, rating, file, image). `BrutalThemeData.lucide` is the default, and
    `.merge(RawGlyphs.icons({...}))` swaps any of them; a glyph with a direction turns right to left.
  - `motion: BrutalMotion(press:, color:, move:, overlay:)`, each a `RawMotion` (a spring, a duration and curve, or
    none); `BrutalMotion.off` stills every part, and a part's `style: BrutalStyle(motion:)` sets its own.
  - `extensions:` (`RawThemeExtensions`) carries an app's own typed values beside the theme, blended with it; read
    one with `BrutalTheme.of(context).extension<T>()`.
  - Every part that draws a face takes its style's `iconColor`, `shadows` (drawn as given, in place of the hard one),
    `depth` (how far the hard shadow stands; 0 lays the part flat), `motion` and `backgroundBuilder` and
    `foregroundBuilder`; every part that takes presses its `mouseCursor`; the buttons also `maximumSize`,
    `fixedSize`, `alignment` and `tapTargetSize`.
  - `brutalShadowSlot` gives one part its own hard shadow through its style, and `BrutalButton.styleFrom(...)`
    builds a button style from single values, with `BrutalStateTones` (a press or focus doesn't tint; disabled
    is 38 %).
  - Tabs, menu bar entries, the split button and its actions, and swipe actions hand their label widgets to
    ui_core's parts as `labelWidget`.
- **Documentation examples** pass widgets where 2.0 takes them.
- **Each part says what its style reads.** Every `style` doc ends with the slots that part reads, and no other slot is
  read. A form field's `style`, over `BrutalThemeData.formFieldStyle`, dresses its label (`foreground`, `padding`,
  `textStyle`), over the label's own `fieldLabelStyle`.

### Moving from 1.x

Most of these change a type, so the analyzer names every line to change. `dart fix --apply` makes the moves it can
(`BrutalTheme.tapTargets` and `BrutalTypeface`) and still makes the earlier releases' renames, but for 0.4.0's `label` to
`labelText` (and `hint`, `helper`, `error`) on the text field, select, combobox, date pickers and field message:
those names are now the widget slots.

- **Strings to widgets.** Wrap the words in `Text`:
  - `BrutalButton(label: 'Save')`, `.filled` and `.text` become `BrutalButton(child: Text('Save'))`, and
    `BrutalSplitButton(label:)` becomes `child:`.
  - The positional words of `BrutalLink`, `BrutalTag`, `BrutalSectionHeader` and `BrutalFieldLabel` take a
    `Text`; their `text` field is now `label`.
  - `label:` on `BrutalDestination`, `BrutalButtonGroupItem`, `BrutalFloatingButton`, `BrutalMenuItem`,
    `BrutalMenuRow`, `BrutalSegment`, `BrutalSwipeAction`, `BrutalMeter`, `BrutalDialogAction`,
    `BrutalSheetAction`, `BrutalSelectItem`, `BrutalChip` and `BrutalCrumb`; `title:` on `BrutalDisclosure`,
    `BrutalTimelineEntry`, `BrutalNotice`, `BrutalStateView`, `BrutalListTile`, `BrutalAppBar`, `BrutalDialog` and
    `BrutalSheet`; `subtitle:`, `message:`, `time:`, `body:`, `header:` and `footer:` on the same parts;
    `BrutalDescription`'s `term` and `detail`; `BrutalTabBar(tabs:)`, now a `List<Widget>`.
  - Code that read a label back as a string reads the widget: `(item.label as Text).data`.
- **`shadowOffset`** on `BrutalThemeData` and its `copyWith` becomes `shadow: BrutalShadow(offset: Offset(x, x))`;
  `theme.shadowOffset` becomes `theme.shadow.offset`.
- **`brutalFocusInk(colors, background)`** is gone: a copied part reads
  `BrutalTheme.of(context).focusInkOn(background)`.
- **`BrutalMetrics.minBorderWidth`, `.maxBorderWidth`, `.minShadowOffset` and `.maxShadowOffset`** are gone, with
  the bands they set.
- **`BrutalTypeface` is ui_core's `RawTypeface`.** `BrutalTypeface(capHeightFactor:)` becomes
  `RawTypeface(capHeight:)`, `BrutalTypeface.spaceGrotesk` becomes `BrutalThemeData.spaceGrotesk`, and
  `BrutalThemeData.capHeightFactor` is null for a face that gives no cap height. `dart fix --apply` makes these
  moves.
- **`BrutalMotion`'s numbers** (`dampingRatio`, `pressStiffness`, `colorStiffness`, `moveStiffness` and
  `overlayStiffness`) are now the theme's motion: read `BrutalTheme.of(context).motion.press` (or `.color`,
  `.move`, `.overlay`), a `RawMotion`. `AnimatedBrutalSurface(stiffness: s)` becomes
  `motion: RawMotion.spring(dampingRatio: 1, stiffness: s)`, and leaving it out takes the theme's press.
- **ui_core 2.0.** Code that uses ui_core's own types beside Brutal moves with it: ui_core's CHANGELOG has its own
  "Moving from 1.x".
- **`BrutalTheme.tapTargets`** is gone: read `BrutalTheme.of(context).tapTargets`, which each theme carries. `dart fix
  --apply` moves a read of the constant to `RawTapTargets.fallback`, the targets a theme that names none takes.

## 1.0.0

- **1.0.** Brutal's API is stable: from 1.0.0 a change that breaks an app comes only in a major release. This release
  needs ui_core 1.0.1, whose API is stable too.
- **`BrutalApp`: Brutal's own app widget**, on Flutter's `WidgetsApp` as `CupertinoApp` is, with its parameters
  (`home`, `routes`, `BrutalApp.router`, `locale`, `builder` and the rest) and Brutal's own: `theme`,
  `darkTheme`, `palette`, `brightness` (null follows the device) and `density`. It mounts `BrutalHost`, gives
  every route Brutal's page change (`BrutalPageRoute`, now public, for `Navigator.push`), Brutal's scroll bar, the
  default text style, ui_core's words, the direction of the app's language, and the Material and Cupertino words a
  text field's menu reads. An app needs no MaterialApp and no material_ui import: the README installs `brutal_ui`
  alone. `MaterialApp`, `CupertinoApp` or `WidgetsApp` with `BrutalHost` in its `builder` works as before.
- **A tree row grows with its words.** At large text a `BrutalTree` row was as tall as at 100%, and the words'
  descenders were cut; the row's height (`minimumSize`, or the theme's) is now its height at the words' own size,
  and it grows with them, keeping the room above and below them. At 100% nothing moves.
- **A tree row is marked from its own indent.** A chosen row's ink plate and a focused row's bar start past its
  parents' guides, which run whole down the tree in their muted ink; before, the guides crossed the plate in paper and
  the bar crossed the guides.
- **One scroll bar, Brutal's.** `BrutalScrollBehavior`, which `BrutalTheme` installs, gives an app's own scroll
  views Brutal's solid bar in its muted ink on a desktop, never Material's bar or Flutter's grey one, under any app widget.
- **One palette and your own.** The package carries Brutal's own palette, `BrutalThemeData.defaultPalette`, and the
  ways to build yours: `BrutalThemeData.from(signal:)` for a brand's signal, `BrutalColors.light()` or `.dark()`
  with `copyWith` for every colour, and `BrutalThemeData.fromPalette` for an app's own `RawNamedPalette`s in a
  palette menu. The five other palettes (poster, zine, riso, blueprint, acid) are code to copy on the docs site; the
  suite keeps checking them as custom palettes. The README's Palettes section is now Colour.
- **Icons are widgets**, as Flutter's `NavigationDestination` and `MenuItemButton` take them:
  `BrutalDestination(icon:, selectedIcon:)`, `BrutalShellAction.icon`, `BrutalChip.icon`, `BrutalMenuItem.icon`,
  `BrutalSwipeAction.icon`, `BrutalTree(iconOf:)`, `BrutalButtonGroupItem.icon`, `BrutalToggleGroup(iconOf:)`,
  `BrutalCommand.icon`, `BrutalSheetAction.icon` and `BrutalFieldButton.icon` take a `Widget` (an `Icon`, an
  image, a mark of the app's own), drawn at the part's icon size in its ink. `BrutalDestination.selectedIcon` stands
  in for the chosen place.
- **The shell takes destinations.** `BrutalAppShell(destinations:)` takes `BrutalDestination`s, as the bar, the
  rail and the side list do, and `brand` is a widget: `BrutalBrand('Shelf')` sets an app's name as the shell did.
  `BrutalTab`, the host library's list of places, keeps its `IconData`.
- **`BrutalAxesChart`** is public: the line, bar and area charts' frame (axes, ticks, grid and their words), to
  draw a chart of your own on Brutal's axes.
- **A frequent control never lags a finger.** A thumb, an indicator or a check now settles within 150 ms
  (`BrutalMotion.moveStiffness` 900 to 2200), and so does a colour's change (`colorStiffness` 1200 to 2400), as a
  press already did; the suite holds all three.
- **A toast stays long enough to act on.** `showBrutalToast` stands 4 seconds, 10 with an action (time to reach its
  key), unless given a `duration`; `persist: true` keeps it until it is dismissed.
- **`BrutalColorPicker.onChanged` is nullable**: null disables the picker, as it does the other controls.
- **Lit and chosen rows keep their words at 4.5:1**, by day and by night, in a list, a tree, a table, a menu and a
  select's options, and a bare `Text` under `BrutalApp` reads in the theme's ink on the page; the suite holds both.
- **A palette swatch.** `BrutalPaletteSwatch(palette)` draws `BrutalThemeData.defaultPalette` (or an app's own
  `RawNamedPalette`) beside its name in a settings choice: its signal, lead block and page as flat stripes in one
  square, as they show by day or by night, ruled in the ink of the words beside it. That rule is the ambient
  `IconTheme`'s colour: ink on a page, a menu or a segment, paper on a chosen (inked) row. So the swatch keeps its edge
  on every ground, however close its page stripe is to that ground. It takes an icon's size where it stands, so it goes
  in a `BrutalListTile`'s `leading`, a menu row or a segment, and a screen reader hears the name beside it. The
  example's settings and the gallery's palettes use it.
- **The text input types come with the main library.** It re-exports `SmartDashesType`, `SmartQuotesType`,
  `TextCapitalization`, `TextInputAction` and `TextInputType` from `package:flutter/services.dart`, as material_ui's
  and cupertino_ui's text fields do: a field's `textCapitalization` or `textInputAction` no longer needs a services
  import. A file that imported services for these alone may drop that import (`unnecessary_import`).
- **Words in the reader's language.** A part's own words were English defaults typed `String`. Each is now
  `String?`: null says ui_core's `RawWidgetsLocalizations` word in the app's language, and words given show as given.
  `BrutalSearchField.hintText` ("Search") and `.clearLabel` ("Clear"; was "Clear search"),
  `BrutalCombobox.emptyText` ("No results"; was "Nothing matches"), `BrutalCommandPalette.hintText` and
  `showBrutalCommandPalette(hintText:)` ("Search"; were "Type a command or search"), its `emptyText` ("No results";
  was "No commands match"), `BrutalDataTable.emptyText` ("No results"; was "Nothing to show"),
  `BrutalSplitView.semanticLabel` ("Resize"; was "Resize the panes"), `BrutalDatePicker.hintText` and
  `BrutalDateRangePicker.hintText` ("Select date"; were "Choose a date" and "Choose dates") and
  `showBrutalActionSheet(cancelLabel:)` ("Cancel"). Words that had no parameter come from the reader's words too: a
  carousel's previous and next keys ("Previous page", "Next page"; were "Previous slide" and "Next slide"), a tag's and
  a file's remove key ("Remove", then its name) and a file's size and progress, in the reader's digits ("42% · 1.4 MB";
  was "42% of 1.4 MB").
- **Words ui_core has none for come from `BrutalLocalizations`**, English by default, which an app in another language
  gives through its `localizationsDelegates`: a file drop's call to action (`chooseFileLabel`, "Choose a file"; new
  `BrutalFileDrop.buttonLabel` over it), the shell action's name when the app gives none (`newActionTooltip`, "New"),
  a breadcrumb's and a pagination's group names (`breadcrumbLabel`, `paginationLabel`; new `semanticLabel` on
  `BrutalBreadcrumb` and `BrutalPagination` over them) and a data table's select-the-page box (`selectPageLabel`). They
  were English in every app.
- Every choice control announces as ui_core's `RawSegmentedButton` does, and a test holds each to it: a segmented
  button and a one-choice toggle group read as radios in a group (checked, one of a mutually exclusive group), a
  many-choice toggle group and a chip as toggle buttons (selected or not).
- **A tap reaches what a screen reader outlines.** A press anywhere in the stepper's number cell, over or under the
  figures, puts the caret in it (it reached the figures' line alone, under a finger's 40 by 40), and a press anywhere
  in the tag input's entry, its inset included, types in it.
- **Breaking:** `BrutalFormat` is gone. Its days, months and figures were English in every app, and no part of
  Brutal wrote through it: every part writes its days and figures through the reader's words. An app uses those
  (`RawWidgetsLocalizations.of(context)`) in its place, as below.
- **Breaking:** the words above that were `String` are `String?`. Passing words is unchanged; code that reads one of
  these fields handles null.
- **Breaking: icons are widgets** (above): write `icon: Icon(LucideIcons.house)` where it said
  `icon: LucideIcons.house`.
- **Breaking: `BrutalAppShell(tabs:)` is `destinations:`** (`BrutalDestination`s), and `brand` is a `Widget?`.
- **Breaking: the main library is the parts an app places.** The five palettes, a page generator's glue
  (`BrutalInput`, `BrutalLoadingState`, `BrutalErrorState`) and `BrutalInsetFocusPainter` (now in
  `brutal_parts.dart`) leave it; `BrutalThemeData.raw`, `BrutalColors.lime` (`lead`'s old name),
  `showBrutalBottomSheet`, `BrutalBlock.debugLabel` and `BrutalChromeMetrics.margin` are gone. "Moving from 0.8"
  lists each with what to use instead.
- **Breaking:** `showBrutalToast(duration: null)` is the default time (`persist: true` keeps a toast), and
  `BrutalColorPicker.onChanged` is nullable.

### Moving from 0.8

1. Raise the constraint to `brutal_ui: ^1.0.0`, and `ui_core: ^1.0.1` where the app names ui_core itself.
2. An app on `MaterialApp` with `BrutalHost` in its `builder` may move to `BrutalApp` (the same parameters, and
   `theme`, `darkTheme`, `palette`, `brightness`, `density`) and drop material_ui; it need not.
3. An app in a language other than English gives Brutal's own words: a `LocalizationsDelegate<BrutalLocalizations>`
   whose class overrides `chooseFileLabel`, `newActionTooltip`, `breadcrumbLabel`, `paginationLabel`,
   `selectPageLabel` and `rowCount`.
4. Replace `BrutalFormat` with the reader's words, `final words = RawWidgetsLocalizations.of(context);`:
   `BrutalFormat.day` → `words.formatFullDate`, `.date` and `.dayShort` → `words.formatMediumDate`, `.month` →
   `words.formatMonthYear`, `.time(at)` → `words.formatTimeOfDay(RawTimeOfDay.fromDateTime(at))`, `.count` → `words.formatDecimal`, `.sum` →
   `words.formatDecimal(amount, fractionDigits: 2)`. `dayWord`, `badge` and `length` have no ui_core word: write them
   in the app's own language. `dart analyze` names each use.
5. A test that found a part by an old English default finds the reader's word: "Select date" (was "Choose a date"
   and "Choose dates"), "No results" (was "Nothing matches", "No commands match" and "Nothing to show"), "Search"
   (was "Type a command or search"), "Clear" (was "Clear search"), "Previous page" and "Next page" (were "Previous
   slide" and "Next slide").
6. A file that imported `package:flutter/services.dart` only for the text input types may drop it.
7. The palettes: `BrutalThemeData.presets`, `BrutalThemeData.palettes`, `BrutalThemeData.preset(name, brightness)`
   and `BrutalThemeData.raw(brightness)` are gone. Brutal's own is `BrutalThemeData.defaultPalette`,
   `BrutalThemeData.light()`/`.dark()` and `BrutalColors.light()`/`.dark()`. For poster, zine, riso, blueprint or
   acid, copy its `BrutalColors` from the docs site and pass `BrutalThemeData(colors:)` by day and by night to
   `BrutalApp(theme:, darkTheme:)`; a stored palette id the app no longer offers falls back to
   `BrutalThemeData.defaultPalette`.
8. `BrutalColors.lime`, `lead`'s deprecated old name, is gone: read and give `lead`.
9. An icon given to a destination, the shell's action, a chip, a menu item, a swipe action, a button group item, a
   command, a sheet action or a field's key is a widget: write `icon: Icon(LucideIcons.sun)` where it said
   `icon: LucideIcons.sun`, and `iconOf: (node) => Icon(node.glyph)` for a tree or a toggle group.
10. `BrutalAppShell(tabs: [BrutalTab(icon:, label:)], brand: 'Shelf')` is
    `BrutalAppShell(destinations: [BrutalDestination(icon: Icon(...), label:)], brand: const BrutalBrand('Shelf'))`.
11. `showBrutalBottomSheet(child:)` is `showBrutalSheet(builder: (context) => BrutalSheet(title:, child:))`.
12. `BrutalInput`, `BrutalLoadingState` and `BrutalErrorState` are gone: write `BrutalTextField`,
    `BrutalStateView(state: BrutalState.loading)` and `BrutalStateView(state: BrutalState.error, ...)`.
13. `BrutalBlock(debugLabel:)` is gone: `semanticLabel` names a block. `BrutalChromeMetrics.margin` is gone: a
    page's margin is `BrutalSpacing.pageMargin(width)`.
14. `BrutalInsetFocusPainter` is in `package:brutal_ui/brutal_parts.dart`; import it where a copied part names it.
15. `showBrutalToast(duration: null)` kept a toast until dismissed; write `persist: true`.
16. `BrutalColorPicker(onChanged:)` is nullable; code that reads the field handles null.

## 0.8.0

- **Requires ui_core 0.9.0**, the release that fixes ui_core's API for 1.0. The ui_core names this library passes on
  follow it: `RawRadioGroupTraversal` (was `RadioGroupKeyboardFix`), `RawTooltipFocusTrigger` (was
  `RawTooltipFocusFix`), `RawTapTargetPadding` (was `TapTargetPadding`), `RawRoutePresentation` and
  `RawRoutePresentationScope` (were `RoutePresentation` and `RoutePresentationScope`), `RawForm(onSubmitted:)` (was
  `onSubmit:`) and `RawFocusShown.onFocusChange` (was `focused`); a split button's and a scroll area's builders take
  ui_core's details. ui_core's CHANGELOG lists the rest. The README's and the example's forms say `onSubmitted`.
- Zine's danger by night is a crimson (`#FF4D6D`), apart from its coral signal, where the two reds stood a step apart;
  black words on it read at 6.5:1. The other palettes are unchanged.
- **One import draws an app**: `package:brutal_ui/brutal_ui.dart` carries Flutter's widgets library
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do, so a page needs no import of its own for
  `Widget`, `StatelessWidget` or `Text`.
- **`brutal_parts.dart` and `brutal_host.dart` follow semantic versioning** with the main library, as ui_core
  0.9.0's `host.dart` and `inventory.dart` do: a component copied out on the parts library keeps building on every
  0.8.x.

### Moving from 0.7

1. Raise the constraint to `brutal_ui: ^0.8.0` and run `dart fix --apply`: it renames ui_core's five classes,
   `RawForm(onSubmit:)` and `RawFocusShown.focused` where a file imports `brutal_ui.dart` or `brutal_parts.dart`.
   ui_core's "Moving from 0.8" lists what it leaves to you (a name in a `show` list, a `const` creation, a builder of
   your own on `RawSplitButton` or `RawScrollArea`).
2. A file that imports `package:flutter/widgets.dart` beside `brutal_ui.dart` may drop it: the analyzer calls it
   unnecessary (`unnecessary_import`).

## 0.7.2

- Requires ui_core 0.8.7: a bottom sheet opened over `BrutalAppShell` ends at the top of its tab bar, where it ran to the screen's foot and covered the bar. The bar stays under the veil and a tap on it closes the sheet. The gallery's filter scene at 390 shows it.
- `brutalLoadFonts` loads Lucide, the icon font Brutal's parts draw their glyphs from, as well as Space Grotesk, so on the web a glyph never comes up as an empty box until a reload.
- `BrutalTextField`'s doc says what a form's `reset()` does with it: it hides the field's error and leaves its text, as the controller is never written to. To empty a form, call `reset()` and then clear the controllers.
- The README gives one list of localization delegates, `RawWidgetsLocalizations.delegate` (30 languages) and material_ui's `GlobalMaterialLocalizations.delegates` with `RawWidgetsLocalizations.supportedLocales`, and says an app on material_ui needs no `flutter_localizations`. The example says the same. The form example empties the form after a save, and the README says what a field's `autovalidateMode` does.

## 0.7.1

- Requires ui_core 0.8.6.
- A date field writes its day as the app's language writes a date in a field (`RawWidgetsLocalizations.formatMediumDate`): "Oct 2, 2026" in English, "2 Oct 2026" in British English. It wrote the whole day out, "Friday, 2 October 2026", where the docs said a medium date. The README's dates and the example's follow the app's language too; `BrutalFormat.date` stays English, day first.
- `BrutalColors.lead` names the lead block's colour, which a palette recolours (peach in Zine, yellow in Riso). `lime` is its deprecated old name and still answers as the same colour; `dart fix --apply` moves a caller to `lead` in `BrutalColors`, its `copyWith` and `BrutalThemeData.from`.
- `BrutalHost.density` holds by day and by night, over the palette's presets and an app's own themes, so an app no longer rebuilds both themes for a density.
- A chosen cell's ink meets the rules beside it with no seam of the page between, where cells fall on fractions of a pixel: a phone's bar split three ways at 2x and 2.625x, the places across the top, a segmented button across its column. The rules stand over the cells and a chosen cell's fill runs on under them; a bar's rules and the rule across it share no pixel either.
- A list group clips to its own square, and a list tile or a swipe row in it runs to its sides under the frame's rule: a pressed row's ink meets the rule with no seam, a swipe's act reaches the frame's edge, and nothing a row moves shows past the frame. A row's words stand where they stood; any other row stands inside the rule, as before.
- Docs: a style's `shape` and `corners` (ui_core's corners of one part's own) are not taken: every box is square.

## 0.7.0

- Requires ui_core 0.8.2.
- **Breaking:** `BrutalAppShell.action` is a `BrutalShellAction` (icon, tooltip, onPressed, accent), from the main library; it was the host library's `ShellAction`. `BrutalShellAction(icon: const Icon(LucideIcons.plus), tooltip: 'New event', onPressed: (context) => create())` replaces `ShellAction(icon: ..., label: 'New event', onPressed: ...)`.
- **Breaking:** `BrutalPreview` and `BrutalPresentation` move to the host library, `package:brutal_ui/brutal_host.dart` (a page previewed alone, with no router); an app that used them imports it.
- **Breaking:** `brutalContrast` is removed, as 0.6.0 said: `dart fix --apply` moves a caller to `RawPalette.contrastRatio`.
- **Breaking:** `BrutalBlock.label` is `debugLabel`: it only names the block in the keyline check's findings, never drawn or spoken. `dart fix --apply` renames it.
- **Breaking:** `BrutalSelect.maxWideWidth` is removed: a select takes its column's width at every width, as a text field does (it stood at most 320 wide from 600 up), so a form's fields stand on one edge.
- `BrutalAppShell` stands on ui_core's `RawAdaptiveShell` at every width: the bar under 600, the rail to 1024, the side list past it (`modeForWidth` picks others). `BrutalAppShell.branches` keeps a stack per place: a pushed page keeps the rail or the side list while the phone's bar steps away and the act goes, and back pops the place's stack. A screen reader hears the places as tabs.
- `BrutalHost.palette` builds both appearances from one of `BrutalThemeData.palettes`, the six presets as ui_core's `RawNamedPalette`s (id, label, and the signal, lead block and page as swatches by day and by night) for an app's palette picker. A new palette or appearance blends: `BrutalHost` animates the theme (it snapped).
- On a desktop the app bar's title and `BrutalScreen`'s footer stand on the page's column (1200 at most, centred past it), where the body starts; they stood at the window's edges.
- `BrutalAppBar(large: true)` keeps its one 56 px row, its headline in it, so its rule meets the rule under a rail's or a side list's head; it stood an empty 56 px row over a second band. The headline grows with text to 1.6 times, the most the row holds.
- `BrutalTextField` takes `validator`, `onSaved` and `autovalidateMode`, as `TextFormField` does: in a `RawForm` (or a `Form`) it checks with the form, its error under it in red, and takes the focus when it is the first one wrong.
- A slider's and a range slider's track meet the column's edges, the ink running to the thumbs' centres (the track stopped half a thumb in).
- A field's hint is drawn in the off grey, a step lighter than help, so it never reads as a typed value: at least 4.5:1 on the box and 2.5:1 from typed words in every palette.
- `BrutalFormat.date`: one medium date with the year, "14 Nov 2026". `BrutalDatePicker` writes its day so (it wrote the day without the year).
- `BrutalNotice.fillOf`: a notice's lead-cell colour for its tone. A success and a warning keep the look's own lime and orange in every palette, told apart from each other and from the ink (in Blueprint both were blue); `BrutalStateView`'s success reads it too.
- A `BrutalListTile`'s `leading` is decoration, out of the row's name: a `BrutalAvatar` there no longer says the title twice. The row's name reads its status tag, and a control at its end keeps its own node.
- A chip's, a segment's and a button's glyph grow with the words beside it; a `BrutalAvatar` grows with text up to twice its side, its letters inside.
- `BrutalShellAction.tooltip` names the act in its tooltip and to a screen reader.
- A phone bar's name that is too long for its cell shrinks to it a tight step clear of its sides (an Arabic "الإعدادات" touched them).
- The example is an app to copy (`example/lib/main.dart`, Shelf): `BrutalHost` with light, dark or the platform's appearance and a palette, `BrutalAppShell.branches` with three places, a list that pushes a page and its dialog, a form that checks its fields with a date, and settings, in the device's language; on a desk its list and form keep to one column 720 wide. The gallery (Admit and every part's page) runs with `flutter run -t lib/gallery.dart`.
- The README builds an app: the install line names `lucide_icons_flutter` beside `material_ui`; `BrutalHost` as the one mount, a list and its page, a dialog that pops with its answer, a checked form with a date, the palette picker and `BrutalAppShell.branches`; a Building blocks table; density stated. Every Dart block in it compiles as written (ui_core_test's `DesignReadmeCheck`).

## 0.6.1

- Requires ui_core 0.7.2.
- An app's face behind the bundled Space Grotesk (an Arabic or CJK face in `BrutalTypeface.fallback`) draws the glyphs Space Grotesk lacks. Fallbacks are named as they are registered: an app's faces as it names them, a package's as `packages/<package>/<family>`. Before, they were read as faces of the typeface's own package (`packages/brutal_ui/Noto Sans Arabic`), which no app registers, so the platform's face drew those glyphs.
- `BrutalThemeData.copyWith(typeface:)` keeps the typeface's fallback when its family is the theme's own. Before, it dropped it, while `BrutalThemeData.light(typeface:)` kept it.

## 0.6.0

- Requires ui_core 0.7.1.
- Touch targets are 40 by 40 under a finger (they were 48) and 24 by 24 under a pointer; `BrutalChromeMetrics.touchTarget` is 40. Sliders stand 40 tall; a calendar's week stands 44 under a finger (it was 48).
- `BrutalTagInput` and `BrutalBreadcrumb` wrap in ui_core's `RawChipGroup`: the targets meet between the lines, which stand the look's spacing apart. A tag's remove key is 40 by 40.
- Six palettes, each designed by day and by night: `BrutalThemeData.presets` is `raw` (the default), `poster`, `zine`, `riso`, `blueprint` and `acid`; `BrutalThemeData.preset(name, brightness)` takes one.
- `BrutalThemeData.from`: an unnamed `lime` (the lead block) takes the signal's hue, its black words at 4.5:1. The signal keeps its colour under black or white words, as before.
- The focus ink is the signal's nearest tone that holds 3:1 on its ground.
- `brutalContrast` is deprecated: use `RawPalette.contrastRatio`. It goes in 0.7.0.

## 0.5.3

- `BrutalTimePicker`'s wheels keep hours before minutes, left to right, under a right-to-left `Directionality` too, as Material's time picker keeps them and as the time reads in a line of text ("٠٩:٠٥"). In Arabic the hour's wheel stood on the right. Left-to-right drawing is unchanged.
- `BrutalPagination` shows a page where its ellipsis would have stood for that one page alone: on a phone, page 3 of 12 reads 1 2 3 … 12, not 1 … 3 … 12. A gap of two pages or more keeps its ellipsis.

## 0.5.2

- Requires ui_core 0.6.1.
- `BrutalTimePicker`'s wheels write the hours and minutes in the app's digits on the locale's 24-hour clock, through ui_core's `formatHour` and `formatMinute` (`RawTimeFormatting`), as Material's time picker does: in Arabic 09 and 05 read ٠٩ and ٠٥, in Persian ۹ and ۰۵. They were written in Western digits in every language. English reads as before.
- `BrutalPagination` writes its pages, and "3 / 12" where it is too narrow for its keys, in the app's digits (ui_core's `formatDecimal`), as its spoken words already did.
- `BrutalDateRangePicker`'s field writes a span's days in the app's digits, as it already wrote the month and year: in Arabic "١٤ – ٢٠ نوفمبر ٢٠٢٦", where it read "14 – 20 نوفمبر ٢٠٢٦".

## 0.5.1

- `BrutalDatePicker`'s and `BrutalDateRangePicker`'s calendar drops in a panel of its own, as a menu does: the look's rule round the panel's fill on the hard ink shadow, the month's ruled table inside at the look's medium inset. It still meets its field on the field's rule, edge to edge with a phone's field, and stands 360 wide from a wide field's start (a span's two months at least 628). A popover over a form reads as one surface standing over it. In 0.5.0 the month's table was its only frame: on a phone, a calendar that opened above its field ended partway into the field above it, with a strip of half-cut words over its top rule.
- A toast stands above `BrutalScreen`'s `footer` (ui_core's `RawToasterKeepClear`), as a `Scaffold` keeps a snackbar above its persistent footer buttons. It stood over the page's one action.

## 0.5.0

- Requires ui_core 0.6.0 (and ui_core_test 0.4.0 in tests).
- Types take ui_core 0.6.0's names: each `style` parameter and the theme's style fields are a `RawStyle` (it was `DesignStyle`), the charts' `valueFormat` a `RawChartValueFormat` and their `painter` a `RawStyleOf`, `BrutalThemeData.density` a `RawDensity`, `BrutalTheme.tapTargets` a `RawTapTargets` and `BrutalInventory.registry` a `RawInventory`; `BrutalTreeController` extends `RawTreeController`. ui_core keeps each old name but `DesignInventory` as a deprecated alias of the same type, and `dart fix --apply` moves them all.
- Under a finger a calendar's day stands 48 tall, the look's tap floor, so each day's face fills the tap target ui_core 0.6.0 gives it and the rules between the weeks meet; under a pointer it stays 44. At 44 the weeks stood apart, each rule broken by a strip of the page, and on a phone's fractional pixel ratio a white pixel showed beside the chosen day.
- A calendar's rules run a device pixel on under the next cell's, and a chosen day's fill under its own rules, so on a phone's fractional pixel ratio the chosen day, a span's ends and the rules round them meet with nothing of the page between, by day and by night. Where a column fell on a fraction of a pixel, a grey line ran down each side of the chosen day.
- A calendar writes its days in the app's digits (`RawCalendarDayDetails.label`), as Material's does: in Arabic the 20th reads ٢٠, not 20.
- `BrutalDatePicker`'s and `BrutalDateRangePicker`'s calendar meets its field on the field's own rule, below it or above it, its ruled table the only frame on the hard shadow. It stood 4 off the field in a padded frame of its own.
- Under a field more than half again the calendar's own width (360 a month) the calendar stands at its own width from the field's start, as Material's docked date picker does; under a phone's field it stays edge to edge with it. On a desk window it spread the field's whole width, over the form's actions.
- `BrutalMenuBar` spans the width it is given, its menus from the start, as a desk app's menu bar spans its window; a rule closes each menu but the last where it meets the bar's end rule. It hugged its menus, and the last menu's rule stood doubled against the bar's own.
- Keyboard focus marks a field's lower edge in the look's accent, as on `BrutalTextField`: `BrutalDatePicker`, `BrutalDateRangePicker`, `BrutalSelect`, `BrutalInputGroup`, `BrutalCodeField`, `BrutalTagInput`, `BrutalFileDrop` and `BrutalLink`, and a calendar's keyed day and turns, as a segmented button's cells. They marked it in ink (paper on ink): an open date field's bar read as another kind of mark than a combobox's, and a calendar's keyed day as today's underline.
- Where a `BrutalTagInput`'s entry takes a line of its own under the tags, it reaches the look's 48 tap floor. It reached 46.

## 0.4.1

- `BrutalDatePicker`'s and `BrutalDateRangePicker`'s calendar stands as wide as its field, edge to edge with it, as a select's list does, on a phone and on a wide window. It stood a fixed width: about 10 narrower than a phone's field, and about half as wide as a wide one.
- The calendar's header is a row of its day grid: the arrows are each a day's column wide and the month's name spans the five between, every rule on the grid's rules. The arrows stood a fixed width, off the columns below.
- A `BrutalCombobox`'s and a `BrutalTagInput`'s suggestions meet the field on one rule, below it or above it, as a select's list meets its button. They stacked two rules (4 px of ink) where they met.
- A toast stands as every raised Brutal surface does: a paper face in the ink rule, on the look's hard ink shadow, clear of the tab bar. It stood flat, an ink band. A focused toast's bar now shows on the shadow.

## 0.4.0

- Needs ui_core 0.5.1.
- **Breaking:** parameters and fields take the names Flutter's widgets give the same jobs. `dart fix --apply` moves each call and read below; the old names are gone.
- Fields: `label`, `hint`, `helper` and `error` are `labelText`, `hintText`, `helperText` and `errorText`, as on `InputDecoration`: `BrutalTextField`, `BrutalInput`, `BrutalSearchField`, `BrutalPasswordField`, `BrutalInputGroup`, `BrutalCodeField`, `BrutalSelect`, `BrutalCombobox`, `BrutalTagInput`, `BrutalDatePicker`, `BrutalDateRangePicker`, `BrutalFileDrop`, `BrutalFieldMessage`, `BrutalCommandPalette` and `showBrutalCommandPalette`.
- `BrutalCombobox` and `BrutalTagInput`: `labelOf` is `displayStringForOption`, as on `Autocomplete`.
- `BrutalHost` and `BrutalPreview`: `light` and `dark` are `theme` and `darkTheme`, as on `MaterialApp`. `BrutalPreview.activeIndex` is `selectedIndex`.
- `BrutalAppShell`, `BrutalScaffold`, `BrutalNavigationBar`, `BrutalNavigationRail` and `BrutalSideNavigation`: `onSelected` is `onDestinationSelected`, as on `NavigationBar`. `BrutalTabBar.onSelected` is `onTap`, as on `TabBar`.
- `BrutalDialogAction`: `primary` and `destructive` are `isDefaultAction` and `isDestructiveAction`, as on `CupertinoDialogAction`. `BrutalListTile.destructive` and `BrutalSwipeAction.destructive` are `isDestructiveAction`, as on the look's buttons and menu items.
- `BrutalIconButton.selected` is `isSelected` (`IconButton`), `BrutalDisclosure.onChanged` is `onExpansionChanged` (`ExpansionTile`), `BrutalStepProgress.current` is `currentStep` (`Stepper`), and `BrutalBadge.max` is `maxCount` (`Badge.count`).
- `BrutalPageDots`: `count`, `index` and `onChanged` are `pageCount`, `page` and `onPageChanged`, the names `BrutalPagination` takes. `BrutalPagination.onChanged` is `onPageChanged` (`PageView`).
- `BrutalTextTheme.of` is `BrutalTextTheme.from`: in Flutter, `of` looks a value up from a `BuildContext`.
- **Breaking:** `BrutalLineChart`, `BrutalAreaChart` and `BrutalBarChart` take ui_core's `valueFormat` in place of `valueLabel`, which is gone (no fix moves it: the two are different kinds of value). For `valueLabel: (v) => '${v.round()} h'`, pass `valueFormat: const DesignChartValueFormat(suffix: ' h', fractionDigits: 0)`, or `DesignChartValueFormat.custom` for words of your own. The format writes the value axis, the read-out and what a screen reader hears in the reader's language, and the axis stands as wide as its widest label at the reader's text size.
- A field's label, help and error (`BrutalTextField`, `BrutalPasswordField`, `BrutalInputGroup`, `BrutalCodeField`, `BrutalSelect`, `BrutalCombobox`, `BrutalTagInput`, `BrutalDatePicker`, `BrutalDateRangePicker`) are read through ui_core's `RawInputDecorator`: a screen reader hears them on the field itself, its help and then its error, and hears an error when it comes. Before, the help and the error were loose words after the field.
- `BrutalCombobox`'s and `BrutalTagInput`'s text input reads as expanded while its list shows and collapsed once it closes, as a combo box does; the combobox's mark turns over with the list.
- A `BrutalDialog`'s actions are laid out by ui_core's `RawActionBar`: side by side in equal cells while every action's words fit its cell, else one above another, each the dialog's width, the main action on top.
- At large text on a phone a `BrutalInputGroup`'s add-ons wrap their words within a quarter of the row each, a `BrutalMenuBar` wider than the screen scrolls along, and a `BrutalSplitButton`'s main half gives way (its words end in an ellipsis) before its menu half. Before, each ran off the screen's edge.
- On a phone a toast stands above `BrutalScaffold`'s tab bar: ui_core 0.5.0's `DesignAdaptiveShell` keeps its navigation clear of the toaster. It used to cover the bar.

## 0.3.1

- Needs ui_core 0.4.1.
- `BrutalDatePicker` and `BrutalDateRangePicker` open their calendar where the whole month fits: below while below holds it, else above. Before, a field low on a phone opened it below in the room left, the month cut off at its second week.
- `BrutalScaffold`'s body keeps its children's semantics nodes apart, so a navigator in it (a router's shell) keeps its page's node when a list opens over the page. On the web a combobox on such a page lost the focus its first tap gave it, and took a second tap.
- `BrutalCombobox` ends in `BrutalSelect`'s mark, the solid triangle, at the same place, instead of two chevrons, so the two read as one kind of field.
- In a combobox's list, a menu, a menu bar, a command palette, a tag input's list and a split button's menu, the row the keys are on is marked in the row's own ink, rather than in the signal orange that marks a screen's main action.
- In those lists and a select's, the row the keys or the pointer are on is ruled round inside its edges. Before, a bar along its foot alone read, on a list's last row, as the panel's bottom rule doubled.
- A control in the `trailing` of a selected or pressed `BrutalListTile` (a ⋯ button, say) turns over with the row: paper on the inked row. Before, it drew in ink on ink.
- A `BrutalSegmentedButton` that hugs its words stands on whole pixels, so its rules are crisp. Before, a chosen cell could show a grey seam inside its rules, and the end rule was soft.
- `BrutalSegmentedButton`, `BrutalStepper`, `BrutalTabBar`, `BrutalStepProgress` and `BrutalTable` measure their words again when a face arrives after the first frame (on the web, Space Grotesk, or the face for Arabic). Before, they kept widths measured in the stand-in face, so a segment or a tab could clip its words or leave a gap. A chart's axes are redrawn then too.
- `BrutalLineChart`, `BrutalAreaChart` and `BrutalBarChart` take a `valueLabel`: the words for a value with its unit (`(v) => '${v.round()} h'`), on the value axis and in what a screen reader hears.
- A chart whose values are all 0 counts its axis 0 and 1, rather than 0.0, 0.2 … 1.0.
- When a `BrutalDialog`'s actions stack (at large text, or where one's words don't fit its cell), the main action, the last, stands on top and the others under it, as Material's dialog's actions overflow. Before, the main action stood at the foot.

## 0.3.0

- **Breaking:** stands on ui_core 0.4.0. Flutter 3.47 or later, as before.
- **Renamed:** the ui_core types in this package's API take ui_core 0.4.0's `Raw` names. For example, `BrutalDataColumn` extends `RawDataColumn`, and `BrutalTableController` extends `RawDataTableController`. The old names still work as deprecated typedefs, and `dart fix --apply` renames them.
- `BrutalRadio` is built on Flutter's `RawRadio`. Put a set in Flutter's `RadioGroup`, with ui_core's `RadioGroupKeyboardFix` round the radios. Inside a group, a radio takes the group's choice, and `enabled: false` turns it off. On its own, a radio still reads `groupValue` and calls `onChanged`.
- `BrutalSegmentedButton`'s cells are the radios of a Flutter `RadioGroup`. The keys work as before, Home and End included.
- As with Flutter's radios, a press, Enter or Space on the chosen radio or segment keeps it chosen and no longer calls `onChanged`. A radio shows hover and focus while focus highlights are traditional (on a desktop, or once a mouse or a key was used), so its focus also shows after a mouse click. On iOS and macOS an unchosen radio reads as not selected.
- A selected `BrutalChip` reads to a screen reader as a selected button, as a filter chip does, rather than as a switch.
- `BrutalTooltip` is built on Flutter's `RawTooltip`. It shows on hover after half a second, on keyboard focus and on a long press, and fades on the look's spring, as before. Run the pointer along a row of controls, and each tip waits its turn, as Flutter's do. Before, the next tip showed at once. A press hides a tip the pointer brought, as Flutter's do; before, the tip stayed while the control was held.

## 0.2.3

- Stands on ui_core 0.3.4.
- Keyboard focus marks one edge of a control with a solid accent block.
- A disabled checkbox with a validation error keeps a warning square beside it.
- The slider thumb sinks on pointer down and rises after release or cancellation.
- `BrutalSegmentedButton` is one radio group, as Flutter's `RadioGroup` is: Tab stops once, on the chosen cell, and the arrow keys move the choice, wrapping at the ends and moving on with Left in right-to-left text. Home and End still choose the first and last cell. A screen reader hears each cell as a checked or unchecked radio.
- `BrutalRadio`'s documentation shows how to group a set with ui_core's `DesignRadioGroup`, passing the group's node to `focusNode`. The example app's radios are grouped that way.

## 0.2.2

- `BrutalFormField.mergeSemantics` is now `bool?` and defaults to null: ui_core's field decides from the child. A child with one control, such as a switch, a checkbox or a slider, is one node named by the field's label. A child with several controls, such as segments, chips, radios or a stepper's buttons and number, keeps each control's own node, so a screen reader's double tap, or a click on the web with semantics on, reaches the control under it. The label names the group and is read once. Previously the default merged a group into one node, so a tap through the semantics tree reached only its first control and a stepper's tap did nothing. Pass `true` to keep the old merge or `false` to always name the child as a group. Needs ui_core 0.3.2.
- Wheels (the time picker's and `BrutalWheelPicker`'s) keep their rows' size at any text size, as Cupertino's do, so a larger figure no longer cuts its neighbours.
- Tables never break a figure or a word. Each column is at least as wide as its widest number or word at the current text size, so a time reads 19:30 and a price £18.00, and the table scrolls sideways when they don't fit, as Material's data table does.
- Button groups and the calendar grow their words with the system text size up to twice their size, as Material's time picker and calendar do, so a toolbar's 100% and a two-digit day stay inside their cells at larger sizes.
- Chips grow with their words at larger text sizes instead of cutting them, as Material's filter chips do.
- The time picker's wheels are named in the reader's language, from ui_core's `DesignLocalizations` (`timePickerHourLabel` and `timePickerMinuteLabel`), so a screen reader says "Stunde" in German and "ساعة" in Arabic. Previously they were "Hour" and "Minute" in English in every locale.

## 0.2.1

- Calendar popovers scroll when the available height is short. The last day of the month stays reachable at large text sizes.
- Step progress displays the steps in a vertical list when their names would be cut off.
- Line, area and bar charts scale the axis labels with the system text size. Category labels stay within the frame and leave space between neighbouring labels.
- Large app bar titles use the available height above the bottom rule. Equal-width tabs and segments keep their full labels when text is enlarged.
- The stepper's number cell fits its widest value at the current text size, and its step cells match its height. Date fields wrap a long date onto a second line instead of cutting it off.
- In Admit, event dates keep both day digits together, the English event count reads in order in right-to-left layouts, and the purchase footer stacks when its price and button cannot share a line.
- In the selection gallery, tapping a checkbox, radio or switch label activates its control.
- Admit validates checkout details and brings the first field that needs attention into view. The saved card is shown by its last four digits.
- Purchased tickets appear in Upcoming with their quantities, prices and a scannable order code. Cancelling removes the order and its code. Undo restores it.
- Account edits carry through to checkout. Signing out hides the account and its tickets until the demo account is opened again.

## 0.2.0

Built on ui_core 0.3.0. Brutal's tooltip, menus, dialog, sheets, tab bar, places, wheels, stepper, rating and chart
axis now take their behaviour from ui_core (its focus, keys, semantics, gestures and springs) and keep Brutal's paint:
they look as they did, and they do more. The breaks below touch only code that named a stepper's cell labels or took a
part for a `StatefulWidget` or a `StatelessWidget`.

### Breaking

- `BrutalStepper.decreaseLabel` and `increaseLabel` are gone. The minus and plus cells are no longer tab stops or
  screen reader nodes: the number is one adjustable field a screen reader steps and names by `semanticLabel`.
- `BrutalTabBar` is a `StatefulWidget` (it holds ui_core's tab controller) and `BrutalMenuPanel` a `StatelessWidget`;
  their constructors are unchanged.
- `showBrutalDialog` pushes ui_core's `DesignDialogRoute` and `showBrutalSheet`, `showBrutalBottomSheet`, the action
  sheet and `BrutalSheetPage` its `DesignBottomSheetRoute`, no longer a `RawDialogRoute`: code that tells them apart by
  the route's type checks for those.

### Behaviour that changes

- `BrutalTooltip` shows at once when the keys bring the focus to its control, the pointer may move onto it, Escape
  hides it, and running the pointer along a row of controls shows each one's at once.
- A menu a pointer opened lights no row, as before, and its surface holds the keys: Down goes to the first row, Up to
  the last.
- A dialog keeps Tab inside it and gives the focus back to what opened it; it and the sheets move on springs with the
  speeds they had (ζ 1, k 700, about 240 ms). A sheet follows a drag down and closes when let go low or flung, its
  body handing the drag over once scrolled to its top.
- `BrutalTabBar` and the places of `BrutalScaffold` and `BrutalAppShell` are each one stop for Tab, on the chosen
  one; the arrows move round them (mirrored right to left), Home and End go to the ends; a tab chooses as the keys
  reach it, a place on Enter or Space. A screen reader hears tabs, and places, with their place ("Past, Tab 2 of 2";
  "Home, Tab 2 of 5", where a place was a button); a desk's side list is the navigation menu. F6 moves between the
  places and the page. The chosen tab's bar grows on the tabs' spring and follows a swipe. A tab that hugs its words
  keeps the room of its words in bold whether chosen or not, so choosing one no longer moves the rules by a pixel.
- A phone's bar of places springs away under a page pushed over the root (`BrutalScaffold.showNavigation`), where it
  was taken out at once.
- `BrutalWheelPicker` and `BrutalTimePicker` take Page Up and Down, Home and End and a typed name, and Left and Right
  move between the time's two wheels; a key, or a tap on a row, turns a wheel to it on a spring. A drag that starts
  on the rule between the time's wheels turns a wheel, where it scrolled the page, and a mouse drag turns them too.
- `BrutalStepper`'s number takes typing in the reader's digits, read on Enter or as the keyboard leaves, clamped to
  `min` and `max`; Up and Down step it, Page Up and Down by ten, and a held cell repeats.
- `BrutalRating` is one tab stop: the arrows step it, End fills it, Home or 0 clears it, a digit sets that many; a
  drag sweeps along it, and a resting pointer inks the cells up to it; a press on the strip's end rule or shadow
  fills it, where it did nothing. A screen reader hears a slider.
- A chart's value axis stands on whole steps of 1, 2 or 5 × 10ⁿ (an axis to 250 is marked every 50, where it was
  62.5), labelled in the reader's numbers, as is the read-out a screen reader hears.
- Right to left the charts are mirrored: the categories and time run from the right, the value axis and its numbers
  stand on the right, a sparkline runs from the right and a pie's slices go round the other way from the top.
- `BrutalPreview`'s app is a semantics container of its own, so a screen reader still meets what the page paints
  before it (its routes' barriers hid it).
- Right to left every hard shadow falls the same way, down and to the left: the kits' raised and floating shadows
  (they fell to the right) and a reordered row's lift, now up and to the right, against its shadow.

### New

- `BrutalCombobox` and `BrutalTagInput` take a `search` that may take time and fail, with `debounceDuration`: the list
  says "Loading" by a small spinner while it runs, and a failed one says so over a "Try again" row that Down reaches.
  `options` is no longer required.
- `BrutalKbd.shortcut(activator)` prints a keyboard shortcut's keys in the platform's order and the reader's words,
  and `BrutalMenuItem.activator` shows one at a menu row's end (`⌘S` on a Mac, `Ctrl+S` elsewhere).

The package gallery includes six screenshots of the Admit example on desktop and mobile.

## 0.1.1

Needs ui_core 0.2.1.

- Reduce Motion on iOS calms Brutal too. Flutter puts iOS's Reduce Motion in dart:ui's
  `AccessibilityFeatures.reduceMotion`, not in `MediaQuery.disableAnimationsOf`, which was all Brutal read, so on an
  iPhone with Reduce Motion on, Brutal's colour changes, theme changes, arrows, tab and page-dot bars and loops still
  ran. Brutal now reads ui_core's `designReduceMotionOf`, which also covers Android's Remove animations and the web's
  `prefers-reduced-motion`. The spinner, the running progress bar and the skeleton stop looping, and when the setting
  changes while one runs, it stops or starts at once.
- A data table's counts under its pages were English whatever the app's language, with no plural form. Each now
  comes from the localizations with its number: the selection's from ui_core's `DesignLocalizations` ("1 item
  selected", "2 items selected"; was "2 selected"), translated in its 30 languages, and the rows' from the new
  `BrutalLocalizations` ("1 row", "2 rows"), English unless an app gives its own through a
  `LocalizationsDelegate<BrutalLocalizations>`.
- From ui_core 0.2.1: a menu or popover its anchor opened gives the focus back to the anchor as it closes, and Home and
  End in a list keep the row they reach in view.

## 0.1.0

- First release. The theme (light and dark, three densities), the surface (the rule, the hard shadow, the press, the
  focus rule) and the everyday parts: `BrutalButton`, `BrutalIconButton`, `BrutalTextField`, `BrutalSelect`,
  `BrutalCheckbox`, `BrutalRadio`, `BrutalSwitch`, `BrutalSegmentedButton`, `BrutalStepper`, `BrutalListGroup`,
  `BrutalListTile`, `BrutalSectionHeader`, `BrutalBlock`, `BrutalTag`, `BrutalAppBar`, `BrutalTabBar`,
  `BrutalNavigationBar`, `BrutalNavigationRail`, `BrutalSideNavigation`, `BrutalScaffold`, `BrutalDialog`,
  `showBrutalBottomSheet` and `BrutalToaster`.
- The app frame: `BrutalHost` (the theme, the toaster and the paper above the navigator), `BrutalScreen` (a page's
  margins, column, bar, footer and keyboard), `BrutalPage` and `BrutalSheetPage`, `BrutalAppShell` with `BrutalTab`s and
  a `BrutalShellAction`, `BrutalLoadingState`, `BrutalErrorState`, `BrutalInput` and `BrutalPreview`.
- Buttons take their words first, as Flutter's text does: `BrutalButton('Save', onPressed: save)`.