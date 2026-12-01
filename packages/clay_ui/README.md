# clay_ui

Clay is a claymorphic design system for Flutter: soft, inflated controls of matte clay that float a little above a
pale ground, lit from the top and shaded below, with one accent, across a full kit of navigation, forms, lists,
overlays and charts, by day and by night, in Clay's own colours or your brand's.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/desktop_light.webp" width="72.7%" alt="Clay on a 1024 × 768 desktop by day: a sidebar, the book list on a soft clay slab beside the open book's form, puffy fields, a coral Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/phone_light.webp" width="25.2%" alt="Clay on a 375 × 812 phone by day: the book list on a clay slab with status tags, above a floating dock.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Clay on a 1024 × 768 desktop by night: the same list and form moulded in dark clay, a coral Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/clay_ui/screenshots/phone_dark.webp" width="25.2%" alt="Clay on a 375 × 812 phone by night: the book list and the floating dock in dark clay.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=clay) · [API
reference](https://pub.dev/documentation/clay_ui/latest/)

## Install

```sh
flutter pub add clay_ui
```

## A first app

```dart
import 'package:clay_ui/clay_ui.dart';

void main() => runApp(
  const ClayApp(
    home: ClayScreen(
      topBar: ClayTopBar(title: Text('Books')),
      body: ClayGroup(children: [ClayListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`ClayApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `ClayApp.router` for a router, `locale`, `builder`
and the rest, as `CupertinoApp` does) and Clay's own: `theme`, `darkTheme`, `palette`, `brightness` (null follows the
device) and `density`. A new project on Flutter 3.50 starts on `MaterialApp` with material_ui in its pubspec: swap
`MaterialApp` for `ClayApp`, drop the material_ui import, and remove the dependency if nothing else uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers and takes a date,
a dialog answered, and settings with Clay's palette and two of the app's own. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Steady, a habit tracker built from Clay's parts, then every part on a page of its own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `ClayApp` (`.router`), `ClayHost`, `ClayPageRoute`, `ClayScaffold` (`.branches`), `ClayScreen`, `ClayTopBar`, `ClayDestination`, `ClayNavigationBar`, `ClayNavigationRail`, `ClaySidebar`, `ClayTabBar`, `ClaySplitView`, `ClayMenuBar`, `ClayBreadcrumb`, `ClayPagination`, `ClayPageDots`, `ClayStepProgress`, `showClayCommandPalette` |
| Forms | `ClayButton` (`.filled`), `ClayIconButton`, `ClayButtonGroup`, `ClayToggle`, `ClayToggleGroup`, `ClaySplitButton`, `ClayLink`, `ClayForm`, `ClayFormField`, `ClayTextField`, `ClayTextArea`, `ClayPasswordField`, `ClaySearchField`, `ClayNumberField`, `ClayOtpField`, `ClayInputGroup`, `ClaySelect`, `ClayCombobox`, `ClayTagInput`, `ClayFileDrop`, `ClayCheckbox`, `ClayRadio`, `ClayRadioGroup`, `ClaySwitch`, `ClaySegmentedButton`, `ClayChip`, `ClaySlider`, `ClayRangeSlider`, `ClayRating`, `ClayColorPicker`, `ClayDatePicker`, `ClayDateRangePicker`, `ClayCalendar`, `ClayTimePicker`, `ClayTimeField`, `ClayWheelPicker` |
| Lists and data | `ClayGroup`, `ClayListTile`, `ClaySectionHeader`, `ClayGroove`, `ClayCard`, `ClayIconTile`, `ClayDescriptionList`, `ClayDisclosure`, `ClayDisclosureGroup`, `ClaySwipeRow`, `ClayReorderableList`, `ClayPullToRefresh`, `ClayTree`, `ClayTimeline`, `ClayCarousel`, `ClayDataTable`, `ClayTable`, `ClayAvatar`, `ClayAvatarGroup`, `ClayMedia`, `ClayKbd`, `ClayScrollArea`, `ClaySurface`, `ClayWell` |
| Overlays | `ClayDialog`, `showClayDialog`, `showClayBottomSheet`, `showClaySideSheet`, `showClayActionSheet`, `ClaySheetPage`, `ClayMenu`, `ClayContextMenu`, `ClayPopover`, `ClayHoverCard`, `ClayTooltip` |
| Feedback | `showClayToast`, `ClayBanner`, `ClayStateView`, `ClayTag`, `ClayBadge`, `ClaySkeleton`, `ClayProgressBar`, `ClayProgressRing`, `ClaySpinner`, `ClayMeter` |
| Charts | `ClayLineChart`, `ClayAreaChart`, `ClayBarChart`, `ClayPieChart`, `ClaySparkline` |

