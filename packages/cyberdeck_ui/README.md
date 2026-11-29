# cyberdeck_ui

Flutter controls cut like a cyberdeck. Every part is a flat box with its corners cut off at 45°, sized to the part; words are condensed capitals; a chosen thing inverts to a block of the fill ink; and the keyboard's focus is four small pips at the cut corners. Night first, in six palettes, each with a day.

**[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/)** ·
[API reference](https://pub.dev/documentation/cyberdeck_ui/latest/) ·
[All the looks](https://wenkaifan0720.github.io/flutter_design_systems/docs/)

## Install

```sh
flutter pub add cyberdeck_ui material_ui lucide_icons_flutter
```

Or in `pubspec.yaml`:

```yaml
dependencies:
  cyberdeck_ui: ^0.1.1
  material_ui: ^1.9.0
  lucide_icons_flutter: ">=3.1.25 <5.0.0"
```

`material_ui` is Flutter's Material library as a package (a new Flutter 3.50 app already depends on it): your app's `MaterialApp`. Cyberdeck is drawn for Lucide's icons: parts that take an `IconData` (a destination, a menu item) take `LucideIcons` from `lucide_icons_flutter`, which `cyberdeck_ui` doesn't re-export (an app with icons of its own can leave it out).

`CyberdeckHost` works under `MaterialApp`, `CupertinoApp`, and `WidgetsApp`. Load the bundled fonts before `runApp` so the first frame uses Saira and Share Tech Mono rather than a system fallback:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await cyberdeckLoadFonts();
  runApp(
    MaterialApp(
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: cyberdeckPageTransitions,
        ),
      ),
      builder: (context, child) => CyberdeckHost(child: child!),
      home: CyberdeckScreen(
        topBar: const CyberdeckAppBar(title: 'Shelf'),
        body: CyberdeckButton.primary(
          onPressed: () {},
          child: const Text('Save book'),
        ),
      ),
    ),
  );
}
```

## The look

- **The cut.** One 45° bevel at every corner, its size the part's: 4 for a tag or keycap, 6 for a chip or checkbox, 10 for a button or field, 16 for a card, 18 for a dialog or sheet. Edges are 1 px lines.
- **Three inks with fixed jobs.** `fill` is the main action and whatever is chosen; `line` outlines and focuses; `mark` is for charts and counts. Words never take a palette's ink on the ground except as `lineInk`, toned to read 4.5:1.
- **Selection inverts.** A chosen chip, tab, segment, or row is a block of the fill ink with its words in `onFill`; nothing gains a ring or a tint.
- **Focus is corner pips**, for the keyboard only (Tab, a hardware keyboard, switch access), never after a tap or click: two on a checkbox, four round the radio's diamond, one at each corner elsewhere. The face trims each triangle into a small L at square corners. Fields, checkboxes and switches carry corner locks of the line ink at rest; where the focus ink is that ink or near it (by night, and Ice and Amber by day), the pips take the words' ink, or the line's ink for words where that is near it too, so focus never reads as rest.
- **Motion is short and linear**: 70 ms for hover and press, 220 ms to cut a page in from the reading end. Under Reduce Motion every change is a fade or instant.

## Palettes

`CyberdeckThemeData.palettes` lists all six (`RawNamedPalette`, ready for a palette picker); `CyberdeckThemeData.preset(id, brightness)` builds any one by night or by day.

| id | fill | line | mark |
| --- | --- | --- | --- |
| `acid` (default) | acid yellow | cyan | magenta |
| `ice` | cyan | cyan | yellow |
| `magenta` | magenta | cyan | yellow |
| `toxic` | lime | violet | cyan |
| `amber` | amber | bone | red-orange |
| `flare` | bone white (ink by day) | orange | cyan |

A brand's own inks: `CyberdeckThemeData.from(brightness: Brightness.dark, fill: brand)`.

A palette picker is a `CyberdeckRadioGroup<RawNamedPalette>` whose `secondaryOf` shows each palette's `swatchesFor(brightness)`, as the example's settings do. The first swatch is the fill ink: outline each swatch (1 px of `colors.edge`), so it still shows where it stands on that ink, as on a chosen `CyberdeckListTile`'s block.

## Reading the theme

`context.cyberdeckTheme` (or `CyberdeckTheme.of(context)`) is the theme in force under `CyberdeckHost`: `.colors` holds the inks (`.colors.brightness` says night or day), `.textTheme` the type (`title`, `body`, `mono`, `caption` and the rest), `.effects` the HUD layers.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget hours(BuildContext context) {
  final theme = context.cyberdeckTheme;
  final night = theme.colors.brightness == Brightness.dark;
  return Text(
    night ? '15 h 45 m tonight' : '15 h 45 m today',
    style: theme.textTheme.mono.copyWith(color: theme.colors.inkMuted),
  );
}
```

