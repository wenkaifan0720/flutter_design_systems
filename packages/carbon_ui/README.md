# carbon_ui

An independent Flutter implementation of IBM's Carbon Design System, not affiliated with or endorsed by IBM.

carbon_ui follows Carbon v11 as closely as Flutter allows: Carbon's White, Gray 10, Gray 90 and Gray 100 themes, its
layers, IBM Plex and Carbon's productive type tokens, Carbon's icons, its spacing and sizes, its focus border and its
productive motion, and each component's anatomy, sizes and states. Every value is ported from Carbon's own packages
(@carbon/themes, colors, layout, type, motion, styles and icons) and each component is checked beside Carbon's React
Storybook.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/desktop_light.webp" width="72.7%" alt="carbon_ui on a 1024 × 768 desktop in Carbon's White theme: Carbon's side nav and header beside the book list in a contained list, with a Blue 60 primary button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/phone_light.webp" width="25.2%" alt="carbon_ui on a 375 × 812 phone in Carbon's White theme: the book list on layer 01, Carbon tags, and a row of places at the foot.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/desktop_dark.webp" width="72.7%" alt="carbon_ui on a 1024 × 768 desktop in Carbon's Gray 100 theme: the same side nav, list and open book on Carbon's dark layers.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/carbon_ui/screenshots/phone_dark.webp" width="25.2%" alt="carbon_ui on a 375 × 812 phone in Carbon's Gray 100 theme: the book list on Carbon's dark layers above its row of places.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon/) · [Try it in Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=carbon) · [API reference](https://pub.dev/documentation/carbon_ui/latest/)

## Install

```sh
flutter pub add carbon_ui
```

That is all an app needs: `CarbonApp` is the app, so it needs no other design system. IBM Plex comes with the
package, and so do Carbon's icons: `CarbonIcon(CarbonIcons.add)` draws one of the icons from @carbon/icons that
`CarbonIcons` holds, so no icon package is needed for them. A project made from Flutter 3.50's template imports
material_ui in `lib/main.dart`; replace that file with the first app below.

## A first app

```dart
import 'package:carbon_ui/carbon_ui.dart';

void main() {
  runApp(
    const CarbonApp(
      home: CarbonScreen(
        topBar: CarbonAppBar(title: Text('Books')),
        body: CarbonListTile(title: Text('Stoner')),
      ),
    ),
  );
}
```