## Colour

Clay ships one palette, its own, by day and by night: white clay on a pale lilac ground with a coral key
(`ClayColors.light`, `ClayColors.dark`, `ClayThemeData.clay(brightness)`). `ClayApp` and `ClayHost` take it when given
no theme or palette.

- **Your brand's key.** `ClayThemeData.from(accent:, brightness:)` moulds Clay round one colour: the key is the
  brand's colour as given, with Clay's dark or light words on it, whichever stands further; its text ink and focus rim
  are its hue at the tone of Clay's own accent ink, and icon tiles take the pastel nearest its hue
  (`ClayColors.paletteTint`).
- **Every colour your own.** Start from `ClayColors.light()` or `ClayColors.dark()` (Clay's danger, success and
  pastels) and `copyWith` the ground, the clay, the well, the inks and the key; `ClayThemeData(colors:)` wears them.
- **A palette menu.** `ClayThemeData.defaultPalette` is Clay's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`, its key first). List it with the app's own in a `ClayRadioGroup`, with
  `ClayPaletteSwatch` (a ball of raised clay in the key, an icon's size) in `leadingOf`, as the example's settings
  do, and hand the chosen one to `ClayApp(palette:)`: `ClayThemeData.fromPalette` gives Clay's own for the default
  and moulds Clay round an own palette's first swatch.

```dart
final app = ClayApp(
  theme: ClayThemeData.from(
    accent: const Color(0xFF2F9E8F),
    brightness: Brightness.light,
  ),
  darkTheme: ClayThemeData.from(
    accent: const Color(0xFF3FB8A6),
    brightness: Brightness.dark,
  ),
  home: const ClayScreen(body: Text('Shelf')),
);
```

**Checking it.** Pump a page in your palette, by day and by night, and look at it: the words, the chosen rows and the
tags. ui_core_test's `DesignToneCheck` tells whether status tones stand apart; clay_ui's own suite runs it over Clay's
palette and five more built this way, which the [docs
site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/) gives as code to copy (mint, sky, butter,
peach and lavender).

## Make it yours

Every value Clay draws is open. The theme carries the look's signature, each part's theme slot and `style:` carry
the rest, and a widget goes wherever words do. Left alone, Clay draws as it always has.

- **Light and dark.** `ClayApp(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it. A change of brightness or palette moves across, as a Material app's theme change does.
- **A palette with your own settings.** `ClayApp(density:)` stands beside `palette` over the themes by day and by
  night; a `theme` or `darkTheme` you give is used as it is, the one you leave out being the palette's. The window's
  width changes neither: the parts follow it themselves.
- **Density.** `ClayDensity.standard` (the look's own, the tallest controls), `.comfortable` (one step in) and
  `.compact` (two steps in); left null, a palette's theme follows the platform, not the window's width: compact on
  macOS, Windows and Linux (a browser on one included), standard on Android and iOS.
- **Corners and depth.** `ClayThemeData.shapeScheme` is the one source of Clay's corners and relief, drawn as given:
  bars take the extra small step (6), a checkbox and a tag the small (9), controls the medium (16), groups, cards and
  menus the large (24), dialogs and sheets the extra large (32). Its corner `style` cuts every piece of clay: Clay's
  continuous corner, or `RawCornerStyle.round`, `.bevel`, `.notch`, `.step` or `.concave`; balls, pills, the dock's
  destinations and anything round end to end stay round whatever the style. `depth` (1) scales how far a part stands
  above the ground and how far a press sinks it. A style's `corners` takes a step per corner (square included), its
  `shape` is drawn as given, and `ClayCornerClip` cuts what you put inside a slab or a well to the same outline.
- **Relief.** `relief: ClayRelief(light:, shade:, shadow:, softness:)`, each a factor of Clay's own (1): the light
  inside a part's lit edge, the shade inside its far edge, the shadow it casts and how soft all three fall.
- **Sheen.** `sheen: ClaySheen.satin` (Clay's soft light, the default), `.matte` (chalky: the light spreads wide
  and dim) or `.gloss` (glazed: a bright streak across the lit side; `ClaySheen(kind:, strength:)` sets how bright).
- **Shadow tint.** `shadowTint: ClayShadowTint.ofFill` (each shadow in its part's own hue, the default), `.neutral`
  (a grey as deep) or `ClayShadowTint.color(color)`.
- **Light.** `light: ClayLight.topStart` (the default, mirrored right to left), `.top` (straight down: the lit band
  runs along the top) or `.topEnd`.
- **Press.** `press: ClayPress.sink` (a pressed part sinks into the ground and dents, the default), `.squash` (it
  shrinks a little where it stands) or `.none` (only its colours answer).
- **Edge.** `edge:` a `BorderSide` drawn inside every piece of clay; none by default, as Clay draws no lines.
- **Colours.** Every colour is `ClayColors`'s, drawn as given. Clay's own palettes also set a few tones for what
  they sit on (`chosenInkSecondary`, `risenInkSecondary`, `inkQuiet`, `wellAccentInk`, `tagInks`); a palette of
  your own takes its base colours for them unless you give them, and a `copyWith` that changes what they sit on lets
  them go.
- **Typeface.** `typeface:` on `ClayThemeData` (and `ClayThemeData.from`, `.clay`, `.light` and `.dark`) takes ui_core's
  `RawTypeface(family:, package:, fallback:, capHeight:)`; `ClayThemeData.rubik` is the look's own. Give the family's
  `capHeight` (its capitals as a share of its size) so labels stay centred on their pills; left null, ui_core's table of
  known families gives it, else Rubik's.
- **Glyphs.** `glyphs:` holds every glyph the parts draw by role: back, close, the chevrons, check, search, clear,
  calendar, the sort arrows, a notice's tone, and Clay's own `ClayGlyph` roles (pull, date range, attach, file, image,
  empty, offline). `ClayThemeData.lucide` is the default; `ClayThemeData.lucide.merge(RawGlyphs.icons({RawGlyph.close:
  myClose}))` swaps one.
- **Motion.** `motion: ClayMotion(press:, lift:, slide:, color:, panel:)`: how a press, a lift, a thumb or selection, a
  change of colour and a panel move, each a `RawMotion` (`RawMotion.spring`, `.timed` or `.none`). `ClayMotion.off`
  stills every part. Reduce Motion is honoured either way.
- **Your own values.** `extensions: RawThemeExtensions([BrandGlow(...)])` carries an app's own typed values (a
  `RawThemeExtension` each) beside the theme, blended with it on a change of brightness; read one with
  `ClayTheme.of(context).extension<BrandGlow>()`.

- **Words as widgets.** Every label, title and message takes a widget. A `Text` is drawn in Clay's type, centred on
  its pill; any other widget (a `Row` with an icon, a `Text.rich`) is laid out as given, in the part's text style and
  icon colour. Fields take `label:`, `hint:`, `helper:` and `error:` widgets beside their `labelText:`-style
  strings; a data table's `cellBuilder:`, a table's `cellBuilder:` and a tree's `itemBuilder:` draw cells and items
  as any widget. A screen reader reads a `Text`'s words; give any other widget the part's `semanticLabel` where it
  has one.
- **Tap targets.** `ClayThemeData(tapTargets:)`, 40 by 40 for a finger and 24 by 24 for a pointer by default.
- **One part, or one subtree.** Every part takes a `style:` (`ClayStyle`) over its part theme in `ClayThemeData`;
  `ClayTheme.of(context)` reads the theme in scope. A part's style reaches its clay: `shape`, `corners`, `side`, `depth`
  (0 lies flat, 1 as drawn, below 0 a well) and `shadows` (cast in place of the clay's own). Every part reads the
  `minimumSize`, `maximumSize`, `fixedSize`, `padding`, `textStyle` and `iconSize` it draws, a control's
  `tapTargetSize` raises its target (never under 40), and the keys read `mouseCursor` and `alignment` too.
  `ClayButton.styleFrom(fill:, foreground:, depth:, shadows:, shape:, ...)` makes a style from single values; its
  colours hold in every state, as Clay answers a press with its relief. `ClaySurface` with `ClayFace` (and
  `AnimatedClaySurface`, `ClayWell`) draws parts of your own in the same clay, under the theme's signature.
- **Pages.** Under `ClayApp` every route takes Clay's page change, each platform's (the iOS swipe back included);
  push a page of your own with `ClayPageRoute(builder:)`. Under a `MaterialApp`, give it `theme:
  ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders: clayPageTransitions))`.

### Your style on every part

One style through the theme: keys, fields and chips 40 high, switches 28 (their targets stay 40), every face cornered
12 with a 2 px side. A fill inside a group, such as a segmented button's thumb, a switch's ball or a group's chosen
row, keeps the group's corners less its inset.

```dart
ClayThemeData ours(ClayThemeData base) {
  ClayStyle style({double? height}) => ClayStyle(
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
    side: WidgetStatePropertyAll(BorderSide(color: base.colors.inkSecondary, width: 2)),
    fixedSize: height == null ? null : WidgetStatePropertyAll(Size.fromHeight(height)),
  );
  return base.copyWith(
    buttonStyle: style(height: 40),
    filledButtonStyle: style(height: 40),
    textFieldStyle: style(height: 40),
    chipStyle: style(height: 40),
    switchStyle: style(height: 28),
    groupStyle: style(),
  );
}

