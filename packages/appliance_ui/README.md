# appliance_ui

Appliance is a design system for Flutter that looks like a household appliance: moulded plastic keys, indicator lamps
and recessed displays, across a full kit of navigation, forms, lists, overlays and charts, by day and by night, in its
own warm plastic or moulded round your brand's colour.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/desktop_light.webp" width="72.7%" alt="Appliance on a 1024 × 768 desktop by day: the book list on a raised plate beside the open book's form, and the side panel with its places.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/phone_light.webp" width="25.2%" alt="Appliance on a 375 × 812 phone by day: the book list with status tags on a raised plate, above the bottom bar of moulded keys.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Appliance on a 1024 × 768 desktop by night: the same list and form in the dark plastic, designed rather than inverted.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/phone_dark.webp" width="25.2%" alt="Appliance on a 375 × 812 phone by night: the book list and the bottom bar in the dark plastic.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance) · [API
reference](https://pub.dev/documentation/appliance_ui/latest/)

## Install

```sh
flutter pub add appliance_ui
```

## A first app

```dart
import 'package:appliance_ui/appliance_ui.dart';

void main() => runApp(
  const ApplianceApp(
    home: ApplianceScreen(
      topBar: ApplianceAppBar(title: Text('Books')),
      body: ApplianceListGroup(children: [ApplianceListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`ApplianceApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `ApplianceApp.router` for a router, `locale`,
`builder` and the rest, as `CupertinoApp` does) and Appliance's own: `theme`, `darkTheme`, `palette`, `brightness`
(null follows the device) and `density`. A new project on Flutter 3.50 starts on `MaterialApp` with material_ui in its
pubspec: swap `MaterialApp` for `ApplianceApp`, drop the material_ui import, and remove the dependency if nothing else
uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Appliance's palette and two of the app's own. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
sets every part on its page, by day and by night, and Larder, a fuller shop.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `ApplianceHost`, `ApplianceScaffold` (`.branches`), `ApplianceScreen`, `AppliancePage`, `ApplianceSheetPage`, `ApplianceAppBar`, `ApplianceTabBar`, `ApplianceNavigationBar`, `ApplianceNavigationRail`, `ApplianceSideNavigation`, `ApplianceToolbar`, `ApplianceBreadcrumb`, `AppliancePagination`, `AppliancePageDots`, `ApplianceStepProgress`, `ApplianceMenuBar`, `showApplianceCommandPalette` |
| Forms | `ApplianceButton` (`.filled`, `.text`), `ApplianceIconButton`, `ApplianceToggleGroup`, `ApplianceSplitButton`, `ApplianceLink`, `ApplianceKbd`, `ApplianceForm`, `ApplianceField`, `ApplianceTextField`, `ApplianceTextFormField`, `AppliancePasswordField`, `ApplianceSearchField`, `ApplianceInputGroup`, `ApplianceOtpField`, `ApplianceTagInput`, `ApplianceSelect`, `ApplianceCombobox`, `ApplianceRadioGroup`, `ApplianceRadio`, `ApplianceCheckbox`, `ApplianceSwitch`, `ApplianceSegmentedButton`, `ApplianceChip`, `ApplianceSlider`, `ApplianceRangeSlider`, `ApplianceKnob`, `ApplianceStepper`, `ApplianceRating`, `ApplianceColorPicker`, `ApplianceDropZone`, `ApplianceDatePicker`, `ApplianceDateRangePicker`, `ApplianceCalendar`, `ApplianceTimePicker` |
| Lists and data | `AppliancePanel`, `ApplianceListGroup`, `ApplianceListTile`, `ApplianceSectionHeader`, `ApplianceSwipeActions`, `ApplianceReorderableList`, `ApplianceTree`, `ApplianceDescriptionList`, `ApplianceTable`, `ApplianceDisclosure`, `ApplianceCarousel`, `ApplianceSplitView`, `ApplianceScrollArea`, `ApplianceRefresh`, `ApplianceAvatar`, `ApplianceAvatarGroup`, `ApplianceMedia`, `ApplianceDivider` |
| Overlays | `ApplianceDialog`, `showApplianceDialog`, `ApplianceSheet`, `showApplianceSheet`, `showApplianceSideSheet`, `showApplianceActionSheet`, `ApplianceMenu`, `ApplianceContextMenu`, `AppliancePopover`, `ApplianceHoverCard`, `ApplianceTooltip` |
| Feedback | `showApplianceToast`, `ApplianceTag`, `ApplianceBadge`, `ApplianceBanner`, `ApplianceLamp`, `ApplianceStatusView`, `ApplianceSkeleton`, `ApplianceProgressBar`, `ApplianceProgressRing`, `ApplianceMeter`, `ApplianceTimeline` |
| Charts | `ApplianceLineChart`, `ApplianceAreaChart`, `ApplianceBarChart`, `ApplianceDonutChart`, `ApplianceSparkline` |

