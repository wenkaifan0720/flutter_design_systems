# retro_desktop_ui

Retro Desktop is a design system for Flutter that draws an app as a desktop from the pixel era: square windows with
striped title bars, one-pixel bevels lit from the top left, a pixel face for the chrome and a clear one for the
reading, across a full kit of navigation, forms, lists, menus and charts, in two appearances, by day and by night, in
its own colours or your brand's.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/desktop_light.webp" width="72.7%" alt="Retro Desktop on a 1024 × 768 desktop by day: the menu bar, the book list window beside the open book's form window, square bevelled fields, a default Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/phone_light.webp" width="25.2%" alt="Retro Desktop on a 375 × 812 phone by day: the book list in ruled rows with status tags, above the strip of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Retro Desktop on a 1024 × 768 desktop by night: the same list and form windows in graphite, a lit indigo highlight.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/phone_dark.webp" width="25.2%" alt="Retro Desktop on a 375 × 812 phone by night: the book list and the strip of places in graphite.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=retro_desktop) · [API
reference](https://pub.dev/documentation/retro_desktop_ui/latest/)

## Install

```sh
flutter pub add retro_desktop_ui
```

## A first app

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    home: RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(title: Text('Books')),
      body: RetroDesktopListTile(title: Text('Stoner')),
    ),
  ),
);
```

`RetroDesktopApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `RetroDesktopApp.router` for a router,
`locale`, `builder` and the rest, as `CupertinoApp` does) and Retro Desktop's own: `theme`, `darkTheme`,
`palette`, `brightness` (null follows the device), `density` and `duration`. A new project on Flutter 3.50 starts
on `MaterialApp` with material_ui in its pubspec: swap `MaterialApp` for `RetroDesktopApp`, drop the material_ui
import, and remove the dependency if nothing else uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the appearance and Retro Desktop's palette beside two of the app's own. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) shows every part by kind, ordinary screens built from them (a form, settings, a list, a checkout, a
workspace) and the desktop's own pieces, with a panel for your own colours, light or dark, the appearance, the reading
direction and the density.

## What's inside