// ClayApp(theme: ours(ClayThemeData.light()), darkTheme: ours(ClayThemeData.dark()), home: ...)
```

One part, over its theme slot:

```dart
ClayButton(
  onPressed: () {},
  style: const ClayStyle(
    fixedSize: WidgetStatePropertyAll(Size(160, 32)),
    shape: WidgetStatePropertyAll(StadiumBorder()),
  ),
  child: const Text('Save'),
)
```

It draws 32 high; its target stays 40.

### Five presets

Five starting points, written with the API above alone; the example app carries them in
`example/lib/presets/clay_presets.dart`. Each is a style and its own colours by day and by night. The style is
everything but the colours (corners, relief, sheen, light, press, type, density), so
`toyStyle(ClayThemeData.from(accent: brand).colors)` puts Puffy toy in a brand's colours. Copy the one nearest your
brand and change what you like.

**Matte stone.** A calm tool: chalky matte pieces in a low relief with grey shadows, tighter corners, compact controls.

```dart
/// Matte stone: chalky matte pieces, a low relief with grey shadows,
/// tighter corners and compact controls.
ClayThemeData stoneStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  density: ClayDensity.compact,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 0.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(0.8),
  ),
  sheen: ClaySheen.matte,
  shadowTint: ClayShadowTint.neutral,
  relief: const ClayRelief(light: 0.7, shade: 0.8, shadow: 0.7),
);

