# HyperOS

A design system for Flutter based on HyperOS 4: white groups on pale grey, one blue, and large titles that shrink into the bar. A button grows into its menu, and over a picture cards and bars turn to clear glass. It suits an app that people open many times a day, such as weather, music or notes.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Xiaomi.

- Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui)
- Source: [packages/hyper_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/hyper_design_ui)
- A whole app in it, a team planner: [site/study/hyper_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/hyper_design_ui)

## Add the package

```sh
flutter pub add hyper_design_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill hyper-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  const HyperApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const HyperAppBar(
            title: Text('Books'),
          ),
          const HyperListGroup(
            children: [
              HyperListTile(
                title: Text('Middlemarch'),
              ),
            ],
          ),
          HyperButton.primary(
            onPressed: () => showHyperToast(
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

`HyperApp` takes the place of `MaterialApp`; for a router there is `HyperApp.router`. To keep your `MaterialApp`, put a `HyperHost` in its `builder:`.

`HyperScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, with a round button for the main action beside it, if you give one, and in a list at the side from 760 logical pixels wide. With `HyperScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

For a bar as wide as the window, at its bottom edge, set it in the `theme` and the `darkTheme` of `HyperApp`:

```dart
HyperThemeData.light(
  bar: HyperBarPlace.fixed,
)
```

A `HyperListTile` has no background. Put rows in a `HyperListGroup`, also a single one, and use a `HyperSliverListGroup` for a long list. `HyperTextField` takes part in Flutter's `Form`: give it a `validator`.

## A page with a large title

`HyperSliverAppBar` is the first sliver of a page that scrolls. As the page scrolls, the search field goes first, then the title shrinks into the bar. In a window at least 760 wide the title is small from the start. Put the content in a `HyperSliverPage`, which has the margins of a page and is at most 1200 wide.

```dart
CustomScrollView(
  slivers: [
    const HyperSliverAppBar(
      title: Text('Notes'),
      searchField: HyperSearchField(),
    ),
    HyperSliverPage(
      sliver: HyperSliverListGroup(
        itemCount: notes.length,
        itemBuilder: (context, i) => HyperListTile(
          title: Text(notes[i].title),
          onTap: () => open(notes[i]),
        ),
      ),
    ),
  ],
)
```

## Menus

The button of a `HyperMenu` grows into the menu, and back when it closes. A `HyperListTile.choice` is a row that opens a menu of options and shows the chosen one at its end.

## Glass over a picture

Give a page a picture with `HyperScene`, or the `backdrop` of `HyperScaffold`. Cards, buttons, fields and bars on it turn to glass by themselves. On a plain page cards, buttons and fields are solid.

```dart
HyperScene(
  backdrop: HyperBackdrop(
    shade: const Color(0xFF2A4C80),
    picture: Image.asset(
      'assets/sky.webp',
      fit: BoxFit.cover,
    ),
  ),
  child: const Weather(),
)
```

`shade` is a dark colour from the picture: the glass takes that colour, and text is white. Without a `shade` the page stays in light or dark mode.

## On a computer, a tablet and a phone

The controls have two sizes: fields 46 and buttons 42 high on a computer, and fields 54 and buttons 50 high on a phone and a tablet. Say once that each device gets its own. Without it they have the larger size everywhere:

```dart
HyperApp(
  device: HyperDevice.adaptive(context),
  home: const HomePage(),
)
```

A phone's browser is a phone, and a narrow window on a computer is still a computer's. `HyperDevice.mobile` on a computer is for a till or a screen on a wall: a mouse gets the larger sizes too. A `density` in the theme sets the sizes whatever the device is. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Change colours, corners and glass

`HyperFeel` holds the values below. Set it for the whole app, for one kind of component or for one component. `asStyle()` makes a component's `style` of it. The nearest value wins.

```dart
// The whole app, in light and dark mode.
HyperApp(
  feel: const HyperFeel(corners: 0.5),
  home: const HomePage(),
)

// Every card.
HyperThemeData.light(
  cardStyle: const HyperFeel(
    give: HyperGive.sink,
  ).asStyle(),
)

