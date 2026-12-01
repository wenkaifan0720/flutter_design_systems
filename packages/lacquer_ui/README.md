# lacquer_ui

Lacquer is a design system for Flutter in Art Deco lacquer, black and red lacquer, eggshell and shagreen strung with
brass as its only line: cards and dialogs step twice at each corner inside a double brass border that holds their
ornament, buttons, chips and fields stay square with a brass trim at the rim, and keyboard focus is inlaid in brass
inside the part rather than a ring, across a full kit of navigation, forms, lists, overlays and charts, by night and
by day, in Laque noire or a lacquer of your own.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_light.webp" width="72.7%" alt="Lacquer on a 1024 × 768 desktop by day: Folio's library on sycamore, a side column of places, the book being read framed in brass lines, red tabs.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_light.webp" width="25.2%" alt="Lacquer on a 375 × 812 phone by day: the book being read framed in brass lines, red tabs and the reading list, above a bar of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Lacquer on a 1024 × 768 desktop by night: the same library in black lacquer, brass lines round its cards, a brass button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/lacquer_ui/screenshots/phone_dark.webp" width="25.2%" alt="Lacquer on a 375 × 812 phone by night: the framed book, the tabs and the list in black lacquer and brass, above a bar of places.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=lacquer) · [API reference](https://pub.dev/documentation/lacquer_ui/latest/)

## Install

```sh
flutter pub add lacquer_ui
```

## A first app

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

