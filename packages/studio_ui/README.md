# studio_ui

Studio is a design system for Flutter that draws an app as audio hardware: brushed metal panels, keys that light,
glass readouts, faders, meters and transport keys, across a full kit of navigation, forms, lists, overlays and charts,
by day and by night, in Studio's anodised finish or one of the app's own.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/desktop_light.webp" width="72.7%" alt="Studio on a 1024 × 768 desktop by day: a podcast's episodes on a pane of glass beside the open episode's form, on brushed silver, an amber-lit Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/phone_light.webp" width="25.2%" alt="Studio on a 375 × 812 phone by day: the episodes list with status tags on brushed silver, above a bank of keys for the destinations.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Studio on a 1024 × 768 desktop by night: the same episodes and form on graphite metal, amber lamps lit.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/phone_dark.webp" width="25.2%" alt="Studio on a 375 × 812 phone by night: the episodes list and the bank of keys on graphite metal.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=studio) · [API
reference](https://pub.dev/documentation/studio_ui/latest/)

## Install

```sh
flutter pub add studio_ui
```

## A first app

```dart
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(
  const StudioApp(
    home: StudioScreen(
      topBar: StudioAppBar(title: Text('Episodes')),
      body: StudioListGroup(
        children: [StudioListTile(title: Text('Room tone'))],
      ),
    ),
  ),
);
```

`StudioApp` is the whole app: Studio's theme by day and by night (the platform's, or `brightness:`), its toasts and
the metal under every page, Studio's page change for every route, its scroll bars, and the words every part says,
the text selection menu's included. `StudioApp.router` takes a `routerConfig` (go_router's, say). A project made
from Flutter 3.50's template imports material_ui in `lib/main.dart` and starts a `MaterialApp`: replace that file
with the app above.

`example/lib/main.dart` grows this into the app in the pictures, a podcast recorder: three destinations, an episodes
list that opens each episode beside it on a wide window and on its own page on a phone, a form that checks itself and
takes a date, a dialog answered, and settings that choose day or night and the finish (Studio's own, or a teal of the
app's own), each finish with its `StudioPaletteSwatch`. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) sets every part on its page, by day and by night, beside Roomtone, a sample podcast app.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `StudioApp` (`.router`), `StudioHost`, `StudioPageRoute`, `StudioScrollBehavior`, `StudioAppShell` (`.branches`), `StudioShellAction`, `StudioScaffold`, `StudioScreen`, `StudioPage`, `StudioAppBar`, `StudioNavigationBar`, `StudioNavigationRail`, `StudioSideNavigation`, `StudioTabBar`, `StudioMenuBar`, `StudioBreadcrumb`, `StudioPagination`, `StudioSectionHeader`, `StudioSplitView`, `StudioStepProgress`, `StudioPageDots`, `StudioCommandPalette`, `showStudioCommandPalette` |
| Forms | `StudioButton` (`.lit`), `StudioIconButton`, `StudioTransportKey`, `StudioSplitKey`, `StudioFloatingKey`, `StudioToggleBank`, `StudioKeyRow`, `StudioLink`, `StudioForm`, `StudioFormField`, `StudioTextField`, `StudioTextFormField`, `StudioPasswordField`, `StudioSearchField`, `StudioCodeField`, `StudioInputGroup`, `StudioTagInput`, `StudioSelect`, `StudioCombobox`, `StudioRadioGroup`, `StudioRadio`, `StudioPaletteSwatch`, `StudioCheckbox`, `StudioCheckRow`, `StudioSwitch`, `StudioSegmentedButton`, `StudioChip`, `StudioRating`, `StudioColorPicker`, `StudioFader`, `StudioRangeFader`, `StudioKnob`, `StudioStepper`, `StudioDatePicker`, `StudioDateRangePicker`, `StudioTimePicker`, `StudioCalendar`, `StudioWheelPicker`, `StudioFileDrop` |
| Lists and data | `StudioListGroup`, `StudioListTile`, `StudioSwipeRow`, `StudioReorderableList`, `StudioDescriptionList`, `StudioTable`, `StudioDataTable`, `StudioTree`, `StudioTimeline`, `StudioDisclosure`, `StudioScrollArea`, `StudioPullToRefresh`, `StudioDisplay`, `StudioReadout`, `StudioMedia`, `StudioCarousel`, `StudioAvatar`, `StudioAvatarGroup`, `StudioKbd`, `StudioSurface` (`AnimatedStudioSurface`), `StudioFace`, `StudioGroove`, `StudioPanel`, `StudioLegend` |
| Overlays | `StudioDialog`, `showStudioDialog`, `showStudioBottomSheet`, `showStudioSideSheet`, `showStudioActionSheet`, `StudioSheet`, `StudioMenu`, `StudioPopover`, `StudioHoverCard`, `StudioTooltip` |
| Feedback | `showStudioToast`, `StudioToaster`, `StudioTag`, `StudioBadge`, `StudioBanner`, `StudioStatusView`, `StudioErrorState`, `StudioLoadingState`, `StudioSkeleton`, `StudioProgressBar`, `StudioSpinner`, `StudioMeter`, `StudioLamp`, `StudioLampRing` |
| Charts | `StudioLineChart`, `StudioAreaChart`, `StudioBarChart`, `StudioPieChart`, `StudioSparkline` |

## Colour

Studio's own finish is **anodised**: silver by day and graphite by night under amber lamps (`StudioThemeData.light()`
and `.dark()`, what `StudioApp` wears when given no theme). An app's own finish comes from `StudioThemeData.from`:
its lamp colour (`indicator`) and, if it names one, the tint of its metal (`finish`), a theme for each brightness.

