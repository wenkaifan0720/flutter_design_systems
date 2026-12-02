# cyberdeck_ui

Cyberdeck is a design system for Flutter cut like a cyberdeck: every part a flat box with its corners cut off at 45°,
sized to the part, condensed capitals for words, a chosen thing inverted to a block of the fill ink and the keyboard's
focus as small pips at the cut corners, across navigation, forms, lists, overlays and charts, night first, each night
with its day.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/desktop_light.webp" width="72.7%" alt="Cyberdeck on a 1024 × 768 desktop by day: a side column of places, the book list beside the open book's form, boxes cut at 45°, a yellow Save on a pale ground.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/phone_light.webp" width="25.2%" alt="Cyberdeck on a 375 × 812 phone by day: the book list with cut-corner status tags on a pale ground, above a navigation bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Cyberdeck on a 1024 × 768 desktop by night: the same list and form on near-black, their edges lit in yellow and cyan.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/cyberdeck_ui/screenshots/phone_dark.webp" width="25.2%" alt="Cyberdeck on a 375 × 812 phone by night: the book list and the navigation bar on near-black.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=cyberdeck) · [API reference](https://pub.dev/documentation/cyberdeck_ui/latest/)

## Install

```sh
flutter pub add cyberdeck_ui
```

## A first app

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() => runApp(
  const CyberdeckApp(
    home: CyberdeckScreen(
      topBar: CyberdeckAppBar(title: Text('Books')),
      body: CyberdeckListTile(title: Text('Stoner')),
    ),
  ),
);
```

`CyberdeckApp` is the whole app: Cyberdeck's theme by night and by day, its page change, its words and each language's
reading direction, with no other import. On Flutter 3.50 or later a new project's `lib/main.dart` imports material_ui
and builds a `MaterialApp`; replace it with this.

`example/lib/main.dart` grows this into Shelf, the app in the pictures, in one file: three destinations, a book list
that opens each book beside it on a wide window and on its own page on a phone, a form that checks its answers and
takes a date, a dialog answered, and settings with Cyberdeck's palette and Shelf's own. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) opens the full gallery: an overview, Shelf's screens (wide desktop layouts from 1200 and live
English and Arabic), every part on a page of its own, live effects controls, the parts inventory and the state sheet.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `CyberdeckApp` (`.router`), `CyberdeckHost`, `CyberdeckPageRoute`, `CyberdeckPage`, `CyberdeckScaffold` (`.branches`), `CyberdeckScreen`, `CyberdeckAppBar`, `CyberdeckStatusStrip`, `CyberdeckReadout`, `CyberdeckTabBar`, `CyberdeckBreadcrumb`, `CyberdeckPagination`, `CyberdeckStepProgress`, `CyberdeckPageDots`, `CyberdeckMenuBar`, `CyberdeckCommandPalette`, `showCyberdeckCommandPalette` |
| Forms | `CyberdeckButton` (`.primary`, `.text`), `CyberdeckIconButton`, `CyberdeckButtonGroup`, `CyberdeckToggleGroup`, `CyberdeckSplitButton`, `CyberdeckLink`, `CyberdeckKbd`, `CyberdeckTextField`, `CyberdeckSearchField`, `CyberdeckPasswordField`, `CyberdeckInputGroup`, `CyberdeckOtpField`, `CyberdeckNumberField`, `CyberdeckSelect`, `CyberdeckCombobox`, `CyberdeckTagInput`, `CyberdeckCheckbox`, `CyberdeckCheckboxListTile`, `CyberdeckRadio`, `CyberdeckRadioGroup`, `CyberdeckPaletteSwatch`, `CyberdeckSwitch`, `CyberdeckSwitchListTile`, `CyberdeckSlider`, `CyberdeckRangeSlider`, `CyberdeckSegmentedButton`, `CyberdeckChip`, `CyberdeckRating`, `CyberdeckFileUpload`, `CyberdeckDatePicker`, `CyberdeckDateRangePicker`, `CyberdeckTimePicker`, `CyberdeckCalendar`, `CyberdeckWheelPicker`, `CyberdeckColorPicker`, `CyberdeckFormField` |
| Lists and data | `CyberdeckCard`, `CyberdeckHazard`, `CyberdeckListTile`, `CyberdeckDataFrame`, `CyberdeckListHeader`, `CyberdeckSectionHeader`, `CyberdeckDisclosure`, `CyberdeckTable`, `CyberdeckDataTable`, `CyberdeckDivider`, `CyberdeckScrollArea`, `CyberdeckSplitView`, `CyberdeckCarousel`, `CyberdeckReorderableList`, `CyberdeckSwipeActions`, `CyberdeckRefreshIndicator`, `CyberdeckTreeView`, `CyberdeckTimeline`, `CyberdeckAvatar`, `CyberdeckAvatarGroup`, `CyberdeckMedia`, `CyberdeckDescriptionList` |
| Overlays | `CyberdeckDialog`, `showCyberdeckDialog`, `CyberdeckSheet`, `showCyberdeckBottomSheet`, `CyberdeckSideSheet`, `showCyberdeckSideSheet`, `CyberdeckActionSheet`, `showCyberdeckActionSheet`, `CyberdeckPopover`, `CyberdeckHoverCard`, `CyberdeckTooltip`, `CyberdeckMenu`, `CyberdeckContextMenu` |
| Feedback | `CyberdeckToaster`, `showCyberdeckToast`, `CyberdeckBanner`, `CyberdeckEmptyState`, `CyberdeckStatusView`, `CyberdeckBadge`, `CyberdeckTag`, `CyberdeckProgressBar`, `CyberdeckSpinner`, `CyberdeckSkeleton`, `CyberdeckMeter` |
| Charts | `CyberdeckLineChart`, `CyberdeckBarChart`, `CyberdeckAreaChart`, `CyberdeckDonutChart`, `CyberdeckSparkline` |

## Colour

Cyberdeck ships one palette, its own, acid: an acid-yellow `fill` for the main action and whatever is chosen, a cyan
`line` for outlines and focus, a magenta `mark` for charts and counts, on near-black by night and on pale paper by
day. `CyberdeckThemeData.of(brightness)` is its theme, what `CyberdeckApp` and `CyberdeckHost` show, and
`CyberdeckThemeData.defaultPalette` names it for a picker as a `RawNamedPalette` (an `id` to store, a `label` to show
and `swatchesFor(brightness)`, its three inks).

- **Your own palette.** Give `CyberdeckApp(palette:)` a `RawNamedPalette` of your own, such as `const
  RawNamedPalette(id: 'neon', label: 'Neon', swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
  darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)])`: its swatches are the fill, the line and
  the mark by day and by night (`CyberdeckThemeData.fromPalette`). The words on the fill take the page's ink or the
  ground's, whichever stands out more on it, and the line's words are the line ink toned toward the page.
  `CyberdeckThemeData.from(brightness:, fill:, line:)` takes a brand's inks directly, and `CyberdeckApp(theme:,
  darkTheme:)` takes the two themes.
- **A picker.** `CyberdeckPaletteSwatch(palette: palette)` draws a palette as a settings choice shows it: a small cut
  plate of its inks, the fill ink first and widest, edged and ruled in the ink of the words around it so every ink shows
  on any ground by night and by day, a chosen row's fill block too. The example's settings offer Cyberdeck's palette and
  Shelf's own, the swatch after each name as a `CyberdeckRadioGroup<RawNamedPalette>`'s `secondaryOf`.
- **Ready-made palettes.** The [docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/)
  show five more (ice, magenta, toxic, amber and flare), each designed by night and by day, as code to copy.

## Make it yours

Every value Cyberdeck draws is open. The theme carries the look's signature options, each part's slot in the theme
and its `style:` carry the rest, and a widget goes wherever words do. Left alone, Cyberdeck draws as it always has;
nothing an app passes is held to a band or moved to meet a rule.

- **Night and day.** `CyberdeckApp(brightness:)` left null follows the device; `Brightness.dark` or
  `Brightness.light` pins it. `theme` and `darkTheme` given to the app are used as they are.
- **Your own inks.** `CyberdeckThemeData.from(brightness:, fill:, line:)` builds a theme on a brand's inks, used as
  given; `colors.copyWith(...)` sets any other, the ground and the surfaces included.
- **Your own face.** `CyberdeckThemeData.from(typeface: RawTypeface(family:, package:, capHeight:, fallback:))` sets
  the type in an app's face (`CyberdeckTextTheme.saira` is Cyberdeck's own): a variable face with a width axis condenses
  the capitals as Saira does, `capHeight` (its cap height over its units per em) centres the labels on its capitals,
  and its letters fall back to `fallback`, then to Cyberdeck's Arabic face. `CyberdeckTheme` hands the face to ui_core's
  `RawTypefaceScope`, so a part of an app's own finds it there.
- **Glyphs.** Every glyph a part draws (a close, the chevrons, a check, a search, an empty state's mark) is drawn by
  role from `glyphs:`, ui_core's `RawGlyphs`; `CyberdeckThemeData.lucide` is the default.
  `glyphs: CyberdeckThemeData.lucide.merge(RawGlyphs({RawGlyph.close: (context) => const Text('×')}))` swaps a few, and
  `CyberdeckGlyph` names the look's own roles (`.empty`, `.image`, `.dateRange`, `.signal`).
- **Motion.** `motion: CyberdeckMotion(state:, toggle:, strip:, pips:, travel:)` sets each token as ui_core's
  `RawMotion`, a time on a curve or a spring; `CyberdeckMotion.standard` (70, 90, 110, 90 and 220 ms, linear) is
  Cyberdeck's and `.off` lands every part at once. A part's `style: CyberdeckStyle(motion:)` runs its own, and Reduce
  Motion or a `RawMotionScope` turns them off.
- **Your own tokens.** `extensions: RawThemeExtensions([MyBrand(...)])` carries an app's own values in the theme,
  lerped with it; `CyberdeckTheme.of(context).extension<MyBrand>()` reads one back.
- **Cuts.** `cutStyle:` takes any of ui_core's `RawCornerStyle`s for every part: `.bevel` (Cyberdeck's 45° cut, the
  default), `.notch`, `.step`, `.concave`, `.round` or `.continuous`. `cuts:` picks which corners every part cuts:
  `CyberdeckCuts.all` (the default), `.top`, `.bottom`, `.diagonal` (the top corner at the reading start and the
  bottom one at its end) or `.single` (the top corner at the reading end, as a folder's tab); a tab keeps its top pair
  over its panel. The sizes are `shapeScheme`'s steps: 4 for a tag or a key cap, 6 for a chip or a checkbox, 10 for a
  button or a field, 16 for a card, 18 for a dialog or a sheet;
  `shapeScheme: RawShapeScheme(corners: cyberdeckShapeScheme.corners.scaled(1.25))` cuts a quarter deeper. A style's
  `corners:` (ui_core's `RawCorners`, `none` to `full`) are drawn as given, start and end mirrored right to left, and
  a style's `shape:` takes any `OutlinedBorder` (`RoundedRectangleBorder`, `StadiumBorder`, `BeveledRectangleBorder`
  or the look's own `CyberdeckCutBorder`), the radio's diamond included.
- **Edges.** `lineStyle:` draws every part's edge `CyberdeckLineStyle.solid` (the default), `.dashed` (dashes spaced
  evenly round the cut), `.doubled` (two lines a stroke apart; a part under 24 px across keeps one), `.brackets` (the
  corners alone), `.rail` (a bar down the side at the reading start) or `.glow` (a tight bloom in the line's own ink), at
  `shapeScheme`'s `stroke` (1 by default). A style's `side:` sets a part's own edge colour and width.
  `CyberdeckCutBorder(style:, borderRadius:, line:)` draws the same edge on any `ShapeDecoration` of an app's own.
- **Selection.** `selection: CyberdeckSelection.invert` (a chosen row, chip, tab or segment becomes a block of the
  fill ink, the default), `.underline` (a bar along its foot) or `.bracket` (a bracket the whole height of each end),
  the last two over a wash of the fill ink.
- **Focus.** `focusIndicator: CyberdeckFocus.pips` (corner pips, the default), `.outline` or `.bracket`, shown for the
  keyboard only; `.none` for an app that marks focus its own way.
- **Lettering.** `CyberdeckTextTheme.from(colors, lettering: CyberdeckLettering(capitals:, condensed:, tracking:))`
  sets labels, titles and keys in capitals or as written, condenses them on the width axis (1 is Cyberdeck's, 0 the
  face's normal width) and tracks them as a share of Cyberdeck's.
- **HUD layers.** `effects: CyberdeckEffects(...)` sets every decorative layer: `grid: CyberdeckGrid(kind:, pitch:,
  strength:, nodes:, bay:, scanlines:)` (`CyberdeckGridKind.lines`, `.dots`, `.crosshairs`, `.hex` or `.none`;
  `CyberdeckGrid.on`, `.faint` and `.off` name three), `stripes: CyberdeckStripes(angle:, width:, gap:, color:,
  under:)` for the hazard tape, and `frameBrackets`, `connectors`, `hazardStripes`, `rulerTicks`, `sectionIndices`
  and `readoutCasing` on or off. `CyberdeckEffects.full` (the default, the whole cockpit), `.quiet` (a faint grid,
  hazard tape, section indices and boxed readouts) and `.plain` (a flat ground with the cut controls alone) are three
  ready mixes; `CyberdeckApp(effects:)` sets them over a palette's themes.
- **Words as widgets.** Every label, title and message takes a widget: a `Text` is set in Cyberdeck's lettering and
  centred on its capitals, any other widget (a `Row` with an icon, a `Text.rich`) is laid out as given, in the part's
  text style and icon colour. Fields take `label:`, `hint:`, `helper:` and `error:` widgets in place of
  their `labelText`, `hintText`, `helperText` and `errorText` strings. A screen reader reads a `Text`'s words; give any other widget the part's
  `semanticLabel`.
- **One part, or one subtree.** Every part takes `style:` (a `CyberdeckStyle`, ui_core's `RawStyle`) over its slot in
  the theme (`buttonStyle`, `cardStyle`, `tagStyle` and the rest; each part's documentation names its slot). Each
  value resolves per state, and one left null falls through to the next layer. Besides the colours, edge and shape, a
  style sets `shadows`, `backgroundBuilder` and `foregroundBuilder`, `mouseCursor`, `iconColor`, `alignment`,
  `fixedSize`, `minimumSize` and `maximumSize`, `tapTargetSize` and `motion`. `CyberdeckButton.styleFrom(fill:,
  foreground:, ...)` builds one from plain values with Cyberdeck's state tones (`CyberdeckStateTones`: a hover lifts the
  fill toward white, a press sinks it toward black). `CyberdeckTheme(data:, child:)`
  restyles a subtree, and interactive parts take a `statesController` to hold states for inspection.
- **Pages.** A page cuts in from the reading end in 220 ms: `CyberdeckApp` pushes `home`, `routes` and every page
  pushed by name with `CyberdeckPageRoute`; push your own with `CyberdeckPageRoute(builder:)`, or `CyberdeckPage` in a
  router's page list.

### Sizes and shapes

A part reads every slot of its style it draws: `fixedSize`, `minimumSize` and `maximumSize` size its face (a
checkbox, a radio, a switch's track, a control's height; a maximum under the part's own least caps it), `shape`,
`borderRadius` and `corners` outline it, and `side`, `padding`, `textStyle`, `iconSize`, `depth` and `shadows`
set the rest. `style:` wins over the theme's slot, which wins over the look's own. A face drawn small keeps a touch
target of 40 round it (`tapTargetSize` may raise it, never lower it), and a part's documentation names any slot it
can't apply. Under a shape an app gives a frame, the fills nested in it run concentric: a segmented button's chosen
fill, a data frame's chosen row and an input group's wells take the frame's radius less their inset, unless the nested
part's own `style:` gives a shape. `density:` moves every control's height at once (44 is Cyberdeck's; one step out
is 48). Through the theme, for every part of a kind:

```dart
final theme = CyberdeckThemeData.night().copyWith(
  density: const RawDensity(vertical: 1),
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(28)),
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
    ),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(64, 32)),
  ),
);
```

Or on one part, over the theme:

```dart
CyberdeckButton(
  style: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(56)),
  ),
  onPressed: launch,
  child: const Text('Launch'),
)
```

### Five presets

Five starting points, built with the API above alone. Each is a style and a palette: the style sets everything but the
colours (cuts, edges, HUD layers, lettering, selection, focus and the parts' sizes) on the colours it is given, so it can be worn in any
palette, as in `quietOpsStyle(CyberdeckColors.from(brightness: Brightness.dark, fill: myInk))`; the palette gives the
preset's own colours by day and by night. Each keeps Cyberdeck's laws (square corners or straight 45° cuts on a
symmetric set of corners, single solid lines, HUD marks of straight lines), and between them they show every cut, edge,
grid, selection, focus and lettering option that keeps those laws; the example app carries them in
`example/lib/presets/cyberdeck_presets.dart`. Copy the one nearest your brand and change what you like.

**Quiet ops**: small cuts, a faint dot grid, words as written. Slender: 40 high controls, an 18 checkbox, a 42 by 22 switch.

```dart
/// Quiet ops: a calm operations desk. Small cuts on every corner, a faint dot
/// grid and no brackets, traces, tape or ticks, words as written and barely
/// condensed, an underline for the selection and an outline for the focus.
/// Slender parts: 40 high controls, an 18 checkbox, a 20 radio and a 42 by
/// 22 switch.
CyberdeckThemeData quietOpsStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(capitals: false, condensed: 0.4),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    corners: cyberdeckShapeScheme.corners.copyWith(
      extraSmall: 2,
      small: 3,
      medium: 4,
      large: 6,
      extraLarge: 8,
    ),
  ),
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(
      kind: CyberdeckGridKind.dots,
      strength: 0.6,
      nodes: false,
      bay: false,
    ),
    frameBrackets: false,
    connectors: false,
    hazardStripes: false,
    rulerTicks: false,
  ),
  focusIndicator: CyberdeckFocus.outline,
  selection: CyberdeckSelection.underline,
  density: RawDensity.comfortable,
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(18)),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(20)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(42, 22)),
  ),
);

