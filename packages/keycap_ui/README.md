# keycap_ui

Keycap is a design system for Flutter that draws an app's controls as keycaps on a mechanical keyboard: sculpted keys
that travel down when pressed, choices that latch, and lists and fields in wells cut into the case, across a full kit
of navigation, forms, lists, overlays and charts, in Keycap's classic colourway or one of your own, by day and by
night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/desktop_light.webp" width="72.7%" alt="Keycap on a 1024 × 768 desktop by day: the book list in a well cut into the case beside the open book's form, a cobalt Save key.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/phone_light.webp" width="25.2%" alt="Keycap on a 375 × 812 phone by day: the book list in a well with status tags, above a row of keys for the places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Keycap on a 1024 × 768 desktop by night: the same list and form on a dark keyboard case, legends lit.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/phone_dark.webp" width="25.2%" alt="Keycap on a 375 × 812 phone by night: the book list and the row of place keys on the dark case.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=keycap) · [API
reference](https://pub.dev/documentation/keycap_ui/latest/)

## Install

```sh
flutter pub add keycap_ui lucide_icons_flutter
```

## A first app

```dart
import 'package:keycap_ui/keycap_ui.dart';

void main() => runApp(
  const KeycapApp(
    home: KeycapScreen(
      topBar: KeycapAppBar(title: Text('Books')),
      body: KeycapListGroup(children: [KeycapListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`KeycapApp` is the whole app: Keycap's theme by day and by night, its case, its toasts, its page motion (the iOS
swipe back included), its words and each language's reading direction, with no other import. On Flutter 3.50 or later
a new project's `lib/main.dart` imports material_ui and builds a `MaterialApp`; replace it with this.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with two colourways, Keycap's own and one moulded in Shelf's teal, each with its
swatch. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Jotter, a notebook built only from Keycap's parts, then every part's page, by day and by night.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `KeycapApp`, `KeycapHost`, `KeycapPageRoute`, `KeycapPage`, `KeycapScaffold` (`.branches`), `KeycapDestination`, `KeycapScreen`, `KeycapAppBar`, `KeycapPageTitle`, `KeycapSectionHeader`, `KeycapSplitView`, `KeycapNavigationBar`, `KeycapNavigationRail`, `KeycapSideNavigation`, `KeycapTabBar`, `KeycapMenuBar`, `KeycapToolbar`, `KeycapBreadcrumb`, `KeycapPagination`, `KeycapPageDots`, `KeycapStepProgress`, `KeycapCommandPalette`, `showKeycapCommandPalette` |
| Forms | `KeycapButton` (`.modifier`, `.accent`, `.text`), `KeycapIconButton`, `KeycapShortcut`, `KeycapSplitButton`, `KeycapLink`, `KeycapLegendKey`, `KeycapField`, `KeycapFieldLabel`, `KeycapFieldMessage`, `KeycapTextField`, `KeycapPasswordField`, `KeycapSearchField`, `KeycapOtpField`, `KeycapInputGroup`, `KeycapCombobox`, `KeycapTagInput`, `KeycapSelect`, `KeycapCheckbox`, `KeycapRadioGroup`, `KeycapRadio`, `KeycapSwitch`, `KeycapSwitchListTile`, `KeycapSegmentedButton`, `KeycapToggleGroup`, `KeycapChip`, `KeycapSlider`, `KeycapRangeSlider`, `KeycapStepper`, `KeycapRating`, `KeycapWheelPicker`, `KeycapColorPicker`, `KeycapDropZone`, `KeycapDatePicker`, `KeycapDateRangePicker`, `KeycapTimePicker`, `KeycapCalendar` |
| Lists and data | `KeycapListGroup`, `KeycapListTile`, `KeycapSwipeActions`, `KeycapReorderableList`, `KeycapTable`, `KeycapDataTable`, `KeycapDescriptionList`, `KeycapTree`, `KeycapCard`, `KeycapWell`, `KeycapPanel`, `KeycapCap`, `AnimatedKeycapCap`, `KeycapDisclosure`, `KeycapDivider`, `KeycapMedia`, `KeycapCarousel`, `KeycapScrollArea`, `KeycapRefresh`, `KeycapAvatar`, `KeycapAvatarGroup`, `KeycapKbd` |
| Overlays | `KeycapDialog`, `showKeycapDialog`, `KeycapSheet`, `showKeycapBottomSheet`, `KeycapSideSheet`, `showKeycapSideSheet`, `KeycapActionSheet`, `showKeycapActionSheet`, `KeycapMenu`, `KeycapContextMenu`, `KeycapPopover`, `KeycapHoverCard`, `KeycapTooltip` |
| Feedback | `KeycapToaster`, `showKeycapToast`, `KeycapTag`, `KeycapBadge`, `KeycapBanner`, `KeycapStatusView`, `KeycapEmptyState`, `KeycapProgressBar`, `KeycapSpinner`, `KeycapSkeleton`, `KeycapMeter`, `KeycapTimeline` |
| Charts | `KeycapLineChart`, `KeycapBarChart`, `KeycapAreaChart`, `KeycapDonutChart`, `KeycapSparkline` |

## Colour

Keycap's own colours are the default: Classic, cool grey alphas (the letter keys), slate modifiers and a cobalt key
on a pale case by day and the same keyboard in low light by night (`KeycapThemeData.light()` and
`KeycapThemeData.dark()`, or `KeycapThemeData.of(brightness)`), which `KeycapApp` and `KeycapHost` use when you
give no theme.

**Your own.** `KeycapThemeData.from(brightness:, accent:, alpha:, modifier:, ground:)` moulds the accent key in your
colour as given, its legend white or ink, whichever stands further from it, tints the letter keys and the modifiers
toward yours at the classic keyboard's tones and sets the case in `ground` as given, its wells, pages and words
following it. `typeface: RawTypeface(family: ..., capHeight: ...)` sets another face. Hand the
two to the app:

```dart
KeycapApp(
  theme: KeycapThemeData.from(
    brightness: Brightness.light,
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
  ),
  darkTheme: KeycapThemeData.from(
    brightness: Brightness.dark,
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
  ),
  home: const KeycapScreen(
    topBar: KeycapAppBar(title: Text('Books')),
    body: KeycapListGroup(children: [KeycapListTile(title: Text('Stoner'))]),
  ),
)
```

The status tones (info, success, warning, danger) stay apart from one another in every theme, and a note's ink stays
apart from the accent's words, so a note never reads as a link or a choice; with a green key a success shares its hue.

**A palette picker.** A picker is a `KeycapListGroup` of `KeycapListTile`s, one a colourway, each with
`leading: KeycapPaletteSwatch(palette)`, as the example's settings do: a `RawNamedPalette` holds an `id` to store,
a `label` to show and `swatchesFor(brightness)`, its accent key, a modifier and an alpha, which the swatch draws as a
key's square banded in those three, edged so it shows on every ground by day and by night. The
[docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/) has five more colourways as
code to copy: retro, sage, rose, lilac and ocean.

## Make it yours

Every value Keycap draws is open. The theme carries the look's signature options, each part's slot in the theme and
its `style:` carry the rest, and a widget goes wherever words do. Left alone, Keycap draws as it always has; nothing
an app passes is held to a band or moved to meet a rule.

- **Light and dark.** `KeycapApp(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new brightness or theme moves on a calm spring: every colour eases to it.
- **Density.** `RawDensity.standard` (48 px keys), `.comfortable` (44) and `.compact` (40); `KeycapDensity` is the
  same type under Keycap's name. `KeycapApp(density:)` sets it for the themes the app builds; a
  `theme` or `darkTheme` you give keeps its own, and `KeycapThemeData.light(density:)` and its kin take it too. Left
  null it follows the platform, as `VisualDensity.adaptivePlatformDensity` does. The theme's `tapTargets`
  (`RawTapTargets.fallback`: 40 for a finger, 24 for a pointer) set the least target.
- **Profile.** `profile:` sets every cap's walls and top: `KeycapProfile.classic` (the default: a sliver of side wall,
  the most of the front, the top scooped across), `.lowSculpted`, `.oem`, `.sa` (tall, the top a bowl), `.dsa`,
  `.xda` (wide and low) or `.chiclet` (a laptop's flat keys). `KeycapProfile(side:, back:, front:, least:, most:,
  dish:)` makes your own: each wall a share of the cap's height, held between `least` and `most` when given, the top
  `KeycapDish.cylindrical`, `.spherical` or `.flat`.
- **Legends.** `legend:` prints a key button's words `KeycapLegendPlacement.centred` (the default), `.topStart` (as a
  keyboard's letters are) or `.bottomStart` (as its modifiers are).
- **Finish.** `finish:` sets the plastic on every cap's top: `KeycapFinish.smooth` (the default), `.pbt` (a fine matte
  grain), `.abs` (a gloss across the top) or any `KeycapFinish(sheen:, grain:)`.
- **Backlight.** `backlight:` lights `KeycapBacklight.accent` (the accent key's foot by night, the default), `.off`,
  `.under` (every key's foot) or `.legends` (through every legend), in the colourway's light or any `color`, at any
  `strength`. The platform's high contrast turns it off.
- **Corners.** `shapeScheme:` gives every cap, well and panel its corners: `keycapShapeScheme` is 6 for a small key, 8
  for a key or a field, 12 for a well and 16 for a panel, all round; any `RawShapeScheme` moves them all, its corners in
  any of ui_core's `RawCornerStyle`s (`.round`, `.continuous`, `.bevel`, `.notch`, `.step`, `.concave`). A style's
  `shape:` takes any `OutlinedBorder` for one part: `StadiumBorder()` for a round key.
- **Your own face.** `KeycapThemeData.from(typeface: RawTypeface(family:, package:, capHeight:, fallback:))` sets the
  type in an app's face (`KeycapTextTheme.rubik` is Keycap's own): `capHeight` (its cap height over its units per em)
  centres every legend on its capitals, and its letters fall back to `fallback`. `KeycapTheme` hands the face to
  ui_core's `RawTypefaceScope`, so a part of an app's own finds it there.
- **Glyphs.** Every glyph a part draws (the chevrons, a check, a close, a search, an empty state's mark) is drawn by
  role from `glyphs:`, ui_core's `RawGlyphs`; `KeycapThemeData.lucide` is the default.
  `glyphs: KeycapThemeData.lucide.merge(RawGlyphs({RawGlyph.close: (context) => const Text('×')}))` swaps a few, and
  `KeycapGlyph` names the look's own roles (`.empty`, `.offline`, `.dateRange`, `.rating`, `.retry`).
- **Motion.** `motion: KeycapMotion(press:, release:, latch:, colour:, panel:, sheet:, theme:)` sets each token as
  ui_core's `RawMotion`, a spring or a time on a curve; `KeycapMotion.standard` (critically damped springs, a key
  down within about 120 ms) is Keycap's and `.off` lands every part at once. A part's `style: KeycapStyle(motion:)`
  runs its own, and Reduce Motion or a `RawMotionScope` turns them off.
- **Your own tokens.** `extensions: RawThemeExtensions([MyBrand(...)])` carries an app's own values in the theme,
  lerped with it; `KeycapTheme.of(context).extension<MyBrand>()` reads one back.
- **One part, or one subtree.** Every part has a slot on the theme (`buttonStyle`, `selectStyle`, `wellStyle`,
  `treeStyle` and the rest) and takes a `KeycapStyle` of its own: on a key, `fill` moulds its top (the walls shaded
  from it), `foreground` prints its legend, `edge` and `side` draw its edge, `overlay` tints it, `shape`,
  `borderRadius` and `corners` give its outline, `depth` sets how tall its walls stand and how far it travels (0 is
  a flat key) and `shadows` cast its own shadow on the case; `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  `alignment`, `textStyle`, `iconSize`, `iconColor`, `backgroundBuilder`, `foregroundBuilder`, `mouseCursor`,
  `tapTargetSize` and `motion` reach the parts that draw them, and each part's doc names the slots it reads.
  `KeycapButton.styleFrom(fill:, foreground:, ...)` builds one from plain values with a key's state tones
  (`KeycapStateTones`: a press sinks the face a shade, a hover leaves it). A part reads its own `style` first, then its part theme, then the theme, then Keycap's
  own. `KeycapTheme(data: KeycapThemeData.dark())` restyles one subtree (`AnimatedKeycapTheme` eases between two),
  and `KeycapTheme.of(context)` reads the theme in scope. `KeycapCap`, `KeycapWell` and `KeycapPanel` are public,
  for a part of your own in the look.
- **Words and pictures.** Every label, title and message takes a widget: a `Text` is set in the part's type and
  centred on its capitals, any other widget is laid out as given, and a `semanticLabel` names it for a screen reader.
  Fields take `label:`, `hint:`, `helper:` and `error:` widgets beside their strings; `KeycapTree`,
  `KeycapReorderableList` and `KeycapRadioGroup` take an `itemBuilder`; `KeycapAvatar` and `KeycapMedia` take any
  `ImageProvider` as `image:`. A phone's bar, the rail, an avatar and the calendar cap how far the reader's text size
  grows them (`maxTextScale`, 1.3 and 2); null lets them grow in full.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:keycap_ui/keycap_parts.dart`, the shared helpers; use `keycap_ui.dart` everywhere else. Both libraries follow
  semver: a change that breaks either comes only in a major release.
- **Pages.** `KeycapApp` pushes every page on a `KeycapPageRoute`: a pushed page comes a short way in from the
  reading end and settles while the page beneath steps back and dims, and on iOS a page still pops with a swipe from
  the leading edge. Under another app, give its `pageRouteBuilder` a `KeycapPageRoute`; a router or a
  `Navigator.pages` list takes `KeycapPage`.

### Sizes and shapes

A part reads every slot of its style it draws: `fixedSize`, `minimumSize` and `maximumSize` size its face (a choice's
key, a switch's slot, a key's height, a tag, a slider's cap, a spinner; a maximum caps a panel or a dialog), `shape`,
`borderRadius` and `corners` outline it, and `side`, `padding`, `textStyle`, `iconSize`, `depth` and `shadows` set the
rest. `style:` wins over the theme's slot, which wins over Keycap's own. `checkboxStyle`, `radioStyle` and
`switchStyle` size and shape each choice apart, over `toggleStyle`, which holds all three. A face drawn small keeps a
touch target of 40 round it (`tapTargetSize` may raise it, never lower it), and a part's documentation names any slot
it can't apply. Under a shape an app gives a well, the fills nested in it run concentric: a list group's chosen row and
its focus band, a `KeycapMedia` picture, a disclosure's head and a switch's slot round its key take the well's radius
less their inset, unless the nested part's own `style:` gives a shape. `density:` moves every key's height at once (48
is Keycap's at `RawDensity.standard`; `RawDensity(vertical: 1)` is 52). Through the theme, for every part of a kind:

```dart
final theme = KeycapThemeData.dark().copyWith(
  density: const RawDensity(vertical: 1),
  checkboxStyle: const KeycapStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(28)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
    ),
  ),
  switchStyle: const KeycapStyle(
    fixedSize: WidgetStatePropertyAll(Size(64, 32)),
  ),
);
```

Or on one part, over the theme:

```dart
KeycapButton.accent(
  style: const KeycapStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(56)),
  ),
  onPressed: () {},
  child: const Text('Save'),
)
```

### Six presets

Six starting points, built with the API above alone, each leaning on different options so that between them every
profile's dish, legend placement, finish and backlight shows; the example app carries them in
`example/lib/presets/keycap_presets.dart`. Each is a style and a palette: the style, a
`KeycapThemeData Function(KeycapColors colors, Brightness brightness)`, sets everything but the colours on whatever
colours it is given, and the palette, a `KeycapColors Function(Brightness brightness)`, gives the preset's own, its
case (`KeycapColors.from(ground:)`) and its light (`colors.backlight`) among them. `retroStyle(retroPalette(b), b)`
is Retro whole; `retroStyle(studioPalette(b), b)` wears Retro's caps in Studio's colours. Copy the one nearest your
brand and change what you like.

- **Studio**: a graphite key among warm-white caps on a stone case, wide low caps with a shallow bowl, a matte grain,
  continuous corners, no backlight. Slender: 44 high keys, 22 choices, a 48 by 24 switch.
- **Arcade**: a gaming board, dark by day and by night (its colours are its identity): charcoal caps and black
  modifiers on a near-black case, a magenta key, round-topped caps alike on every side, a gloss, and a magenta light
  through every legend, by night also in the seam under every key, the magenta key brightest. Big buttons: a 28
  checkbox rounded as an arcade button is, a 28 radio, a 64 by 32 switch.
- **Console**: an amber key on cool-grey caps in a slate case, tight controls, low sculpted caps with their words at the
  foot's start, bevelled corners, by night the amber key lit round its foot. 40 high keys, 20 choices, a 44 by 22
  switch.
- **Retro**: an early computer's board, beige letter keys, warm grey modifiers and a brick-red key in a putty case, tall
  round-topped caps with their words at the top's start, a matte grain, small corners. Tall: 52 high keys, 26
  choices, a 60 by 30 switch.
- **Low profile**: a laptop's flat keys, white in a silver case by day and in a graphite one by night, a green key, a
  gloss, rounder corners and, by night, every legend lit through in white. A 22 checkbox in a laptop key's squircle,
  a 22 radio, a 50 by 26 switch.
- **Typewriter**: round keys and rimmed bars of cream enamel in a nickel ring on a sand case, sepia modifiers and a red
  key, flat printed tops, shallow travel. The ring is metal in any palette.

```dart
/// Studio: a quiet desk. Wide, low caps with a shallow bowl, a fine matte
/// grain, smooth continuous corners and no backlight. Slender parts: 44 high
/// keys, a 22 checkbox and radio and a 48 by 24 switch.
KeycapThemeData studioStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: RawDensity.comfortable,
      profile: KeycapProfile.xda,
      finish: KeycapFinish.pbt,
      backlight: KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(48, 24)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          style: RawCornerStyle.continuous,
          extraSmall: 7,
          small: 10,
          medium: 14,
          large: 18,
          extraLarge: 18,
        ),
      ),
    );

