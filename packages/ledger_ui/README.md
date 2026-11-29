# ledger_ui

Ledger is a design system for Flutter kept in ink on warm paper, like an account book: ruled rows and tables, tabular
amounts, a serif for heads and figures, across a full kit of navigation, forms, money, lists, overlays and charts, in
six palettes by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/desktop_light.webp" width="72.7%" alt="Ledger on a 1024 × 768 desktop by day: a side bar, the book list ruled in ink on warm paper beside the open book's form under a serif heading.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/phone_light.webp" width="25.2%" alt="Ledger on a 375 × 812 phone by day: the book list in ruled rows on warm paper, above a tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Ledger on a 1024 × 768 desktop by night: the same ruled list and form in cream ink on dark paper.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/phone_dark.webp" width="25.2%" alt="Ledger on a 375 × 812 phone by night: the ruled book list and the tab bar on dark paper.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=ledger) · [API
reference](https://pub.dev/documentation/ledger_ui/latest/)

## Install

```sh
flutter pub add ledger_ui material_ui
```

## A first app

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    builder: (context, child) => LedgerHost(child: child!),
    home: const LedgerScreen(
      topBar: LedgerTopBar(title: 'Books'),
      body: LedgerRows(children: [LedgerRow(title: 'Stoner')]),
    ),
  ),
);
```

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers and takes a date,
a dialog answered, and settings with the six palettes. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Quill, a household ledger with every part on a page of its own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `LedgerHost`, `LedgerAppShell` (`.branches`), `LedgerShellAction`, `LedgerScreen` (`.form`), `LedgerTopBar`, `LedgerNavBar`, `LedgerSideBar`, `LedgerPageTransitions`, `LedgerTabs`, `LedgerPagination`, `LedgerPageDots`, `showLedgerCommandPalette` |
| Forms | `LedgerButton` (`.filled`, `.ink`, `.text`), `LedgerButtonRow`, `LedgerIconButton`, `LedgerSplitButton`, `LedgerActionBar`, `LedgerQuickActions`, `LedgerTextField`, `LedgerTextArea`, `LedgerPasswordField`, `LedgerSearchField`, `LedgerCodeField`, `LedgerInputGroup`, `LedgerField`, `LedgerSelect`, `LedgerCombobox`, `LedgerMultiSelect`, `LedgerStepper`, `LedgerFileUpload`, `LedgerRadio`, `LedgerCheckbox`, `LedgerSwitch`, `LedgerSegmentedControl`, `LedgerToggleGroup`, `LedgerChipRow`, `LedgerFilters`, `LedgerSlider`, `LedgerRangeSlider`, `LedgerIconPicker`, `LedgerDatePicker`, `LedgerDateRangePicker`, `LedgerWeekStrip` |
| Lists and data | `LedgerSection`, `LedgerHead`, `LedgerRows`, `LedgerRow`, `LedgerKeyValue`, `LedgerSettingRow`, `LedgerToggleRow`, `LedgerSwipeActions`, `LedgerReorderableList`, `LedgerDisclosure`, `LedgerDivider`, `LedgerFactColumns`, `LedgerAmount`, `LedgerFigure`, `LedgerDelta`, `LedgerTransactionRow`, `LedgerRegister`, `LedgerDataTable`, `LedgerReceipt`, `LedgerAvatar`, `LedgerMonogram`, `LedgerCarousel`, `LedgerTimeline`, `LedgerScrollArea` |
| Overlays | `LedgerDialog`, `LedgerSheet`, `LedgerSideSheet`, `LedgerActionSheet`, `LedgerPopover`, `LedgerMenu`, `LedgerTooltip` |
| Feedback | `LedgerToast`, `LedgerBanner`, `LedgerEmptyState`, `LedgerTag`, `LedgerPill`, `LedgerBadge`, `LedgerSeal`, `LedgerGlyph`, `LedgerSkeleton`, `LedgerGauge`, `LedgerProgressBar`, `LedgerProgressRing`, `LedgerPullToRefresh` |
| Charts | `LedgerPieChart`, `LedgerSparkline`, `LedgerMonthBars`, `LedgerDayBars`, `LedgerCumulativeChart`, `LedgerNetWorthChart`, `LedgerGoalChart`, `LedgerChartKey` |

## Palettes

`LedgerThemeData.palettes` holds six palettes, each by day and by lamplight:

- **Quire** (`quire`, the default): a green seal on warm paper.
- **Terracotta** (`terracotta`): a brick seal; by day its warnings are a crimson, apart from the brick.
- **Indigo** (`indigo`): a blue seal.
- **Verdigris** (`verdigris`): a teal seal.
- **Carbon** (`carbon`): black on white.
- **Prussian** (`prussian`): blue on an account book's buff.

Each is a `RawNamedPalette`: an `id` to store, a `label` to show and `swatchesFor(brightness)`, its seal's colour and
its paper as they show now, which a picker draws beside each name (the example's settings put the seal as a
`LedgerRadio`'s `leading`). Hand the chosen one to `LedgerHost(palette:)`; `LedgerThemeData.preset(id, brightness)`
builds a stored id's theme again.

## Make it yours

- **Light and dark.** `LedgerHost(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it. A change of brightness or palette fades across the paper and the ink.
- **A palette with your own settings.** `LedgerHost(density:)` stands beside `palette` over the themes by day and by
  night. `theme` and `darkTheme` are used as given, the one left out being the palette's;
  `LedgerThemeData.fromPalette(palette, brightness).copyWith(...)` builds a palette's theme with other changes. The
  window's width changes none of them.
- **Your own colours.** `LedgerThemeData.from(paper:, ink:, accent:, brightness:)` derives the rest from your paper,
  ink and accent, words held to 4.5:1 on every ground; asked for the night, a day book turns to a dark paper in its
  paper's hue with its cream for the ink, and `nightPaper`, `nightInk` and `nightAccent` set the night's own. The
  money colours are `moneyIn` for income, `over` for spending past a limit and `move` for transfers.
- **Density.** `LedgerDensity.standard` is the touch size (a 48 button, a 52 row), `.comfortable` 4 off each and
  `.compact` 8; the default is compact under a pointer and standard on touch. A tap target stays on the 40 floor at
  every density.
- **Corners.** Ledger's steps are 3, 6, 6, 6 and 12, and what the hand holds (a button, a chip, a field, a search) is
  round at any height. The theme's `shapeScheme` (a `RawShapeScheme` of `RawCornerScale`) moves each step within a
  band where Ledger still reads as paper, `LedgerThemeData.shapeLimits`: extra small 2 to 5, small 2 to 10, medium 2
  to 12 (a card, a menu, a toast), large 4 to 16 (a sheet, a dialog) and extra large 8 to 16; a value past its band is
  held to its end, with a note in debug builds, and `fullMaxRadius` gives buttons and fields soft corners instead of
  round ends. A style's `corners` (`RawCorners`) sets one part's corners by step, start and end as the text reads, and
  a style's `shape` wins over them. Its rules are ink and its paper lies flat, so Ledger opens no stroke and no depth.
- **One part, or one subtree.** `LedgerThemeData.components` holds app-wide defaults, and a widget's `style:` (a
  `LedgerStyle`) wins over them; buttons, fields, chips, switches, banners and dialogs take styles, while selects,
  sliders, navigation and sheets follow the theme. `LedgerTheme` restyles a subtree (the theme alone: no toasts, no
  paper, no fade), `context.ledgerTheme` reads it and `AnimatedLedgerTheme` moves between two.