```dart
import 'package:studio_ui/studio_ui.dart';

const lamp = Color(0xFF2CD4C0);
const metal = Color(0xFF7FA8AC);

void main() => runApp(
  StudioApp(
    theme: StudioThemeData.from(indicator: lamp, finish: metal),
    darkTheme: StudioThemeData.from(
      indicator: lamp,
      finish: metal,
      brightness: Brightness.dark,
    ),
    home: const StudioScreen(
      topBar: StudioAppBar(title: Text('Episodes')),
      body: StudioListGroup(children: [StudioListTile(title: Text('Room tone'))]),
    ),
  ),
);
```

The colours are drawn as given: no word is walked lighter or darker to reach a ratio, so the lamp and the metal you
name are the ones on screen; the light from the top and the depths of the metal stay Studio's. To check a finish of
your own, run ui_core_test's `DesignContrastCheck` and
`DesignToneCheck` over a screen in it, by day and by night, in a widget test. To let a listener choose among
finishes, describe each as a `RawNamedPalette` (its lamp first and its metal last as swatches) and show it with
`StudioPaletteSwatch`, in a `StudioRadioGroup`'s `secondaryOf` as the example's settings do. The
[docs page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio/) has ready-made finishes to
copy.

## Make it yours

Everything Studio draws is a setting with the look's own as its default: an app changes what it likes and keeps the
rest. Nothing is held to a range; a radius, a colour, a depth or a glow given is drawn as given.