/// Studio's graphite key among warm-white caps on a stone case.
KeycapColors studioPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFD8D2C6) : const Color(0xFF34373C),
    alpha: const Color(0xFFF4EFE6),
    modifier: const Color(0xFFB9B2A6),
    ground: night ? const Color(0xFF25231F) : const Color(0xFFD8D2C6),
  );
}

/// Arcade: a gaming board. Round-topped caps alike on every side, a gloss,
/// roomy controls; the light through every legend, and by night in the seam
/// under every key, the accent key brightest. Big buttons: a 28 checkbox
/// rounded as an arcade button is, a 28 radio and a 64 by 32 switch.
KeycapThemeData arcadeStyle(KeycapColors colors, Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapThemeData(
    colors: colors,
    density: RawDensity.comfortable,
    profile: KeycapProfile.dsa,
    finish: KeycapFinish.abs,
    backlight: KeycapBacklight(
      mode: night ? KeycapBacklightMode.full : KeycapBacklightMode.legends,
      strength: night ? 0.85 : 0.6,
      glow: KeycapGlow.seam,
    ),
    checkboxStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(28)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
      ),
    ),
    radioStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(28)),
    ),
    switchStyle: const KeycapStyle(
      fixedSize: WidgetStatePropertyAll(Size(64, 32)),
    ),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 8,
        small: 12,
        medium: 16,
        large: 20,
        extraLarge: 24,
      ),
    ),
  );
}