/// Matte stone's colours: a slate key on a warm grey stone ground, pieces a
/// shade lighter.
ClayColors stoneColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF8FA6BF) : const Color(0xFF4A6178),
    brightness: brightness,
  ).colors.copyWith(
    ground: night ? const Color(0xFF1E1C1A) : const Color(0xFFE4E0D9),
    groundShade: night ? const Color(0xFF080706) : const Color(0xFF6E655A),
    clay: night ? const Color(0xFF2F2C29) : const Color(0xFFF1EEE9),
    clayShade: night ? const Color(0xFF0C0B0A) : const Color(0xFF746A5E),
    well: night ? const Color(0xFF161513) : const Color(0xFFD9D4CC),
    ink: night ? const Color(0xFFF1EDE7) : const Color(0xFF2B2722),
    inkSecondary: night ? const Color(0xFFBDB5AA) : const Color(0xFF5F5850),
  );
}
```

**Puffy toy.** A toy box: the roundest, deepest clay, a strong light and a soft shadow, keys that squash under a finger.

```dart
/// Puffy toy: the roundest and deepest clay with a strong light and a soft
/// shadow, and keys that squash under a finger.
ClayThemeData toyStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(
    depth: 1.6,
    corners: ClayThemeData.defaultShapeScheme.corners.scaled(1.5),
  ),
  relief: const ClayRelief(light: 1.25, shadow: 1.2, softness: 1.3),
  press: ClayPress.squash,
);

