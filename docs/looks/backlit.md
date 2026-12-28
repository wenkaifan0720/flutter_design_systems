# Backlit

Flutter controls lit from behind: panels in front of a wall with a lamp behind them, and openings in the wall with the light inside. Dark and light, for phone, web and desktop.

Distinctive: for apps that want to stand out.

## The idea

What people press is a panel that stands a little in front of a wall, with a lamp behind it, so that its light falls on the wall round it. What they fill, such as a field, a slider or a checkbox, is an opening in the wall with light inside. A press pushes the panel to the wall, and its light gets narrow and bright.

Most of a page stays dark. What glows is the chosen place, the main action and what is running.

## When to use it

**Use it** for an app that shows a few things at a time, one of which matters most, such as a timer, a player or the controls of a home.

**Use instead:**

- [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md) for pages full of text, tables and small controls. A light needs empty space round it.
- [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md) for panels over photos or a colourful background. This light needs a plain wall to fall on.
- [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md) for an app that should feel at home on Android.

## The colours of the light

Each light has two colours, one above and one below. Six pairs come with the package:

- **Daylight** is warm above and cool below. It is the one an app starts with.
- **Ember** is warm on both sides.
- **Reef** is green above and blue below.
- **Dusk** is rose above and violet below.
- **Citrus** is yellow above and lime below.
- **Moon** is white.

What is wrong is red and what went well is green, with every pair. Choose one for the app, or give two colours of your own:

```dart
BacklitThemeData.dark(lamps: BacklitLamps.reef)

BacklitThemeData.dark(
  lamps: const BacklitLamps(
    upper: Color(0xFFFFC46B),
    lower: Color(0xFFB48CFF),
  ),
)
```

## Turn the light down

`BacklitEffects` says how much light there is. It has three ready sets: `full` is what an app starts with, `quiet` has less than half the light and keeps it close, and `plain` has none. Set it for the whole app, for one kind of part or for one part. The nearest one wins.

```dart
// The whole app.
BacklitThemeData.dark(
  effects: BacklitEffects.quiet,
)

// Every switch.
BacklitThemeData.dark(
  switchStyle: BacklitEffects.plain.asStyle(),
)

// One button.
BacklitButton.primary(
  style: const BacklitEffects(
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
| `gap` | How far a panel stands from the wall. A small gap makes the light narrow and bright, a large one wide and soft. |
| `reach` | How far the light goes over the wall. |
| `upper`, `lower` | How bright each of the two colours is. |
| `hover` | How much light a pointer brings to the edge it is close to. |
| `press` | How far a press pushes a panel to the wall. |
| `run` | How fast the light runs round a part that is at work. |

Without light every state still shows: what is chosen lies on a raised panel, the main action has a line round it, and what is wrong is red. People who ask their system for more contrast get this form whatever the app sets, with a line round every part and quiet words that are easier to read.

## Give the light room

- Let only a few things glow at a time. A page has one main button.
- Leave at least 12 pixels between a part that glows and what stands beside it.
- Put sections on the wall itself. A card is for the one thing that stands apart.

## A page of your own

A page made by `BacklitApp` or `BacklitPageRoute` has a wall for the light to fall on, and so has every card, menu and dialog. When parts that glow stand on a panel you draw yourself, make that panel a wall too:

```dart
BacklitWall(
  color: BacklitTheme.of(context).colors.panel,
  radius: 24,
  child: Padding(
    padding: const EdgeInsets.all(28),
    child: BacklitButton.primary(
      onPressed: save,
      child: const Text('Save'),
    ),
  ),
)
```

## Fingers and pointers

Buttons and fields are 46 high for a finger and 42 for a mouse. A tap reaches at least 44 by 44, also on small parts such as a checkbox or a page dot.

- Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui)
- Source: [packages/backlit_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/backlit_ui)
- A whole app in it, a team planner: [site/study/backlit_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/backlit_ui)

## Add the package

```sh
flutter pub add backlit_ui
```

## First app

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(),
    darkTheme: BacklitThemeData.dark(),
    home: Center(
      child: BacklitButton.primary(
        onPressed: () {},
        child: const Text('Save'),
      ),
    ),
  ),
);
```

## Style presets

Default is the package’s own.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/backlit/default.md): Flutter controls lit from behind: panels in front of a wall with a lamp behind them, and openings in the wall with the light inside. Dark and light, for phone, web and desktop.
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/backlit/quiet.md): The lamps turned down: less light, and closer to the edge.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/backlit/plain.md): The lamps switched off: the same parts with no light behind them.

Quiet, as an example:

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(
      effects: BacklitEffects.quiet,
    ),
    darkTheme: BacklitThemeData.dark(
      effects: BacklitEffects.quiet,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Daylight, Ember, Reef, Dusk, Citrus, Moon. Daylight is Backlit’s own. The others come with the package too.

Ember, as an example:

```dart
import 'package:backlit_ui/backlit_ui.dart';

void main() => runApp(
  BacklitApp(
    theme: BacklitThemeData.light(
      lamps: BacklitLamps.ember,
    ),
    darkTheme: BacklitThemeData.dark(
      lamps: BacklitLamps.ember,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Backlit, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/backlit.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
