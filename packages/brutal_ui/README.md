# brutal_ui

Brutal is a neo-brutalist design system for Flutter: square controls on a 4-pixel grid, 2-pixel rules, one flat block
of colour a screen and hard shadows under what you can press, across a full kit of navigation, forms, lists,
overlays and charts, in its own palette or yours, by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/desktop_light.webp" width="72.7%" alt="Brutal on a 1024 × 768 desktop by day: the book list in 2 px ruled rows beside the open book's form, an orange Save on a hard shadow.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/phone_light.webp" width="25.2%" alt="Brutal on a 375 × 812 phone by day: the book list in ruled rows with flat colour tags, above the bar of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Brutal on a 1024 × 768 desktop by night: the same list and form on a near-black page, rules and shadows kept.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/brutal_ui/screenshots/phone_dark.webp" width="25.2%" alt="Brutal on a 375 × 812 phone by night: the book list and the bar of places on a near-black page.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=brutal) · [API
reference](https://pub.dev/documentation/brutal_ui/latest/)

## Install

```sh
flutter pub add brutal_ui
```

## A first app

```dart
import 'package:brutal_ui/brutal_ui.dart';

void main() => runApp(
  const BrutalApp(
    home: BrutalScreen(
      topBar: BrutalAppBar(title: Text('Books')),
      body: BrutalListGroup(children: [BrutalListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`BrutalApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `BrutalApp.router` for a router, `locale`,
`builder` and the rest, as `CupertinoApp` does) and Brutal's own: `theme`, `darkTheme`, `palette`, `brightness`
(null follows the device) and `density`. A new project on Flutter 3.50 starts on `MaterialApp` with material_ui in
its pubspec: swap `MaterialApp` for `BrutalApp`, drop the material_ui import, and remove the dependency if nothing
else uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Brutal's palette and two of the app's own. `example/lib/gallery.dart`
(`flutter run -t lib/gallery.dart`) opens Admit, a city's week of tickets, then every part's page, by day and by
night; Admit's checkout takes the saved demo card and any three-digit security code, and its bookings last for the
session.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `BrutalApp`, `BrutalHost`, `BrutalPageRoute`, `BrutalAppShell` (`.branches`), `BrutalShellAction`, `BrutalScreen`, `BrutalScaffold`, `BrutalAppBar`, `BrutalSplitView`, `BrutalNavigationBar`, `BrutalNavigationRail`, `BrutalSideNavigation`, `BrutalTabBar`, `BrutalMenuBar`, `BrutalBreadcrumb`, `BrutalPagination`, `BrutalPageDots`, `BrutalStepProgress`, `showBrutalCommandPalette` |
| Forms | `BrutalButton` (`.filled`, `.text`), `BrutalIconButton`, `BrutalFloatingButton`, `BrutalSplitButton`, `BrutalButtonGroup`, `BrutalLink`, `BrutalFormField`, `BrutalFieldLabel`, `BrutalFieldMessage`, `BrutalTextField`, `BrutalPasswordField`, `BrutalSearchField`, `BrutalCodeField`, `BrutalInputGroup`, `BrutalCombobox`, `BrutalTagInput`, `BrutalSelect`, `BrutalCheckbox`, `BrutalRadio`, `BrutalSwitch`, `BrutalSegmentedButton`, `BrutalToggleGroup`, `BrutalChip`, `BrutalSlider`, `BrutalRangeSlider`, `BrutalStepper`, `BrutalRating`, `BrutalWheelPicker`, `BrutalDatePicker`, `BrutalDateRangePicker`, `BrutalTimePicker`, `BrutalCalendar` |
| Lists and data | `BrutalListGroup`, `BrutalListTile`, `BrutalSectionHeader`, `BrutalSwipeRow`, `BrutalReorderableList`, `BrutalTable`, `BrutalDataTable`, `BrutalDescriptionList`, `BrutalTree`, `BrutalBlock`, `BrutalSurface`, `BrutalDisclosure`, `BrutalRule`, `BrutalMedia`, `BrutalCarousel`, `BrutalAvatar`, `BrutalAvatarGroup`, `BrutalKbd` |
| Overlays | `BrutalDialog`, `showBrutalDialog`, `showBrutalSheet`, `showBrutalSideSheet`, `showBrutalActionSheet`, `BrutalMenu`, `BrutalPopover`, `BrutalTooltip`, `BrutalHoverCard` |
| Feedback | `showBrutalToast`, `BrutalTag`, `BrutalBadge`, `BrutalNotice`, `BrutalStateView`, `BrutalProgressBar`, `BrutalSpinner`, `BrutalSkeleton`, `BrutalMeter`, `BrutalTimeline` |
| Charts | `BrutalLineChart`, `BrutalBarChart`, `BrutalAreaChart`, `BrutalPieChart`, `BrutalSparkline` |