void main() => runApp(
  const LacquerApp(
    home: LacquerScreen(
      topBar: LacquerAppBar(title: Text('Library')),
      body: LacquerListTile(title: Text('Stoner')),
    ),
  ),
);
```

`LacquerApp` is the whole app: Lacquer's theme by night and by day, its page change, its toasts, its words and each
language's reading direction, with no other import. On Flutter 3.50 or later a new project's `lib/main.dart` imports
material_ui and builds a `MaterialApp`; replace it with this. Under an app of another kind, put `LacquerHost` in its
`builder:`.

`example/lib/main.dart` grows this into a small app of three places to copy from: a list, a book's page, a form with a
date and a switch row, and settings with Laque noire and a lacquer of the app's own, each with its swatch. `example/lib/gallery.dart` (`flutter run
-t lib/gallery.dart`) is Folio, a reading log and the app in the pictures (its Library): the Overview, the Library, a
book's page, the form that adds one (and the same form with an error), Notes, Settings, removing a book, moving it to
another shelf and the reader's progress in charts. The Overview ends in a page for every group of parts and the
Inventory. Folio speaks English and Arabic: `?lang=ar` (or `?dir=rtl`) opens it in Arabic, right to left.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `LacquerApp`, `LacquerHost`, `LacquerPageRoute`, `LacquerPage`, `LacquerScaffold` (`.branches`), `LacquerScreen`, `LacquerAppBar`, `LacquerNavigationBar`, `LacquerNavigationRail`, `LacquerNavigationDrawer`, `LacquerTabBar`, `LacquerBreadcrumb`, `LacquerPagination`, `LacquerStepProgress`, `LacquerPageDots`, `LacquerMenuBar`, `LacquerCommandPalette` |
| Forms | `LacquerButton` (`.primary`, `.text`), `LacquerIconButton`, `LacquerButtonGroup`, `LacquerToggleGroup`, `LacquerSplitButton`, `LacquerLink`, `LacquerKbd`, `LacquerTextField`, `LacquerTextArea`, `LacquerSearchField`, `LacquerPasswordField`, `LacquerInputGroup`, `LacquerOtpField`, `LacquerNumberField`, `LacquerSelect`, `LacquerCombobox`, `LacquerTagInput`, `LacquerFileDrop`, `LacquerField`, `LacquerCheckbox`, `LacquerCheckboxListTile`, `LacquerRadio`, `LacquerRadioGroup`, `LacquerPaletteSwatch`, `LacquerSwitch`, `LacquerSwitchListTile`, `LacquerChip`, `LacquerChipGroup`, `LacquerSegmentedButton`, `LacquerSlider`, `LacquerRangeSlider`, `LacquerRating`, `LacquerDatePicker`, `LacquerDateRangePicker`, `LacquerTimeField`, `LacquerCalendar`, `LacquerWheelPicker`, `LacquerTimePicker`, `LacquerColorPicker` |
| Lists and data | `LacquerCard`, `LacquerListTile`, `LacquerListGroup`, `LacquerSectionHeader`, `LacquerDisclosure`, `LacquerDisclosureGroup`, `LacquerTable`, `LacquerDataTable`, `LacquerDivider`, `LacquerScrollArea`, `LacquerSplitView`, `LacquerCarousel`, `LacquerReorderableList`, `LacquerSwipeRow`, `LacquerPullToRefresh`, `LacquerTree`, `LacquerTimeline`, `LacquerAvatar`, `LacquerAvatarGroup`, `LacquerMedia`, `LacquerDescriptionList`, `LacquerFrameBand`, `LacquerFan`, `LacquerSpeedLines`, `LacquerZigzagBand`, `LacquerEggshellBand`, `LacquerLozenge`, `LacquerSeal`, `LacquerDecoBorder` |
| Overlays | `LacquerDialog`, `showLacquerDialog`, `LacquerPanel`, `LacquerSheet`, `showLacquerBottomSheet`, `showLacquerSideSheet`, `showLacquerActionSheet`, `LacquerPopover`, `LacquerHoverCard`, `LacquerTooltip`, `LacquerMenu`, `LacquerContextMenu`, `showLacquerCommandPalette` |
| Feedback | `LacquerToaster`, `showLacquerToast`, `LacquerBanner`, `LacquerBadge`, `LacquerTag`, `LacquerProgressBar`, `LacquerSpinner`, `LacquerSkeleton`, `LacquerStatusView`, `LacquerMeter` |
| Theme | `LacquerTheme`, `AnimatedLacquerTheme`, `LacquerThemeData`, `LacquerColors`, `LacquerTextTheme`, `LacquerOrnament` |
| Charts | `LacquerLineChart`, `LacquerAreaChart`, `LacquerBarChart`, `LacquerPieChart`, `LacquerSparkline` |

## Colour

Lacquer ships one lacquer, **Laque noire** (`LacquerThemeData.defaultPalette`): black lacquer by night, sycamore by
day, strung with brass and choosing in red lacquer. `LacquerThemeData.of(brightness)` is its theme.

A lacquer of your own is three colours, by day and by night: the page's lacquer, the brass and the red lacquer of the
main action. Write it as a `RawNamedPalette` (an `id` to store, a `label` to show, its swatches in that order) and
`LacquerThemeData.fromPalette(palette, brightness)` builds its theme; `LacquerApp(palette:)` and `LacquerHost(palette:)`
take it as they are. The ground's hue and tone carry the cards, the dialogs, the sunk well and the hairlines, each its
own step from the page, and the words and the status inks move with the page in their own hues. The brass and the
lacquer are used as given, and the words on each are whichever of Lacquer's own light and dark inks reads better on
it. Nothing is toned to meet a number, so hold a brand's colours to your own contrast rules. `LacquerColors.from`
takes the same three colours one by one (`ground:`, `metal:`, `lacquer:`), any left out staying Laque noire's, and
`LacquerColors(...)` takes every role by hand.

```dart
const indigo = RawNamedPalette(
  id: 'indigo',
  label: 'Indigo',
  swatches: [Color(0xFFE3E7EE), Color(0xFF7A6230), Color(0xFFA8283A)],
  darkSwatches: [Color(0xFF0D1A3A), Color(0xFFCDAE6A), Color(0xFFC23A48)],
);
```

Five lacquers the Deco workshops used make good seeds: cinnabar `Color(0xFFC23B22)` and oxblood `Color(0xFF7A1E1A)`
for the main action's lacquer, ebony `Color(0xFF0E0B0A)` for a night ground, celadon `Color(0xFF8DB39A)` and lapis
`Color(0xFF2F51A8)` for either.

To let a reader choose, give a `LacquerRadioGroup` the palettes, with `secondaryOf` putting each one's
`LacquerPaletteSwatch` at its row's end, as the example's settings do: a 40 by 16 cut plate of its inks, ground first,
strung apart in brass and rimmed in its `lineStrong`, by night and by day. Each row stays one radio to a screen
reader, named by its words. The docs site shows five more lacquers after the Deco lacquerers' materials (Laque rouge,
Coquille, Galuchat, Macassar and Lapis), each written this way.

## Make it yours

Every value Lacquer draws is open. The theme carries the look's signature layers, each part's slot in the theme and
its `style:` carry the rest, and a widget goes wherever words do. Left alone, Lacquer draws as it always has; nothing
an app passes is held to a band or moved to meet a rule.

- **Night and day.** `LacquerApp(brightness:)` (or `LacquerHost(brightness:)`) left null follows the device;
  `Brightness.dark` or `Brightness.light` pins it, and the change moves on a calm spring. `theme` and `darkTheme`
  given to the app are used as they are.
- **Your own lacquer and faces.** `LacquerThemeData.from(brightness:, ground:, metal:, lacquer:, text:, display:)`
  builds a theme from a brand's colours (see Colour) and its faces: `text` for the words and `display` for titles
  and amounts, each a ui_core `RawTypeface(family:, package:, capHeight:, fallback:)` (its cap height over its units
  per em centres a button's capitals). `LacquerTextTheme.jost` and `.marcellus` are Lacquer's own; Amiri stays the
  fallback for Arabic. A page reads the theme from `context.lacquerTheme`.
- **Ornament.** `LacquerThemeData.ornament` (or `LacquerHost(ornament:)`) sets the signature layers.
  `LacquerOrnament.full` (the default) is the look as drawn; `.quiet` keeps the frame's two strings, the restrained
  trim and the section rules, half the polish and flat materials; `.plain` is the identity alone. `copyWith` sets
  one layer, and each takes a value of its own:
  - `frame`, the pattern between a card's, a dialog's and a sheet's two strings and in the band under the app bar:
    `LacquerFrame.ribbed` (the default), `.chevron`, `.pearl` (perle et bâton), `.beading` (pearls alone),
    `.meander` (a Greek key), `.rope`, `.stepped` (a setback fret), `.dentil`, `.scallop` (seigaiha),
    `.sunburst` (a rayonnant fan at each edge's middle) or `.plain`; `LacquerFrame.all` lists them.
    `LacquerFrame.custom(painter)` draws an app's own fret: a `LacquerFramePainter` gives the `run` path along a
    band and, when it likes, the `keystone` path at its middle.
  - `trim`, the line work at a small part's rim: `LacquerTrim(filet:, equerres:, pins:, ticks:, secondLine:,
    inset:)`, each piece on or off (the inlaid filet, the corner brackets, the pins and a slider's end stops, the
    ticks on a round part, a clasp and a slider's channel), with `LacquerTrim.restrained` (the default), `.rich` and `.none`.
  - `rule`, the line after a section's head: `LacquerRule.speedLines` (the default), `.single`, `.doubled`,
    `.fret` (the frame's own pattern) or `.none`.
  - `grain`, the switch's figured materials: `LacquerGrain.ebonyGaluchat` (the default: ebony and shagreen),
    `.coquilleDOeuf` (crushed eggshell), `.amboyna` (a burl) or `.none`.
  - `inlay`, the metal of every string, frame, trim and turned part, and of the metal as words:
    `LacquerInlay.brass` (the default: the theme's own `metal`, as given), `.gold`, `.silver` or `.nacre`
    (mother-of-pearl).
  - `polish`, how far a press polishes toward the metal: 1 is the look, 0 a press that shades without polishing,
    and above 1 a brighter sheen.
  - `step`, the cut at a card's, a dialog's and a sheet's corners: `LacquerStep.setback` (the default, stepped
    twice), `.notch` (one square step) or `.clip` (one straight cut). Lacquer's corners are cut; a rounded
    card is a style's `shape` (`RoundedRectangleBorder`), its strings drawn inside it, concentric.

  The ornament animates with the theme (`AnimatedLacquerTheme`): the polish moves, the other layers switch half
  way.
- **Corners.** `shapeScheme:` gives every part its corners and its line, drawn as given:
  `LacquerThemeData.defaultShapeScheme` is extra small 1 for a checkbox and the plaque under the chosen tab, small 2
  for buttons, chips and fields, medium 12 for a card's cut (two steps of 6), large 16 for a dialog's and a sheet's
  (two of 8), extra large 18, and a stroke of 1. `LacquerThemeData.shapeRanges` names the ranges Lacquer's own
  schemes keep and `shapeRanges.describe(scheme)` lists what lies outside them; nothing is applied. A style's
  `shape` takes any `OutlinedBorder` for one part, and `LacquerDecoBorder(step:, cut:, corners:)` is Lacquer's cut
  as a `ShapeBorder` for a part of your own, `corners` giving each corner its own depth.
- **Sizes.** `metrics: LacquerMetrics(controlHeight:, chipHeight:, inlayInset:, checkbox:, radio:, switchTrack:,
  knob:, knobStop:, readingWidth:)` sets the look's measures; `LacquerMetrics.standard` is 44 for a control, 32 for a
  chip, the inlaid line 3 inside the rim, 22 for a checkbox, a radio and a knob, a 50 by 28 switch and a 680 reading
  width. `density:` (`RawDensity.standard`, `.comfortable`, `.compact`) moves the padding with it, and the theme's
  `tapTargets` (`RawTapTargets.fallback`: 40 for a finger, 24 for a pointer) set the least target.
- **Glyphs.** Every glyph a part draws is drawn by role from `glyphs:`, ui_core's `RawGlyphs`;
  `LacquerThemeData.lucide` is the default. `glyphs: LacquerThemeData.lucide.merge(RawGlyphs({RawGlyph.close:
  (context) => const Text('×')}))` swaps a few, and `LacquerGlyph` names the look's own roles (`.invalid`, `.empty`,
  `.image`, `.dateRange`, `.browse`, `.file`, `.pull`).
- **Motion.** `motion: LacquerMotion(hover:, press:, release:, toggle:, baton:, focus:, colour:, panel:, theme:)`
  sets each token as ui_core's `RawMotion`, a spring or a time on a curve; `LacquerMotion.standard` (calm, critically
  damped springs) is Lacquer's and `.off` lands every part at once. A part's `style: LacquerStyle(motion:)` runs its
  own, and Reduce Motion or a `RawMotionScope` turns them off.
- **Your own tokens.** `extensions: RawThemeExtensions([MyBrand(...)])` carries an app's own values in the theme,
  lerped with it; `LacquerTheme.of(context).extension<MyBrand>()` reads one back.
- **One part, or one subtree.** Every part takes a `style:`, a `LacquerStyle` (ui_core's `RawStyle`), and each kind
  has a slot on the theme: `buttonStyle`, `primaryButtonStyle`, `textButtonStyle`, `iconButtonStyle`,
  `textFieldStyle`, `selectStyle`, `toggleStyle`, `chipStyle`, `tagStyle`, `tabStyle`, `listTileStyle`,
  `cardStyle`, `sectionHeaderStyle`, `appBarStyle`, `navigationStyle`, `dialogStyle`, `toastStyle`,
  `sliderStyle`, `progressStyle`, `checkboxStyle`, `radioStyle`, `switchStyle`, `menuStyle`,
  `commandPaletteStyle`, `popoverStyle`, `tooltipStyle`, `hoverCardStyle`, `sheetStyle`, `panelStyle`,
  `bannerStyle`, `statusViewStyle`, `tableStyle`, `dataTableStyle`, `calendarStyle`, `avatarStyle`, `badgeStyle`,
  `dividerStyle`, `disclosureStyle`, `breadcrumbStyle`, `paginationStyle`, `treeStyle`, `timelineStyle` and
  `chartStyle`. On a plate, `fill` is its lacquer, `foreground` its words, `edge` its inlaid line and trim, `side`
  its rim, `overlay` its hover and press, `shape`, `borderRadius` and `corners` its outline, `shadows` and `depth`
  its shadow; `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  `iconColor`, `mouseCursor`, `tapTargetSize` and `motion` reach the parts that draw them, and each part's `style`
  doc names the fields it reads. A part reads its own `style` first, then its kind's slot, then the theme, then
  Lacquer's own. `LacquerTheme(data:, child:)` re-themes a subtree, as a dark card on a light page
  (`AnimatedLacquerTheme` moves to the new theme on a spring), and `LacquerTheme.of(context)` reads the theme in
  scope.
