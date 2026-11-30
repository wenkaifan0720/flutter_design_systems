# ledger_ui

Ledger is a design system for Flutter kept in ink on warm paper, like an account book: ruled rows and tables, tabular
amounts, a serif for heads and figures, across a full kit of navigation, forms, money, lists, overlays and charts, by day and by night, in Ledger's own
colours or yours.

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
flutter pub add ledger_ui
```

## A first app

```dart
import 'package:ledger_ui/ledger_ui.dart';

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: LedgerScreen(
      topBar: LedgerTopBar(title: 'Books'),
      body: LedgerRows(children: [LedgerRow(title: 'Stoner')]),
    ),
  ),
);
```

`LedgerApp` is a `WidgetsApp` with Ledger over it: the theme by day or by night, the paper, the body type, the page
motion, the scroll bars and the toasts. `example/lib/main.dart` grows this into Shelf, the app in the pictures: three
destinations, a book list that opens each book beside it on a wide window and on its own page on a phone, a form that
checks its answers and takes a date, a dialog answered, and settings with a palette of its own beside Ledger's. `example/lib/gallery.dart` (`flutter run -t lib/gallery.dart`)
opens Quill, a household ledger with every part on a page of its own.

## What's inside

| Group | Parts |
|---|---|
| App and navigation | `LedgerApp` (`.router`), `LedgerHost`, `LedgerAppShell` (`.branches`), `LedgerNavItem`, `LedgerShellAction`, `LedgerScreen` (`.form`), `LedgerTopBar`, `LedgerBack`, `LedgerNavBar`, `LedgerSideBar`, `LedgerBrandMark`, `LedgerWordmark`, `LedgerAccountMarks`, `LedgerBreadcrumb`, `LedgerTabs`, `LedgerPagination`, `LedgerPageDots`, `LedgerStepProgress`, `LedgerCommandPalette` (`.show`), `LedgerPageRoute`, `LedgerPageTransitions`, `LedgerScrollBehavior` |
| Buttons and choices | `LedgerButton` (`.filled`, `.ink`, `.text`), `LedgerButtonRow`, `LedgerIconButton` (`.outlined`), `LedgerBell`, `LedgerSplitButton`, `LedgerActionBar`, `LedgerQuickActions`, `LedgerRadio`, `LedgerCheckbox`, `LedgerCheck`, `LedgerSwitch`, `LedgerSegmentedControl`, `LedgerToggleGroup`, `LedgerChip`, `LedgerChipRow`, `LedgerFilters`, `LedgerMenu`, `LedgerOption`, `LedgerWays`, `LedgerSuggestion`, `LedgerIconPicker`, `LedgerKbd` |
| Fields | `LedgerTextField`, `LedgerTextArea`, `LedgerPasswordField`, `LedgerSearchField`, `LedgerSearchEntry`, `LedgerCodeField`, `LedgerInputGroup`, `LedgerField`, `LedgerSelect`, `LedgerCombobox`, `LedgerMultiSelect`, `LedgerStepper`, `LedgerCounter`, `LedgerSlider`, `LedgerRangeSlider`, `LedgerDatePicker`, `LedgerDateRangePicker`, `LedgerWeekStrip`, `LedgerFileUpload`, `LedgerComposer` |
| Rows and records | `LedgerSection`, `LedgerHead`, `LedgerMoreLink`, `LedgerRows`, `LedgerRow`, `LedgerKeyValue`, `LedgerFacts`, `LedgerNotes`, `LedgerRecordHead`, `LedgerMonthRule`, `LedgerFlag`, `LedgerSettingRow`, `LedgerToggleRow`, `LedgerNoteRow`, `LedgerSwipeActions`, `LedgerReorderableList`, `LedgerDisclosure`, `LedgerDivider`, `LedgerRegister`, `LedgerDayGroup`, `LedgerTransactionRow`, `LedgerDataTable`, `LedgerTimeline`, `LedgerCarousel`, `LedgerScrollArea`, `LedgerAvatar`, `LedgerAvatarStack`, `LedgerMonogram`, `LedgerMedia` |
| Money | `LedgerAmount`, `LedgerFigure`, `LedgerDelta`, `LedgerLeaderLine`, `LedgerStatementTotal`, `LedgerAllocationRow`, `LedgerBeforeRow`, `LedgerFormat` |
| Paper | `LedgerSlip` (the card), `LedgerSlipHead`, `LedgerSlipBand`, `LedgerStub`, `LedgerReceipt`, `LedgerMemo`, `LedgerMemoSlip`, `LedgerDateTab`, `LedgerDashedFrame`, `LedgerPerforation`, `LedgerGuilloche`, `LedgerGuillocheBand`, `LedgerWatermark`, `LedgerCardChip` |
| Overlays | `LedgerDialog` (`.show`), `LedgerDialogLead`, `LedgerSheet` (`.show`), `LedgerSheetShell`, `LedgerSheetHead`, `LedgerSheetCard`, `LedgerSideSheet` (`.show`), `LedgerActionSheet` (`.show`), `LedgerPopover`, `LedgerTooltip`, `LedgerToast` (`.show`) |
| Feedback | `LedgerBanner`, `LedgerEffect`, `LedgerEffects`, `LedgerEmptyState`, `LedgerLoadingState`, `LedgerErrorState`, `LedgerDoneHead`, `LedgerTag`, `LedgerPill`, `LedgerBadge`, `LedgerSeal`, `LedgerGlyph`, `LedgerSkeleton`, `LedgerGauge`, `LedgerStackBar`, `LedgerProgressBar`, `LedgerProgressRing`, `LedgerPullToRefresh` |
| Charts | `LedgerPieChart`, `LedgerSparkline`, `LedgerMonthBars`, `LedgerDayBars`, `LedgerMonthLine`, `LedgerStepTotal`, `LedgerCumulativeChart`, `LedgerNetWorthChart`, `LedgerGoalChart`, `LedgerChartKey` |
| Theme | `LedgerThemeData`, `LedgerTheme`, `AnimatedLedgerTheme`, `LedgerComponentThemes`, `LedgerStyle`, `LedgerDepth`, `LedgerDensity`, `LedgerSpacing`, `LedgerLayout`, `LedgerMotion`, `LedgerLocalizations`, `LedgerPaletteSwatch` |

`package:ledger_ui/ledger_parts.dart` adds what the parts are drawn with, for a part of your own.

## Colour

Ledger's own book, Quire, is a green seal on warm paper by day and cream ink on a dark paper by lamplight
(`LedgerThemeData.light()` and `.dark()`, the default). An app's own colours start from three:
`LedgerThemeData.from(paper:, ink:, accent:, brightness:)` derives the rest (below). An app that offers a choice of
palettes keeps each as a `RawNamedPalette`: an `id` to store, a `label` to show and its seal and paper by day and
by night. `LedgerThemeData.fromPalette(palette, brightness)` builds its theme (`LedgerThemeData.defaultPalette` is
Quire), and `LedgerPaletteSwatch(palette)` draws it as a picker shows a palette: a slip of its paper, its seal
pressed in the middle, ruled round so it keeps its edge on any paper (the example's settings put one as each
`LedgerRadio`'s `leading`). The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/)
carries five more palettes as code to copy.

## Make it yours

- **Light and dark.** `LedgerApp(brightness:)` (or `LedgerHost`'s) left null follows the device; `Brightness.light`
  or `Brightness.dark` pins it. A change of brightness or theme fades across the paper and the ink.
- **Your own settings.** `theme` and `darkTheme` are used as given, Ledger's own book where one is left out, and
  `density` stands over both; `LedgerThemeData.fromPalette(palette, brightness).copyWith(...)` builds a palette's
  theme with other changes. The window's width changes none of them.
- **Your own colours.** `LedgerThemeData.from(paper:, ink:, accent:, brightness:)` derives the rest from your paper,
  ink and accent, words held to 4.5:1 on every ground; asked for the night, a day book turns to a dark paper in its
  paper's hue with its cream for the ink, and `nightPaper`, `nightInk` and `nightAccent` set the night's own. The
  money colours are `moneyIn` for income, `over` for spending past a limit and `move` for transfers.
- **Your own faces.** `LedgerThemeData.from` takes the app's families as its pubspec names them: `fontFamily` for
  the words, `serifFamily` for heads and figures, `monoFamily` for amounts and capitals, and
  `fontFamilyFallback`; Ledger's sizes, weights and tracking stay. Name them there rather than with a style's
  `copyWith(fontFamily:)`, which keeps Ledger's package on the name and finds no face.
- **Density.** `LedgerDensity.standard` is the touch size (a 48 button, a 52 row), `.comfortable` 4 off each and
  `.compact` 8; the default is compact under a pointer and standard on touch. A tap target stays on the 40 floor at
  every density.
- **Corners.** Ledger's steps are 3, 6, 6, 6 and 12, and what the hand holds (a button, a chip, a field, a search) is
  round at any height. The theme's `shapeScheme` (a `RawShapeScheme` of `RawCornerScale`) moves each step within a
  band where Ledger still reads as paper, `LedgerThemeData.shapeLimits`: extra small 2 to 5, small 2 to 10, medium 2
  to 12 (a card, a menu, a toast), large 4 to 16 (a sheet, a dialog) and extra large 8 to 16; a value past its band is
  held to its end, with a note in debug builds, and `fullMaxRadius` gives buttons and fields soft corners instead of
  round ends. A style's `corners` (`RawCorners`) sets one part's corners by step, start and end as the text reads, and
  a style's `shape` wins over them, drawn as given. Its rules are ink, so Ledger opens no stroke.
- **Depth.** Ledger's paper lies nearly flat: the shadows a theme gives it are held to `LedgerDepth`'s bands (three
  layers at most, a short drop, a faint ink), `onPage` for a slip and the bars and `overPage` for a sheet, a dialog,
  a menu and a toast. A theme can soften them or take them away, never stand paper higher.
- **One part, or one subtree.** `LedgerThemeData.components` holds app-wide defaults, and a widget's `style:` (a
  `LedgerStyle`) wins over them; buttons, fields, chips, switches, banners and dialogs take styles, while selects,
  sliders, navigation and sheets follow the theme. `LedgerTheme` restyles a subtree (the theme alone: no toasts, no
  paper, no fade), `context.ledgerTheme` reads it and `AnimatedLedgerTheme` moves between two.
- **Copying a part.** Copy a component's file from `lib/src/ledger/`, rename its class and replace its `src/` imports
  with `package:ledger_ui/ledger_parts.dart`, which exports what the components are drawn with and keeps to the
  package's version as the main library does.
- **Pages.** Every route `LedgerApp` pushes takes Ledger's page motion (`LedgerPageRoute`), as does every route a
  `MaterialApp` pushes under `LedgerHost` (`LedgerPageTransitions`).

## Good to know

- **Imports.** `package:ledger_ui/ledger_ui.dart` holds every part and re-exports Flutter's widgets, the text input
  types its fields take (`TextInputType`, `TextInputAction`, `TextCapitalization`) and ui_core (`RawForm`,
  `RawFormField`, `RawNamedPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), so a file of widgets needs no other
  import. Glyphs are widgets, as Flutter's are: Ledger draws Lucide's, so add lucide_icons_flutter and pass
  `LedgerButton.filled('Save', icon: const Icon(LucideIcons.check))`. A part sets its glyph's size and ink, and a
  directional one (a chevron, an arrow) turns in a right-to-left page as Ledger's own do.
