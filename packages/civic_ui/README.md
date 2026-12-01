# civic_ui

Civic is a design system for Flutter in the manner of public services: one thing per page, large type, a heavy yellow
focus, errors said in words and answers checked before they are sent, across a full kit of navigation, questions,
lists, messages and charts, by day and by night, in Civic's blue or the app's own colour.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/desktop_light.webp" width="72.7%" alt="Civic on a 1024 × 768 desktop by day: side navigation, the book list with each status tag at the end of its row, beside the open book's form in large type.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/phone_light.webp" width="25.2%" alt="Civic on a 375 × 812 phone by day: the book list in large type, each status tag under its title, above the bar of destinations.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Civic on a 1024 × 768 desktop by night: the same list and form on a dark page, the fields' edges in light ink.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/phone_dark.webp" width="25.2%" alt="Civic on a 375 × 812 phone by night: the book list and the bar of destinations on a dark page.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=civic) · [API
reference](https://pub.dev/documentation/civic_ui/latest/)

## Install

```sh
flutter pub add civic_ui
```

## A first app

```dart
import 'package:civic_ui/civic_ui.dart';

void main() => runApp(
  const CivicApp(
    home: CivicScreen(
      topBar: CivicTopBar(title: Text('Books')),
      body: CivicListGroup(children: [CivicListRow(title: Text('Stoner'))]),
    ),
  ),
);
```

`CivicApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `CivicApp.router` for a router, `locale`, `builder`
and the rest, as `CupertinoApp` does) and Civic's own: `theme`, `darkTheme`, `palette` and `brightness` (null
follows the device). A new project on Flutter 3.50 starts on `MaterialApp` with material_ui in its pubspec: swap
`MaterialApp` for `CivicApp`, drop the material_ui import, and remove the dependency if nothing else uses it.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers on save and takes
a date, a dialog answered, and settings with Civic's palette and two of the app's own. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) shows a sample public service built from Civic's parts, then every part.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `CivicApp`, `CivicHost`, `CivicAppShell` (`.branches`), `CivicScreen`, `CivicTopBar`, `CivicPageHeading`, `CivicNavigationBar`, `CivicSideNavigation`, `CivicScaffold`, `CivicPageBody`, `CivicPageRoute`, `CivicTabBar`, `CivicBreadcrumbs`, `CivicBackLink`, `CivicPagination`, `CivicStepIndicator`, `CivicPageDots`, `CivicSectionHeader`, `CivicSplitView`, `showCivicCommandPalette` |
| Forms | `CivicButton` (`.secondary`), `CivicIconButton`, `CivicButtonGroup`, `CivicSplitButton`, `CivicLink`, `CivicActionBar`, `CivicTextField`, `CivicTextArea`, `CivicNumberField`, `CivicPasswordField`, `CivicSearchField`, `CivicCodeField`, `CivicAmount`, `CivicSelect`, `CivicCombobox`, `CivicMultiSelect`, `CivicRadioGroup`, `CivicCheckbox`, `CivicSwitch`, `CivicSegmentedControl`, `CivicToggleGroup`, `CivicSlider`, `CivicRangeSlider`, `CivicRating`, `CivicColorPicker`, `CivicFileUpload`, `CivicFieldset`, `CivicDatePicker`, `CivicDateRangePicker`, `CivicDateInput`, `CivicTimeInput`, `CivicCalendar`, `CivicWheelPicker` |
| Lists and data | `CivicListGroup`, `CivicListRow`, `CivicSwipeActions`, `CivicReorderableList`, `CivicSummaryList`, `CivicSummaryCard`, `CivicTable`, `CivicTree`, `CivicTimeline`, `CivicKeyFigure`, `CivicCard`, `CivicGrid`, `CivicAccordion`, `CivicDetails`, `CivicSectionBreak`, `CivicScrollArea`, `CivicCarousel`, `CivicImage`, `CivicChip`, `CivicAvatar`, `CivicKbd`, `CivicPullToRefresh` |
| Overlays | `CivicDialog`, `showCivicDialog`, `showCivicBottomSheet`, `showCivicSideSheet`, `showCivicActionSheet`, `CivicMenu`, `CivicPopover`, `CivicTooltip` |
| Feedback | `CivicErrorSummary`, `CivicNotificationBanner`, `CivicConfirmationPanel`, `CivicInset`, `CivicWarning`, `CivicToast`, `CivicEmptyState`, `CivicTag`, `CivicBadge`, `CivicMeter`, `CivicProgressBar`, `CivicSpinner`, `CivicSkeleton` |
| Charts | `CivicBarChart`, `CivicLineChart`, `CivicAreaChart`, `CivicPieChart`, `CivicSparkline` |

## Colour

Civic ships one palette, its own, by day and by night: a deep public-service blue for action on white cards over a
cool blue-grey ground (`CivicThemeData.light()` and `.dark()`). `CivicApp` and `CivicHost` take it when given no
theme or palette.

- **Your service's colour.** `CivicThemeData.from(action:, brightness:)` builds Civic round your action colour
  (buttons, links, marks), with `danger:`, `success:` and `focus:` for the colours that carry a meaning. Each is
  drawn as given; a button's words take white or Civic's ink, whichever reads better on its face.
- **A palette menu.** `CivicThemeData.defaultPalette` is Civic's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`). List it with the app's own, with `CivicPaletteSwatch(palette)` (a
  disc of its action colour ringed in the field edge's colour, an icon's size) in a `CivicRadio`'s `leading`, as the
  example's settings do, and hand the chosen one to `CivicApp(palette:)`: `CivicThemeData.fromPalette` gives
  Civic's own for the default and builds Civic round an own palette's first swatch.