- **Every part honours its style.** As Material's parts read a `ButtonStyle`, each Lacquer part draws the slots its
  style gives: its size (`fixedSize`, `minimumSize`, `maximumSize`), its outline (`shape`, `borderRadius` or
  `corners`, the lines inside it concentric), its rim (`side`), `padding`, `textStyle`, `iconSize` and its shadow
  (`shadows` as given, or `depth`: 1 the design, 0 none). Left alone, each draws as before. A control drawn smaller
  than the touch floor keeps a target of the floor round it (40 for a finger), and a slot a part can't draw is named
  in its `style` doc. A fill inside another's outline (rows in a group, a chosen toggle in its frame) runs
  concentric with it, unless the inner part's own `style` gives an outline. Through the theme, for every checkbox,
  radio and button in the app:

  ```dart
  LacquerThemeData.dark().copyWith(
    checkboxStyle: const LacquerStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(28)),
      shape: WidgetStatePropertyAll(
        BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
      ),
    ),
    radioStyle: const LacquerStyle(fixedSize: WidgetStatePropertyAll(Size.square(28))),
    buttonStyle: const LacquerStyle(fixedSize: WidgetStatePropertyAll(Size.fromHeight(40))),
  )
  ```

  and on one part, over its kind's slot:

  ```dart
  LacquerSwitch(
    value: lit,
    onChanged: (value) => setState(() => lit = value),
    style: const LacquerStyle(
      fixedSize: WidgetStatePropertyAll(Size(40, 22)),
      side: WidgetStatePropertyAll(BorderSide(color: Color(0xFFC9A14A), width: 2)),
    ),
  )
  ```

