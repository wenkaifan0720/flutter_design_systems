# ledger_ui

Ledger is a design system for Flutter written on warm paper, like an account book: ruled rows and tables, tabular
amounts, a serif for heads and figures, across a full set of navigation, forms, money, lists, overlays and charts, in
light and dark mode, in Ledger's own colours or yours.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/desktop_light.webp" width="72.7%" alt="Ledger on a 1024 × 768 desktop in light mode: a side bar, the book list ruled on warm paper beside the open book's form under a serif heading.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/phone_light.webp" width="25.2%" alt="Ledger on a 375 × 812 phone in light mode: the book list in ruled rows on warm paper, above a tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Ledger on a 1024 × 768 desktop in dark mode: the same ruled list and form in cream on dark paper.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/ledger_ui/screenshots/phone_dark.webp" width="25.2%" alt="Ledger on a 375 × 812 phone in dark mode: the ruled book list and the tab bar on dark paper.">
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
      topBar: LedgerTopBar(title: Text('Books')),
      body: LedgerRows(children: [LedgerRow(title: Text('Stoner'))]),
    ),
  ),
);
```

`LedgerApp` is a `WidgetsApp` with Ledger over it: the theme in light or dark mode, the paper, the body type, the page
motion, the scroll bars and the toasts.

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, host, app shell, nav item, shell action, screen, top bar, back, nav bar, side bar, brand mark, wordmark, account marks, breadcrumb, tabs, pagination, toolbar and more |
| Buttons and choices | button, button row, icon button, bell, split button, action bar, quick actions, radio, checkbox, check, switch, segmented control, toggle group, chip, chip row, filters, checkbox group and more |
| Fields | text field, text area, password field, search field, search entry, code field, input group, field, select, combobox, multi select, stepper, counter, slider, range slider, date picker, date-time picker, date range field, ruler picker, dial picker and more |
| Rows and records | section, head, more link, rows, row, key value, facts, notes, record head, month rule, flag, setting row, toggle row, note row, swipe actions, reorderable list, accordion, message bubble and more |
| Money | amount, figure, delta, leader line, statement total, allocation row, before row, format |
| Paper | slip, slip head, slip band, stub, receipt, memo, memo slip, date tab, dashed frame, perforation, guilloche, guilloche band, watermark, card chip |
| Overlays | dialog, dialog lead, sheet, sheet shell, sheet head, sheet card, side sheet, action sheet, popover, tooltip, toast, tour |
| Feedback | banner, effect, effects, empty state, loading state, error state, done head, tag, pill, badge, seal, glyph, skeleton, gauge, stack bar, progress bar and more |
| Charts | pie chart, sparkline, month bars, day bars, month line, step total, cumulative chart, net worth chart, goal chart, chart key, scatter chart, heatmap, stat |
| Theme | theme data, theme, animated ledger theme, component themes, style, marks, typeface, density, spacing, layout, motion, localizations, palette swatch |

## Colour

Ledger's own book, Quire, is a green seal on warm paper in light mode and cream writing on a dark paper by lamplight
(`LedgerThemeData.light()` and `.dark()`, the default).

## Make it yours

Every value Ledger draws is open; an app that sets nothing draws Ledger's own book.

- **Light and dark.** `LedgerApp(brightness:)` (or `LedgerHost`'s) left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it.
- **Your own settings.** `theme` and `darkTheme` are used as given, Ledger's own book where one is left out, and
  `density` stands over both.
- **Your own colours.** `LedgerThemeData.from(paper:, ink:, accent:, brightness:)` derives the rest from your paper,
  text colour and accent, each drawn as given.
- **Your own typefaces.** `typeface: LedgerTypeface(sans:, serif:, mono:)`, on `from` or `copyWith`, sets every text
  style again in the app's typefaces.
- **The book's marks.** `LedgerThemeData.marks` sets what makes the paper a ledger.
- **Sizes.** `density` takes any `RawDensity`: `.standard` is the touch size (a 48 button, a 52 row), `.comfortable` 4
  off each and `.compact` 8, and the default is compact under a pointer and standard on touch.
- **Corners.** Ledger's steps are 3, 6, 6, 6 and 12, and what the hand holds (a button, a chip, a field, a search) is
  round at any height.
- **Depth.** Ledger's paper lies nearly flat: an edge and a soft drop under a slip or an overlay.
- **One part, or one subtree.** Every part takes a `style:` (a `LedgerStyle`), which wins over its theme in
  `LedgerThemeData.components`, which wins over Ledger's own, for everything it draws.
- **Glyphs, motion and your own values.** `glyphs` (`RawGlyphs`) swaps any of Ledger's glyphs; `motion`
  (`LedgerMotion`, `LedgerMotion.off` for none) times every change and follows Reduce Motion and `RawMotionScope`.
- **Copying a part.** Copy a component's file from `lib/src/ledger/`, rename its class and replace its `src/` imports
  with `package:ledger_ui/ledger_parts.dart`, which exports what the components are drawn with (`LedgerStyled`,
  `ledgerNested`) and keeps to the package's version as the main library does.

## Good to know

- **Imports.** `package:ledger_ui/ledger_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:ledger_ui/ledger_parts.dart` carries what a part is built
  from, for parts of your own.
- **The app.** `LedgerApp` (`LedgerApp.router` for a go_router) is the one mount.
- **The shell.** `LedgerAppShell` puts its destinations (`LedgerNavItem(const Icon(LucideIcons.house), 'Home')`) in a
  tab bar along a phone's foot, a rail from 600 wide and a side bar from 1024, with the app's `brand`.
- **Pages and rows.** A `LedgerSection` is a `LedgerHead` over `LedgerRows`, each `LedgerRow` pushing its page with
  Flutter's own route.
- **Forms.** Put a form on a `LedgerScreen.form`, whose column spans up to `LedgerLayout.formMeasure` (640) and gives
  every field its width, with `LedgerSpacing.s24` between them.
- **Money.** Every amount prints in the app's currency, the ISO 4217 code `LedgerHost(currency:)` takes ('USD', 'EUR',
  'JPY').
- **Dialogs and toasts.** `LedgerDialog.show` returns the reader's answer: true for the confirm, false for Cancel,
  null when dismissed (Escape, the scrim, system back).
- **Labels and keyboard.** A control without text of its own takes a `semanticLabel`.
- **Touch and text size.** Every target stays at least 40 by 40 (ui_core's minimum) at every density.
- **Languages and right to left.** The layout follows `Directionality`; money, masked account numbers and step counts
  keep their order right to left, and charts keep their left-to-right time axis.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core
^3.5.0, lucide_icons_flutter and intl. An app with Material or Cupertino widgets of its own gives their words
itself, as the 5.0.0 changelog shows.

## Licence and notices

The package uses the BSD 3-Clause License. Instrument Serif, Inter Tight and IBM Plex Mono use the SIL Open Font
License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full
notices are in `THIRD_PARTY_NOTICES/`.