`CarbonApp` is an app on Flutter's widgets layer, as `CupertinoApp` is: it lays Carbon's theme by day and by night
(White and Gray 100 unless it is given `theme` and `darkTheme`), its page change for `home`, `routes` and named
routes (push a `CarbonPageRoute` for any other page), its scroll behaviour, the toasts, and ui_core's words in the
app's language (right to left in Arabic and Hebrew). It takes `CupertinoApp`'s parameters (`routes`,
`onGenerateRoute`, `locale`, `localizationsDelegates`, `supportedLocales`, `builder`, `title`...) with `theme`,
`darkTheme` and `brightness`; `CarbonApp.router(routerConfig: ...)` takes a router (go_router's, say), its pages
`CarbonPage`s. Its typefaces come with the package and need no setup; a widget test that draws text in them (a golden, say) calls `setUpAll(carbonLoadFonts)`.

`example/lib/main.dart` grows this into Shelf, a reading list in one file to copy as the start of an app: three places
in `CarbonScaffold.branches`, a `CarbonListGroup` of swipe rows that each push a book's page, a removal asked in a
modal with Undo in a toast, a form in a `RawForm`, and Settings with day or night and two interactive colours.
`example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`) is Shelf in full and the app in the pictures, with a
page for every group of parts and the Inventory. It speaks English and Arabic (Settings › Language, or `?lang=ar` on
the web).

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `CarbonApp`, `CarbonScrollBehavior`, `CarbonHost`, `CarbonTabBar`, `CarbonAppBar`, `CarbonDestination`, `CarbonNavigationBar`, `CarbonNavigationRail`, `CarbonSideNavigation`, `CarbonScaffold`, `CarbonScreen`, `CarbonPage`, `CarbonPageRoute`, `CarbonTab`, `CarbonShell`, `CarbonCrumb`, `CarbonBreadcrumb`, `CarbonPagination`, `CarbonStepProgress`, `CarbonPageDots`, `CarbonMenuBarMenu`, `CarbonMenuBar`, `CarbonCommand`, `CarbonCommandPalette`, `showCarbonCommandPalette` |
| Forms | `CarbonButtonGroupItem`, `CarbonButtonGroup`, `CarbonSplitAction`, `CarbonSplitButton`, `CarbonLink`, `CarbonKbd`, `CarbonButton`, `CarbonIconButton`, `CarbonSegment`, `CarbonCheckbox`, `CarbonCheckboxGroup`, `CarbonRadioGroup`, `CarbonSwitch`, `CarbonSegmentedButton`, `CarbonChip`, `CarbonPaletteSwatch`, `CarbonSearchField`, `CarbonPasswordField`, `CarbonInputGroup`, `CarbonOtpField`, `CarbonNumberField`, `CarbonSelectItem`, `CarbonSelect`, `CarbonCombobox`, `CarbonTagInput`, `CarbonFileUpload`, `CarbonSwitchListTile`, `CarbonDateRange`, `CarbonTime`, `CarbonCalendar`, `CarbonDatePicker`, `CarbonDateRangePicker`, `CarbonTimeField`, `CarbonWheelColumn`, `CarbonWheelPicker`, `CarbonColorPicker`, `CarbonRating`, `CarbonSlider`, `CarbonRangeValues`, `CarbonRangeSlider`, `CarbonField`, `CarbonTextField`, `CarbonTextSelectionMenu`, `CarbonTextSelectionControls`, `CarbonTextMagnifier` |
| Lists and data | `CarbonDisclosure`, `CarbonAccordion`, `CarbonTableColumn`, `CarbonTable`, `CarbonTableSize`, `CarbonDataColumn`, `CarbonTableController`, `CarbonDataTable`, `CarbonScrollArea`, `CarbonSplitView`, `CarbonCarousel`, `CarbonReorderableList`, `CarbonSwipeAction`, `CarbonSwipeRow`, `CarbonPullToRefresh`, `CarbonTreeController`, `CarbonTree`, `CarbonTimelineEntry`, `CarbonTimeline`, `CarbonAvatar`, `CarbonAvatarGroup`, `CarbonMedia`, `CarbonStatus`, `CarbonDescription`, `CarbonDescriptionList`, `CarbonFrame`, `CarbonRule`, `CarbonSectionHeader`, `CarbonDivider`, `CarbonListGroup`, `CarbonListTile`, `CarbonCard`, `CarbonStat` |
| Overlays | `CarbonModalSize`, `CarbonDialog`, `showCarbonDialog`, `CarbonSheet`, `showCarbonBottomSheet`, `CarbonSheetEdge`, `showCarbonSideSheet`, `CarbonSheetAction`, `showCarbonActionSheet`, `CarbonToaster`, `CarbonMenuItem`, `CarbonMenu`, `CarbonContextMenu`, `CarbonPopover`, `CarbonHoverCard`, `CarbonTooltip` |
| Feedback | `CarbonSpinner`, `CarbonBadge`, `CarbonStatusView`, `CarbonSkeleton`, `CarbonMeter`, `CarbonBanner`, `CarbonTone`, `CarbonTagType`, `CarbonTagSize`, `CarbonTag`, `CarbonProgressBar`, `showCarbonToast` |
| Charts | `CarbonChartSeries`, `CarbonChartPoint`, `CarbonChartXAxis`, `CarbonChartPointRef`, `CarbonPieSlice`, `CarbonLineChart`, `CarbonAreaChart`, `CarbonBarChart`, `CarbonPieChart`, `CarbonSparkline` |
| Theme | `CarbonColors`, `carbonLoadFonts`, `CarbonIcons`, `CarbonIcon`, `CarbonGlyph`, `CarbonInk`, `CarbonFocusBorder`, `CarbonLayer`, `CarbonStyle`, `CarbonDensity`, `CarbonTextTheme`, `CarbonSpacing`, `CarbonMetrics`, `CarbonMotion`, `CarbonShapes`, `CarbonThemeData`, `CarbonTheme`, `AnimatedCarbonTheme` |

Each part carries Carbon's component under its Flutter name: `CarbonButton` is Carbon's Button (`CarbonButton` the
secondary kind, `.primary`, `.tertiary` and `.text` the ghost; `isDestructiveAction` the danger kind),
`CarbonTextField` its TextInput and TextArea, `CarbonSelect` its Dropdown, `CarbonSwitch` its Toggle,
`CarbonSegmentedButton` its ContentSwitcher, `CarbonChip` its selectable tag, `CarbonDisclosure` and
`CarbonAccordion` its Accordion, `CarbonDialog` its Modal, `CarbonBanner` its inline notification,
`showCarbonToast` its toast notification, `CarbonStepProgress` its ProgressIndicator, `CarbonListGroup` its
ContainedList, `CarbonCard` its Tile and `CarbonAppBar` with `CarbonSideNavigation` its UI shell. Parts Carbon's web
library has no component for (a bottom navigation bar, sheets, swipe rows, a wheel picker, pull to refresh, the
large-title bar) are drawn from Carbon's tokens, as Carbon would have grown them for a phone.

