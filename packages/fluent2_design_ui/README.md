# fluent2_design_ui

Fluent 2 for Flutter: an independent implementation of Microsoft's Fluent 2 design system, with an app shell, forms,
lists, menus, data grids, charts and dialogs on acrylic surfaces with Fluent's icons, by day and by night, in Fluent's
own colours or your brand's.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/desktop_light.webp" width="72.7%" alt="Fluent 2 on a 1024 × 768 desktop by day: the book list with status badges beside the open book's form, with its switch, notes, Cancel and Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/phone_light.webp" width="25.2%" alt="Fluent 2 on a 375 × 812 phone by day: the book list with status badges and chevrons above the tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Fluent 2 on a 1024 × 768 desktop by night: the same list and form in Fluent's dark theme.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/fluent2_design_ui/screenshots/phone_dark.webp" width="25.2%" alt="Fluent 2 on a 375 × 812 phone by night: the book list and the tab bar in Fluent's dark theme.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=fluent2) · [API
reference](https://pub.dev/documentation/fluent2_design_ui/latest/)

## Install

```sh
flutter pub add fluent2_design_ui
```

## A first app

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() => runApp(
  const Fluent2App(
    home: Fluent2Scaffold(
      topBar: Fluent2AppBar(title: Text('Books')),
      body: Fluent2ListItem(title: Text('Middlemarch')),
    ),
  ),
);
```

`Fluent2App` is the whole app: Fluent 2's theme by day and by night, its page motion, its thin scroll bar on a
desktop, its words and each language's reading direction, with no other import. On Flutter 3.50 or later a new
project's `lib/main.dart` imports material_ui and builds a `MaterialApp`; replace it with this.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog, and settings with two palettes, Fluent 2's own and one built from Shelf's brand colour, each with its swatch.
`example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) sets every component on its page, by day and by night,
in Fluent 2's colours or a brand colour of your own, beside a sample file-sharing app.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `Fluent2App`, `Fluent2Host`, `Fluent2AppShell`, `Fluent2ShellAction`, `Fluent2NavigationBar`, `Fluent2NavigationRail`, `Fluent2NavigationDrawer`, `Fluent2Scaffold`, `Fluent2AppBar`, `Fluent2TabList`, `Fluent2Breadcrumb`, `Fluent2Pagination`, `Fluent2SectionHeader`, `Fluent2Toolbar` |
| Forms | `Fluent2Button`, `Fluent2IconButton`, `Fluent2ToggleButton`, `Fluent2CompoundButton`, `Fluent2MenuButton`, `Fluent2SplitButton`, `Fluent2Link`, `Fluent2FloatingActionButton`, `Fluent2Form`, `Fluent2FormField`, `Fluent2FormSection`, `Fluent2Label`, `Fluent2FileUpload`, `Fluent2TextField`, `Fluent2TextFormField`, `Fluent2TextArea`, `Fluent2PasswordField`, `Fluent2SearchBox`, `Fluent2InputGroup`, `Fluent2SpinButton`, `Fluent2Composer`, `Fluent2Select`, `Fluent2Combobox`, `Fluent2MultiSelect`, `Fluent2RadioGroup`, `Fluent2Checkbox`, `Fluent2Switch`, `Fluent2SegmentedButton`, `Fluent2TagGroup`, `Fluent2Slider`, `Fluent2RangeSlider`, `Fluent2Rating`, `Fluent2ColorPicker`, `Fluent2DatePicker`, `Fluent2DateRangePicker`, `Fluent2TimePicker`, `Fluent2Calendar`, `Fluent2WeekStrip` |
| Lists and data | `Fluent2ListItem`, `Fluent2ListGroup`, `Fluent2ListSection`, `Fluent2SwipeActions`, `Fluent2DescriptionList`, `Fluent2Table`, `Fluent2DataGrid`, `Fluent2Tree`, `Fluent2Timeline`, `Fluent2Card`, `Fluent2Avatar`, `Fluent2AvatarGroup`, `Fluent2Persona`, `Fluent2IconTile`, `Fluent2Image`, `Fluent2Kbd`, `Fluent2Stat` |
| Overlays | `Fluent2Dialog`, `showFluent2Dialog`, `showFluent2Sheet`, `showFluent2BottomSheet`, `showFluent2ActionSheet`, `Fluent2Menu`, `showFluent2Menu`, `Fluent2Popover`, `Fluent2TeachingPopover`, `Fluent2Tooltip` |
| Feedback | `showFluent2Toast`, `Fluent2LabelBadge`, `Fluent2Badge`, `Fluent2StatusGlyph`, `Fluent2Tag`, `Fluent2MessageBar`, `Fluent2EmptyState`, `Fluent2ErrorState`, `Fluent2LoadingState`, `Fluent2Skeleton`, `Fluent2ProgressBar`, `Fluent2Spinner`, `Fluent2StepProgress` |
| Charts | `Fluent2LineChart`, `Fluent2AreaChart`, `Fluent2BarChart`, `Fluent2PieChart`, `Fluent2Sparkline`, `Fluent2SegmentBar` |

