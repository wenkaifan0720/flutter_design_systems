# neumorphism_ui

Neumorphism is a design system for Flutter that moulds every part from one background colour, raised or pressed in by
paired light and shadow, with one accent colour for what is live, across a full kit of navigation, forms, lists,
overlays, dials and charts, by day and by night in its own palette or yours.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/desktop_light.webp" width="72.7%" alt="Neumorphism on a 1024 × 768 desktop by day: a sidebar, the book list on a raised panel beside the open book's form, pressed-in fields, a blue Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/phone_light.webp" width="25.2%" alt="Neumorphism on a 375 × 812 phone by day: the book list with monograms and status pills, above a raised tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Neumorphism on a 1024 × 768 desktop by night: the same list and form moulded from blue-slate, a cobalt Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/phone_dark.webp" width="25.2%" alt="Neumorphism on a 375 × 812 phone by night: the book list and the tab bar moulded from blue-slate.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism) · [API
reference](https://pub.dev/documentation/neumorphism_ui/latest/)

## Install

```sh
flutter pub add neumorphism_ui
```

## A first app

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(
  const NeumorphicApp(
    title: 'Books',
    home: NeumorphicScaffold(
      topBar: NeumorphicAppBar(title: Text('Books')),
      body: NeumorphicListTile(
        title: Text('Stoner'),
        subtitle: Text('John Williams'),
      ),
    ),
  ),
);
```

On Flutter 3.50 or later a new project's `main.dart` imports material_ui: replace it with this one.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Neumorphism's palette and Shelf's own. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Hearth, a home app built only from Neumorphism's parts, then every part, working, in Porcelain or your own
colours, by day and by night.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `NeumorphicHost`, `NeumorphicAppShell`, `NeumorphicBrandRow`, `NeumorphicScaffold`, `NeumorphicAppBar`, `NeumorphicNavigationBar`, `NeumorphicNavigationRail`, `NeumorphicNavigationDrawer`, `NeumorphicSections`, `NeumorphicTabBar`, `NeumorphicBreadcrumb`, `NeumorphicPagination`, `NeumorphicStepProgress`, `NeumorphicShell`, `NeumorphicRailSet`, `NeumorphicRailLink`, `NeumorphicBackButton`, `NeumorphicPageDots`, `NeumorphicCarouselView`, `NeumorphicChromeScope`, `NeumorphicPreview` |
| Forms | `NeumorphicButton` (`.filled`, `.text`), `NeumorphicIconButton`, `NeumorphicRoundButton`, `NeumorphicButtonGroup`, `NeumorphicSplitButton`, `NeumorphicLink`, `NeumorphicFormField`, `NeumorphicTextField`, `NeumorphicTextFormField`, `NeumorphicTextArea`, `NeumorphicPasswordField`, `NeumorphicSearchField`, `NeumorphicNumberField`, `NeumorphicInputOtp`, `NeumorphicSelect`, `NeumorphicSelectField`, `NeumorphicCombobox`, `NeumorphicMultiSelect`, `NeumorphicRadioGroup`, `NeumorphicCheckbox`, `NeumorphicCheckRow`, `NeumorphicSwitch`, `NeumorphicSwitchRow`, `NeumorphicSegmentedButton`, `NeumorphicToggleGroup`, `NeumorphicChip`, `NeumorphicSlider`, `NeumorphicRangeSlider`, `NeumorphicRating`, `NeumorphicColorPicker`, `NeumorphicDateField`, `NeumorphicCalendar`, `NeumorphicDatePicker`, `NeumorphicDateRangePicker`, `NeumorphicTimePicker`, `showNeumorphicDatePicker`, `NeumorphicFormGroup`, `NeumorphicInputGroup`, `NeumorphicFileUpload`, `NeumorphicChoices`, `NeumorphicChoiceBox`, `NeumorphicLatchGroup`, `NeumorphicSendButton`, `NeumorphicWheelPicker`, `NeumorphicKbd`, `NeumorphicTextContextMenu`, `NeumorphicPaletteSwatch`, `showNeumorphicDateRangePicker`, `showNeumorphicTimePicker` |
| Lists and data | `NeumorphicListSection`, `NeumorphicListTile`, `NeumorphicDescriptionList`, `NeumorphicReorderableListView`, `NeumorphicTreeView`, `NeumorphicTable`, `NeumorphicDataTable`, `NeumorphicCard`, `NeumorphicWell`, `NeumorphicSlab`, `NeumorphicAvatar`, `NeumorphicAvatarGroup`, `NeumorphicMonogram`, `NeumorphicMedia`, `NeumorphicDial`, `NeumorphicKnob`, `NeumorphicGauge`, `NeumorphicList`, `NeumorphicRuled`, `NeumorphicKvRow`, `NeumorphicTotalRow`, `NeumorphicStepRow`, `NeumorphicWhoRow`, `NeumorphicTodoRow`, `NeumorphicLevelRow`, `NeumorphicStat`, `NeumorphicStats`, `NeumorphicFigure`, `NeumorphicTimeline`, `NeumorphicDivider`, `NeumorphicDisclosure`, `NeumorphicScrollArea`, `NeumorphicResizable`, `NeumorphicSwipeActions`, `NeumorphicPictureCard` |
| Overlays | `NeumorphicDialog`, `showNeumorphicDialog`, `NeumorphicBottomSheet`, `NeumorphicActionSheet`, `NeumorphicMenu`, `NeumorphicPopover`, `NeumorphicHoverCard`, `NeumorphicTooltip`, `NeumorphicContextMenu`, `NeumorphicSheet`, `showNeumorphicSheet`, `showNeumorphicBottomSheet`, `showNeumorphicActionSheet`, `showNeumorphicMenu`, `NeumorphicMenuBar`, `NeumorphicCommand`, `showNeumorphicCommand`, `showNeumorphicTooltip` |
| Feedback | `showNeumorphicSnackBar`, `NeumorphicStatus`, `NeumorphicTag`, `NeumorphicBadge`, `NeumorphicBanner`, `NeumorphicEmptyState`, `NeumorphicErrorState`, `NeumorphicLoadingState`, `NeumorphicSkeleton`, `NeumorphicLinearProgressIndicator`, `NeumorphicCircularProgressIndicator`, `NeumorphicMeter`, `NeumorphicSnackBar`, `NeumorphicToaster`, `NeumorphicStatusView`, `NeumorphicSuccessState`, `NeumorphicNudge`, `NeumorphicProgress`, `NeumorphicLed`, `NeumorphicLiveText` |
| Charts | `NeumorphicLineChart`, `NeumorphicAreaChart`, `NeumorphicBarChart`, `NeumorphicPieChart`, `NeumorphicSparkline`, `NeumorphicChart`, `NeumorphicLegend`, `NeumorphicColumnBars`, `NeumorphicTwoWayBars`, `NeumorphicStepLine`, `NeumorphicShareBars` |
| Text and headings | `NeumorphicText`, `NeumorphicPageHead`, `NeumorphicSectionHeader`, `NeumorphicSubHead`, `NeumorphicEyebrow`, `NeumorphicLabel`, `NeumorphicWallSet` |
| Signature parts | `NeumorphicSpanDial`, `NeumorphicMiniDial`, `NeumorphicKnobRow`, `NeumorphicHeroBand`, `NeumorphicRelief`, `NeumorphicDayTray`, `NeumorphicMonth`, `NeumorphicPushGroup`, `NeumorphicNote`, `NeumorphicIconWell`, `NeumorphicShapeMark`, `NeumorphicBrandMark` |
| Surfaces and layout | `NeumorphicSurface`, `NeumorphicTap`, `AnimatedNeumorphicShape`, `NeumorphicRow` |
| Theme | `NeumorphicThemeData`, `NeumorphicTheme`, `AnimatedNeumorphicTheme`, `NeumorphicStyle`, `NeumorphicDensity`, `NeumorphicTypeface`, `NeumorphicRoundedBorder`, `NeumorphicGlyphs` |

## Colour

Neumorphism ships one palette, Porcelain, designed by day and by night: ultramarine on a cool porcelain wall, lit to
a clear cobalt on a blue-slate wall at night. `NeumorphicApp` and `NeumorphicHost` use it when they are given no theme;
`NeumorphicThemeData.porcelain(brightness)` builds it.

Build your own from a wall colour and an accent: `NeumorphicThemeData.from(ground:, pigment:, brightness:)` keeps
the wall's hue at a plaster's lightness, its words in that hue, and the accent as you give it, its words white or the
wall's near-black, whichever reads better. `NeumorphicColors.copyWith` sets roles one by one, on Porcelain's or on a
derived theme's colours.

```dart
NeumorphicApp(
  theme: NeumorphicThemeData.from(
    ground: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
  ),
  darkTheme: NeumorphicThemeData.from(
    ground: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
    brightness: Brightness.dark,
  ),
  home: const NeumorphicScaffold(
    topBar: NeumorphicAppBar(title: Text('Shelf')),
    body: NeumorphicListTile(title: Text('Middlemarch')),
  ),
)
```

Colours you give are drawn as given: look at yours on every face and well, by day and by night, before you ship
them. To offer palettes in an app, name each with ui_core's
`RawNamedPalette` (an `id` to store, a `label` to show, its swatches) and draw it beside its name with
`NeumorphicPaletteSwatch(palette)`: a round well of the palette's wall with its accent as a bead, as the example's
settings do. The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/) has five
more palettes (Pompeii, Verona, Siena, Tyrian and Capri), each as code to copy.

## Make it yours

Every part is yours to restyle, the way Material's are: give the theme a style for a kind of part, or give one part
its own `style:`. Left alone, every part draws as Neumorphism's own.

- **Presets.** Five presets show how far the look goes, each its own structure and its own colours by day and by
  night, as code to copy into your app from `example/lib/presets/neumorphic_presets.dart`:
  - **Pillow**: capsule keys, chips and fields, swelling faces, a wider blur, roomy controls, an unhurried press.
  - **Console**: compact controls, tight corners, a shallow crisp relief and quick motion.
  - **Pebble**: round domed checks and radios, tall domed keys, round icon keys, a deep relief.
  - **Linen**: tall calm controls, small corners, a low flat relief and shallow wells.
  - **Moonstone**: dark-first, with keys, icon keys and fields dished into the stone.

  Each is a style (a function of `NeumorphicColors`) and its own colours, so a preset also takes a brand's colours:
  `pebbleStyle(NeumorphicThemeData.from(ground: wall, pigment: brand).colors)`. Every one keeps Neumorphism's laws:
  round symmetric corners, one soft extruded material, focus as a deeper shadow with no stroke, and one light at the top
  start.
- **A style for every part, on the theme.** `NeumorphicThemeData` has a style for every kind of part
  (`buttonStyle`, `textFieldStyle`, `checkboxStyle`, `switchStyle`, `chipStyle`, `appBarStyle`, `listTileStyle` and
  more, 54 in all). A part reads its own `style:`, then the theme's, then Neumorphism's own, slot by slot:

  ```dart
  NeumorphicApp(
    theme: NeumorphicThemeData.from(
      ground: const Color(0xFFD8DDD5),
      pigment: const Color(0xFF3B7A63),
    ).copyWith(
      relief: NeumorphicReliefStyle.standard.copyWith(intensity: 1.1),
      buttonStyle: const NeumorphicStyle(
        shape: WidgetStatePropertyAll(NeumorphicRoundedBorder(radius: 22)),
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(52)),
      ),
      checkboxStyle: const NeumorphicStyle(
        shape: WidgetStatePropertyAll(NeumorphicCircleBorder()),
        fixedSize: WidgetStatePropertyAll(Size.square(32)),
      ),
    ),
    home: const NeumorphicScaffold(
      topBar: NeumorphicAppBar(title: Text('Garden')),
      body: NeumorphicListTile(title: Text('Tomatoes')),
    ),
  )
  ```

- **One part's own style.** A widget's `style:` (`NeumorphicStyle`) wins over the theme's, slot by slot, each by
  state: `fixedSize`, `minimumSize` and `maximumSize`; `shape`, `borderRadius` and `corners`; `side` and `edge`;
  `fill`, `foreground` and `overlay`; `depth` and `shadows`; `padding`, `textStyle` and `iconSize`. A size may
  draw a part smaller than a finger: its target stays 40 by 40. A slot a part can't draw is named in its `style` doc.

  ```dart
  NeumorphicButton.filled(
    onPressed: () {},
    style: const NeumorphicStyle(
      shape: WidgetStatePropertyAll(NeumorphicStadiumBorder()),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(56)),
      slots: {
        NeumorphicReliefStyle.slot: WidgetStatePropertyAll(
          NeumorphicReliefStyle(form: NeumorphicForm.convex),
        ),
      },
    ),
    child: const Text('Plant'),
  )
  ```

- **The relief.** `NeumorphicThemeData.relief` (`NeumorphicReliefStyle`) sets how every face takes the light: its
  `form` (`flat`, `concave`, `convex` or `dome`), `distance`, `intensity`, `blur`, where the `light` stands
  (mirrored right to left) and `focusLift`, how far keyboard focus raises a part. One part takes its own through its
  style's `NeumorphicReliefStyle.slot`, as above, or `NeumorphicReliefStyle.asStyle()`.
- **Light and dark.** `NeumorphicApp(brightness:)` (and `NeumorphicHost`'s) left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new theme or brightness eases in (a cut under Reduce Motion).
- **Your settings over a theme.** `NeumorphicApp(density:, shapeScheme:)` (and `NeumorphicHost`'s) stand over its themes by day and by
  night, so an app's palette and a depth from its settings go together: `shapeScheme:
  NeumorphicThemeData.defaultShapeScheme.copyWith(depth: depth)`. `theme:` and `darkTheme:` take whole themes (Colour
  above); the one you leave out is Porcelain's. The window's width changes none of these.
- **Type.** A theme's `typeface` (`NeumorphicTypeface`) sets other faces, `NeumorphicTypeface.app` uses fonts your
  app supplies, and its `fallback` faces reach every text style for a script Manrope lacks.
- **Density.** The platform's by default: compact with a pointer, standard on touch. A medium control in a row stands
  at the density's line, `NeumorphicChromeMetrics.lineOf(context)`: 48 standard, 44 comfortable, 40 compact. A step
  out (`NeumorphicDensity(vertical: 1)`) stands every control taller.
- **Corners and depth.** `shapeScheme` takes any corners and depth, drawn as given:
  `NeumorphicThemeData.shapeRanges` names the ranges Neumorphism is designed in (the least corner 6, small 6 to 10,
  medium 8 to 16, large and extra large 14 to 28, a capsule's end 24, depth 0.5 to 1.5; shallower reads as flat print,
  deeper as a toy), and nothing holds a value to them. Radios, avatars and thumbs are circles and chips, badges,
  switches and segmented tracks capsules, and a face inside another takes the outer radius less the inset
  (`NeumorphicShapes.nested`). A style's `shape` takes a `NeumorphicRoundedBorder` (one `radius`, or a
  `borderRadius` corner by corner), a `NeumorphicStadiumBorder` or a `NeumorphicCircleBorder`, and its `corners`
  (`RawCorners`) set a step on each corner. Neumorphism's own corners are symmetric, since the one light reads a slab
  whose corners differ as tilted.
- **High contrast.** It follows the device (`MediaQuery.highContrastOf`) and prints a fine outline on every part;
  `copyWith(highContrast: true)` forces it on. Otherwise nothing draws an outline: depth alone finds every edge. A
  style's `side` and `edge` print a rim in either mode; a field, select or checkbox in error keeps the danger ink on
  it.
- **One subtree.** `NeumorphicTheme(data:)` restyles a subtree (a quieter side panel is the same surface at depth
  0.75), `NeumorphicTheme.of(context)` reads the theme in scope and `AnimatedNeumorphicTheme` eases between two; the
  theme has `copyWith`, `lerp` and equality, and carries an app's own `extensions`. To make one thing say more, give
  it the accent: `NeumorphicButton.filled` for the one action that matters.
- **Words and icons.** A part's label, title and message are widgets: a `Text` is set in Neumorphism's lettering,
  centred on the cap height so the words line up with the relief; any other widget is drawn as given, in the part's
  text style and icon colour. Fields take `labelText`, `hintText`, `helperText` and `errorText`, or `label`,
  `hint`, `helper` and `error` widgets, as Flutter's `InputDecoration` does. Icons are widgets (an `Icon`, or
  anything that reads the `IconTheme`), drawn at the part's size and ink:
  `NeumorphicIconButton(Icon(NeumorphicGlyphs.share), semanticLabel: 'Share', onPressed: share)`. The glyphs the parts
  draw themselves (a back key, a select's arrow, a check) come from the theme's `glyphs`.
- **Layout.** Lay a page out with Flutter's `Column` and `Row` (`spacing:`), `Wrap`, `GridView` and `Expanded`.
  `NeumorphicRow` is the look's page grid: `NeumorphicRow(spans: [8, 4], children: [main, aside])` stands its sections
  side by side from 1024 wide, at the 28 gutter a soft shadow needs and sharing a height, and stacks them below
  (`from: NeumorphicWindow.medium` keeps a list beside the item it opens on a tablet).
- **Copying a part.** To change a part beyond its style, copy its file from `lib/src/neumorphism/`, rename it and
  import `package:neumorphism_ui/neumorphism_parts.dart` in place of its sibling imports: the tokens, painters, layout
  helpers and lower pieces (`NeumorphicPanel`, `NeumorphicPanelRow`, `neumorphicIconSlot`, `NeumorphicColumn`,
  `NeumorphicChart`) the parts draw with. It keeps to the package's version, as the
  main library does.
- **Pages.** `NeumorphicPageRoute` pushes a page with the look's change; `NeumorphicApp` builds its named routes with it.

## Good to know

- **Imports.** `package:neumorphism_ui/neumorphism_ui.dart` holds every part, `NeumorphicApp` included, and
  re-exports Flutter's widgets and ui_core (`RawForm`, `RawNamedPalette`, `RawWidgetsLocalizations`), so a file of
  widgets needs no other import. The parts draw `NeumorphicGlyphs`, from Lucide; for other icons add
  lucide_icons_flutter.
- **The app.** `NeumorphicApp` is the app, as `CupertinoApp` is Cupertino's: a `WidgetsApp` that picks the theme
  by day or by night (`theme:`, `darkTheme:`, `brightness:`), paints the background behind the app, pushes its
  routes with the look's page change (`NeumorphicPageRoute`, iOS's swipe back included), draws the look's scroll bar
  (`NeumorphicScrollBehavior`), speaks ui_core's 30 languages and gives a text field's menu its words. Its `.router`
  constructor takes a go_router's `routerConfig`. Call `await neumorphicLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Manrope, the bundled
  face.