/// Puffy toy's colours: a royal blue key on a sky ground.
ClayColors toyColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF5C9BFF) : const Color(0xFF2A73F5),
    brightness: brightness,
  ).colors.copyWith(
    ground: night ? const Color(0xFF0F1A2E) : const Color(0xFFE2EEFF),
    groundShade: night ? const Color(0xFF03070F) : const Color(0xFF3A5A9A),
    clay: night ? const Color(0xFF1F2E4C) : const Color(0xFFFCFDFF),
    clayShade: night ? const Color(0xFF050B18) : const Color(0xFF4A6CB0),
    well: night ? const Color(0xFF0A1424) : const Color(0xFFD3E3FA),
  );
}
```

**Studio lavender.** A design tool: light straight from the top, a lighter shadow, wider filled keys with tracked words.

```dart
/// Studio lavender: light falling straight from the top, a lighter shadow,
/// wider filled keys with tracked words.
ClayThemeData studioStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  light: ClayLight.top,
  relief: const ClayRelief(shadow: 0.85),
  filledButtonStyle: const ClayStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)),
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.6)),
  ),
  buttonStyle: const ClayStyle(
    textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 0.6)),
  ),
);

/// Studio lavender's colours: a lavender key on Clay's own ground.
ClayColors studioColors(Brightness brightness) => ClayThemeData.from(
  accent: const Color(0xFF8E7CF0),
  brightness: brightness,
).colors;
```

**Glossy candy.** A sweet shop: glazed pieces with a bright streak, shadows in the key's own hue, pill keys, a deeper
relief.

```dart
/// Glossy candy: pieces glazed with a bright streak, shadows in the key's
/// own hue (deepened), pill keys and a deeper relief.
ClayThemeData candyStyle(ClayColors colors) => ClayThemeData(
  colors: colors,
  shapeScheme: ClayThemeData.defaultShapeScheme.copyWith(depth: 1.2),
  sheen: const ClaySheen(kind: ClaySheenKind.gloss, strength: 1),
  shadowTint: ClayShadowTint.color(
    RawHct.fromColor(colors.accent)
        .withTone(colors.brightness == Brightness.dark ? 19 : 42)
        .toColor(),
  ),
  filledButtonStyle: const ClayStyle(
    shape: WidgetStatePropertyAll(StadiumBorder()),
  ),
  buttonStyle: const ClayStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
);