## Colour

Fluent 2's own colours are the default: `Fluent2ThemeData.lapis(brightness)`, Fluent's blue (#0F6CBD) on its neutral
grounds, which `Fluent2App` and `Fluent2Host` use when you give no theme.

**Your own.** Fluent's theme designer builds a theme from one brand colour, and so does
`Fluent2ThemeData.from(brand: color, brightness: brightness)`: a 16-shade ramp with your colour at shade 80, every brand
alias set from the shade Fluent's own theme sets it from, the neutrals and statuses Fluent's own. Each brand family
steps along the ramp until its contrast holds (words on a brand fill 4.5:1, brand words and links on the page 4.5:1,
brand strokes 3:1), whatever colour you give. Hand the two to the app:

```dart
Fluent2App(
  light: Fluent2ThemeData.from(brand: const Color(0xFF038387)),
  dark: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
    brightness: Brightness.dark,
  ),
  home: const Fluent2Scaffold(
    topBar: Fluent2AppBar(title: Text('Books')),
    body: Fluent2ListItem(title: Text('Middlemarch')),
  ),
)
```

**Checking it.** ui_core_test's contrast and tone checks hold a theme to the same bars in a widget test: run them over
every page of your app in both appearances, as this package's own tests do for Fluent 2's colours and five brand
colours of their own.

**A palette picker.** A picker is a `Fluent2RadioGroup<RawNamedPalette>` of
`Fluent2Radio(palette, palette.label, secondary: Fluent2PaletteSwatch(palette))`, as the example's settings do: a
`RawNamedPalette` holds an `id` to store, a `label` to show and the brand colour and ground to draw it by, and
`Fluent2PaletteSwatch` draws it as Fluent's colour swatch, a tile of its ground at the control corner with its brand
colour as a disc on it, edged in the accessible stroke so it keeps its edge on every ground by day and by night. The
[docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/) has five more palettes as code
to copy: iris, juniper, pumpkin, berry and flint.

## Make it yours

Every value Fluent 2 draws is open. The theme carries the look's signature, each part's slot in `components` and its
`style:` carry the rest, and a widget goes wherever words and glyphs did. Left alone, Fluent 2 draws Fluent's own values.

- **Light and dark.** `Fluent2App(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. The app eases every change of theme or appearance.
- **Density.** `Fluent2App(density:)` sets both appearances, at every window width. Left null, each theme keeps its
  own, and Fluent 2's is `Fluent2Density.standard` on every platform: Fluent's sizes are its desktop sizes, and touch
  grows the tap targets, not the controls (`Fluent2Density.adaptivePlatformDensity` is there for an app that wants a
  desktop more compact still). The presets use Flutter's `VisualDensity` names: `comfortable` is one step tighter than
  `standard` and `compact` two, while a positive step, `Fluent2Density(horizontal: 1, vertical: 1)`, is roomier (4
  more on a control's height, 2 on each side's padding).
- **Through the app.** `Fluent2App(customize: (theme) => theme.copyWith(...))` changes both themes, by day and by
  night, so a palette picker keeps your density, corners and typeface; any `copyWith` change belongs there.
  `Fluent2App(light:, dark:)` takes two whole themes, as the presets below give them.
- **Brand.** `Fluent2ThemeData.from(brand:, brightness:)` builds Fluent's brand ramp from any colour, each alias on a
  fixed shade of it by day and by night; `copyWith(colors:)` sets any alias of your own.
- **Flavour.** `flavor: Fluent2Flavor.windows` (or `Fluent2App(flavor:)`) takes the desktop flavour: its ground,
  corners 4 in the page and 8 on what floats, its controls' faces and measures, and Segoe UI Variable (Selawik where
  the platform has none).
- **Corners.** `shapeScheme` holds Fluent's radius tokens, `borderRadiusSmall` to `borderRadius2XLarge` (2, 4, 6, 8,
  12): a check box and a tag 2; buttons, fields, cards and menus 4; dialogs, toasts and flyouts 8. Any value goes:
  `defaultShapeScheme.corners.scaled(0)` squares every part, `.scaled(2)` doubles them, and
  `.copyWith(style: RawCornerStyle.continuous)` (or `.bevel`, `.notch`) changes their form; pills and discs stay
  round, and the change eases across. A part of your own reads `Fluent2Theme.of(context).radiusMedium`.
- **One part's corners.** `Fluent2Style(corners:)` takes a `RawCorners` step per corner (start and end as the part
  reads): a card's top a step rounder over a square foot, a capsule button with `RawCorners.all(RawCorner.full)`.
  Fluent sets its radius tokens corner by corner (a split button's halves, a tab's attached side), so one corner may
  differ. A part made of pieces (a split button, an interaction tag, a segmented button) takes the corners on its
  outside, and the focus ring, press and clip follow. A style's `shape`, any `OutlinedBorder`, wins over its
  `corners`.
- **Strokes.** `strokes: Fluent2Strokes(thin:, thick:, thicker:, thickest:)`, Fluent's 1, 2, 3 and 4 unless given:
  every rim, divider, focus ring and selection bar reads them.
- **Shadows.** `shadows:` and `brandShadows:` take the six elevations: `Fluent2Shadows.of(ambient, key)` builds
  Fluent's from two colours of your own (a brand tint, a deeper key), and `Fluent2Shadows.flat` lays every part flat,
  strokes and grounds alone setting what floats.
- **Type.** `typeface:` (and `monoTypeface:` for figures and code) takes a face from your app's assets;
  `typeRamp: Fluent2TypeRamp.from(face, scale:, titles:)` sizes Fluent's ramp (13/14 for a denser screen, 1.125 for
  reading) and sets the titles in a face of their own, and the ramp's `copyWith` changes any step.
- **Spacing.** `spacing: Fluent2SpacingRamp.standard.scaled(1.5)` widens every gap and inset Fluent's ramp sets.
- **Icon fill.** `iconFill: Fluent2IconFill.interactive` is Fluent's (the filled design under the pointer, pressed
  and chosen; the regular one at rest); `.always` and `.never` hold one design.
- **Material.** `acrylic: theme.acrylic.copyWith(tint:, tintOpacity:)` tints acrylic's blur, and
  `solidAcrylic: true` replaces it with an opaque surface.
- **Ground.** The web page stands on Fluent's neutral layer (`neutralBackground3` by day, `neutralBackground2` by
  night) and every part on Fluent's own tokens. `tintedGround: true` tints that ground with the brand's palest (or,
  by night, deepest) shade, and the parts lay their wells, rails, disabled fills and rules as steps of ink over it so
  they still show. Windows keeps Mica's fallback either way.
- **Tap targets.** `tapTargets:` sets the floors `Fluent2Host` declares: Fluent's own 24 by 24 unless given.
  `theme.copyWith(tapTargets: const RawTapTargets(touch: Size.square(48)))` raises it to Material's 48 under a finger
  (more in [Tap targets](#tap-targets)).
- **Motion.** `motion: Fluent2MotionTokens.none` stills every ease.
- **Words and glyphs as widgets.** Every label, title, message and glyph takes a widget. A `Text` is drawn in
  Fluent's type on its face's middle and names its part to a screen reader (a dialog's route, a row's spoken line, a
  split button's "More options for ..."); any other widget (a `Row` with a badge, a `Text.rich`) is laid out as
  given in the part's text style and icon colour, and the part's `semanticLabel` names it where the part has one. A
  glyph is a `Fluent2Icon(Fluent2Icons.add)` or any widget of your own, which takes the slot's size and colour from
  `IconTheme`. Fields take `label:`, `helper:`, `hint:` and `validation:` widgets beside their `labelText:`-style
  strings, and an item a list searches through (a segment, a tab, an option) keeps its words beside a `labelWidget`.
- **Component themes and states.** Each part has its slot in the theme's `components`
  (`copyWith(components: theme.components.copyWith(checkbox: Fluent2Style(...)))`), or takes a `Fluent2Style` as its
  `style:`; its properties are `WidgetStateProperty`s, so a value can differ under hover, focus, selection and press,
  and a value left null falls through to the next layer.
- **One subtree.** `Fluent2Theme(data:)` themes a subtree and `AnimatedFluent2Theme` eases between two;
  `context.fluent2Theme` reads the theme in scope.
- **Pages.** `Fluent2App` pushes every route on a `Fluent2PageRoute`, Fluent's push and pop; push one yourself as
  `CupertinoPageRoute` is pushed.

### Tap targets

Fluent 2 draws its controls at Fluent's own sizes (24, 32 and 40 tall) under a finger too, as Fluent React does, and
`Fluent2Host` declares Fluent's floor, 24 by 24 for touch and a pointer (`Fluent2Layout.tapTargets`), so every
control's target is at least that. An app that wants larger targets raises the floor, for the whole app through the
theme or for one subtree, and the faces, rows and targets a finger reaches grow to it:

```dart
// The whole app: Material's 48 by 48 under a finger.
final app = Fluent2App(
  customize: (theme) => theme.copyWith(
    tapTargets: const RawTapTargets(touch: Size.square(48)),
  ),
  home: const Fluent2Scaffold(body: Text('Home')),
);

// One subtree: 40 by 40 under a finger.
class RoomySettings extends StatelessWidget {
  const RoomySettings({super.key});

  @override
  Widget build(BuildContext context) => RawTapTargetScope(
    targets: RawTapTargets.of(context).copyWith(touch: const Size.square(40)),
    child: const Fluent2Scaffold(body: Text('Settings')),
  );
}
```

ui_core's `DesignTapTargetCheck` holds every control to the floor in effect where it stands.

### Every part's size and shape

Each part reads every slot of its style that applies to what it draws, as Material's `ButtonStyle` does:
`fixedSize`, `minimumSize` and `maximumSize` size its box; `shape`, `borderRadius` and `corners` its outline,
an inner face (a switch's thumb, a radio's dot, a segment's plate) staying concentric inside it; `side`, `depth` and
`shadows` its edge; `padding`, `textStyle` and `iconSize` what stands inside. A control keeps the platform's
tap target (Fluent's 24 by 24 unless you raise it) whatever its size, and `tapTargetSize` raises it. An invalid or a disabled part keeps
its own colour on a plain `side` you give it, at that side's width; a `WidgetStateProperty` that names the state
gives it yours. Each part's `style` doc ends with the slots it reads.

One app style for every part, through the theme, handed to `Fluent2App(customize: appStyle)`:

```dart
Fluent2ThemeData appStyle(Fluent2ThemeData base) {
  const radius = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  final edge = BorderSide(width: 2, color: base.colors.brandStroke1);
  final framed = Fluent2Style.from(
    minimumSize: const Size(0, 40),
    shape: radius,
    side: edge,
  );
  return base.copyWith(
    primaryButtonTheme: Fluent2Style.from(
      minimumSize: const Size(0, 40),
      shape: radius,
    ),
    secondaryButtonTheme: framed,
    textFieldTheme: framed,
    segmentedButtonTheme: framed,
    checkboxTheme: Fluent2Style.from(
      fixedSize: const Size.square(28),
      side: edge,
    ),
    radioTheme: Fluent2Style.from(fixedSize: const Size.square(28), side: edge),
    switchTheme: Fluent2Style.from(fixedSize: const Size(52, 28), side: edge),
    tagTheme: Fluent2Style.from(shape: radius, side: edge),
    tabListTheme: Fluent2Style.from(shape: radius),
  );
}
```

One part, through its `style:`:

```dart
Fluent2Button(
  appearance: Fluent2ButtonAppearance.primary,
  style: Fluent2Style.from(
    fixedSize: const Size(160, 44),
    shape: const StadiumBorder(),
    textStyle: const TextStyle(fontSize: 16),
  ),
  onPressed: () {},
  child: const Text('Save'),
)
```

### Five presets

Five starting points, built with the API above alone, each leaning on different options; the example app carries them
with Fluent 2's own in `example/lib/presets/fluent2_presets.dart`. Copy the one nearest your brand and change what you
like, then hand it to the app: `Fluent2App(light: portalTheme(Brightness.light), dark: portalTheme(Brightness.dark))`.

- **Desktop**, at home on a desktop: the desktop flavour (its ground, its corners and its controls' faces and
  measures, Segoe UI Variable), a deeper blue, compact controls and a solid material where acrylic would blur.
- **Brand portal**, a customer-facing site in its brand's green: corners twice as round, roomier controls and spacing,
  deeper shadows tinted with the brand, the chosen row in a green tint, filled icons throughout, acrylic tinted green.
- **Data desk**, dense tables and dashboards: indigo, compact controls on a ramp at 13, corners half as round, a flat
  page (no shadows, a solid material), the chosen row in an indigo tint, regular icons only, no motion. Give its
  figures a mono face of your own through `monoTypeface:`.
- **Editorial**, long reading: a larger ramp with heavier titles, airy spacing, smooth corners a half again as round,
  a flat page, the chosen row in a red tint and regular icons, in a deep red. Give it a serif through `typeface:`.
- **Square**, a hard-edged tool: no rounding anywhere, every stroke a step heavier, a flat page, the chosen row in a
  plum tint, filled icons.

```dart
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => Fluent2ThemeData.defaultShapeScheme.copyWith(
  corners: Fluent2ThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

Fluent2ComponentThemes _chosenRows(Fluent2Colors c) => Fluent2ComponentThemes(
  listItem: Fluent2Style(
    fill: WidgetStateProperty.resolveWith(
      (s) => !s.contains(WidgetState.selected)
          ? null
          : s.contains(WidgetState.pressed)
          ? c.brandBackground2Pressed
          : s.contains(WidgetState.hovered)
          ? c.brandBackground2Hover
          : c.brandBackground2,
    ),
    foreground: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.brandForeground1 : null,
    ),
  ),
);

Fluent2ThemeData desktopTheme(Brightness brightness) => Fluent2ThemeData.from(
  brand: const Color(0xFF0067C0),
  brightness: brightness,
  id: 'desktop',
  flavor: Fluent2Flavor.windows,
  density: Fluent2Density.compact,
).copyWith(solidAcrylic: true);

Fluent2ThemeData portalTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF0A7D4F),
    brightness: brightness,
    id: 'portal',
    density: const Fluent2Density(horizontal: 1, vertical: 1),
    shapeScheme: _corners(2),
  );
  final brand = base.colors.brandBackground;
  return base.copyWith(
    spacing: Fluent2SpacingRamp.standard.scaled(1.25),
    shadows: Fluent2Shadows.of(
      brand.withValues(alpha: 0.16),
      brand.withValues(alpha: 0.28),
    ),
    components: _chosenRows(base.colors),
    iconFill: Fluent2IconFill.always,
    acrylic: base.acrylic.copyWith(
      tint: base.colors.brandBackground2,
      tintOpacity: 0.6,
    ),
  );
}

