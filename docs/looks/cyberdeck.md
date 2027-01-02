# Cyberpunk

A cyberpunk design system for Flutter: flat boxes with their corners cut off, thin cyan lines, narrow capitals and one block of yellow. Yellow is for the main action and what is chosen, and dark mode comes first. It suits an app that runs or watches something, such as servers, a fleet or a game.

Themed: for apps with a creative or fun theme.

- Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui)
- Source: [packages/cyberdeck_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/cyberdeck_ui)
- A whole app in it, a team planner: [site/study/cyberdeck_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/cyberdeck_ui)

## Add the package

```sh
flutter pub add cyberdeck_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill cyberdeck-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() => runApp(
  const CyberdeckApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      CyberdeckScreen(
        topBar: const CyberdeckAppBar(
          title: Text('Books'),
        ),
        body: const CyberdeckListTile(
          title: Text('Middlemarch'),
        ),
        footer: CyberdeckButton.primary(
          onPressed: () =>
              showCyberdeckToast(
                context,
                const Text('Added'),
              ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`CyberdeckApp` takes the place of `MaterialApp`; for a router there is `CyberdeckApp.router`. To keep your `MaterialApp`, put a `CyberdeckHost` in its `builder:`.

`CyberdeckScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a column at the side from 1024. With `CyberdeckScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `CyberdeckScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give panels side by side `maxWidth: 1200` and a form 760. Its body scrolls by itself.

Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the colours

`fill` is the yellow of the main button and of what is chosen, `line` the cyan of outlines and the focus:

```dart
CyberdeckApp(
  theme: CyberdeckThemeData.from(
    fill: const Color(0xFF00A86B),
    line: const Color(0xFF5B3FC4),
    brightness: Brightness.light,
  ),
  darkTheme: CyberdeckThemeData.from(
    fill: const Color(0xFF7CFFB2),
    line: const Color(0xFFB49BFF),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`colors.copyWith` changes any other colour.

## Change lines and corners

`CyberdeckThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `cutStyle` | The corners: cut off (`RawCornerStyle.bevel`), `notch`, `step`, `concave`, `round` or `continuous`. |
| `lineStyle` | The edges: `CyberdeckLineStyle.solid`, `dashed`, `doubled`, `brackets`, `rail` or `glow`. |
| `selection` | What is chosen: a block of colour (`CyberdeckSelection.invert`), `underline` or `bracket`. |
| `focusIndicator` | The focus: marks at the corners (`CyberdeckFocus.pips`), `outline`, `bracket` or `none`. |
| `shapeScheme` | How large the cuts and how thick the lines are. |
| `motion` | The animations. `CyberdeckMotion.off` turns them off. |

`typeface` on `CyberdeckThemeData.from` sets your own typeface. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
CyberdeckButton(
  style: CyberdeckButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:cyberdeck_ui/cyberdeck_parts.dart`.

## On a computer, a tablet and a phone

On a computer buttons are 40 high and fields 36. On a phone and a tablet both are 44 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
CyberdeckApp(
  device: CyberdeckDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RawDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `CyberdeckSurface` draws the box with its cut corners, and fades to new colours by itself. For what else moves, `theme.motion` has Cyberpunk's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = CyberdeckTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final down = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        return CyberdeckSurface(
          border: const CyberdeckCutBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          fill: off
              ? c.disabled
              : down
              ? c.focus
              : chosen
              ? c.fill
              : states.contains(WidgetState.hovered)
              ? c.raised
              : c.surface,
          edge: focused ? c.focus : c.edge,
          width: focused ? 2 : 1,
          foreground: off
              ? c.textFaint
              : down
              ? c.onFocus
              : chosen
              ? c.onFill
              : c.text,
          builder: (context, ink) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(color: ink),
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
- Small marks at the corners show the focus, for the keyboard only.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(cyberdeckLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/cyberdeck_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/code/presets/cyberdeck_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/default.md)
- [Quiet ops](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/quiet_ops.md): Calm: small cut corners, a faint grid of dots, and labels that aren’t in capitals.
- [Neon line](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/neon_line.md): Like neon tubes in dark mode: glowing edges, brackets at the corners of cards, and a grid of hexagons under thin lines.
- [Clean room](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/cyberdeck/clean_room.md): Square corners, thicker lines and no patterns over the page.

Quiet ops, as an example:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'presets/cyberdeck_presets.dart'
    as preset;

CyberdeckThemeData themeFor(
  Brightness brightness,
) => preset.quietOpsStyle(
  preset.quietOpsPalette(brightness),
);

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Acid, Ice, Magenta, Toxic, Amber, Flare. Acid is Cyberpunk’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/code/palettes.dart), to copy into the app.

Ice, as an example:

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import 'palettes.dart' as palettes;

CyberdeckThemeData themeFor(
  Brightness brightness,
) => palettes.cyberdeckPreset(
  'ice',
  brightness,
);

void main() => runApp(
  CyberdeckApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Cyberpunk, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/cyberdeck.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Cyberpunk

- [CyberdeckDataFrame](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckDataFrame-class.html): A frame around rows, such as `CyberdeckListTile`s, `CyberdeckSwitchListTile`s or a `CyberdeckRadioGroup`.
- [CyberdeckCutBorder](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCutBorder-class.html): An outline with cut corners, as all components have it.
