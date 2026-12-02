# frosted_ui

Frosted is a design system for Flutter made of frosted glass: translucent panes rimmed with light over a pale canvas
washed with colour, one ink button for each page's main action, across a full kit of navigation, forms, lists,
overlays, amounts and charts, in Opal's colours by day and by night or in a palette built from a colour of your own.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/desktop_light.webp" width="72.7%" alt="Frosted on a 1024 × 768 desktop by day: the book list in a glass panel beside the open book's form, over a pale canvas washed with colour.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/phone_light.webp" width="25.2%" alt="Frosted on a 375 × 812 phone by day: the book list with status tags in a glass panel, above the floating glass tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Frosted on a 1024 × 768 desktop by night: the same list and form as dark glass rimmed with light, designed rather than inverted.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/frosted_ui/screenshots/phone_dark.webp" width="25.2%" alt="Frosted on a 375 × 812 phone by night: the book list and the glass tab bar on the dark canvas.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=frosted) · [API
reference](https://pub.dev/documentation/frosted_ui/latest/)

## Install

```sh
flutter pub add frosted_ui
```

## A first app

```dart
import 'package:frosted_ui/frosted_ui.dart';

void main() => runApp(
  const FrostedApp(
    home: FrostedScaffold(
      topBar: FrostedAppBar(title: Text('Books')),
      body: FrostedListTile(title: Text('Stoner'), meta: Text('John Williams')),
    ),
  ),
);
```

`FrostedApp` is the whole app: Frosted's theme by day and by night, its page motion, its thin scroll bar on a desktop,
its words and each language's reading direction, with no other import. On Flutter 3.50 or later a new project's
`lib/main.dart` imports material_ui and builds a `MaterialApp`; replace it with this.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with two palettes, Opal and one built from Shelf's green, each with its swatch.
`example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) sets every part on its page, by day and by night, with a
Customize panel (your own accent, density, backdrop, direction, text size).

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `FrostedHost`, `FrostedAppShell`, `FrostedWordmark`, `FrostedScaffold`, `FrostedPage`, `FrostedAppBar`, `FrostedTabBar`, `FrostedNavigationBar`, `FrostedNavigationRail`, `FrostedNavigationDrawer`, `FrostedBreadcrumb`, `FrostedPagination`, `FrostedStepProgress`, `FrostedPageDots`, `FrostedMenuBar`, `FrostedCommand` |
| Forms | `FrostedButton` (`.glass`, `.destructive`), `FrostedIconButton`, `FrostedButtonRow`, `FrostedButtonGroup`, `FrostedSplitButton`, `FrostedToggleGroup`, `FrostedLink`, `FrostedKbd`, `FrostedFormField`, `FrostedTextField`, `FrostedTextFormField`, `FrostedTextArea`, `FrostedPasswordField`, `FrostedSearchField`, `FrostedNumberField`, `FrostedAmountField`, `FrostedInputGroup`, `FrostedInputOtp`, `FrostedSelect`, `FrostedCombobox`, `FrostedMultiSelect`, `FrostedRadioGroup`, `FrostedCheckbox`, `FrostedSwitch`, `FrostedSegmentedButton`, `FrostedChip`, `FrostedFilterChipGroup`, `FrostedSlider`, `FrostedRangeSlider`, `FrostedRating`, `FrostedColorPicker`, `FrostedFileUpload`, `FrostedDateField`, `FrostedCalendar`, `FrostedDatePicker`, `FrostedDateRangePicker`, `FrostedTimePicker` |
| Lists and data | `FrostedRowGroup`, `FrostedListSection`, `FrostedListTile`, `FrostedSettingsGroup`, `FrostedFormSection`, `FrostedSwitchRow`, `FrostedCheckRow`, `FrostedValueRow`, `FrostedFormRow`, `FrostedPickerRow`, `FrostedDescriptionList`, `FrostedKeyValue`, `FrostedSwipeActions`, `FrostedReorderableListView`, `FrostedTreeView`, `FrostedTable`, `FrostedDataTable`, `FrostedDisclosure`, `FrostedCarouselView`, `FrostedCard`, `FrostedAvatar`, `FrostedAvatarGroup`, `FrostedMonogram`, `FrostedMedia`, `FrostedAmount`, `FrostedMoney` |
| Overlays | `FrostedDialog`, `showFrostedDialog`, `showFrostedBottomSheet`, `FrostedActionSheet`, `showFrostedMenu`, `FrostedContextMenu`, `FrostedPopover`, `FrostedHoverCard`, `FrostedTooltip` |
| Feedback | `FrostedToast`, `FrostedTag`, `FrostedBadge`, `FrostedBanner`, `FrostedEmptyState`, `FrostedErrorState`, `FrostedLoadingState`, `FrostedSkeleton`, `FrostedLinearProgressIndicator`, `FrostedCircularProgressIndicator`, `FrostedMeter`, `FrostedTimeline` |
| Charts | `FrostedLineChart`, `FrostedAreaChart`, `FrostedBarChart`, `FrostedPieChart`, `FrostedSparkline` |

## Colour

Opal is the default: `FrostedThemeData.opal(brightness)`, an ink button under pastel washes of colour on a pale canvas
by day and on deep glass by night, which `FrostedApp` and `FrostedHost` use when you give no theme.

**Your own.** `FrostedThemeData.from(accent: color, brightness: brightness)` builds the whole palette from one colour:
the act, its pressed and faint steps, the canvas's washes and the glass tints, moving what it derives until words read
4.5:1 on every ground they stand on, whatever colour you give. Hand the two to the app:

```dart
FrostedApp(
  theme: FrostedThemeData.from(accent: const Color(0xFF00834A)),
  darkTheme: FrostedThemeData.from(
    accent: const Color(0xFF00834A),
    brightness: Brightness.dark,
  ),
  home: const FrostedScaffold(
    topBar: FrostedAppBar(title: Text('Books')),
    body: FrostedListTile(title: Text('Stoner')),
  ),
)
```

**Checking it.** ui_core_test's contrast and tone checks hold a theme to the same bars in a widget test: run them over
every page of your app in both appearances, as this package's own tests do for Opal and five accents of their own.

**A palette picker.** A picker is a `FrostedRadioGroup<RawNamedPalette>` of
`FrostedRadio(palette, palette.label, suffix: FrostedPaletteSwatch(palette))`, as the example's settings do: a
`RawNamedPalette` holds an `id` to store, a `label` to show and the act and canvas to draw it by, and
`FrostedPaletteSwatch` draws it as one split disc, the act over the canvas, ringed so it keeps its edge on every ground
by day and by night. The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/) has
five more palettes as code to copy: quartz, garnet, glacier, jade and copper. A spectrum of pastel hues
(`FrostedThemeData.hues`) names an app's categories, and the danger, warning and success colours stay apart from every
palette's act.

## Make it yours

Every value Frosted draws is open. The theme carries the look's signature (its glass, its light and its backdrop),
each part's slot in `components` and its `style:` carry the rest, and a widget goes wherever words and glyphs did.
Left alone, Frosted draws as it did on 1.0.

- **Light and dark.** `FrostedApp(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A change of theme or brightness eases across.
- **Your own colours.** `FrostedThemeData.from(accent:, brightness:)` builds a palette from one accent, and
  `FrostedApp(theme:, darkTheme:)` (and `FrostedHost`'s) takes the two themes; a dark theme left out is the light
  theme's night. `copyWith` sets any of the theme's colours, shadows and glass tints as given.
- **Glass.** `thickness:` (`FrostedGlassThickness.ultraThin` to `.ultraThick`) moves every glass's blur and tint
  together; `grain: FrostedGrain.fine` or `.coarse` frosts it, its specks sized in device pixels;
  `rim: FrostedRim(width:, strength:, angle:)` sets the rim of light along each pane's edge and the side the light comes
  from (`FrostedRim.none` takes it away); `materials:` sets each recipe outright. `opaqueMaterials: true` draws the
  solid form, as the host does when the platform asks for high contrast.
- **Backdrop and light.** `backdrop:` is what the glass shows: `FrostedBackdrop.dawn()` (the palette's three washes,
  the default), `.night()` (a night sky), `.plain([color])`, `.image(provider)` (your app's picture) or
  `.decoration(decoration)` (any `Decoration`: a gradient, a pattern). `lights: theme.lights.copyWith(strength:)`
  dims or deepens the washes. Words that stand straight on the backdrop (a tab bar's other tabs, a field's label, a
  heading) take the ink that reads on it: the night's light ink over the night sky or a dark picture by day, the
  day's dark ink over a light one by night; words on glass keep the glass's. A picture is measured once decoded;
  `.image(provider, brightness: Brightness.dark)` says it outright. Your own words on the page read
  `FrostedTheme.pageOf(context)` for the same ink.
- **Density.** `FrostedDensity.standard`, `.comfortable` (one step tighter, as Flutter's `VisualDensity` names it)
  and `.compact` (two steps); a positive step, `FrostedDensity(horizontal: 1, vertical: 1)`, is roomier.
  `FrostedApp(density:)` stands over both themes; left null it is `FrostedDensity.adaptivePlatformDensity`: compact
  on macOS, Windows and Linux, standard on touch. Each step moves the height of a button, a chip, a segment, a toggle
  and a row by 4; a field keeps its line's height, and every target keeps `tapTargets`' floor (40 unless given).
- **Corners.** `shapeScheme` holds the corner steps (6, 10, 12, 18 and 22): `defaultShapeScheme.corners.scaled(0.75)`
  tightens every part, `.scaled(1.25)` rounds them, and `.copyWith(style: RawCornerStyle.continuous)` gives the
  moulded corners of a pressed pane (`.bevel` and the others cut them as named, past glass's own form). Pills,
  switches, beads and discs stay round. `theme.corner(step, own)` moves a corner of your own part as Frosted's move.
- **One part's corners and shape.** `FrostedStyle(corners:)` names a step per corner (`RawCorners` by start and end,
  so they turn right to left); a part of several pieces (a segmented button, a menu) takes them on its outer corners,
  and a fill inside runs concentric with them: the outer radius less the inset, never below square, unless the
  fill's own style gives a shape. A style's `shape`, any `OutlinedBorder`, wins over its corners, the ink act's too:
  glass, edge and focus are cut to it.
- **Type.** `typeface:` and `displayTypeface:` take a `RawTypeface` (family, package, cap height): a brand's own
  faces, or faces for a script the bundled ones lack. Labels centre their capitals by the cap height given.
  `fontFamilyFallback:` reaches every style.
- **Motion.** `motion: FrostedMotion(fast:, base:, slow:, curve:)` sets every timing; `FrostedMotion.still` stills
  them. Reduce Motion holds them still whatever the theme says.
- **Words and glyphs as widgets.** Every label, title, message and glyph takes a widget. A `Text` is drawn in
  Frosted's type and names its part to a screen reader; any other widget is laid out as given in the part's text
  style and icon colour. A glyph is an `Icon(FrostedGlyphs.house)`, an SVG or a painted mark, sized and inked through
  `IconTheme`; `glyphs:` swaps the glyphs the parts draw themselves (a close, a chevron). Fields take `label:`,
  `helper:`, `error:` and `hint:` widgets beside their `labelText:`-style words, which stay what a screen reader
  hears.
- **Component themes and states.** Each part has its slot in the theme's `components`
  (`copyWith(components: theme.components.copyWith(listTile: FrostedStyle(...)))`), or takes a `FrostedStyle` as its
  `style:`. `FrostedStyle` has the slots of Material's `ButtonStyle` (`fill`, `foreground`, `edge`, `overlay`,
  `side`, `shape`, `padding`, `minimumSize`, `fixedSize`, `maximumSize`, `textStyle`, `iconSize`, `depth`,
  `shadows`), each a `WidgetStateProperty` resolved per state; a value left null falls through to the next layer. Every
  part reads each slot that applies to what it draws (its style, then its theme slot, then the look), so a checkbox's
  `fixedSize`, a field's `minimumSize` or a button's `shape` changes that part; a slot that can't apply is named in
  the part's docs. A box smaller than 40 keeps a 40 target.
- **One subtree.** `FrostedTheme(data:)` themes a subtree, `AnimatedFrostedTheme` eases between two, and
  `FrostedTheme.of(context)` reads the theme in scope. `FrostedCorners`, `FrostedSpacing`, `FrostedStrokes` and
  `FrostedMotion` are the constants for parts of your own.
- **Pages.** `FrostedApp` pushes its routes on `FrostedPageRoute`; push your own pages on it too. `FrostedTheme` hands
  the same motion to an app on material_ui: a pushed page clears in as it settles 24 px toward the end, on every
  platform, and on iOS a drag from the leading edge still goes back. On Flutter's own `MaterialApp`
  (`package:flutter/material.dart`), give its theme `PageTransitionsTheme(builders: frostedPageTransitions)`. A
  `FrostedPage` moves so wherever it is pushed.

### Every part's size and shape

Through the theme, one app style reaches every part: here 28 square choices, a wider switch, controls 40 tall, a 12
radius and a 2 px edge on the fields.

```dart
final appTheme = FrostedThemeData.opal().copyWith(
  components: FrostedComponentThemes(
    checkbox: FrostedStyle.from(fixedSize: const Size.square(28)),
    radio: FrostedStyle.from(fixedSize: const Size.square(28)),
    switchTheme: FrostedStyle.from(fixedSize: const Size(52, 30)),
    button: FrostedStyle.from(
      minimumSize: const Size(0, 40),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    textField: FrostedStyle.from(
      minimumSize: const Size(0, 40),
      side: const BorderSide(width: 2, color: Color(0xFF2350A8)),
    ),
  ),
);
```

On one part, its `style:` wins over the theme's: a small square check, its tap target still 40.

```dart
Widget agree(bool value, ValueChanged<bool?> onChanged) => FrostedCheckbox(
  value: value,
  semanticLabel: 'I agree',
  onChanged: onChanged,
  style: FrostedStyle.from(
    fixedSize: const Size.square(20),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
  ),
);
```

### Five presets

Five starting points built with the API above alone; the example app carries them with Frosted's own in
`example/lib/presets/frosted_presets.dart`. Each is a style (what it changes over a theme, no colours of its own) and
its own palette, so a style also goes over any palette of yours: `FrostedApp(theme: studioStyle(myTheme(Brightness.light)),
darkTheme: studioStyle(myTheme(Brightness.dark)))`. Copy the one nearest your brand and change what you like. Each block
carries the helpers it uses.

**Studio.** A work tool: a plain ground, faint light, thin glass, compact controls 36 tall with small square checks
and a small switch, tighter corners, one face, quick motion and the chosen row in the accent's tint, its words in the
accent's ink, in indigo.

```dart
/// Frosted's corners times [factor], in [style].
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

/// [base]'s component themes with the chosen row in the accent's subtle tint,
/// its words and by day the chosen chip's in the accent's text ink.
FrostedComponentThemes _chosenTint(FrostedThemeData base) {
  final c = base.colorScheme;
  final chosen = FrostedStyle(
    fill: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentSubtle : null,
    ),
    foreground: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentText : null,
    ),
  );
  return base.components.copyWith(
    listTile: chosen,
    // The chosen chip keeps Frosted's chosen plate (brighter glass): by day
    // with the accent's words on it, by night with the plate's own light ink,
    // which reads best on the lit glass.
    chip: base.isDark ? null : FrostedStyle(foreground: chosen.foreground),
  );
}

/// [components] with the choices at [mark] (a checkbox and a radio [mark]
/// square, the checkbox cut to [check] where given), the switch's track at
/// [track] (cut to [toggle] where given), the buttons and fields [height]
/// tall and the chips 12 shorter, the chips and fields edged by [edge] and
/// the buttons and chips at [depth] where given. Every target keeps the floor
/// of 40.
FrostedComponentThemes _parts(
  FrostedComponentThemes components, {
  required double mark,
  required Size track,
  OutlinedBorder? check,
  OutlinedBorder? toggle,
  double? height,
  BorderSide? edge,
  double? depth,
}) {
  final tall = height == null ? null : Size(0, height);
  final chip = height == null ? null : Size(0, height - 12);
  return components.copyWith(
    checkbox: FrostedStyle.from(fixedSize: Size.square(mark), shape: check),
    radio: FrostedStyle.from(fixedSize: Size.square(mark)),
    switchTheme: FrostedStyle.from(fixedSize: track, shape: toggle),
    button: FrostedStyle.from(minimumSize: tall, depth: depth),
    chip: components.chip.merge(
      FrostedStyle.from(minimumSize: chip, side: edge, depth: depth),
    ),
    textField: FrostedStyle.from(minimumSize: tall, side: edge),
  );
}

/// Studio: a plain ground with the washes at 0.4, thin glass, compact
/// controls 36 tall with small square checks (18) and a small switch,
/// corners at three quarters, the heads in the text face, quicker motion,
/// and the chosen row in the accent's subtle tint, as a desktop sidebar
/// marks it, its words in the accent's ink.
FrostedThemeData studioStyle(FrostedThemeData base) => base.copyWith(
  components: _parts(
    _chosenTint(base),
    mark: 18,
    track: const Size(36, 20),
    check: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
    height: 36,
  ),
  backdrop: const FrostedBackdrop.plain(),
  lights: base.lights.copyWith(strength: 0.4),
  thickness: FrostedGlassThickness.thin,
  density: FrostedDensity.compact,
  shapeScheme: _corners(0.75),
  displayTypeface: FrostedThemeData.defaultTypeface,
  motion: const FrostedMotion(
    fast: Duration(milliseconds: 90),
    base: Duration(milliseconds: 150),
    slow: Duration(milliseconds: 240),
  ),
);

/// Quartz: indigo.
FrostedThemeData quartzPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFF5B50E6),
  brightness: brightness,
  id: 'quartz',
);
```

**Wallpaper.** Glass over a picture: the thickest frost and a coarse grain so words read over any photograph, the light
from the upper left, roomy controls 56 tall with large choices and a wide switch, Bricolage for every word, rounder
corners and the chosen row in the accent's tint, its words in its ink, in garnet. A sweep of
the palette's light stands in for the picture here (glowing over the night's ground after dark); give yours with
`FrostedBackdrop.image(AssetImage('assets/wallpaper.jpg'))`.

```dart
/// Frosted's corners times [factor], in [style].
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

/// [base]'s component themes with the chosen row in the accent's subtle tint,
/// its words and by day the chosen chip's in the accent's text ink.
FrostedComponentThemes _chosenTint(FrostedThemeData base) {
  final c = base.colorScheme;
  final chosen = FrostedStyle(
    fill: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentSubtle : null,
    ),
    foreground: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentText : null,
    ),
  );
  return base.components.copyWith(
    listTile: chosen,
    // The chosen chip keeps Frosted's chosen plate (brighter glass): by day
    // with the accent's words on it, by night with the plate's own light ink,
    // which reads best on the lit glass.
    chip: base.isDark ? null : FrostedStyle(foreground: chosen.foreground),
  );
}

/// [components] with the choices at [mark] (a checkbox and a radio [mark]
/// square, the checkbox cut to [check] where given), the switch's track at
/// [track] (cut to [toggle] where given), the buttons and fields [height]
/// tall and the chips 12 shorter, the chips and fields edged by [edge] and
/// the buttons and chips at [depth] where given. Every target keeps the floor
/// of 40.
FrostedComponentThemes _parts(
  FrostedComponentThemes components, {
  required double mark,
  required Size track,
  OutlinedBorder? check,
  OutlinedBorder? toggle,
  double? height,
  BorderSide? edge,
  double? depth,
}) {
  final tall = height == null ? null : Size(0, height);
  final chip = height == null ? null : Size(0, height - 12);
  return components.copyWith(
    checkbox: FrostedStyle.from(fixedSize: Size.square(mark), shape: check),
    radio: FrostedStyle.from(fixedSize: Size.square(mark)),
    switchTheme: FrostedStyle.from(fixedSize: track, shape: toggle),
    button: FrostedStyle.from(minimumSize: tall, depth: depth),
    chip: components.chip.merge(
      FrostedStyle.from(minimumSize: chip, side: edge, depth: depth),
    ),
    textField: FrostedStyle.from(minimumSize: tall, side: edge),
  );
}

/// Wallpaper: an app's picture behind the glass (here a sweep of the
/// palette's light stands in for it: give yours with
/// `FrostedBackdrop.image(AssetImage('assets/wallpaper.jpg'))`), the
/// thickest frost with a coarse grain so words read over it, the rim lit
/// from the upper left, roomier controls 56 tall with large choices (28) and
/// a wide switch, Bricolage for every word, corners a quarter rounder and the
/// chosen row in the accent's subtle tint, its words in the accent's ink.
FrostedThemeData wallpaperStyle(FrostedThemeData base) {
  final light = base.lights;
  // By night the washes glow over the night's ground, so words still read.
  Color wash(Color c) => base.isDark
      ? Color.alphaBlend(c.withValues(alpha: .3), base.colorScheme.background)
      : c;
  return base.copyWith(
    backdrop: FrostedBackdrop.decoration(
      BoxDecoration(
        gradient: SweepGradient(
          center: const Alignment(-0.4, -0.6),
          colors: [
            for (final c in [light.lilac, light.rose, light.peach, light.lilac])
              wash(c),
          ],
        ),
      ),
    ),
    components: _parts(
      _chosenTint(base),
      mark: 28,
      track: const Size(52, 30),
      height: 56,
    ),
    typeface: FrostedThemeData.defaultDisplayTypeface,
    thickness: FrostedGlassThickness.ultraThick,
    grain: FrostedGrain.coarse,
    rim: const FrostedRim(angle: -40),
    density: const FrostedDensity(horizontal: 1, vertical: 1),
    shapeScheme: _corners(1.25),
  );
}

/// Garnet: a deep red.
FrostedThemeData garnetPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFFC42648),
  brightness: brightness,
  id: 'garnet',
);
```

**Porcelain.** Solid panes on a plain ground, corners half as round, square-cut checks and switch, controls 44 tall,
chips and fields edged in the hairline's ink and the chosen row in the accent's tint, its words in its ink, in
porcelain blue: glass where it helps, none where it doesn't.

```dart
/// Frosted's corners times [factor], in [style].
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

/// [base]'s component themes with the chosen row in the accent's subtle tint,
/// its words and by day the chosen chip's in the accent's text ink.
FrostedComponentThemes _chosenTint(FrostedThemeData base) {
  final c = base.colorScheme;
  final chosen = FrostedStyle(
    fill: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentSubtle : null,
    ),
    foreground: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentText : null,
    ),
  );
  return base.components.copyWith(
    listTile: chosen,
    // The chosen chip keeps Frosted's chosen plate (brighter glass): by day
    // with the accent's words on it, by night with the plate's own light ink,
    // which reads best on the lit glass.
    chip: base.isDark ? null : FrostedStyle(foreground: chosen.foreground),
  );
}

/// [components] with the choices at [mark] (a checkbox and a radio [mark]
/// square, the checkbox cut to [check] where given), the switch's track at
/// [track] (cut to [toggle] where given), the buttons and fields [height]
/// tall and the chips 12 shorter, the chips and fields edged by [edge] and
/// the buttons and chips at [depth] where given. Every target keeps the floor
/// of 40.
FrostedComponentThemes _parts(
  FrostedComponentThemes components, {
  required double mark,
  required Size track,
  OutlinedBorder? check,
  OutlinedBorder? toggle,
  double? height,
  BorderSide? edge,
  double? depth,
}) {
  final tall = height == null ? null : Size(0, height);
  final chip = height == null ? null : Size(0, height - 12);
  return components.copyWith(
    checkbox: FrostedStyle.from(fixedSize: Size.square(mark), shape: check),
    radio: FrostedStyle.from(fixedSize: Size.square(mark)),
    switchTheme: FrostedStyle.from(fixedSize: track, shape: toggle),
    button: FrostedStyle.from(minimumSize: tall, depth: depth),
    chip: components.chip.merge(
      FrostedStyle.from(minimumSize: chip, side: edge, depth: depth),
    ),
    textField: FrostedStyle.from(minimumSize: tall, side: edge),
  );
}

/// Porcelain: solid panes (`opaqueMaterials`) on a plain ground, corners
/// half as round, square-cut checks and switch, controls 44 tall, chips and
/// fields edged in the hairline's ink, the chosen row in the accent's subtle
/// tint, its words in the accent's ink.
FrostedThemeData porcelainStyle(FrostedThemeData base) => base.copyWith(
  opaqueMaterials: true,
  backdrop: const FrostedBackdrop.plain(),
  shapeScheme: _corners(0.5),
  components: _parts(
    _chosenTint(base),
    mark: 22,
    track: const Size(44, 24),
    check: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(5)),
    ),
    toggle: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(7)),
    ),
    height: 44,
    edge: BorderSide(color: base.colorScheme.border),
  ),
);

/// Porcelain's palette: the cobalt of painted porcelain, lighter by night.
FrostedThemeData porcelainPalette(Brightness brightness) =>
    FrostedThemeData.from(
      accent: brightness == Brightness.dark
          ? const Color(0xFF8AAAF0)
          : const Color(0xFF2350A8),
      brightness: brightness,
      id: 'porcelain',
    );
```

**Thick glass.** Heavy, frosted panes with a fine grain, a soft, wider rim, moulded (continuous) corners a quarter
larger, moulded checks, controls 52 tall lifted deeper and the chosen row in the accent's tint, its words in its ink,
in jade: calm and tactile.

```dart
/// Frosted's corners times [factor], in [style].
RawShapeScheme _corners(
  double factor, {
  RawCornerStyle style = RawCornerStyle.round,
}) => FrostedThemeData.defaultShapeScheme.copyWith(
  corners: FrostedThemeData.defaultShapeScheme.corners
      .scaled(factor)
      .copyWith(style: style),
);

/// [base]'s component themes with the chosen row in the accent's subtle tint,
/// its words and by day the chosen chip's in the accent's text ink.
FrostedComponentThemes _chosenTint(FrostedThemeData base) {
  final c = base.colorScheme;
  final chosen = FrostedStyle(
    fill: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentSubtle : null,
    ),
    foreground: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentText : null,
    ),
  );
  return base.components.copyWith(
    listTile: chosen,
    // The chosen chip keeps Frosted's chosen plate (brighter glass): by day
    // with the accent's words on it, by night with the plate's own light ink,
    // which reads best on the lit glass.
    chip: base.isDark ? null : FrostedStyle(foreground: chosen.foreground),
  );
}

/// [components] with the choices at [mark] (a checkbox and a radio [mark]
/// square, the checkbox cut to [check] where given), the switch's track at
/// [track] (cut to [toggle] where given), the buttons and fields [height]
/// tall and the chips 12 shorter, the chips and fields edged by [edge] and
/// the buttons and chips at [depth] where given. Every target keeps the floor
/// of 40.
FrostedComponentThemes _parts(
  FrostedComponentThemes components, {
  required double mark,
  required Size track,
  OutlinedBorder? check,
  OutlinedBorder? toggle,
  double? height,
  BorderSide? edge,
  double? depth,
}) {
  final tall = height == null ? null : Size(0, height);
  final chip = height == null ? null : Size(0, height - 12);
  return components.copyWith(
    checkbox: FrostedStyle.from(fixedSize: Size.square(mark), shape: check),
    radio: FrostedStyle.from(fixedSize: Size.square(mark)),
    switchTheme: FrostedStyle.from(fixedSize: track, shape: toggle),
    button: FrostedStyle.from(minimumSize: tall, depth: depth),
    chip: components.chip.merge(
      FrostedStyle.from(minimumSize: chip, side: edge, depth: depth),
    ),
    textField: FrostedStyle.from(minimumSize: tall, side: edge),
  );
}

/// Thick glass: heavy frost with a fine grain, a softer, wider rim and
/// continuous corners a quarter larger, as a moulded pane's, moulded checks
/// (26), controls 52 tall lifted deeper (depth 1.6), and the chosen row in
/// the accent's subtle tint, its words in the accent's ink.
FrostedThemeData thickGlassStyle(FrostedThemeData base) => base.copyWith(
  components: _parts(
    _chosenTint(base),
    mark: 26,
    track: const Size(50, 28),
    check: const RoundedSuperellipseBorder(
      borderRadius: BorderRadius.all(Radius.circular(9)),
    ),
    height: 52,
    depth: 1.6,
  ),
  thickness: FrostedGlassThickness.thick,
  grain: FrostedGrain.fine,
  rim: const FrostedRim(width: 1.5, strength: 0.6),
  shapeScheme: _corners(1.25, style: RawCornerStyle.continuous),
);

/// Jade: green.
FrostedThemeData jadePalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFF00834A),
  brightness: brightness,
  id: 'jade',
);
```

**Clear.** The thinnest glass with a bright rim over a smooth sweep of the palette's light (glowing over the night's
ground after dark), small choices and a slim switch, controls 40 tall with half the lift, the chosen row in the
accent's tint, its words in its ink, in copper: crisp and airy.

```dart
/// [base]'s component themes with the chosen row in the accent's subtle tint,
/// its words and by day the chosen chip's in the accent's text ink.
FrostedComponentThemes _chosenTint(FrostedThemeData base) {
  final c = base.colorScheme;
  final chosen = FrostedStyle(
    fill: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentSubtle : null,
    ),
    foreground: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? c.accentText : null,
    ),
  );
  return base.components.copyWith(
    listTile: chosen,
    // The chosen chip keeps Frosted's chosen plate (brighter glass): by day
    // with the accent's words on it, by night with the plate's own light ink,
    // which reads best on the lit glass.
    chip: base.isDark ? null : FrostedStyle(foreground: chosen.foreground),
  );
}

/// [components] with the choices at [mark] (a checkbox and a radio [mark]
/// square, the checkbox cut to [check] where given), the switch's track at
/// [track] (cut to [toggle] where given), the buttons and fields [height]
/// tall and the chips 12 shorter, the chips and fields edged by [edge] and
/// the buttons and chips at [depth] where given. Every target keeps the floor
/// of 40.
FrostedComponentThemes _parts(
  FrostedComponentThemes components, {
  required double mark,
  required Size track,
  OutlinedBorder? check,
  OutlinedBorder? toggle,
  double? height,
  BorderSide? edge,
  double? depth,
}) {
  final tall = height == null ? null : Size(0, height);
  final chip = height == null ? null : Size(0, height - 12);
  return components.copyWith(
    checkbox: FrostedStyle.from(fixedSize: Size.square(mark), shape: check),
    radio: FrostedStyle.from(fixedSize: Size.square(mark)),
    switchTheme: FrostedStyle.from(fixedSize: track, shape: toggle),
    button: FrostedStyle.from(minimumSize: tall, depth: depth),
    chip: components.chip.merge(
      FrostedStyle.from(minimumSize: chip, side: edge, depth: depth),
    ),
    textField: FrostedStyle.from(minimumSize: tall, side: edge),
  );
}

/// Clear: the thinnest glass, no grain, a bright rim, over a smooth sweep of
/// the palette's washes (by night glowing over the night's ground: no point
/// of light shows through clear glass under words), small choices (20) and
/// a slim switch, controls 40 tall with half the lift, the chosen row in the
/// accent's subtle tint and its words in the accent's ink.
FrostedThemeData clearStyle(FrostedThemeData base) {
  final light = base.lights;
  return base.copyWith(
    components: _parts(
      _chosenTint(base),
      mark: 20,
      track: const Size(38, 22),
      height: 40,
      depth: 0.5,
    ),
    thickness: FrostedGlassThickness.ultraThin,
    rim: const FrostedRim(strength: 1.6),
    backdrop: FrostedBackdrop.decoration(
      BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            for (final c in [light.lilac, light.rose, light.peach])
              base.isDark
                  ? Color.alphaBlend(
                      c.withValues(alpha: .3),
                      base.colorScheme.background,
                    )
                  : c,
          ],
        ),
      ),
    ),
  );
}

/// Copper: a burnt orange.
FrostedThemeData copperPalette(Brightness brightness) => FrostedThemeData.from(
  accent: const Color(0xFFC7470A),
  brightness: brightness,
  id: 'copper',
);
```

## Good to know

- **Imports.** `package:frosted_ui/frosted_ui.dart` holds every part and re-exports Flutter's widgets, ui_core (the
  `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`) and the text input types a field takes
  (`TextInputAction`, `TextInputType`, `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a page needs no
  other import. `FrostedGlyphs`
  are the icons Frosted draws, everyday ones among them (`book`, `settings`, `heart`, `star`, `edit`); for others
  add lucide_icons_flutter, the set they come from, import `package:lucide_icons_flutter/lucide_icons.dart` and name
  `LucideIcons.bookmark`.
- **The app and the host.** `FrostedApp` (or `FrostedApp.router`) mounts `FrostedHost` over its navigator; an app
  that keeps its `MaterialApp` (import `package:material_ui/material_ui.dart` rather than
  `package:flutter/material.dart`), a `CupertinoApp` or a bare `WidgetsApp` mounts `FrostedHost` in its `builder:`.
  The host picks the light or dark theme, holds the toasts, eases a change of theme or brightness and caps the text
  scale at 200%. Call `await frostedLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in the bundled faces.
  `FrostedHost.navigatorOf(context)` reaches the navigator over the whole app.
- **The shell.** `FrostedAppShell` puts its destinations (`FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home'))`, with a
  `selectedIcon` for the chosen one) in a floating glass tab bar at a phone's foot and in a sidebar from 1024 wide; pass the current one in `selectedIndex` and change it in `onDestinationSelected`. Each
  destination keeps its own stack of pages: a pushed page keeps the sidebar beside it while the tab bar steps away
  (`hideBarOnPush`), back pops it, and choosing the current destination again pops to its first page. `header` is the
  sidebar's top, often a `FrostedWordmark('Shelf', logo:)` (the app's name as written, beside its logo); `footer` is
  its foot; `navigatorKeys` lets the app push onto a destination from outside; `backBehavior` is ui_core's
  `RawBranchBackBehavior`. Toasts keep clear of the tab bar.
- **Pages and rows.** A `FrostedScaffold` is a top bar, a body and a `footer` for the page's buttons; `maxWidth`
  holds all three to one column. Where the page doesn't own the window's foot (over the tab bar, or at desktop width)
  the footer floats on a slab of the tab bar's glass. `FrostedAppBar(backLabel:)` names where back goes. Related rows
  stand in one glass panel (`FrostedRowGroup(hairlines: true)`); inputs sit in wells, recessed glass; menus, dialogs
  and sheets are raised slabs. Which row: a `FrostedListTile` is a record (title, `meta`, a trailing tag or amount),
  heard as one button with its own `action` a stop of its own, and `selected: true` marks the row open beside the
  list; a `FrostedSwitchRow` flips on a press anywhere and is heard as one switch named by the row; a
  `FrostedCheckRow` is one checkbox; a `FrostedValueRow` opens a page, its current value at the end; a
  `FrostedFormRow` is a labelled row of a form; a `FrostedPickerRow` opens a picker; a `FrostedKeyValue` is a fact in
  a `FrostedDescriptionList`. A row's name is its words and its status tag; a monogram that repeats its title stays out.
- **Row actions.** `FrostedSwipeActions` holds a row's actions (`FrostedSwipeAction`, `FrostedSwipeTone.destructive`
  for a delete) behind it; confirm a delete in a dialog. A pointer drags the row open as a finger swipes it, but
  nothing on screen says it slides, so on a desktop give the row a visible action for the same command too: a trailing
  menu or key.
