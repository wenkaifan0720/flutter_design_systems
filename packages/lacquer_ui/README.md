# lacquer_ui

Lacquer is a Flutter widget library in Art Deco lacquer: black and red lacquer, eggshell and shagreen, strung with
brass. Brass is the only line. Cards and dialogs step twice at each corner and are strung twice in brass, and their
ornament lives in that border: ribbed stringing by default (or a chevron fret rail, perle et bâton, or the two strings
alone), the same pattern in the band under the app bar. Speed lines follow a section's title; the chosen tab and the
current place stand on a lacquer plaque. Buttons, chips and fields stay square, each with a brass trim on or just
inside its rim. Keyboard focus is inlaid: slim brass lines inside the part, never a ring, nothing behind words. Six
lacquers, each by night and by day, and one setting, `LacquerOrnament`, for how much of the ornament an app wears.

**[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/)** · [API reference](https://pub.dev/documentation/lacquer_ui/latest/) · [All the looks](https://wenkaifan0720.github.io/flutter_design_systems/docs/)

## Install

```sh
flutter pub add lacquer_ui
```

Your app's `MaterialApp` comes from `material_ui`, Flutter's Material as a package (from Flutter 3.50 it leaves the
SDK): `flutter pub add material_ui`. A `CupertinoApp` or a plain `WidgetsApp` works as well. `lacquer_ui`
re-exports ui_core, so `RawWidgetsLocalizations` and the `Raw*` parts come with it. Lacquer's parts draw their
glyphs from Lucide; add `lucide_icons_flutter` for your own icons.

A whole app: Lacquer's faces loaded, `LacquerHost` over the app, one page and one primary button.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lacquerLoadFonts();
  runApp(
    MaterialApp(
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: lacquerPageTransitions,
        ),
      ),
      builder: (context, child) => LacquerHost(child: child!),
      home: LacquerScreen(
        topBar: const LacquerAppBar(title: 'Library'),
        body: LacquerButton.primary(
          onPressed: () {},
          child: const Text('Add a book'),
        ),
      ),
    ),
  );
}
```

## Mount LacquerHost

`LacquerHost` is the one mount. Put it in your app's `builder:`, above the navigator, so every page, dialog and sheet
stands inside it. It gives the theme for the brightness in force (night or day, as the device is, or `brightness:`),
moves between them on a calm spring, and holds the layer toasts show in (`showLacquerToast` needs it). Choose a
lacquer with `palette:` (one of `LacquerThemeData.palettes`), pass your own `theme:` and `darkTheme:`, or set the
ornament with `ornament:`.

## The parts

Every part answers its keys, pointer and screen reader, at a 44 px control height and a 40 px touch floor.

- Actions: `LacquerButton` (lacquer strung with brass), `LacquerButton.primary` (polished brass by night, the
  palette's lacquer by day), `LacquerButton.text`, `LacquerIconButton`, `LacquerButtonGroup`,
  `LacquerToggleGroup`, `LacquerSplitButton`, `LacquerLink`, `LacquerKbd`.
- Fields: `LacquerTextField`, `LacquerTextArea`, `LacquerSearchField`, `LacquerPasswordField`,
  `LacquerInputGroup`, `LacquerOtpField`, `LacquerNumberField`, `LacquerSelect`, `LacquerCombobox`,
  `LacquerTagInput`, `LacquerFileDrop`, and `LacquerField` for a label, help and error round any control.
- Choices: `LacquerCheckbox`, `LacquerRadioGroup`, `LacquerSwitch` (and their list tiles), `LacquerChip`,
  `LacquerSegmentedButton`, `LacquerSlider`, `LacquerRangeSlider`, `LacquerRating`.
- Dates and pickers: `LacquerDatePicker`, `LacquerDateRangePicker`, `LacquerTimeField`, `LacquerCalendar`,
  `LacquerWheelPicker`, `LacquerTimePicker`, `LacquerColorPicker`. A date field writes the day in the app's locale
  ("Nov 23, 2026" in English).
- Navigation: `LacquerAppBar`, `LacquerScaffold` (the places at a phone's foot, a rail from 600, a side column from
  1024), `LacquerNavigationBar`, `LacquerNavigationRail`, `LacquerNavigationDrawer`, `LacquerTabBar`,
  `LacquerBreadcrumb`, `LacquerPagination`, `LacquerStepProgress`, `LacquerPageDots`, `LacquerMenuBar`,
  `LacquerCommandPalette`, `LacquerScreen`.
- Containers: `LacquerCard`, `LacquerListTile`, `LacquerListGroup`, `LacquerSectionHeader`,
  `LacquerDisclosure`, `LacquerTable`, `LacquerDataTable` (sort, select, pages), `LacquerDivider`,
  `LacquerScrollArea`, `LacquerSplitView`, `LacquerCarousel`, `LacquerReorderableList`, `LacquerSwipeRow`,
  `LacquerPullToRefresh`, `LacquerTree`, `LacquerTimeline`, `LacquerAvatar`, `LacquerAvatarGroup`,
  `LacquerBadge`, `LacquerTag`, `LacquerMedia`, `LacquerDescriptionList`.
- Overlays: `showLacquerDialog` and `LacquerDialog`; `showLacquerBottomSheet`, a sheet standing on the scaffold's
  bar of places on a phone (a screen's footer it covers) and the dialog on a desk (from 1024); `showLacquerSideSheet`; `showLacquerActionSheet`;
  `LacquerPopover`, `LacquerHoverCard`, `LacquerTooltip`, `LacquerMenu`, `LacquerContextMenu`;
  `showLacquerToast`; `LacquerBanner`.
- Feedback: `LacquerProgressBar`, `LacquerSpinner`, `LacquerSkeleton`, `LacquerStatusView` (empty, loading,
  error, success), `LacquerMeter`.
- Charts: `LacquerLineChart`, `LacquerAreaChart`, `LacquerBarChart`, `LacquerPieChart`, `LacquerSparkline`;
  hover, a finger or the arrow keys pick a point, and a screen reader hears the data.
- Ornament: `LacquerFrameBand`, `LacquerFan`, `LacquerSpeedLines`, `LacquerZigzagBand`, `LacquerEggshellBand`,
  `LacquerLozenge`, `LacquerSeal`, `LacquerDecoBorder`.

Lacquer answers every component the looks share but the floating action button: a screen's one main action stays on
the page, as the primary button or in the app bar. `LacquerInventory.registry`
(`package:lacquer_ui/lacquer_parts.dart`) lists them all, each with a live specimen.

## Lacquers and colours

`LacquerThemeData.presets` names the six, each by night and by day: Laque noire (`noire`, the default), Laque rouge
(`rouge`), Coquille (`coquille`), Galuchat (`galuchat`), Macassar (`macassar`) and Lapis (`lapis`).
`LacquerThemeData.preset(id, brightness)` dresses one; `LacquerThemeData.from(brightness:, metal:, base:)` builds
one from a brand's metal and a lacquer. A page reads its colours from `context.lacquerTheme.colors`. Words read 4.5:1
and marks 3:1 in all twelve.

## Tuning the effects

`LacquerThemeData.ornament` sets how much of the look's ornament an app wears, one knob per decorative layer. Three
presets cover most apps:

- `LacquerOrnament.full` (the default) is the look as drawn: ribbed stringing on cards, dialogs, sheets and the band,
  restrained trim on the small parts, speed lines after a section's title, a press that polishes toward brass, and the
  switch in grained ebony and shagreen.
- `LacquerOrnament.quiet` keeps the identity with the loud layers off: the frame's two strings alone, the restrained
  trim and the section rules kept, half the polish, the switch's materials flat.
- `LacquerOrnament.plain` is the identity alone, for an app that wants only Lacquer's controls: the two strings, no
  trim, no section rules, a press that shades without polishing, flat materials.

```dart
// The look as drawn (the same as giving no ornament).
LacquerThemeData.preset('noire', Brightness.dark, ornament: LacquerOrnament.full);