- **Copying a part.** Copy a component's file from `lib/src/ledger/`, rename its class and replace its `src/` imports
  with `package:ledger_ui/ledger_parts.dart`, which exports what the components are drawn with and keeps to the
  package's version as the main library does.
- **Pages.** Under `LedgerHost` every route a `MaterialApp` pushes takes Ledger's page motion
  (`LedgerPageTransitions`).

## Good to know

- **Imports.** `package:ledger_ui/ledger_ui.dart` holds every part and re-exports Flutter's widgets and ui_core
  (`RawForm`, `RawFormField`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so a file of widgets
  needs no other import. `package:material_ui/material_ui.dart` brings `MaterialApp`; import it rather than
  `package:flutter/material.dart`. On Flutter 3.50 or later a new project already has material_ui. Ledger's glyphs are
  Lucide's: labels and glyphs are a `String` and an `IconData` where Flutter would take a widget
  (`LedgerButton.filled('Save', icon: LucideIcons.check)`), so add lucide_icons_flutter for icons of your own.
- **The host.** `LedgerHost`, in the app's `builder` above the navigator, is the one mount: the theme for the
  brightness in force, the paper behind the app, the body type, the page motion and the toaster `LedgerToast.show`
  needs. A `CupertinoApp` or a `WidgetsApp` takes it in the same place. Call `await ledgerLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Ledger's faces
  (Instrument Serif for heads and figures, Inter Tight for words, IBM Plex Mono for amounts).
- **The shell.** `LedgerAppShell` puts its destinations (`LedgerNavItem`s) in a tab bar along a phone's foot, a rail
  from 600 wide and a side bar from 1024, with the app's `brand`; pass the current one in `selectedIndex` and change
  it in `onDestinationSelected`. `LedgerAppShell.branches` keeps each destination's pages: a pushed page stands beside
  the rail or the side bar while a phone's bar steps away, back pops it, and choosing the destination again returns to
  its first page. Arrow keys move between destinations and F6 moves focus between them and the page.
- **Pages and rows.** A `LedgerSection` is a `LedgerHead` over `LedgerRows`, each `LedgerRow` pushing its page with
  Flutter's own route; a pushed page's `LedgerTopBar.backLabel` names the way back (a chevron on a phone, a crumb over
  the title beside the rail). A record's page stands on `LedgerScreen.form`'s column, as a form does, so a desktop
  never sets a name and its value a window apart. A row marks no selection: the open book's form beside the list
  carries its title.
- **Row actions.** `LedgerSwipeActions` holds a row's actions behind it (`LedgerSwipeAction`, a destructive tone for a
  delete); confirm a delete in a dialog. A pointer drags the row open as a finger swipes it, but nothing on screen
  says it slides, so on a desktop give the row a visible action for the same command too: a trailing menu or key (the
  example's open book also has Delete in its bar).
- **Forms.** Ledger's fields are not form fields, so a Material `Form` passes them by. Put a form on a
  `LedgerScreen.form`, whose column spans up to `LedgerLayout.formMeasure` (640) and gives every field its width, with
  `LedgerSpacing.s24` between them; check the answers on save, give each problem to its field's `errorText` in words
  and move the focus to the first. To have a form check itself, wrap a `LedgerTextField` in a `RawFormField` under a
  `RawForm`: its `validator` and `onSaved` then take part when the form's `submit()` checks and saves the fields and
  when its `reset()` puts them back, a failed submit shows every error, focuses the first and rechecks each as it is
  put right, and `reset()` takes the error away but leaves the controller's text, so clear the controllers after it.
  `LedgerSelect`, `LedgerDatePicker`, `LedgerRadio`, `LedgerCheckbox`, `LedgerSwitch`, `LedgerToggleRow` and
  `LedgerSegmentedControl` keep their own value: they take `value` and `onChanged` from the app's state, and the app
  puts them back itself after a save. A field that only shows a value, or wraps a control with no label of its own (a
  toggle group, a slider), is a `LedgerField`.
- **Dates.** A `LedgerDatePicker` with a null `value` is an optional date: its line asks for one until it is chosen,
  and `onClear` lets the reader empty it again. `LedgerFormat` writes dates and times in English and amounts in US
  dollars; `RawWidgetsLocalizations.of(context).formatTimeOfDay` writes a clock time in the reader's language.
- **Dialogs and toasts.** `LedgerDialog.show` returns the reader's answer: true for the confirm, false for Cancel,
  null when dismissed (Escape, the scrim, system back). A `LedgerDialogType.destructive` one focuses Cancel first.
  `LedgerToast.show` says what happened.
- **Labels and keyboard.** A control without words of its own takes a `semanticLabel`. Tab moves between controls,
  Enter or Space presses them and Escape closes overlays; a set of radios, a segmented control or a one-choice toggle
  group is one Tab stop whose arrows choose; selects take arrows, Home, End and type-ahead. Keyboard focus shows as a
  double underline.
- **Touch and text size.** Every target stays at least 40 by 40 (ui_core's floor) at every density. Labels and form
  rows wrap at large text sizes. A page's title wraps between its words, never inside one: a word wider than the
  column sets the title smaller, to three quarters of its size at the least, and a word wider still stands on one line
  cut with an ellipsis. Calendar days scale within their seven columns, and chart keys and rulers scale apart from the
  words inside the plot.
- **Languages and right to left.** The layout follows `Directionality`; money, masked account numbers and step counts
  keep their order right to left, and charts keep their left-to-right time axis. Give the app `localizationsDelegates:
  [RawWidgetsLocalizations.delegate, ...GlobalMaterialLocalizations.delegates]` and `supportedLocales:
  RawWidgetsLocalizations.supportedLocales` for the controls' own words in ui_core's 30 languages (English without
  them) and Material's from material_ui, so no `flutter_localizations` is needed; your app's labels, chart names and
  prompts are yours to translate. The bundled faces cover Latin; other scripts fall back to the platform's fonts.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. ledger_ui depends on ui_core
^0.9.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui, cupertino_ui and lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Instrument Serif, Inter Tight and IBM Plex Mono use the SIL Open Font
License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full
notices are in `THIRD_PARTY_NOTICES/`.
