# Art Deco

An Art Deco design system for Flutter: black lacquer, thin brass lines, stepped corners and letters like those over a grand hotel. One framed card is the showpiece of a page, and the rest are plain rows. It suits an app for an occasion, such as a hotel, a theatre or a wedding.

Distinctive: for apps that want to stand out.

- Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui)
- Source: [packages/lacquer_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/lacquer_ui)
- A whole app in it, a team planner: [site/study/lacquer_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/lacquer_ui)

## Add the package

```sh
flutter pub add lacquer_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill lacquer-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

void main() => runApp(
  const LacquerApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      LacquerScreen(
        topBar: const LacquerAppBar(
          title: Text('Books'),
        ),
        body: const LacquerListTile(
          title: Text('Middlemarch'),
        ),
        footer: LacquerButton.primary(
          onPressed: () => showLacquerToast(
            context,
            'Added',
          ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`LacquerApp` takes the place of `MaterialApp`; for a router there is `LacquerApp.router`. To keep your `MaterialApp`, put a `LacquerHost` in its `builder:`.

`LacquerScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a column at the side from 1024. With `LacquerScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `LacquerScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give a page with two columns `maxWidth: 1200` and a form 640. Its body scrolls by itself.

Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the colours

Dark mode is black lacquer, light mode pale wood, both with brass lines and a red for what is chosen. Take your own:

```dart
LacquerApp(
  theme: LacquerThemeData.from(
    background: const Color(0xFFE3E7EE),
    metal: const Color(0xFF7A6230),
    lacquer: const Color(0xFFA8283A),
    brightness: Brightness.light,
  ),
  darkTheme: LacquerThemeData.from(
    background: const Color(0xFF0D1A3A),
    metal: const Color(0xFFCDAE6A),
    lacquer: const Color(0xFFC23A48),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`LacquerThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `ornament` | How much ornament there is. `LacquerOrnament.full` is the default. |
| `shapeScheme` | The corners and the thickness of the lines. |
| `metrics` | The sizes of buttons, chips, checkboxes and switches. |
| `glyphs` | Your own icons. |
| `motion` | The animations. `LacquerMotion.off` turns them off. |

`text` and `display` on `LacquerThemeData.from` set your own typefaces. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
LacquerButton(
  style: const LacquerStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 32),
    ),
  ),
  onPressed: book,
  child: const Text('Book a table'),
)
```

In a card a button leaves the ornament to the card. To draw it as on the page, put it in a `LacquerMergeScope` with `LacquerMerge.separate`.

To change more, copy a component's source into your app. What it is drawn with is in `package:lacquer_ui/lacquer_parts.dart`.

## On a computer, a tablet and a phone

There is no setting for the device: controls are 44 high everywhere, as they are drawn. On a computer they are only a little narrower.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `LacquerDecoBorder` is the shape with the stepped corners, for a `ShapeDecoration` in the theme's colours. For what else moves, `theme.motion` has Lacquer's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = LacquerTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        return DecoratedBox(
          decoration: ShapeDecoration(
            color: off
                ? c.sunk
                : chosen
                ? c.lacquer
                : states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.pressed)
                ? c.raised
                : c.surface,
            shape: LacquerDecoBorder(
              cut: 8,
              side: BorderSide(
                color: off
                    ? c.line
                    : focused
                    ? c.accent
                    : c.metal,
                width: focused ? 2 : 1,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.textDisabled
                    : chosen
                    ? c.onLacquer
                    : c.text,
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
- A brass line inside the control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(lacquerLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/lacquer_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/presets/lacquer_presets.dart), [`presets/ocean_drive.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/presets/ocean_drive.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/default.md)
- [Salon](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/salon.md): The richest one: dark red lacquer and gold, a pattern around every panel, and everything a little larger.
- [Brand house](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/brand_house.md): Dark green lacquer and gold, with other typefaces, another pattern along the edges and a wider main button.
- [Deco office](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/deco_office.md): For work, with the least ornament: dark grey and silver-grey, plain lines, square corners and no animation.
- [Silver](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/silver.md): Silver in place of brass. In light mode the paper is cool and the main button black, and red is only for what stops or deletes.
- [Ocean Drive](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/lacquer/ocean_drive.md): Like the hotels at Miami Beach: pastel colours in light mode and neon lines in dark mode.

Salon, as an example:

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

import 'presets/lacquer_presets.dart'
    as preset;

LacquerThemeData themeFor(
  Brightness brightness,
) => preset.salon(brightness);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Salon sets its headings in Playfair Display: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay-OFL.txt)).
- Brand house sets its headings in Playfair Display: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PlayfairDisplay-OFL.txt)).
- Brand house sets its words in Inter: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter-OFL.txt)).
- Deco office sets its words in Inter: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/Inter-OFL.txt)).
- Ocean Drive sets its titles and figures in Poiret One: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PoiretOne.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/assets/fonts/PoiretOne-OFL.txt)).

## Palettes

Laque noire, Laque rouge, Coquille, Galuchat, Macassar, Lapis. Laque noire is Art Deco’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/code/palettes.dart), to copy into the app. Ocean Drive has palettes of its own instead, in the same file as the style.

Laque rouge, as an example:

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

import 'palettes.dart' as palettes;

LacquerThemeData themeFor(
  Brightness brightness,
) => palettes.lacquerPreset(
  'rouge',
  brightness,
);

void main() => runApp(
  LacquerApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Art Deco, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/lacquer.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Art Deco

- [LacquerMonogram](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerMonogram-class.html): The first letter of a name in a square, at the start of a row.
- [LacquerSeal](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSeal-class.html): A red mark with an exclamation mark, as at the end of a field with an error.
