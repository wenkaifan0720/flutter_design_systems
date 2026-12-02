# minimal_ui

Minimal is a design system for Flutter in the manner of shadcn/ui: neutral surfaces, hairlines instead of boxes,
tabular figures and one accent colour, across a full kit of navigation, forms, dense lists and tables, overlays and
charts, by day and by night, in its own palette or one you build.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/desktop_light.webp" width="72.7%" alt="Minimal on a 1024 × 768 desktop by day: the book list on hairlines beside the open book's form, and the sidebar with its destinations.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/phone_light.webp" width="25.2%" alt="Minimal on a 375 × 812 phone by day: the book list with status tags on hairline rows, above the tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Minimal on a 1024 × 768 desktop by night: the same list and form on near-black neutrals with one blue accent.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/minimal_ui/screenshots/phone_dark.webp" width="25.2%" alt="Minimal on a 375 × 812 phone by night: the book list and the tab bar on near-black neutrals.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=minimal) · [API
reference](https://pub.dev/documentation/minimal_ui/latest/)

## Install

```sh
flutter pub add minimal_ui
```

## A first app

```dart
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(
    title: 'Books',
    home: MinimalScaffold(
      topBar: MinimalAppBar(title: 'Books'),
      body: MinimalListTile(title: Text('Middlemarch')),
    ),
  ),
);
```

On Flutter 3.50 and later, `flutter create` writes a `main.dart` that imports material_ui and builds a `MaterialApp`:
replace both with the import and the `MinimalApp` above.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings that choose between Minimal's palette and the app's own green. `example/lib/gallery.dart`
(`flutter run -t lib/gallery.dart`) sets every part on its page, by day and by night, with a Customize panel
(direction and text size) and three fuller apps: a habit tracker, an issue tracker and a bakery's back office.
Before shipping, give the app the two things under Good to know that the start leaves out: `await
minimalLoadFonts()` before `runApp` (The app) and Minimal's words (Languages and right to left).

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `MinimalApp` (`.router`), `MinimalHost`, `MinimalAppShell` (`.branches`), `MinimalShellAction`, `MinimalLayout`, `MinimalScaffold`, `MinimalPage`, `MinimalSheetPage`, `MinimalPageRoute`, `MinimalFadeRoute`, `MinimalAppBar`, `MinimalActionBar`, `MinimalTabBar`, `MinimalNavigationBar`, `MinimalNavigationRail`, `MinimalNavigationDrawer`, `MinimalBreadcrumb`, `MinimalPagination`, `MinimalPageDots`, `MinimalStepProgress`, `MinimalMenuBar`, `MinimalCommand` |
| Forms | `MinimalButton`, `MinimalIconButton`, `MinimalButtonGroup`, `MinimalSplitButton`, `MinimalToggleGroup`, `MinimalLink`, `MinimalKbd`, `MinimalForm`, `MinimalFormField`, `MinimalFormSection`, `MinimalFormRow`, `MinimalTextField`, `MinimalTextFormField`, `MinimalTextArea`, `MinimalPasswordField`, `MinimalSearchField`, `MinimalNumberField`, `MinimalInputGroup`, `MinimalInputOtp`, `MinimalComposer`, `MinimalSelect`, `MinimalCombobox`, `MinimalMultiSelect`, `MinimalRadioGroup`, `MinimalRadio`, `MinimalSelectionGroup`, `MinimalChoiceRow`, `MinimalCheckbox`, `MinimalCheckMark`, `MinimalSwitch`, `MinimalSegmentedButton`, `MinimalChip`, `MinimalChipRow`, `MinimalFilterBar`, `MinimalFilter`, `MinimalPropertyBar`, `MinimalPropertyPill`, `MinimalInputRow`, `MinimalSearchEntry`, `MinimalCounter`, `MinimalComposerAction`, `MinimalSignInButton`, `MinimalSignInStack`, `MinimalPressable`, `MinimalSlider`, `MinimalRangeSlider`, `MinimalRating`, `MinimalColorPicker`, `MinimalFileUpload`, `MinimalDatePicker`, `MinimalDateRangePicker`, `MinimalCalendar`, `MinimalTimePicker` |
| Lists and data | `MinimalListSection`, `MinimalListTile`, `MinimalMetaRow`, `MinimalDivider`, `MinimalDismissible`, `MinimalRefreshIndicator`, `MinimalScrollArea`, `MinimalResizable`, `MinimalReveal`, `MinimalDataTable`, `MinimalSection`, `MinimalSectionHeader`, `MinimalSwipeActions`, `MinimalProperty`, `MinimalDescriptionList`, `MinimalTable`, `MinimalTreeView`, `MinimalReorderableListView`, `MinimalDisclosure`, `MinimalCarouselView`, `MinimalCard`, `MinimalAvatar`, `MinimalAvatarGroup`, `MinimalIconTile`, `MinimalPaletteSwatch`, `MinimalMedia`, `MinimalCodeBlock`, `MinimalStat`, `MinimalStatRow`, `MinimalTimeline` |
| Overlays | `MinimalDialog`, `showMinimalDialog`, `MinimalSheet`, `showMinimalSheet`, `MinimalBottomSheet`, `showMinimalBottomSheet`, `MinimalActionSheet`, `showMinimalActionSheet`, `MinimalMenu`, `showMinimalMenu`, `MinimalPopover`, `MinimalHoverCard`, `MinimalTooltip` |
| Feedback | `showMinimalSnackBar`, `MinimalSnackBar`, `MinimalToaster`, `MinimalStatusView`, `MinimalSegmentBar`, `MinimalWeekDots`, `MinimalTag`, `MinimalBadge`, `MinimalStatusBadge`, `MinimalStatusIcon`, `MinimalPriorityIcon`, `MinimalBanner`, `MinimalEmptyState`, `MinimalErrorState`, `MinimalLoadingState`, `MinimalSkeleton`, `MinimalLinearProgressIndicator`, `MinimalCircularProgressIndicator`, `MinimalMeter` |
| Charts | `MinimalLineChart`, `MinimalAreaChart`, `MinimalBarChart`, `MinimalPieChart`, `MinimalSparkline`, `MinimalHeatmap`, `minimalChartPalette` |

## Colour

Minimal ships one palette, designed by day and by night: a blue accent on neutral greys. `MinimalApp` and
`MinimalHost` use it when they are given no theme; `MinimalThemeData.standard(brightness)` builds it.

Build your own from an accent and, if you like, a neutral: `MinimalThemeData.from` works out readable label and
accent colours for each brightness. `MinimalThemeData(colors: MinimalColors(...))` sets every role by hand.

```dart
MinimalApp(
  light: MinimalThemeData.from(primary: const Color(0xFF2F7D5B)),
  dark: MinimalThemeData.from(
    primary: const Color(0xFF5FB98E),
    brightness: Brightness.dark,
  ),
  home: const MinimalScaffold(
    topBar: MinimalAppBar(title: 'Books'),
    body: MinimalListTile(title: Text('Middlemarch')),
  ),
)
```

Check a palette before you ship it: ui_core_test's `DesignContrastCheck` holds words, rims and the focus ring to their
contrast on every ground, and `DesignToneCheck` keeps the status tones apart from the accent, as Minimal's own tests
do. To offer palettes in an app, name each with ui_core's `RawNamedPalette` (an `id` to store, a `label` to show,
its swatches) and draw it beside its name with `MinimalPaletteSwatch(palette)`, as the example's settings do. The
[docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/) has five more palettes, each
as code to copy.