/// Arcade's colours, its identity, dark by day and by night: charcoal caps
/// and black modifiers on a near-black case, a magenta key and a magenta
/// light.
KeycapColors arcadePalette(Brightness brightness) =>
    KeycapColors.from(
      brightness: Brightness.dark,
      accent: const Color(0xFFD81B7A),
    ).copyWith(
      ground: const Color(0xFF121318),
      well: const Color(0xFF0B0C10),
      page: const Color(0xFF0F1014),
      pagePressed: const Color(0xFF1B1D23),
      pageSelected: const Color(0xFF26282F),
      panel: const Color(0xFF1D1F25),
      backlight: const Color(0xFFFF3FB4),
      alpha: const KeycapCapColors(
        top: Color(0xFF2B2D33),
        wall: Color(0xFF212328),
        front: Color(0xFF17181C),
        legend: Color(0xFFF2F3F6),
      ),
      modifier: const KeycapCapColors(
        top: Color(0xFF1A1B1F),
        wall: Color(0xFF141518),
        front: Color(0xFF0D0E10),
        legend: Color(0xFFD8DAE0),
      ),
    );

/// Console: tight controls, low sculpted caps with their words at the
/// foot's start as a keyboard's modifiers, bevelled corners and, by night,
/// the accent key lit round its foot. 40 high keys, a 20 checkbox and radio
/// and a 44 by 22 switch.
KeycapThemeData consoleStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: RawDensity.compact,
      profile: KeycapProfile.lowSculpted,
      legend: KeycapLegendPlacement.bottomStart,
      finish: const KeycapFinish(sheen: 0.3, grain: 0.3),
      backlight: brightness == Brightness.dark
          ? const KeycapBacklight(strength: 0.8)
          : KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(20)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(20)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(44, 22)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          style: RawCornerStyle.bevel,
          extraSmall: 4,
          small: 5,
          medium: 8,
          large: 10,
          extraLarge: 10,
        ),
      ),
    );