- **Light and dark.** `StudioApp(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new theme or brightness eases in.
- **Colours.** `StudioThemeData.from(indicator:, finish:)` lights the gear in your colour and anodises its metal in
  the finish's hue; `StudioThemeData(colors:)` and `copyWith(colors:)` take a `StudioColors` as given, no colour
  walked lighter or darker. Your own text reads the theme's tokens (`context.studioTheme.colors`: `legend` for words
  on the metal, `onDisplay` on glass, `litLegend` a lit word).
- **Signature options.** On the theme, each a value with `copyWith` and `lerp`:
  - `panel`, the metal: `StudioPanelMaterial.brushed` (the default), `.anodised`, `.beadBlasted`, `.mattePlastic`
    or `.powderCoat`, or your own grain, grain strength and sheen; `cheeks` puts wood (`walnut`, `teak` or any
    colour) at a panel's two ends.
  - `display`, the readout glass: `StudioDisplayTech.glass` (the default), `.lcd`, `.vfd`, `.ledSegment` or
    `.oled`, or your own glass, ink and glow; `figures: StudioFigures.segments` draws a readout's figures as
    seven-segment digits.
  - `knob`: `StudioKnobForm.standard`, `.smooth`, `.knurled`, `.fluted`, `.chickenHead`, `.skirted` or `.encoder`,
    or your own ridges, flutes, pointer, skirt and cap.
  - `key`, how a key stands and travels: `StudioKeyForm.cap`, `.rubberPad`, `.membrane` or `.mechanical`.
  - `legend`, how words sit on a key: `StudioLegendPrint.printed`, `.engraved` or `.backlit`.
  - `lamp`: `StudioLampForm.round`, `.square`, `.bar`, `.ring` or `.jewel`, and how far its light spills.
- **Corners.** The theme's `shapeScheme` sets every part's radius by step; a style's `corners` (`RawCorners`) sets
  one part's corners by step, start and end as it reads, and its `shape` any outline, drawn as given (a stadium on a
  key is a pill). `StudioThemeData.shapeLimits` suggests the radii that read as milled hardware, for an app that
  wants to stay near the look; the parts do not hold to it. The scheme leaves lamps, knobs, switches, faders and tabs in their forms; a style's shape or radius on a switch or a
  fader draws its slot in that outline.
- **Texture.** `textureStrength` brushes the metal from 0 (smooth) through 1 (the default grain) and on; high-contrast
  mode takes the grain off.
- **Type and density.** A theme's `typeface` takes any `RawTypeface` (a family, its package, its cap height and
  fallbacks; `RawTypeface.fromAsset` reads the cap height from the font file) for a brand or a script; `StudioApp(density:)` (`StudioDensity.compact` and its kin) sets how
  tight the controls stand, never their touch targets.
- **Sizes and shapes on every part.** Each part reads every style slot it has a place for, from its `style:`,
  then its slot on the theme, then the look's own: fixed, least and most size, shape, radius and corners, side, depth
  and shadows, padding, text style, icon size, cursor and tap target. A slot a part has no place for is named in its
  `style` doc ("`x` doesn't apply: ..."). `tapTargetSize` raises a part's reach and never takes it under the
  floor of 40, so a 20-point checkbox keeps a 40 target. What a part draws inside its outline (a switch's window, a
  fader's lit run) follows the outline. A plain `side` gives a rim its width in every state, and a part in error
  keeps its danger colour on it. For the whole app, on the theme:

  ```dart
  final theme = StudioThemeData.anodised(Brightness.light).copyWith(
    checkboxStyle: StudioStyle.from(fixedSize: const Size.square(28)),
    buttonStyle: StudioStyle.from(
      minimumSize: const Size(0, 40),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      side: const BorderSide(width: 2),
    ),
  );
  ```

  For one part, by its parameter (it wins over the theme):

  ```dart
  StudioKnob(
    value: 0.4,
    onChanged: (value) {},
    semanticLabel: 'Gain',
    style: StudioStyle.from(fixedSize: const Size.square(64)),
  );
  ```
- **One part, or one subtree.** Every part has a theme in `StudioThemeData.components` (`StudioComponentThemes`:
  `button`, `textField`, `knob`, `readout`, `lamp`, `menu`, `table` and the rest, set through
  `copyWith(buttonStyle: ...)` or `components:`) and a `style:` of its own, both a `StudioStyle`: fill,
  foreground, icon colour, edge, side, shape, border radius, corners, padding, minimum, maximum and fixed size,
  alignment, text style, icon size, cursor, depth, shadows, tap target size, motion and the background and foreground
  builders, each by state, the widget's winning. `StudioTheme(data:)` restyles a subtree and `AnimatedStudioTheme` eases it from one theme to the next.
  `StudioSurface`, `StudioFace`, `StudioGroove`, `StudioPanel`, `StudioLamp` and `StudioReadout` are public,
  for controls of your own in the same materials.
- **Glyphs.** The theme's `glyphs` draw each role the parts share (back, close, search, the sort arrows and the rest):
  `copyWith(glyphs: const RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX}))` swaps one, or give builders
  (`RawGlyphs({RawGlyph.close: (context) => ...})`) for glyphs of your own; `StudioGlyph(RawGlyph.close)` draws the
  theme's in your own parts.
- **Motion.** The theme's `motion` (`StudioMotion`) holds the springs: a key's press, a toggle's throw, a knob's
  detent, a lit bar's move, a lamp and an overlay. A part's style can give its own `motion` (a spring, a timed
  `RawMotion` or `RawMotion.none`); Reduce Motion and `RawMotionScope` still quiet them.
- **Tap areas and tokens of your own.** `tapTargets` (`RawTapTargets`) sets the least tap area for a finger and a
  pointer; `extensions` holds an app's own `RawThemeExtension`s on the theme, lerped with it and read with
  `theme.extension<T>()`.
- **Your own words and glyphs.** A label, title, message or note is a widget: a `Text` is drawn in Studio's
  lettering (its own style merged over the part's), any other widget as given; the part's semantics read a `Text`'s
  words. Fields take `label`, `hint`, `helper` and `error` widgets beside their strings; `StudioTabBar` takes
  its tabs as widgets (a glyph and words in a `Row`); `StudioSelect`, `StudioCombobox` and `StudioTagInput` take
  an `optionBuilder`, `StudioTree` a `labelBuilder` and `StudioTooltip` its `content`.
- **Pages.** `StudioApp` opens its routes and named routes in Studio's way, the iOS back gesture included; push
  a page yourself with `StudioPageRoute`, and with a router such as go_router return a `StudioPage` from a route's
  `pageBuilder`.

Six presets in `example/lib/presets/presets.dart` are written as an app writes its own: a name, a line on what it
is, a style (the hardware, its sizes, the density and how a chosen row shows, over any colours, naming none of its own) and the
light and finish it comes in, by day and by night. Between them every option appears. The shape they share, and how a
preset becomes a theme in its own colours or in any other:

```dart
import 'package:flutter/widgets.dart';
import 'package:studio_ui/studio_ui.dart';