// The loud layers off.
LacquerThemeData.preset('noire', Brightness.dark, ornament: LacquerOrnament.quiet);

// Only the identity.
LacquerThemeData.preset('noire', Brightness.dark, ornament: LacquerOrnament.plain);

// One layer at a time: the pearl frame, rich trim, half the polish.
LacquerThemeData.preset('lapis', Brightness.light).copyWith(
  ornament: LacquerOrnament.full.copyWith(
    frame: LacquerFrame.pearl,
    trim: LacquerTrim.rich,
    polish: 0.5,
  ),
);
```

| Knob | Values | Layer |
| --- | --- | --- |
| `frame` | `ribbed` (default), `chevron`, `pearl`, `plain` | the pattern between a card's, dialog's, sheet's and the band's two strings |
| `trim` | `restrained` (default), `rich`, `none` | the brass hardware on a small part's rim (pins, équerres, ticks, a filet) |
| `sectionRules` | `true` (default), `false` | the speed lines after a section's title |
| `polish` | `1` (default) to `0` | how far a press polishes toward brass; at 0 a press still shades and shows |
| `grain` | `true` (default), `false` | the switch's ebony grain and its shagreen's dots |

The identity is not a knob: the brass line (every rim and both strings), the lacquer fill, the turned hardware (the
switch's knob, the slider's knob, the radio's well) and keyboard focus as inlaid end lines stay in every setting, and
every setting keeps the laws: words 4.5:1 and marks 3:1 in all six lacquers, the touch floor, nothing behind words,
focus inside the material, RTL mirrored. `LacquerOrnament` animates with the theme (`AnimatedLacquerTheme`): the polish
moves, the other layers switch half way. The example gallery's Settings → Effects is its live demo.

## Corners and shapes

Lacquer keeps ui_core's shape scheme (`LacquerThemeData.shapeScheme`, a `RawShapeScheme`) inside its own bands
(`LacquerThemeData.shapeLimits`, a `RawShapeLimits`): a scheme outside them is brought back to the nearest edge of
the band. Corners are symmetric: a part takes one step for all four corners (`cornerFreedom: uniform`), and the light
and the corners mirror under right to left.

| Constant | Lacquer | Band | Where it shows |
|---|---|---|---|
| Corner style | round | round only | every small part, square to the eye at 1 or 2 px (never stepped). The stepped corner of a card, a dialog and a sheet is the part's own drawing, its size read from the steps below, not a second style |
| `extraSmall` | 1 | 0 to 4 | checkbox, text button's press plate, the tab's plaque and the current place's |
| `small` | 2 | 0 to 6 | buttons, icon buttons, chips, segmented buttons, fields, select and menu |
| `medium` | 12 | 6 to 14 | a card's stepped corner: two steps of 6, alike on all four |
| `large` | 16 | 8 to 18 | a dialog's and a sheet's stepped corner: two steps of 8 |
| `extraLarge` | 18 | 10 to 22 | not used by a part yet; held in its band |
| Stroke | 1 | 1 to 1.5 | rims, inlaid lines and rules |
| Depth | none | not opened | lacquer is flat: relief is drawn with a sheen and a rim, never a raised shadow |
| Fixed | | not opened | the radio (a disc), the switch (a capsule) and its turned knob, the slider's turned thumb |
| Corner freedom | uniform | none to medium | a part's corners move together, one step on all four, through its style's `corners`: buttons, icon buttons, chips, toggles, text fields and selects round by it; a card's stepped cut takes its size from it (square leaves none); a dialog and a sheet keep their own |

`style.shape` on a part stays the raw path and wins over all of this, as in Material.

An app opens a corner through a part's `style`, the same step on all four corners:

```dart
// A card cut at the small step instead of the medium.
LacquerCard(
  style: const LacquerStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.small)),
  ),
  child: const Text('17 of 24 books'),
);