Keep an action colour clear of the green of a success, the red of an error and the focus's yellow: Civic's words,
errors, successes and focus stay the same in every palette.

```dart
final app = CivicApp(
  theme: CivicThemeData.from(
    action: const Color(0xFF00586A),
    brightness: Brightness.light,
  ),
  darkTheme: CivicThemeData.from(
    action: const Color(0xFF66C8DA),
    brightness: Brightness.dark,
  ),
  home: const CivicScreen(body: Text('Permits')),
);
```

**Checking it.** Pump a page in your palette, by day and by night, and run ui_core_test's checks over it:
`meetsGuideline(contrastFloorGuideline)` for every word and icon against what it sits on, and `DesignToneCheck` for
status tones that stand apart. civic_ui's own suite runs them over Civic's palette and five more built this way,
which the [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/) gives as code to copy
(harbour, indigo, heather, plum and slate).

## Make it yours

- **Light and dark.** `CivicApp(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it. A change of brightness or palette blends over 200 ms.
- **Density.** `CivicThemeData.density` (a ui_core `RawDensity`): each step of its vertical takes 4 from (or adds 4
  to) a control's 48 and a radio's or a checkbox's 40, each step of its horizontal 2 from a button's, a tab's and a
  chip's padding at either side. Civic's own is `RawDensity.standard`; `RawDensity.compact` tightens it. The tap
  targets stand as they are. `controlHeight` sets a control's height outright (a button, a field, a select, a
  segment; Civic's 48), over density's step. `measure` sets the longest line of a page's words and fields (Civic's 640).
- **Corners.** `CivicThemeData.shapeScheme` sets the corner steps, each drawn as given: start from
  `CivicThemeData.defaultShapeScheme`, Civic's own (2, 4, 8, 12 and 16). A bar and a badge take extra small; a
  button, a tag, a tooltip and a menu small; a card, a dialog and a sheet medium. Civic's own fields, selects, rows,
  table cells and notices are square: a part's style's `shape` rounds any of them, and its `corners` (`RawCorners`,
  start and end mirrored right to left) sets one part's corners by step.
- **The look's signature.** On `CivicThemeData`: `edge` (`CivicEdge`: how deep a button's solid edge stands, in
  which colour and whether a press sinks onto it; `CivicEdge.flat` for none), `fieldSide` (a field's edge, Civic's
  2 wide: its width draws every field's, select's and date well's edge), `noticeRule` (the rule a hint, a warning, an inset and a field in error stand on, Civic's 4),
  `underline` (`CivicUnderline`: a link's line at rest and under a pointer, its style, and whether it shows always
  or under a pointer alone), `tabForm` (`CivicTabForm.underlined` or `.boxed`) and `tagForm`
  (`CivicTagForm.tinted` or `.solid`). The focus plate over its ink bar is Civic's in every theme, in `focus:`'s
  colour.
- **Typeface.** Civic sets everything in Atkinson Hyperlegible Next (`CivicTextTheme.atkinson`).
  `CivicThemeData.from(typeface:)` takes your own with its cap height (`RawTypeface(family: 'Mine', capHeight: .7)`,
  or `RawTypeface.fromAsset` reads it from the file), so a label still centres by its capitals, and
  `fontFamilyFallback` serves a script it lacks. `mapText` changes the type of a theme:
  `text.withHeadings(CivicTextTheme.fraunces, weight: FontWeight.w600)` sets the headings in a serif,
  `text.apply(fontSizeFactor: 1.2)` scales every size.
- **Glyphs, tap floors, motion, your own tokens.** `CivicThemeData.glyphs` draws the close key, the chevrons, checks,
  sort marks and the tones' marks by role (`RawGlyphs({RawGlyph.close: (context) => ...})` over
  `CivicGlyphs.roles`, Lucide's); `tapTargets` sets the least tap area for a finger and a pointer; `motion:
  CivicMotion.none` (or an app's `RawMotionScope`) cuts every move; `extensions` carries your own
  `RawThemeExtension`s, lerped with the theme.
- **Checks and radios.** `checkboxStyle` and `radioStyle` on the theme (or a part's `style:`): `fixedSize`
  sets the box (Civic's 40), `shape` or `corners` its outline; a radio stays round unless it is given a shape. The
  mark inside scales with the box, and the tap target stays at least the tap floor: a box of 24 keeps a target of 40.
- **One part, or one subtree.** Every part takes a `CivicStyle`, each property resolved per `WidgetState`: fill,
  foreground, edge or side, shape, corners or border radius, padding, minimum size, text style, icon size and colour,
  mouse cursor, the edge's depth, shadows and the tap target, and fixed, minimum and maximum sizes, wherever the part
  draws one: a part's `style` doc names what it reads and what doesn't apply to it. `tapTargetSize` raises a part's
  tap area and never takes it under the floor; a notification banner, an error summary and a confirmation panel take
  a `shape` too (square by default). What stands in a frame keeps the frame's corners, concentric (each its frame's radius
  less what it stands inside of): a group's rows, a segmented control's segments, a split button's halves, a field's
  joined cells and its search button, a menu's rows. Only a shape on the part's own `style:` gives it its own. A part's `style:` wins over its slot in the theme (`primaryButtonStyle`,
  `textFieldStyle`, `cardStyle`, `topBarStyle`... through `copyWith`). `CivicButton.styleFrom(fill: ...)` builds one from plain values, `CivicStyle.from(fill:
  ...)` its state tones from one colour. Colours are drawn as given. `CivicTheme(data: CivicThemeData.dark())`
  restyles one subtree and `AnimatedCivicTheme` eases between themes. `CivicFace` (a button's face on its solid
  edge) and `CivicWell` (a field's box) let a part of your own wear the look, focus included.

  One app style through the theme, on every part at once:

  ```dart
  final theme = CivicThemeData.light().copyWith(
    controlHeight: 40,
    checkboxStyle: CivicStyle.from(fixedSize: const Size.square(28)),
    radioStyle: CivicStyle.from(fixedSize: const Size.square(28)),
    textFieldStyle: CivicStyle.from(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    secondaryButtonStyle: CivicStyle.from(
      side: const BorderSide(color: Color(0xFF0B0C0C), width: 2),
    ),
  );
  ```

  And one part, through its own `style:`:

  ```dart
  CivicCheckbox(
    value: true,
    onChanged: (_) {},
    labelText: 'Email me updates',
    style: CivicStyle.from(fixedSize: const Size.square(24)),
  )
  ```

- **Your own content.** Titles, labels, captions, messages and a tab's label are widgets: a `Text` takes Civic's type
  and a screen reader hears its words, any other widget is laid out as given. A field takes `label:`, `hint:`,
  `helper:` and `error:` as widgets beside its words. Item classes (menu items, options, segments, crumbs,
  destinations, actions) take a `labelWidget` beside their words.
- **Presets.** Five from the example, each a style with no colours of its own over a theme in any palette, and its
  own colours by day and by night. `archive(CivicThemeData.fromPalette(archiveColours, Brightness.dark))` is
  Archive in its own night colours; `archive(CivicThemeData.fromPalette(CivicThemeData.defaultPalette,
  Brightness.light))` dresses Civic's own colours in its style. Give one to `CivicApp(theme:, darkTheme:)`:

  **Quayside.** A harbour town, led by its sea-green colours and soft shapes: rounded checks, round fields and buttons, a soft edge and lighter headings.

  ```dart
  const quaysideColours = RawNamedPalette(
    id: 'quayside',
    label: 'Quayside',
    swatches: [Color(0xFF005F69)],
    darkSwatches: [Color(0xFF6FD3DC)],
  );

  // A check's box with its corners rounded; a radio stays round.
  final quaysideCheck = CivicStyle.from(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
  );

  // A field's, a select's and a button's face: as round as Civic's laws allow.
  final quaysideRound = CivicStyle.from(
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  );

  CivicThemeData quayside(CivicThemeData base) => base
      .mapText(
        (text) => text.withHeadings(
          CivicTextTheme.atkinson,
          weight: FontWeight.w400,
          height: 1.3,
        ),
      )
      .copyWith(
        shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
          corners: const RawCornerScale(
            extraSmall: 3,
            small: 6,
            medium: 12,
            large: 16,
            extraLarge: 20,
          ),
        ),
        checkboxStyle: quaysideCheck,
        textFieldStyle: quaysideRound,
        selectStyle: quaysideRound,
        primaryButtonStyle: quaysideRound,
        secondaryButtonStyle: quaysideRound,
        startButtonStyle: quaysideRound,
        destructiveButtonStyle: quaysideRound,
        // By day the band in the town's own colour, not a deep shade of it; by
        // night Civic's deep band, which never outshines the page.
        topBarStyle: base.isDark
            ? null
            : CivicStyle.from(fill: base.action, foreground: base.onAction),
        edge: const CivicEdge(depth: 2),
        underline: const CivicUnderline(
          thickness: 1.6,
          style: TextDecorationStyle.dotted,
        ),
        measure: 720,
      );
  ```

  **Archive.** A records office: serif headings, square corners throughout, 32-point checks and radios, hairline cards, a shallow edge and a thin link line.

  ```dart
  const archiveColours = RawNamedPalette(
    id: 'archive',
    label: 'Archive',
    swatches: [
      Color(0xFF6B3A1F),
      Color(0xFFF1EADF),
      Color(0xFFFFFBF4),
      Color(0xFF2B1D12),
    ],
    darkSwatches: [
      Color(0xFFE6B98C),
      Color(0xFF15110D),
      Color(0xFF1F1913),
      Color(0xFFEDE4D6),
    ],
  );

  // A check's or a radio's box: 32 points; the radio stays round, so it reads as one.
  final archiveBox = CivicStyle.from(fixedSize: const Size.square(32));

  CivicThemeData archive(CivicThemeData base) => base
      .mapText(
        (text) => text.withHeadings(
          CivicTextTheme.fraunces,
          weight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      )
      .copyWith(
        shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
          corners: const RawCornerScale(
            extraSmall: 0,
            small: 0,
            medium: 0,
            large: 0,
            extraLarge: 0,
          ),
        ),
        checkboxStyle: archiveBox,
        radioStyle: archiveBox,
        // A card on the page's own ground, drawn in a hairline.
        cardStyle: CivicStyle.from(
          fill: const Color(0x00000000),
          side: BorderSide(color: base.rule),
        ),
        edge: const CivicEdge(depth: 2),
        underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
        noticeRule: 6,
      );
  ```

  **Transit.** Wayfinding signs: bold, tightly set words on a dark sign band, 36-point checks, the deepest button edge, boxed tabs and solid tags.

  ```dart
  const transitColours = RawNamedPalette(
    id: 'transit',
    label: 'Transit',
    swatches: [Color(0xFF0B3D91)],
    darkSwatches: [Color(0xFF8DB6FF)],
  );

  // A check's or a radio's box: 36 points.
  final transitBox = CivicStyle.from(fixedSize: const Size.square(36));

  CivicTextTheme transitSigns(CivicTextTheme text) {
    final tight = text
        .apply(letterSpacing: -0.3)
        .withHeadings(CivicTextTheme.atkinson, letterSpacing: -0.8, height: 1.05);
    return tight.copyWith(
      caption: tight.caption.copyWith(fontWeight: FontWeight.w700),
      bodySmall: tight.bodySmall.copyWith(fontWeight: FontWeight.w700),
    );
  }

  CivicThemeData transit(CivicThemeData base) => base
      .mapText(transitSigns)
      .copyWith(
        shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
          corners: const RawCornerScale(
            extraSmall: 2,
            small: 3,
            medium: 4,
            large: 8,
            extraLarge: 12,
          ),
        ),
        checkboxStyle: transitBox,
        radioStyle: transitBox,
        // A sign band: the words' ink for the ground, the page's colour for the
        // words, by day; by night Civic's own deep band.
        topBarStyle: base.isDark
            ? null
            : CivicStyle.from(
                fill: base.textPrimary,
                foreground: base.background,
              ),
        edge: const CivicEdge(depth: 6, sinks: false),
        tabForm: CivicTabForm.boxed,
        tagForm: CivicTagForm.solid,
        underline: const CivicUnderline(thickness: 2, hoverThickness: 3),
        motion: CivicMotion.none,
      );
  ```

  **Portal.** An account portal for repeat visits: compact 40-point controls, small checks and radios, hairline cards and a light header.

  ```dart
  const portalColours = RawNamedPalette(
    id: 'portal',
    label: 'Portal',
    swatches: [Color(0xFF2A5DB0), Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
    darkSwatches: [Color(0xFF9DBDF5), Color(0xFF111519), Color(0xFF111519)],
  );

  // A check's or a radio's box: 24 points, its target still the tap floor.
  final portalBox = CivicStyle.from(fixedSize: const Size.square(24));

  CivicThemeData portal(CivicThemeData base) => base
      .mapText((text) => text.apply(fontSizeFactor: 0.9))
      .copyWith(
        shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
          corners: const RawCornerScale(
            extraSmall: 3,
            small: 6,
            medium: 12,
            large: 16,
            extraLarge: 20,
          ),
        ),
        density: RawDensity.compact,
        controlHeight: 40,
        checkboxStyle: portalBox,
        radioStyle: portalBox,
        // Cards stand on the page in a hairline, not a fill of their own.
        cardStyle: CivicStyle.from(side: BorderSide(color: base.rule)),
        // A light header: the page's colour, the words' ink, a thin rule.
        topBarStyle: CivicStyle.from(
          fill: base.background,
          foreground: base.textPrimary,
          side: BorderSide(color: base.rule),
        ),
        edge: const CivicEdge(depth: 2),
        underline: const CivicUnderline(thickness: 1, hoverThickness: 2),
        measure: 600,
      );
  ```

  **Kiosk.** A touch screen in a public hall: big words, 56-point controls, 48-point checks and radios, heavy field edges and 48-point targets.

  ```dart
  const kioskColours = RawNamedPalette(
    id: 'kiosk',
    label: 'Kiosk',
    swatches: [Color(0xFF3B1F8F)],
    darkSwatches: [Color(0xFFB7A6FF)],
  );

  // A check's or a radio's box: 48 points.
  final kioskBox = CivicStyle.from(fixedSize: const Size.square(48));

  CivicThemeData kiosk(CivicThemeData base) => base
      .mapText((text) => text.apply(fontSizeFactor: 1.2))
      .copyWith(
        shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
          corners: const RawCornerScale(
            extraSmall: 2,
            small: 6,
            medium: 10,
            large: 14,
            extraLarge: 18,
          ),
        ),
        density: const RawDensity(horizontal: 2, vertical: 2),
        controlHeight: 56,
        checkboxStyle: kioskBox,
        radioStyle: kioskBox,
        tapTargets: const RawTapTargets(
          touch: Size.square(48),
          pointer: Size.square(48),
        ),
        fieldSide: BorderSide(
          color: base.fieldSide?.color ?? base.textPrimary,
          width: 3,
        ),
        edge: const CivicEdge(depth: 6),
        underline: const CivicUnderline(thickness: 2, hoverThickness: 4),
        noticeRule: 8,
        measure: 880,
      );
  ```
- **Pages.** Every route `CivicApp` builds takes Civic's page change (`CivicPageRoute`, for `Navigator.push` too);
  under another app widget, `CivicHost` gives its pushed routes the same.

## Good to know

- **Imports.** `package:civic_ui/civic_ui.dart` holds every part and re-exports Flutter's widgets and ui_core
  (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so a page of Civic's parts needs no other import.
  material_ui and cupertino_ui come with it as dependencies (a field is Flutter's Material text field underneath),
  not re-exported. Civic's glyphs are Lucide's: for icons of your own (a destination's, say) add lucide_icons_flutter
  and pass `Icon(LucideIcons.…)`; every part that shows an icon takes a widget, so an image or a mark of the app's
  own goes there too.
- **The app and the host.** `CivicApp` is the one mount: `CivicHost` (the theme for the brightness in force, the
  palette, the page's ground and words, the toaster `CivicToast.show` needs), Civic's page change, Civic's square
  scroll bar on a desktop (`CivicScrollBehavior`), ui_core's words and the Material and Cupertino words a text
  field's menu needs. An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `CivicHost` in its
  `builder`, above the navigator, and gets the same Civic. Call `await civicLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Civic's faces (Atkinson
  Hyperlegible Next and Mono, and Noto Sans Arabic).
