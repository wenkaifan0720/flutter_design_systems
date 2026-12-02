# sketch_ui

Sketch is a design system for Flutter drawn in pencil on calm paper: every line, circle and icon drawn by a steady hand
(each frame round a regular shape: a box, a pill or a circle, never a blob), titles and keys hand-lettered, words and numbers in a calm
print, the main action, an error and the chosen option drawn twice, across navigation, forms, lists, overlays and
charts, by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/desktop_light.webp" width="72.7%" alt="Sketch on a 1024 × 768 desktop by day: the book list in pencil-drawn boxes on paper beside the open book, hand-lettered headings, a blue Read button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/phone_light.webp" width="25.2%" alt="Sketch on a 375 × 812 phone by day: the book list drawn in pencil on paper, with hatched status tags, above a row of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Sketch on a 1024 × 768 desktop by night: the same list and open book drawn in light pencil on dark paper.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/sketch_ui/screenshots/phone_dark.webp" width="25.2%" alt="Sketch on a 375 × 812 phone by night: the pencil-drawn book list and its row of places on dark paper.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=sketch) · [API reference](https://pub.dev/documentation/sketch_ui/latest/)

## Install

```sh
flutter pub add sketch_ui
```

That is all an app needs: `SketchApp` is the app, so it needs no other design system. A project made from
Flutter 3.50's template imports material_ui in `lib/main.dart`; replace that file with the first app below.
`SketchIcon(SketchIcons.bookOpen)` draws one of Lucide's icons by hand, as
Sketch's own parts draw theirs; `SketchIcons` holds about a hundred (navigation, actions, status), and they are
Lucide's `IconData`, so no icon package is needed for them. For the rest of Lucide, `flutter pub add
lucide_icons_flutter` and import `package:lucide_icons_flutter/lucide_icons.dart`: a `SketchIcon` draws any other
icon as given.

## A first app

```dart
import 'package:sketch_ui/sketch_ui.dart';

void main() => runApp(
  const SketchApp(
    home: SketchScreen(
      topBar: SketchAppBar(title: Text('Books')),
      body: SketchListTile(title: Text('Stoner')),
    ),
  ),
);
```

`SketchApp` is an app on Flutter's widgets layer, as `CupertinoApp` is: it lays Sketch's theme by day and by night,
its page change for `home`, `routes` and named routes (push a `SketchPageRoute` for any other page), its scroll
behaviour, the toasts, and ui_core's words in the app's language (right to left in Arabic and Hebrew). It takes
`CupertinoApp`'s parameters (`routes`, `onGenerateRoute`, `locale`, `localizationsDelegates`, `supportedLocales`,
`builder`, `title`...) with `theme`, `darkTheme`, `brightness` and `effects`; `SketchApp.router(routerConfig: ...)`
takes a router (go_router's, say), its pages `SketchPage`s.

`example/lib/main.dart` grows this into Shelf, a reading list in one file to copy as the start of an app: three places
in `SketchScaffold.branches`, a `SketchListGroup` of swipe rows that each push a book's page, a removal asked in a
dialog with Undo in a toast, a form in a `RawForm`, and Settings with day or night and two inks (Sketch's blue and a
teal of the app's own).
`example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) is Shelf in full and the app in the pictures (its
Books), in ten screens: the Overview, Books, a book's page, the form that adds one (and the same form with an error),
removing a book, sorting the list, lending a book, the reading log, and Settings with Appearance and Effects side by
side on a desktop. The Overview ends in a page for every group of parts and the Inventory. The gallery speaks English
and Arabic (Settings › Language, or `?lang=ar` on the web).

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `SketchApp` (`.router`), `SketchHost`, `SketchPageRoute`, `SketchPage`, `SketchScrollBehavior`, `SketchScaffold` (`.branches`), `SketchScreen`, `SketchAppBar`, `SketchNavigationBar`, `SketchNavigationRail`, `SketchSideNavigation`, `SketchTabBar`, `SketchBreadcrumb`, `SketchPagination`, `SketchStepProgress`, `SketchPageDots`, `SketchMenuBar`, `SketchCommandPalette` (`showSketchCommandPalette`) |
| Forms | `SketchButton` (`.primary`, `.text`), `SketchIconButton`, `SketchButtonGroup`, `SketchSplitButton`, `SketchLink`, `SketchKbd`, `SketchTextField`, `SketchSearchField`, `SketchPasswordField`, `SketchInputGroup`, `SketchOtpField`, `SketchNumberField`, `SketchSelect`, `SketchCombobox`, `SketchTagInput`, `SketchFileUpload`, `SketchField`, `SketchCheckbox`, `SketchRadioGroup`, `SketchPaletteSwatch`, `SketchSwitch`, `SketchSwitchListTile`, `SketchChip`, `SketchSegmentedButton`, `SketchSlider`, `SketchRangeSlider`, `SketchRating`, `SketchDatePicker`, `SketchDateRangePicker`, `SketchTimeField`, `SketchCalendar`, `SketchWheelPicker`, `SketchColorPicker` |
| Lists and data | `SketchCard`, `SketchListTile`, `SketchListGroup`, `SketchSectionHeader`, `SketchDisclosure`, `SketchTable`, `SketchDataTable`, `SketchDivider`, `SketchScrollArea`, `SketchSplitView`, `SketchCarousel`, `SketchReorderableList`, `SketchSwipeRow`, `SketchPullToRefresh`, `SketchTree`, `SketchTimeline`, `SketchAvatar`, `SketchAvatarGroup`, `SketchMedia`, `SketchDescriptionList`, `SketchStat`, `SketchFrame`, `SketchRule`, `SketchIcon` (`SketchIcons`) |
| Theme | `SketchThemeData`, `SketchColors`, `SketchTheme`, `AnimatedSketchTheme`, `SketchEffects`, `SketchDensity`, `SketchSpacing`, `SketchTextTheme`, `SketchPencil`, `SketchInk`, `SketchScribble` |
| Overlays | `SketchDialog`, `showSketchDialog`, `showSketchBottomSheet` (`SketchSheet`), `showSketchSideSheet`, `showSketchActionSheet`, `SketchPopover`, `SketchHoverCard`, `SketchTooltip`, `SketchMenu`, `SketchContextMenu` |
| Feedback | `showSketchToast` (`SketchToaster`), `SketchBanner`, `SketchBadge`, `SketchTag`, `SketchProgressBar`, `SketchSpinner`, `SketchSkeleton`, `SketchStatusView`, `SketchMeter` |
| Charts | `SketchLineChart`, `SketchAreaChart`, `SketchBarChart`, `SketchPieChart`, `SketchSparkline` |