/// Quiet ops' sage and slate inks.
CyberdeckColors quietOpsPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFF8FD3B6) : const Color(0xFF2E6E58),
    line: night ? const Color(0xFF8FB0CF) : const Color(0xFF3C6488),
  );
}
```

**Blueprint**: blueprint blue by night, a whiteprint by day, the top corners cut on a fine grid. Square 20 checkboxes, a 48 by 24 switch.

```dart
/// Blueprint: a drawing office. The top corners cut, a fine line grid,
/// words as written at the face's normal width, brackets for the selection
/// and the focus, open readouts. Square checkboxes of 20, a 22 radio and a
/// 48 by 24 switch.
CyberdeckThemeData blueprintStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(capitals: false, condensed: 0),
  ),
  cuts: CyberdeckCuts.top,
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(pitch: 16, strength: 0.7, nodes: false),
    readoutCasing: false,
  ),
  focusIndicator: CyberdeckFocus.bracket,
  selection: CyberdeckSelection.bracket,
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(20)),
    shape: WidgetStatePropertyAll(CyberdeckCutBorder()),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(48, 24)),
  ),
);

/// Blueprint's colours, part of what it is: white lines on blueprint blue by
/// night, blue lines on a whiteprint by day, one ink for the fill and the
/// line.
CyberdeckColors blueprintPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final ink = night ? const Color(0xFFA8D8FF) : const Color(0xFF1F5FBF);
  return CyberdeckColors.from(
    brightness: brightness,
    fill: ink,
    line: ink,
  ).copyWith(
    ground: night ? const Color(0xFF0C2A5B) : const Color(0xFFEEF3FA),
    surface: night ? const Color(0xFF103266) : const Color(0xFFF7FAFD),
    raised: night ? const Color(0xFF153B73) : const Color(0xFFFFFFFF),
    well: night ? const Color(0xFF0A2350) : const Color(0xFFE3EBF6),
    rule: night ? const Color(0xFF2F5A93) : const Color(0xFFBCCDE6),
    edge: night ? const Color(0xFF6E9AD0) : const Color(0xFF5C83BF),
    ink: night ? const Color(0xFFF2F7FF) : const Color(0xFF0E2D5E),
    inkMuted: night ? const Color(0xFFB9CCE8) : const Color(0xFF3B5784),
    inkFaint: night ? const Color(0xFF7F9BC4) : const Color(0xFF6F86AD),
  );
}
```

**Salvage**: deep cuts at the foot, heavy lines, hazard tape, capitals tracked wide. Gloved: 52 high controls, a 28 checkbox cut deep, a 64 by 32 switch.

```dart
/// Salvage: gear pulled from a wreck. Deep cuts at the foot alone, heavy
/// lines, hazard tape at 30 degrees in wide bands, a crosshair grid and
/// capitals tracked wide. Big gloved parts: 52 high controls, a 28 checkbox
/// cut deep at every corner, a 30 radio and a 64 by 32 switch.
CyberdeckThemeData salvageStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(tracking: 1.6),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    stroke: 2,
    corners: cyberdeckShapeScheme.corners.scaled(1.4),
  ),
  cuts: CyberdeckCuts.bottom,
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(kind: CyberdeckGridKind.crosshairs),
    stripes: CyberdeckStripes(angle: 30, width: 10, gap: 6),
  ),
  density: const RawDensity(vertical: 2),
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(28)),
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
    ),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(30)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(64, 32)),
  ),
);

