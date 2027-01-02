# Polariscope

A design system for Flutter that looks like clear plastic with bands of rainbow colour in it, which bend and grow when it is pressed. You see such colours in clear plastic between two polarising filters. Labels are on the clear middle, where they are easy to read. It suits an app to play with, such as music, a puzzle or an exhibition.

Themed: for apps with a creative or fun theme.

- Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui)
- Source: [packages/polariscope_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/polariscope_ui)
- A whole app in it, a team planner: [site/study/polariscope_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/polariscope_ui)

## Add the package

```sh
flutter pub add polariscope_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill polariscope-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(
  const PolariscopeApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const PolariscopeAppBar(
            title: Text('Books'),
          ),
          const PolariscopeListTile(
            title: Text('Middlemarch'),
          ),
          PolariscopeButton.primary(
            onPressed: () =>
                showPolariscopeToast(
                  context,
                  const Text('Added'),
                ),
            child: const Text('Add a book'),
          ),
        ],
      );
}
```

## Build an app

`PolariscopeApp` takes the place of `MaterialApp`; for a router there is `PolariscopeApp.router`. To keep your `MaterialApp`, put a `PolariscopeHost` in its `builder:`.

`PolariscopeScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. With `PolariscopeScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

There is no component for a whole page: put a `PolariscopeAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form.

On the web the first frame waits, for three seconds at most, until the shader is ready.

## Change the bands

`PolariscopeEffects.vivid`, `standard`, `quiet` and `plain` go from the most colour to none. `PolariscopeBands` sets the bands that show before anything is pressed:

```dart
PolariscopeThemeData.light(
  effects: PolariscopeEffects.standard.copyWith(
    bands: const PolariscopeBands(
      strength: 0.4,
      cover: 0.4,
    ),
  ),
)
```

| Value | What it changes |
| --- | --- |
| `strength` | How strong the colours are. |
| `cover` | How much of a surface they cover. |
| `width` | How wide a band is. |
| `colors` | How many colours they go through. |
| `shift` | How far they move with the mouse or as the page scrolls. |
| `drift` | How fast they move by themselves. |

`asStyle()` makes a `style` of either of them, for one component or, in the theme, for all of its kind:

```dart
PolariscopeButton(
  style: PolariscopeBands.rich.asStyle(),
  onPressed: start,
  child: const Text('Start'),
)
```

What is on a card shares the card's bands. To draw it with its own, put it in a `PolariscopeMergeScope` with `PolariscopeMerge.separate`.

## Change the colours

The plastic is clear. `dye` colours the main button, what is chosen, links and the focus:

```dart
PolariscopeApp(
  theme: PolariscopeThemeData.light(
    dye: PolariscopeDye.amber,
  ),
  darkTheme: PolariscopeThemeData.dark(
    dye: PolariscopeDye.amber,
  ),
  home: const HomePage(),
)
```

`PolariscopeDye.blue` is ready too, and `PolariscopeDye(color)` takes any colour. `PolariscopeThemeData.from` makes a theme from a `key` colour for the main action.

## Change the rest

`PolariscopeDensity.compact` as the theme's `density` makes controls lower, and `motion` sets how fast the bands follow a press.

## On a computer, a tablet and a phone

There is no setting for the device: buttons are 40 high and fields 46 everywhere, which suits a mouse and a finger.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `PolariscopeCard` draws the plastic, whose coloured bands move by themselves when the button round it is hovered or pressed. Pass the keyboard focus on to it.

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
    final theme = PolariscopeTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return PolariscopeCard(
          focused: states.contains(WidgetState.focused),
          style: PolariscopeStyle(
            backgroundColor: WidgetStatePropertyAll(on ? c.key : c.plate),
          ),
          child: Text(
            seat,
            style: theme.textTheme.heading.copyWith(
              color: off
                  ? c.annealedInk
                  : on
                  ? c.onKey
                  : c.ink,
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
- The bands of a focused control become calm and take one colour.
- With Reduce Motion the bands stay still.
- The area that takes a tap is at least 32 by 32. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` around the app.

In a widget test that draws text, load the fonts first: `setUpAll(polariscopeLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/polariscope_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/code/presets/polariscope_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/polariscope/default.md)
- [Vivid](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/polariscope/vivid.md): The most colour: a press goes through many bands, from yellow to pale green and pink.
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/polariscope/quiet.md): Fewer and softer bands of colour.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/polariscope/plain.md): Greys in place of the rainbow colours. Outlines and a press still show.
- [Amber](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/polariscope/amber.md): Amber for the main button, what is selected and the focus, with calm bands.

Vivid, as an example:

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

PolariscopeThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? PolariscopeThemeData.dark(
        effects: PolariscopeEffects.vivid,
      )
    : PolariscopeThemeData.light(
        effects: PolariscopeEffects.vivid,
      );

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Analyser, Sodium, Cobalt, Jade, Violet, Graphite. Analyser is Polariscope’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/code/palettes.dart), to copy into the app.

Sodium, as an example:

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

import 'palettes.dart' as palettes;

PolariscopeThemeData themeFor(
  Brightness brightness,
) => palettes.polariscopePalettes
    .firstWhere((p) => p.id == 'sodium')
    .theme(brightness);

void main() => runApp(
  PolariscopeApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Polariscope, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/polariscope.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
