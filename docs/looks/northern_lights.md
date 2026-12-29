# Northern Lights

Flutter controls in neutral greys with coloured light at their edges: it follows the pointer and shows what is chosen, running or in use.

Distinctive: for apps that want to stand out.

## The idea

Everything on the page is a neutral grey, and light lies in the edges. The edge near the pointer opens and shows its colours, and a press sends them along the edge. What is chosen, running or in use is lit from its lower edge.

The colours stand in separate patches with dark between them, so no two edges look the same.

## When to use it

**Use it** for an app that people work in for a while and that should still feel alive, such as a planner, an editor or a tool for developers.

**Use instead:**

- [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md) for the same calm page without coloured light.
- [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md) for an app that should look like science fiction.

## The colours of the light

Six sets come with the package:

- **Boreal** has all the colours of the sky. It is the one an app starts with.
- **Storm** is red and amber with a little violet.
- **Dusk** is blue and violet.
- **Moon** is white.
- **Fjord** is green and teal.
- **Heather** is pink and violet.

Choose one for the app, or give colours of your own. An edge holds eight, and a shorter list repeats:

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

What is wrong stays red with every set.

## Turn the light down

`AuroraEffects` says how much light there is. It has four ready sets: `full` is what an app starts with, `quiet` has half the light and suits pages people read for hours, `line` keeps only the bright line on the edge, and `plain` has none. Set it for the whole app, for one kind of part or for one part. The nearest one wins.

```dart
// The whole app.
AuroraThemeData.dark(
  effects: AuroraEffects.quiet,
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
| `reach` | How far the colours come in from an edge that opens. |
| `rise` | How high the colours of a lit part rise from its lower edge. |
| `falloff` | How fast the colours fade with their depth: 1 is a wide soft haze, 4 a thin glow close to the edge. |
| `drift` | How fast the colours of a running part move. |
| `curtain` | How high the curtain of light over a running panel hangs. |

Without light every state still shows: what is chosen has a brighter face, the main action a solid one, and what is wrong is red. People who ask their system for more contrast get this form whatever the app sets.

## Give the light room

- Let one thing on a page be lit at rest. A page has one main button.
- Mark a card as running only while something runs in it. Its colours drift for as long as it says so.
- Keep the greys neutral when you change them. A tinted grey dulls the light on it.

## Fingers and pointers

A finger has no hover, so on a phone an edge opens where it is pressed. Buttons are 44 high for a finger and 38 for a mouse. A tap reaches at least 44 by 44, also on small parts such as a checkbox or a page dot.

- Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui)
- Source: [packages/northern_lights_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/northern_lights_ui)
- A whole app in it, a team planner: [site/study/northern_lights_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/northern_lights_ui)

## Add the package

```sh
flutter pub add northern_lights_ui
```

The package carries a skill for coding agents: with it an agent picks the right parts, writes their names as they are and keeps to the look.

```sh
dart run skills@ get --skill northern-lights-ui-screens
```

In an app with no folder of your agent yet, add `--agent claude`, `cursor`, `codex` or another the command lists.

## First app

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    title: 'Hello',
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: AuroraButton.primary(
          onPressed: () => showAuroraToast(
            context,
            const Text('Saved'),
          ),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/default.md): Flutter controls in neutral greys with coloured light at their edges: it follows the pointer and shows what is chosen, running or in use.
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/quiet.md): A hazy night: half the light, no curtains and little drift.
- [Line](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/line.md): Light in the line alone, with nothing rising from it.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/northern_lights/plain.md): A night without lights.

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

The text of each, with its code in Northern Lights, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/northern_lights.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