## Make it yours

Three levels, each over the one before it: the theme's values change every part at once, a part theme in
`MinimalThemeData.components` changes one kind of part across the app, and a part's own `style:` changes that part.
A part's `style` wins over its part theme, which wins over the theme's values, which win over Minimal's own.

The theme. `MinimalApp(customize: brand, home: …)` lays this over Minimal's day and night themes alike (or give
`light:` and `dark:` themes of your own): softer corners, one density step closer, half-pixel lines, quiet cards,
rules that start past a row's glyph, 40 px primary buttons and 20 px checkboxes.

```dart
MinimalThemeData brand(MinimalThemeData theme) => theme.copyWith(
  shapeScheme: const MinimalShapes(radius: 10).scheme,
  density: MinimalDensity.comfortable,
  hairline: .5,
  cardTreatment: MinimalCardTreatment.flat,
  dividers: const MinimalDividers.rules(
    indent: EdgeInsetsDirectional.only(start: 52),
  ),
  components: theme.components.copyWith(
    primaryButton: const MinimalStyle(
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
    ),
    checkbox: const MinimalStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(20)),
    ),
  ),
);
```

One part. A `MinimalStyle` slot is a `WidgetStateProperty`, so a press, a hover or a focus can differ:

```dart
Widget saveButton(VoidCallback onSave) => MinimalButton(
  onPressed: onSave,
  style: MinimalStyle(
    fill: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.pressed)
          ? const Color(0xFF0B5F59)
          : const Color(0xFF0F766E),
    ),
    borderRadius: const WidgetStatePropertyAll(
      BorderRadius.all(Radius.circular(20)),
    ),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
  ),
  child: const Text('Save'),
);
```