/// Glossy candy's colours: a strawberry key, sugar-pink pieces on a pale
/// pink ground.
ClayColors candyColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: const Color(0xFFFF4F8B),
    brightness: brightness,
  ).colors.copyWith(
    ground: night ? const Color(0xFF26101B) : const Color(0xFFFCEEF3),
    groundShade: night ? const Color(0xFF0A0206) : const Color(0xFFA23A63),
    clay: night ? const Color(0xFF45192E) : const Color(0xFFF8D3E1),
    clayShade: night ? const Color(0xFF13040B) : const Color(0xFFB0436E),
    well: night ? const Color(0xFF1D0913) : const Color(0xFFF5DCE6),
  );
}
```

**Paper cut.** Layers of card: a thin relief with crisp dark shadows, light from the top, small corners, a hairline
round every piece, keys that stay put.

```dart
/// Paper cut: a thin relief with crisp dark shadows and light from the top,
/// small even corners, a hairline round every piece in the ground's shade,
/// and keys that stay put when pressed.
ClayThemeData paperStyle(ClayColors colors) {
  const own = ClayThemeData.defaultShapeScheme;
  final night = colors.brightness == Brightness.dark;
  return ClayThemeData(
    colors: colors,
    shapeScheme: own.copyWith(
      depth: 0.4,
      corners: own.corners.copyWith(
        extraSmall: 4,
        small: 6,
        medium: 6,
        large: 8,
        extraLarge: 10,
      ),
    ),
    light: ClayLight.top,
    sheen: ClaySheen.matte,
    shadowTint: ClayShadowTint.color(
      Color.lerp(colors.groundShade, const Color(0xFF000000), 0.4)!,
    ),
    relief: const ClayRelief(softness: 0.45, shadow: 1.6),
    press: ClayPress.none,
    edge: BorderSide(
      color: colors.groundShade.withValues(alpha: night ? 0.5 : 0.25),
    ),
  );
}

/// Paper cut's colours: a teal key, white card on a cream paper ground.
ClayColors paperColors(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ClayThemeData.from(
    accent: night ? const Color(0xFF4FC3B5) : const Color(0xFF1F8A7E),
    brightness: brightness,
  ).colors.copyWith(
    ground: night ? const Color(0xFF1F1C17) : const Color(0xFFF4EEE1),
    groundShade: night ? const Color(0xFF060504) : const Color(0xFF4A4234),
    clay: night ? const Color(0xFF2D2922) : const Color(0xFFFFFEFA),
    clayShade: night ? const Color(0xFF0A0907) : const Color(0xFF5E5546),
    well: night ? const Color(0xFF18160F) : const Color(0xFFEAE2D1),
    ink: night ? const Color(0xFFF4F0E8) : const Color(0xFF29251E),
    inkSecondary: night ? const Color(0xFFBDB6A8) : const Color(0xFF5E574B),
  );
}
```

A preset in its own colours, and the same style in a brand's:

```dart
final toy = ClayApp(
  theme: toyStyle(toyColors(Brightness.light)),
  darkTheme: toyStyle(toyColors(Brightness.dark)),
  home: const ClayScreen(body: Text('Shelf')),
);

final brand = ClayApp(
  theme: toyStyle(
    ClayThemeData.from(accent: const Color(0xFF2F9E8F)).colors,
  ),
  darkTheme: toyStyle(
    ClayThemeData.from(
      accent: const Color(0xFF3FB8A6),
      brightness: Brightness.dark,
    ).colors,
  ),
  home: const ClayScreen(body: Text('Shelf')),
);
```

## Good to know

- **Imports.** `package:clay_ui/clay_ui.dart` holds every part and re-exports Flutter's widgets and ui_core
  (`RawForm`, `RawFormField`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so a page of Clay's
  parts needs no other import. material_ui and cupertino_ui come with it as dependencies (a field is Flutter's Material
  text field underneath), not re-exported. Clay's parts draw
  Lucide's glyphs; for the app's own icons (a destination's) add lucide_icons_flutter and pass `LucideIcons`.
- **The app and the host.** `ClayApp` is the one mount: `ClayHost` (the theme for the brightness in force, the layer
  toasts show in, which `showClayToast` needs, and the ground), Clay's page change, Clay's thin scroll bar on a
  desktop (`ClayScrollBehavior`), the default text style, ui_core's words and the Material and Cupertino words a text
  field's menu needs. An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `ClayHost` in its
  `builder`, above the navigator, and gets the same Clay, the page change aside (see Pages). Call
  `await clayLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is
  set in Rubik, the bundled face.