## Colour

Sketch ships one palette, its own, by day and by night: warm paper, a graphite pencil and a blue ink
(`SketchColors.light` and `SketchColors.dark`, which `SketchThemeData.light()` and `.dark()` wear and `SketchApp`
uses when it is given no theme). Build your own from it with `copyWith`, changing the inks you need; the paper, the
pencil and the tones stay Sketch's unless you change them too:

```dart
final day = SketchThemeData(
  colors: SketchColors.light.copyWith(accent: const Color(0xFF0F766E)),
);
final night = SketchThemeData(
  colors: SketchColors.dark.copyWith(
    accent: const Color(0xFF6FD1C4),
    onAccent: const Color(0xFF07211E),
  ),
);
runApp(SketchApp(theme: day, darkTheme: night, home: const SketchScreen(body: SizedBox())));
```

For a brand's accent alone, `SketchThemeData.from(brightness:, accent:)` sets the words on it in white or near-black,
whichever reads better. To let a reader choose among your palettes, give a `SketchRadioGroup` each one as a
`RawNamedPalette` (an `id` to store, a `label` to show, three swatches by day and by night) with
`secondaryOf: (p) => SketchPaletteSwatch(palette: p)`, as the example's Settings does.

Read a palette of your own on every paper, by day and by night, as you would any design: the words, the marks and the
line on the paper and on the raised surfaces. Ready-made palettes to copy (graphite, indigo
ink, sepia, forest and plum) are on [Sketch's docs page](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/).

## Make it yours

Start from a preset below, or from Sketch's own theme, and change what you need. Sketch's laws hold under every
setting: a hand-drawn line round a regular, symmetric shape (a box, a rounded box, a pill, a circle), paper and ink
surfaces, the handwritten labels apart from the words to read, focus inside the part, the 40 dp touch floor, text up
to 200% and right to left.

- **Day and night.** `SketchApp(brightness:)` (or `SketchHost(brightness:)`) left null follows the device;
  `Brightness.light` or `Brightness.dark` pins it. Day and night turn on one frame, the page and every part together,
  and a new ink comes in on a calm spring. `theme` and `darkTheme` are used as they are.
- **Your own ink and faces.** `SketchThemeData.from(brightness:, accent:)` builds an ink from a brand's colour and can
  set the faces, each apart, as `RawTypeface`s: `typeface:` sets the words to read and keeps the handwritten labels
  (they are the look), `handTypeface:` sets the labels, and `fontFamilyFallback:` follows both for the scripts they
  don't draw (Chinese, Japanese, Thai...). A face's `capHeight` is what its labels centre by. A page reads its colours
  from `SketchTheme.of(context).colors`.
- **The pen.** `SketchThemeData.pen` is the tool every frame's line, its second pass and every rule is drawn with:
  `SketchPen.pencil` (the look's), `.fineliner`, `.ballpoint`, `.marker`, `.charcoal`, `.crayon` or `.chalk`, or
  your own from its knobs: `weight` (every line's width, a share of what the part gives), `taper` (thinner ends, as
  pressure eases), `grain` (the paper's tooth breaking the line), `opacity`, `jitter` (a ragged second edge), `cap` and
  `dash` (`[6, 4]` a dashed line, `[1, 3]` a dotted one). A soft pen 3 px and wider fills a dense hatch's gaps: give it
  a sparser hatch.
- **The paper.** `SketchThemeData.paper` is the sheet a `SketchScreen` stands on: `SketchPaper.plain` (the look's),
  `SketchPaper.ruled(gap:, margin:)`, `.grid(gap:)`, `.dots(gap:)` or `.image(DecorationImage)` (kraft, a board, a
  photo of a page). It is a `Decoration`: its lines take `SketchColors.hairline` and a ruled sheet's margin the danger
  ink at half strength unless you give them colours, and it stands still behind a scrolling page. A page's body starts
  past a ruled sheet's margin line.
- **Effects.** `SketchThemeData.effects` (or `SketchHost(effects:)`) holds the decorative layers. `SketchEffects.full`
  (the default) is the look as drawn. `.quiet` keeps the hand with the loud layers off: a calmer wobble, the line
  barely past its corners, the second pass close, sparse hatching and still motion. `.plain` is the identity alone: a
  ruler's line (straight lines, true circles, Lucide's exact icons), square corners met exactly, one heavier line for
  emphasis, flat tints, still motion. `copyWith` moves one knob: `wobble` (1 the look's, 0 a ruler's), `bowing` (0 the
  look's; 1 curves each long line along its length, each side of a box its own way), `overshoot` (how far a line
  runs past a square corner), `secondPass` (`apart`, `close`, `off`: off draws one heavier line), `hatch`, `drawOn`
  (the focus scribble and a tick drawn on from their start), `pageTravel` (a new page travelling up as it settles)
  and `tilt` (a dialog turning a hair as it is laid down). A wobble far above 1 takes a line past its part's box by up
  to 2.4 px a step; parts don't clip, so tight neighbours may touch.
- **Hatching.** `SketchEffects.hatch` is a `SketchHatch`: its `pattern` (`hachure`, the look's, `crossHatch`,
  `zigzag`, `dots`, `dashed` or `solid`, a flat tint), its strokes' `spacing` and `weight` (shares of each patch's
  own) and the `angle` they rise at. `SketchHatch.dense`, `.sparse` and `.flat` are the three 0.3 offered.
- **A drawn shadow.** `SketchThemeData.shadow` (none by default: paper lies flat) gives raised parts (a card, a list
  group, a dialog, a sheet, a menu's panel, a toast) their outline again under them, `offset` toward the inline end and
  down (mirrored right to left), filled solid or hatched with a `SketchHatch`, in the part's line unless you give a
  `color`. A part's `style:` still takes `RawStyle.shadows` for soft shadows of its own.
- **Corners.** Sketch's own corners are square: every step of its scale (`SketchShapes.scheme`) is 0, and only
  `RawCorner.full` rounds (a pill, a circle). The theme's `shapes` (a `RawShapeScheme`) takes any scale and stroke as
  given, the pencil drawing round them; `SketchShapes.shapeRanges` lists the ranges Sketch's own design keeps to, for
  sliders and docs, and nothing applies them. A part's `style:` (`RawStyle.corners`) gives each corner its own step.
- **Sizes.** `SketchThemeData.metrics` holds the parts' heights and sizes (`SketchMetrics.standard`: 44 high keys, 48
  high fields, a 20 checkbox, a 50 by 28 switch...), each taken as given, and `density` moves the controls together;
  a part's `style:` gives one part its own (`fixedSize`, `minimumSize`, `padding`).
- **Lines in every state.** A part's `style:` side (`RawStyle.side`, else `edge`) is its line in every state, its
  width and its colour. A wrong or an off part keeps its own colour (the danger ink, the faint line) on that width,
  unless the style gives that state a colour of its own (`WidgetStateProperty.resolveWith`).
- **Icons.** `SketchIcon` is an `Icon` that draws one of `SketchIcons` with the pencil (a line a little off its
  course, a circle not quite closed); any other `IconData` is drawn as given. Its size and colour come from the
  `IconTheme` as `Icon`'s do, and `SketchEffects.plain` draws Lucide's exact outline.
- **The pencil.** `SketchFrame` draws any widget's frame from a `SketchInk` (its paper, its line, a second pass, a
  wash, hatching and a drawn shadow), and `SketchRule` one line along a side. A line is drawn from a seed and its size,
  so a part draws the same line every frame (no shimmer on a rebuild, a hover or a press).
- **Pages.** Sketch's page motion needs nothing set: `SketchApp`'s routes change pages in Sketch's way, and a
  `SketchPageRoute` pushed by the app does too.

### Presets

Five styles to copy, each a style function (everything but the colours) and a palette of its own, so a style can be
worn in any palette: `markerStyle(myColors)`. `example/lib/presets/sketch_presets.dart` holds them, with the look's
own; none is part of the package's API.

```dart
/// Marker: a felt marker on plain paper. A broad, see-through line in a
/// calmer hand, barely past its corners, the emphasis drawn close, flat
/// fills and round corners. Big friendly parts: 48 high keys, 52 high
/// fields, a 24 checkbox and a 56 by 32 switch.
SketchThemeData markerStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.marker,
  effects: const SketchEffects(
    wobble: 0.6,
    overshoot: 0.4,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch.flat,
  ),
  shapes: SketchShapes.scheme.copyWith(
    corners: const RawCornerScale(
      extraSmall: 4,
      small: 6,
      medium: 10,
      large: 14,
      extraLarge: 16,
    ),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 48,
    smallButtonHeight: 40,
    fieldHeight: 52,
    tagHeight: 28,
    checkSide: 24,
    switchSize: Size(56, 32),
    switchThumb: 24,
    sliderThumb: 22,
    segmentedHeight: 44,
    chipHeight: 40,
  ),
);

/// Marker's black and red-orange inks on white.
SketchColors markerPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFFF8A5B) : const Color(0xFFC2410C),
  ).copyWith(
    paper: night ? const Color(0xFF18181A) : const Color(0xFFFFFFFF),
    surface: night ? const Color(0xFF1E1E21) : const Color(0xFFFFFFFF),
    pencil: night ? const Color(0xFFE6E3DC) : const Color(0xFF2B2B2B),
    ink: night ? const Color(0xFFF4F2EE) : const Color(0xFF161616),
  );
}
```

```dart
/// Draftsman: a fine pen on squared paper. A steady hand whose lines meet
/// square corners exactly, the emphasis drawn close, cross-hatching a little
/// open. Compact parts: 36 high keys, 40 high fields, a 16 checkbox and a 40
/// by 22 switch.
SketchThemeData draftsmanStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.fineliner,
  paper: const SketchPaper.grid(gap: 16),
  effects: const SketchEffects(
    wobble: 0.35,
    overshoot: 0,
    secondPass: SketchSecondPass.close,
    hatch: SketchHatch(pattern: SketchHatchPattern.crossHatch, spacing: 1.3),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 36,
    smallButtonHeight: 32,
    fieldHeight: 40,
    tagHeight: 22,
    checkSide: 16,
    switchSize: Size(40, 22),
    switchThumb: 16,
    sliderThumb: 14,
    segmentedHeight: 36,
    chipHeight: 32,
    tabHeight: 44,
  ),
);

/// Draftsman's graphite and drafting-blue inks on a pale film.
SketchColors draftsmanPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF7FB0F0) : const Color(0xFF1F5AA6),
  ).copyWith(
    paper: night ? const Color(0xFF15191D) : const Color(0xFFF4F6F3),
    surface: night ? const Color(0xFF1A1F24) : const Color(0xFFFAFBF9),
    hairline: night ? const Color(0xFF27313B) : const Color(0xFFDCE3E6),
    pencil: night ? const Color(0xFFA9B4BF) : const Color(0xFF3D4650),
  );
}
```

```dart
/// Print hand: neat printed letters. The labels in Shantell Sans's hand
/// (not Caveat's script), a ballpoint whose strokes ease off at their ends
/// on dotted paper, lines that bow a little, dotted fills and gently rounded
/// corners. Standard sizes: 44 high keys and fields, a 20 checkbox.
SketchThemeData printHandStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  textTheme: SketchTextTheme.from(
    colors,
    handTypeface: SketchTextTheme.shantellSans,
  ),
  pen: SketchPen.ballpoint,
  paper: const SketchPaper.dots(gap: 18),
  effects: const SketchEffects(
    wobble: 0.8,
    bowing: 0.6,
    hatch: SketchHatch(pattern: SketchHatchPattern.dots, spacing: 1.2),
  ),
  shapes: SketchShapes.scheme.copyWith(
    corners: const RawCornerScale(
      extraSmall: 3,
      small: 4,
      medium: 6,
      large: 8,
      extraLarge: 10,
    ),
  ),
  metrics: const SketchMetrics(
    fieldHeight: 44,
    switchSize: Size(48, 26),
    switchThumb: 18,
  ),
);

/// Print hand's ballpoint blue on warm paper.
SketchColors printHandPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF8FA6FF) : const Color(0xFF2340A8),
  ).copyWith(
    paper: night ? const Color(0xFF1B1C22) : const Color(0xFFFBF8F1),
    hairline: night ? const Color(0xFF3A3C48) : const Color(0xFFCFC9BC),
  );
}
```

```dart
/// Notebook: a school notebook. Ruled lines 28 apart and a margin line, a
/// ballpoint, lines that bow along their length, steep hachures, and cards,
/// dialogs, sheets, menus and toasts casting a hatched shadow. Slimmer
/// parts: 40 high keys, 44 high fields, an 18 checkbox and a 46 by 26
/// switch.
SketchThemeData notebookStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.ballpoint,
  paper: const SketchPaper.ruled(gap: 28, margin: 56),
  effects: const SketchEffects(bowing: 1, hatch: SketchHatch(angle: 60)),
  shadow: const SketchShadow(
    offset: Offset(4, 5),
    hatch: SketchHatch(spacing: 1.2),
  ),
  metrics: const SketchMetrics(
    buttonHeight: 40,
    smallButtonHeight: 32,
    fieldHeight: 44,
    checkSide: 18,
    switchSize: Size(46, 26),
    switchThumb: 18,
    segmentedHeight: 36,
    chipHeight: 32,
    tabHeight: 44,
  ),
);

/// Notebook's blue ink on cream, its rules a pale blue.
SketchColors notebookPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFF8EA9F5) : const Color(0xFF2B59C3),
  ).copyWith(
    paper: night ? const Color(0xFF1A1C22) : const Color(0xFFFDFBF3),
    hairline: night ? const Color(0xFF2E3A52) : const Color(0xFFBFD3EA),
  );
}
```

```dart
/// Blueprint: chalk on a drawing office's sheet. A grid in the pencil's ink,
/// a chalk line in a steadier hand running long past square corners, as a
/// draughtsman's lines cross, and dashed fills. Larger choices: a 22
/// checkbox and a 52 by 28 switch.
SketchThemeData blueprintStyle(SketchColors colors) => SketchThemeData(
  colors: colors,
  pen: SketchPen.chalk,
  paper: SketchPaper.grid(
    gap: 24,
    lineColor: colors.pencil.withValues(alpha: 0.2),
  ),
  effects: const SketchEffects(
    wobble: 0.5,
    overshoot: 1.6,
    hatch: SketchHatch(pattern: SketchHatchPattern.dashed),
  ),
  metrics: const SketchMetrics(
    checkSide: 22,
    switchSize: Size(52, 28),
    tagHeight: 26,
  ),
);

/// Blueprint's colours, part of what it is: white chalk on blueprint blue by
/// night, blue lines on a whiteprint by day, a yellow pencil for the accent
/// by night.
SketchColors blueprintPalette(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return SketchColors.from(
    brightness: brightness,
    accent: night ? const Color(0xFFFFD45C) : const Color(0xFF1F5FBF),
    onAccent: night ? const Color(0xFF1A1A1A) : const Color(0xFFFFFFFF),
  ).copyWith(
    paper: night ? const Color(0xFF12386B) : const Color(0xFFEEF3FA),
    surface: night ? const Color(0xFF164280) : const Color(0xFFF6F9FD),
    raised: night ? const Color(0xFF1A4A8E) : const Color(0xFFFFFFFF),
    sunk: night ? const Color(0xFF10305C) : const Color(0xFFE6EDF7),
    hairline: night ? const Color(0xFF3D67A3) : const Color(0xFFC3D3EA),
    pencil: night ? const Color(0xFFE8F1FF) : const Color(0xFF2A5CA8),
    ink: night ? const Color(0xFFF4F8FF) : const Color(0xFF0F2C5C),
    inkMuted: night ? const Color(0xFFC2D3EE) : const Color(0xFF3B5A8C),
    inkFaint: night ? const Color(0xFF87A2CC) : const Color(0xFF7B93BB),
    disabledFill: night ? const Color(0xFF1C4278) : const Color(0xFFE1E8F2),
  );
}
```

## Good to know

- **Imports.** `package:sketch_ui/sketch_ui.dart` carries Flutter's widgets library, as material_ui and cupertino_ui
  do, so a page needs no import of its own for `Widget`, `StatelessWidget` or `Text`. It holds every part and
  re-exports ui_core (`RawForm`, `RawStyle`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts). It
  carries the text input types Material's text fields take too (`TextInputType`, `TextInputAction`,
  `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a `SketchTextField`'s `keyboardType`,
  `textInputAction` and `textCapitalization` need no import of `package:flutter/services.dart`.
  `package:sketch_ui/sketch_parts.dart` holds the pieces Sketch's parts are built from (the hand washes and clip, the
  field box, the menu's panel and rows, the choice faces, the springs, the faces' names), so a part copied out of the
  package builds on it alone, and `SketchInventory.registry`, every shared component
  with a live specimen, and `package:sketch_ui/sketch_host.dart` the host's pieces; both follow semantic versioning
  with the main library, so until 1.0.0 a minor release may break any of the three and says how to move.
- **Icons are `IconData`.** Sketch draws its icons itself: a part that shows a glyph (a destination, a menu item, a
  segment, a chip, a banner) takes the glyph's `IconData` and draws it in pencil through `SketchIcon`, so the
  same wobble, weight and plain-effects setting reach every icon on the page. A widget slot would let a glyph skip the
  pencil. `SketchIcons` names the Lucide glyphs Sketch draws by hand; any other `IconData` (an icon font of the
  app's own) is drawn as given, crisp, at the part's size and ink. Where a part takes a whole widget beside its words
  (`SketchListTile.leading`, `SketchIconButton.icon`), pass `SketchIcon(...)` to keep the hand.
- **Where words are `String`s.** A part that letters its own words takes them as a `String`: the title of an app bar,
  a dialog, a sheet, a banner or a status view, and the label of a tab, a segment, a chip, a destination, a menu item
  or a tag. The hand-lettering is the look: the part sets the words in Sketch's faces, centres them on their cap
  height, fits them to its row and reads them to a screen reader, which a free widget would skip. What goes beside
  them has a slot: `trailing` on section headers, `leading`/`actions` on the app bar, `actions` or a `footer` on
  dialogs, sheets, banners and status views. Where the part holds any content, as Material's do (a key's `child`, a
  list tile's `title`, a check's or a switch's `label`), Sketch takes a widget too.
- **On MaterialApp.** An app that keeps `MaterialApp` (or `CupertinoApp`, or `WidgetsApp`) puts `SketchHost` in its
  `builder` above the navigator: `MaterialApp(builder: (context, child) => SketchHost(child: child!), home: ...)`, with
  `package:material_ui/material_ui.dart` imported for it (not `package:flutter/material.dart`). The host is the one
  mount `SketchApp` lays itself: the theme for the brightness in force, the effects, the layer toasts show in
  (`showSketchToast` needs it) and `SketchScrollBehavior`, so a scroll view on a desktop shows Sketch's pencil thumb,
  never Material's bar (a `ScrollConfiguration` of the app's own below the host wins). Under it the Material theme carries `sketchPageTransitions`, so a `MaterialPageRoute`
  draws Sketch's page change; a `pageTransitionsTheme` the app gives `MaterialApp` itself is kept (put
  `sketchPageTransitions` in its `builders` to keep Sketch's beside its own). For Arabic or Hebrew under
  `MaterialApp`, give it `localizationsDelegates: [...GlobalMaterialLocalizations.delegates,
  RawWidgetsLocalizations.delegate]`.
- **Fonts.** Call `await sketchLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Caveat (the hand) and
  Shantell Sans (the print).
- **The shell.** `SketchScaffold` puts its destinations (`SketchDestination`s) at a phone's foot, in a rail from 600
  and in a side column from 1024; pass the current one in `selectedIndex` and change it in `onDestinationSelected`.
  `SketchScaffold.branches` keeps a stack of pages for each destination. Its `header` names the app over the side
  column: `const Text('Shelf')` is enough, set in the hand's headline face with its baseline on the page's
  `SketchAppBar` title beside it. The side column (`SketchSideNavigation`)
  takes any `footer`, a `SketchListTile` included: it stands at the column's foot when the places fit and comes last
  when the column scrolls. A bottom sheet stands on the bottom bar on a phone and opens as the dialog on a desktop
  (from 1024).
- **Pages and rows.** A `SketchScreen` holds its top bar, its body (held to `maxWidth` from the start edge) and its
  `footer`; a `SketchAppBar` takes an `onBack` for a pushed page and keeps its title and keys to the body's column, so
  at a desktop's width its keys end where the body ends. On a phone the footer stands at the window's foot, in the
  thumb's reach; from 600 wide its keys stand at the column's end, as Material's persistent footer buttons do, right
  under a body shorter than the window and at the window's foot under a taller one; with `scroll: false` it stays at
  the foot at every width. `SketchListTile`s stand in a `SketchListGroup`, each pushing its page with Flutter's own
  route, `selected` drawing the chosen one twice. A screen's one main action stays on the page, as the primary button
  or in the app bar: Sketch has every shared component but the floating action button. Push a page with
  `SketchPageRoute`, which draws Sketch's page change (a fresh sheet of paper, then its words). A `Navigator.pages`
  list or a router takes a `SketchPage`, which changes pages the same way.
- **Row actions.** `SketchSwipeRow` holds a row's actions behind it; in a `SketchListGroup` it slides inside the
  group's line, which stays whole. Confirm a removal in a dialog. A pointer drags the row open as a finger swipes it,
  but nothing on screen says it slides, so on a desktop give the row a visible action for the same command too: a
  trailing menu or key.
- **Forms.** `SketchTextField` (one line or many) and `SketchPasswordField` are form fields themselves and validate
  themselves. Put them in ui_core's `RawForm` with a `GlobalKey<RawFormState>` and call `key.currentState!.submit()`
  on Save: it runs every field's `validator`, and when all are fine saves them and calls `onSubmitted`; otherwise it
  shows each error, moves the focus to the first wrong field and tells a screen reader how many need attention.
  `reset()` puts the fields back. `SketchSelect`, `SketchDatePicker`, `SketchCheckbox`, `SketchRadioGroup`,
  `SketchSwitch`, `SketchSegmentedButton` and `SketchSlider` keep their own value: they take a value and a change
  callback from the app's state, and the app checks them in `onSubmitted`, shows what is wrong in their `errorText`
  and puts them back itself. `SketchField` gives a label, help and error round any control, and the zigzag under its
  label follows the control's focus from a key. A labelled checkbox's box and a radio's circle stand on the fields'
  edge, where a field's box starts, the whole row their target.
- **Dates.** Make `SketchDatePicker` or `SketchDateRangePicker` `clearable: true` and, once a day is chosen, its
  calendar shows a Clear key that calls `onChanged` with null. A date field writes the day in the app's locale ("Nov 23, 2026" in
  English, "١٢ نوفمبر ٢٠٢٦" in Arabic); write a day the same way in your own words with
  `RawWidgetsLocalizations.of(context).formatMediumDate(day)`.