/// A preset: its name, a line on what it is, its style over any colours, and its own colours by day and by night.
typedef StudioPreset = ({
  String name,
  String description,
  StudioThemeData Function(StudioThemeData theme) style,
  StudioColors Function(Brightness brightness) colors,
});

/// [preset]'s theme at [brightness]: its style over its own colours, or over [colors] (another palette, an app's own)
/// when given.
///
/// `StudioApp(theme: presetTheme(valveAmp, Brightness.light), darkTheme: presetTheme(valveAmp, Brightness.dark))`
StudioThemeData presetTheme(
  StudioPreset preset,
  Brightness brightness, {
  StudioColors? colors,
}) =>
    preset.style(StudioThemeData(colors: colors ?? preset.colors(brightness)));

/// [theme] with a chosen row's slot washed in its indicator, so the chosen row shows at a glance by day and by night.
StudioThemeData chosenRows(StudioThemeData theme) {
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  final wash = Color.lerp(c.displayLow, c.indicator, night ? 0.16 : 0.22)!;
  return theme.copyWith(
    listTileStyle: StudioStyle(
      fill: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? wash : null,
      ),
    ),
  );
}

/// [theme] with its hardware's own sizes: checkboxes and radios a [box] square, switches a [toggle] slot, knobs a
/// [knob] across and, when given, keys at least [keyHeight] high. Each stays one of Studio's parts: a key, a slot, a
/// knob, only larger or smaller.
StudioThemeData sizedParts(
  StudioThemeData theme, {
  required double box,
  required Size toggle,
  required double knob,
  double? keyHeight,
}) {
  final choice = StudioStyle.from(fixedSize: Size.square(box));
  final key = keyHeight == null
      ? null
      : StudioStyle.from(minimumSize: Size(0, keyHeight));
  return theme.copyWith(
    checkboxStyle: choice,
    radioStyle: choice,
    switchStyle: StudioStyle.from(fixedSize: toggle),
    knobStyle: StudioStyle.from(fixedSize: Size.square(knob)),
    buttonStyle: key,
    litButtonStyle: key,
  );
}

