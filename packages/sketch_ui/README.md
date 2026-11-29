# sketch_ui

Sketch is a Flutter widget library that draws an app's controls in pencil on calm paper. Every frame is a line
drawn by a steady hand round a regular shape: a box, a pill or a circle, never a blob. Titles, labels and keys are
hand-lettered (Caveat); words and numbers stay in a calm, even print (Shantell Sans). The main action, an error and
the chosen option are drawn twice. Focus after a key is drawn in the part, never a ring: a zigzag under a part's
words, a field's box drawn twice, or a light hatch inside a small control's face. Six inks, each by day and by night.

**[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/)** · [API reference](https://pub.dev/documentation/sketch_ui/latest/) · [All the looks](https://wenkaifan0720.github.io/flutter_design_systems/docs/)

## Install

```sh
flutter pub add sketch_ui
```

Your app's `MaterialApp` comes from `material_ui`, Flutter's Material as a package (from Flutter 3.50 it leaves the
SDK): `flutter pub add material_ui`. A `CupertinoApp` or a plain `WidgetsApp` works as well. `sketch_ui` re-exports
ui_core, so `RawWidgetsLocalizations`, `RawStyle` and the `Raw*` parts come with it. Sketch's parts draw their
glyphs from Lucide; add `lucide_icons_flutter` for your own icons.

A whole app: Sketch's faces loaded, `SketchHost` over the app, one page and one key.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await sketchLoadFonts();
  runApp(
    MaterialApp(
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: sketchPageTransitions,
        ),
      ),
      builder: (context, child) => SketchHost(child: child!),
      home: SketchScreen(
        topBar: const SketchAppBar(title: 'Books'),
        body: SketchButton.primary(
          onPressed: () {},
          child: const Text('Add a book'),
        ),
      ),
    ),
  );
}
```

## Mount SketchHost

`SketchHost` is the one mount. Put it in your app's `builder:`, above the navigator, so every page, dialog and sheet
stands inside it. It gives the theme for the brightness in force (day or night, as the device is, or `brightness:`),
moves between them on a calm spring, and holds the layer toasts show in (`showSketchToast` needs it). Choose an ink
with `palette:` (one of `SketchThemeData.palettes`), pass your own `theme:` and `darkTheme:`, or turn the decorative layers down with `effects:`.

## The parts

Every part answers its keys, pointer and screen reader, with a 40 px touch floor.

- Actions: `SketchButton`, `SketchButton.primary` (inked in the accent, drawn twice), `SketchButton.text`,
  `SketchIconButton`, `SketchButtonGroup`, `SketchSplitButton`, `SketchLink`, `SketchKbd`.
- Fields: `SketchTextField` (one line or many), `SketchSearchField`, `SketchPasswordField`, `SketchInputGroup`,
  `SketchOtpField`, `SketchNumberField`, `SketchSelect`, `SketchCombobox`, `SketchTagInput`,
  `SketchFileUpload`, and `SketchField` for a label, help and error round any control.
- Choices: `SketchCheckbox`, `SketchRadioGroup`, `SketchSwitch` (and `SketchSwitchListTile`), `SketchChip`,
  `SketchSegmentedButton` (one choice or many, a toggle group), `SketchSlider`, `SketchRangeSlider`,
  `SketchRating`.
- Dates and pickers: `SketchDatePicker`, `SketchDateRangePicker`, `SketchTimeField`, `SketchCalendar`,
  `SketchWheelPicker`, `SketchColorPicker`. A date field writes the day in the app's locale ("Nov 23, 2026" in
  English).
- Navigation: `SketchAppBar`, `SketchScaffold` (the places at a phone's foot, a rail from 600, a side column from
  1024), `SketchNavigationBar`, `SketchNavigationRail`, `SketchSideNavigation`, `SketchTabBar`,
  `SketchBreadcrumb`, `SketchPagination`, `SketchStepProgress`, `SketchPageDots`, `SketchMenuBar`,
  `SketchCommandPalette`, `SketchScreen`.
- Containers: `SketchCard`, `SketchListTile`, `SketchListGroup`, `SketchSectionHeader`, `SketchDisclosure`,
  `SketchTable`, `SketchDataTable` (sort, select, pages), `SketchDivider`, `SketchScrollArea`,
  `SketchSplitView`, `SketchCarousel`, `SketchReorderableList`, `SketchSwipeRow`, `SketchPullToRefresh`,
  `SketchTree`, `SketchTimeline`, `SketchAvatar`, `SketchAvatarGroup`, `SketchBadge`, `SketchTag`,
  `SketchMedia`, `SketchDescriptionList`.
- Overlays: `showSketchDialog` and `SketchDialog`; `showSketchBottomSheet`, a sheet standing on the bottom bar on
  a phone and the dialog on a desk (from 1024); `showSketchSideSheet`; `showSketchActionSheet`; `SketchPopover`,
  `SketchHoverCard`, `SketchTooltip`, `SketchMenu`, `SketchContextMenu`; `showSketchToast`; `SketchBanner`.
- Feedback: `SketchProgressBar`, `SketchSpinner`, `SketchSkeleton`, `SketchStatusView` (empty, loading, error,
  offline, success), `SketchMeter`.
- Charts: `SketchLineChart`, `SketchAreaChart`, `SketchBarChart`, `SketchPieChart`, `SketchSparkline`; each
  series hatched at its own angle, so series part without colour. Hover, a finger or the arrow keys pick a point,
  and a screen reader hears the data.
- The pencil: `SketchFrame` draws any widget's frame from a `SketchInk` (its paper, its line, a second pass, a
  wash and hatching); `SketchRule` draws one line along a side. A line is drawn from a seed, so a part draws the
  same line every frame, and its wobble is at most 4% of the frame's short side, so a circle stays a circle.

Sketch answers every component the looks share but the floating action button: a screen's one main action stays on
the page, as the primary button or in the app bar. `SketchInventory.registry`
(`package:sketch_ui/sketch_parts.dart`) lists them all, each with a live specimen.

## Inks

`SketchThemeData.palettes` names the six, each by day and by night: Blue (`blue`, the default), Graphite
(`graphite`), Indigo ink (`indigo`), Sepia (`sepia`), Forest (`forest`) and Plum (`plum`).
`SketchThemeData.preset(id, brightness)` dresses one; `SketchThemeData.from(brightness:, accent:)` builds one from a
brand's colour and can set the faces (`fontFamily:`, `handFontFamily:`). A page reads its colours from
`SketchTheme.of(context).colors`. Words read 4.5:1 and marks 3:1 in all twelve.

```dart
SketchHost(palette: SketchThemeData.palettes[3], child: app); // Sepia
```

## Tuning the effects

`SketchThemeData.effects` (and `SketchHost.effects`) holds the look's decorative layers, each its own knob. Three
presets start you off; `copyWith` moves one knob.

- `SketchEffects.full` (the default) is the look as drawn.
- `SketchEffects.quiet` keeps the hand with the loud layers off: a calmer wobble, the line barely past its corners,
  the second pass close, sparse hatching, and still motion.
- `SketchEffects.plain` is the identity core alone: a steady line, square corners met exactly, one heavier line for
  emphasis, flat tints, still motion.

```dart
// The loud layers off.
SketchHost(effects: SketchEffects.quiet, child: app);

