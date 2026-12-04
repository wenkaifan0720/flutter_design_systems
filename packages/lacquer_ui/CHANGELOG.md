## 2.1.1

- **The current page takes a click, as its neighbours do.** In `LacquerPagination` the page the reader is on stays a key among its neighbours, as MUI's and USWDS's pagination keep it: a screen reader hears it as the current page, the pointer shows the click its neighbours show (it showed the arrow), and a press on it changes nothing. `LacquerPageDots` keeps the shown page's dot the same way, under `LacquerCarousel` too.

## 2.1.0

- **Drive the carousel from your own pager.** `LacquerCarousel.controller` takes ui_core 2.1.0's `RawCarouselController`, as a `PageView` takes a `PageController`: `nextPage`, `previousPage`, `animateToPage` and `jumpToPage` turn it, and its `page` is the slide in view, which a swipe moves too, so a pager of your own stays in step. The carousel starts on the controller's page, and a turn your app makes is told to a screen reader as a control's is. Needs ui_core 2.1.0.

## 2.0.3

- **A slider's cursor follows its state.** `LacquerSlider` shows the click cursor over its track and the grab cursor over its thumb, holds grabbing from a drag's first move to its drop wherever the pointer goes, and shows the arrow while off, as ui_core's `RawRangeSlider` does. A new `mouseCursor` sets your own; a `WidgetStateMouseCursor` resolves at `disabled` and `dragged`.
- **Drags hold their cursor (ui_core 2.0.3).** A reorderable list shows grabbing for the whole drag, over the rows the pointer crosses too, and a split view's divider holds its resize cursor until the pointer lets go. Needs ui_core 2.0.3.

## 2.0.2

- A screen reader hears an icon button that is on (`LacquerIconButton(selected: true)`) and a list's chosen row
  (`LacquerListTile(selected: true)` with `onTap`) as selected buttons, as the other looks' toggled tools and chosen
  rows read. Off, or not chosen, they read as plain buttons, as before.

## 2.0.1

- A plain app rim keeps its requested width. Errors use the danger colour, and disabled
  controls fade the app colour into the page. An explicit state colour still takes precedence.

## 2.0.0

- **2.0: make Lacquer yours.** Every value Lacquer draws is open, and a widget goes wherever words did. An app that
  sets nothing draws as on 0.3.