## Colour

Brutal ships one palette, its own, by day and by night: a signal orange and a lime lead block on a white page, black
words on every block (`BrutalColors.light`, `BrutalColors.dark`, `BrutalThemeData.light()` and `.dark()`).
`BrutalApp` and `BrutalHost` take it when given no theme or palette.

- **Your brand's signal.** `BrutalThemeData.from(signal:, lead:, brightness:)` builds Brutal round your signal (the
  main button's colour) and lead block, with `blue:`, `pink:` and `violet:` for the other blocks; the words on the
  signal are `BrutalColors.wordsOn(signal)`, black or white, and words stay black on every block.
- **Every colour your own.** Start from `BrutalColors.light()` or `BrutalColors.dark()` and `copyWith` the page,
  the surface, the inks, the signal, the danger and the blocks; `BrutalThemeData(colors:)` wears them.
  `copyWith(blocks: [...])` gives any number of block colours for the parts that pick one (an avatar by its name).
- **A palette menu.** `BrutalThemeData.defaultPalette` is Brutal's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`, its signal first). List it with the app's own, with
  `BrutalPaletteSwatch(palette)` (its swatches as stripes in a square ruled in ink, an icon's size) in a
  `BrutalListTile`'s `leading`, as the example's settings do, and hand the chosen one to `BrutalApp(palette:)`:
  `BrutalThemeData.fromPalette` gives Brutal's own for the default and builds Brutal round an own palette's first
  swatch.

A notice's tones (ink, lime, orange, red) keep their hues in every palette, so a success never reads as a warning.

```dart
final app = BrutalApp(
  theme: BrutalThemeData.from(
    signal: const Color(0xFF4F7BFF),
    brightness: Brightness.light,
  ),
  darkTheme: BrutalThemeData.from(
    signal: const Color(0xFF6B8FFF),
    brightness: Brightness.dark,
  ),
  home: const BrutalScreen(body: Text('Shelf')),
);
```

**Checking it.** Brutal draws the colours it is given and holds none to a ratio. Its own palette and the presets
under Make it yours are chosen to read; pump a page in yours by day and by night and look at every word and icon
against what it sits on. The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/)
gives five more palettes as code to copy (poster, zine, riso, blueprint and acid).

## Make it yours

Every value Brutal draws is open. The theme carries the look's signature, each part's theme slot and `style:`
carry the rest, and a widget goes wherever words do. Left alone, Brutal draws as it always has.

- **Light and dark.** `BrutalApp(brightness:)` left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it. A new brightness or palette blends: every colour of the page eases to it.
- **Density.** `BrutalDensity.standard` (48 px controls), `.comfortable` (44) and `.compact` (40), set by
  `BrutalApp(density:)` over both brightnesses, or by `BrutalThemeData.light(density:)` and its kin. Left null it
  follows the platform, as `VisualDensity.adaptivePlatformDensity` does. It moves controls; list rows and navigation
  keep their height, and every tap target stays at 40 by 40.