Fluent2ThemeData deskTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF5B5FC7),
    brightness: brightness,
    id: 'desk',
    density: Fluent2Density.compact,
    shapeScheme: _corners(0.5),
    typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 13 / 14),
  );
  return base.copyWith(
    components: _chosenRows(base.colors),
    shadows: Fluent2Shadows.flat,
    solidAcrylic: true,
    iconFill: Fluent2IconFill.never,
    motion: Fluent2MotionTokens.none,
  );
}

Fluent2ThemeData editorialTheme(Brightness brightness) {
  final ramp = Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 1.125);
  TextStyle heavier(TextStyle s) =>
      s.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.25);
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFFA4262C),
    brightness: brightness,
    id: 'editorial',
    shapeScheme: _corners(1.5, style: RawCornerStyle.continuous),
    typeRamp: ramp.copyWith(
      subtitle1: heavier(ramp.subtitle1),
      title3: heavier(ramp.title3),
      title2: heavier(ramp.title2),
      title1: heavier(ramp.title1),
      largeTitle: heavier(ramp.largeTitle),
      display: heavier(ramp.display),
    ),
  );
  return base.copyWith(
    spacing: Fluent2SpacingRamp.standard.scaled(1.5),
    shadows: Fluent2Shadows.flat,
    iconFill: Fluent2IconFill.never,
    components: _chosenRows(base.colors),
  );
}