/// Console's amber key and amber light on cool-grey caps in a slate case.
KeycapColors consolePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final amber = night ? const Color(0xFFFFB238) : const Color(0xFFE08A00);
  return KeycapColors.from(
    brightness: brightness,
    accent: amber,
    alpha: const Color(0xFFE3E7EC),
    modifier: const Color(0xFF56606B),
    ground: night ? const Color(0xFF15191E) : const Color(0xFFB8C0CA),
  ).copyWith(backlight: amber);
}

/// Retro: tall round-topped caps with their words at the top's start, a
/// matte grain, small corners and no backlight. Tall parts: 52 high keys, a
/// 26 checkbox and radio and a 60 by 30 switch.
KeycapThemeData retroStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      density: const RawDensity(vertical: 1),
      profile: KeycapProfile.sa,
      legend: KeycapLegendPlacement.topStart,
      finish: KeycapFinish.pbt,
      backlight: KeycapBacklight.off,
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(26)),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(26)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(60, 30)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 3,
          small: 4,
          medium: 6,
          large: 8,
          extraLarge: 8,
        ),
      ),
    );

/// Retro's early computer: beige letter keys, warm grey modifiers and a
/// brick-red key in a putty case.
KeycapColors retroPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFE07A5F) : const Color(0xFFB4452F),
    alpha: const Color(0xFFE9DFC8),
    modifier: const Color(0xFF8C8478),
    ground: night ? const Color(0xFF2A2722) : const Color(0xFFD6CCB5),
  );
}

