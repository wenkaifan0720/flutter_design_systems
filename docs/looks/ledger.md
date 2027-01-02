# Ledger

A design system for Flutter that looks like an account book: warm paper, thin lines in place of boxes, serif headings and amounts in columns. The most important number of a page is large, and dots lead from a name to its amount. It suits an app with money or records, such as a budget, invoices or a reading list.

Distinctive: for apps that want to stand out.

- Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui)
- Source: [packages/ledger_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/ledger_ui)
- A whole app in it, a team planner: [site/study/ledger_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/ledger_ui)

## Add the package

```sh
flutter pub add ledger_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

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
    home: BooksPage(),
  ),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      LedgerScreen(
        topBar: const LedgerTopBar(
          title: Text('Books'),
        ),
        body: const LedgerRows(
          children: [
            LedgerRow(
              title: Text('Middlemarch'),
            ),
          ],
        ),
        footer: LedgerButton.filled(
          const Text('Add a book'),
          onPressed: () => LedgerToast.show(
            context,
            'Added',
          ),
        ),
      );
}
```

## Build an app

`LedgerApp` takes the place of `MaterialApp`; for a router there is `LedgerApp.router`. To keep your `MaterialApp`, put a `LedgerHost` in its `builder:`.

`LedgerAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a bar at the side from 1024. With `LedgerAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `LedgerScreen`: a top bar, the content and a `footer` for its buttons. Its body scrolls by itself. It is as wide as the window, so keep a page to 1200 with a `ConstrainedBox`. A form is a `LedgerScreen.form`, at most 640 wide.

A `LedgerSection` has a heading over `LedgerRows`.

## Money

`LedgerAmount` is an amount in a row, `LedgerFigure` the large one of a page, and `LedgerLeaderLine` a name and its amount with dots between them. They are written in the app's `currency`, a code such as `'USD'`, `'EUR'` or `'JPY'`, and in the reader's language.

## Change the colours

The paper is warm and the accent green. Give the paper, the text and the accent for light and for dark mode:

```dart
LedgerApp(
  currency: 'EUR',
  theme: LedgerThemeData.from(
    paper: const Color(0xFFF4F1EA),
    text: const Color(0xFF22252B),
    accent: const Color(0xFF2F5D8C),
    brightness: Brightness.light,
  ),
  darkTheme: LedgerThemeData.from(
    paper: const Color(0xFF17191D),
    text: const Color(0xFFECE8DF),
    accent: const Color(0xFF9CC3E6),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`LedgerThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `marks` | What makes the page an account book: its lines, dots and margins. |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall buttons and rows are: `RawDensity.standard`, `comfortable` or `compact`. |
| `typeface` | `LedgerTypeface(sans:, serif:, mono:)`, your own typefaces. |
| `shapeScheme` | How round the corners are. |
| `glyphs` | Your own icons. |
| `motion` | The animations. `LedgerMotion.off` turns them off. |
| `components` | A style for every component of one kind. |

A component's own `style` changes that one:

```dart
LedgerButton(
  const Text('Export'),
  style: const LedgerStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 24),
    ),
  ),
  onPressed: export,
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:ledger_ui/ledger_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high and round buttons 32. On a phone and a tablet controls are 48 high and round buttons 40. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
LedgerApp(
  device: LedgerDevice.mobile,
  currency: 'EUR',
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RawDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`LedgerPressable` makes any widget a button that shows hover, press and the keyboard focus as Ledger's do. `LedgerSurface` takes the style of your box and fades to a new one by itself. For what else moves, `LedgerMotion.of(context)` has Ledger's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

A seat to choose:

```dart
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.chosen,
    this.onPressed,
  });

  final String seat;
  final bool chosen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.ledgerTheme;
    final on = chosen && onPressed != null;
    return LedgerPressable(
      onTap: onPressed,
      selected: chosen,
      child: LedgerSurface(
        style: LedgerSurfaceStyle(
          decoration: BoxDecoration(
            color: on ? theme.textPrimary : theme.surface,
            border: Border.all(color: on ? theme.textPrimary : theme.border),
          ),
          foregroundColor: on
              ? theme.surface
              : onPressed == null
              ? theme.textFaint
              : theme.textPrimary,
        ),
        builder: (context, style, _) => DecoratedBox(
          decoration: style.decoration,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.title.copyWith(color: style.foregroundColor),
            ),
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `LedgerLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<LedgerLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A ring around the control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(ledgerLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/ledger_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/code/presets/ledger_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/default.md)
- [Accountant's ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/accountant.md): Like a bound account book: beige paper with thin lines and a red margin, two lines under every total, and square corners.
- [Till roll](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/till.md): Like a shop receipt: a monospaced typeface, dashes in place of dots, torn edges and compact square buttons.
- [Banknote](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/banknote.md): Like a banknote: fine wave patterns, an oval stamp, the roundest corners, tall controls and deeper shadows.
- [Plain finance](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/plain.md): For a finance app without the account book: white, a sans-serif typeface, no dots from name to amount, and taller round buttons.
- [Parcel](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/ledger/parcel.md): Like a parcel in brown paper: typewriter text under serif headings, dashes in place of dots, torn edges and square corners.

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

- Parcel, based on [Ephemera’s Kraft theme](https://ephemera.kerrshift.com) (MIT)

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

The text of each, with its code in Ledger, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/ledger.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Ledger

- [LedgerSeal](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerSeal-class.html): A stamp with three lines of text, such as for a goal that is reached.
- [LedgerMonthRule](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerMonthRule-class.html): The heading of a month in a `LedgerRegister`.
