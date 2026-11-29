# keycap_ui

Keycap is a design system for Flutter that draws an app's controls as keycaps on a mechanical keyboard: sculpted keys
that travel down when pressed, choices that latch, and lists and fields in wells cut into the case, across a full kit
of navigation, forms, lists, overlays and charts, in six colourways by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/desktop_light.webp" width="72.7%" alt="Keycap on a 1024 × 768 desktop by day: the book list in a well cut into the case beside the open book's form, a cobalt Save key.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/phone_light.webp" width="25.2%" alt="Keycap on a 375 × 812 phone by day: the book list in a well with status tags, above a row of keys for the places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Keycap on a 1024 × 768 desktop by night: the same list and form on a dark keyboard case, legends lit.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/keycap_ui/screenshots/phone_dark.webp" width="25.2%" alt="Keycap on a 375 × 812 phone by night: the book list and the row of place keys on the dark case.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=keycap) · [API
reference](https://pub.dev/documentation/keycap_ui/latest/)

## Install

```sh
flutter pub add keycap_ui material_ui
```

## A first app

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => KeycapHost(child: child!),
    home: const KeycapScreen(
      topBar: KeycapAppBar(title: 'Books'),
      body: KeycapListGroup(children: [KeycapListTile(title: 'Stoner')]),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the six colourways. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Jotter, a notebook built only from Keycap's parts, then every part's page, by day and by night.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `KeycapHost`, `KeycapScaffold` (`.branches`), `KeycapScreen`, `KeycapPage`, `KeycapAppBar`, `KeycapPageTitle`, `KeycapSectionHeader`, `KeycapSplitView`, `KeycapNavigationBar`, `KeycapNavigationRail`, `KeycapSideNavigation`, `KeycapTabBar`, `KeycapMenuBar`, `KeycapToolbar`, `KeycapBreadcrumb`, `KeycapPagination`, `KeycapPageDots`, `KeycapStepProgress`, `showKeycapCommandPalette` |
| Forms | `KeycapButton` (`.modifier`, `.accent`, `.text`), `KeycapIconButton`, `KeycapSplitButton`, `KeycapLink`, `KeycapLegendKey`, `KeycapField`, `KeycapFieldLabel`, `KeycapFieldMessage`, `KeycapTextField`, `KeycapPasswordField`, `KeycapSearchField`, `KeycapOtpField`, `KeycapInputGroup`, `KeycapCombobox`, `KeycapTagInput`, `KeycapSelect`, `KeycapCheckbox`, `KeycapRadioGroup`, `KeycapSwitch`, `KeycapSwitchListTile`, `KeycapSegmentedButton`, `KeycapToggleGroup`, `KeycapChip`, `KeycapSlider`, `KeycapRangeSlider`, `KeycapStepper`, `KeycapRating`, `KeycapWheelPicker`, `KeycapColorPicker`, `KeycapDropZone`, `KeycapDatePicker`, `KeycapDateRangePicker`, `KeycapTimePicker`, `KeycapCalendar` |
| Lists and data | `KeycapListGroup`, `KeycapListTile`, `KeycapSwipeActions`, `KeycapReorderableList`, `KeycapTable`, `KeycapDataTable`, `KeycapDescriptionList`, `KeycapTree`, `KeycapCard`, `KeycapWell`, `KeycapPanel`, `KeycapCap`, `KeycapDisclosure`, `KeycapDivider`, `KeycapMedia`, `KeycapCarousel`, `KeycapScrollArea`, `KeycapRefresh`, `KeycapAvatar`, `KeycapAvatarGroup`, `KeycapKbd` |
| Overlays | `KeycapDialog`, `showKeycapDialog`, `showKeycapBottomSheet`, `showKeycapSideSheet`, `showKeycapActionSheet`, `KeycapMenu`, `KeycapContextMenu`, `KeycapPopover`, `KeycapHoverCard`, `KeycapTooltip` |
| Feedback | `showKeycapToast`, `KeycapTag`, `KeycapBadge`, `KeycapBanner`, `KeycapStatusView`, `KeycapEmptyState`, `KeycapProgressBar`, `KeycapSpinner`, `KeycapSkeleton`, `KeycapMeter`, `KeycapTimeline` |
| Charts | `KeycapLineChart`, `KeycapBarChart`, `KeycapAreaChart`, `KeycapDonutChart`, `KeycapSparkline` |

## Palettes

`KeycapThemeData.palettes` holds six colourways, each by day and by night:

- **Classic** (`classic`, the default): cool grey alphas (the letter keys), slate modifiers and a cobalt key.
- **Retro** (`retro`): beige alphas, warm grey modifiers and an amber key.
- **Sage** (`sage`): a sage keyboard and a green key.
- **Rose** (`rose`): blush alphas, mauve modifiers and a rose key.
- **Lilac** (`lilac`): lilac alphas and a violet key.
- **Ocean** (`ocean`): sea-grey alphas and a teal key.

Each is the classic keyboard's plastics at the same tones in another hue, so every legend reads as it does in Classic.
Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, its accent key, a
modifier and an alpha, which a picker draws beside each name (a `KeycapListTile` a colourway, as the example's
settings do). Hand the chosen one to `KeycapHost(palette:)`; `KeycapThemeData.preset(id, brightness)` builds a stored
id's theme again, and an unknown id gives Classic. The status tones (info, success, warning, danger) stay apart from
one another in every colourway, and a note's ink stays apart from the accent's words, so a note never reads as a link
or a choice; in Sage, whose key is green, a success shares the key's hue.

## Make it yours

- **Light and dark.** `KeycapHost(brightness:)` left null follows the platform; `Brightness.light` or
  `Brightness.dark` pins it. A new brightness or colourway moves on a calm spring: every colour eases to it.
- **Your own colours.** `KeycapThemeData.from(brightness:, accent:, alpha:)` moulds the accent key (and the letter
  keys) in your colours and keeps every legend readable; `fontFamily:` sets another face. Give `KeycapHost` such
  themes as `theme` and `darkTheme`.
- **Density.** `RawDensity.standard` (48 px keys), `.comfortable` (44) and `.compact` (40); `KeycapDensity` is the
  same type under Keycap's name. `KeycapHost(density:)` sets it beside `palette` for the themes the host builds; a
  `theme` or `darkTheme` you give keeps its own, and `KeycapThemeData.light(density:)` and its kin take it too. Left
  null it follows the platform, as `VisualDensity.adaptivePlatformDensity` does. Every tap target stays at 40 by 40.
- **Corners.** Fixed: a keycap's profile is the look, so a style's `corners` leaves a part's corners as they are
  (ui_core's `cornerFreedom: fixed`).
- **One part, or one subtree.** Set a part's defaults on the theme (`buttonStyle`, `selectStyle`, `wellStyle` and
  the rest) or pass a `KeycapStyle` to one control: it sets colours, padding and sizes, while the cap's sculpt, the
  wells and the light stay Keycap's. Each kind of key has its own component theme. `KeycapTheme(data:
  KeycapThemeData.preset('sage', Brightness.dark))` restyles one subtree, and `KeycapTheme.of(context)` reads the
  theme in scope. `KeycapCap`, `KeycapWell` and `KeycapPanel` are public, for a part of your own in the look.
- **Copying a part.** To change a part beyond its style, copy its source into your app, rename it and import
  `package:keycap_ui/keycap_parts.dart`, the shared helpers; use `keycap_ui.dart` everywhere else. The parts library
  serves copied parts and can change between releases.
- **Pages.** Under `KeycapHost`, material_ui's `Theme` carries `keycapPageTransitions`: a pushed page comes a short way
  in from the reading end and settles while the page beneath steps back and dims, and on iOS a page still pops with a
  swipe from the leading edge. A router or a `Navigator.pages` list takes `KeycapPage`.

## Good to know

- **Imports.** `package:keycap_ui/keycap_ui.dart` holds every part and re-exports Flutter's widgets and ui_core
  (`RawForm`, the `Raw*` parts, `RawNamedPalette`, `RawWidgetsLocalizations`), so a page needs no other import.
  `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than `package:flutter/material.dart`. On Flutter 3.50 or later a new project already has material_ui. An app on
  `CupertinoApp` adds cupertino_ui; one on `WidgetsApp` needs only keycap_ui. Keycap's parts draw Lucide's glyphs; for
  others add lucide_icons_flutter and pass `LucideIcons` where a part takes an `IconData`.
- **The host.** `KeycapHost`, in the app's `builder`, is the one mount: Keycap's theme by day and by night, the
  colourway and the toasts. Dialogs and sheets need no mount of their own: each rises on the navigator's overlay in
  the theme it was raised in. A `CupertinoApp` or a `WidgetsApp` takes the same `builder:`. Call
  `await keycapLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the web never
  shows Rubik's fallback.
- **The shell.** `KeycapScaffold` puts its destinations (`KeycapDestination`s) in a row of keys at a phone's foot, in
  a rail down the start from 600 wide and in a side column from 1024, with the app's `header` at its head
  (`KeycapScaffold.modeFor` says which); pass the current one in `selectedIndex` and change it in
  `onDestinationSelected`. `KeycapScaffold.branches` keeps a stack for each destination: a pushed page keeps the rail
  or the side column while the phone's row steps away (`hideBarOnPush`), back pops it, and choosing the current
  destination again pops to its first page; `navigatorKeys` pushes onto a destination from outside it or pops it to its
  first page. Each branch's builder makes that destination's first page once; keep app state above the shell. Toasts
  keep clear of the row. A screen reader hears the destinations as tabs, the current one selected.
- **Pages and rows.** A `KeycapScreen` is a top bar, a body in the page's margins as wide as `maxWidth` at most, and
  an optional `footer` of keys on the body's column. A list is a `KeycapListGroup` of rows in a well, a recessed panel
  cut into the case; a `KeycapListTile` pushes its page with Flutter's own route, and the pushed page's bar has its
  way back, as do Escape and the back gesture. A row's name reads its tag: "Piranesi, Susanna Clarke, To read".
  `selected: true` marks the row whose item is open beside the list, and a row's trailing menu keeps its own node.
- **Row actions.** `KeycapSwipeActions` holds a row's commands behind it; confirm a delete in a dialog. A pointer
  drags the row open as a finger swipes it, but nothing on screen says it slides, so on a desktop give the row a
  visible action for the same command too: a trailing menu or key.
- **Keys.** `KeycapButton` is a light key for a neutral action, `.modifier` a darker key for a secondary one,
  `.accent` the coloured key for the screen's main action, `.text` words printed on the case with no key under them,
  and `KeycapIconButton` a square key that latches when `selected`. With `isDestructiveAction: true` the accent key is
  the danger key a confirming dialog ends with; on a page a destructive `KeycapButton` keeps its plastic and prints its
  words in the danger colour. A key that does nothing (`onPressed: null`) stands as a level, matte plate faded toward
  the case, and a coloured key goes neutral first.
- **Forms.** Keycap has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on submit, as
  Flutter's `Form` does with `TextFormField`. `KeycapTextField` takes `validator`, `onSaved` and `autovalidateMode`,
  so the form's validate, save and reset reach it: each error shows under its field, the well's edge turns the danger
  colour, the first wrong field takes focus and a screen reader hears how many need attention; after that the errors
  follow the typing. Pre-fill it with a `controller`. `KeycapSelect`, `KeycapDatePicker`, `KeycapSwitch`,
  `KeycapCheckbox`, `KeycapRadioGroup`, `KeycapSegmentedButton`, `KeycapStepper` and `KeycapSlider` keep their own
  value: they take `value`, `onChanged` and (most) `errorText` from the app's state, the form passes them by, and the
  app puts them back itself, as the example's Cancel does. A control with no field of its own (a switch, a segmented
  row, a stepper) takes its label and help from `KeycapField`, and a switch, a checkbox or a radio keeps its own size
  at the field's start, as Material's do. `autovalidateMode: AutovalidateMode.onUserInteraction` checks a field from
  its first change. To clear a form after a save, call its `reset()` and then clear the controllers. Every field takes
  its column's width.
- **Dates.** `KeycapDatePicker` takes a null day for "not yet", raises the month and writes the day as
  `KeycapFormat.date` does ("Nov 14, 2026" in English).
- **Dialogs and toasts.** A `KeycapDialog` is a panel over the keyboard, its keys at its foot with the main one last;
  they pop the route with the answer, which `showKeycapDialog` returns, and Escape, the barrier and the back gesture
  return null. Focus goes back where it was. `showKeycapToast` says what happened.
- **Labels.** A part's `label` or `labelText` is the words it draws; `semanticLabel` is a name only a screen reader
  hears, and `debugLabel` one only the layout checks use. A few spoken names keep ui_core's: a split key's
  `menuLabel`, a tag input's `deleteLabel`, a range slider's `startLabel` and `endLabel`. A segmented button or a
  toggle group has no label of its own, as Material's `SegmentedButton` has none: `KeycapField(labelText:)` draws one
  over it and names the group with it. A glyph beside words, a tag and a person's monogram grow with the reader's
  text. Words read at WCAG AA on every key, well and panel, by day and by night, in every colourway.
- **Keyboard and focus.** Keyboard focus is the keyboard's own backlight: a band of light round a focused key's foot,
  and a lit band inside a field's well. Tab reaches each control; a radio group, a one-choice segmented button and a
  one-at-a-time toggle group are one Tab stop each, whose arrows choose, as Flutter's `RadioGroup` does. A screen
  reader hears a checkbox, a radio and a switch as Flutter's own, and a latching key as a selected button. Dialogs and
  sheets keep focus inside and give it back to the key that opened them.
- **Touch and motion.** Every control takes at least 40 by 40, for a finger and a pointer alike (ui_core's floor).
  Every key travels on a short, calm spring that settles without a bounce; under Reduce Motion every spring is
  critically damped.
- **Text size.** At 200% text keys and rows grow rather than cut their words.
- **Languages and right to left.** In a right-to-left locale keys, menus, charts and the side column read from the
  right. Give the app `localizationsDelegates: [RawWidgetsLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates]` and `supportedLocales: RawWidgetsLocalizations.supportedLocales`: the
  controls' own words (a pager's "next page", a tag's "remove", a search's "no results") in ui_core's 30 languages, and
  Material's from material_ui, so no `flutter_localizations` is needed; without the delegate they stay English, and
  `DefaultRawWidgetsLocalizations.delegate` is English only. Figures follow the locale: dates, times, number fields,
  chart scales and a meter's percentage write the reader's digits, Arabic-Indic in Arabic.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. keycap_ui depends on ui_core
^0.9.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Rubik uses the SIL Open Font License 1.1. Lucide icons use the ISC license
(with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