## Themes and colour

`CarbonColors` holds Carbon's colour tokens under their Carbon names, in camel case: `background`, `layer01`..
`layer03`, `field01`, `borderSubtle01`, `borderStrong01`, `textPrimary`, `textSecondary`, `iconPrimary`,
`linkPrimary`, `interactive`, `focus`, `supportError` and the rest, with their hover, active and selected states and
Carbon's component tokens (buttons, tags, notifications). The four themes are `CarbonColors.white`, `.g10`, `.g90` and
`.g100`, worn by `CarbonThemeData.white()`, `.g10()`, `.g90()` and `.g100()`:

```dart
CarbonApp(
  theme: CarbonThemeData.g10(),
  darkTheme: CarbonThemeData.g90(),
  home: const CarbonScreen(body: SizedBox()),
)
```

Carbon's layering model comes with them. A `CarbonLayer` (what Carbon's `<Layer>` is on the web) raises the level for
what it holds; `CarbonCard`, `CarbonListGroup`, dialogs and menus raise it themselves. A part reads the level it stands
on through `CarbonLayer.levelOf(context)` and takes its fill, field, hover and border from it
(`colors.layerAt(level)`, `fieldAt`, `layerHoverAt`, `borderSubtleAt`, `borderStrongAt`), so a field inside a tile
is `field-02` with no work from the app.

For a brand colour, `CarbonThemeData.from(brightness:, primary:)` keeps Carbon's greys and layers and draws the
interactive tokens (primary buttons, links, focus, selection) from it; `CarbonColors.from(base:, primary:)` does the same
for the colours alone, and `copyWith` changes any single token:

```dart
final day = CarbonThemeData.from(brightness: Brightness.light, primary: const Color(0xFF8A3FFC));
final night = CarbonThemeData.from(brightness: Brightness.dark, primary: const Color(0xFFA56EFF));
```

Charts draw their series in Carbon's 14-colour categorical palette, the light or the dark sequence by the theme.

## Type and icons