/// Low profile: a laptop's flat keys, a gloss, rounder corners and every
/// legend lit through. A 22 checkbox in a laptop key's smooth squircle, a 22
/// radio and a 50 by 26 switch.
KeycapThemeData lowProfileStyle(KeycapColors colors, Brightness brightness) =>
    KeycapThemeData(
      colors: colors,
      profile: KeycapProfile.chiclet,
      finish: KeycapFinish.abs,
      backlight: const KeycapBacklight(
        mode: KeycapBacklightMode.legends,
        strength: 0.9,
      ),
      checkboxStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
        shape: WidgetStatePropertyAll(
          RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(7)),
          ),
        ),
      ),
      radioStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(22)),
      ),
      switchStyle: const KeycapStyle(
        fixedSize: WidgetStatePropertyAll(Size(50, 26)),
      ),
      shapeScheme: const RawShapeScheme(
        corners: RawCornerScale(
          extraSmall: 8,
          small: 10,
          medium: 14,
          large: 18,
          extraLarge: 18,
        ),
      ),
    );

/// Low profile's laptop: white keys in a silver case by day, a graphite one
/// by night, a green key and, by night, a white light.
KeycapColors lowProfilePalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final colors = KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF23864F) : const Color(0xFF1E8A4C),
    alpha: const Color(0xFFF4F5F7),
    ground: night ? const Color(0xFF2B2E33) : const Color(0xFFE2E5E9),
  );
  return night ? colors.copyWith(backlight: const Color(0xFFFFFFFF)) : colors;
}