- **The shell.** `CivicAppShell` puts its destinations (`CivicNavigationDestination`s, each an `icon` widget and a
  `label`) along a phone's foot, in a rail from 600 wide
  and in a side navigation from 1024, with the app's `brand`; pass the current one in `selectedIndex` and change it in
  `onDestinationSelected` (set it to move to another destination after a save). `CivicAppShell.branches` keeps each
  destination's pages: a pushed page stands beside the rail or the side navigation while a phone's bar steps away,
  back pops it, and choosing the destination again returns to its first page. F6 moves focus between the navigation
  and the page.
- **Pages and rows.** A pushed page's `CivicTopBar.autoLeading` is its way back (from 1024 wide it hangs in the
  gutter, so the title keeps the column's line). The bar names the page's place ("Book"); `CivicPageHeading` says what
  the page is, heard as its heading. A `CivicListGroup` holds `CivicListRow`s, each pushing its own page; `selected:
  true` marks the row whose book is open beside the list. On a phone a row's tag stands on a line of its own under its
  title, so a long title never squeezes it; from 600 wide it stands at the row's end.
- **Row actions.** `CivicSwipeActions` holds a row's actions behind it and in a menu named by `menuLabel`, so a
  pointer and a screen reader reach them too. A pointer also drags the row open as a finger swipes it, but nothing on
  screen says it slides, so on a desktop the menu is the visible way to the same commands. Confirm a delete in a
  dialog.
