# neumorphism_ui

Neumorphism is a design system for Flutter that moulds every part from one background colour, raised or pressed in by
paired light and shadow, with one accent colour for what is live, across a full kit of navigation, forms, lists,
overlays, dials and charts, in six palettes by day and by night.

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
flutter pub add neumorphism_ui material_ui
```

## A first app

```dart
import 'package:material_ui/material_ui.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => NeumorphicHost(child: child!),
    home: const NeumorphicScaffold(
      topBar: NeumorphicAppBar(title: 'Books'),
      body: NeumorphicListTile(title: 'Stoner', subtitle: 'John Williams'),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Hearth, a home app built only from Neumorphism's parts, then every part, working, in every palette, by day and
by night.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `NeumorphicHost`, `NeumorphicAppShell`, `NeumorphicBrandRow`, `NeumorphicScaffold`, `NeumorphicAppBar`, `NeumorphicNavigationBar`, `NeumorphicNavigationRail`, `NeumorphicNavigationDrawer`, `NeumorphicSections`, `NeumorphicTabBar`, `NeumorphicBreadcrumb`, `NeumorphicPagination`, `NeumorphicStepProgress` |
| Forms | `NeumorphicButton` (`.filled`, `.text`), `NeumorphicIconButton`, `NeumorphicRoundButton`, `NeumorphicButtonGroup`, `NeumorphicSplitButton`, `NeumorphicLink`, `NeumorphicFormField`, `NeumorphicTextField`, `NeumorphicTextFormField`, `NeumorphicTextArea`, `NeumorphicPasswordField`, `NeumorphicSearchField`, `NeumorphicNumberField`, `NeumorphicInputOtp`, `NeumorphicSelect`, `NeumorphicSelectField`, `NeumorphicCombobox`, `NeumorphicMultiSelect`, `NeumorphicRadioGroup`, `NeumorphicCheckbox`, `NeumorphicCheckRow`, `NeumorphicSwitch`, `NeumorphicSwitchRow`, `NeumorphicSegmentedButton`, `NeumorphicToggleGroup`, `NeumorphicChip`, `NeumorphicSlider`, `NeumorphicRangeSlider`, `NeumorphicRating`, `NeumorphicColorPicker`, `NeumorphicDateField`, `NeumorphicCalendar`, `NeumorphicDatePicker`, `NeumorphicDateRangePicker`, `NeumorphicTimePicker`, `showNeumorphicDatePicker` |
| Lists and data | `NeumorphicListSection`, `NeumorphicListTile`, `NeumorphicDescriptionList`, `NeumorphicReorderableListView`, `NeumorphicTreeView`, `NeumorphicTable`, `NeumorphicDataTable`, `NeumorphicCard`, `NeumorphicWell`, `NeumorphicSlab`, `NeumorphicAvatar`, `NeumorphicAvatarGroup`, `NeumorphicMonogram`, `NeumorphicMedia`, `NeumorphicDial`, `NeumorphicKnob`, `NeumorphicGauge` |
| Overlays | `NeumorphicDialog`, `showNeumorphicDialog`, `NeumorphicBottomSheet`, `NeumorphicActionSheet`, `NeumorphicMenu`, `NeumorphicPopover`, `NeumorphicHoverCard`, `NeumorphicTooltip`, `NeumorphicContextMenu` |
| Feedback | `showNeumorphicToast`, `NeumorphicStatus`, `NeumorphicTag`, `NeumorphicBadge`, `NeumorphicBanner`, `NeumorphicEmptyState`, `NeumorphicErrorState`, `NeumorphicLoadingState`, `NeumorphicSkeleton`, `NeumorphicLinearProgressIndicator`, `NeumorphicCircularProgressIndicator`, `NeumorphicMeter` |
| Charts | `NeumorphicLineChart`, `NeumorphicAreaChart`, `NeumorphicBarChart`, `NeumorphicPieChart`, `NeumorphicSparkline` |

## Palettes

`NeumorphicThemeData.palettes` holds six palettes, each by day and by night:

- **Porcelain** (`porcelain`, the default): grey-blue plaster and ultramarine; blue-slate and a clear cobalt at night.
- **Pompeii** (`pompeii`): warm limestone and cinnabar; dark umber and a coral glow at night.
- **Verona** (`verona`): green-grey plaster and malachite; deep green and mint at night.
- **Siena** (`siena`): ochre plaster and burnt umber; olive-brown and amber at night.
- **Tyrian** (`tyrian`): mauve-grey plaster and Tyrian purple; aubergine and orchid at night.
- **Capri** (`capri`): sea-grey plaster and Capri's blue-green; sea-slate and aqua at night.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, its colours by day or
by night, which a picker draws beside each name (the example's settings put them in a `NeumorphicRadioGroup`). Hand
the chosen one to `NeumorphicHost(palette:)`; `NeumorphicThemeData.preset(id, brightness)` builds a stored id's theme
again, and an unknown id gives Porcelain. Each palette's factory (`NeumorphicThemeData.porcelain()` and its kin) takes
`Brightness.light` (the default) or `Brightness.dark`.

## Make it yours

- **Light and dark.** `NeumorphicHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new palette or brightness eases in (a cut under Reduce Motion).
- **A palette with your own settings.** `NeumorphicHost(density:, shapeScheme:)` stand over the palette's themes by
  day and by night, so a stored palette and a depth from your settings go together: `shapeScheme:
  NeumorphicThemeData.defaultShapeScheme.copyWith(depth: depth)`. `theme:` and `darkTheme:` take whole themes of your
  own; the one you leave out is the palette's. The window's width changes none of these.
- **Your own colours.** `NeumorphicThemeData.from(ground:, pigment:, brightness:)` derives a whole palette from a
  background colour (`ground`) and an accent colour (`pigment`): the background keeps its hue at a plaster's
  lightness, and the words, the accent's ink and the bars each take the nearest tone of their own hue that reads on
  every surface (ui_core's `RawPalette`). A theme's `typeface` (`NeumorphicTypeface`) sets other faces,
  `NeumorphicTypeface.app` uses fonts your app supplies, and its `fallback` faces reach every text style for a script
  Manrope lacks.
- **Density.** The platform's by default: compact with a pointer, standard on touch. A medium control in a row stands
  at the density's line, `NeumorphicChromeMetrics.lineOf(context)`: 48 standard, 44 comfortable, 40 compact.
- **Corners and depth.** `shapeScheme` opens within `NeumorphicThemeData.shapeLimits`, and the theme clamps a value
  outside them: the least corner 6, small 6 to 10, medium 8 to 16, large and extra large 14 to 28, a capsule's end 24,
  and the depth 0.5 to 1.5 (shallower reads as flat print, deeper as a toy). Radios, avatars and thumbs stay circles,
  chips, badges, switches and segmented tracks capsules, and a face inside another takes the outer radius less the
  inset, never under 6. A style's `shape` takes a `NeumorphicRoundedBorder` (6 or more), a `NeumorphicStadiumBorder`
  or a `NeumorphicCircleBorder`; a sharper corner fails an assert in debug builds. A style's `corners` (`RawCorners`)
  sets one part's corners by step, the start and end ones following the reading direction; `shape` wins over it.
- **High contrast.** It follows the device (`MediaQuery.highContrastOf`) and prints a fine outline on every part;
  `copyWith(highContrast: true)` forces it on. Otherwise nothing draws an outline: depth alone finds every edge. A
  style's `side` and `edge` print a rim in either mode; keep them for a high-contrast rim of your own.
- **One part, or one subtree.** Component themes cover buttons, fields, chips, checkboxes, radios, switches, sliders,
  segmented buttons, steppers, date and time pickers, cards, raised surfaces, badges and avatars; a widget's `style:`
  (`NeumorphicStyle`: `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  `textStyle`, `iconSize`, each by state) wins over its component theme. `NeumorphicTheme(data:)` restyles a subtree
  (a quieter side panel is the same surface at depth 0.75), `NeumorphicTheme.of(context)` reads the theme in scope and
  `AnimatedNeumorphicTheme` eases between two; the theme has `copyWith`, `lerp` and equality. To make one thing say
  more, give it the accent: `NeumorphicButton.filled` for the one action that matters.
- **Copying a part.** To change a part beyond its style, copy its file from `lib/src/neumorphism/`, rename it and
  import `package:neumorphism_ui/neumorphism_parts.dart` in place of its sibling imports: the tokens, painters and
  lower pieces (`NeumorphicPanel`, `NeumorphicChart`) the parts draw with. It keeps to the package's version, as the
  main library does.
- **Pages.** Under `NeumorphicHost` the app's own routes (a `MaterialPageRoute`) take the look's page change.

## Good to know

- **Imports.** `package:neumorphism_ui/neumorphism_ui.dart` holds every part, `NeumorphicHost` included, and
  re-exports Flutter's widgets and ui_core (`RawForm`, `RawNavigationDestination`, `RawNamedPalette`,
  `RawWidgetsLocalizations`), so a file of widgets needs no other import. `package:material_ui/material_ui.dart`
  brings `MaterialApp`; import it rather than `package:flutter/material.dart`. On Flutter 3.50 or later a new
  project already has material_ui, so `flutter pub add neumorphism_ui` is enough there. The parts draw
  `NeumorphicGlyphs`, from Lucide; for other icons add lucide_icons_flutter.