- **Light and dark.** `MinimalApp(brightness:)` (and `MinimalHost`'s) left null follows the platform;
  `Brightness.light` or `Brightness.dark` pins it. A change of theme or brightness eases across.
- **Your own colours.** Build them as Colour shows and hand them to `light:` and `dark:`; one left null stays
  Minimal's. `customize:`, a function from theme to theme, changes the day and night themes alike.
- **Density.** `MinimalDensity.standard` (32 px controls, 44 px rows), `.comfortable` (one step tighter) and
  `.compact` (two steps, 28 px controls), or any `MinimalDensity(horizontal:, vertical:)`.
  `MinimalHost(density:)` sets both brightnesses at every window width; left null it is
  `MinimalDensity.adaptivePlatformDensity`: compact on macOS, Windows and Linux, standard on touch. Density never moves
  the touch floor.
- **Corners.** `MinimalThemeData.shapeScheme` holds the corners every part reads (4, 8, 10, 14 and 18, and round), and
  `MinimalThemeData.shapeRanges` names the bands Minimal's own design keeps each step in, from square up to the most a
  control takes before it reads as a pill (8, 12, 14, 20 and 24); nothing applies them, and a scheme past them is drawn
  as given. `MinimalShapes(radius: r).scheme` sets every step from one radius; a small step of zero squares off
  capsules. A checkbox's 16 px box takes the smallest step, which `MinimalShapes(radius: 12)` sets to 8: a circle, read
  as a radio. Give a scheme of your own (`RawShapeScheme(corners: RawCornerScale(...))`) to keep the smallest step
  squarer than the rest, as the Paper preset does. One part takes its own corners
  from `MinimalStyle(corners:)`, a `RawCorners` by start and end, so they turn right to left; a style's `shape` wins
  over its `borderRadius`, which wins over its `corners`. In a joined strip (a segmented button, a button group) they
  shape the strip's ends. Radios, slider thumbs and avatars stay round.
- **Lines.** `hairline` is the rule between rows and under bars (1), `rim` the edge round a control, a field or a
  card (1), and `focusWidth` the focus ring (2). A part's `side` (a `BorderSide`) or `edge` (its colour alone)
  draws one part's edge.
- **Cards.** `cardTreatment` sets every card's: `outlined` (Minimal's, the card fill in a hairline rim), `flat` (the
  muted fill in the rim), `inset` (the sunken fill in the rim), `raised` (the smallest shadow, no rim) or `tinted` (the
  accent's tint, no rim). The last two leave Minimal's flat page; a card's own `treatment:` sets one.
- **Dividers.** `dividers` sets how list sections divide their rows: `MinimalDividers.rules(indent:)` (Minimal's
  hairline under every row but the last, set in from the rows' sides by `indent`) or `MinimalDividers.none(gap:)` (no
  line, the rows `gap` apart). A section's `dividers:` sets one.
- **Depth.** `elevation` is the shadow under what floats (menus, popovers, toasts, sheets, dialogs):
  `MinimalElevation.of(brightness)` is Minimal's, `MinimalElevation.none` casts none. A part's `depth` lifts one.
- **Typeface and type.** `MinimalTypeface.app(sans:, mono:)` sets your fonts in place of the bundled Geist and Geist
  Mono; `MinimalTypeface(sans:, mono:)` takes ui_core `RawTypeface`s, cap heights and all. `text` holds the scale
  (`giant` to `control`): `theme.text.copyWith(h1: theme.text.h1.copyWith(fontWeight: FontWeight.w700))` changes a
  step, `theme.text.map(...)` every step.
- **Icons and your own marks.** A part takes its glyph as a widget: `Icon(LucideIcons.bell)` draws through
  `MinimalIcon`, on Lucide's cut nearest `MinimalThemeData.iconStroke` (Minimal's 1.75 takes the finer cut, 2 the
  face's own), at the part's size and in its ink unless the `Icon` gives its own. Any other widget (an SVG, an
  avatar, a glyph from your own icon font) draws as given under the part's icon size and ink.
- **Titles.** A list row's, a dialog's, a button's and a chip's words are widgets (`Text('Save')`). A top bar's title
  is a `String`: the bar stands one line on its middle by its capitals and measures it to give way to the actions.
- **Every slot, on every part.** `MinimalStyle` is ui_core's `RawStyle`: `fill`, `foreground`, `iconColor`,
  `edge`, `overlay`, `side`, `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and `depth`, each resolved with the part's states (hovered,
  pressed, focused, selected, disabled, error, dragged). Each part reads every slot it can draw, and its doc names the
  slots it reads. `fixedSize` sets a control's height (`Size.fromHeight(40)`) or a choice's size
  (`Size.square(20)`); the touch target stays at the floor however small the face. The hosts and layouts
  (`MinimalApp`, `MinimalHost`, the shells, `MinimalScaffold`, `MinimalForm` and the like) draw no face and take no
  style.
- **One subtree.** `MinimalTheme(data:)` themes one subtree, `AnimatedMinimalTheme` eases between two, and
  `context.minimalTheme` reads the theme in scope.
- **Measure.** `MinimalScaffold(maxWidth: MinimalLayout.contentWidth(context))` holds the top bar, the body and the
  footer to the page's measure: 840 from `MinimalLayout.expanded` (960 wide), 680 from `MinimalLayout.compact` (600),
  the whole width below. A control that fills its column stops at `MinimalLayout.controlMax` (320) from 600 up.
- **Pages.** `MinimalApp` pushes its routes as `MinimalPageRoute`s: a push fades and moves 8 px, and the iOS back
  gesture stays. Push your own with `MinimalPageRoute(builder:)`, or give a router's pages as `MinimalPage`s;
  `MinimalFadeRoute` replaces a page with a fade.

### Presets

The example's `lib/presets/minimal_presets.dart` holds five presets written with the public API alone. Each is a style
and its own colours, apart: the colours function gives its theme by day and by night (an accent and a neutral grey
through `MinimalThemeData.from`), and the style function lays corners, density, lines, cards, dividers, depth, type and
part themes over any palette's theme, reading colours by role only. So a style goes over your own colours as well as
its own: `consoleStyle(consoleColors(brightness))` is Console as it comes, and
`consoleStyle(MinimalThemeData.from(primary: brand, brightness: brightness))` is Console in your brand's colour.

Each keeps Minimal's laws: corners inside `shapeRanges` and the same on every side, lines no heavier than a hairline,
an icon stroke Lucide cuts, nothing on the page casting a shadow, one accent, a choice said in ink. The options past
them (raised or tinted cards, heavier lines, corners past the ranges or uneven) are yours to take. Copy the block
nearest your brand and change what you like; none is part of the package's API.

**Console.** A terminal of a tool: cyan on slate, Geist Mono for every word, square corners, 28 px controls, 14 px checks and cards set into the page.

```dart
/// Console's colours: cyan on slate greys.
MinimalThemeData consoleColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF0891B2),
  neutral: const Color(0xFF64748B),
  brightness: brightness,
);