- **Words and pictures.** Every label, title and message takes a widget: a `Text` is set in the part's type, any
  other widget is laid out as given, and a `semanticLabel` names it for a screen reader. Fields take `label:`,
  `hint:`, `helper:` and `error:` widgets beside their strings; `LacquerTree` takes a `labelBuilder`,
  `LacquerReorderableList` and `LacquerCarousel` an `itemBuilder`, and a `LacquerTable`'s rows hold widgets.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:lacquer_ui/lacquer_parts.dart`, the shared helpers (the plate, the trim, the frames' painters); use
  `lacquer_ui.dart` everywhere else. Both libraries follow semver: a change that breaks either comes only in a major
  release.
- **Pages.** `LacquerApp` pushes every page with Lacquer's page change, and `LacquerPageRoute` (as
  `MaterialPageRoute` is Material's) and `LacquerPage` (for a router) push one by hand; under Reduce Motion a page
  change is a fade. Under a `MaterialApp`, give its theme `PageTransitionsTheme(builders: lacquerPageTransitions)`.

### Five presets

Five starting points, built with the API above alone, each a `LacquerThemeData Function(Brightness brightness)`
that gives the preset by day and by night; the example app carries them in
`example/lib/presets/lacquer_presets.dart`, and the options sheet in the docs shows every layer alone. Each differs
from the look in more than colour: its own control height, choices and switch, and most a shape for the choices. Each
keeps Lacquer's laws: corners that step or cut alike on all four, straight inlaid lines, relief as a sheen and never a raised
shadow. Copy the one nearest your brand and change what you like.