Fluent2ThemeData squareTheme(Brightness brightness) {
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFF8764B8),
    brightness: brightness,
    id: 'square',
    shapeScheme: _corners(0),
  );
  return base.copyWith(
    components: _chosenRows(base.colors),
    strokes: const Fluent2Strokes(thin: 2, thick: 3, thicker: 4, thickest: 5),
    shadows: Fluent2Shadows.flat,
    iconFill: Fluent2IconFill.always,
  );
}
```

## Good to know

- **Icons.** Fluent draws its own glyphs (`Fluent2Icons`, Fluent's regular and filled icon fonts): a part takes a
  glyph as a widget, `Fluent2Icon(Fluent2Icons.add)`, with a `selectedIcon` (the filled twin) where Fluent swaps the
  glyph for the chosen tab or page. Your own glyphs come in the same way, any widget that reads `IconTheme`.
- **Words are widgets.** A button's label and a dialog's, a list row's and an app bar's title take a widget. A
  `Text`'s words also name its part to a screen reader (the dialog's route, the row's spoken line, a split button's
  "More options for ...", the back button's place to go back to), and it stands on its capitals. Glyphs go in
  `icon:`, a row's own widgets in `leading:` and `trailing:`, a dialog's in `content:` and `actions:`.
- **Imports.** `package:fluent2_design_ui/fluent2_design_ui.dart` holds every part, `Fluent2Host` and `Fluent2Icons`
  included, and re-exports Flutter's widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*`
  parts) and the text input types a field takes (`TextInputAction`, `TextInputType`, `TextCapitalization`,
  `SmartDashesType`, `SmartQuotesType`), so a page needs no other import.
