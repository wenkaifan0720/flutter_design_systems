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
      topBar: ApplianceAppBar(title: 'Books'),
      body: ApplianceListGroup(children: [ApplianceListTile(title: 'Stoner')]),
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

- **Your brand's colour.** `ApplianceThemeData.from(brightness:, signal:, finish:)` lights the signal in the brand's
  colour, its words in a tone that reads on the case, every plate and every button, and moulds the plastic toward
  `finish` at Appliance's own tones. A signal within 30° of the ready lamp's green or the danger lamp's red turns that
  lamp 40° away, so a green or red brand never reads as a status.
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

**Checking it.** Pump a page in your palette, by day and by night, and run ui_core_test's checks over it:
`meetsGuideline(contrastFloorGuideline)` for every word and icon against what it sits on, and `DesignToneCheck` for
status tones that stand apart. appliance_ui's own suite runs them over Appliance's palette and five more built this way,
which the [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/) gives as code to copy
(mint, butter, powder, blush and slate).

## Make it yours

- **Light and dark.** `ApplianceApp(brightness:)` or `ApplianceHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it.
- **Typeface.** `ApplianceThemeData.from(fontFamily:)` sets another face; give its cap height over its size in
  `capHeightFactor:` (Barlow's is 0.7) so the legends stay centred on their keys. `ApplianceApp(theme:, darkTheme:)`
  and `ApplianceHost(light:, dark:)` take such themes: the one given stands in for that brightness's, and `palette:`
  builds the other.
- **Texture.** `copyWith(texture: false)` gives a smooth case without the plastic's grain; high-contrast mode drops
  the grain too.
- **Density.** `ApplianceApp(density:)` or `ApplianceHost(density:)` sets how tight the controls stand at every window width
  (`RawDensity.compact`, for one). Left null it follows the platform: standard on a phone, compact on a desktop.
- **Corners.** `ApplianceThemeData.shapeScheme` holds Appliance's moulded radii (6, 10, 12, 14 and 16, and round),
  and `ApplianceThemeData.shapeLimits` holds each step to a band that still reads as moulded plastic (4 to 8, 6 to
  14, 8 to 16, 10 to 20, 12 to 24). `ApplianceThemeData.defaultShapeScheme.corners.scaled(1.25)` in
  `copyWith(shapeScheme:)` makes every part rounder within them. One part takes its own corners from
  `ApplianceStyle(corners:)`, a `RawCorners` by start and end, so they turn right to left; each corner may take its
  own step, as moulded parts do (a remote's corner key, a rocker's half), though a part reads calmest alike side to side. A toolbar, a toggle group, a split button, a segmented button, a tab bar and a stepper take them on their
  outer corners. Lamps, knobs, radios, switches, slider caps and avatars keep their own forms, and the light from above
  and the parting lines stay Appliance's.
- **One part.** Each part's `style:` takes an `ApplianceStyle` over the theme's default for it, and the theme holds
  those defaults; `ApplianceTheme.of(context)` reads the theme in scope.
- **Measure.** `ApplianceScreen(maxWidth:)` holds the top bar, the body and the footer to one width, 1200 by default,
  so the bar's title and the footer's buttons line up with the content; a form or a settings page reads best at 640.
- **Pages.** `ApplianceApp` raises its home and named routes in Appliance's page change; push a page with
  `Navigator.of(context).push(AppliancePageRoute(builder: ...))`, and a router's list takes `AppliancePage`. An app
  that keeps `MaterialApp` gives its `ThemeData` `PageTransitionsTheme(builders: appliancePageTransitions)` so a
  `MaterialPageRoute` moves the same way.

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
- **Titles are words.** A key's legend, a bar's title and a row's title are `String`s: Appliance centres a legend on
  its capitals (`RawCapCenter`), as a key's printing is, which a widget could not promise. What stands beside them
  takes widgets: an app bar's `leading` and `actions`, a row's `leading` and `trailing`, a destination's `icon` and
  `selectedIcon`.
- **Labels.** A switch alone or a slider is named by its `semanticLabel`. A slider shows no figure of its own: stand
  it in an `ApplianceField` whose `helperText` says its value ("120%") and give `semanticFormatterCallback` the
  same words, for `ApplianceSlider` and `ApplianceRangeSlider`. A field in error lights its edge in the danger colour,
  focused or not, and a screen reader hears its message as an error.
- **Keyboard and focus.** Tab reaches each control, the arrow keys move between tabs, rail destinations and a
  slider's steps, and Escape closes menus and dialogs.
- **Text size.** Appliance follows the ambient text scale, the system's or the app's; to offer a text-size setting,
  set `MediaQuery`'s `textScaler` in the app's `builder`, above `ApplianceHost`.
- **Touch.** Controls stand at ui_core's touch floor of 40 by 40, or at an app's `RawTapTargetScope`.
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