/// Typewriter: round keys and rimmed bars in a nickel ring, flat printed
/// tops, shallow travel and no backlight. The ring is metal in any palette.
KeycapThemeData typewriterStyle(KeycapColors colors, Brightness brightness) {
  final night = brightness == Brightness.dark;
  // Every key sits in a nickel ring: metal walls round an enamel top, the
  // back catching the light.
  final ring = night ? const Color(0xFF7E8186) : const Color(0xFFB4B6B9);
  final ringBack = night ? const Color(0xFF9A9DA2) : const Color(0xFFD2D4D7);
  final ringFront = night ? const Color(0xFF5F6267) : const Color(0xFF8F9296);
  KeycapCapColors rimmed(KeycapCapColors cap) =>
      cap.copyWith(wall: ring, back: ringBack, front: ringFront);
  const key = KeycapStyle(shape: WidgetStatePropertyAll(TypewriterKeyBorder()));
  return KeycapThemeData(
    colors: colors.copyWith(
      alpha: rimmed(colors.alpha),
      modifier: rimmed(colors.modifier),
      accent: rimmed(colors.accent),
      danger: rimmed(colors.danger),
    ),
    // The ring as wide all round, shallow, the top flat.
    profile: const KeycapProfile(
      side: 0.08,
      back: 0.08,
      front: 0.1,
      most: (side: 3.5, back: 3.5, front: 4.5),
      dish: KeycapDish.flat,
    ),
    backlight: KeycapBacklight.off,
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        style: RawCornerStyle.round,
        extraSmall: 8,
        small: 10,
        medium: 12,
        large: 16,
        extraLarge: 16,
      ),
    ),
    buttonStyle: key,
    modifierButtonStyle: key,
    accentButtonStyle: key,
    iconButtonStyle: key,
    toggleStyle: key,
  );
}