/// Salvage's amber and rust inks.
CyberdeckColors salvagePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFFFFB020) : const Color(0xFF8A5200),
    line: night ? const Color(0xFFE5703A) : const Color(0xFFA8401A),
  );
}
```

**Neon line**: glowing edges, cards held by their corner brackets, a hex grid under scanlines. 48 high controls, a 24 checkbox, a 58 by 30 switch.

```dart
/// Neon line: lit tubes after dark. Glowing edges, cards held by their
/// corner brackets alone, a hex grid under scanlines and an underline for the
/// selection. 48 high controls, a 24 checkbox, a 26 radio and a 58 by 30
/// switch.
CyberdeckThemeData neonLineStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  lineStyle: CyberdeckLineStyle.glow,
  effects: const CyberdeckEffects(
    grid: CyberdeckGrid(
      kind: CyberdeckGridKind.hex,
      strength: 0.7,
      nodes: false,
      scanlines: true,
    ),
    connectors: false,
  ),
  selection: CyberdeckSelection.underline,
  cardStyle: const CyberdeckStyle(
    shape: WidgetStatePropertyAll(
      CyberdeckCutBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        line: CyberdeckLineStyle.brackets,
      ),
    ),
  ),
  density: const RawDensity(vertical: 1),
  checkboxStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(24)),
  ),
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(26)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(58, 30)),
  ),
);