- **The app and the host.** `Fluent2App` is a `WidgetsApp` with Fluent 2 installed, as `CupertinoApp` is
  Cupertino's, with a `.router` constructor for a go_router. It mounts `Fluent2Host` over its navigator: the host
  builds the light and dark themes, follows the platform's appearance unless you pin one, eases a change of theme or
  appearance, holds the toasts, sets Fluent's tap targets, draws Fluent's thin scroll bar on a desktop
  (`Fluent2ScrollBehavior`) and caps the text scale at 200% (`Fluent2Host.maxTextScale`). An app that keeps its
  `MaterialApp` (from material_ui), `CupertinoApp` (from cupertino_ui) or `WidgetsApp` puts `Fluent2Host` in its
  `builder:` instead, and gives a `MaterialApp` `theme: ThemeData(pageTransitionsTheme: const
  PageTransitionsTheme(builders: fluent2PageTransitions))` for Fluent's push and pop. Call `await fluent2LoadFonts()`
  after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is drawn in the bundled
  Selawik typeface and Fluent's icons.
- **Windows 11.** `Fluent2Flavor.windows` draws WinUI 3's Fluent, as Windows 11's own apps show it, in place of the
  web's (Fluent UI React's): set it on the host, `Fluent2Host(flavor: Fluent2Flavor.windows)`, or on a theme,
  `Fluent2ThemeData.lapis(brightness, Fluent2Flavor.windows)` or `theme.copyWith(flavor: Fluent2Flavor.windows)`. `Fluent2Flavor.adaptivePlatformFlavor` is the Windows flavour on Windows and the web's
  elsewhere. Choose the web flavour (the default) for an app that should look the same on every platform or sit beside
  Microsoft 365 on the web, the Windows one for a desktop app that sits beside Windows 11's own, and the adaptive one
  for one app that does both. The Windows flavour sets Mica's fallback colour as the ground, WinUI's translucent
  cards, Segoe UI Variable (Selawik where it is missing), controls 32 tall and WinUI's own switch, check box, radio
  button, slider, navigation pill, text box, accent button, InfoBar, TeachingTip and dialog buttons; a theme's own
  settings still apply on top. For Mica itself, let a window plugin (`flutter_acrylic`, for one) set the window's
  backdrop and clear the ground with `theme.copyWith(background: const Color(0x00000000))` in the host's `customize:`;
  the package takes no window plugin itself.
