# Minimal

A quiet design system for Flutter in the style of shadcn/ui: neutral greys, thin lines in place of boxes, small text and one accent colour. It suits an app that people work in for hours, with lists, tables and forms. Order and weight show what matters most, not frames or colours.

General: for apps that follow an established design language.

- Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui)
- Source: [packages/minimal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/minimal_ui)
- A whole app in it, a team planner: [site/study/minimal_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/minimal_ui)

## Add the package

```sh
flutter pub add minimal_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill minimal-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:minimal_ui/minimal_ui.dart';

void main() => runApp(
  const MinimalApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      MinimalScaffold(
        topBar: const MinimalAppBar(
          title: 'Books',
        ),
        body: const MinimalListTile(
          title: Text('Middlemarch'),
        ),
        footer: MinimalButton(
          onPressed: () =>
              showMinimalSnackBar(
                context,
                'Added',
              ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`MinimalApp` takes the place of `MaterialApp`; for a router there is `MinimalApp.router`. To keep your `MaterialApp`, put a `MinimalHost` in its `builder:`.

`MinimalAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 960. With `branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `MinimalScaffold`: a top bar, the content and a `footer` for its main action. Give the content of a wide window the width of `MinimalLayout.contentWidth(context)`, and a form that of `MinimalLayout.formWidth(context)`.

In a `MinimalForm`, `MinimalForm.submit(context)` checks every `MinimalTextFormField`, shows each error under its field and moves the focus to the first.

## Change the colours

The accent is blue. For your own, make a theme for light and one for dark mode:

```dart
MinimalApp(
  light: MinimalThemeData.from(
    primary: const Color(0xFF2F7D5B),
  ),
  dark: MinimalThemeData.from(
    primary: const Color(0xFF5FB98E),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`MinimalThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls and rows are: `MinimalDensity.standard`, `comfortable` or `compact`. |
| `shapeScheme` | The corners, such as `MinimalShapes(radius: 12).scheme`. |
| `cardTreatment` | Cards: `MinimalCardTreatment.outlined`, `flat`, `inset`, `raised` or `tinted`. |
| `hairline`, `borderWidth`, `focusWidth` | How thick the lines, the borders and the focus ring are. |
| `elevation` | The shadow under menus, dialogs and toasts. `MinimalElevation.none` has none. |
| `typeface`, `glyphs` | Your own typefaces and icons. |
| `motion` | The animations. `MinimalMotion.off` turns them off. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
const round = MinimalStyle(
  borderRadius: WidgetStatePropertyAll(
    BorderRadius.all(Radius.circular(20)),
  ),
);

// One button.
MinimalButton(
  style: round,
  onPressed: save,
  child: const Text('Save'),
)

// Every main button.
MinimalThemeData.standard().copyWith(
  components: const MinimalComponentThemes(
    primaryButton: round,
  ),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:minimal_ui/minimal_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 28 high and rows of a menu 32. On a phone and a tablet controls are 32 high and rows of a menu 40. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
MinimalApp(
  device: MinimalDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `MinimalDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`MinimalPressable` makes any widget a button that shows hover, press and the keyboard focus as Minimal's do. The theme has the colours and corners of the box. For what else moves, `MinimalMotion.of(context)` has the durations and their curve.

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
    final theme = context.minimalTheme, c = theme.colors;
    return MinimalPressable(
      onPressed: onPressed,
      enabled: onPressed != null,
      selected: chosen,
      radius: theme.shapes.corners.medium,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: chosen ? c.primarySubtle : c.card,
          border: Border.all(color: chosen ? c.primary : c.border),
          borderRadius: BorderRadius.circular(theme.shapes.corners.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            seat,
            style: theme.text.label.copyWith(
              color: onPressed == null ? c.textTertiary : c.foreground,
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
- To say one text in other words and keep all others in the user's language, extend `MinimalLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<MinimalLocalizations>` in `localizationsDelegates`.
- Give a button that only has an icon, and any other control without text, a `semanticLabel`.
- A ring in the accent colour shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(minimalLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/minimal_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/presets/minimal_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/default.md)
- [Console](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/console.md): Like a developer’s tool: cyan on blue-grey, the typeface Geist Mono, square corners and small controls.
- [Paper](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/paper.md): A cream page with terracotta as the accent, round corners, tall controls, and space in place of lines between rows.
- [Bento](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/bento.md): White boxes on a grey page, one for each group of rows, without lines, and buttons with round ends.
- [Magazine](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/magazine.md): Like a printed page: large headings in Bodoni Moda, square corners, a lot of space, and fields that are only a line.
- [Flip phone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/flip_phone.md): Like a phone’s menu from 2003: white square boxes with thin dark outlines on lavender, and lime for the second button.
- [Dairy](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/dairy.md): Like a milk carton: headings, labels and buttons in blue on butter yellow, or in butter yellow on dark brown in dark mode.
- [Merge](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/merge.md): Like a code review: lists in boxes with a grey header, an orange line under the selected tab, blue links and one green button.
- [Swiss poster](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/swiss_poster.md): Like a concert poster: very large, heavy letters, the navigation at the side on solid red, and thick lines in place of boxes.
- [Metro map](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/metro_map.md): Like a map of the metro: a thick coloured line runs along every page, and an option looks like a stop on it.
- [Pinboard](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/pinboard.md): Soft boxes the colour of sand on white, without lines, black for the page you are on and a single red.
- [Control room](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/control_room.md): For screens that people watch all day: a dark side, white panels with small corners on grey, and a lot on each page.
- [Data centre](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/data_centre.md): Like the console of a cloud service: a dark bar at the top, white panels with round corners, and blue buttons with round ends.
- [E-reader](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/minimal/e_reader.md): Like an e-reader: a book typeface, dark outlines, no shadows, no animation, and light on dark for what is selected.

Console, as an example:

```dart
import 'package:minimal_ui/minimal_ui.dart';

import 'presets/minimal_presets.dart'
    as preset;

MinimalThemeData themeFor(
  Brightness brightness,
) => preset.consoleStyle(
  preset.consoleColors(brightness),
);

void main() => runApp(
  MinimalApp(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Bento, based on [HeroUI](https://heroui.com) (Apache-2.0)
- Magazine, based on [shadcn/ui’s Sera](https://ui.shadcn.com) (MIT)
- Flip phone, based on [Astryx’s Y2K theme](https://astryx.atmeta.com) (MIT)
- Dairy, based on [Astryx’s Butter theme](https://astryx.atmeta.com) (MIT)
- Merge, based on [GitHub Primer](https://primer.style) (MIT)
- Metro map, based on [Grommet](https://grommet.io) (Apache-2.0)
- Pinboard, based on [Gestalt](https://gestalt.pinterest.systems) (Apache-2.0)
- Control room, based on [Blueprint](https://blueprintjs.com) (Apache-2.0)
- Data centre, based on [Cloudscape](https://cloudscape.design) (Apache-2.0)

- Magazine sets its headings in Bodoni Moda: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/BodoniModa.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/BodoniModa-OFL.txt)).
- Dairy sets its headings in Outfit: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Outfit.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Outfit-OFL.txt)).
- Swiss poster sets everything in Inter Tight: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/InterTight.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/InterTight-OFL.txt)).
- Metro map sets everything in Cabin: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Cabin.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Cabin-OFL.txt)).
- Pinboard sets everything in Plus Jakarta Sans: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/PlusJakartaSans.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/PlusJakartaSans-OFL.txt)).
- Data centre sets everything in Open Sans: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/OpenSans.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/OpenSans-OFL.txt)).
- E-reader sets everything in Literata: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Literata.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/assets/fonts/Literata-OFL.txt)).

## Palettes

Standard, Graphite, Ember, Iris, Lagoon, Berry. Standard is Minimal’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/code/palettes.dart), to copy into the app. Paper, Bento, Magazine, Flip phone, Dairy, Merge, Swiss poster, Metro map, Pinboard, Control room, Data centre and E-reader have palettes of their own instead, in the same file as the style.

Graphite, as an example:

```dart
import 'package:minimal_ui/minimal_ui.dart';

import 'palettes.dart' as palettes;

MinimalThemeData themeFor(
  Brightness brightness,
) => palettes.minimalPaletteTheme(
  'graphite',
  brightness,
);

void main() => runApp(
  MinimalApp(
    light: themeFor(Brightness.light),
    dark: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Minimal, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/minimal.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `text-editor`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `money-field`, `phone-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `filter-editor`, `rating`, `file-upload`, `image-cropper`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `wizard`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `data-grid`, `divider`, `scroll-area`, `resizable-panels`, `docked-panels`, `carousel`, `reorderable-list`, `board`, `schedule`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `drag-and-drop`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `player-controls`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `chart-overview`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Minimal

- [MinimalKitPanel](https://pub.dev/documentation/minimal_ui/latest/minimal_parts/MinimalKitPanel-class.html): The panel of a menu, a popover or a list of options.
- [MinimalCodeBlock](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalCodeBlock-class.html): A block of code, a command or a key, with a button that copies it.