/// Neon line's magenta and violet inks, on a violet black by night.
CyberdeckColors neonLinePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final inks = CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFFFF3BD8) : const Color(0xFFB0168F),
    line: night ? const Color(0xFFB98BFF) : const Color(0xFF6A2BD9),
  );
  return night
      ? inks.copyWith(
          ground: const Color(0xFF09050F),
          surface: const Color(0xFF120A1E),
        )
      : inks;
}
```

**Clean room**: square corners, a heavier line, no HUD layers. A 22 radio and a slim 50 by 22 switch.

```dart
/// Clean room: a lab console. Square corners, a heavier line, no grid and
/// no HUD layers, capitals half condensed and lightly tracked, an outline for
/// the focus and brackets for the selection. A 22 radio and a slim 50 by 22
/// switch.
CyberdeckThemeData cleanRoomStyle(CyberdeckColors colors) => CyberdeckThemeData(
  colors: colors,
  textTheme: CyberdeckTextTheme.from(
    colors,
    lettering: const CyberdeckLettering(condensed: 0.5, tracking: 0.6),
  ),
  shapeScheme: cyberdeckShapeScheme.copyWith(
    stroke: 1.5,
    corners: cyberdeckShapeScheme.corners.copyWith(
      extraSmall: 0,
      small: 0,
      medium: 0,
      large: 0,
      extraLarge: 0,
    ),
  ),
  effects: CyberdeckEffects.plain,
  focusIndicator: CyberdeckFocus.outline,
  selection: CyberdeckSelection.bracket,
  radioStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
  ),
  switchStyle: const CyberdeckStyle(
    fixedSize: WidgetStatePropertyAll(Size(50, 22)),
  ),
);