- **Forms.** Civic's fields are not `FormField`s, and no `Form` reaches them: the page holds the answers and checks
  them on save, as a public service does, never as the reader types, so there is no `autovalidateMode`.
  `CivicTextField` and `CivicTextArea` keep their words in a `controller`; `CivicDatePicker`, `CivicSelect`,
  `CivicRadioGroup` (`groupValue`), `CivicCheckbox`, `CivicSwitch` and `CivicSegmentedControl` take `value` and
  `onChanged`; each takes an `errorText`. Say each problem twice: in a `CivicErrorSummary` at the top of the form,
  which takes the focus and scrolls into view each save, each line moving the focus to its field, and at the field. A
  destination keeps its first page, so clear the form after a save: clear the controllers and set the other answers
  back. Fields take their column's width; put `CivicSpacing.s24` between them and `s32` before the action. Use a
  checkbox for an answer sent later and a switch for a setting that applies at once; radios on a form, a segmented
  control in settings.
- **Dates.** A `CivicDatePicker` shows a day in the order of the app's locale (11/14/2026 under a default
  `CivicApp`, which is American English), and `CivicFormat.dateOf` writes it in the same order with its month in
  words ("November 14, 2026"). For day-first English give the app `locale: Locale('en', 'GB')` and list it in
  `supportedLocales`: 14/11/2026 and "14 November 2026". `CivicDatePicker.exampleOf(context, day)` writes an example
  for the field's help.