- **The rule.** `BrutalThemeData(borderWidth:)` (2 by default; 0 draws none), `borderColor:` (the ink when null)
  and `borderLine:`, `BrutalBorderLine.single` or `.double` (two lines in the rule's width). A switch's track grows
  with a heavier rule, so its thumb keeps its size.
- **The hard shadow.** `shadow: BrutalShadow(offset:, color:, fill:, spacing:, angle:)`: any offset (4, 4 by
  default, mirrored right to left), any colour (the ink when null; a block's for a coloured shadow), and a fill:
  `BrutalShadowFill.solid`, `.hatched`, `.striped`, `.dotted` or `.outline`. A pattern's `weight` (its lines'
  width and its dots' radius) is the rule's width unless given, so it reads as heavily as the lines round it; its
  `spacing` follows the weight and its `angle` is 45° unless given. `BrutalShadow.none` lays every part flat.
- **Shape.** Square by default. `shape:` takes any `OutlinedBorder` (`RoundedRectangleBorder`, `StadiumBorder`,
  `BeveledRectangleBorder`) for every part, its rule, its shadow and the frames round a list, a table or a row of
  cells; a part's `style: BrutalStyle(shape:)`, or its slot in the theme, sets its own. Under a fully round theme
  shape a check box only rounds its corners, so it never reads as a radio.
- **Each part's style.** Every part reads its `style:`, then its theme slot (`framedButtonStyle`, `checkboxStyle`,
  `chipStyle` and the rest), then Brutal's own, for every slot it draws: `fixedSize`, `minimumSize` and
  `maximumSize`; `shape`, `borderRadius` and `corners`; `side`, `depth` and `shadows`; `padding`, `textStyle`
  and `iconSize`. A fill nested in a group (a segment, a stepper's key, a cell of a toggle or button group, a list
  group's, a select's or a menu's row, a disclosure in a group) takes the corners the group's outline gives it; one
  that stands inside its frame (a switch's thumb, a command palette's row) stands concentric with them, its radius the
  frame's less the inset. Only a shape on the nested part's own `style:` overrides it. A `fixedSize` may draw a
  part smaller than a finger: its target stays 40 by 40, and `tapTargetSize` raises it, never lowers it. A slot a
  part can't draw is named in its `style` doc.
- **Press.** `press: BrutalPress.sink` (a pressed part sinks into its shadow, the default), `.lift` (it rises and the
  shadow grows) or `.none`.
- **Lettering.** `lettering: BrutalLettering.upper` (labels in capitals, the default) or `.asWritten`.
- **Focus.** `focusStyle: BrutalFocusStyle(form:, color:, width:, gap:)`: an inset bar (`BrutalFocusForm.bar`, the
  default), an `.outline` round the part, or `.none` for an app that marks focus its own way. With no colour given
  it is `BrutalColors.focusOnLight` on a light ground and `.focusOnDark` on a dark one: the signal, except that
  Brutal's own palettes give a deeper orange on white so the mark stands out.
- **Typeface.** `BrutalThemeData(typeface:)` and `BrutalThemeData.from(typeface:)` take ui_core's
  `RawTypeface(family:, package:, fallback:, capHeight:)` for every part and the Material theme under them;
  `BrutalThemeData.spaceGrotesk` is the look's own. Give the family's `capHeight` (its capitals as a share of its
  size) so words sit centred in their cells; left null, ui_core's table of known families gives it, else the
  platform face's.
- **Glyphs.** `glyphs:` holds every glyph the parts draw by role: back, close, the chevrons, check, search, clear,
  calendar, the sort arrows, the drag handle, a notice's tone, and Brutal's own `BrutalGlyph` roles (previous, next,
  pull, date range, empty, retry, rating, file, image). `BrutalThemeData.lucide` is the default;
  `BrutalThemeData.lucide.merge(RawGlyphs.icons({RawGlyph.close: myClose}))` swaps one. A glyph with a direction
  (back, the chevrons) turns right to left.
- **Motion.** `motion: BrutalMotion(press:, color:, move:, overlay:)`: how a press, a change of colour, a thumb or
  indicator and an overlay move, each a `RawMotion` (`RawMotion.spring`, `.timed` or `.none`).
  `BrutalMotion.off` stills every part; a part's `style: BrutalStyle(motion:)` sets its own. Reduce Motion is
  honoured either way.
- **Your own values.** `extensions: RawThemeExtensions([BrandGlow(...)])` carries an app's own typed values (a
  `RawThemeExtension` each) beside the theme, blended with it on a change of brightness; read one with
  `BrutalTheme.of(context).extension<BrandGlow>()`.
- **Words as widgets.** Every label, title and message takes a widget. A `Text` is drawn in Brutal's type and
  lettering, centred in its cell; any other widget (a `Row` with an icon, a `Text.rich`) is laid out as given, in
  the part's text style and icon colour. Fields take `label:`, `hint:`, `helper:` and `error:` widgets beside their
  `labelText:`-style strings, and a `BrutalSelect`, `BrutalCombobox`, `BrutalFormField` and the date pickers pass
  them on. A screen reader reads a `Text`'s words; give any other widget the part's `semanticLabel` where it has one.
- **One part, or one subtree.** Every part takes `style:` (a `BrutalStyle`) and reads its slot in the theme
  (`BrutalThemeData.chipStyle`, `.dialogStyle`, `.dialogActionStyle`, `.formFieldStyle`, `.brandStyle` and so on);
  each part's documentation says which fields it reads. Each field resolves per state, and a value left null falls
  through to the next layer. A style's `side:` sets the rule's colour and width for that part, `edge:` its colour
  alone. Every part that draws a face also takes its style's `iconColor`, `shadows` (drawn as given, in place
  of the hard shadow), `depth` (how far the hard shadow stands: 0 lays the part flat, 2 doubles it), `motion` and
  `backgroundBuilder` / `foregroundBuilder`; every part that takes presses its `mouseCursor`; the buttons also
  `alignment`. `brutalShadowSlot` gives one part its own hard
  shadow, and `BrutalButton.styleFrom(fill:, foreground:, shadow:, ...)` builds a button's style from single values:

  ```dart
  final loud = BrutalButton.filled(
    style: BrutalButton.styleFrom(
      fill: const Color(0xFFFF2E88),
      shadow: const BrutalShadow(offset: Offset(8, 8), fill: BrutalShadowFill.hatched),
      enabledMouseCursor: SystemMouseCursors.click,
    ),
    onPressed: () {},
    child: const Text('Buy'),
  );
  ```
 A pointer over a part changes only the cursor: hover is a desktop's wash, not Brutal's, but the hovered state
  reaches every style, so an app can add one. `BrutalTheme(data: BrutalThemeData.dark())` restyles one subtree, and
  `BrutalTheme.of(context)` reads the theme in scope.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:brutal_ui/brutal_parts.dart`, the shared helpers; use `brutal_ui.dart` everywhere else. The parts library
  serves copied parts and follows semantic versioning with the main library.
- **Pages.** Under `BrutalApp` every route takes Brutal's page motion (a pushed page slides 24 px in from the trailing
  edge), and on iOS a page still pops with a swipe from the leading edge; push a page of your own with
  `BrutalPageRoute(builder:)`. Under a `MaterialApp`, give it `theme: ThemeData(pageTransitionsTheme:
  PageTransitionsTheme(builders: brutalPageTransitions))`.

### Your style on every part

One style through the theme: keys, fields and chips 40 high, switches 28 (their targets stay 40), every face cornered
12 with a 2 px side.

```dart
BrutalThemeData ours(BrutalThemeData base) {
  BrutalStyle style({double? height}) => BrutalStyle(
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
    side: WidgetStatePropertyAll(BorderSide(color: base.colors.inkMuted, width: 2)),
    fixedSize: height == null ? null : WidgetStatePropertyAll(Size.fromHeight(height)),
  );
  return base.copyWith(
    framedButtonStyle: style(height: 40),
    filledButtonStyle: style(height: 40),
    textFieldStyle: style(height: 40),
    chipStyle: style(height: 40),
    switchStyle: style(height: 28),
    listGroupStyle: style(),
  );
}