// Only the identity.
SketchHost(effects: SketchEffects.plain, child: app);

// One layer at a time: quiet with the dense hatching back, on a theme of your own.
SketchTheme(
  data: SketchThemeData.light().copyWith(
    effects: SketchEffects.quiet.copyWith(hatch: SketchHatch.dense),
  ),
  child: app,
);
```

| Knob | Values | Layer |
| --- | --- | --- |
| `wobble` | `1` (default) down to `SketchEffects.leastWobble` (0.3) | how much a line wobbles |
| `overshoot` | `1` (default) to `0` | how far a line runs past a square corner |
| `secondPass` | `apart` (default), `close`, `off` | the second pass that marks emphasis; off draws one heavier line |
| `hatch` | `dense` (default), `sparse`, `flat` | the hatching in a switch's track, a progress fill, a tag's band |
| `drawOn` | `true` (default), `false` | the focus scribble and a tick drawn on from their start |
| `pageTravel` | `true` (default), `false` | a new page travelling up as it settles |
| `tilt` | `true` (default), `false` | a dialog turning a hair as it is laid down |

What no knob reaches: a fine steady line on a regular shape (the wobble never goes below `leastWobble`), paper and
ink surfaces, the handwritten labels, and the laws: words 4.5:1 and marks 3:1 in all six inks by day and by night,
the 40 px touch floor, focus inside the part, text up to 200%, right to left mirrored. The example's Settings has an
Effects group that sets every knob live.

## The corners Sketch opens

Sketch's own corners are square: every step of its scale (`SketchShapes.scheme`) is 0, and only `RawCorner.full`
rounds (a pill, a circle). Its laws (`SketchShapes.limits`) open the scale inside bands, and let an app give each
corner its own step (`cornerFreedom: RawCornerFreedom.perCorner`): a drawn line goes round any regular shape.

| Step | Sketch | Band |
| --- | --- | --- |
| `extraSmall` | 0 | 0 to 6 |
| `small` | 0 | 0 to 8 |
| `medium` | 0 | 0 to 12 |
| `large` | 0 | 0 to 16 |
| `extraLarge` | 0 | 0 to 16 |
| Stroke | 1.5 | 1.2 to 2 |
| Depth | none | not opened |

Open the scale on the theme, then give a part its corners through its `style:` (`RawStyle.corners`); the pencil
draws round them and start and end mirror right to left. Keep a shape symmetric about its upright middle: the two
top corners alike and the two bottom ones alike. The parts' own corners stay symmetric.

```dart
SketchTheme(
  data: SketchThemeData.light().copyWith(
    shapes: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 4,
        small: 6,
        medium: 8,
        large: 12,
        extraLarge: 16,
      ),
      stroke: 1.5,
      depth: 0,
    ),
  ),
  // A card whose top corners round more than its foot.
  child: SketchCard(
    style: const RawStyle(
      corners: WidgetStatePropertyAll(
        RawCorners(
          topStart: RawCorner.large,
          topEnd: RawCorner.large,
          bottomStart: RawCorner.extraSmall,
          bottomEnd: RawCorner.extraSmall,
        ),
      ),
    ),
    child: const Text('A shelf of its own'),
  ),
);
```

The example's Overview shows a card and a key with these corners.

## Accessibility and languages

Every part is built on ui_core: keyboard operation, screen reader names and roles, a 40 px touch floor, Reduce Motion
(a page change becomes a fade, the scribble appears whole), text up to 200%, and right to left. Focus shows under the
keyboard alone. Sketch's words come from `RawWidgetsLocalizations`, so dates, times and numbers follow the app's
locale.

Give your `MaterialApp` the delegates and the locales it speaks:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';

Widget buildLocalizedApp() => MaterialApp(
  localizationsDelegates: const [
    // Flutter's Material, Cupertino and Widgets words, from material_ui.
    ...GlobalMaterialLocalizations.delegates,
    // ui_core's words, dates and digits in 30 languages.
    RawWidgetsLocalizations.delegate,
  ],
  supportedLocales: const [Locale('en'), Locale('ar')],
  builder: (context, child) => SketchHost(child: child!),
  home: const SketchScreen(
    topBar: SketchAppBar(title: 'Shelf'),
    body: Text('Your reading list'),
  ),
);
```