- **On another app widget.** An app on `MaterialApp`, `CupertinoApp` or `WidgetsApp` mounts the look in its
  `builder:` with `NeumorphicHost(child: child!)`: the same theme, background and toasts, and a `MaterialPageRoute`
  under it takes the look's page change. The app's own scroll views keep that app's scroll bar; give it
  `scrollBehavior: const NeumorphicScrollBehavior()` for the look's. The look's own parts show one bar each either way.
- **The shell.** `NeumorphicAppShell` puts the app's destinations (`NeumorphicDestination`s: a label and an icon) in a raised tab bar at
  a phone's foot and in a sidebar down the start from 1024 wide, the current one pressed in. Each destination keeps
  its own stack of pages (`branches`): a pushed page keeps the sidebar while the tab bar steps away (`hideBarOnPush`),
  and back pops it. `NeumorphicBrandRow` names the app at the sidebar's head and atop each destination's first page,
  where the page's `actions:` stand at the end and its `lead:` takes the name's place. Toasts keep clear of the tab
  bar.
- **Pages and rows.** A `NeumorphicScaffold` is a bar, a body and a `footer` for the page's actions, held to
  `maxWidth` (1264 by default) on a wide window. A footer holds one `NeumorphicButton.filled` and at most one more,
  such as a destructive one: two `wide` buttons in a `Row` of `Expanded`s share a phone's width and end where the
  page's words end on a desktop. A `NeumorphicListTile` pushes its page with Flutter's own route, and the pushed
  page's bar has the back key; `selected: true` marks the row whose book is open beside the list. A row's `trailing`
  stays at its end on the title's line while the title keeps 7 ems beside it: below 520 wide a wider one, or any at
  twice the text, moves under the words, so a list's rows take one shape. `NeumorphicStatus(live: true)` sets a status
  that matters now in the accent with a lit dot; `NeumorphicTag` is a kind or a count, the same grey whatever it says.