/// Clean room's clear blue and steel inks.
CyberdeckColors cleanRoomPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return CyberdeckColors.from(
    brightness: brightness,
    fill: night ? const Color(0xFF7CCBFF) : const Color(0xFF005F96),
    line: night ? const Color(0xFFA9B8C6) : const Color(0xFF4F6070),
  );
}
```

Wear one in its own palette, or its style in your inks:

```dart
final app = CyberdeckApp(
  theme: salvageStyle(salvagePalette(Brightness.light)),
  darkTheme: salvageStyle(
    CyberdeckColors.from(brightness: Brightness.dark, fill: const Color(0xFF7CFFB2)),
  ),
  home: const CyberdeckScreen(body: Text('Shelf')),
);
```

## Good to know

- **Imports.** `package:cyberdeck_ui/cyberdeck_ui.dart` holds every part and re-exports ui_core (`RawForm`,
  `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts) and Flutter's widgets
  (`package:flutter/widgets.dart`), so a file of Cyberdeck's parts needs no other import. cyberdeck_ui depends on
  material_ui and cupertino_ui for its text field's copy and paste menu and re-exports neither, so an app on
  `CyberdeckApp` imports neither. The faces, painters and helpers the parts are drawn with (`CyberdeckFace`,
  `cyberdeckBorder`, `CyberdeckHazardPainter`, `cyberdeckWords` and the rest), for a part of your own, are in
  `package:cyberdeck_ui/cyberdeck_parts.dart`.