// One card.
HyperCard(
  style: const HyperFeel(
    give: HyperGive.none,
  ).asStyle(),
  onTap: open,
  child: const Text('This week'),
)
```

| Value | What it changes |
| --- | --- |
| `accent`, `onAccent` | The colour of the main button, of what is on and of what is chosen, and the text on it. |
| `corners` | How round the corners are: 1 as designed, 0.5 half as round, 0 square. |
| `smooth` | How softly a corner runs into the sides: 1 as designed, 0 a plain quarter circle. |
| `give` | What a card does when it is pressed: `both` sinks and tilts, `sink` and `tilt` do one of them, `none` only gets darker. |
| `press` | How much darker something gets when it is pressed or under the mouse: 2 is twice as much, 0 not at all. |
| `lift` | How strong the shadow of floating components is: 0 has none. |
| `glass` | The glass of bars, menus and dialogs, and of cards over a picture. |

`HyperGlass.full` is the default, `quiet` is milkier with a flat edge, and `off` is solid. For your own glass, `HyperGlass(blur: 0.5)` changes only the values that you give. In both tables a number is a factor: 1 is the default, 2 twice as much.

| Value | What it changes |
| --- | --- |
| `color` | The colour the glass is tinted with. |
| `tint` | How much of that colour there is: 0 is clear, and from about 2 nothing shows through. |
| `blur` | How far what is behind is blurred. |
| `vividness` | How strong the colours behind come through: at 0 they are grey. |
| `rim` | How bright the thin line around the glass is. |
| `light` | How bright the light is where you press. |
| `bend` | How far the edge of a card bends the picture behind it: 0 is a flat edge. |
| `bendDepth` | How wide that edge is. |

The theme also takes a `typeface` of your own. For other greys, change the colours and give the text the same ones:

```dart
final colors = HyperColors.light.copyWith(
  page: const Color(0xFFFFFFFF),
  card: const Color(0xFFF2F2F2),
);

HyperThemeData.light().copyWith(
  colors: colors,
  textTheme: HyperTextTheme.from(colors),
)
```

People who ask their system for more contrast get solid cards and buttons with an outline, whatever the app sets. With Reduce Motion nothing grows, tilts or shines. HyperOS doesn't follow iOS's Reduce Transparency by itself: offer a setting of your own, and set `glass: HyperGlass.off` for it.

The glass of every bar, menu and floating button is blurred by itself, which takes time. One or two such buttons on a page are enough.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `HyperSurface` draws the box that a `HyperFace` describes, and changes its colour by itself for the states you pass on. For what else moves, `HyperMotion` has HyperOS's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = HyperTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return HyperSurface(
          face: HyperFace(
            fill: on ? c.accent : c.card,
            line: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          states: states,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.inkOff
                    : on
                    ? c.onAccent
                    : c.ink,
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
- A ring around the control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(hyperLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/hyper_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper/code/presets/hyper_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hyper/default.md)
- [Compact](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hyper/compact.md): Corners half as round, lower controls and a bar that is fixed to the bottom edge.
- [Square](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hyper/square.md): Black and white, with square corners, solid bars and no glass.
- [Tint](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/hyper/tint.md): A page in a tint of the accent colour, under white cards with rounder corners.

Compact, as an example:

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'presets/hyper_presets.dart'
    as preset;

void main() => runApp(
  HyperApp(
    theme: preset.compactTheme(
      Brightness.light,
    ),
    darkTheme: preset.compactTheme(
      Brightness.dark,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Blue, Orange, Green, Violet, Rose, Graphite. Blue is HyperOS’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper/code/palettes.dart), to copy into the app.

Orange, as an example:

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() => runApp(
  HyperApp(
    theme: HyperThemeData.light(
      feel: const HyperFeel(
        accent: Color(0xFFF2660A),
      ),
    ),
    darkTheme: HyperThemeData.dark(
      feel: const HyperFeel(
        accent: Color(0xFFFF7A1F),
      ),
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in HyperOS, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/hyper.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