- **The shell.** `ClayScaffold` puts its destinations (`ClayDestination`s) in a floating dock along a phone's foot, a
  rail from 600 wide (`ClayMetrics.railBreakpoint`) and a sidebar from 1024; pass the current one in `selectedIndex`
  and change it in `onDestinationSelected`. `ClayScaffold.branches` keeps each destination's pages: a pushed page
  stands beside the rail or the sidebar while the dock steps away, back pops it, and choosing the destination again
  returns to its first page; the arrow keys move between destinations. Inside a branch, `Navigator.of(context)` is that
  destination's own navigator, so `popUntil((route) => route.isFirst)` brings a page two deep back to its first page. An `action`, the app's one key, stands at the
  dock's end and under the `brand` on a rail or a sidebar; the `brand` keeps its own size, so a rail (96 wide) shows a
  mark alone and a sidebar (264) its name beside it. `package:clay_ui/clay_host.dart` holds `ClayAppShell`, a frame
  round one page that a router or a preview chooses.
- **Pages and rows.** A `ClayScreen` holds its body, its top bar and its `footer` to `maxWidth` from the start of the
  page's column (`ClayMetrics.readingWidth`, 640, for a form or a record), so the bar's actions end where the fields
  do. A `ClayGroup` of `ClayListTile`s stands on one slab of clay, each pushing its own page; `selected: true` marks
  the row whose book is open beside the list, and a tile's `trailing` holds a tag or a control that keeps its own tap.
  A tag's four tones (`neutral`, `accent`, `success`, `danger`) stand apart by colour in every palette, by day and by
  night, as well as by their words. An icon tile with no tint of its own (the shell's brand mark, a row's `leading`)
  takes the palette's own pastel, so it follows the palette a reader chooses. A pushed page's top bar takes its way
  back from `ClayTopBar.autoLeading`: a back ball on a page, a close ball on a sheet. A list with nothing in it shows a
  `ClayStateView(state: ClayState.empty, ...)` in its place. A page with two keys (Edit and Delete) stacks them the
  page's width under 600 (`ClayMetrics.railBreakpoint`) and sets them side by side from there, as the example's book
  page does.
- **Row actions.** A `ClaySwipeRow` round a tile in the same group holds its actions behind it, the slab clipping the
  open row at its round outline; confirm a delete in a dialog. A pointer drags the row open as a finger swipes it, but
  nothing on screen says it slides, so on a desktop give the row a visible action for the same command too: a trailing
  menu or key (the example's open book also has Delete in its bar).
- **Forms.** `ClayForm` is ui_core's `RawForm`. `ClayTextField` is not a form field itself: wrap it in a
  `RawFormField` under a `ClayForm` and its `validator` and `onSaved` take part when the form's `submit()` checks and
  saves the fields and when its `reset()` puts them back; a failed submit shows every error, focuses the first and
  rechecks each as it is put right. `reset()` takes the errors away and restores each field's `initialValue` but
  leaves a controller's text, so clear the controllers after it. `ClaySelect`, `ClayDatePicker`,
  `ClaySegmentedButton`, `ClayRadioGroup`, `ClayCheckbox`, `ClaySwitch` and `ClaySlider` keep their own value: they
  take a value and `onChanged` from the app's state, and the app puts them back itself. Or check the answers on save
  without a form: each problem to its field's `errorText`, in words, and the focus to the first. Fields stand in a
  `Column` with `ClaySpacing.large` between them and take the column's width; a control that is not a field (a
  segmented button, a slider, a switch) takes its label and help from a `ClayFormField`, its words starting where a
  field's do (a yes-or-no answer may instead stand as a `ClayListTile` in a `ClayGroup`, the switch its `trailing` and
  `toggled:` set, so the whole row turns it, as the example's form does); a segmented button takes `expanded: true` to stand as wide as the fields. On a page with no text field,
  such as Settings, give each `ClayFormField` `inset: false`, so its label starts at its control's edge rather than
  where a field's words would. A slider says its value as a percentage unless given a `semanticFormatterCallback`. The
  page's one coral key stands in `ClayScreen.footer`: across a phone's foot, the page's width, in the thumb's reach;
  from 600 wide as wide as its words at the start of the page's column, right under the form's last field, and at the
  window's foot once the form is taller than the window.