- **Two columns of your own.** `Fluent2Beside(pane:, child:)` lays the desktop's pane and content layer side by side
  as Fluent's NavigationView does (the layer's corner and hairline at the pane's edge), for a shell an app builds
  itself over a router; `Fluent2AppShell` does it for you.
- **The shell.** `Fluent2AppShell` puts its destinations in a tab bar along the bottom of a phone, in a rail from 640
  wide and in the navigation pane (Fluent's sidebar) from 1024. With `Fluent2AppShell.branches` each destination (a
  `Fluent2NavItem(icon, label)`) keeps its own stack of pages: a page pushed in a destination keeps the rail or the
  pane beside it while a phone's tab bar steps away, and back pops it. A
  `Fluent2ShellAction(icon:, label:, onPressed:)` is the app's main action: a floating button over a phone's first
  page, a button at the top of the rail, a labelled button in the pane. The pane's `header` is the app's name, as
  the example sets it: `Text('Shelf', style: context.fluent2Theme.subtitle2)`. Toasts keep clear of the tab bar.
- **Pages and rows.** A page is a `Fluent2Scaffold`: its top bar, its body and a `footer` for its buttons. A row
  (`Fluent2ListItem` in a `Fluent2ListGroup`, `chevron: true`) pushes its record's page in the same destination, and
  the pushed page's `Fluent2AppBar(backLabel:)` names where back goes. A row's status is a `Fluent2LabelBadge`
  (`appearance: Fluent2BadgeAppearance.tint`), read as part of the row's name. `selected: true` marks the row whose
  item is open beside the list. Fluent 2 has no list-and-detail widget: the example builds the split with a
  `LayoutBuilder`. From 720 wide its builder returns a `Row` of the list in a 440-wide `SizedBox` and the open book's
  form in an `Expanded`, the open book's row `selected`; narrower, it returns the list alone, and a row's `onTap`
  pushes the book's page. A record's details are a `Fluent2DescriptionList` of
  `Fluent2DescriptionItem(label, value, icon:)`.