// BrutalApp(theme: ours(BrutalThemeData.light()), darkTheme: ours(BrutalThemeData.dark()), home: ...)
```

One part, over its theme slot:

```dart
BrutalButton(
  onPressed: () {},
  style: const BrutalStyle(
    fixedSize: WidgetStatePropertyAll(Size(160, 32)),
    shape: WidgetStatePropertyAll(StadiumBorder()),
  ),
  child: const Text('Save'),
)
```

It draws 32 high; its target stays 40.

### Five presets

Five starting points, built with the API above alone, each leaning on different options; the example app carries them
in `example/lib/presets/brutal_presets.dart`. Each is a style (the rule, shadow, shape, type, density and motion, with
no colours) and its own colours by day and by night, so a style also takes colours not its own. Copy the one nearest
your brand and change what you like.

**Ledger**, a quiet working tool: square, a 2 px rule, a short solid shadow in the blue block, compact controls that
don't move when pressed, words as written, a focus outline; a deep blue signal over cool pastel blocks.

```dart
BrutalThemeData ledgerStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  density: BrutalDensity.compact,
  shadow: BrutalShadow(offset: const Offset(3, 3), color: colors.blue),
  press: BrutalPress.none,
  lettering: BrutalLettering.asWritten,
  focusStyle: const BrutalFocusStyle(form: BrutalFocusForm.outline),
);