## Tuning the effects

Every decorative HUD layer is controlled by `CyberdeckEffects` on `CyberdeckThemeData.effects` (or `CyberdeckHost(effects:)`). Three presets dial the decorative chrome down without ever turning off the identity core (45° cuts, condensed capitals, inverted selection blocks, and keyboard corner focus pips) or breaking any contrast, touch-target, or RTL law:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';

// Full HUD cockpit (the default): grid + bay, brackets, bus traces, hazard
// stripes, ruler ticks, section indices, and boxed readouts.
final full = CyberdeckThemeData.night(effects: CyberdeckEffects.full);

// Quieter dashboard: faint grid, no brackets, bus traces, or ruler ticks;
// keeps hazard tape, section indices, and boxed status readouts.
final quiet = CyberdeckThemeData.night(effects: CyberdeckEffects.quiet);

// Bare identity core: flat ground and Cyberdeck's cut controls alone.
final plain = CyberdeckThemeData.night(effects: CyberdeckEffects.plain);

// Fine-tune one layer at a time with copyWith:
final custom = CyberdeckThemeData.preset(
  'ice',
  Brightness.dark,
  effects: CyberdeckEffects.quiet.copyWith(
    grid: CyberdeckGrid.off,
    connectors: true,
  ),
);
```

Knobs: `grid` (`CyberdeckGrid.on`, `.faint`, `.off`), `frameBrackets`, `connectors`, `hazardStripes`, `rulerTicks`, `sectionIndices`, and `readoutCasing`.

## Corners

Each part starts from its own symmetric bevel step on `CyberdeckThemeData.shapeScheme`. Its `style.corners` takes a step per corner through ui_core's `RawCorners` (`cornerFreedom: perCorner`, steps `none` to `extraLarge`; `full` clamps to `extraLarge`). Start and end mirror in RTL. Keep overrides vertically symmetric—for example, cut top corners and square bottom corners:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';

const card = CyberdeckCard(
  style: CyberdeckStyle(
    corners: WidgetStatePropertyAll(
      RawCorners(
        topStart: RawCorner.extraLarge,
        topEnd: RawCorner.extraLarge,
        bottomStart: RawCorner.none,
        bottomEnd: RawCorner.none,
      ),
    ),
  ),
  child: Text('Top corners cut, bottom corners square'),
);
```

Buttons, icon buttons, text fields, checkboxes, switches, chips, tabs, segments, list rows, navigation destinations, cards, dialogs, and toasts resolve these corners. An explicit corner border in `style.shape` takes precedence. The radio keeps its fixed diamond geometry.

## Components