## Colour

Appliance ships one palette, its own, by day and by night: warm-white plastic with an orange signal, the colour of the
main button, the lamps and the focus (`ApplianceColors.light`, `ApplianceColors.dark`). `ApplianceApp` and
`ApplianceHost` take it when given no theme or palette.

- **Your brand's colour.** `ApplianceThemeData.from(brightness:, signal:, finish:)` fills the signal key with the
  brand's colour as given, its legend the print or white, whichever reads better on it; its words, its focus light and
  its trace on a display take its hue at Appliance's own tones. The plastic is moulded toward `finish` at
  Appliance's own tones. A signal within 30° of the ready lamp's green or the danger lamp's red turns that lamp 40°
  away, so a green or red brand never reads as a status.
- **Every colour your own.** Start from `ApplianceColors.light` or `ApplianceColors.dark` and `copyWith` the housing,
  the face, the well, the keys, the print, the lamps and the signal (`housingTop`, `face`, `keyTop`, `print`, `signal`, …); `ApplianceThemeData(colors:)` wears them.
- **A palette menu.** `ApplianceThemeData.defaultPalette` is Appliance's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`, the signal first and the plastic second). List it with the app's own in
  an `ApplianceRadioGroup`, with `AppliancePaletteSwatch` (a finish sample: a chip of the plastic with the signal's
  lamp lit in it, an icon's size) in `secondaryOf`, as the example's settings do, and hand the chosen one to
  `ApplianceApp(palette:)`: `ApplianceThemeData.fromPalette` gives Appliance's own for the default and moulds Appliance
  round an own palette's two swatches.

```dart
final app = ApplianceApp(
  theme: ApplianceThemeData.from(
    brightness: Brightness.light,
    signal: const Color(0xFF1F6FA8),
  ),
  darkTheme: ApplianceThemeData.from(
    brightness: Brightness.dark,
    signal: const Color(0xFF1F6FA8),
  ),
  home: const ApplianceScreen(body: Text('Shelf')),
);
```

**Checking it.** Pump a page in your palette, by day and by night, and look at it: the words, the chosen rows, the
lamps and the readouts. ui_core_test's `DesignToneCheck` tells whether status tones stand apart; appliance_ui's own
suite runs it over Appliance's palette and five more built this way, which the [docs
site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/) gives as code to copy (mint,
butter, powder, blush and slate).

## Make it yours

Every value Appliance draws is open. The theme carries the look's signature, each part's theme slot and `style:`
carry the rest, and a widget goes wherever words do. Left alone, Appliance draws as it always has.

- **Light and dark.** `ApplianceApp(brightness:)` or `ApplianceHost(brightness:)` left null follows the platform;
  `Brightness.light` or `Brightness.dark` pins it. `ApplianceApp(theme:, darkTheme:)` and `ApplianceHost(light:,
  dark:)` take themes of your own: the one given stands in for that brightness's, and `palette:` builds the other.
- **Density.** `ApplianceApp(density:)` or `ApplianceHost(density:)` sets how tight the controls stand at every
  window width (`RawDensity.compact`, for one). Left null it follows the platform: standard on a phone, compact on a
  desktop.