/// The colours [StudioThemeData.from] makes of an [indicator] and a [finish], with the lit legends by day in
/// [dayInk], a deeper tone of the light that reads on a pale key.
StudioColors litColors(
  Brightness brightness, {
  required Color indicator,
  Color? finish,
  required Color dayInk,
}) {
  final c = StudioThemeData.from(
    indicator: indicator,
    finish: finish,
    brightness: brightness,
  ).colors;
  return brightness == Brightness.dark ? c : c.copyWith(litLegend: dayInk);
}
```

**Broadcast desk.**

```dart
/// Broadcast desk: anodised metal, a vacuum-fluorescent display, encoders and mechanical keys.
final StudioPreset broadcastDesk = (
  name: 'Broadcast desk',
  description:
      'Anodised metal, a vacuum-fluorescent display, small encoders, mechanical keys with engraved legends, square '
      'lamps, compact with small choice keys; its own colours are slate metal under an amber light.',
  style: (theme) => chosenRows(
    sizedParts(
      theme.copyWith(
        density: StudioDensity.compact,
        panel: StudioPanelMaterial.anodised,
        display: StudioDisplayTech.vfd.copyWith(ink: theme.colors.indicator),
        knob: StudioKnobForm.encoder,
        key: StudioKeyForm.mechanical,
        legend: StudioLegendPrint.engraved,
        lamp: StudioLampForm.square,
      ),
      box: 20,
      toggle: const Size(44, 24),
      knob: 36,
    ),
  ),
  colors: (brightness) => litColors(
    brightness,
    indicator: const Color(0xFFFFB347),
    finish: const Color(0xFF3A4A5E),
    dayInk: const Color(0xFF8F5200),
  ),
);
```

**Valve amp.**

```dart
/// Valve amp: powder coat between walnut cheeks, chicken-head knobs and a jewel pilot lamp.
final StudioPreset valveAmp = (
  name: 'Valve amp',
  description:
      'Powder coat between walnut cheeks, big chicken-head knobs, large toggles, a jewel pilot lamp; its own colours '
      'are cream metal under a warm red light.',
  style: (theme) => chosenRows(
    sizedParts(
      theme.copyWith(
        panel: StudioPanelMaterial.powderCoat.copyWith(
          cheeks: StudioPanelMaterial.walnut,
        ),
        knob: StudioKnobForm.chickenHead,
        lamp: StudioLampForm.jewel,
      ),
      box: 28,
      toggle: const Size(60, 32),
      knob: 56,
    ),
  ),
  colors: (brightness) => litColors(
    brightness,
    indicator: const Color(0xFFE4572E),
    finish: const Color(0xFFD8C49A),
    dayInk: const Color(0xFFA8361A),
  ),
);
```

**Synth.**

```dart
/// Synth: matte plastic, LED segment figures, knurled knobs and rubber pads lit from behind.
final StudioPreset synth = (
  name: 'Synth',
  description:
      'Matte plastic, LED segment figures, small knurled knobs, big rubber pads with legends lit from behind, bar '
      'lamps; its own colours are dark plastic under a red light.',
  style: (theme) => chosenRows(
    sizedParts(
      theme.copyWith(
        panel: StudioPanelMaterial.mattePlastic,
        display: StudioDisplayTech.ledSegment,
        knob: StudioKnobForm.knurled,
        key: StudioKeyForm.rubberPad,
        legend: StudioLegendPrint.backlit,
        lamp: StudioLampForm.bar,
      ),
      box: 26,
      toggle: const Size(56, 32),
      knob: 40,
      keyHeight: 52,
    ),
  ),
  colors: (brightness) => litColors(
    brightness,
    indicator: const Color(0xFFFF4130),
    finish: const Color(0xFF34302E),
    dayInk: const Color(0xFFB81E10),
  ),
);
```

**Lab bench.**

```dart
/// Lab bench: bead-blasted metal, an LCD, skirted knobs and membrane keys.
final StudioPreset labBench = (
  name: 'Lab bench',
  description:
      'Bead-blasted metal, a grey-green LCD, skirted knobs with a scale, membrane keys, ring lamps, comfortable with '
      'large choice keys; its own colours are beige metal under a green light.',
  style: (theme) => chosenRows(
    sizedParts(
      theme.copyWith(
        density: StudioDensity.comfortable,
        panel: StudioPanelMaterial.beadBlasted,
        display: StudioDisplayTech.lcd,
        knob: StudioKnobForm.skirted,
        key: StudioKeyForm.membrane,
        lamp: StudioLampForm.ring,
      ),
      box: 30,
      toggle: const Size(64, 34),
      knob: 52,
    ),
  ),
  colors: (brightness) => litColors(
    brightness,
    indicator: const Color(0xFF2FBF71),
    finish: const Color(0xFFC9BD9A),
    dayInk: const Color(0xFF1B7444),
  ),
);
```

**Hi-fi.**

```dart
/// Hi-fi: brushed metal between teak cheeks, a vacuum-fluorescent display and fluted knobs.
final StudioPreset hiFi = (
  name: 'Hi-fi',
  description:
      'Brushed metal between teak cheeks, a vacuum-fluorescent display, a big fluted volume knob, slim toggles, small '
      'keys with engraved legends; its own colours are the silver under a cyan light.',
  style: (theme) => chosenRows(
    sizedParts(
      theme.copyWith(
        panel: StudioPanelMaterial.brushed.copyWith(
          cheeks: StudioPanelMaterial.teak,
        ),
        display: StudioDisplayTech.vfd,
        knob: StudioKnobForm.fluted,
        legend: StudioLegendPrint.engraved,
      ),
      box: 18,
      toggle: const Size(56, 22),
      knob: 68,
    ),
  ),
  colors: (brightness) => litColors(
    brightness,
    indicator: const Color(0xFF4FD8E6),
    dayInk: const Color(0xFF0B6F7A),
  ),
);
```

**Field recorder.**

```dart
/// Field recorder: anodised metal, an OLED panel, smooth knobs and backlit rubber pads.
final StudioPreset fieldRecorder = (
  name: 'Field recorder',
  description:
      'Anodised metal, an OLED panel, small smooth knobs, rubber pads with backlit legends, small choice keys; its own '
      'colours are black metal under a violet light.',
  style: (theme) => chosenRows(
    sizedParts(
      theme.copyWith(
        panel: StudioPanelMaterial.anodised,
        display: StudioDisplayTech.oled,
        knob: StudioKnobForm.smooth,
        key: StudioKeyForm.rubberPad,
        legend: StudioLegendPrint.backlit,
      ),
      box: 20,
      toggle: const Size(46, 26),
      knob: 34,
    ),
  ),
  colors: (brightness) => litColors(
    brightness,
    indicator: const Color(0xFFB38CFF),
    finish: const Color(0xFF26262A),
    dayInk: const Color(0xFF5E36B8),
  ),
);
```

Give one as `StudioApp(theme: presetTheme(valveAmp, Brightness.light), darkTheme: presetTheme(valveAmp,
Brightness.dark))`, or wear its style in another light with `presetTheme(valveAmp, brightness, colors: myColors)`.

## Good to know

- **Imports.** `package:studio_ui/studio_ui.dart` holds every part, `StudioApp`, `StudioHost` and the `LucideIcons`
  glyphs Studio draws with, and re-exports Flutter's widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`,
  the `Raw*` parts), so a file of widgets needs no other import and an app no other design system.
  `package:studio_ui/studio_parts.dart` adds what a part copied out of the package uses (its faces' painters, the
  corners, the field frame, the strip of keys); it and `package:studio_ui/studio_host.dart` keep to the package's
  version, as the main library does.