- **The signature as values.** `LacquerOrnament` takes a value for each layer, and each lerps, copies and compares:
  `frame` (`LacquerFrame`, now a class: the eight frames, `beading`, `dentil` and `sunburst`, `LacquerFrame.all`,
  and `LacquerFrame.custom` with a `LacquerFramePainter` for an app's own fret); `trim` (`LacquerTrim`, now a
  class: the filet, the équerres, the pins and the ticks each on or off, a second line and the filet's `inset`;
  `restrained`, `rich` and `none` keep their names, `LacquerTrim.presets` names them); `rule` (`LacquerRule`:
  speed lines, a single or doubled line, the frame's fret, none); `grain` (`LacquerGrain`: ebony and galuchat,
  coquille d'oeuf, amboyna, none); `inlay` (`LacquerInlay`: brass, gold, silver, nacre), the metal of every string,
  frame and trim and of the metal as words; `polish`, any value from 0 (above 1 a brighter press); and `step`
  (`LacquerStep`: the setback, a notch or a clip) at a card's, a dialog's and a sheet's corners.
- **A style for every part.** Every part takes `style:`, and `LacquerThemeData` gains a slot for each kind that had
  none (`checkboxStyle`, `radioStyle`, `switchStyle`, `menuStyle`, `commandPaletteStyle`, `popoverStyle`,
  `tooltipStyle`, `hoverCardStyle`, `sheetStyle`, `panelStyle`, `bannerStyle`, `statusViewStyle`, `tableStyle`,
  `dataTableStyle`, `calendarStyle`, `avatarStyle`, `badgeStyle`, `dividerStyle`, `disclosureStyle`,
  `breadcrumbStyle`, `paginationStyle`, `treeStyle`, `timelineStyle`, `chartStyle`). A part reads its own style,
  then its kind's slot, then the theme. Each part's `style` doc ends with the fields it reads ("Reads only …").
- **Nothing is held to a band or moved to meet a ratio.** `LacquerColors.from`, `LacquerThemeData.from` and
  `fromPalette` use the ground, the brass and the lacquer as given, the words on each being Lacquer's own light or dark
  ink, whichever reads better. The shape scheme is drawn as given (`LacquerThemeData.shapeRanges` names Lacquer's own
  ranges and `describe` lists what lies outside them; nothing is applied), and a style's `side` and `shape` draw.
  A press polishes as far as the theme's polish says.
- **Words as widgets.** Every label, title, message and list of words takes widgets: a `Text` is set in Lacquer's
  type as before, any other widget is laid out as given. Fields take `label:`, `hint:`, `helper:` and `error:`
  widgets beside their strings; `LacquerTooltip` takes a `richMessage` beside `message`, now optional;
  `LacquerDataTable` takes a `cellBuilder` and an `empty:` widget, as `LacquerCommandPalette` does.
- **ui_core 2.0's ways in.** `from(text:, display:)` and `LacquerTextTheme.from(text:, display:)` take an app's
  faces as `RawTypeface`s (`LacquerTextTheme.jost` and `.marcellus` are Lacquer's). `glyphs:` draws every glyph by
  role (`LacquerThemeData.lucide`, the default; `LacquerGlyph` names the look's own roles, and
  `lacquerGlyph(context, role)` draws one). `motion:` holds Lacquer's springs as `LacquerMotion` tokens of ui_core's
  `RawMotion` (`.standard`, `.off`; `LacquerMotion.of(context)` honours Reduce Motion and a `RawMotionScope`).
  `metrics:` holds the look's measures (`LacquerMetrics.standard`), and `extensions:` an app's own tokens
  (`theme.extension<T>()`).
- **Every part honours its style.** As Material's parts read a `ButtonStyle`, each part draws every slot of its
  style that it can: its size (`fixedSize`, `minimumSize`, `maximumSize`), its outline (`shape`, `borderRadius`,
  `corners`, the lines inside it concentric), its rim (`side`), `padding`, `textStyle`, `iconSize`, and its
  shadow (`shadows`, or `depth` scaling the look's own). The checkbox, the radio and the switch take an app's size
  and shape from their style or the theme's `checkboxStyle`, `radioStyle` and `switchStyle`, and a control's height
  follows its style. A control drawn under the touch floor keeps a target of the floor round it. A slot a part can't
  draw is named in its `style` doc. A fill inside another's outline runs concentric with it: a list group draws one
  outline round rows the theme rounds, and a toggle group keeps its chosen toggle inside its rim; only an outline on
  the inner part's own `style` stands apart. Left alone, each part draws as before.
- **A dialog's alignment.** `LacquerDialog(alignment:)` places its title and actions: centred (the default) or at
  the start.
- **Five presets as code**: Salon, Lapis study, Brand house, Cinnabar nacre and Deco office, each a theme by day and
  by night built with the public API alone, in the README and in the example's `lib/presets/lacquer_presets.dart`.
  Each has its own control height, choices and switch (from 40 to 52 high, choices from 18 to 26), and four give the
  choices a shape of their own (cut, square or octagonal).
- Requires ui_core 2.0.0 (ui_core_test 2.0.0 for the checks): on a desktop, a `LacquerScrollArea` shows one scroll
  bar, the look's, under `LacquerApp` and under a `MaterialApp` with `LacquerHost`.

### Moving from 0.3

`dart fix --apply` moves `LacquerFrame.values` to `LacquerFrame.all`. The rest change a type or remove a value, so
the analyzer names every line to change.

- **Strings to widgets.** Wrap the words in `Text`: `title: Text('Bills')`.
  - `label:` on `LacquerChip`, `LacquerTag`, `LacquerSegment`, `LacquerSelectItem`, `LacquerMenuItem`,
    `LacquerMenuRow`, `LacquerButtonGroupItem`, `LacquerToggle`, `LacquerSplitButton`, `LacquerLink`, `LacquerKbd`,
    `LacquerSwipeAction`, `LacquerTableColumn`, `LacquerMeter`, `LacquerDestination`, `LacquerSheetAction`,
    `LacquerCrumb`, `LacquerMenuBarMenu` and `LacquerCommand`; `LacquerFileDrop`'s `chooseLabel:`;
    `LacquerMonogram`'s `letter:`.
  - `title:` on `LacquerSectionHeader`, `LacquerListTile`, `LacquerDisclosure`, `LacquerTimelineEntry`,
    `LacquerBanner`, `LacquerStatusView`, `LacquerAppBar`, `LacquerDialog` and `LacquerSheet`, and on
    `showLacquerBottomSheet`, `showLacquerSideSheet` and `showLacquerActionSheet`; with them `subtitle:`, `value:`,
    `message:`, `time:` and `body:`; `LacquerDescription`'s `term:` and `description:`.
  - `LacquerTable(rows:)` holds widgets and `LacquerStepProgress(steps:)` takes a list of them.
  - `LacquerFieldLabel('Name')` takes a widget: `LacquerFieldLabel(Text('Name'))`.
  - `LacquerDataTable(cell:)` is `cellBuilder: (context, row, column) => Text(...)`, and `emptyText:` on it and on
    `LacquerCommandPalette` is `empty: Text(...)`.
- **`LacquerFrame`** is a class, not an enum: an exhaustive `switch` on it moves to `==` (or `frame.name`), and
  `LacquerFrame.values` is `LacquerFrame.all`.
- **`LacquerTrim`** is a class: `LacquerTrim.restrained`, `.rich` and `.none` compile as before; a `switch` moves to
  `==`, and `LacquerTrim.values` is `LacquerTrim.presets.values` (its keys are the old names).
- **`ornament.grain`** is a `LacquerGrain`: `true` is `LacquerGrain.ebonyGaluchat`, `false` is `LacquerGrain.none`.
- **`ornament.sectionRules`** is `rule`, a `LacquerRule`: `true` is `LacquerRule.speedLines`, `false` is
  `LacquerRule.none`.
- **`LacquerMotion`'s springs** are instance tokens of ui_core's `RawMotion`: `LacquerMotion.press` is
  `LacquerMotion.of(context).press` (or `LacquerMotion.standard.press`), and `LacquerMotion.springOf(token)` gives
  its damping ratio and stiffness.
- **`LacquerMetrics`' measures** are the theme's: `LacquerMetrics.controlHeight` is
  `LacquerTheme.of(context).metrics.controlHeight` (or `LacquerMetrics.standard.controlHeight`).
  `LacquerMetrics.band` is gone; nothing read it.
- **`LacquerDialog(crown:)`** is `alignment:`: `crown: false` is `alignment: AlignmentDirectional.centerStart`.
- **The shape scheme is no longer clamped**, and a style's `side` and `shape` now draw: drop a side or shape set for
  nothing, and keep a scheme inside `LacquerThemeData.shapeRanges` (`shapeRanges.describe(scheme)` lists what lies
  outside) for 0.3's drawing. `LacquerThemeData.shapeLimits` is `shapeRanges`, which applies nothing.
- **Colours are no longer moved.** A ground, brass or lacquer given to `LacquerColors.from`, `LacquerThemeData.from`
  or a palette is used as it is: tone one yourself with `RawPalette.readableTone` if you relied on 0.3's toning.
  `lacquerPressPolish` is gone with it.
- **Faces.** `LacquerThemeData.from(fontFamily:, fontPackage:, displayFontFamily:, displayFontPackage:)` and
  `LacquerTextTheme.from(family:, package:, displayFamily:, displayPackage:)` take `text:` and `display:`
  typefaces: `text: RawTypeface(family: 'Inter', capHeight: 0.727)`.
- `lacquerShape` returns an `OutlinedBorder` (a style's `shape` as given), and `lacquerPaintShagreen` and
  `lacquerPaintEbony` take a `LacquerGrain`.

## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's. Its
  fixes come with it: a field's label shows the cursor its control shows (the text cursor over a text entry's label,
  as Material's does), and `RawDateField` and `RawTimeField` show the text cursor while they take input.
- `LacquerPaletteSwatch`: a lacquer as a settings choice shows it, a 40 by 16 cut plate of the palette's inks, ground
  first, strung apart in brass and rimmed in `lineStrong` (an empty control's rim, 3:1 or more on its lacquer) by night
  and by day. It goes in a `LacquerRadioGroup`'s `secondaryOf`, a menu row or a segment, and says nothing to a screen
  reader (the row names the lacquer). The example's settings use it in place of their own squares.
- **Breaking.** `LacquerSwitchListTile` and `LacquerCheckboxListTile` take `title: Widget` and `subtitle: Widget?`, as
  Material's `SwitchListTile` and `CheckboxListTile` do: a `Text` is set in the row's faces (the body's in ink, the
  secondary under it) and the row is heard by its words, so a row can carry a `Text.rich`, a glyph or a badge.
- **Breaking.** `LacquerFileDrop.chooseLabel` is required. Its default, `Choose a file`, was English in every
  language; what the app's picker does is the app's to say, as a button's words are.
- The census of choices: `LacquerToggleGroup`, `LacquerSegmentedButton` and `LacquerChip` read as ui_core's
  `RawSegmentedButton` does (one choice as radios in a group, many as toggle buttons), with a test each. Focus shows
  after a key only: a dialog answered with the mouse or a touch, and a swiped row's action, leave no focus behind
  (tests).
- The main library re-exports the text input types Material's and Cupertino's text fields carry (`TextInputType`,
  `TextInputAction`, `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a `LacquerTextField`'s
  `keyboardType` and `textCapitalization` need no import of `package:flutter/services.dart`.

- `LacquerApp`: a Lacquer app on Flutter's `WidgetsApp` (and `WidgetsApp.router` with `LacquerApp.router`), as
  `MaterialApp` is Material's: the theme by night and by day (`theme`, `darkTheme`, `brightness`, or a `palette`), the
  look's page transitions, its scroll bars on a desktop, the words' and the reading direction's delegates for every
  locale an app lists. An app imports `lacquer_ui` alone; no `MaterialApp` underneath. `LacquerPageRoute` is the
  look's page route for `Navigator.push`, the route `LacquerPage` builds.
- **Breaking.** One lacquer ships: Laque noire, by night and by day (`LacquerThemeData.defaultPalette`,
  `LacquerThemeData.of`). The five others (`LacquerThemeData.presets`, `palettes`, `preset` and
  `LacquerColors.preset`) leave the package; each is three colours an app passes to
  `LacquerThemeData.from(ground:, metal:, lacquer:)` or, as a palette, to `LacquerThemeData.fromPalette`, and the docs
  site keeps them as examples. `LacquerColors.from` builds a lacquer of an app's own from a ground, a brass and a
  lacquer, each optional: a ground carries the cards, the dialogs and the hairlines in its hue, the words and status
  inks step until they read 4.5:1, the brass until it reads 3:1 as a mark, and the lacquer until its words read
  (`base:` is gone). A palette's swatches are its ground, its brass and its lacquer, by day and by night.
- **Breaking.** Icons are Widgets: `icon` on `LacquerDestination`, `LacquerButtonGroupItem`, `LacquerToggle`,
  `LacquerSwipeAction`, `LacquerSheetAction`, `LacquerMenuItem`, `LacquerCommand`, `LacquerBanner`,
  `LacquerStatusView` and `LacquerFileDrop`, and `LacquerTree.iconOf`, take a `Widget` (an `Icon`, an `Image`, a
  glyph), drawn at the part's size in its ink through `IconTheme`.
- **Breaking.** `LacquerTone` (`neutral`, `info`, `success`, `warning`, `danger`) is the tone of a tag and of a
  banner, in place of `LacquerTagTone` and `LacquerBannerTone`.
- **Breaking.** Names as Material's: `LacquerSegmentedButton.value` (was `selected`), `LacquerRangeSlider.valueText`
  (was `semanticFormatterCallback`, as `LacquerSlider`'s), `LacquerOtpField.error` (was `isError`, as the checkbox's).
- **Breaking.** `LacquerPanel.crown` is gone (a panel's corner is the theme's), and so are `LacquerColors.isNight`
  (`brightness == Brightness.dark`) and `lacquerContrast` (ui_core's `RawPalette.contrastRatio`). `showLacquerSheet` is
  private: `showLacquerBottomSheet` and `showLacquerSideSheet` are the public ways in.
- **Breaking, `lacquer_parts.dart` only.** A helper a copied part draws with carries the look's prefix:
  `LacquerPlate`, `LacquerPlatePainter`, `LacquerTrimPainter`, `LacquerTrimShape`, `LacquerWashShape`,
  `LacquerButtonLook`, `lacquerPaintFrame`, `lacquerPaintBrass`, `lacquerSelectionPlate`, `lacquerPlateOverlay` and
  the rest of the `paint…` functions (`paintKnob` is `lacquerPaintKnob`), `lacquerStringingInset`; and
  `LacquerMonogram.faceOf` and `inkOf` are `lacquerMonogramFace` and `lacquerMonogramInk`. The faces and rows a part
  is built from (`LacquerLabel`, `LacquerCheckFace`, `LacquerRadioFace`, `LacquerSwitchFace`, `LacquerFieldLabel`,
  `LacquerWell`, `LacquerMenuRow`, `LacquerMenuPanel`, `LacquerMenuReveal`) leave the main library for
  `lacquer_parts.dart`.
- A part's look comes from, first to last: its own `style`, its kind's style on the theme, the theme, and the look.
  `style` is new on `LacquerSwitch` (the track's brass rim), `LacquerTag` (fill, ink, rim, words, and an `icon` in
  place of its pip), `LacquerSegmentedButton` and `LacquerTabBar` (the chosen lacquer, the words, the rule),
  `LacquerSlider` and `LacquerRangeSlider` (the polished bar, the line and its stops, the knob's metal) and
  `LacquerProgressBar` (the bar, the strings and caps); the theme's `tagStyle`, `tabStyle`, `sliderStyle`,
  `progressStyle` and `navigationStyle` (the bar's, the rail's and the side column's ground, rule and words), which no
  part read, now do. A `shape` in a style keeps its border side and a rounded rectangle's radius, held to Lacquer's
  medium corner; a pill, a circle or uneven corners keep the look's stepped outline.
- Four frames: `LacquerFrame.meander` (a Greek key), `rope` (a twisted cord), `stepped` (a ziggurat's steps) and
  `scallop` (a run of shells), each with its keystone at the top and its contrast beside words held in every lacquer.
- `LacquerTextTheme.copyWith` and `merge`; `LacquerTextTheme.from(displayFamily:)` and
  `LacquerThemeData.from(displayFontFamily:)` set the titles and the amounts in a face of their own.
- `LacquerAppBar.leading`: an app's mark or an avatar before the title, after the back button when there is one.
- A toast stays at least 4 seconds, 10 with an action, whatever `duration` `showLacquerToast` is given, so it can be
  read and its action reached. A press settles within about 150 ms: the release spring is stiffer (1500).
- `LacquerTree`: a leaf's row is a branch's row, its plate (the pointer's, the keys' and the chosen one's) the row's
  whole height at every depth: 40, growing with larger words (62 at twice their size) so they keep room around them.
- `LacquerHost` paints the theme's ground under the app, as `LacquerApp`'s pages do, so a page that paints none under
  a `MaterialApp` reads on Lacquer's ground, not on the window's black.
- `LacquerDialog`: its `content` takes the room the title and the actions leave in the window, so a long one in a
  `SingleChildScrollView` scrolls inside the panel instead of running past the window. A vertical
  `LacquerRadioGroup` and a `LacquerStepProgress` are as tall as their rows, so a dialog or a sheet holding one
  keeps to them instead of filling the window (a test holds nine such parts to it).

### Moving from 0.2

1. Raise the constraint to `lacquer_ui: ^0.3.0`.
2. Wrap a switch or checkbox row's words in a `Text`:

   ```dart
   // 0.2
   LacquerSwitchListTile(title: 'Remind me', subtitle: 'Each evening', value: on, onChanged: setOn)
   // 0.3
   LacquerSwitchListTile(title: const Text('Remind me'), subtitle: const Text('Each evening'), value: on, onChanged: setOn)
   ```

3. Give each `LacquerFileDrop` its `chooseLabel` (`'Choose a file'` was the default); `dart analyze` points at each.
4. An import of `package:flutter/services.dart` kept only for `TextInputType`, `TextInputAction` or
   `TextCapitalization` beside `lacquer_ui.dart` is now unnecessary (`unnecessary_import`): remove it.
5. An `IconData` passed as an `icon` becomes an `Icon`: `icon: Icons.home` is `icon: const Icon(Icons.home)`;
   `LacquerTree(iconOf: (n) => n.icon)` returns `Icon(n.icon)`.
6. `LacquerTagTone.x` and `LacquerBannerTone.x` are `LacquerTone.x`.
7. `LacquerSegmentedButton(selected: v)` is `value: v`; `LacquerRangeSlider(semanticFormatterCallback: f)` is
   `valueText: f`; `LacquerOtpField(isError: e)` is `error: e`; drop `LacquerPanel(crown:)`.
8. A lacquer other than Laque noire:

   ```dart
   // 0.2
   LacquerThemeData.preset('celadon', Brightness.light)
   // 0.3: the colours of your own lacquer (the docs site lists the five as palettes)
   LacquerThemeData.from(brightness: Brightness.light, ground: celadonGround, metal: celadonBrass, lacquer: celadonRed)
   ```

   `LacquerColors.from(base: 'x', metal: m)` is `LacquerColors.from(ground: …, metal: m)`; `LacquerThemeData.palettes`
   is the app's own list, `LacquerThemeData.defaultPalette` first.
9. A `MaterialApp` round `LacquerHost` can become `LacquerApp` (optional: `LacquerHost` still works under any app).
10. `isNight` is `brightness == Brightness.dark`; `lacquerContrast(a, b)` is `RawPalette.contrastRatio(a, b)`;
    `showLacquerSheet(...)` is `showLacquerBottomSheet(...)` (or `showLacquerSideSheet` for a sheet at the side).
11. In a part copied out of the package, add the look's prefix to the parts library's helpers (`Plate` is
    `LacquerPlate`, `paintBrass` is `lacquerPaintBrass`); `dart analyze` names each. A `switch` over `LacquerFrame`
    without a default takes the four new frames.

## 0.2.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps. **Breaking**, through the main library, which re-exports ui_core: its behaviours are named for what they do (`RawRadioGroupTraversal`, which goes round a `LacquerRadioGroup`'s rows, was `RadioGroupKeyboardFix`; `RawTooltipFocusTrigger`, `RawTapTargetPadding`, `RawRoutePresentation` and `RawRoutePresentationScope` the same), and the rest of ui_core 0.9.0's list (its CHANGELOG, "Moving from 0.8"). `LacquerOtpField`'s default name is ui_core's `RawWidgetsLocalizations.oneTimeCodeLabel`, "One-time code" in English, in the app's language.
- The main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do: an app's `Widget`, `Text` and `Column` come with `import 'package:lacquer_ui/lacquer_ui.dart';`.
- `lacquer_parts.dart` (for a component copied out of the package) and `lacquer_host.dart` follow semantic versioning with the main library, as ui_core's `host.dart` and `inventory.dart` do from 0.9.0. They export what they exported in 0.1.0 but `LacquerRowToggle`, which no part has ever used: it stays in the package, in no library. Every other helper in `lacquer_parts.dart` is one a copied component needs.
- `LacquerTooltip` hides when its control takes a press (a click, or Enter or Space on the focused control) and stays hidden until the pointer or the focus leaves it, as Material's does; and it never stands over the surface its control opened: `LacquerMenu` and `LacquerPopover` keep a tip round their key hidden while they are open. A row's ⋯ tip stood over the menu it opened and covered Delete.
- `LacquerCommandPalette` lights one row, the keys': the row the pointer rests on takes the lit row's faint polish alone, without its brass end lines (`LacquerMenuRow.hovered`), where it drew the two alike.
- `LacquerSkeleton` is a block in the hairline's tone that breathes between its full and half strength, never louder than a row's own line, by night or by day. It breathed toward the rim's brass, as loud as a control's edge (about 4:1 on the ground by night), louder than the rows it stood for.
- `LacquerDialog`'s actions follow its words from 600 wide: centred under a `crown`ed dialog's centred title and words, at the row's end when `crown` is false (as on a desk's bottom sheet, which stands as an uncrowned dialog). They stood centred either way, where the doc said the end. Below 600 they share the row, as before.
- `LacquerSwitchListTile` and `LacquerCheckboxListTile` take `contentPadding`, as Material's list tiles do; null keeps a list row's inset, 14 in from both ends. Among a form's fields, `contentPadding: EdgeInsets.zero` stands the row's words on the labels' edge and its switch on the fields' end, where they stood 14 px in. The docs, the README's form and the gallery's Add a book say so.
- `LacquerRadioGroup` takes `secondaryOf`, as Material's `RadioListTile.secondary`: something of a choice's own at its row's end, such as a palette's swatches. The row stays one radio to a screen reader, named by its words.
- `LacquerDescriptionList` on a wide screen stands each term's small capitals on the baseline of the words beside it; the term stood about 5 px high.
- `LacquerScaffold`'s and `LacquerNavigationDrawer`'s `header` stands in the title's face (`LacquerTextTheme.title`, in ink) unless its words say otherwise, its first baseline on the app bar title's beside it, so `Text('Shelf')` is enough. The app bar's band keeps to the page: the side column is its own lacquer, closed by its brass string.
- `LacquerScreen`'s body starts 24 px under the app bar's band, as other looks' screens do and as it starts on a screen with no bar; it stood 8 px under the brass. An app that added its own 24 px at the top of a body can drop it.
- The example is a small app to copy (`example/lib/main.dart`): three places, a book's page, a form with a date and a switch row, and settings with the lacquers and their swatches. The gallery of every part runs with `flutter run -t lib/gallery.dart`.
- Docs: `LacquerSpacing`'s constants show their values; `LacquerScreen` names a form's measure on a desk (`maxWidth: 640`); `LacquerDatePicker` names `RawWidgetsLocalizations.formatMediumDate` for a day written elsewhere. The README imports `lucide_icons_flutter` where it names it and shows a form's submit: `RawForm(onSubmitted:)`, a key or `RawForm.of` under a `Builder`, and `submit()`.

### Moving from 0.1.0

1. Raise the constraint to `lacquer_ui: ^0.2.0` and run `dart fix --apply`: it renames ui_core's behaviours in every file that imports `lacquer_ui.dart`, `lacquer_parts.dart` or `lacquer_host.dart`.
2. By hand, where `dart analyze` points: ui_core 0.9.0's CHANGELOG lists the rest (a split button's or a scroll area's builder, `RawForm.onSubmit` now `onSubmitted`, `RawTreeController.expand`, `RawChartTable.xHeader`, dates without `DisplayFormat`).
3. An import of `package:flutter/widgets.dart` beside `lacquer_ui.dart` is now unnecessary (`unnecessary_import`): remove it, and `material_ui`'s too where a file uses none of Material's own names.
4. `LacquerRowToggle` is gone from `lacquer_parts.dart`. No part read it; a copied part that does can keep its own (an `InheritedWidget` carrying a row's switch value).
5. `LacquerScreen`'s body starts 24 px under the app bar's band: drop a 24 px top inset of your own.

## 0.1.0

First release of Lacquer: Flutter controls in black and red lacquer, eggshell and shagreen, strung with brass, on
ui_core 0.8.8.

- Every component the looks share but the floating action button (a screen's one main action stays on the page):
  - Actions: buttons (lacquer, primary, text, destructive), icon buttons, button groups, toggle groups, split buttons,
    links and key caps.
  - Fields: text field, text area, search, password, input group, one-time code, number, select, combobox, tag input,
    file drop, and `LacquerField` round any control.
  - Choices: checkbox, radio group, switch on ebony and shagreen, chips, segments, slider, range slider, rating.
  - Dates and pickers: date and date range fields, time field, calendar, wheel, time wheels, colour picker.
  - Navigation: app bar, adaptive scaffold, navigation bar, rail and drawer, tabs, breadcrumb, pagination, steps, page
    dots, menu bar and command palette.
  - Containers: Deco card, rows and grouped lists, section header with speed lines, disclosure, table, data table,
    divider, scroll area, split view, carousel, reorderable list, swipe row, pull to refresh, tree, timeline, avatars,
    badge, tags, picture with a fallback, description list.
  - Overlays: dialog; bottom sheet (on `RawBottomSheetRoute`, standing on the scaffold's bar of places on a phone and covering a screen's footer, the dialog from
    1024); side sheet; action sheet; popover, hover card, tooltip, menu and context menu; toast; banner.
  - Feedback: progress bar, spinner, skeleton, status view, meter.
  - Charts: line, area, bar, donut and sparkline, picked by hover, touch or the arrow keys and read to a screen reader.
- `LacquerInventory.registry` (`package:lacquer_ui/lacquer_parts.dart`): every shared component with a live specimen,
  checked by `RawInventory.verify`.
- Six lacquers (Laque noire, Laque rouge, Coquille, Galuchat, Macassar, Lapis), each by night and by day.
- A brand's Lacquer: `LacquerThemeData.from(metal:)` takes a brand's colour as its brass, toned only where it must be
  to hold 3:1 on the lacquer and 4.5:1 under its words.
- `LacquerOrnament` tunes the effects: presets `full` (the default), `quiet` and `plain`, and one knob per layer
  (`frame`, `trim`, `sectionRules`, `polish`, `grain`). The brass line, the lacquer fill, the turned hardware and
  inlaid focus stay in every setting.
- Corners on ui_core's `RawStyle.corners`: one step on all four, square to medium. Buttons, icon buttons, chips,
  toggles, fields and selects round by it; a card's stepped cut takes its size from it.
- A date field writes the day in the app's locale ("Nov 23, 2026" in English).
- Keyboard focus is inlaid: slim brass lines inside the part, shown under the keyboard alone.
- Text scaled up to 200%: a button's words wrap to a second line, the button growing round them with room above and
  below, rather than end cut short; a chart's axis words grow with the text, and the room for them; segments that
  don't fit side by side wrap onto balanced rows (two and two, not three and one), each row the whole width; a
  chart's x labels thin at a regular step (Mon, Wed, Fri, Sun).
- Right to left, words are set without tracking, so Arabic's letters stay joined; Amiri stands in for Arabic under
  Marcellus and Jost; the app bar's back and close buttons are named in the app's language (`RawWidgetsLocalizations`).
  The example, Folio, speaks Arabic (`?lang=ar`, or `?dir=rtl`).
- Works under `MaterialApp`, `CupertinoApp` and `WidgetsApp`, in the app's `builder:` through `LacquerHost`.