- **Corners.** `ApplianceThemeData.shapeScheme` is the one source of Appliance's corners, drawn as given:
  Appliance's moulded radii are 6, 10, 12, 14 and 16, and round (`ApplianceThemeData.shapeRanges` names the ranges
  its own design keeps to; nothing holds you to them). `ApplianceThemeData.defaultShapeScheme.corners.scaled(1.25)`
  in `copyWith(shapeScheme:)` makes every part rounder, `scaled(0)` square. Its corner `style` moulds every face:
  round, or `RawCornerStyle.bevel`, `.notch`, `.step` or `.concave`, the light, shade, rim and focus light
  following; lamps, knobs, radios, switch caps, slider caps, avatars and anything round end to end keep their own
  forms. One part takes its own corners from `ApplianceStyle(corners:)`, a `RawCorners` by start and end, so they
  turn right to left; a toolbar, a toggle group, a split button, a segmented button, a tab bar and a stepper take them
  on their outer corners.
- **Each part's style.** Every part reads its `style:`, then its theme slot (`buttonStyle`, `toggleStyle`,
  `chipStyle` and the rest), then Appliance's own, for every slot it draws: `fixedSize`, `minimumSize` and
  `maximumSize`; `shape`, `borderRadius` and `corners`; `side`, `depth` and `shadows`; `padding`,
  `textStyle` and `iconSize`. A radio key, a switch cap, a slider cap or an avatar stays round until a style gives
  it a shape. A fill nested in a group (a segment's block, a key in a toggle group's or a toolbar's strip, a list
  group's or a menu's row) stands concentric with the corners the group's style gives it, its radius the group's less the inset,
  unless its own `style:` gives it a shape. A `fixedSize` may draw a part smaller than a finger: its target stays
  40 by 40, and `tapTargetSize` raises it, never lowers it. A slot a part can't draw is named in its `style` doc.
- **Texture.** `texture: ApplianceTexture(kind:, strength:, scale:)`: the housing's plastic, `grain` (Appliance's
  own), `smooth`, `stipple`, `satin`, `ribbed` or `perforated` (a grille), or `ApplianceTexture.decoration(...)`
  for any `Decoration`; `ApplianceTexture.none` is smooth plastic. High-contrast mode drops the texture.
- **Moulding.** `moulding: ApplianceMoulding(travel:, seamWidth:, focusWidth:, light:)`: how far a pressed key
  travels (1.5), how wide the parting lines (2) and the focus light (1.5) stand, and how strong the light and shade
  are (1).
