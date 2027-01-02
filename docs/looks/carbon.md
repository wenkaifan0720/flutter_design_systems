# IBM Carbon

A design system for Flutter based on IBM's Carbon: square grey surfaces, thin lines, IBM Plex, and blue buttons and links. It follows Carbon v11: its four themes, sizes, spacing and icons. It suits software for work, such as an admin page, a dashboard or a tool with large tables.

General: for apps that follow an established design language.

Not affiliated with or endorsed by IBM.

- Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui)
- Source: [packages/carbon_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/carbon_ui)
- A whole app in it, a team planner: [site/study/carbon_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/carbon_ui)

## Add the package

```sh
flutter pub add carbon_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill carbon-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:carbon_ui/carbon_ui.dart';

void main() => runApp(
  const CarbonApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      CarbonScreen(
        topBar: const CarbonAppBar(
          title: Text('Books'),
        ),
        body: const CarbonListTile(
          title: Text('Middlemarch'),
        ),
        footer: CarbonButton.primary(
          onPressed: () => showCarbonToast(
            context,
            'Added',
          ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`CarbonApp` takes the place of `MaterialApp`; for a router there is `CarbonApp.router`. To keep your `MaterialApp`, put a `CarbonHost` in its `builder:`.

`CarbonScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in Carbon's side navigation from 1024. With `CarbonScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `CarbonScreen`. Its body scrolls by itself; give a form `maxWidth: 760`. Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Carbon's names in Flutter

Most components have Carbon's name. These have the name that Flutter developers look for:

| In Carbon | Here |
| --- | --- |
| Text input | `CarbonTextField` |
| Dropdown | `CarbonSelect` |
| Toggle | `CarbonSwitch` |
| Content switcher | `CarbonSegmentedButton` |
| Modal | `CarbonDialog` |
| Contained list | `CarbonListGroup` |
| Tile | `CarbonCard` |
| Ghost button | `CarbonButton.text` |
| UI shell | `CarbonAppBar` and `CarbonSideNavigation` |

Carbon has nothing for a phone's bottom navigation, sheets, swipe actions, wheel pickers or pull to refresh. Those are drawn with its colours and sizes.

## Themes and layers

The themes are `CarbonThemeData.white()`, `g10()`, `g90()` and `g100()`. An app has White in light mode and Gray 100 in dark mode unless you choose others.

A card, a list, a dialog and a menu are one layer above the page, and a field in them changes its colour by itself. `CarbonLayer` does that for something of your own.

## Change the colours

`primary` changes buttons, links, the focus and what is chosen, and keeps Carbon's greys:

```dart
CarbonApp(
  theme: CarbonThemeData.from(
    primary: const Color(0xFF8A3FFC),
    brightness: Brightness.light,
  ),
  darkTheme: CarbonThemeData.from(
    primary: const Color(0xFFA56EFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`CarbonColors` has every colour under its Carbon name, such as `layer01` or `textPrimary`.

## Change the rest

`metrics` holds the heights of buttons, fields, tags and tabs, `motion` how things move and `glyphs` the icons. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
CarbonThemeData.white().copyWith(
  metrics: CarbonMetrics.standard.copyWith(
    buttonHeight: 40,
  ),
  motion: CarbonMotion.off,
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:carbon_ui/carbon_parts.dart`.

## On a computer, a tablet and a phone

On a computer fields are 40 high and text is 14. On a phone and a tablet fields are 48 high and text is 16. That comes by itself, and a window narrower than 600 on a computer has the larger ones too. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
CarbonApp(
  device: CarbonDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `CarbonDensity.comfortable`, sets the sizes whatever the device is. With `CarbonDevice.adaptive(context)` a narrow window on a computer keeps a computer's sizes, and a phone's browser is a phone. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CarbonFrame` draws the background and the lines and fades to new ones by itself, and `CarbonFocusBorder` draws the focus border. For what else moves, `theme.motion` has Carbon's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = CarbonTheme.of(context), c = theme.colors;
    final layer = CarbonLayer.levelOf(context) + 1;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final over = states.contains(WidgetState.hovered);
        return CarbonFocusBorder(
          shown: states.contains(WidgetState.focused),
          child: CarbonFrame(
            decoration: CarbonDecoration(
              fill: over && !off ? c.layerHoverAt(layer) : c.layerAt(layer),
              edge: chosen && !off ? c.borderInverse : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                seat,
                style: theme.textTheme.bodyCompact02.copyWith(
                  color: off ? c.textDisabled : c.textPrimary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A blue border inside the control shows the focus.
- Controls have the same size on a touch screen as with a mouse, as in Carbon. `RawTapTargetScope` makes the area that takes a tap larger.

In a widget test that draws text, load the fonts first: `setUpAll(carbonLoadFonts)`.

## Style presets

White is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/carbon_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon/code/presets/carbon_presets.dart). Each link leads to one of them.

- [White](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/default.md)
- [Gray 10](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/g10.md): Carbon’s Gray 10: white cards on a light grey page.
- [Gray 90](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/g90.md): Carbon’s Gray 90: a dark grey page with lighter cards.
- [Gray 100](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/carbon/g100.md): Carbon’s Gray 100: the darkest page.

Gray 10, as an example:

```dart
import 'package:carbon_ui/carbon_ui.dart';

import 'presets/carbon_presets.dart'
    as preset;

CarbonThemeData themeFor(
  Brightness brightness,
) => CarbonThemeData(
  colors: preset.g10Palette(brightness),
);

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Blue, Purple, Cyan, Teal, Magenta, Cool gray. Blue is IBM Carbon’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon/code/palettes.dart), to copy into the app.

Purple, as an example:

```dart
import 'package:carbon_ui/carbon_ui.dart';

import 'palettes.dart' as palettes;

CarbonThemeData themeFor(
  Brightness brightness,
) => CarbonThemeData(
  colors: palettes.purple.colors(
    CarbonColors.of(brightness),
  ),
);

void main() => runApp(
  CarbonApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in IBM Carbon, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/carbon.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `filter-editor`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `data-grid`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in IBM Carbon

- [CarbonLayer](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonLayer-class.html): Sets how many layers above the page `child` is, which gives backgrounds their colour: a field on a card has another grey than one on the page.
- [CarbonFocusBorder](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonFocusBorder-class.html): Carbon's focus border, just inside `child`, while `shown`.