- **Salon**: oxblood lacquer and gold on warm ebony by night, on parchment by day, a Greek key round every panel and
  the rich trim; titles in Playfair Display, everything a size up (52 controls, 26 choices) with a gold rim of 2 round
  each choice and the deepest setback.
- **Lapis study**: lapis ground and lapis lacquer with pale gold, rope stringing and the quiet ornament; corners cut,
  not stepped, and slender parts (40 controls, 18 choices), the checkbox and the switch cut at the corners too.
- **Brand house**: a brand's green with its own faces (Inter for the words, Playfair Display for the titles, bundled
  by the app as any font is), a setback fret round the panels, 48 controls with a main button wider than the rest
  and square checkboxes rimmed in the green.
- **Cinnabar nacre**: cinnabar lacquer on ebony by night and on eggshell by day, inlaid with mother-of-pearl, crushed
  eggshell in the switch, beading round the panels and each radio's stone set in an octagon.
- **Deco office**: the quietest lacquer, for tools: slate and pewter on graphite, words in Inter, plain strings, no trim
  and no rule, one square notch at each corner, no polish, every spring snapped, compact, with small square-ended
  switches and 18 choices.

```dart
/// Salon: a grand room. Oxblood lacquer and gold on warm ebony by night,
/// on parchment by day; a Greek key round every panel and the rich trim;
/// titles in Playfair Display; everything a size up (52 controls, 26
/// choices, a 58 by 32 switch), a gold rim of 2 round each choice and the
/// deepest setback the look allows.
LacquerThemeData salon(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final theme = LacquerThemeData.from(
    brightness: brightness,
    ground: night ? const Color(0xFF17100C) : const Color(0xFFF1E8D8),
    metal: night ? const Color(0xFFD2AC5C) : const Color(0xFF7C5A1E),
    lacquer: night ? const Color(0xFF8E2620) : const Color(0xFF7A1E1A),
    display: const RawTypeface(family: 'Playfair Display', capHeight: 0.708),
    shapeScheme: LacquerThemeData.defaultShapeScheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 1,
        small: 2,
        medium: 14,
        large: 18,
        extraLarge: 22,
      ),
    ),
    ornament: const LacquerOrnament(
      frame: LacquerFrame.meander,
      trim: LacquerTrim.rich,
    ),
  );
  final rim = LacquerStyle(
    side: WidgetStatePropertyAll(
      BorderSide(color: theme.colors.metal, width: 2),
    ),
  );
  return theme.copyWith(
    metrics: const LacquerMetrics(
      controlHeight: 52,
      chipHeight: 36,
      checkbox: 26,
      radio: 26,
      switchTrack: Size(58, 32),
      knob: 26,
    ),
    checkboxStyle: rim,
    radioStyle: rim,
  );
}

/// Lapis study: lapis ground and lapis lacquer with pale gold; the quiet
/// ornament (no grain, half the polish) strung with rope; corners cut, not
/// stepped; slender parts (40 controls, 18 choices, a 40 by 22 switch), the
/// checkbox and the switch cut at the corners as the panels are.
LacquerThemeData lapisStudy(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return LacquerThemeData.from(
    brightness: brightness,
    ground: night ? const Color(0xFF0D1834) : const Color(0xFFE3E8F1),
    metal: night ? const Color(0xFFCBB57E) : const Color(0xFF6B5728),
    lacquer: night ? const Color(0xFF2F51A8) : const Color(0xFF203F8F),
    ornament: LacquerOrnament.quiet.copyWith(
      frame: LacquerFrame.rope,
      step: LacquerStep.clip,
    ),
  ).copyWith(
    metrics: const LacquerMetrics(
      controlHeight: 40,
      chipHeight: 28,
      checkbox: 18,
      radio: 18,
      switchTrack: Size(40, 22),
      knob: 16,
    ),
    checkboxStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(
        BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
    ),
    switchStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(
        BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
      ),
    ),
  );
}

/// Brand house: a brand's green, its text face (Inter) and its display
/// face (Playfair Display), bundled by the app as any font is; a setback
/// fret round the panels; 48 controls with a main button wider than the
/// rest; square checkboxes of 24 rimmed in the brand's green.
LacquerThemeData brandHouse(Brightness brightness) {
  final night = brightness == Brightness.dark;
  const metrics = LacquerMetrics(
    controlHeight: 48,
    chipHeight: 34,
    checkbox: 24,
    radio: 24,
    switchTrack: Size(52, 28),
  );
  final theme = LacquerThemeData.from(
    brightness: brightness,
    ground: night ? const Color(0xFF0F1513) : const Color(0xFFF2F0EA),
    metal: night ? const Color(0xFFC4A766) : const Color(0xFF6E5A2C),
    lacquer: night ? const Color(0xFF2A7457) : const Color(0xFF1D5A43),
    text: const RawTypeface(family: 'Inter', capHeight: 0.727),
    display: const RawTypeface(family: 'Playfair Display', capHeight: 0.708),
    ornament: const LacquerOrnament(frame: LacquerFrame.stepped),
  );
  return theme.copyWith(
    metrics: metrics,
    primaryButtonStyle: LacquerStyle(
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 34, vertical: 8),
      ),
      minimumSize: WidgetStatePropertyAll(Size(176, metrics.controlHeight)),
    ),
    checkboxStyle: LacquerStyle(
      shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
      side: WidgetStatePropertyAll(
        BorderSide(color: theme.colors.lacquer, width: 2),
      ),
    ),
  );
}

/// Cinnabar nacre: cinnabar lacquer on ebony by night, on eggshell by day,
/// inlaid with mother-of-pearl; the switch in crushed eggshell (coquille
/// d'oeuf) and beading round the panels; choices of 24, each radio's stone
/// set in an octagon.
LacquerThemeData cinnabarNacre(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return LacquerThemeData.from(
    brightness: brightness,
    ground: night ? const Color(0xFF0E0B0A) : const Color(0xFFF0EADF),
    lacquer: night ? const Color(0xFFC23B22) : const Color(0xFFA9301B),
    ornament: const LacquerOrnament(
      frame: LacquerFrame.beading,
      inlay: LacquerInlay.nacre,
      grain: LacquerGrain.coquilleDOeuf,
    ),
  ).copyWith(
    metrics: const LacquerMetrics(
      checkbox: 24,
      radio: 24,
      switchTrack: Size(56, 30),
      knob: 24,
    ),
    radioStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(
        BeveledRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(7)),
        ),
      ),
    ),
  );
}

/// Deco office: the quietest lacquer, for tools. Slate lacquer and pewter
/// on graphite, words in Inter, plain strings, no trim and no rule, one
/// square notch at each corner, a press that shades without polishing,
/// every spring snapped, compact; small square-ended switches (36 by 20)
/// and choices of 18 by 40 controls.
LacquerThemeData decoOffice(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return LacquerThemeData.from(
    brightness: brightness,
    ground: night ? const Color(0xFF17191C) : const Color(0xFFECECE8),
    metal: night ? const Color(0xFFA9A291) : const Color(0xFF625C4E),
    lacquer: night ? const Color(0xFF45556A) : const Color(0xFF34404E),
    text: const RawTypeface(family: 'Inter', capHeight: 0.727),
    density: RawDensity.compact,
    ornament: LacquerOrnament.plain.copyWith(step: LacquerStep.notch),
  ).copyWith(
    motion: LacquerMotion.off,
    metrics: const LacquerMetrics(
      controlHeight: 40,
      chipHeight: 28,
      checkbox: 18,
      radio: 18,
      switchTrack: Size(36, 20),
      knob: 14,
    ),
    switchStyle: const LacquerStyle(
      shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
    ),
  );
}
```

