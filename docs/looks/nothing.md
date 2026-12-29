# Nothing OS

Flutter controls in black, white and grey: pills and discs, figures made of dots, page names in a slab serif that shrink into the bar, for phones and desktops.

General: for apps that follow an established design language.

An independent Flutter design system after Nothing OS 5, not affiliated with or endorsed by Nothing Technology.

- Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui)
- Source: [packages/nothing_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/nothing_ui)
- A whole app in it, a team planner: [site/study/nothing_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/nothing_ui)

## Add the package

```sh
flutter pub add nothing_ui
```

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill nothing-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:nothing_ui/nothing_ui.dart';

void main() => runApp(
  NothingApp(
    title: 'Hello',
    theme: NothingThemeData.light(),
    darkTheme: NothingThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: NothingButton.primary(
          onPressed: () => showNothingToast(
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

Dots and slab is the package’s own.

- [Dots and slab](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/nothing/default.md): Flutter controls in black, white and grey: pills and discs, figures made of dots, page names in a slab serif that shrink into the bar, for phones and desktops.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/nothing/plain.md): One plain typeface for the titles and the figures too.
- [Square](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/nothing/square.md): Corners of 4 px on every part, the buttons too.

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

The text of each, with its code in Nothing OS, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/nothing.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Nothing OS

- [NothingDotPicture](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingDotPicture-class.html): A small picture made of dots, for an empty page.
- [NothingSliverAppBar](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSliverAppBar-class.html): A page’s large name, which shrinks into the bar as the page scrolls.
- [NothingSliverPage](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSliverPage-class.html): What a page holds under that bar, in a column in the middle.
- [NothingStyle](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingStyle-class.html): How one part looks: its fill, corners, padding and text, state by state.