Words are set in IBM Plex Sans (300, 400 and 600, as Carbon's tokens use), code in IBM Plex Mono, Arabic in IBM Plex
Sans Arabic, all bundled; another script (Japanese, Chinese, Korean) is set in the platform's font. `CarbonTextTheme` holds Carbon's productive type tokens with
@carbon/type's sizes, line heights, weights and tracking: `label01`, `label02`, `helperText01`, `helperText02`,
`legal`, `bodyCompact01`, `bodyCompact02`, `body01`, `body02`, `code`, `headingCompact01`, `headingCompact02` and
`heading01`..`heading07`. An app that sets its own typeface (`CarbonThemeData.from(typeface:)`) keeps Carbon's layers,
sizes and grid.

`CarbonIcon(CarbonIcons.add)` draws one of Carbon's own icons, from @carbon/icons, at Carbon's sizes (16 and 20,
with Carbon's 16 px drawings where it has them). `CarbonIcons` holds the 122 icons the parts and the example use,
under Carbon's names (`add`, `close`, `chevronDown`, `warningFilled`, `checkmarkOutline`...); a part that shows a
glyph takes its `IconData`, and any other `IconData` of the app's own is drawn as given.

## Sizes and touch targets

Every part keeps Carbon's own size, under a finger as under a pointer: a small button or field 32, a medium one 40, a
large one 48 (the button's default), an extra large 64, a tag 24, a checkbox's box 16. Carbon's theme sets no larger tap
floor (`CarbonTheme.tapTargets` is zero). An app that wants bigger targets, say for a phone app used on the move,
raises them for everything under one ui_core `RawTapTargetScope`; the parts keep their look and grow only their target:

```dart
CarbonApp(
  builder: (context, child) => RawTapTargetScope(
    targets: const RawTapTargets(touch: Size.square(48)),
    child: child!,
  ),
  home: const Books(),
)
```

## Make it yours

Every value Carbon draws is open on the theme, and every part takes a `style` (a `CarbonStyle`, ui_core's `RawStyle`)
over the theme's style for it, per state. The theme carries one for each part (`buttonStyle`, `primaryButtonStyle`,
`textFieldStyle`, `chipStyle`, `tabStyle`...), `metrics` (`CarbonMetrics`: the button, field, tag and tab heights),
`motion` (`CarbonMotion`, or `CarbonMotion.off`), `density` and `glyphs` (the icons the parts draw for close, back,
chevrons and the rest):

```dart
final theme = CarbonThemeData.white().copyWith(
  metrics: CarbonMetrics.standard.copyWith(buttonHeight: 40),
  motion: CarbonMotion.off,
);
```

For a palette picker, `CarbonThemeData.defaultPalette` is Carbon's own (White by day, Gray 100 by night) as ui_core's
`RawNamedPalette`, and `CarbonThemeData.fromPalette` builds a theme from it or from an app's own: the first swatch is
the primary key, with the interactive tokens drawn from it, and the last is the background, which picks the Carbon theme
underneath (Gray 10 or Gray 90 when it is theirs, else White or Gray 100):

```dart
const purple = RawNamedPalette(
  id: 'purple',
  label: 'Purple',
  swatches: [Color(0xFF8A3FFC), Color(0xFFFFFFFF), Color(0xFFF4F4F4)],
  darkSwatches: [Color(0xFFA56EFF), Color(0xFF393939), Color(0xFF262626)],
);
final night = CarbonThemeData.fromPalette(purple, Brightness.dark);
```

`example/lib/presets/carbon_presets.dart` lists Carbon's four themes as presets to copy, each with its pair for the
other brightness.

## Good to know

- **Imports.** `package:carbon_ui/carbon_ui.dart` carries Flutter's widgets library, as material_ui and cupertino_ui
  do, so a page needs no import of its own for `Widget` or `Text`. It holds every part and re-exports the ui_core types its parts take
  (`RawForm`, `RawStyle`, `RawTapTargetScope`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts).
  `package:carbon_ui/carbon_parts.dart` holds the pieces Carbon's parts are built from.
- **On MaterialApp.** An app that keeps `MaterialApp` (or `CupertinoApp`, or `WidgetsApp`) puts `CarbonHost` in its
  `builder` above the navigator: `MaterialApp(builder: (context, child) => CarbonHost(child: child!), home: ...)`. The
  host lays what `CarbonApp` lays itself: the theme for the brightness in force, the layer toasts show in and
  `CarbonScrollBehavior`. A `MaterialPageRoute` the app pushes changes pages Carbon's way when its `ThemeData` names
  `carbonPageTransitions`; a `CarbonPageRoute` always does.
- **The shell.** `CarbonScaffold` puts its destinations at a phone's foot, in a rail from 600 and in Carbon's side nav
  from 1024; `CarbonScaffold.branches` keeps a stack of pages for each destination. `CarbonAppBar` is Carbon's 48 px
  header, its keys 48 square at its ends.
- **Forms.** `CarbonTextField` and `CarbonPasswordField` are form fields and validate themselves; put them in
  ui_core's `RawForm` and call `submit()` on Save. An error shows as Carbon shows it: a 2 px `support-error` border
  and the warning icon inside the field, the message below in `text-error`.
- **Focus and accessibility.** Focus is Carbon's: a 2 px `focus` border inside the part (with a 1 px `focus-inset`
  line inside it on filled buttons), shown after a key; a text field shows it under a pointer too, as its caret does.
  Every part answers its keys, pointer and screen reader, holds up at 200% text (a key grows round its words, Carbon's
  ProgressIndicator cuts a long step name with an ellipsis and a screen reader hears it whole), and under Reduce Motion
  nothing animates.
- **Languages and right to left.** Give `CarbonApp` the locales the app speaks (`supportedLocales`): it lays
  ui_core's words, dates and digits in the app's language and reads Arabic, Hebrew, Persian and Urdu right to left.
  Plex Sans draws Latin, Cyrillic and Greek; Arabic falls back to Plex Sans Arabic, and any other script to the platform's font.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. carbon_ui depends on ui_core ^3.2.0 and
re-exports the ui_core types its parts take; it builds on material_ui and cupertino_ui only for the English words `CarbonApp` and `CarbonTheme` give an app's
own Material and Cupertino widgets until 0.3.0 (an app imports neither).

## Licence and notices

carbon_ui is an independent Flutter implementation of IBM's Carbon Design System, not affiliated with or endorsed by
IBM, and it carries no IBM logo. The package uses the BSD 3-Clause License. It ports material from Carbon's packages
(@carbon/themes, @carbon/colors, @carbon/layout, @carbon/type, @carbon/motion, @carbon/styles and @carbon/icons),
Copyright IBM Corp. and licensed under the Apache License 2.0; Carbon's icons are converted from their SVG files into the
bundled `CarbonIcons` font. IBM Plex Sans, IBM Plex Mono and IBM Plex Sans Arabic are Copyright IBM
Corp. with Reserved Font Name "Plex", bundled unmodified under the SIL Open Font License 1.1. The full notices are in
`THIRD_PARTY_NOTICES/`.