/// Console, a terminal of a tool: Geist Mono for every word, square corners
/// (chips and segments too), two density steps closer (28 px controls),
/// 14 px checks, a 28 × 16 switch, tight buttons, the finer icon cut and
/// cards set into the page.
MinimalThemeData consoleStyle(MinimalThemeData palette) {
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(14)),
  );
  const button = MinimalStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 10)),
  );
  return palette.copyWith(
    typeface: const MinimalTypeface(sans: MinimalTypeface.geistMono),
    density: MinimalDensity.compact,
    shapeScheme: const MinimalShapes(radius: 0).scheme,
    cardTreatment: MinimalCardTreatment.inset,
    iconStroke: 1.5,
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button,
      ghostButton: button,
      destructiveButton: button,
      checkbox: choice,
      radio: choice,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(28, 16)),
      ),
    ),
  );
}
```

**Paper.** Warm and soft: terracotta, 12 px corners, roomy 44 px controls, 22 px choices, medium headings and rows apart by space.

```dart
/// Paper's colours: terracotta on warm greys.
MinimalThemeData paperColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFFB4532A),
  neutral: const Color(0xFF8B7355),
  brightness: brightness,
);

/// Paper, warm and soft: 12 px corners and a soft 6 px check, roomy 44 px
/// controls with wide buttons, 40 px chips, 22 px choices on a 44 × 26
/// switch, medium-weight headings, airy reading lines and rows set apart
/// by space, not rules.
MinimalThemeData paperStyle(MinimalThemeData palette) {
  final text = palette.text;
  TextStyle medium(TextStyle s) => s.copyWith(fontWeight: FontWeight.w500);
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(44)),
  );
  const button = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(44)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 22)),
  );
  const pill = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
  );
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 12,
        medium: 14,
        large: 20,
        extraLarge: 24,
      ),
    ),
    density: const MinimalDensity(horizontal: 1, vertical: 2),
    dividers: const MinimalDividers.none(gap: 8),
    text: text.copyWith(
      hero: medium(text.hero),
      display: medium(text.display),
      h1: medium(text.h1),
      h2: medium(text.h2),
      h3: medium(text.h3),
      body: text.body.copyWith(height: 22 / 14),
    ),
    components: palette.components.copyWith(
      primaryButton: button,
      secondaryButton: button,
      ghostButton: button,
      destructiveButton: button,
      iconButton: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(44)),
      ),
      textField: control,
      select: control,
      segmentedButton: control,
      filter: pill,
      chip: pill,
      checkbox: choice,
      radio: choice,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(44, 26)),
      ),
    ),
  );
}
```

**Studio.** A confident maker's tool: indigo, 6 px corners, a 2 px icon stroke, semibold labels, flat cards, 40 px controls and 20 px choices.

```dart
/// Studio's colours: indigo on Minimal's neutral greys.
MinimalThemeData studioColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF4F46E5),
  brightness: brightness,
);