- **The host.** `NeumorphicHost`, in the app's `builder`, is the one mount: it picks the theme by day or by night,
  paints the background behind the app, gives its routes the look's page change and holds the toasts. A `CupertinoApp`
  or a `WidgetsApp` takes the same `builder:`. Call `await neumorphicLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Manrope, the bundled
  face.
- **The shell.** `NeumorphicAppShell` puts the app's destinations (`RawNavigationDestination`s) in a raised tab bar at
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
  never looks like Keep or Save. `showNeumorphicToast` says what happened.
- **States, focus and hover.** States show as depth, not lines or fades: a press sinks, keyboard focus lifts a raised
  part (its shadows deeper and sharper) and deepens a field (its label turning to the accent's ink), and a disabled
  part keeps its shape at half depth with quiet words. Hover changes nothing on a part's face; the pointer's cursor
  says what it does. Hover still shows where it tells something: an open menu's row, a tooltip, a chart's readout, a
  rating's preview, a calendar day, a file drop target.
- **Touch and motion.** Every control takes at least 40 by 40 (ui_core's `RawTapTargets`; an app's `RawTapTargetScope`
  raises it). Nothing bounces; under Reduce Motion a part jumps to its end and a dialog or sheet dissolves where it
  stands.
- **Contrast.** Text reads at 4.5:1 or more in every palette, by day and by night; every check, a slider's value and
  every part without words reach 3:1 by colour or mark; a chosen segment is told by its depth and bold words together.
- **Text size.** Controls grow taller with the reader's text; destinations take two lines, dialogs and sheets scroll,
  and calendar days and dial numbers scale up to 1.3 times, their full words heard by a screen reader.
- **Languages and right to left.** In a right-to-left locale every part mirrors and the light moves to the top right;
  figures, times and codes stay left to right. Give the app `localizationsDelegates:
  [RawWidgetsLocalizations.delegate, NeumorphicLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`: the words every look shares (Cancel, Today, Close) in
  ui_core's 30 languages, Neumorphism's own and its dates in the app's locale, and Material's from material_ui, so no
  `flutter_localizations` is needed. A few of the look's own words (a file drop's prompts) stay English unless the app
  subclasses `NeumorphicLocalizations`; short weekday names are English. Numbers take the reader's digits. Manrope
  covers Latin; other scripts fall back to the platform's fonts.
- **Testing.** Tap a part, not its words: `find.widgetWithText(NeumorphicListTile, 'Stoner')`. Tests pass without
  `neumorphicLoadFonts()`; call it in `setUpAll` when a test measures a layout or compares goldens.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. neumorphism_ui depends on ui_core
^0.9.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui, intl and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Manrope uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