// A button rounded at the medium step instead of square.
LacquerButton(
  style: const LacquerStyle(
    corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
  ),
  onPressed: () {},
  child: const Text('Rounded'),
);
```

A step outside none to medium, or corners that differ, are brought back to Lacquer's limits (one step, all four).

## Accessibility and languages

Every part is built on ui_core: keyboard operation, screen reader names and roles, a 40 px touch floor, Reduce Motion
(a page change becomes a fade), text up to 200%, and right to left (the light comes from the top start and the
ornament mirrors). Focus shows under the keyboard alone. Lacquer's words come from `RawWidgetsLocalizations`.

Right to left, Lacquer sets its words without tracking (the spaced capitals of its labels, buttons and tabs, the
spacing of its titles): Arabic's letters join, and tracking would pull them apart. Marcellus and Jost have no Arabic,
so Lacquer bundles Amiri, a naskh face, as the fallback of every style it gives: Arabic words stand in Amiri inside
every part. Words you set in the platform's face (a `TextStyle` with no family) fall back as the platform does.

Give your `MaterialApp` Flutter's words from material_ui (no `flutter_localizations`), ui_core's beside them, and the
languages your app speaks:

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget localizedApp(Widget home) => MaterialApp(
  localizationsDelegates: const [
    // Flutter's Material, Cupertino and Widgets words.
    ...GlobalMaterialLocalizations.delegates,
    // ui_core's words, dates and digits (Arabic's ١٢٣ in Arabic).
    RawWidgetsLocalizations.delegate,
  ],
  supportedLocales: const [Locale('en'), Locale('ar')],
  builder: (context, child) => LacquerHost(child: child!),
  home: home,
);
```

A name or a title set inside a sentence goes in the locale's quotation marks («» in Arabic, “” in English) and
between a first-strong isolate (U+2068) and its pop (U+2069): a Latin title in an Arabic sentence, or an Arabic one in
English, keeps its own order, its last mark included.

## Example

The example is Folio, a reading log set in Lacquer: the Overview, the Library, a book's page, the form that adds one
(and the same form with an error), Notes, Settings, removing a book, moving it to another shelf, and the reader's
progress in charts. The Overview ends in a page for every group of parts and the Inventory. Folio speaks English and
Arabic: `?lang=ar` (or `?dir=rtl`) opens it in Arabic, right to left; `?dir=rtl&lang=en` English right to left.

## Licence

Lacquer's code is BSD-3-Clause. Marcellus, Jost and Amiri are under the SIL Open Font License 1.1; Lucide's glyphs
under ISC and MIT. See THIRD_PARTY_NOTICES.