BrutalColors ledgerColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        signal: dark ? const Color(0xFF8EA6FF) : const Color(0xFF1D3FBF),
        onSignal: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        lead: const Color(0xFFC9D3FF),
        blue: const Color(0xFF7C9CFF),
        pink: const Color(0xFFB8E8D2),
        violet: const Color(0xFFD9CCFF),
      );
}
```

**Billboard**, louder than Brutal: capitals tracked wide, a 4 px rule, a 10 px striped shadow; a hot pink signal over
yellow, cyan and pink blocks. Give it a poster face of your own through `typeface:`.

```dart
BrutalThemeData billboardStyle(BrutalColors colors) {
  final words = BrutalTextTheme.from(colors);
  return BrutalThemeData(
    colors: colors,
    textTheme: words.copyWith(
      headline: words.headline.copyWith(fontSize: 34, letterSpacing: -1),
      title: words.title.copyWith(fontSize: 22),
      label: words.label.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),
    borderWidth: 4,
    shadow: const BrutalShadow(
      offset: Offset(10, 10),
      fill: BrutalShadowFill.striped,
    ),
  );
}

BrutalColors billboardColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFFF2E88),
          onSignal: const Color(0xFF000000),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFF3DE0FF),
          pink: const Color(0xFFFF8AD8),
          violet: const Color(0xFFFFB238),
        );
```

**Newsprint**, ink and paper only, its identity in its colours: cream stock, newsprint greys for every block, the ink as
the signal, a 3 px double rule and a halftone (dotted) shadow.

```dart
BrutalThemeData newsprintStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  borderWidth: 3,
  borderLine: BrutalBorderLine.double,
  shadow: const BrutalShadow(
    offset: Offset(6, 6),
    fill: BrutalShadowFill.dotted,
    weight: 1.5,
  ),
);

BrutalColors newsprintColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xFF1B1915) : const Color(0xFFF3EBD8);
  final ink = dark ? const Color(0xFFF3EBD8) : const Color(0xFF15130F);
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: paper,
        surface: dark ? const Color(0xFF25221C) : const Color(0xFFFBF6EA),
        ink: ink,
        inkMuted: dark ? const Color(0xFFBDB29C) : const Color(0xFF5A5346),
        signal: ink,
        onSignal: paper,
        lead: const Color(0xFFE4DCC8),
        blue: const Color(0xFFD3CAB4),
        pink: const Color(0xFFEDE6D4),
        violet: const Color(0xFFC9C0A9),
      );
}
```

**Pop sticker**, 16 px corners and pill buttons and chips, a heavy hatched shadow, controls that lift, words as written;
a magenta signal over pink and yellow blocks.

```dart
BrutalThemeData stickerStyle(BrutalColors colors) {
  const pill = BrutalStyle(shape: WidgetStatePropertyAll(StadiumBorder()));
  return BrutalThemeData(
    colors: colors,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    shadow: const BrutalShadow(
      offset: Offset(6, 6),
      fill: BrutalShadowFill.hatched,
      weight: 3,
    ),
    press: BrutalPress.lift,
    lettering: BrutalLettering.asWritten,
    filledButtonStyle: pill,
    framedButtonStyle: pill,
    chipStyle: pill,
  );
}

BrutalColors stickerColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFD6246E),
          onSignal: const Color(0xFFFFFFFF),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFFFF9AD5),
          pink: const Color(0xFFFFC94D),
          violet: const Color(0xFFFFB3E0),
        );
```

**Blueprint**, its identity in its colours: white lines on blueprint blue by day and by night, a yellow signal;
chamfered corners, an outline shadow, words as written.

```dart
BrutalThemeData blueprintStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(6)),
  shadow: const BrutalShadow(
    offset: Offset(5, 5),
    fill: BrutalShadowFill.outline,
  ),
  lettering: BrutalLettering.asWritten,
);