- **The app.** `LedgerApp` (`LedgerApp.router` for a go_router) is the one mount: the theme for the brightness in
  force, the paper behind the app, the body type, the page motion, the scroll bars and the toaster `LedgerToast.show`
  needs. An app already on `MaterialApp` puts `LedgerHost(currency: 'USD', child: child!)` in its `builder`
  instead, above the navigator (import `package:material_ui/material_ui.dart` for `MaterialApp`; a new project on
  Flutter 3.50 or later already has it). A `CupertinoApp` takes the host in the same place. Call `await ledgerLoadFonts()` after
  `WidgetsFlutterBinding.ensureInitialized()` and before `runApp` so the first frame is set in Ledger's faces
  (Instrument Serif for heads and figures, Inter Tight for words, IBM Plex Mono for amounts).
- **The shell.** `LedgerAppShell` puts its destinations (`LedgerNavItem(const Icon(LucideIcons.house), 'Home')`) in a tab bar along a phone's foot, a rail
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
- **Forms.** Put a form on a `LedgerScreen.form`, whose column spans up to `LedgerLayout.formMeasure` (640) and gives
  every field its width, with `LedgerSpacing.s24` between them. Give a `LedgerTextField` a `validator` (and
  `onSaved`) and it is a form field as `TextFormField` is, under a `RawForm` or a Material `Form`: a failed
  `submit()` shows every error, focuses the first and rechecks each as it is put right, and `reset()` takes the error
  away but leaves the controller's text, so clear the controllers after it. Without one, a field takes no part in a
  form: check the answers on save, give each problem to its field's `errorText` in words and move the focus to the
  first.
  `LedgerSelect`, `LedgerDatePicker`, `LedgerRadio`, `LedgerCheckbox`, `LedgerSwitch`, `LedgerToggleRow` and
  `LedgerSegmentedControl` keep no value of their own: they take `value` and `onChanged` from the app's state, and
  the app puts them back itself after a save. Every one-of-a-set choice takes them so, as Flutter's `RadioGroup`
  does (`LedgerRadio`'s `groupValue`, `LedgerFilters`, `LedgerMenu`, `LedgerIconPicker`); `LedgerToggleGroup`
  takes a set, one or many, as `SegmentedButton` does. A field that only shows a value, or wraps a control with no label of its own (a
  toggle group, a slider), is a `LedgerField`.
- **Dates.** A `LedgerDatePicker` with a null `value` is an optional date: its line asks for one until it is chosen,
  and `onClear` lets the reader empty it again. `LedgerFormat` writes days, months, clock times and counts in the
  reader's language, through ui_core's `RawWidgetsLocalizations`.
- **Money.** Every amount prints in the app's currency, the ISO 4217 code `LedgerHost(currency:)` takes ('USD',
  'EUR', 'JPY'): the symbol, its place, the digits and separators follow the reader's locale ("1.326,44 €" in
  German), and the yen prints no cents. A register's figures and `LedgerMoney` hang the symbol before the whole in
  every language, so a column of amounts aligns. `LedgerFormat.money(context, amount)` writes one in a sentence.