| Group | Parts |
|---|---|
| App and shell | `RetroDesktopApp` (`.router`), `RetroDesktopHost`, `RetroDesktopTheme`, `AnimatedRetroDesktopTheme`, `RetroDesktopScrollBehavior`, `RetroDesktopAppShell` (`.branches`), `RetroDesktopScaffold`, `RetroDesktopAppBar`, `RetroDesktopBackButton`, `RetroDesktopPageRoute`, `RetroDesktopMenuBar`, `RetroDesktopNavigationBar`, `RetroDesktopNavigationRail`, `RetroDesktopNavigationDrawer`, `RetroDesktopTabBar`, `RetroDesktopBreadcrumb`, `RetroDesktopPagination`, `RetroDesktopPageDots`, `RetroDesktopStepProgress` |
| The desk | `RetroDesktopDesktop`, `RetroDesktopWindow`, `RetroDesktopWindowScope`, `RetroDesktopWindowShade`, `RetroDesktopToolbar`, `RetroDesktopToolRule`, `RetroDesktopToolNote`, `RetroDesktopDeskStrip`, `RetroDesktopDeskIcon`, `RetroDesktopFolderGrid`, `RetroDesktopFileGrid`, `RetroDesktopSystemMark`, `RetroDesktopPixelPaint` |
| Forms | `RetroDesktopButton` (`.text`), `RetroDesktopIconButton`, `RetroDesktopSplitButton`, `RetroDesktopButtonGroup`, `RetroDesktopToggleGroup`, `RetroDesktopPopupButton`, `RetroDesktopLink`, `RetroDesktopFormField`, `RetroDesktopTextField`, `RetroDesktopTextArea`, `RetroDesktopPasswordField`, `RetroDesktopSearchField`, `RetroDesktopNumberField`, `RetroDesktopInputOtp`, `RetroDesktopInputGroup`, `RetroDesktopCombobox`, `RetroDesktopSelect`, `RetroDesktopCheckbox`, `RetroDesktopCheckRow`, `RetroDesktopRadioGroup`, `RetroDesktopSwitch`, `RetroDesktopSwitchRow`, `RetroDesktopSegmentedButton`, `RetroDesktopChoices`, `RetroDesktopChoiceBox`, `RetroDesktopChip`, `RetroDesktopSlider`, `RetroDesktopRangeSlider`, `RetroDesktopRating`, `RetroDesktopDateField`, `RetroDesktopCalendar`, `RetroDesktopDatePicker`, `showRetroDesktopDatePicker`, `RetroDesktopDateRangePicker`, `RetroDesktopTimePicker`, `showRetroDesktopTimePicker`, `RetroDesktopColorPicker`, `RetroDesktopFileUpload`, `RetroDesktopTextContextMenu` |
| Lists and data | `RetroDesktopListSection`, `RetroDesktopListTile`, `RetroDesktopList`, `RetroDesktopTaskRow`, `RetroDesktopChecklist`, `RetroDesktopReorderableListView`, `RetroDesktopTable`, `RetroDesktopDataTable`, `RetroDesktopListTable`, `RetroDesktopDescriptionList`, `RetroDesktopTreeView`, `RetroDesktopTimeline`, `RetroDesktopCard`, `RetroDesktopPictureCard`, `RetroDesktopSurface`, `RetroDesktopWell`, `RetroDesktopGroupBox`, `RetroDesktopSections`, `RetroDesktopDisclosure`, `RetroDesktopDivider`, `RetroDesktopAvatar`, `RetroDesktopAvatarGroup`, `RetroDesktopMonogram`, `RetroDesktopPicture`, `RetroDesktopMedia`, `RetroDesktopDocument`, `RetroDesktopScrollArea`, `RetroDesktopResizable` |
| Words and figures | `RetroDesktopHeadline`, `RetroDesktopEyebrow`, `RetroDesktopSectionHeader`, `RetroDesktopPartHead`, `RetroDesktopLabel`, `RetroDesktopText`, `RetroDesktopKbd`, `RetroDesktopAmount`, `RetroDesktopBigFigure`, `RetroDesktopStats`, `RetroDesktopReadings`, `RetroDesktopMeasures`, `RetroDesktopReadingHead`, `RetroDesktopFigureHero`, `RetroDesktopHeroHeader`, `RetroDesktopDayTile`, `RetroDesktopPriority`, `RetroDesktopTriangleMark` |
| Overlays | `RetroDesktopDialog`, `showRetroDesktopDialog`, `RetroDesktopBottomSheet`, `showRetroDesktopBottomSheet`, `RetroDesktopSheet`, `showRetroDesktopSheet`, `RetroDesktopActionSheet`, `showRetroDesktopActionSheet`, `RetroDesktopMenu`, `showRetroDesktopMenu`, `RetroDesktopMenuAnchor`, `RetroDesktopPopover`, `RetroDesktopTooltip`, `RetroDesktopTooltipFace`, `showRetroDesktopTooltip` |
| Feedback | `showRetroDesktopSnackBar`, `RetroDesktopSnackBar`, `RetroDesktopToaster`, `RetroDesktopBanner`, `RetroDesktopAlert`, `RetroDesktopTag`, `RetroDesktopBadge`, `RetroDesktopFlag`, `RetroDesktopLinearProgressIndicator`, `RetroDesktopCircularProgressIndicator`, `RetroDesktopSkeleton`, `RetroDesktopStatusView`, `RetroDesktopLoadingState`, `RetroDesktopEmptyState`, `RetroDesktopEmpty`, `RetroDesktopErrorState`, `RetroDesktopSuccessState`, `RetroDesktopMeter` |
| Charts | `RetroDesktopChart`, `RetroDesktopLineChart`, `RetroDesktopBarChart`, `RetroDesktopAreaChart`, `RetroDesktopPieChart`, `RetroDesktopSparkline`, `RetroDesktopScaleBar`, `RetroDesktopSpanBar`, `RetroDesktopHatchBars`, `RetroDesktopDayBars`, `RetroDesktopTreeBars`, `RetroDesktopThumbGauge`, `RetroDesktopGaugeBlock`, `RetroDesktopMonthHead`, `RetroDesktopMonthGrid`, `RetroDesktopLegend`, `RetroDesktopPixelSky`, `RetroDesktopHourStrip`, `RetroDesktopRangeShape` |
| Colour | `RetroDesktopThemeData` (`.classic`, `.from`, `.fromPalette`, `defaultPalette`), `RetroDesktopColors`, `RetroDesktopPaletteSwatch` |

`package:retro_desktop_ui/retro_desktop_parts.dart` adds the building blocks a part of your own is made of, in the
look's language: `RetroDesktopPressable` and `RetroDesktopHighlight` (the press and the focus ring), the bevels and
faces, `RetroDesktopColumn` and the grid a window's content stands on, `RetroDesktopReach` (the 40-pixel target) and
the glyph and caps helpers.

## Colour

Retro Desktop ships one palette, Classic, by day and by night: grey windows on a muted indigo desk with an indigo
highlight, and graphite with a lit indigo at night (`RetroDesktopThemeData.classic(brightness)`).
`RetroDesktopApp` and `RetroDesktopHost` take it when given no theme or palette.

