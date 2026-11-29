# material_expressive_ui

Material Expressive is Material 3 Expressive for Flutter, built on its own: spring-animated buttons that change shape
as they are pressed, form fields, pickers, charts and adaptive navigation, with shapes, colour schemes and motion that
follow the AndroidX Compose implementation, in six palettes by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/desktop_light.webp" width="72.7%" alt="Material Expressive on a 1024 × 768 desktop by day: a navigation rail, the book list beside the open book's form, pill buttons in a purple scheme.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/phone_light.webp" width="25.2%" alt="Material Expressive on a 375 × 812 phone by day: the book list in rounded rows with status tags, above a navigation bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Material Expressive on a 1024 × 768 desktop by night: the same rail, list and form in the dark purple scheme.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/phone_dark.webp" width="25.2%" alt="Material Expressive on a 375 × 812 phone by night: the book list and the navigation bar in the dark scheme.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=material_expressive) · [API
reference](https://pub.dev/documentation/material_expressive_ui/latest/)

## Install

```sh
flutter pub add material_expressive_ui material_ui
```

## A first app

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => ExpressiveHost(child: child!),
    home: const ExpressiveScaffold(
      topBar: ExpressiveAppBar(title: 'Books'),
      body: ExpressiveListTile(title: Text('Stoner')),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers and takes a date,
a dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens every part on a page of its own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `ExpressiveHost`, `ExpressiveAppShell` (`.branches`), `ExpressiveScaffold`, `ExpressiveAppBar`, `ExpressiveNavigationBar`, `ExpressiveNavigationRail`, `ExpressiveNavigationDrawer`, `ExpressiveTabBar`, `ExpressiveMenuBar`, `ExpressivePagination`, `ExpressiveBreadcrumb`, `ExpressivePageDots`, `ExpressiveStepProgress` |
| Forms | `ExpressiveFilledButton` (`.tonal`), `ExpressiveOutlinedButton`, `ExpressiveElevatedButton`, `ExpressiveTextButton`, `ExpressiveIconButton`, `ExpressiveToggleButton`, `ExpressiveButtonGroup`, `ExpressiveSplitButton`, `ExpressiveFloatingActionButton`, `ExpressiveFabMenu`, `ExpressiveFloatingToolbar`, `ExpressiveLink`, `ExpressiveTextField`, `ExpressiveTextArea`, `ExpressivePasswordField`, `ExpressiveSearchField`, `ExpressiveNumberField`, `ExpressiveInputOtp`, `ExpressiveInputGroup`, `ExpressiveFormField`, `ExpressiveSelect`, `ExpressiveCombobox`, `ExpressiveMultiSelect`, `ExpressiveFileUpload`, `ExpressiveRadioGroup`, `ExpressiveRadioRow`, `ExpressiveCheckboxRow`, `ExpressiveSwitchRow`, `ExpressiveCheckbox`, `ExpressiveRadio`, `ExpressiveSwitch`, `ExpressiveSegmentedButton`, `ExpressiveChoiceGroup`, `ExpressiveChip`, `ExpressiveChipRow`, `ExpressiveSlider`, `ExpressiveRangeSlider`, `ExpressiveRating`, `ExpressiveColorPicker`, `ExpressiveDockedDatePicker`, `ExpressiveDatePicker`, `ExpressiveDateRangePicker`, `ExpressiveCalendar`, `ExpressiveTimePicker`, `ExpressiveTimeInput`, `showExpressiveDatePicker`, `showExpressiveTimePicker` |
| Lists and data | `ExpressiveListSection`, `ExpressiveListTile` (`.selectable`), `ExpressiveSectionHeader`, `ExpressiveDescriptionList`, `ExpressiveSwipeActions`, `ExpressiveSwipeToDismiss`, `ExpressiveReorderableListView`, `ExpressiveDisclosure`, `ExpressiveDivider`, `ExpressiveGrid`, `ExpressiveCard`, `ExpressiveCarouselView`, `ExpressiveTimeline`, `ExpressiveDataTable`, `ExpressiveTable`, `ExpressiveStat`, `ExpressiveAmount`, `ExpressiveCounter`, `ExpressiveAvatar`, `ExpressiveAvatarGroup`, `ExpressiveImagePlaceholder`, `ExpressiveMessageBubble`, `ExpressiveScrollArea`, `ExpressiveResizable` |
| Overlays | `ExpressiveDialog`, `showExpressiveDialog`, `showExpressiveBottomSheet`, `ExpressiveSheet`, `showExpressiveMenu`, `ExpressiveMenu`, `showExpressivePopover`, `ExpressiveCoachMark`, `ExpressiveTooltip` |
| Feedback | `showExpressiveSnackBar`, `ExpressiveBanner`, `ExpressiveEmptyState`, `ExpressiveStatusView`, `ExpressiveTag`, `ExpressiveBadge`, `ExpressiveSkeleton`, `ExpressiveLinearProgressIndicator`, `ExpressiveCircularProgressIndicator`, `ExpressiveLoadingIndicator`, `ExpressiveMeter`, `ExpressiveRefreshIndicator` |
| Charts | `ExpressiveLineChart`, `ExpressiveAreaChart`, `ExpressiveBarChart`, `ExpressivePieChart`, `ExpressiveSparkline` |

## Palettes

`ExpressiveThemeData.palettes` holds six palettes, each with light, dark and high-contrast colours (`contrastLevel:
1`):

- **Baseline** (`baseline`, the default): seed #6750A4, tonal spot, expressive motion.
- **Slate** (`slate`): seed #52667A, neutral, standard motion.
- **Bloom** (`bloom`): seed #B5487A, vibrant, expressive motion.
- **Grove** (`grove`): seed #2E7D5B, tonal spot, expressive motion.
- **Ember** (`ember`): seed #C25A1F, vibrant, expressive motion.
- **Tide** (`tide`): seed #3D7EA0, tonal spot, expressive motion.

A variant is how the seed spreads over the colour roles: tonal spot keeps every role in the seed's family, soft;
vibrant keeps them there, fuller; neutral is nearly grey. The secondary roles (the navigation indicator, a slider's
inactive track) stay in the seed's family in every preset. Each palette is a `RawNamedPalette`: an `id` to store, a
`label` to show and `swatchesFor(brightness)`, its primary and its surface as they show now, which a picker draws
beside each name (the example's settings put the primary as an `ExpressiveRadioOption`'s `leading`). Hand the chosen
one to `ExpressiveHost(palette:)`; `ExpressiveThemeData.preset(id, brightness)` builds a stored id's theme again.

## Make it yours

- **Light and dark.** `ExpressiveHost(brightness:)` left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it. A change of brightness or palette moves across on the theme's motion. `theme` and
  `darkTheme` given to the host are used as they are.
- **Your own colours.** `ExpressiveThemeData.from(seed: brand, brightness: brightness)` derives a scheme from a brand
  colour. The colour roles, shapes and motion stay Material's: a theme changes their values, not what each role is
  for.
- **Density, type, motion.** `copyWith` sets density, typography, the shape scheme, motion or a component theme.
- **Corners.** The theme's corners are M3's five steps, 4, 8, 12, 16 and 28, in `ExpressiveThemeData.shapeScheme`
  (`ExpressiveThemeData.defaultShapeScheme.copyWith(corners: ...)` for your own). Each step is held to Expressive's
  band for it (`ExpressiveThemeData.shapeLimits`), so the scale keeps its order and extra large stays well above
  large. A style's `corners` (`RawCorners`) sets one part's corners, each a step of the scale, start and end following
  the reading direction, and a press still morphs the part on its spring; a joined part (a segmented button, a split
  button, a menu's group) takes them at its outer corners only.
- **One part, or one subtree.** A widget's `style` (`ExpressiveComponentThemeData`) overrides the component theme for
  that widget, and a `WidgetStateProperty` varies a colour or shape for focus, selection and other states; a
  destructive button on a page takes the error container (`ExpressiveFilledButton.styleFrom`), apart from the primary
  act. `context.expressiveTheme` reads the theme in scope.
- **Copying a part.** Copy a component's source into your app and import
  `package:material_expressive_ui/material_expressive_parts.dart` for its drawing and animation helpers. The parts
  library follows semver with the main library, so a copied component keeps building across a version line; the
  generated tables behind the palettes and the type metrics stay inside the package.
- **Text size in the app.** The host and every part read the ambient `MediaQuery` text scaler: a `MediaQuery` with
  `TextScaler.linear(x)` above the host in `MaterialApp.builder` gives an in-app text size.

## Good to know

- **Imports.** `package:material_expressive_ui/material_expressive_ui.dart` holds every part and re-exports Flutter's
  widgets and ui_core (`RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so a page needs no other
  import. `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than
  `package:flutter/material.dart`. On Flutter 3.50 or later a new project already has material_ui. Glyphs come from
  `ExpressiveSymbols`, the Material Symbols (Rounded) the package bundles: a subset, the glyphs its parts and common
  app screens use.
- **The host.** `ExpressiveHost`, in the app's `builder` above the navigator, is the one mount: the theme for the
  brightness in force, a Material theme to match under the Flutter parts Expressive builds on (text editing, ink, page
  transitions) and the layer snackbars show in (`showExpressiveSnackBar` throws without it). A `CupertinoApp` or a
  `WidgetsApp` takes it in the same place, with the same delegates (a field is Flutter's Material text field
  underneath). Call `await expressiveLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before
  `runApp` so the first frame is set in Roboto Flex.
- **The shell.** `ExpressiveAppShell` puts its destinations (`ExpressiveNavItem`s) in a navigation bar along a phone's
  foot, a rail from 600 wide and the expanded rail from 1200; pass the current one in `selectedIndex` and change it in
  `onDestinationSelected`. `ExpressiveAppShell.branches` keeps each destination's pages, each with its own navigator:
  a pushed page stands beside the rail while a phone's bar steps away, back pops it, choosing the destination again
  returns to its first page, and `Navigator.of(context).popUntil((route) => route.isFirst)` on a pushed page does the
  same from code. A destination's pages keep their state until the app forgets them, so clear a form there after a
  save. The arrow keys move between destinations. An `action` (a FAB) floats over a phone's pages and heads the rail;
  a modal bottom sheet covers the navigation bar, as Material's does.
- **Pages and rows.** An `ExpressiveListSection` of `ExpressiveListTile`s pushes each tile's page with Flutter's own
  route, and the pushed page's `ExpressiveAppBar` shows the back arrow by itself. `ExpressiveListTile.selectable` with
  `selected` marks the row whose book is open beside the list. A tile's `trailing` holds a tag, a control of its own
  reachable apart from the row, or a `Row` of both (give an icon button a `semanticLabel`).
- **Row actions.** `ExpressiveSwipeActions` and `ExpressiveSwipeToDismiss` hold a row's actions behind it; confirm a
  delete in a dialog. A pointer drags the row open as a finger swipes it, but nothing on screen says it slides, so on
  a desktop give the row a visible action for the same command too: a trailing menu or key (the example's open book
  also has Delete in its bar).
- **Forms.** Expressive's fields are not form fields, so a form needs no `Form`, no `validator` and no
  `autovalidateMode`, and a `Form`'s `reset()` passes them by: `ExpressiveTextField`, `ExpressiveSelect`,
  `ExpressiveDockedDatePicker`, `ExpressiveRadioGroup`, `ExpressiveSegmentedButton`, `ExpressiveSwitchRow` and
  `ExpressiveCheckboxRow` all keep their own value from the app's state. Check the answers on save, give each problem
  to its field's `errorText` in words, move the focus to the first, clear an error as it is put right (`onChanged`) if
  you like, and after a save clear the controllers and set the values back yourself. Stand the fields in a `Column`
  with `ExpressiveSpacing.s24` between them, in a column of a readable width (the example holds its pages to 640 from
  the start edge); every field takes the column's width, and rows of choices take `contentPadding: EdgeInsets.zero` to
  put their marks on its edges. On a desktop the footer of an `ExpressiveScaffold` stands at the column's start, as
  wide as its keys.
- **Dates.** An `ExpressiveDockedDatePicker` with a null `value` is an optional date; a chosen day prints as 3 Oct
  2026 (`format` for another). Its calendar opens in a popover below the field.
- **Dialogs and snackbars.** `showExpressiveDialog` returns what the dialog is popped with: each
  `ExpressiveDialogAction`'s `value`, or null when dismissed (Escape, the scrim, system back). A destructive action
  takes the `error` role (`isDestructiveAction`). `showExpressiveSnackBar` says what happened.
- **Keyboard.** Every control is reachable with Tab and works with Enter or Space. Selects, comboboxes and menus take
  the arrow keys, Home and End, and Escape closes them and gives the focus back to what opened them. A radio group or
  a one-choice segmented button is one Tab stop. Give icon-only controls a `semanticLabel`, and a rating a name such
  as "Rate this trip".
- **Touch and text size.** Touch targets are at least 40 dp, ui_core's floor, for a finger and a pointer; a
  `RawTapTargetScope` under the theme raises the floor for an app's pages. Groups of chips and tags stand 8 dp apart,
  their targets meeting between them. Text scales with the platform, and the parts Material caps (a date picker's
  month label at 2×) are capped the same way.
- **Languages and right to left.** The layout follows `Directionality`, so a right-to-left app mirrors its rows, menus
  and navigation. Give the app `localizationsDelegates: [RawWidgetsLocalizations.delegate,
  ExpressiveLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and `supportedLocales:
  RawWidgetsLocalizations.supportedLocales`: ui_core's shared actions in 30 languages (a time picker's words among
  them), Expressive's component text (English for every locale until the app gives its own) and the pickers' titles,
  modes and field labels from material_ui in each of Material's languages (or from the host when the app lists none),
  so no `flutter_localizations` is needed. Roboto Flex draws Latin, Greek and Cyrillic; other scripts fall back to the
  platform's fonts (on the web Flutter fetches them), and an app that ships its own faces names them in
  `ExpressiveTextTheme.fontFamilyFallback`, which every text style and the host's Material theme take.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. material_expressive_ui depends on
ui_core ^0.9.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the
one import; it builds on material_ui and cupertino_ui.

## Licence and notices

The package uses the BSD 3-Clause License. It is an independent implementation of Material 3 Expressive. Roboto Flex
and Jost use the SIL Open Font License 1.1. Material Symbols Rounded and the AndroidX graphics-shapes port use the
Apache License 2.0, and the material_new_shapes port the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