- **Forms.** `FrostedTextFormField` is a Flutter `FormField`: in a `Form`, `validate()` shows its error under it,
  and `save()` and `reset()` reach it. `FrostedDateField`, `FrostedSelect`, `FrostedSwitch`, `FrostedSwitchRow`,
  `FrostedCheckbox`, `FrostedRadioGroup`, `FrostedSegmentedButton` and `FrostedSlider` keep their own value, as
  Material's controls do: they take `value`, `onChanged` and `errorText` from the app's state, the form passes them
  by, and the app puts them back itself, as the example's Cancel does. `FrostedFormField` is a frame, not a
  `FormField`: a label, help and an error around another control, which a screen reader then hears once, by that
  label. After a failed save, set the form's `autovalidateMode` to `AutovalidateMode.onUserInteraction` so each
  error clears as its field is put right. With a controller, a field's first value is the controller's text when it
  was last built, so `reset()` brings the typed words back: to clear a form after a save, reset it, then clear the
  controllers.
- **Dates and amounts.** `FrostedDateField` shows its day as "Nov 9, 2026" and opens Frosted's calendar;
  `RawWidgetsLocalizations.of(context).formatMediumDate(day)` writes the same, in the reader's language, and its
  `formatDecimal`, `formatPercent` and `formatTimeOfDay` write numbers, shares and times. Frosted's money parts
  (`FrostedAmount`, `FrostedMoney`, `FrostedAmountField`) print US dollars in Western digits: for another currency, hand the parts that
  take words your own.