/// Studio, a confident maker's tool: 6 px corners, the heavier icon cut,
/// semibold control labels, flat cards, and a bigger hand: buttons,
/// fields, selects, segments and icon buttons 40 px, filters and chips 36,
/// checkboxes and radios 20, a 40 × 24 switch.
MinimalThemeData studioStyle(MinimalThemeData palette) {
  final text = palette.text;
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
  );
  const pill = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(36)),
  );
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(20)),
  );
  return palette.copyWith(
    shapeScheme: const MinimalShapes(radius: 6).scheme,
    iconStroke: 2,
    cardTreatment: MinimalCardTreatment.flat,
    text: text.copyWith(
      control: text.control.copyWith(fontWeight: FontWeight.w600),
    ),
    components: palette.components.copyWith(
      primaryButton: control,
      secondaryButton: control,
      ghostButton: control,
      destructiveButton: control,
      iconButton: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size.square(40)),
      ),
      textField: control,
      select: control,
      segmentedButton: control,
      filter: pill,
      chip: pill,
      checkbox: choice,
      radio: choice,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(40, 24)),
      ),
    ),
  );
}
```

**Print.** Ink on paper: an ink accent, half-pixel rules, 2 px corners, 36 px controls, flat cards and rows set apart by space, not rules.

```dart
/// Print's colours: ink on Minimal's neutral greys, near-black by day and
/// near-white by night.
MinimalThemeData printColors(Brightness brightness) => MinimalThemeData.from(
  primary: brightness == Brightness.light
      ? const Color(0xFF18181B)
      : const Color(0xFFF4F4F5),
  brightness: brightness,
);