/// Typewriter's cream enamel keys, sepia modifiers and a red key on a sand
/// case.
KeycapColors typewriterPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return KeycapColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFE5675C) : const Color(0xFFB3261E),
    alpha: const Color(0xFFF3E9D2),
    modifier: const Color(0xFF6B5B4B),
    ground: night ? const Color(0xFF2E271D) : const Color(0xFFD5C4A1),
  );
}

/// A typewriter's key: round where the key is about square (an icon, a
/// latch, a switch's knob), a bar with rounded ends where it is wider.
class TypewriterKeyBorder extends OutlinedBorder {
  /// A typewriter key whose bars round their ends by [radius].
  const TypewriterKeyBorder({super.side, this.radius = 10});

  /// The bars' corner radius.
  final double radius;

  OutlinedBorder _at(Rect rect) => rect.width <= rect.height * 1.45
      ? CircleBorder(side: side)
      : RoundedRectangleBorder(
          side: side,
          borderRadius: BorderRadius.circular(radius),
        );

  @override
  TypewriterKeyBorder copyWith({BorderSide? side}) =>
      TypewriterKeyBorder(side: side ?? this.side, radius: radius);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _at(rect).getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      _at(rect).paint(canvas, rect, textDirection: textDirection);

  @override
  TypewriterKeyBorder scale(double t) =>
      TypewriterKeyBorder(side: side.scale(t), radius: radius * t);

  @override
  bool operator ==(Object other) =>
      other is TypewriterKeyBorder &&
      other.side == side &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(side, radius);
}

final app = KeycapApp(
  theme: retroStyle(retroPalette(Brightness.light), Brightness.light),
  darkTheme: retroStyle(retroPalette(Brightness.dark), Brightness.dark),
  home: const KeycapScreen(body: Text('Jotter')),
);
```

## Good to know

- **Imports.** `package:keycap_ui/keycap_ui.dart` holds every part and re-exports Flutter's widgets and ui_core
  (`RawForm`, the `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), `KeycapApp` included, so an app
  needs no other import. Keycap draws Lucide's icons: name them from
  `package:lucide_icons_flutter/lucide_icons.dart` (`LucideIcons.bookOpen`).
