# Northern Lights

A design system for Flutter in neutral greys with coloured light at the edges, which follows the pointer and shows what is chosen or running. The light has several colours, with dark gaps between them. It suits an app that people work in for a while, such as a planner, an editor or a tool for developers.

Distinctive: for apps that want to stand out.

- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui)
- Source: [packages/northern_lights_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/northern_lights_ui)
- A whole app in it, a team planner: [site/study/northern_lights_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/northern_lights_ui)

## Add the package

```sh
flutter pub add northern_lights_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill northern-lights-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  const AuroraApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const AuroraAppBar(
            title: Text('Books'),
          ),
          const AuroraListGroup(
            children: [
              AuroraListTile(
                title: Text('Middlemarch'),
              ),
            ],
          ),
          AuroraButton.primary(
            onPressed: () =>
                showAuroraToast(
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

`AuroraApp` takes the place of `MaterialApp`; for a router there is `AuroraApp.router`. To keep your `MaterialApp`, put an `AuroraHost` in its `builder:`.

`AuroraScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, in a rail on a tablet and in a column with names on a desktop. With `AuroraScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

There is no component for a whole page: put an `AuroraAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form. `AuroraTextField` takes part in Flutter's `Form`.

## The colours of the light

Six sets come with the package:

- **Boreal** has all the colours of the sky. It is the one an app starts with.
- **Storm** is red and amber with a little violet.
- **Dusk** is blue and violet.
- **Moon** is white.
- **Fjord** is green and teal.
- **Heather** is pink and violet.

Choose one for the app, or give colours of your own. An edge has eight colours, and a shorter list repeats:

```dart
AuroraThemeData.dark(lights: AuroraLights.fjord)

AuroraThemeData.dark(
  lights: AuroraLights.from(const [
    Color(0xFFFFB020),
    Color(0xFFFF5C7A),
    Color(0xFF5B8CFF),
  ]),
)
```

Errors stay red with every set.

## Turn the light down

`AuroraEffects` says how much light there is. It has four ready sets: `full` is what an app starts with, `quiet` has half the light and suits pages people read for hours, `line` keeps only the bright line on the edge, and `plain` has none. Set it for the whole app, for one kind of component or for one. The nearest one wins.

```dart
// The whole app.
AuroraApp(
  effects: AuroraEffects.quiet,
  home: const HomePage(),
)

// Every switch.
AuroraThemeData.dark(
  switchStyle: AuroraEffects.plain.asStyle(),
)

// One button.
AuroraButton.primary(
  style: const AuroraEffects(
    light: 0.5,
  ).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

A set of your own changes only the values it gives:

| Value | What it changes |
| --- | --- |
| `light` | How bright the light is: 1 as designed, 0 none. |
| `reach` | How far the colours come in from an edge under the mouse. |
| `rise` | How high the colours rise from the lower edge of something lit. |
| `falloff` | How fast the colours fade with their depth: 1 is a wide soft haze, 4 a thin glow close to the edge. |
| `drift` | How fast the colours move on a card that is marked as running. |
| `curtain` | How high the light over a running panel is. |

Without light every state still shows: what is chosen is brighter, the main button is solid and an error is red. People who ask their system for more contrast get no light, whatever the app sets.

## Give the light room

- Let one thing on a page be lit all the time. A page has one main button.
- Mark a card as running only while something runs in it. Its colours move for as long as it says so.
- Keep the greys neutral when you change them. A tinted grey dulls the light on it.

## Touch and mouse

With a mouse the light comes to the edge that you point at, and on a touch screen to the edge that you press. A tap reaches at least 44 by 44, also on something small such as a checkbox.

## On a computer, a tablet and a phone

On a computer buttons are 38 high and fields 42. On a phone and a tablet buttons are 44 high and fields 46. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
AuroraApp(
  device: AuroraDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AuroraSurface` draws the box that an `AuroraFace` describes, and its light answers by itself to the states you pass on.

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
    final theme = AuroraTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return AuroraSurface(
          face: AuroraFace(
            fill: on
                ? c.lit
                : states.contains(WidgetState.hovered)
                ? c.raisedOver
                : c.raised,
            flare: on ? const AuroraFlare() : null,
            line: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          states: states,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off ? c.inkOff : c.ink,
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

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. `RawWidgetsLocalizations` comes with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A line of light on the edge shows the focus.
- With Reduce Motion the light doesn't move.

In a widget test that draws text, load the fonts first: `setUpAll(auroraLoadFonts)`.

## Style presets

Default is how the package looks without a preset.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/default.md)
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/quiet.md): The coloured light on the edges is half as strong and moves less.
- [Line](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/line.md): Only the thin bright line on the edges, without the colours that rise from it.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/plain.md): No coloured light at all.

Quiet, as an example:

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(
      effects: AuroraEffects.quiet,
    ),
    darkTheme: AuroraThemeData.dark(
      effects: AuroraEffects.quiet,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Boreal, Storm, Dusk, Fjord, Heather, Moon. Boreal is Northern Lights’ own. The others come with the package too.

Storm, as an example:

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    theme: AuroraThemeData.light(
      lights: AuroraLights.storm,
    ),
    darkTheme: AuroraThemeData.dark(
      lights: AuroraLights.storm,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Northern Lights, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/northern_lights.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