BrutalColors blueprintColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: dark ? const Color(0xFF0D2552) : const Color(0xFF2456A6),
        surface: dark ? const Color(0xFF133166) : const Color(0xFF2C62B6),
        ink: const Color(0xFFFFFFFF),
        inkMuted: const Color(0xFFCFE0FF),
        disabled: const Color(0xFF8FA9D6),
        signal: const Color(0xFFFFD23F),
        onSignal: const Color(0xFF000000),
        danger: const Color(0xFFFF8A80),
        onDanger: const Color(0xFF000000),
        lead: const Color(0xFFBFE3FF),
        blue: const Color(0xFF9FD3FF),
        pink: const Color(0xFFD7ECFF),
        violet: const Color(0xFFA9C4FF),
      );
}
```

A preset in its own colours, or its style in a brand's:

```dart
final sticker = BrutalApp(
  theme: stickerStyle(stickerColors(Brightness.light)),
  darkTheme: stickerStyle(stickerColors(Brightness.dark)),
  home: const BrutalScreen(body: Text('Shelf')),
);

final brand = BrutalApp(
  theme: stickerStyle(
    BrutalThemeData.from(signal: const Color(0xFF0A7D4F)).colors,
  ),
  home: const BrutalScreen(body: Text('Shelf')),
);
```

## Good to know

- **Imports.** `package:brutal_ui/brutal_ui.dart` holds every part and re-exports Flutter's widgets, ui_core
  (`RawForm`, `RawFormField`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts) and a field's text
  settings (`TextInputType`, `TextInputAction`, `TextCapitalization`), so a page of Brutal's parts needs no other
  import; a file that gives a field a `TextInputFormatter` adds `package:flutter/services.dart`. material_ui and
  cupertino_ui come with it as dependencies (a field is Flutter's Material text field underneath), not re-exported.
  Brutal's parts draw Lucide's glyphs; for the app's own icons (a destination's) add lucide_icons_flutter and pass
  `Icon(LucideIcons.…)` (the list is at lucide.dev/icons).
- **The app and the host.** `BrutalApp` is the one mount: `BrutalHost` (Brutal's theme by day and by night, the
  palette, the page's ground and the toasts), Brutal's page change, Brutal's scroll bar on a desktop
  (`BrutalScrollBehavior`), the default text style, ui_core's words and the Material and Cupertino words a text
  field's menu needs. Dialogs and sheets need no mount of their own: each rises on the navigator's overlay in the
  theme it was raised in. An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `BrutalHost` in
  its `builder`, above the navigator, and gets the same Brutal, the page change aside (see Pages).
  Call `await brutalLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the web
  never shows a word in a fallback face or a glyph as an empty box.
- **The shell.** `BrutalAppShell` puts its places (`BrutalDestination`s, each an `icon` widget and a `label`) in a bar at a phone's foot, in a rail down the start
  from 600 wide and in a side list from 1024, with the app's `brand` (a `BrutalBrand`) at its head; pass the current one in
  `selectedIndex` and change it in `onDestinationSelected`. `BrutalAppShell.branches` keeps a stack for each place: a
  pushed page keeps the rail or the side list while the bar steps away (`hideBarOnPush`), and back pops it;
  `navigatorKeys` and `backBehavior` (ui_core's `RawBranchBackBehavior`) work as in other shells. `action` (a
  `BrutalShellAction`) stands over a root page's bottom end. A screen reader hears the places as tabs.
- **Pages and rows.** A `BrutalScreen` is a top bar, a body in the page's margins no wider than 1200, and an optional
  `footer` fixed on a rule at its foot; on a wide window give a form a narrower column of its own (560, say). A list is
  a `BrutalListGroup` of ruled rows; a `BrutalListTile` pushes its page with Flutter's own route, and the pushed page's
  bar (`BrutalAppBar.autoLeading`) has its way back, as do Escape and the back gesture. A row's name reads its tag:
  "Piranesi, Susanna Clarke, To read". `selected: true` marks the row whose item is open beside the list, filled in
  ink. A `BrutalBlock` is the screen's one flat block of colour.
- **Row actions.** `BrutalSwipeRow` holds a row's actions (`BrutalSwipeAction`, `isDestructiveAction: true` for a
  delete) behind it; confirm a delete in a dialog. A pointer drags the row open as a finger swipes it, but nothing on
  screen says it slides, so on a desktop give the row a visible action for the same command too: a trailing menu or
  key.