- **Forms.** `NeumorphicTextFormField` is a Flutter `FormField`: in a `Form`, its `validator` and `onSaved` take part
  in `validate()`, `save()` and `reset()`, and its error shows under it in the danger ink with a warning glyph.
  `NeumorphicDateField`, `NeumorphicSelect`, `NeumorphicSegmentedButton`, `NeumorphicRadioGroup`,
  `NeumorphicSwitchRow`, `NeumorphicCheckRow` and `NeumorphicSlider` keep their own value: they take `value` and
  `onChanged` from the app's state, the form passes them by, and the app checks them on save and puts them back
  itself; a date field and a select take an `errorText`. A segmented button, a radio group or a slider takes its
  label, help and error from a `NeumorphicFormField` round it, which names it once (leave the slider's `semanticLabel`
  empty there); a slider shows no number, so write its value in the field's `helperText`. Set the form's
  `autovalidateMode` to `AutovalidateMode.onUserInteraction` after a save fails, and each error clears as it is put
  right. `reset()` brings a field with a controller back to the words it was last built with, so clear the controllers
  after it. Every field takes its column's width.
- **Dates.** `NeumorphicDateField` takes a null day with a `hintText` such as "Not yet", opens the look's calendar and
  writes the day with its year ("Nov 26, 2026" in American English), as `NeumorphicFormat.mediumDate(context, day)`
  does.