/// Print, ink on paper: rules half a pixel (a control's rim keeps a whole
/// one, so an empty check reads by night), 2 px corners, 36 px controls,
/// the finer icon cut, flat cards, no shadows, and rows set apart by a gap
/// rather than ruled.
MinimalThemeData printStyle(MinimalThemeData palette) {
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(36)),
  );
  return palette.copyWith(
    hairline: .5,
    shapeScheme: const MinimalShapes(radius: 2).scheme,
    cardTreatment: MinimalCardTreatment.flat,
    elevation: MinimalElevation.none,
    dividers: const MinimalDividers.none(gap: 4),
    iconStroke: 1.5,
    components: palette.components.copyWith(
      primaryButton: control,
      secondaryButton: control,
      ghostButton: control,
      destructiveButton: control,
      textField: control,
      select: control,
      segmentedButton: control,
      switchTheme: const MinimalStyle(
        fixedSize: WidgetStatePropertyAll(Size(36, 20)),
      ),
    ),
  );
}
```

**Folio.** An editorial reader: teal on stone, the roundest corners the look keeps, large light headings, roomy lines, 18 px choices and rules set in past the rows' glyphs.

```dart
/// Folio's colours: teal on stone greys.
MinimalThemeData folioColors(Brightness brightness) => MinimalThemeData.from(
  primary: const Color(0xFF0F766E),
  neutral: const Color(0xFF78716C),
  brightness: brightness,
);

/// Folio, an editorial reader: the roundest corners the look's ranges keep,
/// large light headings drawn tight, roomy reading lines, 40 px controls,
/// 18 px choices and rules set in past a row's leading glyph.
MinimalThemeData folioStyle(MinimalThemeData palette) {
  final text = palette.text;
  TextStyle light(TextStyle s, double grow) => s.copyWith(
    fontWeight: FontWeight.w400,
    fontSize: s.fontSize! + grow,
    letterSpacing: -.5,
  );
  const control = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.fromHeight(40)),
  );
  const choice = MinimalStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(18)),
  );
  return palette.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 10,
        medium: 14,
        large: 20,
        extraLarge: 24,
      ),
    ),
    dividers: const MinimalDividers.rules(
      indent: EdgeInsetsDirectional.only(start: 52),
    ),
    text: text.copyWith(
      hero: light(text.hero, 4),
      display: light(text.display, 4),
      h1: light(text.h1, 3),
      h2: light(text.h2, 2),
      bodyLarge: text.bodyLarge.copyWith(height: 26 / 15),
      body: text.body.copyWith(height: 22 / 14),
    ),
    components: palette.components.copyWith(
      primaryButton: control,
      secondaryButton: control,
      ghostButton: control,
      destructiveButton: control,
      textField: control,
      select: control,
      segmentedButton: control,
      checkbox: choice,
      radio: choice,
    ),
  );
}
```

## Good to know

- **Imports.** `package:minimal_ui/minimal_ui.dart` holds every part and re-exports Flutter's widgets and ui_core (the
  `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), so a file of widgets needs no other import and an app
  needs no Material import. Minimal's own glyphs are drawn to sit beside Lucide's: for icons, add lucide_icons_flutter
  and import `package:lucide_icons_flutter/lucide_icons.dart` for `LucideIcons`.