- **Row actions.** `Fluent2SwipeActions` holds a row's actions (`Fluent2SwipeAction`) behind it; confirm a delete in a
  dialog. A pointer drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop
  give the row a visible action for the same command too: a trailing menu or key.
- **Forms.** `Fluent2Form` is the form. `Fluent2Form.submit(context)`, called from a context under the form (a
  `Builder` round the footer's button), checks every `Fluent2TextFormField`, shows each error under its field and
  moves focus to the first, or saves each field and calls `onSubmitted`. A field checks itself when the form submits and,
  after a failed submit, as it is edited; `autovalidateMode: AutovalidateMode.onUserInteraction` makes it check from
  its first edit. `required: true` marks a field. A `Fluent2FormSection` is the form's column, at most 560 wide, its
  fields 16 apart, a select, a combobox and a date field as wide as a text field. Wrap a control that brings no label
  of its own in a `Fluent2FormField(labelText:)`. `Fluent2Form.reset(context)` puts every `Fluent2TextFormField` back
  to its first value. `Fluent2Select`, `Fluent2Combobox`, `Fluent2DatePicker`, `Fluent2Switch`, `Fluent2Checkbox`,
  `Fluent2RadioGroup`, `Fluent2SegmentedButton`, `Fluent2Slider` and `Fluent2SpinButton` are not form fields: they
  take `value` and `onChanged`, submit and reset pass them by, and the app puts their values back from its own state,
  as the example's Cancel does. With a controller, a text field's first value is the controller's text when the field
  was last built, so to clear a form after a save, reset it and then clear the controllers.
- **Where the buttons go.** On a pushed page or a sheet a form's buttons go in the footer. A destination's first page
  under a phone's tab bar has no footer (the bar stands on that edge), so a form that is a destination's first page
  ends its column with its buttons, or opens from a `Fluent2ShellAction` so it is pushed.
- **Dates.** A date field with no value shows its hint; with a day it shows a medium date with its year, "Nov 9,
  2026" in English, as `RawWidgetsLocalizations.of(context).formatMediumDate(day)` writes it in the reader's language;
  its `formatDecimal`, `formatPercent` and `formatTimeOfDay` write numbers, shares and times. A field in error draws Fluent's danger stroke, focused or not, and its message under it, read as the field's hint.
- **Dialogs and toasts.** `showFluent2Dialog<T>(context, builder:)` is the way to raise a
  `Fluent2Dialog(title:, message:, actions:)` over the whole app; it completes with what it pops, null when dismissed.
  A destructive button is a `Fluent2Button(danger: true)`, and `Fluent2Dialog.confirm(context, title:, confirmLabel:
  'Delete', danger: true)` is the short form of a delete confirmation: it completes true on Delete.
  `showFluent2Toast(context, message, actionLabel:, onAction:)` offers an undo.
- **Labels and icons.** A control's `label` is drawn (a button's words, a switch's or checkbox's title, a radio
  group's heading, a field's `labelText`); one that draws no words of its own (an icon button, a slider, a segmented
  button, a chart) is named by its `semanticLabel`, as in
  `Fluent2IconButton(Fluent2Icons.add, semanticLabel: 'Add a book', onPressed: add)`. A control inside a
  `Fluent2FormField` is heard once, by the field's label. `dart fix --apply` moves code written for 0.7 to these
  names. `Fluent2Icons` holds a subset of Fluent UI System Icons, regular and filled.