- **On another app widget.** An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `StudioHost` in
  its `builder:` (`builder: (context, child) => StudioHost(child: child!)`): it builds the themes by day and by night,
  eases a change, holds the toasts and lays the metal under every page. A `WidgetsApp` also needs a
  `pageRouteBuilder` (`StudioPageRoute` will do), and a `MaterialApp` takes Studio's page change from
  `theme: ThemeData(pageTransitionsTheme: PageTransitionsTheme(builders: studioPageTransitions))`, and Studio's scroll
  bar from `scrollBehavior: const StudioScrollBehavior()` (else its scroll views, Studio's menus and lists among them,
  wear the app widget's bar, one to a view). Register the words as under Languages below. Call `await studioLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before
  `runApp` so the first frame is set in the bundled faces.
- **The shell.** `StudioAppShell` puts its destinations (`StudioDestination`s) in a bank of keys at a phone's foot, in a rail
  from 600 wide and in a side panel from 1024, with the app's `brand`; pass the current one in `selectedIndex` and
  change it in `onSelected`. `StudioAppShell.branches` keeps a stack for each destination: a pushed page keeps the
  rail or the panel while the phone's keys step away, back pops it, and choosing the destination again returns to its
  first page. A `StudioShellAction` is the app's one main action, a lit key over each destination's first page. To
  move to another destination after an action (back to the list after a save), set `selectedIndex`; to start a
  destination's first page fresh, give it a new key. Toasts keep clear of the keys.
- **Pages and rows.** A `StudioScreen` is a bar, a body and a `footer` for the page's actions; on a wide window they
  share one centred column, `maxWidth` wide (1200 by default). A `StudioListGroup` is one pane of glass with its
  rules; a `StudioListTile` pushes its page with Flutter's own route (`showChevron` marks it), `selected: true` marks
  the row whose episode is open beside the list, and a `StudioTag` status is read as part of the row's name.
- **Row actions.** Wrap each row in a `StudioSwipeRow` inside the `StudioListGroup`: a drag toward the start (or the
  arrow keys, or a screen reader's actions) shows its keys in the metal the row leaves. Confirm a delete in a dialog.
  A pointer drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the
  row a visible action for the same command too: a trailing menu or key (the example's open episode also has Delete in
  its bar).
- **Forms.** `StudioForm` is the form: `StudioForm.submit(context)` checks every `StudioTextFormField`'s `validator`,
  shows each error in its field's help line beside a lit lamp and moves focus to the first, or calls each field's
  `onSaved` and then `onSubmit`; `StudioForm.reset(context)` puts the text fields back. `StudioSelect`,
  `StudioDatePicker`, `StudioCheckRow`, `StudioSwitch`, `StudioSegmentedButton`, `StudioRadioGroup`, `StudioFader` and
  `StudioStepper` keep their own value: they take `value` and `onChanged` from the app's state, the form passes them
  by, and the app puts them back itself after a save. A control with no words of its own (a switch) takes its label
  from a `StudioFormField` round it and keeps its own size at the line's start. With a controller, `reset` puts back
  the controller's text from the field's last build, so clear the controllers after it. `autovalidateMode:
  AutovalidateMode.onUserInteraction` checks a field from its first edit. In a form's column every field takes the
  column's width; a `StudioScreen` with `maxWidth: 600` sets Save under the fields' end.
- **Dates.** `StudioDatePicker` with no value shows its `hintText`; with a day it writes a medium date with its year
  ("Nov 9, 2026"), as `RawWidgetsLocalizations.formatMediumDate` does in the app's language. While it holds a day a
  Clear key under its calendar empties it and `onChanged` gets null; `clearable: false` keeps a day the form must
  have.
- **Dialogs and toasts.** `showStudioDialog` completes with what the dialog pops, null when dismissed; `isAlert: true`
  makes it a question that must be answered, and a `StudioButton.lit` with `isDestructiveAction: true` glows in the
  danger colour. `showStudioToast` says what happened. A glyph that is on (a favourite) takes the lamp's colour,
  `colors.indicator`, since Lucide draws outlines only.
- **Labels and focus.** Every part reads to a screen reader with its role and name; an icon key takes a `tooltip` for
  its name. Keyboard focus lights the part's lamp or edge, for the keyboard only. Tab visits a bank of keys, a tab bar
  or a set of radios once, and the arrows move within it; a dialog keeps focus inside and gives it back to its opener.
- **Touch and motion.** Every target is at least ui_core's floor, `RawTapTargets.of(context).floorOn()`: 40 by 40 for
  a finger, 24 by 24 for a pointer. Motion runs on springs through ui_core's `RawMotionPolicy`, which honours Reduce
  Motion.
- **Text size.** Text scales to 200%: labels wrap and keys grow.
- **Languages and right to left.** `StudioApp` registers the words the parts say themselves (Cancel, Search, a
  picker's months) in ui_core's 30 languages, Studio's own (English; extend `DefaultStudioLocalizations` for another
  language, and pass its delegate in `localizationsDelegates`) and the text selection menu's; give it
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Every word a part takes as a parameter (a field's
  hint, a key's tooltip) is the localized word when left null. On another app widget, register
  `RawWidgetsLocalizations.delegate` and `StudioLocalizations.delegate` yourself. In a right-to-left locale every
  layout mirrors, and the charts write Arabic-Indic digits in Arabic.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. studio_ui depends on ui_core
^1.0.1 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on lucide_icons_flutter, and on material_ui and cupertino_ui inside (an app needs neither).

## Licence and notices

The package uses the BSD 3-Clause License. Barlow and Noto Sans Arabic (for chart labels in Arabic) use the SIL Open
Font License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license.
Full notices are in `THIRD_PARTY_NOTICES/`.
