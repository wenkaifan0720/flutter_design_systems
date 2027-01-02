# One UI

A design system for Flutter based on One UI 9, made for one hand: large titles above, white groups within reach of the thumb. A page starts with its title in an empty upper third, so that what people press is lower down. It suits an app for a large phone, such as settings, health or a gallery.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Samsung.

- Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui)
- Source: [packages/one_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/one_design_ui)
- A whole app in it, a team planner: [site/study/one_design_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/one_design_ui)

## Add the package

```sh
flutter pub add one_design_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill one-design-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

Its [README](https://pub.dev/packages/one_design_ui) shows the first app.

## Build an app

`OneApp` takes the place of `MaterialApp`; for a router there is `OneApp.router`. To keep your `MaterialApp`, put a `OneHost` in its `builder:`.

`OneScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, with the main action beside it, in a column of icons from 760 logical pixels wide and in a list with names from 1100. With `OneScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `OneScreen`, whose large title shrinks into the bar as it scrolls. Its content is at most 1200 wide; give a form or a page of settings `maxWidth: OneScreen.forms`. The main button of a page floats at the bottom: put `OneFootButtons` in `foot`.

`OneTextField` takes part in Flutter's `Form`.

## On a computer, a tablet and a phone

The controls have two sizes: rows of a list 44 and buttons 32 high on a computer, and rows 52 and buttons 40 high on a phone and a tablet. Say once that each device gets its own. Without it they have the larger size everywhere:

```dart
OneApp(
  device: OneDevice.adaptive(context),
  home: const HomePage(),
)
```

A phone's browser is a phone, and a narrow window on a computer is still a computer's. `OneDevice.mobile` on a computer is for a till or a screen on a wall: a mouse gets the larger sizes too. A `density` in the theme sets the sizes whatever the device is. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Change the colours

`OneColors.from` makes all colours from one, as a phone does from its wallpaper. With `page: true` the page and the groups take a little of it too:

```dart
OneThemeData.light(
  colors: OneColors.from(
    const Color(0xFF3F8F5B),
    page: true,
  ),
)
```

## Change the rest

`OneFeel` holds the corners, the lines between rows, the empty space over a page, how thick a slider is, how much a press darkens and how deep the shadows are. Set it for the whole app, for one kind of component or for one:

```dart
// The whole app: no empty space over a page.
OneApp(
  feel: const OneFeel(headroom: 0),
  home: const HomePage(),
)

// Every slider.
OneThemeData.light(
  sliderStyle: const OneFeel(track: 28).asStyle(),
)

// One group.
OneListGroup(
  style: const OneFeel(
    corners: 0.5,
    lines: false,
  ).asStyle(),
  children: rows,
)
```

The theme also takes a `typeface` of your own and `bar: OneBarPlace.fixed`, which puts a phone's bar at the bottom edge instead of floating.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `OneSurface` draws the box that a `OneFace` describes, and changes its colour by itself for the states you pass on. For what else moves, `OneMotion` has One UI's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = OneTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return OneSurface(
          face: OneFace(
            fill: on ? c.accent : c.card,
            line: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          states: states,
          sinks: true,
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

In a widget test that draws text, load the fonts first: `setUpAll(oneLoadFonts)`.

## Style presets

Default is how the package looks without a preset.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/one_ui/default.md)
- [Compact](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/one_ui/compact.md): Smaller corners, no empty space above the titles, and a bar that is fixed to the bottom edge.

Compact, as an example:

```dart
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(
      feel: const OneFeel(
        corners: 0.6,
        headroom: 0,
      ),
      bar: OneBarPlace.fixed,
    ),
    darkTheme: OneThemeData.dark(
      feel: const OneFeel(
        corners: 0.6,
        headroom: 0,
      ),
      bar: OneBarPlace.fixed,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Blue, Meadow, Clay, Plum, Rose, Slate. Blue is One UI’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui/code/palettes.dart), to copy into the app.

Meadow, as an example:

```dart
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    theme: OneThemeData.light(
      colors: OneColors.from(
        const Color(0xFF3F8F5B),
        page: true,
      ),
    ),
    darkTheme: OneThemeData.dark(
      colors: OneColors.from(
        const Color(0xFF3F8F5B),
        brightness: Brightness.dark,
        page: true,
      ),
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in One UI, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/one_ui.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