- **Actions:** `CyberdeckButton` (`.primary`, `.text`, `isDestructiveAction`), `CyberdeckIconButton`, `CyberdeckButtonGroup`, `CyberdeckToggleGroup`, `CyberdeckSplitButton`, `CyberdeckLink`, `CyberdeckKbd`.
- **Inputs:** `CyberdeckTextField` (single- and multi-line), `CyberdeckSearchField`, `CyberdeckPasswordField`, `CyberdeckInputGroup`, `CyberdeckOtpField`, `CyberdeckNumberField`, `CyberdeckSelect`, `CyberdeckCombobox`, `CyberdeckTagInput`, `CyberdeckCheckbox` / `CyberdeckCheckboxListTile`, `CyberdeckRadio` / `CyberdeckRadioGroup`, `CyberdeckSwitch` / `CyberdeckSwitchListTile`, `CyberdeckSlider`, `CyberdeckRangeSlider`, `CyberdeckSegmentedButton`, `CyberdeckChip`, `CyberdeckRating`, `CyberdeckFileUpload`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker`, `CyberdeckTimePicker`, `CyberdeckCalendar`, `CyberdeckWheelPicker`, `CyberdeckColorPicker`, `CyberdeckFormField`.
- **Navigation:** `CyberdeckAppBar`, `CyberdeckStatusStrip` / `CyberdeckReadout`, `CyberdeckScaffold` (bar under 600, rail to 1024, side column past it), `CyberdeckScreen`, `CyberdeckTabBar`, `CyberdeckBreadcrumb`, `CyberdeckPagination`, `CyberdeckStepProgress`, `CyberdeckPageDots`, `CyberdeckMenuBar`, `CyberdeckCommandPalette` / `showCyberdeckCommandPalette`.
- **Containers:** `CyberdeckCard`, `CyberdeckHazard`, `CyberdeckListTile`, `CyberdeckDataFrame` / `CyberdeckListHeader`, `CyberdeckSectionHeader`, `CyberdeckDisclosure`, `CyberdeckTable`, `CyberdeckDataTable`, `CyberdeckDivider`, `CyberdeckScrollArea`, `CyberdeckSplitView`, `CyberdeckCarousel`, `CyberdeckReorderableList`, `CyberdeckSwipeActions`, `CyberdeckRefreshIndicator`, `CyberdeckTreeView`, `CyberdeckTimeline`, `CyberdeckAvatar`, `CyberdeckAvatarGroup`, `CyberdeckBadge`, `CyberdeckTag`, `CyberdeckMedia`, `CyberdeckEmptyState`, `CyberdeckDescriptionList`.
- **Overlays & feedback:** `CyberdeckDialog` / `showCyberdeckDialog`, `CyberdeckSheet` / `showCyberdeckBottomSheet` (stands on the shell's navigation bar only on phones, covering a page's footer; centered dialog on tablet and desktop), `CyberdeckSideSheet` / `showCyberdeckSideSheet`, `CyberdeckActionSheet` / `showCyberdeckActionSheet`, `CyberdeckPopover`, `CyberdeckHoverCard`, `CyberdeckTooltip`, `CyberdeckMenu` / `CyberdeckContextMenu`, `CyberdeckToaster` / `showCyberdeckToast`, `CyberdeckBanner`, `CyberdeckProgressBar`, `CyberdeckSpinner`, `CyberdeckSkeleton`, `CyberdeckStatusView`, `CyberdeckMeter`.
- **Charts:** `CyberdeckLineChart`, `CyberdeckBarChart`, `CyberdeckAreaChart`, `CyberdeckDonutChart`, `CyberdeckSparkline`.

Every part takes a `style` (`CyberdeckStyle`) over its theme slot, and interactive parts take a `statesController` to hold states for inspection.

## Languages and RTL

Give your `MaterialApp` the delegates the example uses and the locales it speaks:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget buildLocalizedApp() => MaterialApp(
  localizationsDelegates: const [
    // Flutter's Material, Cupertino, and Widgets words from material_ui.
    ...GlobalMaterialLocalizations.delegates,
    // ui_core's words, locale-formatted dates, and digits in 30 languages.
    RawWidgetsLocalizations.delegate,
  ],
  supportedLocales: const [Locale('en'), Locale('ar')],
  builder: (context, child) => CyberdeckHost(child: child!),
  home: const CyberdeckScreen(
    topBar: CyberdeckAppBar(title: 'Shelf'),
    body: Text('Your reading list'),
  ),
);
```

On `material_ui`, an app needs no `flutter_localizations` dependency: `GlobalMaterialLocalizations.delegates` comes from `package:material_ui/material_ui.dart`, and `RawWidgetsLocalizations.delegate` is re-exported by `cyberdeck_ui`. The gallery example (`example/lib/gallery.dart`) adds its own `ShelfLocalizations.delegate` beside those two for its English (`en`) and Arabic (`ar`) screens, drawing Arabic in the bundled Noto Kufi Arabic face with mirrored RTL layouts and zero positive tracking so cursive glyphs stay joined.

## Example

`example/lib/main.dart` is Shelf, a reading list in one file. `flutter run -t lib/gallery.dart` in `example/` opens the full interactive gallery: Overview, Shelf's screens (with wide desk layouts from 1200 px and live English/Arabic switching), every component page, the live Effects controls, the component inventory, and the state sheet.

## Fonts and licences

Saira, Share Tech Mono, and Noto Kufi Arabic are bundled under the SIL Open Font License 1.1 (`THIRD_PARTY_NOTICES/`). Icons in the example are Lucide (ISC / MIT).