- **Icons.** Cyberdeck draws no icons of its own, so every part that shows one takes a `Widget` (an `Icon`, an SVG, a
  painted glyph), sized and inked by the part, as Material's parts do: a `CyberdeckDestination`'s `icon` and
  `selectedIcon`, a menu item's, an action sheet item's, an empty state's, a dialog's. The parts are drawn for Lucide's
  glyphs: add lucide_icons_flutter (`flutter pub add lucide_icons_flutter`) for `LucideIcons.library`,
  `LucideIcons.settings` and the rest, as the example does.
- **Words.** Titles, labels and tabs take widgets: a `Text` is set in Cyberdeck's condensed, cap-centred capitals,
  which drop right to left, and any other widget is laid out as given. A toast stays 4 s, and 10 s with an action,
  unless it is given its own `duration`; `persist: true` keeps it until it is closed.
- **The app.** `CyberdeckApp` mounts Cyberdeck over the app, as `CupertinoApp` mounts Cupertino: `theme` and
  `darkTheme` (or a `palette`'s by night and by day) in the `brightness` asked for (null follows the device), the
  `effects`, Cyberdeck's page change for `home`, `routes` and every page pushed by name, the layer toasts show in
  (`showCyberdeckToast`), the body's type as the default text style, and a scroll that stretches at its end on Android
  and shows Cyberdeck's flat bar on a desktop. `CyberdeckApp.router` takes a `routerConfig` instead. Call `await
  cyberdeckLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is
  set in Saira and Share Tech Mono rather than a system face.
- **Under another app.** An app that keeps its `MaterialApp`, `CupertinoApp` or `WidgetsApp` mounts `CyberdeckHost`
  in its `builder`, above the navigator: the theme for the brightness in force, the effects, the toasts' layer and
  Cyberdeck's page change for every route a `MaterialApp` pushes. A `WidgetsApp` also takes Cyberdeck's route,
  `pageRouteBuilder: <T>(settings, builder) => CyberdeckPageRoute<T>(settings: settings, builder: builder)`.
- **Reading the theme.** Under the app or the host, `context.cyberdeckTheme` (or `CyberdeckTheme.of(context)`) is the theme in
  force: `colors` holds the inks (`fill`, `line`, `mark`, `ink` and the rest) and `colors.brightness` says night or
  day; `textTheme` holds the type (`title`, `heading`, `body`, `mono`, `caption` and the rest) for an app's own
  widgets, and `effects` the HUD layers.
- **The shell.** `CyberdeckScaffold` puts its destinations in a navigation bar under 600 wide, a rail to 1024 and a
  side column past it (`modeForWidth` changes where); pass the current one in `selectedIndex` and change it in
  `onDestinationSelected`. `CyberdeckScaffold.branches` keeps each destination's pages, a phone's bar stepping away
  for a pushed page (`hideBarOnPush`). A bottom sheet stands on the shell's navigation bar on a phone, covering a
  page's footer, and opens as a centred dialog on a tablet or a desktop.
- **Pages and rows.** A `CyberdeckScreen` holds its top bar, its body (held to `maxWidth`, 1040 by default) and its
  `footer`; a `CyberdeckAppBar` takes an `onBack` for a pushed page. A `CyberdeckListTile` pushes its page with
  Flutter's own route; `selected` inverts the row whose book is open beside the list into a block of the fill ink, its
  words in `onFill`, and a `CyberdeckTag` in `trailing` gives its status. Nothing chosen gains a ring or a tint.
- **Row actions.** `CyberdeckSwipeActions` holds a row's actions behind it; confirm a delete in a dialog. A pointer
  drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the row a
  visible action for the same command too: a trailing menu or key (the example's open book also has Delete in its
  bar).
- **Forms.** `CyberdeckTextField` is a form field itself: under ui_core's `RawForm` its `validator`, `onSaved` and
  `autovalidateMode` take part when the form's `submit()` checks and saves the fields and when `reset()` puts them
  back, and an `errorText` you give wins over the form's. `CyberdeckSelect`, `CyberdeckDatePicker`,
  `CyberdeckCheckbox`, `CyberdeckSwitch`, `CyberdeckRadioGroup`, `CyberdeckSegmentedButton` and `CyberdeckSlider` keep
  their own value: they take a value and a change callback from the app's state, and the app checks and puts them back
  itself. The example checks on save without a form, each problem in its field's `errorText`. A control without a
  field's frame takes its label, help and error from a `CyberdeckFormField`.
- **Dialogs and toasts.** `showCyberdeckDialog` returns what the dialog is popped with; a `CyberdeckDialog`, a
  `CyberdeckButton`, a `CyberdeckMenuItem` or an action sheet's item with `isDestructiveAction` marks a destructive act. `showCyberdeckToast` says
  what happened, a bar of the fill ink at its start.
- **Focus and motion.** Focus shows as corner pips for the keyboard only (Tab, a hardware keyboard, switch access),
  never after a tap or a click: two on a checkbox, four round the radio's diamond, one at each corner elsewhere,
  trimmed to a small L at square corners, in the focus ink (`colors.focus`). The clamps at the corners of cards,
  fields and outlined buttons are not focus: they are the `frameBrackets` effect, drawn at rest in
  `CyberdeckEffects.full` and off in `.quiet` and `.plain`. Hover and press change in 70 ms; under Reduce Motion every
  change is a fade or instant.
- **Touch.** Every target is at least 40 by 40 for a finger and 24 by 24 for a pointer by default;
  `CyberdeckThemeData(tapTargets:)` (ui_core's `RawTapTargets`) sets them for an app.
- **Languages and right to left.** Give `CyberdeckApp` the locales it speaks in `supportedLocales`: it brings ui_core's
  words, dates and digits in 30 languages and each language's reading direction. Under a `MaterialApp`, give it
  `localizationsDelegates: [...GlobalMaterialLocalizations.delegates, RawWidgetsLocalizations.delegate]`. Cuts mirror right to left. The
  gallery adds its own delegate for its English and Arabic screens and draws Arabic in the bundled Noto Kufi Arabic,
  mirrored, with no positive tracking so the letters stay joined.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. cyberdeck_ui depends on ui_core
^2.0.0 and re-exports it with Flutter's widgets, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the
`Raw*` parts come with the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Saira, Share Tech Mono and Noto Kufi Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are
in `THIRD_PARTY_NOTICES/`.
