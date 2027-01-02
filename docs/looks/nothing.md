# Nothing OS

A design system for Flutter based on Nothing OS 5: black, white and grey, round buttons and numbers made of dots. One accent colour marks the most important thing on a page. It suits an app with little text and large numbers, such as a clock, a recorder or the weather.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Nothing Technology.

- Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui)
- Source: [packages/nothing_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/nothing_ui)
- A whole app in it, a team planner: [site/study/nothing_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/nothing_ui)

## Add the package

```sh
flutter pub add nothing_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill nothing-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  const NothingApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const NothingAppBar(
            title: Text('Books'),
          ),
          const NothingListGroup(
            children: [
              NothingListTile(
                title: Text('Middlemarch'),
              ),
            ],
          ),
          NothingButton.primary(
            onPressed: () =>
                showNothingToast(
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

`NothingApp` takes the place of `MaterialApp`; for a router there is `NothingApp.router`. To keep your `MaterialApp`, put a `NothingHost` in its `builder:`.

`NothingScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. With `NothingScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

A page that scrolls is a `CustomScrollView` with a `NothingSliverAppBar` and a `NothingSliverPage`. Its content is at most 1200 wide; give both `maxWidth: 760` for a form or a page of settings.

Give a page one `NothingButton.primary`. `NothingTextField` takes part in Flutter's `Form`.

## Use dots for numbers

`textTheme.figure` draws numbers with dots: hours, days, counts. Don't set words in it, as dots are slow to read.

## Change the colours and the rest

```dart
NothingThemeData.dark(
  accent: const Color(0xFFD71921),
  // Titles in the typeface of the text.
  titles: NothingTitles.plain,
  // Numbers without dots.
  figures: NothingFigures.plain,
  corners: const NothingCorners.all(8),
  density: NothingDensity.compact,
  typeface: const RawTypeface(family: 'Inter'),
)
```

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every card.
NothingThemeData.light(
  cardStyle: NothingStyle.from(
    borderRadius: BorderRadius.circular(12),
  ),
)

// One card.
NothingCard(
  style: NothingStyle.from(
    backgroundColor: const Color(0xFFFFFFFF),
  ),
  child: const Text('Studio B'),
)
```

## On a computer, a tablet and a phone

The controls have two sizes: fields 44 high on a computer, and fields 56 high on a phone and a tablet. Say once that each device gets its own:

```dart
NothingApp(
  device: NothingDevice.adaptive(context),
  home: const HomePage(),
)
```

A phone's browser is a phone, and a narrow window on a computer is still a computer's. `NothingDevice.mobile` on a computer is for a till or a screen on a wall: a mouse gets the larger sizes too. A `density` in the theme sets the sizes whatever the device is. Whether the main pages are in a bar, a rail or a sidebar depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `NothingSurface` draws the box that a `NothingFace` describes, with its focus ring, and fades to a new one by itself.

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
    final theme = NothingTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return NothingSurface(
          face: NothingFace(
            fill: on
                ? c.main
                : states.contains(WidgetState.hovered)
                ? c.panel
                : c.card,
            radius: theme.corners.group,
            opacity: states.contains(WidgetState.pressed) ? .7 : 1,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.inkOff
                    : on
                    ? c.onMain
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
- An outline shows the focus.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 36; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(nothingLoadFonts)`.

## Style presets

Dots and slab is how the package looks without a preset.

- [Dots and slab](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/nothing/default.md)
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/nothing/plain.md): Titles and numbers in one plain typeface, without dots.
- [Square](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/nothing/square.md): Small corners everywhere, also on buttons.

Plain, as an example:

```dart
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(
      titles: NothingTitles.plain,
      figures: NothingFigures.plain,
    ),
    darkTheme: NothingThemeData.dark(
      titles: NothingTitles.plain,
      figures: NothingFigures.plain,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Yellow, Red, Orange, Green, Blue, Violet. Yellow is Nothing OS’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing/code/palettes.dart), to copy into the app.

Red, as an example:

```dart
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    theme: NothingThemeData.light(
      accent: const Color(0xFFD71921),
    ),
    darkTheme: NothingThemeData.dark(
      accent: const Color(0xFFD71921),
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Nothing OS, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/nothing.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Nothing OS

- [NothingDotPicture](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingDotPicture-class.html): A small picture made of dots, for an empty page.
- [NothingSliverAppBar](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSliverAppBar-class.html): The bar at the top of a page that scrolls.
- [NothingSliverPage](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSliverPage-class.html): The content of a page below its `NothingSliverAppBar`: a column in the middle, with the page's margins and space at the bottom.
- [NothingStyle](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingStyle-class.html): The style of a component: Nothing OS's name for ui_core's `RawStyle`.