- **Keys, touch and motion.** Tab moves between controls, and the two-tone focus ring shows on light and dark
  backgrounds. The arrows move through tabs, menus, lists and grids; Enter activates the focused action; Escape
  dismisses menus, dialogs and sheets and returns focus to the opener. A row's trailing control is a stop of its own.
  The minimum hit area is Fluent's own, 24 by 24 for touch and a pointer (WCAG 2.2's minimum), raised where you ask
  ([Tap targets](#tap-targets)), and controls honour the platform's reduced-motion setting.
- **Text size and scripts.** Controls follow the reading direction; badges, tags and glyphs grow with the text, up to
  the host's 200%. The gallery opens any page right to left or at 200% text from its link
  (`/#/<page>?dir=rtl&text=200`). Selawik supplies Latin glyphs; other scripts use the platform's fallback fonts, or
  the families you name in `Fluent2ThemeData.fontFamilyFallback`.
- **Languages.** English is the default. `Fluent2App` brings ui_core's shared labels (Cancel, Search, the calendars'
  month and day names, the time pickers' words) in 30 languages and Fluent's own words (English in any locale; extend
  `Fluent2LocalizationsEn` for another language and give its delegate in `localizationsDelegates`), and a text
  field's copy and paste menu has its words in any language. Name the languages the app speaks in `supportedLocales`
  (`RawWidgetsLocalizations.supportedLocales` holds ui_core's 30); in a right-to-left one the app reads right to left.
- **The host library.** `package:fluent2_design_ui/fluent2_design_host.dart` is for a tool that shows Fluent 2's
  screens inside a frame of its own (a preview, a design tool); an app doesn't need it. It follows semver with the
  main library.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. fluent2_design_ui depends on
ui_core ^1.0.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the
one import.

## Licence and notices

The package is BSD-3-Clause. It is drawn from Fluent's tokens and component styles under the MIT License:

> @fluentui/tokens, @fluentui/react-components. Copyright (c) Microsoft Corporation. All rights reserved. MIT License.
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
> documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
> rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
> permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright
> notice and this permission notice shall be included in all copies or substantial portions of the Software. THE
> SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
> WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
> COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
> OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Its Windows flavour is drawn from WinUI's theme resources under the MIT License:

> microsoft-ui-xaml. Copyright (c) Microsoft Corporation. All rights reserved. MIT License.
> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
> documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
> rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to
> permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright
> notice and this permission notice shall be included in all copies or substantial portions of the Software. THE
> SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
> WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR
> COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
> OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

It bundles Selawik under the SIL Open Font License 1.1 and a subset of Fluent UI System Icons under the MIT License.
The full texts are in `LICENSE` and `THIRD_PARTY_NOTICES/`. Fluent and the names of Microsoft products are trademarks of
Microsoft Corporation; this package uses the name only to say which design system it implements.