- **Dialogs and toasts.** `showNeumorphicDialog` completes with what its route pops, null when dismissed. A button
  with `isDestructiveAction: true` sets its words and a warning glyph in the danger ink on a plain key, so Delete
  never looks like Keep or Save. `showNeumorphicSnackBar` says what happened.
- **States, focus and hover.** States show as depth, not lines or fades: a press sinks, keyboard focus lifts a raised
  part (its shadows deeper and sharper) and deepens a field (its label turning to the accent's ink), and a disabled
  part keeps its shape at half depth with quiet words. Hover changes nothing on a part's face; the pointer's cursor
  says what it does. Hover still shows where it tells something: an open menu's row, a tooltip, a chart's readout, a
  rating's preview, a calendar day, a file drop target.
- **Touch and motion.** Every control takes at least 40 by 40 (ui_core's `RawTapTargets`; an app's `RawTapTargetScope`
  raises it). Nothing bounces; under Reduce Motion a part jumps to its end and a dialog or sheet dissolves where it
  stands.
- **Telling states apart.** In Porcelain, words read clearly on every face and well by day and by night; a check, a
  slider's value and every part without words is told by colour and by mark; a chosen segment by its depth and bold
  words together.
- **Text size.** Controls grow taller with the reader's text; destinations take two lines, dialogs and sheets scroll,
  and calendar days and dial numbers scale up to 1.3 times, their full words heard by a screen reader.
- **Languages and right to left.** In a right-to-left locale every part mirrors and the light moves to the top right;
  figures, times and codes stay left to right. Give `NeumorphicApp` `supportedLocales:
  RawWidgetsLocalizations.supportedLocales`: it brings the words every look shares (Cancel, Today, Close) in ui_core's
  30 languages, Neumorphism's own and its dates in the app's locale, and the reading direction, so no
  `flutter_localizations` is needed. An app on `MaterialApp` lists `RawWidgetsLocalizations.delegate`,
  `NeumorphicLocalizations.delegate` and material_ui's `GlobalMaterialLocalizations.delegates` itself. A few of the look's own words (a file drop's prompts) stay English unless the app
  subclasses `NeumorphicLocalizations`; short weekday names are English. Numbers take the reader's digits. Manrope
  covers Latin; other scripts fall back to the platform's fonts.
- **Testing.** Tap a part, not its words: `find.widgetWithText(NeumorphicListTile, 'Stoner')`. Tests pass without
  `neumorphicLoadFonts()`; call it in `setUpAll` when a test measures a layout or compares goldens.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. neumorphism_ui depends on ui_core
^2.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui, intl and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Manrope uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