- **Dialogs and toasts.** `FrostedDialog.show` raises a dialog over the whole app and completes with true when
  confirmed, false when declined and null when dismissed; a dialog of your own through `showFrostedDialog` pops its
  route with the answer. `FrostedToast.show(context, message, actionLabel:, onAction:)` offers an undo.
- **Labels.** A control's `label` is drawn (a button's words, a row's title, a field's `labelText`); a control that
  draws no words (an icon button, a switch alone, a slider) is named by its `semanticLabel`. A button takes a widget
  for its optional `icon`.
- **Words are Strings.** A button's label, a row's, a dialog's and a bar's title and a tab's name are Strings because
  Frosted sets them itself: the ink button holds the width its heavier pressed weight needs so a press never reflows
  the row, the bars, tabs and chips centre their words on the cap height, and each is what a screen reader says. What
  goes beside the words has its own slot (`leading`, `trailing`, `action`, a radio's `suffix`).
- **Keyboard and focus.** Every control takes a `focusNode` and `autofocus`; Tab moves on, Enter and Space act, the
  arrow keys move a slider and a rating, and a radio group or a one-at-a-time toggle group is one Tab stop whose
  arrows choose. While the keyboard holds a part its frost clears and its rim lights white, and by day it lifts a
  little; a pointer clears it a little. Focus is a quiet cue on pale glass (about 1.1:1 by day), clear on dark glass
  and the ink button (5:1 to 18:1 along the rim).
- **Contrast.** Words hold 4.5:1 on their glass (3:1 when large), by day and by night, focused or not. A chosen part's
  check, dot or tick stands 9.7:1 or more. An unchosen part at rest and an empty opening (an empty check, an unchosen
  radio, an off switch) stand 1.2:1 to 1.37:1 by day, under WCAG 1.4.11's 3:1: each shows by its lit rim and inner
  shade, and by its label.
- **Glass on the web.** Two parts blur what is behind them, each in its own clip: the navigation bar and the
  frost under the top bar. Tiles, sheets and menus are translucent without a blur, so a long page
  costs no blur, and the canvas's washes are painted once and cached.
- **Text size and motion.** Pages lay out up to 200% text and controls grow taller rather than cut their words. Every
  change of state eases from where it is, and Reduce Motion makes each a cut; dialogs and sheets ride ui_core's
  springs, with no overshoot.
- **Touch.** Targets are 40 px or more (ui_core's floor, WCAG 2.2's minimum); chips in a group reach into the room
  between them.
- **Languages and right to left.** Under a right-to-left `Directionality` every part mirrors; figures, times, keycaps, the wordmark and charts' time axes stay left to right. `FrostedApp` installs the words: give it
  `supportedLocales: RawWidgetsLocalizations.supportedLocales` for ui_core's words in 30 languages, Frosted's own
  (Send, Done, Try again, Notifications) in English, and the copy and paste menu's in each, so no
  `flutter_localizations` is needed. Under a `MaterialApp`, give it `localizationsDelegates:
  [RawWidgetsLocalizations.delegate, FrostedLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]`. To
  translate Frosted's words, extend `FrostedLocalizationsEn` and register a delegate for your locale, as the gallery's
  Arabic one does. The bundled faces carry Latin; Arabic, Hebrew, Chinese, Japanese, Hindi and Thai fall back to the
  platform's fonts.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. frosted_ui depends on ui_core
^1.0.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Bricolage Grotesque and DM Sans use the SIL Open Font License 1.1. Lucide
icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