## Good to know

- **Imports.** `package:lacquer_ui/lacquer_ui.dart` carries Flutter's widgets library, as material_ui and cupertino_ui
  do, so `Widget`, `Text` and `Column` come with it. It holds every part and re-exports ui_core (`RawForm`,
  `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so an app on `LacquerApp` needs no other import.
  lacquer_ui depends on material_ui and cupertino_ui for its text field's copy and paste menu and re-exports neither.
  Lacquer's parts draw Lucide's glyphs; for icons of your own add lucide_icons_flutter
  (`flutter pub add lucide_icons_flutter`) and `import 'package:lucide_icons_flutter/lucide_icons.dart';` beside the
  look's import. `package:lacquer_ui/lacquer_parts.dart` holds `LacquerInventory.registry`, every shared component
  with a live specimen, and the helpers a component copied out of the package needs;
  `package:lacquer_ui/lacquer_host.dart` holds the host's pieces. All three follow semantic versioning together: a
  change that breaks any of them comes only in a major release, which says how to move.
- **The host.** `LacquerHost`, in the app's `builder` above the navigator, is the one mount: the theme for the
  brightness in force, the ornament and the layer toasts show in (`showLacquerToast` needs it). A `CupertinoApp` or a
  `WidgetsApp` takes it in the same place. Call `await lacquerLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Marcellus and Jost.
- **The shell.** `LacquerScaffold` puts its destinations (`LacquerDestination`s) at a phone's foot, in a rail from 600
  and in a side column from 1024; pass the current one in `selectedIndex` and change it in `onDestinationSelected`.
  `LacquerScaffold.branches` keeps a stack of pages for each destination. The current destination and the chosen tab
  stand on a lacquer plaque. The scaffold's and `LacquerNavigationDrawer`'s `header` stands in the title's face, its
  first baseline on the app bar title's beside it, so `Text('Shelf')` is enough; the app bar's band keeps to the page,
  and the side column is its own lacquer, closed by its brass string. A bottom sheet stands on the bar of destinations
  on a phone, covering a screen's footer, and opens as the dialog on a desktop (from 1024).
- **Pages and rows.** A `LacquerScreen` holds its top bar, its body (held to `maxWidth`; give a form's screen
  `maxWidth: 640` on a desk) and its `footer`; the body starts 24 px under the app bar's band, so a page needs no top
  inset of its own. A `LacquerAppBar` takes an `onBack` for a pushed page. `LacquerListTile`s stand in a ruled
  `LacquerListGroup`, each pushing its page with Flutter's own route, `selected` marking the open one. On a wide
  screen a `LacquerDescriptionList` stands each term's small capitals on the baseline of the words beside it. A
  screen's one main action stays on the page, as the primary button or in the app bar: Lacquer has every shared
  component but the floating action button.
- **Row actions.** `LacquerSwipeRow` holds a row's actions behind it; confirm a removal in a dialog. A pointer drags
  the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the row a visible
  action for the same command too: a trailing menu or key.
- **Forms.** `LacquerTextField`, `LacquerTextArea`, `LacquerPasswordField` and `LacquerInputGroup` are form fields
  themselves and validate themselves. Put them in ui_core's `RawForm(onSubmitted: ...)` and have Save call
  `RawForm.of(context).submit()` from a `Builder` under the form (or keep a `GlobalKey<RawFormState>`): `submit()`
  runs every `validator`, and when all are fine runs each `onSaved` and then `onSubmitted`; otherwise it shows each
  error, moves the focus to the first wrong field and tells a screen reader how many need attention. `reset()` puts
  the fields back. `LacquerSelect`, `LacquerDatePicker`, `LacquerCheckbox`, `LacquerRadioGroup`, `LacquerSwitch`,
  `LacquerSegmentedButton` and `LacquerSlider` keep their own value: they take a value and a change callback from the
  app's state, and the app checks and puts them back itself. `LacquerField` gives a label, help and error round any
  control. `LacquerSwitchListTile` and `LacquerCheckboxListTile` keep a list row's inset, 14 in from both ends; among
  a form's fields give them `contentPadding: EdgeInsets.zero`, so the words stand on the labels' edge and the switch
  on the fields' end.
- **Dates.** A date field writes the day in the app's locale ("Nov 23, 2026" in English); write a day the same way in
  your own words with `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
- **Charts.** Hover, a finger or the arrow keys pick a point, and a screen reader hears the data.
- **Dialogs, menus and loading.** From 600 wide a `LacquerDialog`'s actions follow its words: centred under a
  centred title (`alignment: Alignment.center`, the default), at the row's end when its `alignment` is the start's
  (`AlignmentDirectional.centerStart`, as on a desk's bottom sheet); below 600
  they share the row. A `LacquerTooltip` hides when its control takes a press until the pointer or the focus leaves
  it, and stays hidden while the `LacquerMenu` or `LacquerPopover` its key opened is open. `LacquerCommandPalette`
  lights only the row the keys are on; a row under the pointer takes the lit row's faint polish without its brass end
  lines. A `LacquerSkeleton` breathes in the hairline's tone, never louder than a row's own line.
- **Accessibility.** Every part answers its keys, pointer and screen reader, at a 44 px control height and a 40 px
  touch floor, with text up to 200%. Focus shows under the keyboard alone, as slim brass lines inside the part,
  nothing behind words.
- **Languages and right to left.** Give `LacquerApp` the languages it speaks in `supportedLocales`: it brings
  ui_core's words, dates and digits in 30 languages (Arabic's ١٢٣ in Arabic) and each language's reading direction.
  Under a `MaterialApp`, give it `localizationsDelegates: [...GlobalMaterialLocalizations.delegates,
  RawWidgetsLocalizations.delegate]`. Right to left, the light
  comes from the top start, the ornament mirrors and Lacquer sets its words without tracking so Arabic's letters join;
  Marcellus and Jost have no Arabic, so Lacquer bundles Amiri, a naskh face, as the fallback of every style it gives.
  Words in the platform's face fall back as the platform does. A name set inside a sentence goes in the locale's
  quotation marks («» in Arabic, “” in English) and between a first-strong isolate (U+2068) and its pop (U+2069), so
  it keeps its own order. A `LacquerOtpField` with no name of its own is named by ui_core's words ("One-time code" in
  English) in the app's language.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. lacquer_ui depends on ui_core
^2.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; the main library carries Flutter's widgets too. It builds on material_ui, cupertino_ui and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Marcellus, Jost and Amiri use the SIL Open Font License 1.1. Lucide icons
use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