- **Dialogs and toasts.** `LedgerDialog.show` returns the reader's answer: true for the confirm, false for Cancel,
  null when dismissed (Escape, the scrim, system back). A `LedgerDialogType.destructive` one focuses Cancel first.
  `LedgerToast.show` says what happened for 4 seconds, 10 with its one action (Undo), its time stopping while a
  pointer rests on it or the keys are in it.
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
  them) and Material's from material_ui, so no `flutter_localizations` is needed. Ledger's own words (a chart's
  name for a screen reader, "Pending", "Fetch again") come from `LedgerLocalizations`, English built in: add
  `LedgerLocalizations.delegateOf(words)` with your translation, or pass the part's own text. Your app's labels,
  chart names and prompts are yours to translate. The bundled faces cover Latin; other scripts fall back to the platform's fonts.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. ledger_ui depends on ui_core
^1.0.0 and re-exports it, so `RawForm`, `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts come with
the one import; it builds on material_ui (for `LedgerHost` under a `MaterialApp`), cupertino_ui, lucide_icons_flutter
and intl.

## Licence and notices

The package uses the BSD 3-Clause License. Instrument Serif, Inter Tight and IBM Plex Mono use the SIL Open Font
License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full
notices are in `THIRD_PARTY_NOTICES/`.