- **Charts.** Each series is hatched at its own angle, so series part without colour. Hover, a finger or the arrow
  keys pick a point, and a screen reader hears the data.
- **Menus, tooltips and the palette.** A `SketchTooltip` round a `SketchMenu`'s or a `SketchPopover`'s key stays
  hidden while the menu or the popover is open, and hides when its control is pressed until the pointer or the focus
  leaves it. `SketchCommandPalette` keeps the press wash on the row Enter runs, with the zigzag under its words once a
  key has moved through the list, and gives a row under the pointer alone the lighter hover wash. `SketchTickPainter`,
  the tick a chosen menu row carries, comes with the main library, so an app draws the same tick for a selection of
  its own.
- **Focus and accessibility.** Focus after a key is drawn in the part, never a ring: a zigzag under a part's words, a
  field's box drawn twice or a light hatch inside a small control's face, and it shows under the keyboard alone. Every
  part answers its keys, pointer and screen reader, with a 40 px touch floor and text up to 200%; under Reduce Motion
  a page change becomes a fade and the scribble appears whole. A `SketchChip` keeps its label on one line and fades it
  at the line's end when it is wider than the line; a screen reader hears it whole.
- **Languages and right to left.** Give `SketchApp` the locales the app speaks (`supportedLocales`): it lays ui_core's
  words, dates and digits in 30 languages and reads Arabic, Hebrew, Persian and Urdu right to left. Caveat draws Latin and Cyrillic and
  Shantell Sans Latin, Vietnamese and Cyrillic, so Sketch bundles Noto Sans Arabic (the Arabic blocks only) and every
  style falls back to it: Arabic is set in one even print, not a hand. Other scripts fall back to the platform's face,
  and an app that sets its own `fontFamily:` brings its own faces for every script. A `SketchOtpField` with no
  `semanticLabel` is named by ui_core's words ("One-time code" in English) in the app's language.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. sketch_ui depends on ui_core
^1.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; the main library carries Flutter's widgets too. It builds on material_ui and cupertino_ui (for the
text field's selection menu and its words; an app imports neither) and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Caveat, Shantell Sans and Noto Sans Arabic use the SIL Open Font License
1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license; `SketchIcons`
carries the strokes of 105 Lucide icons, redrawn by the pencil, under the same notices. Full notices are in
`THIRD_PARTY_NOTICES/`.
