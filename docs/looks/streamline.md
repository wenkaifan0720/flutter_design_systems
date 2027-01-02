# Streamline

A design system for Flutter like a machine of the 1930s: cream enamel, polished chrome, heavy buttons that go down and one warm lamp. In dark mode the enamel is navy and the lamps are brass. It suits an app for something people love to handle, such as a radio, a coffee machine or a car.

Themed: for apps with a creative or fun theme.

- Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui)
- Source: [packages/streamline_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/streamline_ui)
- A whole app in it, a team planner: [site/study/streamline_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/streamline_ui)

## Add the package

```sh
flutter pub add streamline_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill streamline-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:streamline_ui/streamline_ui.dart';

void main() => runApp(
  const StreamlineApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      Column(
        spacing: 16,
        children: [
          const StreamlineAppBar(
            title: Text('Books'),
          ),
          const StreamlineListTile(
            title: Text('Middlemarch'),
          ),
          StreamlineButton.primary(
            onPressed: () =>
                showStreamlineToast(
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

`StreamlineApp` takes the place of `MaterialApp`; for a router there is `StreamlineApp.router`. To keep your `MaterialApp`, put a `StreamlineHost` in its `builder:`.

`StreamlineScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024.

There is no component for a whole page: put a `StreamlineAppBar` over a scroll view, and keep its content at most 1200 wide, or 760 for a form.

## Change the colours

`accent` colours the main button and what is on; `enamel`, `page` and `ink` change the panels, the page and the text:

```dart
StreamlineApp(
  theme: StreamlineThemeData.from(
    accent: const Color(0xFF1F5E7A),
    brightness: Brightness.light,
  ),
  darkTheme: StreamlineThemeData.from(
    accent: const Color(0xFFE0A84A),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

The chrome is a colour too. This makes it copper:

```dart
final colors = const StreamlineColors.light().copyWith(
  chrome: const Color(0xFFB87333),
);
```

## Change the shine

`StreamlineEffects.vivid`, `standard`, `quiet` and `plain` go from mirror chrome to brushed metal without ornament:

```dart
StreamlineApp(
  effects: StreamlineEffects.quiet,
  home: const HomePage(),
)
```

`StreamlineFinish.mirror`, `satin` and `brushed` change only the polish of the chrome. `asStyle()` makes a `style` of the effects or of a finish, for one component or, in the theme, for all of its kind:

```dart
StreamlineButton.chrome(
  style: StreamlineFinish.brushed.asStyle(),
  onPressed: open,
  child: const Text('Open'),
)
```

## Change the rest

`StreamlineDensity.compact` as the theme's `density` makes controls lower, `motion` sets how fast a button goes down and comes back, and `StreamlineTextTheme.from` takes your own typeface.

A button on the page has a ring of chrome. On a card it has none; to keep it there, put the button in a `StreamlineMergeScope` with `StreamlineMerge.separate`.

## On a computer, a tablet and a phone

Buttons are 48 high and fields 50 on every device. With `StreamlineDevice.adaptive(context)` a computer gets its own sizes, with buttons 40 high, fields 42 and rows of a menu 36:

```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => StreamlineApp(
    device: StreamlineDevice.adaptive(context),
    home: const HomePage(),
  );
}
```

`StreamlineDevice.desktop` and `StreamlineDevice.mobile` set one of the two everywhere. With `mobile` a mouse gets the larger sizes too, for a till or a screen on a wall. For a part of a page, set `device` in a theme around it. A `density` in the theme sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `StreamlineCard` draws the enamel in its chrome edge. The keyboard focus is a light round it, in the colour `lamp` of the theme.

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
    final theme = StreamlineTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.shapes.card),
            boxShadow: [
              if (states.contains(WidgetState.focused))
                BoxShadow(color: c.lamp, blurRadius: 8, spreadRadius: 2),
            ],
          ),
          child: StreamlineCard(
            padding: const EdgeInsets.all(16),
            style: StreamlineStyle(
              backgroundColor: WidgetStatePropertyAll(
                on
                    ? c.accent
                    : states.contains(WidgetState.hovered)
                    ? c.dial
                    : c.enamel,
              ),
            ),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.inkSoft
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

## Draw something of your own

`StreamlinePaint` is a `CustomPaint` for your own drawing. In its painter, `StreamlineCanvas` draws boxes, circles and lines in a colour or a gradient, and shadows outside and inside a box, as in Streamline's components:

```dart
class LampPainter extends CustomPainter {
  const LampPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lamp = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.shortestSide / 2),
    );
    StreamlineCanvas(canvas)
      ..shadow(
        lamp,
        BoxShadow(color: color, blurRadius: 8),
      )
      ..box(lamp, color: color);
  }

  @override
  bool shouldRepaint(LampPainter old) =>
      old.color != color;
}
```

```dart
StreamlinePaint(
  size: const Size.square(16),
  painter: LampPainter(
    StreamlineTheme.of(context).colors.lamp,
  ),
)
```

A browser pauses for a moment when it draws a new kind of gradient or shadow for the first time. What you draw with a `StreamlineCanvas` doesn't cause that. Text and other shapes go on the `Canvas` itself, in the same painter.

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A warm light around the control shows the focus.
- A switch shows I and O as well as changing its colour.
- The area that takes a tap is at least 36 by 36. For the 48 of Android or the 44 of iOS put a `RawTapTargetScope` around the app.

In a widget test that draws text, load the fonts first: `setUpAll(streamlineLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/streamline_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline/code/presets/streamline_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/default.md)
- [Vivid](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/vivid.md): Brighter reflections on the chrome and a stronger lamp.
- [Quiet](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/quiet.md): Satin chrome with soft reflections.
- [Plain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/plain.md): Brushed chrome without reflections or ornament.
- [Brushed](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/streamline/brushed.md): Brushed aluminium: grey panels, small corners, no ornament and one accent colour.

Vivid, as an example:

```dart
import 'package:streamline_ui/streamline_ui.dart';

StreamlineThemeData themeFor(
  Brightness brightness,
) => brightness == Brightness.dark
    ? StreamlineThemeData.dark(
        effects: StreamlineEffects.vivid,
      )
    : StreamlineThemeData.light(
        effects: StreamlineEffects.vivid,
      );

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Streamline, Pullman, Diner, Bakelite, Coral, Zephyr. Streamline is Streamline’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline/code/palettes.dart), to copy into the app.

Pullman, as an example:

```dart
import 'package:streamline_ui/streamline_ui.dart';

import 'palettes.dart' as palettes;

StreamlineThemeData themeFor(
  Brightness brightness,
) => palettes.streamlinePalettes
    .firstWhere((p) => p.id == 'pullman')
    .theme(brightness);

void main() => runApp(
  StreamlineApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Streamline, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/streamline.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.
