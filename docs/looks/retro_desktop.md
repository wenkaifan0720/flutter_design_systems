# Retro Desktop

A design system for Flutter that looks like a desktop of the late 1990s: grey windows, striped title bars, thin bevels and a pixel typeface. The pixel typeface is for titles and buttons, and a clear one is for what people read. It suits a tool with several things open side by side, or an app that remembers old computers.

Themed: for apps with a creative or fun theme.

- Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui)
- Source: [packages/retro_desktop_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/retro_desktop_ui)
- A whole app in it, a team planner: [site/study/retro_desktop_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/retro_desktop_ui)

## Add the package

```sh
flutter pub add retro_desktop_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill retro-desktop-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      RetroDesktopScaffold(
        appBar: const RetroDesktopAppBar(
          title: Text('Books'),
        ),
        body: const RetroDesktopListTile(
          title: Text('Middlemarch'),
        ),
        footer: RetroDesktopButton(
          const Text('Add a book'),
          isDefaultAction: true,
          onPressed: () =>
              showRetroDesktopSnackBar(
                context,
                'Added',
              ),
        ),
      );
}
```

## Build an app

`RetroDesktopApp` takes the place of `MaterialApp`; for a router there is `RetroDesktopApp.router`. To keep your `MaterialApp`, put a `RetroDesktopHost` in its `builder:`.

`RetroDesktopAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone and in the menu bar across the top from 1024 logical pixels wide. With `RetroDesktopAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `RetroDesktopScaffold`. With a `RetroDesktopDesktop` as its body the page is made of windows: side by side on 12 columns from 1024 wide, one under the other on a phone. Name the most important window in `active`; only that one has a striped title bar.

A window's commands go in its `toolbar` and its counts in its `status`. Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Two old systems

`RetroDesktopAppearance.platinum`, the default, has round buttons, striped title bars and a watch while the app is busy. `RetroDesktopAppearance.chisel` has square buttons with a double bevel, solid title bars and an hourglass.

## Change the colours

The windows are grey on an indigo desktop. For a highlight of your own make a theme for light and one for dark mode:

```dart
RetroDesktopApp(
  theme: RetroDesktopThemeData.from(
    primary: const Color(0xFF00626F),
    brightness: Brightness.light,
  ),
  darkTheme: RetroDesktopThemeData.from(
    primary: const Color(0xFF5FD3E0),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the rest

`RetroDesktopThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `desktop` | The pattern behind the windows: `RetroDesktopPattern.dither`, `solid()`, `checker`, `bricks`, `weave` or a picture. |
| `titleBar` | Title bars: stripes, a band, a gradient, dots or plain. |
| `bevel` | The edges: how deep, and hard or soft. |
| `busy` | The watch or the hourglass. |
| `scrollArrows` | Where the arrows of a scroll bar are. |
| `strokes` | How thick the lines are. |
| `focus` | How the focus shows. |
| `shapes` | How round the corners are. |
| `typeface` | Your own typefaces. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind.

To change more, copy a component's source into your app. What it is drawn with is in `package:retro_desktop_ui/retro_desktop_parts.dart`.

## On a computer, a tablet and a phone

On a computer fields are 34 high. On a phone and a tablet they are 40 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
RetroDesktopApp(
  device: RetroDesktopDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RetroDesktopDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RetroDesktopPressable` makes any widget a button with Retro Desktop's focus ring and room for a finger. `RetroDesktopSurface` draws the panel, raised, pressed or chosen. Everything changes at once, unless the app gives `theme.motion` times.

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
    final theme = context.retroDesktopTheme, c = theme.colors;
    final on = chosen && onPressed != null;
    return RetroDesktopPressable(
      onPressed: onPressed,
      selected: chosen,
      builder: (context, states) => RetroDesktopSurface(
        selected: on,
        pressed: states.contains(WidgetState.pressed),
        child: Text(
          seat,
          style: theme.textTheme.row.copyWith(
            color: onPressed == null
                ? c.textTertiary
                : on
                ? c.onHighlight
                : c.text,
          ),
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `RetroDesktopLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RetroDesktopLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A ring, or a dotted frame in Chisel, shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(retroDesktopLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/code/presets/presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/default.md)
- [Teal desk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/teal-desk.md): Like a PC of the 1990s: square buttons with a double bevel on a teal desktop, and compact controls.
- [Graphite](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/graphite.md): Only greys, with thin bevels, sharper buttons, compact controls and a hatched desktop.
- [One-bit](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/one-bit.md): Only black and white: square corners on a checkered desktop, solid title bars, thick outlines and a dotted frame for the focus.
- [Workstation](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/workstation.md): Like a Unix workstation of the 1990s: clay-coloured panels with a hard bevel, orange around the active window and a teal desktop.
- [Paper](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/retro_desktop/paper.md): Softer: warm paper colours with terracotta, rounder corners, plain title bars, one typeface for everything and taller controls.

Teal desk, as an example:

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'presets/presets.dart' as preset;

RetroDesktopThemeData themeFor(
  Brightness brightness,
) => preset.presetTheme(
  preset.tealDesk,
  brightness,
);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Workstation, based on [CDE](https://sourceforge.net/projects/cdesktopenv/) (LGPL-2.0)

## Palettes

Classic, Lagoon, Berry, Marmalade, Slate, Lime. Classic is Retro Desktop’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/code/palettes.dart), to copy into the app.

Lagoon, as an example:

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'palettes.dart' as palettes;

RetroDesktopThemeData themeFor(
  Brightness brightness,
) => palettes.lagoon.theme(brightness);

void main() => runApp(
  RetroDesktopApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Retro Desktop, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/retro_desktop.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `reorderable-list`, `board`, `animated-rows`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Retro Desktop

- [RetroDesktopWindow](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopWindow-class.html): A window with a title bar: what a page is made of.
- [RetroDesktopDesktop](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopDesktop-class.html): A page of windows.