- **The app.** `MinimalApp` is the app, as `CupertinoApp` is Cupertino's: a `WidgetsApp` that takes CupertinoApp's
  parameters (`home`, `routes`, `onGenerateRoute`, `navigatorKey`, `locale`, `localizationsDelegates`,
  `scrollBehavior` and the rest; `MinimalApp.router` takes a `routerConfig`) and Minimal's themes by day and by night.
  It installs Minimal's page route, scroll bar and text style, ui_core's words and the words a text field's menu
  needs, and `MinimalHost`, which builds the themes, follows the platform's brightness unless pinned, eases a change,
  holds the toasts and caps the text scale at 200%. Call
  `await minimalLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame
  is set in Geist and Lucide's glyphs; on the web the glyphs otherwise draw as empty boxes until they arrive.
- **On MaterialApp or CupertinoApp.** An app that keeps `MaterialApp` (from material_ui), `CupertinoApp` (from
  cupertino_ui) or a bare `WidgetsApp` mounts the host in its builder:
  `builder: (context, child) => MinimalHost(child: child!)`. The host gives the same themes, toasts and words; push
  `MinimalPageRoute`s, or give MaterialApp's `ThemeData` `PageTransitionsTheme(builders: minimalPageTransitions)`, for
  Minimal's page change.
- **The shell.** `MinimalAppShell` puts its destinations (`MinimalNavItem`s) in a tab bar at a phone's foot, in a
  rail from 600 wide and in a sidebar from 960; pass the current one in `selectedIndex` and change it in
  `onDestinationSelected`. With `MinimalAppShell.branches` each destination keeps its own stack of pages: a pushed page
  keeps the rail or the sidebar beside it while the tab bar steps away, back pops it, and choosing the current
  destination again pops to its first page; `navigatorKeys` lets the app push onto a destination from outside it, and
  `backBehavior` is ui_core's `RawBranchBackBehavior`. `header` stands at the sidebar's head, inset to its gutter:
  pass bare content such as a `Text`. `action` takes a `MinimalShellAction`, the app's main action (Add, say).
  `extended: false` folds the sidebar to the rail, as `NavigationRail.extended` does; with `onExtendedChanged` a
  button at the sidebar's head folds and unfolds it. Toasts keep clear of the tab bar. Lay out by `MinimalLayout`'s
  widths rather than numbers of your own.
- **Pages and rows.** A `MinimalScaffold` is a top bar, a body and a `footer` for the page's buttons. A pushed page's
  `MinimalAppBar(parent:)` names where back goes. A form that is itself a destination's first page keeps its Save in
  the footer, which docks above a phone's tab bar, so the form pushed to edit and the form as a destination are one
  widget. From 600 wide (a rail or a sidebar beside the page) the footer follows the content: it stands under the
  fields, in the page's column, until the content outgrows the window, then docks at the pane's foot. A `MinimalListTile` is one row: `title`, `subtitle`, `meta`
  and a `trailing` tag; `selected` marks the row whose item is open beside the list, and a trailing menu is a stop of
  its own. A row's name is its words and its status tag; an avatar that repeats its title stays out.
- **Row actions.** `MinimalSwipeActions` takes `MinimalSwipeAction`s, each in the full ink unless it says otherwise: a
  delete says `destructive: true` (the danger colour) and takes a bin `icon`. Minimal never guesses it from the word,
  which is "Delete" in one language only. A pointer drags the row open as a finger swipes it, but nothing on screen
  says it slides, so on a desktop give the row a visible action for the same command too: a trailing menu or key.
- **Forms.** `MinimalTextFormField` is the form field: in a `MinimalForm`, `MinimalForm.submit(context)` checks every
  field, shows each error under its field and moves focus to the first, or saves each field and calls `onSubmitted`;
  `MinimalForm.reset(context)` puts the fields' text back. Both take a context below the form: call them from the
  button's `Builder`, as `MinimalForm`'s docs show. `MinimalSelect`, `MinimalCombobox`, `MinimalDatePicker`,
  `MinimalSwitch`, `MinimalCheckbox`, `MinimalRadioGroup`, `MinimalSegmentedButton` and `MinimalSlider` keep their
  own value: they take `value` and `onChanged`, the form's submit and reset pass them by, and the app puts them back
  from its own state, as the example's Cancel does. To make one check itself with the form, stand it in ui_core's
  `RawFormField` and hand it the field's `value`, `errorText` and `didChange`. A field checks itself on submit, then
  as it is edited after a failed one; `autovalidateMode: AutovalidateMode.onUserInteraction` checks it from its first
  edit. With a controller, a field's first value is the controller's text when it was last built, so to clear a form
  after a save, reset it and then clear the controllers (`MinimalForm`'s docs show it). Keep one field style in a
  run of fields: beside boxed text fields a date stands boxed too (`MinimalDatePicker` with
  `MinimalDatePickerPresentation.field`) and a choice from a list is a `MinimalCombobox(requireSelection: true)`; the
  row controls (`MinimalSelect`, the compact `MinimalDatePicker`, a switch row) stand together rule to rule, as a
  settings list in a `MinimalFormSection` or the block of rows under the example's boxed title and author. In a column
  every field takes the column's width, and a segmented button stops at `MinimalLayout.controlMax`.
- **Which choice control.** One of two to four short words, all in view: `MinimalSegmentedButton` (one short word a
  segment). One of a few longer options, or options with a line of help: `MinimalRadioGroup`, or a
  `MinimalSelectionGroup` of `MinimalChoiceRow`s (a row each, the check at the chosen one's end). One of a long
  list: `MinimalSelect` in a form of rows, `MinimalCombobox(requireSelection: true)` among boxed fields. On or off: `MinimalSwitch` for a
  setting that applies at once, `MinimalCheckbox` for one saved with the form. Any number of a few: a
  `MinimalToggleGroup(multiSelectionEnabled: true)` in a toolbar, `MinimalChip`s in a `MinimalChipRow` over content.
  One view of a list: `MinimalFilter`s in a `MinimalFilterBar`. Each announces as ui_core's `RawSegmentedButton`
  does: one choice as a radio group, many as toggle buttons.
- **Dates.** A date field shows its hint until it has a day, then the day as the app's language writes one in a field
  ("Nov 9, 2026" in English, "9 Nov 2026" in British English: `RawWidgetsLocalizations.formatMediumDate`).
  An unset picker opens with no day chosen (today marked as today) and stays unset until a day is picked.
  `MinimalFormat` writes a page's own days, times and amounts in the reader's language from the context it
  prints in: `MinimalFormat.date(context, day)` keeps Minimal's day-first shape ("9 Nov 2026"; Arabic's
  ٩ نوفمبر ٢٠٢٦), and `MinimalFormat.money(context, cents, symbol: '€')` takes the app's currency.
- **Dialogs and toasts.** `showMinimalDialog` completes with the answer the dialog pops with: a `MinimalDialog` with a
  confirm and a cancel pops true or false, and null when dismissed. A destructive one draws its confirm in the danger
  colour and focuses the safe action first. `isAlert: true` makes a question a screen reader hears as an alert, which
  a tap outside leaves standing. `showMinimalSnackBar` raises a toast; while a screen reader is on, a toast stays up
  until dismissed, as ui_core's do.
- **Labels.** A control's `label` is drawn (a button's words, a switch's title, a field's `labelText`); a control that
  draws no words (an icon button, a checkbox alone, a progress indicator) is named by its `semanticLabel`. A control
  with no label of its own (a segmented button, a radio group) takes one from `MinimalFormField(labelText:, group:
  true)` and is heard once, by that label: leave the control's own `semanticLabel` null there, or it is read twice. A
  field in error turns its edge to the danger colour, focused or not. `dart fix --apply` moves code written for 0.7
  to these names.
- **Keyboard and focus.** Tab moves between controls; the arrow keys choose tabs, step through a chart's values and
  move in menus; Enter acts; Escape closes menus, dialogs and sheets and gives focus back to the control that opened
  them. On Android, Back closes an open menu, dialog or sheet before it leaves the page.
- **Touch and motion.** Every control reaches ui_core's tap floor (`RawTapTargets.of(context).floorOn()`): 40 × 40 for
  a finger, 24 × 24 for a pointer. Controls follow the platform's reduce-motion setting.
- **Text size.** Tags, glyphs and monograms grow with the text, up to the host's cap of 200%.
- **Languages and right to left.** Controls follow the reading direction. Give `MinimalApp`
  `localizationsDelegates: [MinimalLocalizations.delegate]` and `supportedLocales:
  RawWidgetsLocalizations.supportedLocales`: it adds ui_core's words (Cancel, Search, the calendars' months and days,
  the time pickers) in 30 languages and the reading direction of the app's language, Minimal gives a text field's
  menu its words, and Minimal's own (status names, composer actions) are English, so no `flutter_localizations` is
  needed. Under MaterialApp, add `RawWidgetsLocalizations.delegate` to the list. For Minimal's words in another language,
  extend `MinimalLocalizationsEn` and register `MinimalLocalizations.delegateOf(yourWords)` in its place. Calendars
  take the local first day of the week; time pickers take `use24HourFormat`; format figures and money before handing
  them to the parts. Geist carries Latin; other scripts use Flutter's font fallback.
- **The host library.** `package:minimal_ui/minimal_host.dart` is for a tool that shows Minimal's screens in a frame
  of its own (a preview, a design tool); an app doesn't need it. It keeps to the package's version, as the main
  library does.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. minimal_ui depends on ui_core
^1.0.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Geist and Geist Mono use the SIL Open Font License 1.1. Lucide icons use
the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