- **Buttons.** `BrutalButton.filled` is the screen's one main action (the signal colour on its hard shadow),
  `BrutalButton` (framed) any other, `BrutalButton.text` quiet words; `isDestructiveAction` draws any of them in the
  danger red. A null `onPressed` (a row's `onTap`, a control's `onChanged`) disables it.
- **Forms.** Brutal has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on submit,
  as Flutter's `Form` does with `TextFormField`. `BrutalTextField` takes `validator`, `onSaved` and
  `autovalidateMode`, so the form's validate, save and reset reach it: each error shows under its field
  in red, the first wrong field takes focus, and a screen reader hears how many need attention; after that the errors
  follow the typing. `BrutalPasswordField`, `BrutalSelect`, `BrutalDatePicker`, `BrutalSwitch`, `BrutalCheckbox`,
  `BrutalRadio`, `BrutalSegmentedButton` and `BrutalSlider` keep their own value: they take `value`, `onChanged` and (most)
  `errorText` from the app's state, the form passes them by, and the app puts them back itself, as the example's Cancel
  does. A switch or a checkbox draws no words: `BrutalFormField(labelText:)` gives a lone control its visible label,
  above it. `autovalidateMode: AutovalidateMode.onUserInteraction` checks a field as the reader types. To clear a form
  after a save, call its `reset()`, which hides the errors and leaves the text, then clear the controllers and the
  other answers. Every field takes its column's width.
- **Dates.** `BrutalDatePicker` raises the calendar and writes the day as the app's language writes a date in a field
  (`RawWidgetsLocalizations.formatMediumDate`): "Oct 2, 2026" in English, "2 Oct 2026" in British English.
- **Dialogs and toasts.** A `BrutalDialog` stands on its hard shadow; its actions (`BrutalDialogAction`) pop the route
  with the answer, which `showBrutalDialog` returns, and Escape, the barrier and the back gesture return null. Focus
  goes back where it was. `showBrutalToast` says what happened.
- **Labels.** A part's `label` is the words it draws; `semanticLabel` is a name only a screen reader hears. A glyph beside words, a tag and a person's monogram grow with the
  reader's text.
- **Keyboard and focus.** Every control reports its role, label, value and state. Tab moves in reading order; a tab
  bar or a navigation list is one Tab stop with arrows between its places; F6 moves between the places and the page.
  Keyboard focus is a solid block along a control's lower edge, and the selected state is the ink fill; in an open list
  (a menu, a select's) the pointer and the keys are one place, one row lit with a narrow rule inside its edges.
  Tooltips open on focus or hover and close with Escape; dialogs keep focus inside and give it back. Android's Back
  closes the innermost raised part before it leaves the page.
- **Touch and motion.** Every control takes at least 40 by 40, for a finger and a pointer alike (ui_core's floor); a
  `RawTapTargetScope` above the theme sets an app's own. With the platform's reduced motion on, every change of state
  switches at once.
- **Text size.** Parts follow the system's text scale: words wrap or end with an ellipsis on purpose, controls grow
  taller, date pickers scroll in the room round their field and charts scale their axes.
- **Languages and right to left.** Under a right-to-left language rows, fields, menus, charts and navigation turn,
  the hard shadow falls toward the end, and parameters say start and end. Give `BrutalApp` `supportedLocales:
  RawWidgetsLocalizations.supportedLocales`: the parts' shared words (Close, Cancel, Today) come in ui_core's 30
  languages and a right-to-left language lays out from the right. A text field's menu (Copy, Paste) is in English; for
  it in the reader's language, add material_ui's `GlobalMaterialLocalizations.delegates` to `localizationsDelegates`,
  so no `flutter_localizations` is needed. Brutal's own words (a table's row count) come from `BrutalLocalizations`,
  English until an app gives a `LocalizationsDelegate<BrutalLocalizations>` of its own. Space Grotesk covers Latin;
  other scripts fall back to the platform's fonts.
- **The host library.** `package:brutal_ui/brutal_host.dart` is for a tool that shows Brutal's screens in a shell of
  its own; an app doesn't need it. It follows semantic versioning with the main library.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. brutal_ui depends on ui_core
^1.0.1 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Space Grotesk uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