Sketch's two hands have no Arabic letters: Caveat draws Latin and Cyrillic, Shantell Sans Latin, Vietnamese and
Cyrillic. So Sketch bundles Noto Sans Arabic (Regular and Bold, the Arabic blocks only) and every one of its styles
falls back to it: a page in Arabic is set in one even print, the same on every platform, beside the hand-lettered
Latin. It is a print, not a hand; Sketch has no Arabic handwriting. A script neither the hands nor Noto Sans Arabic
draws (Hebrew, Chinese, Japanese, Korean…) falls back to the platform's face. An app that sets its own `fontFamily:`
in `SketchThemeData.from` brings its own faces for every script.

## Example

The example is Shelf, a reading notebook set in Sketch, in ten screens: the Overview, Books, a book's page, the form
that adds one (and the same form with an error), removing a book, sorting the list, lending a book (its due date in
the app's locale), the reading log, and Settings with Appearance and Effects side by side on a desk. The Overview ends
in a page for every group of parts and the Inventory, a live specimen of each part.

Shelf speaks English and Arabic (Settings › Language, or `?lang=ar` on the web build, where `dir=rtl` opens it in
Arabic too): its words are its own, its days, months and digits ui_core's for the same locale, so a book's start date
and the date field write a day alike ("Nov 12, 2026"; "١٢ نوفمبر ٢٠٢٦"). The parts' pages keep their English
specimens.

## Licence

Sketch's code is BSD-3-Clause. Caveat, Shantell Sans and Noto Sans Arabic are under the SIL Open Font License 1.1;
Lucide's glyphs under ISC and MIT. See THIRD_PARTY_NOTICES.