- **Your brand's highlight.** `RetroDesktopThemeData.from(primary:, surface:, brightness:)` derives a whole palette
  from one brand colour: the words, the highlight and the edges each take the nearest tone of their own hue that reads
  on every ground (ui_core's `RawPalette`), with white words on the highlight by day and black by night.
- **Every colour your own.** Start from `RetroDesktopThemeData.classic(brightness).colors` and `copyWith` the desk,
  the paper, the text and the highlight; `RetroDesktopThemeData(colors:)` wears them. The machine's greys, the bevel
  colours (`bevelLight`, `bevelDark`, `bevelDarker`) and the outlines (`outline`, `control`, `pixelOutline`) are
  steps of one light, so retune them together or not at all.
- **A palette menu.** `RetroDesktopThemeData.defaultPalette` is Classic as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`: the desk, the highlight and the platinum). List it with the app's own in
  `RetroDesktopListTile`s with `RetroDesktopPaletteSwatch(palette)` (a little desk in the palette's colours, an
  icon's size) as their `leading` and the chosen one `selected`, as the example's settings do, and hand the chosen
  one to `RetroDesktopApp(palette:)`: `RetroDesktopThemeData.fromPalette` gives Classic for the default and derives
  a palette from an own one's highlight (its second swatch) and platinum (its third).

```dart
final app = RetroDesktopApp(
  theme: RetroDesktopThemeData.from(
    primary: const Color(0xFF00626F),
    brightness: Brightness.light,
  ),
  darkTheme: RetroDesktopThemeData.from(
    primary: const Color(0xFF5FD3E0),
    brightness: Brightness.dark,
  ),
  home: const RetroDesktopScaffold(body: Text('Shelf')),
);
```

**Checking it.** Pump a page in your palette, by day and by night, and run ui_core_test's checks over it:
`meetsGuideline(contrastFloorGuideline)` for every word and icon against what it sits on, and `DesignToneCheck` for
status tones that stand apart. retro_desktop_ui's own suite runs them over Classic and five palettes of its own colours, which
the [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/) gives as code to copy
(lagoon, berry, marmalade, slate and lime).

## Make it yours

Everything the look draws is a setting with the look's own as its default: an app changes what it likes and keeps the
rest. Nothing is held to a range; a radius, a width, a depth or a colour given is drawn as given.

- **Light and dark.** `RetroDesktopApp(brightness:)` left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it. A new palette or appearance shows at once, as every change of state on the period's
  desktops did; give the app a `duration` to cross-fade instead (at once under Reduce Motion all the same).
- **Appearance.** `RetroDesktopAppearance.platinum` (the default: rounded push buttons, a dark outline and a soft
  bevel, a pinstriped title bar with the title centred, a ring in the accent for focus, the wristwatch while busy) or
  `.chisel` (square, a two-step bevel that turns in when pressed, a solid title band with its buttons at the end, a
  dotted rectangle for focus, the hourglass while busy). An appearance is a value: `RetroDesktopAppearance.platinum
  .copyWith(titleBar: RetroDesktopTitleBar.chisel)` builds your own.
- **Signature options.** On the theme, each over the appearance's: `desktop` (`RetroDesktopPattern.dither`,
  `.solid()`, `.checker`, `.bricks`, `.weave`, a `.bitmap` of your own rows or a tiled `.image`),
  `titleBar` (pinstripes, band, gradient, dither or plain; the title centred or at the start; boxes or buttons),
  `bevel` (depth, hard or soft, in on press), `busy` (wristwatch or hourglass), `scrollArrows` (split, together
  or none), `strokes` (the line widths), `focus` (any width, gap and colour, outside or inside, dotted) and
  `shapes`.
- **Shapes.** `RetroDesktopShapes` gives each part its outline; `copyWith(button: const StadiumBorder())` or any
  `OutlinedBorder` is drawn as given, a `RetroDesktopBorder` cuts each corner by what you give, and a `side` is any
  width. `RawCorners` on a style shapes single corners, mirrored right to left.
- **Type.** A theme's `typeface` sets other faces for a brand or a script the bundled ones lack, each a `RawTypeface`
  (`RawTypeface(family: 'Brand', capHeight: .7)`; its `fallback` reaching every style); `textStyles`
  (`RetroDesktopTextStyles`) merges your own style over any role of `textTheme`, by name.
- **Glyphs.** A theme's `glyphs` (`RawGlyphs.icons({RawGlyph.close: myIcon})`, or a builder for any widget) replaces
  the look's glyph for a role, the chevrons, close, check, sort, search and the rest, mirrored right to left where
  it points; `RetroDesktopGlyph(RawGlyph.close)` draws a role in a part of your own.
- **Motion.** Instant by default, as the period's desktops were. A theme's `motion` (`RetroDesktopMotion`) times
  each role with a `RawMotion` (`RawMotion.timed(duration: Duration(milliseconds: 120))`, a spring, or none): a
  press, a change of state, a move, a raised surface, a page and a leaving one. Reduce Motion stops them all.
- **Tokens of your own.** `extensions:` carries an app's `RawThemeExtension`s with the theme, lerped with it;
  `theme.extension<T>()` reads one.
- **Density.** `RetroDesktopDensity.standard`, `.comfortable` (a fifth more room), `.compact` (a fifth less) or a
  share of your own changes a part's padding and gaps, never its touch target. Left unset it is compact on macOS,
  Windows and Linux and standard on touch platforms.
- **One part, or one subtree.** Each part has a theme on `RetroDesktopThemeData` (`buttonTheme`, `textFieldTheme`,
  `tableTheme`, `treeTheme`, `scrollThumbTheme` and the rest, through `copyWith`) and a `style:` of its own,
  both a `RetroDesktopStyle`: fill, foreground, icon colour, edge, overlay, side, shape, radius, corners, padding,
  least, most and fixed size, alignment, cursor, depth, shadows, tap target, motion, text style, icon size and the
  background and foreground builders, each by state, the widget's winning; `RetroDesktopStyle.from(fill:,
  foreground:, borderRadius:)` builds one from plain values. `RetroDesktopTheme(data:)` restyles a subtree,
  `RetroDesktopTheme.of(context)` reads it and `AnimatedRetroDesktopTheme` moves between themes.
- **Sizes and shapes on every part.** Each part reads every style slot it has a place for, from its `style:`,
  then its slot on the theme, then the look's own: fixed, least and most size, shape, radius and corners, side, depth
  and shadows, padding, text style, icon size, cursor and tap target. A slot a part has no place for is named in its
  `style` doc ("`x` doesn't apply: ..."). `tapTargetSize` raises a part's reach and never takes it under the
  floor of 40, so a 13-point check keeps a 40 target. A plain `side` gives a line its width and shape in every
  state: a field in error keeps its ring and a part turned off its half strength. For the whole app, on the theme:

  ```dart
  final theme = RetroDesktopThemeData.classic().copyWith(
    checkboxTheme: RetroDesktopStyle.from(fixedSize: const Size.square(20)),
    buttonTheme: RetroDesktopStyle.from(
      minimumSize: const Size(0, 40),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      side: const BorderSide(width: 2),
    ),
  );
  ```

  For one part, by its parameter (it wins over the theme):

  ```dart
  RetroDesktopButton(
    const Text('Save'),
    onPressed: () {},
    style: RetroDesktopStyle.from(fixedSize: const Size.fromHeight(32)),
  );
  ```
- **Your own words and glyphs.** A label, a title or a message is a widget: a `Text` is drawn in the look's
  lettering, any other widget as given. A field takes `label`, `hint`, `helper` and `error` widgets beside its
  strings; a table, tree, toggle group or combobox takes a builder for its cells, labels or options; a tooltip takes
  `content`.

The five presets in `example/lib/presets/presets.dart` are written as an app writes its own: a name, a line on what
it is, a style (shapes, sizes, strokes, effects, type, density and motion over any colours, naming none of its own) and the
palette it comes in, by day and by night. Between them they show every option but a desk picture of the app's own. The
shape they share, and how a preset becomes a theme in its own colours or in any other palette:

```dart
import 'package:flutter/widgets.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

/// A preset: its name, a line on what it is, its style over any colours, and its own colours by day and by night.
typedef RetroDesktopPreset = ({
  String name,
  String description,
  RetroDesktopThemeData Function(RetroDesktopThemeData theme) style,
  RetroDesktopColors Function(Brightness brightness) colors,
});

/// [preset]'s theme at [brightness]: its style over its own colours, or over [colors] (another palette of the look's,
/// an app's own) when given.
///
/// `RetroDesktopApp(theme: presetTheme(tealDesk, Brightness.light), darkTheme: presetTheme(tealDesk, Brightness.dark))`
RetroDesktopThemeData presetTheme(
  RetroDesktopPreset preset,
  Brightness brightness, {
  RetroDesktopColors? colors,
}) => preset.style(
  RetroDesktopThemeData(colors: colors ?? preset.colors(brightness)),
);
```

**Teal desk.**

```dart
/// Teal desk: the chiselled appearance on a teal dither.
final RetroDesktopPreset tealDesk = (
  name: 'Teal desk',
  description:
      'The chiselled appearance on a teal dither: the title in a band at the start with buttons at the end, arrows '
      'at both ends of a scroll bar, the compact density and the PC\'s 13-point checks and radios.',
  style: (theme) {
    // Checks and radios 13 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(13));
    return theme.copyWith(
      appearance: RetroDesktopAppearance.chisel,
      desktop: RetroDesktopPattern.dither,
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.band,
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
      scrollArrows: RetroDesktopScrollArrows.split,
      density: RetroDesktopDensity.compact,
      checkboxTheme: box,
      radioTheme: box,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopThemeData.classic(brightness).colors.copyWith(
      desktop: dark ? const Color(0xFF0B4A4A) : const Color(0xFF008080),
      desktopThreadDark: dark
          ? const Color(0xFF083838)
          : const Color(0xFF006A6A),
    );
  },
);
```

**Graphite.**

```dart
/// Graphite: greys with no hue anywhere, built fine.
final RetroDesktopPreset graphite = (
  name: 'Graphite',
  description:
      'Greys with no hue anywhere, built fine: a hairline bevel, sharper buttons under heavier rings, 14-point '
      'checks and radios, the compact density, capsule tags, a wide focus ring, a pencil hatch on the desk, dithered '
      'title bars and the scroll arrows together at the end.',
  style: (theme) => theme.copyWith(
    desktop: const RetroDesktopPattern.bitmap([
      '10000000',
      '01000000',
      '00100000',
      '00010000',
      '00001000',
      '00000100',
      '00000010',
      '00000001',
    ]),
    titleBar: const RetroDesktopTitleBar(
      finish: RetroDesktopTitleFinish.dither,
    ),
    shapes: RetroDesktopShapes.platinum.copyWith(
      button: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    // A bevel of half a point a step: a single device pixel on a 2x screen.
    bevel: const RetroDesktopBevel(depth: .5),
    strokes: const RetroDesktopStrokes(heavy: 3),
    focus: RetroDesktopFocusRing(
      color: theme.colors.highlight,
      width: 3,
      gap: 2,
    ),
    scrollArrows: RetroDesktopScrollArrows.together,
    density: RetroDesktopDensity.compact,
    // Checks and radios 14 square; their reach stays the look's.
    checkboxTheme: RetroDesktopStyle.from(fixedSize: const Size.square(14)),
    radioTheme: RetroDesktopStyle.from(fixedSize: const Size.square(14)),
    // Tags as capsules.
    tagTheme: RetroDesktopStyle.from(shape: const StadiumBorder()),
  ),
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopColors.from(
      primary: dark ? const Color(0xFFA8A8A8) : const Color(0xFF3E3E3E),
      brightness: brightness,
    ).copyWith(
      desktop: dark ? const Color(0xFF2A2A2A) : const Color(0xFFBDBDBD),
      desktopThreadDark: dark
          ? const Color(0xFF3A3A3A)
          : const Color(0xFF9A9A9A),
    );
  },
);
```

**One-bit.**

```dart
/// One-bit: its colours are the point, black and white only.
final RetroDesktopPreset oneBit = (
  name: 'One-bit',
  description:
      'Its colours are the point: black and white only, every edge in ink. Its style: square corners on a checkered '
      'desk, solid title bars, heavy rings, 12-point checks and radios and a dotted focus rectangle inside the part. '
      'An app with a pixel face of '
      'its own puts it in RetroDesktopTypeface.chrome.',
  style: (theme) {
    // Checks and radios 12 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(12));
    return theme.copyWith(
      shapes: RetroDesktopShapes.chisel,
      desktop: RetroDesktopPattern.checker,
      titleBar: RetroDesktopTitleBar.platinum,
      strokes: const RetroDesktopStrokes(heavy: 3),
      focus: RetroDesktopFocusRing(
        color: theme.colors.text,
        width: 1,
        gap: 3,
        inside: true,
        dotted: true,
      ),
      checkboxTheme: box,
      radioTheme: box,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
    final ink = dark ? white : black, paper = dark ? black : white;
    return RetroDesktopThemeData.classic(brightness).colors.copyWith(
      desktop: paper,
      desktopThreadLight: paper,
      desktopThreadDark: ink,
      platinum: paper,
      platinumLight: paper,
      platinumDark: paper,
      bevelLight: ink,
      bevelDark: ink,
      bevelDarker: ink,
      outline: ink,
      control: ink,
      controlFace: paper,
      paper: paper,
      paperDim: paper,
      divider: ink,
      text: ink,
      textSecondary: ink,
      textTertiary: ink,
      highlight: ink,
      highlightDark: ink,
      highlightMid: ink,
      highlightContainer: ink,
      onHighlight: paper,
      highlightFaceTop: ink,
      highlightFaceMiddle: ink,
      highlightFaceBottom: ink,
      thumbTop: paper,
      thumbBottom: paper,
      hatch: ink,
      shade: ink,
      titleBoxDark: ink,
      titleBoxLight: paper,
    );
  },
);
```

**Workstation.**

```dart
/// Workstation: a hard two-pixel bevel and the aligned mono face to read, in the default's colours.
final RetroDesktopPreset workstation = (
  name: 'Workstation',
  description:
      "A hard two-pixel bevel that sinks when pressed, bricks on the desk, a gradient title bar with its title at the "
      "start and buttons at the end, split scroll arrows, the comfortable density, 16-point checks and radios, "
      "controls at least 36 high and the aligned mono face to read, as a terminal's.",
  style: (theme) {
    // Checks and radios 16 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(16));
    // Buttons, fields and popups at least 36 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 36));
    return theme.copyWith(
      bevel: const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true),
      desktop: RetroDesktopPattern.bricks,
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.gradient,
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
      scrollArrows: RetroDesktopScrollArrows.split,
      density: RetroDesktopDensity.comfortable,
      typeface: const RetroDesktopTypeface(
        body: RetroDesktopTypeface.atkinsonMono,
      ),
      checkboxTheme: box,
      radioTheme: box,
      defaultButtonTheme: tall,
      buttonTheme: tall,
      textFieldTheme: tall,
      optionTheme: tall,
    );
  },
  colors: (brightness) => RetroDesktopThemeData.classic(brightness).colors,
);
```

**Paper.**

```dart
/// Paper: rounder corners, a deeper soft bevel and one reading face, in warm paper and terracotta.
final RetroDesktopPreset paper = (
  name: 'Paper',
  description:
      'Rounder corners, a deeper soft bevel, a plain title bar, one reading face for every word and figure, the '
      'comfortable density, 20-point checks and radios and controls at least 40 high, on a woven desk; its own '
      'colours are warm paper and a terracotta accent.',
  style: (theme) {
    // Checks and radios 20 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(20));
    // Buttons, fields and popups at least 40 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 40));
    return theme.copyWith(
      desktop: RetroDesktopPattern.weave,
      shapes: const RetroDesktopShapes(
        small: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        medium: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        large: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        button: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      bevel: const RetroDesktopBevel(depth: 2),
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.plain,
      ),
      typeface: const RetroDesktopTypeface(
        chrome: RetroDesktopTypeface.atkinsonNext,
        mono: RetroDesktopTypeface.atkinsonNext,
      ),
      textStyles: const RetroDesktopTextStyles(
        chrome: TextStyle(fontWeight: FontWeight.w600),
      ),
      density: RetroDesktopDensity.comfortable,
      checkboxTheme: box,
      radioTheme: box,
      defaultButtonTheme: tall,
      buttonTheme: tall,
      textFieldTheme: tall,
      optionTheme: tall,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopColors.from(
      primary: dark ? const Color(0xFFE08A62) : const Color(0xFFB5542D),
      brightness: brightness,
      surface: dark ? const Color(0xFF2B2520) : const Color(0xFFF4EBDD),
    ).copyWith(
      desktop: dark ? const Color(0xFF3A2F26) : const Color(0xFFE3D3BC),
      desktopThreadDark: dark
          ? const Color(0xFF4A3D31)
          : const Color(0xFFD2BE9F),
    );
  },
);
```

Give one as `RetroDesktopApp(theme: presetTheme(tealDesk, Brightness.light), darkTheme: presetTheme(tealDesk,
Brightness.dark))`, or wear its style in another palette with `presetTheme(tealDesk, brightness, colors: myColors)`.

- **Copying a part.** To change a part beyond its style, copy its file from `lib/src/retro_desktop/` into your app,
  rename its class and import `package:retro_desktop_ui/retro_desktop_parts.dart`, the shared helpers, in place of its
  sibling imports; or vendor the package with `dart pub unpack` and a path dependency.
  `package:retro_desktop_ui/retro_desktop_host.dart` holds the layer an app shell or router draws pages with (the
  host's pages and sheets, the page preview); an app built from the parts needs none of it.
  Both keep to the package's version, as the main library does.
- **Pages.** Pages change in place, as the period's did: nothing slides or zooms. `RetroDesktopApp` builds every named
  route as a `RetroDesktopPageRoute`, and `Navigator.push(context, RetroDesktopPageRoute(builder: ...))` pushes one.
  On Flutter's own `MaterialApp` give its theme `PageTransitionsTheme(builders: retroDesktopPageTransitions)`. On iOS
  a page still pops with a swipe from the leading edge (ui_core's `SwipeBackPageTransitionsBuilder`); a map of your
  own keeps it through `rawSwipeBack(map)`.

## Good to know

- **Imports.** `package:retro_desktop_ui/retro_desktop_ui.dart` holds every part and re-exports Flutter's widgets,
  the text input types (`TextInputType`, `TextInputAction`, `TextCapitalization`, `SmartDashesType`,
  `SmartQuotesType`) and ui_core (`RawForm`, the `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), so
  a file of widgets needs no other import. `RetroDesktopGlyphs` names the Lucide icons the parts draw; a part's icon
  is a widget, so for the rest of Lucide add lucide_icons_flutter and pass `Icon(LucideIcons.feather)`, or a picture
  of your own.
- **The app and the host.** `RetroDesktopApp` is the one mount: `RetroDesktopHost` (the theme by day and by night,
  the palette, the desk's colour under the pages and the notices, which stand over the app above its bars), Retro
  Desktop's page change, its scroll bar (`RetroDesktopScrollBehavior`: one bar to a scroll view, the theme's, and no
  glow or stretch), ui_core's words, the direction of the app's language and the Material and Cupertino words a text
  field's menu reads. An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `RetroDesktopHost` in its
  `builder`, above the navigator, and gets the same Retro Desktop; the host takes `theme`, `darkTheme`, `palette`,
  `brightness` and `density` as the app does. Dialogs, sheets and menus need no mount of their own: each opens on the
  navigator's overlay in the theme it was raised in. Call `await retroDesktopLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so nothing draws in a fallback face: the package
  bundles Jersey 15 for the chrome and Atkinson Hyperlegible Next and Mono for the rest.
- **The shell.** `RetroDesktopAppShell` puts its destinations in a strip at a phone's foot and, from 1024 wide, in the
  menu bar across the top with the app's `brand` at its start; pass the current one in `selectedIndex` and change it
  in `onDestinationSelected`. `modeForWidth` chooses the form at a width as a ui_core `RawNavigationMode`, so
  `RawNavigationMode.sidebar` from 1024 sets a desk's destinations in a sidebar instead. `.branches` keeps a stack for
  each destination: a pushed page keeps the menu bar on a desk while the phone's strip steps away (`hideBarOnPush`),
  and back pops it. A screen reader hears the destinations as tabs.
- **Pages and rows.** A `RetroDesktopScaffold` is an app bar and a body that stands in a window on the desktop from
  1024 wide and fills the screen under the bar on a phone; its `footer` holds the window's default button, ending
  where the window ends. On a desktop that window spans eight of the desk's twelve columns; beside another column,
  give the body a `RetroDesktopDesktop` of one `RetroDesktopWindowColumn(span: 12)` so its window takes the whole
  column, as the example's list and open book do. A list is a `RetroDesktopListSection` of ruled rows, the first
  marked `isFirst`; a `RetroDesktopListTile` pushes its page with Flutter's own route, and the pushed page's bar has
  its way back, as do Escape and the back gesture. A row's name reads its tag: "Piranesi, Susanna Clarke, To read".
  `selected: true` marks the row whose item is open beside the list.
- **What the period did instead.** There are no swipes or pulls: a row's actions go in its contextual menu
  (`RetroDesktopMenuAnchor`) or a menu button, and a refresh is a button or menu item while the busy pointer shows.
  `RetroDesktopReorderableListView` drags a dotted outline and draws a line where the row will land (Alt and the
  arrows move a row from the keyboard). Nothing dims behind a dialog; one notice window shows at a time; a hover card
  is `RetroDesktopTooltip` (Balloon Help) or a `RetroDesktopPopover` on a press; a carousel is one picture with
  `RetroDesktopPagination`; a tag multi-select is `RetroDesktopCheckRow`s in a `RetroDesktopWell`, a sunken list.
  There is no floating action button, command palette or wheel picker.
- **Buttons.** `RetroDesktopButton` follows Cupertino's pattern: `isDefaultAction` is the window's default button (the
  one Return presses, one a window; while a dialog or an alert stands in front, the window behind lays its default's
  highlight down, and a `defaultButtonTheme` fill shows on the front window's alone), `isDestructiveAction` marks one
  that destroys, and `RetroDesktopButton.text` has no face at rest. A button is as wide as its words, up to 300 on a
  desk and half the screen on a phone, never under 160; `wide: true` fills its row. Hover paints nothing, as on the period's desktops: the pointer's cursor says what a
  part does, and `RetroDesktopTooltip` says more.
- **Forms.** Retro Desktop has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on
  submit, as Flutter's `Form` does. `RetroDesktopTextField` and `RetroDesktopDateField` take `validator`, `onSaved`
  and `autovalidateMode`, so the form's validate, save and reset reach them: each error shows under its field with a
  heavier edge, the first wrong field takes focus and a screen reader hears how many need attention; after that the
  errors follow the typing. `RetroDesktopSelect`, `RetroDesktopCheckbox`, `RetroDesktopCheckRow`,
  `RetroDesktopRadioGroup`, `RetroDesktopSwitch`, `RetroDesktopSwitchRow`, `RetroDesktopSegmentedButton`,
  `RetroDesktopNumberField` and `RetroDesktopSlider` keep their own value: they take `value` and `onChanged` from the
  app's state, the form passes them by, and the app puts them back itself, as the example's Cancel does.
  `RetroDesktopFormField` gives a control with no field of its own its label and help, and the control is read once,
  by that label. A text field takes its column's width up to a line that reads (`RetroDesktopTextField.measure`, 520).
  `reset()` takes each text field back to the words it first showed, so clear the controllers after it.
  `autovalidateMode: AutovalidateMode.onUserInteraction` checks a field from its first change.
- **Dates.** `RetroDesktopDateField` takes a null day with a `hintText` such as "Not yet" and raises the calendar;
  `RetroDesktopFormat.mediumDate` writes a day elsewhere on the page as the field shows it.
- **Dialogs and notices.** A `RetroDesktopDialog` is a modal window that stands in place as it opens. Each
  `RetroDesktopDialogAction` pops it with its `value`, which `showRetroDesktopDialog` returns; Escape and the back
  gesture return null, Return presses the default action, and focus goes back where it was. An alert opens with its
  picture (the note, the caution triangle, the stop sign) and stands as a window of its own; `floating: false` sets it
  in a window's content. `showRetroDesktopSnackBar` says what happened, for 5 seconds, or 10 with an action (time to
  reach it), unless given a `duration`; a pointer resting on it or the keyboard in it keeps it.
- **Labels.** A part's `label` or `labelText` is the words it draws; `semanticLabel` is a name only a screen reader
  hears. A null callback disables a control. A single control takes `focusNode` and `autofocus`, and never disposes a
  controller or focus node it was given. Every control says its role, name, value and state; drawn ornament stays out
  of the semantics tree. A disabled control keeps its size and dims; a row with no `onPressed` or a rating with no
  `onChanged` is a still reading. Text reads in every palette of the look's own, by day and by night.
- **Touch and motion.** Every control takes at least 40 by 40 under a finger (ui_core's floor, or the app's
  `RawTapTargetScope`), and the desk's rows and buttons stand at least 40 tall under a pointer. Things appear and go
  at once; what moves moves in steps (the watch's hand, the hourglass's sand). Reduce Motion is honoured wherever
  anything moves.
- **Text size.** Parts follow the reader's text scale and grow taller rather than cut words: a long label wraps, a
  dialog or sheet scrolls, the menu bar wraps its titles, segmented controls stack and input groups move long prefixes
  above the field. A table narrower than its columns scrolls sideways.
- **Languages and right to left.** In a right-to-left locale every part mirrors, digits keeping their order. Give
  `RetroDesktopApp` `supportedLocales: RawWidgetsLocalizations.supportedLocales`: it loads the words every look shares
  (Cancel, Close, Today) in ui_core's 30 languages, Retro Desktop's own (a pager's name, a stepper's More and Less)
  with its dates and numbers in the app's locale, and the direction of the app's language, so no
  `flutter_localizations` is needed; an app's own `localizationsDelegates` come first and win. On `MaterialApp` with
  the host, give it `localizationsDelegates: [RawWidgetsLocalizations.delegate, RetroDesktopLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates]` (material_ui's) and the same `supportedLocales`. The calendar starts its week on `RawWidgetsLocalizations.firstDayOfWeek`, and
  times are 12- or 24-hour as the platform says. The bundled faces cover Latin; other scripts draw in the platform's
  fallback fonts.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. retro_desktop_ui depends on
ui_core ^1.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come
with the one import; it builds on material_ui, cupertino_ui, intl and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Jersey 15, Atkinson Hyperlegible Next and Atkinson Hyperlegible Mono use
the SIL Open Font License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT
license. Full notices are in `THIRD_PARTY_NOTICES/`.