- **Dates.** A `ClayDatePicker` with a null `value` is an optional date; a chosen day prints in the app's locale (Oct
  2, 2026 in English, 2 Oct 2026 with `Locale('en', 'GB')` in `supportedLocales`), as
  `RawWidgetsLocalizations.of(context).formatMediumDate(day)` writes it elsewhere on the page.
- **Dialogs and toasts.** `showClayDialog` returns what each `ClayDialogAction` pops with; Escape, a tap beside it or
  system back give null. A destructive action takes the danger red (`isDestructiveAction`). `showClayToast` says what
  happened, with a way back (`actionLabel`, `onAction`) where there is one. It stands 4 seconds, 10 with an action
  (time to reach its key), and `persist: true` keeps it until it is dismissed; `duration:` sets another time.
  `ClayDialog(icon:)` sets a glyph over the title.
- **Icons are widgets.** A destination's `icon` and `selectedIcon`, a toolbar key's, a toggle's, a swipe action's, a
  tag's, a banner's, a status view's, a sheet action's, a menu item's and a command's icon, and a tree's `iconOf`, take
  a widget (`Icon(LucideIcons.sun)`, an image, a mark of the app's own), drawn at the part's icon size in its ink.
  Labels and titles stay `String`s: Clay centres them on their capitals in its own face (`RawCapCenter`).
- **Keyboard and focus.** Keyboard focus brings a 2 px rim of the focus colour up inside a part's own edge. Tab
  reaches each control; a radio group, a segmented button and a one-choice toggle group are one Tab stop whose arrows
  choose. A screen reader hears a checkbox, a radio and a switch as one, with its state, and a selected toggle as a
  selected button. A tooltip shows on focus as on a pointer's rest.
- **Touch and motion.** Every target is at least 40 dp, ui_core's floor, for a finger and a pointer. Dialogs, sheets,
  tabs, toasts and the navigation respect reduced motion. The soft shading is drawn from small masks blurred once and
  cached, so scrolling and pressing never blur anew.
- **Contrast and text size.** Words read clearly on every surface by day and by night, and scale with the platform's text size.
- **Languages and right to left.** The light falls from the top start corner in either direction. Give `ClayApp`
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`: the controls' own words come in ui_core's 30
  languages, a right-to-left language lays out from the right, and figures write the reader's digits, Arabic-Indic in
  Arabic. A text field's menu (Copy, Paste) is in English; for it in the reader's language, add material_ui's
  `GlobalMaterialLocalizations.delegates` to `localizationsDelegates`, so no `flutter_localizations` is needed.
- **Testing.** Pump the page in a `ClayApp(home: ...)` (or under `ClayHost` in another app's `builder`) and `await
  clayLoadFonts()` in `setUpAll`. Icon-only keys
  are found by their tooltip (`find.byTooltip('Back')`), a destination as a tab in its set
  (`find.bySemanticsLabel('Books\nTab 1 of 3')`). The default 800 by 600 test surface is rail width and a page's body
  scrolls, so `ensureVisible` a key before tapping it.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. clay_ui depends on ui_core ^1.0.1
and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Rubik uses the SIL Open Font License 1.1. Lucide icons use the ISC license
(with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