- **The app and the host.** `KeycapApp` is a `WidgetsApp` with Keycap installed, as `CupertinoApp` is Cupertino's:
  it mounts a `KeycapHost` over its navigator, which picks the light or dark theme, paints the case, gives an app's
  own text Keycap's ink, holds the toasts and eases a change of theme or appearance. Dialogs and sheets need no mount
  of their own: each rises on the navigator's overlay in the theme it was raised in. Under a `MaterialApp`, a
  `CupertinoApp` or a bare `WidgetsApp`, put a `KeycapHost` in its `builder:`. Call
  `await keycapLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the web never
  shows Rubik's fallback.
- **The shell.** `KeycapScaffold` puts its destinations (`KeycapDestination`s) in a row of keys at a phone's foot, in
  a rail down the start from 600 wide and in a side column from 1024, with the app's `header` at its head
  (`KeycapScaffold.modeFor` says which); pass the current one in `selectedIndex` and change it in
  `onDestinationSelected`. `KeycapScaffold.branches` keeps a stack for each destination: a pushed page keeps the rail
  or the side column while the phone's row steps away (`hideBarOnPush`), back pops it, and choosing the current
  destination again pops to its first page; `navigatorKeys` pushes onto a destination from outside it or pops it to its
  first page. Each branch's builder makes that destination's first page once; keep app state above the shell. Toasts
  keep clear of the row. A screen reader hears the destinations as tabs, the current one selected.
- **Pages and rows.** A `KeycapScreen` is a top bar, a body in the page's margins as wide as `maxWidth` at most, and
  an optional `footer` of keys on the body's column. A list is a `KeycapListGroup` of rows in a well, a recessed panel
  cut into the case; a `KeycapListTile`'s `onTap` pushes its page (on a `KeycapPageRoute` under `KeycapApp`), and the pushed page's
  bar has its way back, as do Escape and the back gesture. A row's name reads its tag: "Piranesi, Susanna Clarke, To read".
  `selected: true` marks the row whose item is open beside the list, and a row's trailing menu keeps its own node.
- **Row actions.** `KeycapSwipeActions` holds a row's commands behind it; confirm a delete in a dialog. A pointer
  drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the row a
  visible action for the same command too: a trailing menu or key.
- **Keys.** `KeycapButton` is a light key for a neutral action, `.modifier` a darker key for a secondary one,
  `.accent` the coloured key for the screen's main action, `.text` words printed on the case with no key under them,
  and `KeycapIconButton` a square key that latches when `isSelected`. With `isDestructiveAction: true` the accent key is
  the danger key a confirming dialog ends with; on a page a destructive `KeycapButton` keeps its plastic and prints its
  words in the danger colour. A key that does nothing (`onPressed: null`) stands as a level, matte plate faded toward
  the case, and a coloured key goes neutral first.
- **Forms.** Keycap has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on submit, as
  Flutter's `Form` does with `TextFormField`. `KeycapTextField` takes `validator`, `onSaved` and `autovalidateMode`,
  so the form's validate, save and reset reach it: each error shows under its field, the well's edge turns the danger
  colour, the first wrong field takes focus and a screen reader hears how many need attention; after that the errors
  follow the typing. Pre-fill it with a `controller`. `KeycapSelect`, `KeycapDatePicker`, `KeycapSwitch`,
  `KeycapCheckbox`, `KeycapRadioGroup`, `KeycapRadio`, `KeycapSegmentedButton`, `KeycapStepper` and `KeycapSlider` keep their own
  value: they take `value`, `onChanged` and (most) `errorText` from the app's state, the form passes them by, and the
  app puts them back itself, as the example's Cancel does. A control with no field of its own (a switch, a segmented
  row, a stepper) takes its label and help from `KeycapField`, and a switch, a checkbox or a radio keeps its own size
  at the field's start, as Material's do. `autovalidateMode: AutovalidateMode.onUserInteraction` checks a field from
  its first change. To clear a form after a save, call its `reset()` and then clear the controllers. Every field takes
  its column's width.
- **Dates.** `KeycapDatePicker` takes a null day for "not yet", raises the month and writes the day as
  `KeycapFormat.date` does ("Nov 14, 2026" in English).
- **Dialogs and toasts.** A `KeycapDialog` is a panel over the keyboard, its keys at its foot with the main one last;
  they pop the route with the answer, which `showKeycapDialog` returns, and Escape, the barrier and the back gesture
  return null. Focus goes back where it was. `showKeycapToast` says what happened, and stays 4 seconds at least (10 with an action key) so it can be
  read and its key reached.
- **Labels.** A part's `label` or `labelText` is the words it draws; `semanticLabel` is a name only a screen reader
  hears. A few spoken names keep ui_core's: a split key's
  `menuLabel`, a tag input's `deleteLabel`, a range slider's `startLabel` and `endLabel`. A segmented button or a
  toggle group has no label of its own, as Material's `SegmentedButton` has none: `KeycapField(labelText:)` draws one
  over it and names the group with it. A glyph beside words, a tag and a person's monogram grow with the reader's
  text. Words read at WCAG AA on every key, well and panel, by day and by night, in every colourway.
- **Keyboard and focus.** Keyboard focus is the keyboard's own backlight: a band of light round a focused key's foot,
  and a lit band inside a field's well. Tab reaches each control; a radio group, a one-choice segmented button and a
  one-at-a-time toggle group are one Tab stop each, whose arrows choose, as Flutter's `RadioGroup` does. A screen
  reader hears a checkbox, a radio and a switch as Flutter's own, and a latching key as a selected button. Dialogs and
  sheets keep focus inside and give it back to the key that opened them.
- **Touch and motion.** Every control takes at least 40 by 40, for a finger and a pointer alike (ui_core's floor).
  Every key travels on a short, calm spring that settles without a bounce, a press within 150 ms; under Reduce Motion every spring is
  critically damped.
- **Text size.** At 200% text keys and rows grow rather than cut their words.
- **Languages and right to left.** In a right-to-left locale keys, menus, charts and the side column read from the
  right. `KeycapApp` carries ui_core's words and each language's reading direction: give it
  `supportedLocales: RawWidgetsLocalizations.supportedLocales` for the controls' own words (a pager's "next page", a
  tag's "remove", a search's "no results") in ui_core's 30 languages, Arabic and Hebrew right to left, and your own
  delegates in `localizationsDelegates`. Figures follow the locale: dates, times, number fields,
  chart scales and a meter's percentage write the reader's digits, Arabic-Indic in Arabic.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. keycap_ui depends on ui_core
^1.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Rubik uses the SIL Open Font License 1.1. Lucide icons use the ISC license
(with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