- **Dialogs and toasts.** `showCivicDialog` returns what the dialog is popped with, null when dismissed. A
  `CivicButton(isDestructiveAction: true)` names the loss ("Delete book") beside a `CivicButton.secondary` that keeps
  it. `CivicToast.show` says what happened.
- **Keyboard and focus.** The focus is yellow over a dark ink bar, by day and by night. The arrow keys choose a tab;
  typing in a combobox filters its options and Enter chooses one; a dialog keeps focus inside and gives it back.
- **Touch and motion.** Targets are at least 40 for a finger and 24 for a pointer (ui_core's floors). Civic's moves
  are critically damped, so nothing bounces; under Reduce Motion a colour change is a short fade and a dialog is up
  within 150 ms.
- **Text size.** Every part works at 200% text, right to left, with a screen reader and with the keyboard alone.
- **Languages and right to left.** Give `CivicApp` `supportedLocales: RawWidgetsLocalizations.supportedLocales`:
  it brings Civic's own words (Back, Close) and its dates' order, month words and digits in ui_core's 30 languages,
  the direction of each, and the words a field's menu reads, so no `flutter_localizations` is needed. The words of your service (Continue, There is a problem) are
  yours to give. A page in Arabic reads right to left in Noto Sans Arabic; for another script, load a face and name it
  in `CivicThemeData.from(fontFamilyFallback:)`.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. civic_ui depends on ui_core
^1.0.1 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Atkinson Hyperlegible Next and Mono (Braille Institute of America) and Noto
Sans Arabic (the Noto Project Authors) use the SIL Open Font License 1.1. Lucide icons use the ISC license (with
Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`. The patterns of
public-service design Civic follows are widely shared; no code, tokens or assets of any design system were taken.
