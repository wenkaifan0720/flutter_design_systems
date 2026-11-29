# minimal_ui

Minimal is a design system for Flutter in the manner of shadcn/ui: neutral surfaces, hairlines instead of boxes,
tabular figures and one accent colour, across a full kit of navigation, forms, dense lists and tables, overlays and
charts, in six palettes by day and by night.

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
flutter pub add minimal_ui material_ui
```

## A first app

```dart
import 'package:material_ui/material_ui.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => MinimalHost(child: child!),
    home: const MinimalScaffold(
      topBar: MinimalAppBar(title: 'Books'),
      body: MinimalListTile(title: 'Middlemarch', meta: 'George Eliot'),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
sets every part on its page, in each palette, by day and by night, with a Customize panel (direction and text size)
and three fuller apps: a habit tracker, an issue tracker and a bakery's back office.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `MinimalHost`, `MinimalAppShell` (`.branches`), `MinimalShellAction`, `MinimalLayout`, `MinimalScaffold`, `MinimalPage`, `MinimalSheetPage`, `MinimalAppBar`, `MinimalTabBar`, `MinimalNavigationBar`, `MinimalNavigationRail`, `MinimalNavigationDrawer`, `MinimalBreadcrumb`, `MinimalPagination`, `MinimalPageDots`, `MinimalStepProgress`, `MinimalMenuBar`, `MinimalCommand` |
| Forms | `MinimalButton`, `MinimalIconButton`, `MinimalButtonGroup`, `MinimalSplitButton`, `MinimalToggleGroup`, `MinimalLink`, `MinimalKbd`, `MinimalForm`, `MinimalFormField`, `MinimalFormSection`, `MinimalFormRow`, `MinimalTextField`, `MinimalTextFormField`, `MinimalTextArea`, `MinimalPasswordField`, `MinimalSearchField`, `MinimalNumberField`, `MinimalInputGroup`, `MinimalInputOtp`, `MinimalComposer`, `MinimalSelect`, `MinimalCombobox`, `MinimalMultiSelect`, `MinimalRadioGroup`, `MinimalCheckbox`, `MinimalSwitch`, `MinimalSegmentedButton`, `MinimalChip`, `MinimalSlider`, `MinimalRangeSlider`, `MinimalRating`, `MinimalColorPicker`, `MinimalFileUpload`, `MinimalDatePicker`, `MinimalDateRangePicker`, `MinimalCalendar`, `MinimalTimePicker` |
| Lists and data | `MinimalListSection`, `MinimalListTile`, `MinimalSection`, `MinimalSectionHeader`, `MinimalSwipeActions`, `MinimalProperty`, `MinimalDescriptionList`, `MinimalTable`, `MinimalTreeView`, `MinimalReorderableListView`, `MinimalDisclosure`, `MinimalCarouselView`, `MinimalCard`, `MinimalAvatar`, `MinimalAvatarGroup`, `MinimalIconTile`, `MinimalMedia`, `MinimalCodeBlock`, `MinimalStat`, `MinimalStatRow`, `MinimalTimeline` |
| Overlays | `MinimalDialog`, `showMinimalDialog`, `showMinimalSheet`, `showMinimalBottomSheet`, `showMinimalActionSheet`, `MinimalMenu`, `showMinimalMenu`, `MinimalPopover`, `MinimalHoverCard`, `MinimalTooltip` |
| Feedback | `showMinimalSnackBar`, `MinimalTag`, `MinimalBadge`, `MinimalStatusBadge`, `MinimalStatusIcon`, `MinimalPriorityIcon`, `MinimalBanner`, `MinimalEmptyState`, `MinimalErrorState`, `MinimalLoadingState`, `MinimalSkeleton`, `MinimalLinearProgressIndicator`, `MinimalCircularProgressIndicator`, `MinimalMeter` |
| Charts | `MinimalLineChart`, `MinimalAreaChart`, `MinimalBarChart`, `MinimalPieChart`, `MinimalSparkline`, `MinimalHeatmap` |

## Palettes

`MinimalThemeData.palettes` holds six, each designed by day and by night:

- **Standard** (`standard`, the default): a blue accent on neutral greys.
- **Graphite** (`graphite`): the ink itself as the accent.
- **Ember** (`ember`): an orange on warm neutrals.
- **Iris** (`iris`): a purple on cool greys.
- **Lagoon** (`lagoon`): a cyan on slate greys.
- **Berry** (`berry`): a magenta on zinc greys.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, the accent and the
ground, which a picker draws beside each name (a `MinimalRadioGroup` inside `MinimalFormField(group: true)`, as the
example's settings do). Hand the chosen palette to `MinimalHost(palette:)`; `MinimalThemeData.preset(id,
brightness)` builds a stored id's theme again, and `MinimalThemeData.graphite()` and the others build each by name.

## Make it yours

- **Light and dark.** `MinimalHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A change of palette or brightness eases across.
- **Your own colours.** `MinimalThemeData.from` derives readable label and accent colours from colours you give.
  `MinimalHost(light:, dark:)` takes such themes: the one given stands in for that brightness, and `palette:` builds
  the other. To keep a palette and change it, give the host `customize:`, a function from theme to theme, which
  changes the palette's day and night themes alike while a change of palette still eases across.
- **Density.** `MinimalDensity.standard` (32 px controls, 44 px rows), `.comfortable` (one step tighter) and
  `.compact` (two steps, 28 px controls). `MinimalHost(density:)` sets both brightnesses at every window width; left
  null it is `MinimalDensity.adaptivePlatformDensity`: compact on macOS, Windows and Linux, standard on touch. Density
  never moves the touch floor.
- **Corners.** `MinimalThemeData.shapeScheme` holds the corners every part reads (4, 8, 10, 14 and 18, and round), and
  `MinimalThemeData.shapeLimits` holds each step from square up to the most a control takes before it reads as a pill
  (8, 12, 14, 20 and 24). `MinimalShapes(radius: r).scheme` sets every step from one radius; a small step of zero
  squares off capsules. One part takes its own corners from `MinimalStyle(corners:)`, a `RawCorners` by start and end,
  so they turn right to left; keep a shape the same side to side, and a style's `shape` wins over its `corners`. In
  a joined strip (a segmented button, a button group) they shape the strip's ends. Radios, slider thumbs and avatars
  stay round.
- **Typeface.** `MinimalTypeface.app(sans:, mono:)` sets your fonts in place of the bundled Geist and Geist Mono.
- **One part, or one subtree.** A `MinimalStyle` in `MinimalThemeData.components` styles a part throughout the app,
  and a part's `style:` wins over it; text fields read `fieldStyle`. Each slot is a `WidgetStateProperty`, so hover,
  press and focus can differ. `MinimalTheme(data:)` themes one subtree, `AnimatedMinimalTheme` eases between two, and
  `context.minimalTheme` reads the theme in scope.
- **Measure.** `MinimalScaffold(maxWidth: MinimalLayout.contentWidth(context))` holds the top bar, the body and the
  footer to the page's measure: 840 from `MinimalLayout.expanded` (960 wide), 680 from `MinimalLayout.compact` (600),
  the whole width below. A control that fills its column stops at `MinimalLayout.controlMax` (320) from 600 up.
- **Pages.** Give the app's `ThemeData` `PageTransitionsTheme(builders: minimalPageTransitions)`: a push fades and
  moves 8 px, and the iOS back gesture stays. `MinimalFadeRoute` replaces a page with a fade.

## Good to know

- **Imports.** `package:minimal_ui/minimal_ui.dart` holds every part and re-exports Flutter's widgets and ui_core (the
  `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), so a file of widgets needs no other import.
  `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than `package:flutter/material.dart`,
  which Flutter deprecates after 3.47. Minimal's own glyphs are drawn to sit beside Lucide's: for icons, add lucide_icons_flutter
  and import `package:lucide_icons_flutter/lucide_icons.dart` for `LucideIcons`.
- **The host.** `MinimalHost`, in the app's `builder`, is the one mount: it builds the palette's light and dark
  themes, follows the platform's brightness unless pinned, eases a change, holds the toasts and caps the text scale at
  200%. A `CupertinoApp` (from cupertino_ui) or a bare `WidgetsApp` takes the same `builder:`. Call
  `await minimalLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame
  is set in Geist and Lucide's glyphs; on the web the glyphs otherwise draw as empty boxes until they arrive.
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
  the footer, which docks above a phone's tab bar and at the page's foot beside the sidebar, so the form pushed to
  edit and the form as a destination are one widget. A `MinimalListTile` is one row: `title`, `subtitle`, `meta`
  and a `trailing` tag; `selected` marks the row whose item is open beside the list, and a trailing menu is a stop of
  its own. A row's name is its words and its status tag; an avatar that repeats its title stays out.
- **Row actions.** `MinimalSwipeActions` takes `MinimalSwipeAction`s, each in the full ink unless it says otherwise: a
  delete says `destructive: true` (the danger colour) and takes a bin `icon`. Minimal never guesses it from the word,
  which is "Delete" in one language only. A pointer drags the row open as a finger swipes it, but nothing on screen
  says it slides, so on a desktop give the row a visible action for the same command too: a trailing menu or key.
- **Forms.** `MinimalTextFormField` is the form field: in a `MinimalForm`, `MinimalForm.submit(context)` checks every
  field, shows each error under its field and moves focus to the first, or saves each field and calls `onSubmit`;
  `MinimalForm.reset(context)` puts the fields' text back. `MinimalSelect`, `MinimalCombobox`, `MinimalDatePicker`,
  `MinimalSwitch`, `MinimalCheckbox`, `MinimalRadioGroup`, `MinimalSegmentedButton` and `MinimalSlider` keep their
  own value: they take `value` and `onChanged`, the form's submit and reset pass them by, and the app puts them back
  from its own state, as the example's Cancel does. To make one check itself with the form, stand it in ui_core's
  `RawFormField` and hand it the field's `value`, `errorText` and `didChange`. A field checks itself on submit, then
  as it is edited after a failed one; `autovalidateMode: AutovalidateMode.onUserInteraction` checks it from its first
  edit. With a controller, a field's first value is the controller's text when it was last built, so to clear a form
  after a save, reset it and then clear the controllers. Keep one field style in a form: beside boxed text fields a
  date stands boxed too (`MinimalDatePicker` with `MinimalDatePickerPresentation.field`) and a choice from a list is a
  `MinimalCombobox(requireSelection: true)`; the row controls (`MinimalSelect`, the compact `MinimalDatePicker`, a
  switch row) belong in a form of rows, a settings list in a `MinimalFormSection`. In a column every field takes the
  column's width.
- **Dates.** A date field shows its hint until it has a day, then the day as the app's language writes one in a field
  ("Nov 9, 2026" in English, "9 Nov 2026" in British English: `RawWidgetsLocalizations.formatMediumDate`).
  `MinimalFormat.date` stays the app's own day-first helper.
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
- **Languages and right to left.** Controls follow the reading direction. Give the app `localizationsDelegates:
  [RawWidgetsLocalizations.delegate, MinimalLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and
  `supportedLocales: RawWidgetsLocalizations.supportedLocales`: ui_core's words (Cancel, Search, the calendars' months
  and days, the time pickers) in 30 languages, Minimal's own (status names, composer actions) in English, and
  Material's from material_ui, so no `flutter_localizations` is needed. For Minimal's words in another language,
  extend `MinimalLocalizationsEn` and register `MinimalLocalizations.delegateOf(yourWords)` in its place. Calendars
  take the local first day of the week; time pickers take `use24HourFormat`; format figures and money before handing
  them to the parts. Geist carries Latin; other scripts use Flutter's font fallback.
- **The host library.** `package:minimal_ui/minimal_host.dart` is for a tool that shows Minimal's screens in a frame
  of its own (a preview, a design tool); an app doesn't need it. It keeps to the package's version, as the main
  library does.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. minimal_ui depends on ui_core
^0.9.0 and re-exports it, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with the one
import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Geist and Geist Mono use the SIL Open Font License 1.1. Lucide icons use
the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
