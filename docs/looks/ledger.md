# Ledger

A Flutter design system kept in ink: warm paper, ink rules where other design systems draw boxes, dot leaders, engraved figures and mono amounts, in light and dark mode.

Distinctive: for apps that want to stand out.

- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui)
- Source: [packages/ledger_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/ledger_ui)
- A whole app in it, a team planner: [site/study/ledger_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/ledger_ui)

## Add the package

```sh
flutter pub add ledger_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill ledger-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:ledger_ui/ledger_ui.dart';

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: LedgerScreen(
      topBar: LedgerTopBar(
        title: Text('Books'),
      ),
      body: LedgerRows(
        children: [
          LedgerRow(title: Text('Stoner')),
        ],
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own. The others are Dart code to copy into the app: [`presets/ledger_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/code/presets/ledger_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/default.md): A Flutter design system kept in ink: warm paper, ink rules where other design systems draw boxes, dot leaders, engraved figures and mono amounts, in light and dark mode.
- [Accountant's ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/accountant.md): A bound ledger: feint-ruled buff paper with the red margin rule, the book's serif over mono figures, totals ruled and underlined twice, square corners on its buttons, segments, fields, tags and links, a step closer, small square choices, a box stamp.
- [Till roll](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/till.md): A shop receipt: thermal paper in mono throughout, dash leaders, pinked tear lines, a worn square-set stamp, compact square buttons 36 tall, choices 16, flat slips.
- [Banknote](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/banknote.md): An engraved note: laid paper, waved guilloche, an oval stamp, deckled tear lines, the roundest corners, roomy controls and choices 24 across, deeper shadows.
- [Plain finance](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/plain.md): A finance tool: white paper, one sans face, no leaders or rules over totals, straight tear lines, a square-set stamp, taller rounded buttons, rounded segments, fields and links, choices 22 across, squared tags.
- [Parcel](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/parcel.md): A parcel in brown paper: kraft pages and paler slips, typewritten labels, fields and buttons under serif headings, dash leaders, a worn box stamp, torn tear lines and squared corners.

Accountant's ledger, as an example:

```dart
import 'package:ledger_ui/ledger_ui.dart';

import 'presets/ledger_presets.dart'
    as preset;

LedgerThemeData themeFor(
  Brightness brightness,
) => preset.accountantStyle(
  preset.accountantColors(brightness),
);

void main() => runApp(
  LedgerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    currency: 'USD',
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Parcel, after [Ephemera’s Kraft theme](https://ephemera.kerrshift.com) (MIT)

## Palettes

Quire, Terracotta, Indigo, Verdigris, Carbon, Prussian. Quire is Ledger’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/code/palettes.dart), to copy into the app. Parcel has palettes of its own instead, in the same file as the style.

Terracotta, as an example:

```dart
import 'package:ledger_ui/ledger_ui.dart';

import 'palettes.dart' as palettes;

LedgerThemeData themeFor(
  Brightness brightness,
) => palettes.ledgerPaletteTheme(
  'terracotta',
  brightness,
);

void main() => runApp(
  LedgerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    currency: 'USD',
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Ledger, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/ledger.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Ledger

- [LedgerSeal](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerSeal-class.html): A milled stamp, pressed slightly off square.
- [LedgerMonthRule](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerMonthRule-class.html): The dark rule where a register runs back into an earlier month.