- **Lamps.** `lamp: ApplianceLampStyle(form:, size:, glow:)`: a `dot` (Appliance's own), `pill`, `ring`,
  `square` or `bar`, its size (8) and how far it glows when lit (1).
- **Knobs.** `knob: ApplianceKnobStyle(form:, mark:)`: `knurled` (Appliance's own), `fluted` or `smooth`, marked
  with a `line` or a `dot`.
- **Readouts.** `display: ApplianceDisplayKind.lcd` (Appliance's own), `.vfd` (figures that glow: give it dark
  glass, `colors.copyWith(display:, onDisplay:)`) or `.eInk` (flat figures, a window nearly flush).
- **Colours.** Every colour is `ApplianceColors`'s, drawn as given (see Colour).
- **Typeface.** `typeface:` on `ApplianceThemeData` (and `ApplianceThemeData.from`) takes ui_core's
  `RawTypeface(family:, package:, fallback:, capHeight:)`; `ApplianceThemeData.barlow` is the look's own. Give the
  family's `capHeight` (its capitals as a share of its size) so the legends stay centred on their keys; left null,
  ui_core's table of known families gives it, else Barlow's 0.7.
- **Glyphs.** `glyphs:` holds every glyph the parts draw by role: back, close, the chevrons, check, search, clear,
  the calendar, the sort arrows, reveal and conceal, a notice's tone. `ApplianceThemeData.ownGlyphs` is the default
  (Appliance's painted cross, lens, chevrons and eye, Lucide for the rest);
  `ApplianceThemeData.ownGlyphs.merge(RawGlyphs.icons({RawGlyph.close: myClose}))` swaps one.
- **Motion.** `motion: ApplianceMotion(press:, release:, snap:, lamp:, lid:, slide:)`: how a key goes down and comes
  back, how a selector snaps, how a lamp lights, how a lid opens and a panel slides, each a `RawMotion`
  (`RawMotion.spring`, `.timed` or `.none`). `ApplianceMotion.off` stills every part. Reduce Motion is honoured
  either way.
- **Your own values.** `extensions: RawThemeExtensions([BrandGlow(...)])` carries an app's own typed values (a
  `RawThemeExtension` each) beside the theme, blended with it on a change of brightness; read one with
  `ApplianceTheme.of(context).extension<BrandGlow>()`.
- **Words as widgets.** Every label, title and message takes a widget. A `Text` is drawn in Appliance's lettering,
  centred on its capitals as a key's printing is; any other widget (a `Row` with an icon, a `Text.rich`) is laid
  out as given, in the part's text style and icon colour. Fields take `label:`, `hint:`, `helper:` and `error:`
  widgets beside their `labelText:`-style strings; a table's `cellBuilder:` and a tree's `itemBuilder:` draw cells
  and items as any widget; a select item takes a `leading:` glyph and a dialog an `icon:`. A screen reader reads a
  `Text`'s words; give any other widget the part's `semanticLabel` where it has one.
- **Tap targets.** `ApplianceThemeData(tapTargets:)`, 40 by 40 for a finger and 24 by 24 for a pointer by default.
- **One part, or one subtree.** Every part takes a `style:` (`ApplianceStyle`) over its part theme in
  `ApplianceThemeData`; `ApplianceTheme.of(context)` reads the theme in scope. A part's style reaches its face:
  `shape` (any `OutlinedBorder`; a bevel or a notch is moulded along its path), `corners`, `side` (an edge at its
  width), `depth` (1 raised, 0 level, -1 sunken) and `shadows` (cast in place of the moulded shade).
  `ApplianceButton.styleFrom(fill:, foreground:, side:, shape:, depth:, shadows:, ...)` makes a style from single
  values; its colours hold in every state, as Appliance answers a press with the key's travel and light.
  `ApplianceSurface` with `ApplianceFace` draws parts of your own in the same plastic, under the theme's signature.
- **Measure.** `ApplianceScreen(maxWidth:)` holds the top bar, the body and the footer to one width, 1200 by
  default, so the bar's title and the footer's buttons line up with the content; a form or a settings page reads best
  at 640.
- **Pages.** `ApplianceApp` raises its home and named routes in Appliance's page change; push a page with
  `Navigator.of(context).push(AppliancePageRoute(builder: ...))`, and a router's list takes `AppliancePage`. An app
  that keeps `MaterialApp` gives its `ThemeData` `PageTransitionsTheme(builders: appliancePageTransitions)` so a
  `MaterialPageRoute` moves the same way.

### Your style on every part

One style through the theme: keys and fields 40 high, choices 28 (their targets stay 40), every face cornered 12
with a 2 px side.

```dart
ApplianceThemeData ours(ApplianceThemeData base) {
  ApplianceStyle style({double? height}) => ApplianceStyle(
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
    side: WidgetStatePropertyAll(BorderSide(color: base.colors.printMuted, width: 2)),
    fixedSize: height == null ? null : WidgetStatePropertyAll(Size.fromHeight(height)),
  );
  return base.copyWith(
    buttonStyle: style(height: 40),
    filledButtonStyle: style(height: 40),
    textFieldStyle: style(height: 40),
    toggleStyle: style(height: 28),
    chipStyle: style(height: 28),
    panelStyle: style(),
  );
}

// ApplianceApp(theme: ours(ApplianceThemeData.light()), darkTheme: ours(ApplianceThemeData.dark()), home: ...)
```

One part, over its theme slot:

```dart
ApplianceIconButton(
  icon: const Icon(LucideIcons.timer),
  semanticLabel: 'Timer',
  onPressed: () {},
  style: const ApplianceStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(32)),
    shape: WidgetStatePropertyAll(CircleBorder()),
  ),
)
```

### Four presets

Four starting points, written with the API above alone; the example app carries them in
`example/lib/presets/appliance_presets.dart`. Each is a style and its own colours by day and by night. The style is
everything but the colours (texture, moulding, corners, lamps, knobs, readout, keys, density), so
`toyStyle(ApplianceColors.from(brightness: Brightness.light, signal: brand))` puts Toy radio in a brand's colours.
Copy the one nearest your product and change what you like.

**Lab bench.** An instrument: smooth cool-white plastic, a cobalt signal, tighter corners, ring lamps, compact controls.

```dart
/// Lab bench: smooth plastic, tighter corners, ring lamps, compact controls.
ApplianceThemeData labStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  density: RawDensity.compact,
  texture: ApplianceTexture.none,
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(0.75),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.ring),
);

/// Lab bench's colours: cool-white plastic and a cobalt signal.
ApplianceColors labColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE3EAF2),
  signal: const Color(0xFF2160D6),
);
```

**Toy radio.** A child's radio: stippled buttercup plastic, a violet signal, the roundest corners, pill lamps, smooth
knobs marked with a dot.

```dart
/// Toy radio: stippled plastic, the roundest corners, pill lamps, smooth
/// knobs marked with a dot.
ApplianceThemeData toyStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  texture: const ApplianceTexture(kind: ApplianceTextureKind.stipple),
  shapeScheme: ApplianceThemeData.defaultShapeScheme.copyWith(
    corners: ApplianceThemeData.defaultShapeScheme.corners.scaled(1.4),
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.pill),
  knob: const ApplianceKnobStyle(
    form: ApplianceKnobForm.smooth,
    mark: ApplianceKnobMark.dot,
  ),
);

/// Toy radio's colours: buttercup plastic (by day each part at its own tone
/// in the buttercup, more of its colour than `finish` gives) and a violet
/// signal.
ApplianceColors toyColors(Brightness brightness) {
  const buttercup = Color(0xFFFFD34D);
  final colors = ApplianceColors.from(
    brightness: brightness,
    finish: buttercup,
    signal: const Color(0xFF6B45D8),
  );
  if (brightness == Brightness.dark) return colors;
  final plastic = RawHct.fromColor(buttercup).withChroma(34);
  Color at(Color c) => plastic.withTone(RawHct.fromColor(c).tone).toColor();
  return colors.copyWith(
    housingTop: at(colors.housingTop),
    housingBottom: at(colors.housingBottom),
    face: at(colors.face),
    well: at(colors.well),
    trough: at(colors.trough),
    keyTop: at(colors.keyTop),
    keyBottom: at(colors.keyBottom),
    keyDownTop: at(colors.keyDownTop),
    keyDownBottom: at(colors.keyDownBottom),
  );
}
```

**Mixing desk.** A studio console: graphite plastic behind a perforated grille, a red signal, bar lamps, a short key
travel, compact controls.

```dart
/// Mixing desk: a perforated grille, bar lamps, a short key travel, compact
/// controls.
ApplianceThemeData deskStyle(ApplianceColors colors) => ApplianceThemeData(
  colors: colors,
  density: RawDensity.compact,
  texture: const ApplianceTexture(
    kind: ApplianceTextureKind.perforated,
    strength: 0.6,
  ),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.bar),
  moulding: const ApplianceMoulding(travel: 1),
);

/// Mixing desk's colours: graphite plastic and a red signal (the danger
/// lamp turns away from it).
ApplianceColors deskColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFF3B3F46),
  signal: const Color(0xFFE0352B),
);
```

**Pocket calculator.** A calculator: satin putty plastic, round keys, fine parting lines, square lamps, an e-ink
readout.

```dart
/// Pocket calculator: satin plastic, round keys, fine parting lines, square
/// lamps, an e-ink readout.
ApplianceThemeData calculatorStyle(
  ApplianceColors colors,
) => ApplianceThemeData(
  colors: colors,
  texture: const ApplianceTexture(kind: ApplianceTextureKind.satin),
  moulding: const ApplianceMoulding(seamWidth: 1),
  lamp: const ApplianceLampStyle(form: ApplianceLampForm.square),
  display: ApplianceDisplayKind.eInk,
  buttonStyle: ApplianceButton.styleFrom(shape: const StadiumBorder()),
  filledButtonStyle: ApplianceButton.styleFrom(shape: const StadiumBorder()),
  iconButtonStyle: ApplianceIconButton.styleFrom(shape: const CircleBorder()),
);

/// Pocket calculator's colours: putty plastic and a teal signal.
ApplianceColors calculatorColors(Brightness brightness) => ApplianceColors.from(
  brightness: brightness,
  finish: const Color(0xFFE6DCC4),
  signal: const Color(0xFF0E8794),
);
```

A preset in its own colours, and the same style in a brand's:

```dart
final radio = ApplianceApp(
  theme: toyStyle(toyColors(Brightness.light)),
  darkTheme: toyStyle(toyColors(Brightness.dark)),
  home: const ApplianceScreen(body: Text('Stations')),
);

final brand = ApplianceApp(
  theme: toyStyle(
    ApplianceColors.from(
      brightness: Brightness.light,
      signal: const Color(0xFF1F6FA8),
    ),
  ),
  darkTheme: toyStyle(
    ApplianceColors.from(
      brightness: Brightness.dark,
      signal: const Color(0xFF1F6FA8),
    ),
  ),
  home: const ApplianceScreen(body: Text('Stations')),
);
```

## Good to know

- **Imports.** `package:appliance_ui/appliance_ui.dart` holds every part and re-exports Flutter's widgets
  (`package:flutter/widgets.dart`), ui_core (the `Raw*` parts, `RawForm`, `RawNamedPalette`, `RawWidgetsLocalizations`)
  and Lucide's `LucideIcons`, so a page needs no other import for `Widget`, `Text` or an icon. material_ui and
  cupertino_ui come with it as dependencies (a field is Flutter's text field underneath), not re-exported.
- **The app and the host.** `ApplianceApp` is the one mount: `ApplianceHost` (the theme for the brightness in force
  and the layer toasts show in), Appliance's page change, Appliance's thin scroll bar on a desktop
  (`ApplianceScrollBehavior`), ui_core's words and the Material and Cupertino words a text field's menu reads. An app
  that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `ApplianceHost` in its `builder`, above the
  navigator, and gets the same Appliance, the page change aside (see Pages). Call
  `await applianceLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first
  frame is set in the bundled Barlow and Lucide's icons; on the web the icons otherwise draw as empty boxes until they
  arrive.
- **The shell.** `ApplianceScaffold` puts its destinations in a bottom bar below 600 wide (a second row when their
  names need it), in a rail from 600 and in a side panel from 1024; pass the current one in `selectedIndex` and
  change it in `onSelected`. `ApplianceScaffold.branches` gives each destination a navigator of its own: a pushed
  page keeps the rail or the side panel beside it while the phone's bottom bar steps away, back pops it, and choosing
  the current destination again pops to its first page. Back from a first page goes to the first destination;
  `backBehavior: RawBranchBackBehavior.history` goes to the one chosen before, and `none` leaves the app. From 1024
  wide `header` stands at the side panel's top, `sideLegend` over its destinations and `sideFooter` at its foot;
  `railLeading` is the rail's top and `action` the app's main action. `navigatorKeys` lets the app push onto a
  destination from outside it (a notification opening an order). A destination's first page is built once and kept,
  a form's entries included: clear the form after a save, or give the page a new key to start it fresh. Without
  branches, `ApplianceScaffold(body:)` shows one page per destination and keeps no pages of its own.
- **Pages and rows.** An `ApplianceScreen` is a top bar, a body that scrolls unless `scroll: false` and a `footer`
  for its main button. Rows and controls stand on a plate: `AppliancePanel` or `ApplianceListGroup`, a raised
  faceplate; a description list, a heading or a status view stands on the case itself. An `ApplianceListTile` is one
  button: a tag or words at its end are part of the row's name, and a control at its end (a switch, a "…" button)
  stays a button of its own, to a press and to a screen reader. `selected: true` marks the row whose item is open
  beside the list, and `showChevron` says whether the row shows that it opens a page.
- **Row actions.** `ApplianceSwipeActions` takes `ApplianceSwipeAction`s (`label`, `onPressed`, and
  `isDestructiveAction` for a red key, as Appliance's buttons and dialogs say it). A pointer drags the row open as a finger swipes it,
  but nothing on screen says it slides, so on a desktop give the row a visible action for the same command too: a
  trailing menu or key.
- **Forms.** `ApplianceTextFormField` is the form field: in an `ApplianceForm`, `ApplianceForm.submit(context)`
  checks every field, shows each error under its field and moves focus to the first, or saves each field and calls
  `onSubmitted`; `ApplianceForm.reset(context)` puts the fields' text back. `ApplianceSelect`, `ApplianceDatePicker`,
  `ApplianceSwitch`, `ApplianceCheckbox`, `ApplianceRadioGroup`, `ApplianceSegmentedButton` and `ApplianceSlider`
  keep their own value: they take `value` and `onChanged`, the form's submit and reset pass them by, and the app
  puts their values back from its own state, as the example's Cancel does. To make one of them check itself with the
  form, stand it in ui_core's `RawFormField` and hand it the field's `value`, `errorText` and `didChange`, with one
  focus node on both so a failed submit can focus it. A text field has no required mark of its own: stand it in
  `ApplianceField(labelText:, required: true)` and leave its own `labelText` null; the label reads "Title *" and a
  screen reader hears it once. A field checks itself on submit, then as it is edited after a failed one;
  `autovalidateMode: AutovalidateMode.onUserInteraction` checks it from its first edit. With a controller, a field's
  first value is the controller's text when it was last built, so to clear a form after a save, reset it and then
  clear the controllers. In a column every field takes the column's width.
- **Dates.** `ApplianceDatePicker` shows its hint until it has a day, then the day with its year ("Nov 9, 2026" in
  English), as `ApplianceFormat.date(context, day)` writes it for a page; below 600 wide its month opens in a sheet.
- **Dialogs and toasts.** `showApplianceDialog` completes with the answer the dialog pops with; `isAlert: true`
  makes a question a screen reader hears as an alert, which a tap outside leaves standing while Escape still answers.
  `showApplianceToast(context, message, actionLabel:, onAction:)` offers an undo. A toast stands 4 seconds, 10 with an
  action, and `persist: true` keeps it until it is dismissed; `duration:` sets another time.
- **Labels.** A switch alone or a slider is named by its `semanticLabel`. A slider shows no figure of its own: stand
  it in an `ApplianceField` whose `helperText` says its value ("120%") and give `semanticFormatterCallback` the
  same words, for `ApplianceSlider` and `ApplianceRangeSlider`. A field in error lights its edge in the danger colour,
  focused or not, and a screen reader hears its message as an error.
- **Keyboard and focus.** Tab reaches each control, the arrow keys move between tabs, rail destinations and a
  slider's steps, and Escape closes menus and dialogs.
- **Text size.** Appliance follows the ambient text scale, the system's or the app's; to offer a text-size setting,
  set `MediaQuery`'s `textScaler` in the app's `builder`, above `ApplianceHost`.
- **Touch.** Controls stand at the theme's tap targets (`ApplianceThemeData.tapTargets`, ui_core's 40 by 40 for a
  finger unless given), or at an app's `RawTapTargetScope`.
- **Languages and right to left.** Under a right-to-left `Directionality` the navigation, rows, sliders, steppers and
  arrows mirror. Give `ApplianceApp` `supportedLocales: RawWidgetsLocalizations.supportedLocales`: the parts' own
  words (Cancel, Search, the calendars' months and days, the time pickers) come in ui_core's 30 languages. A text
  field's menu (Copy, Paste) is in English; for it in the reader's language, add material_ui's
  `GlobalMaterialLocalizations.delegates` to `localizationsDelegates`, so no `flutter_localizations` is needed. The
  app supplies its own destination names, button labels and messages.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. appliance_ui depends on ui_core
^1.0.1 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Barlow uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
