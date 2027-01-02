# Gloss

A skeuomorphic design system for Flutter: glossy buttons, recessed panels, and bars that look like glass tubes filled with colour. Buttons stand up from the page, and lists and fields are pressed into it. It suits an app with one main button on a page and a few values to show, such as a tracker, a player or a recipe book.

Distinctive: for apps that want to stand out.

- Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui)
- Source: [packages/gloss_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/gloss_ui)
- A whole app in it, a team planner: [site/study/gloss_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/gloss_ui)

## Add the package

```sh
flutter pub add gloss_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill gloss-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:gloss_ui/gloss_ui.dart';

void main() => runApp(
  const GlossApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      GlossScreen(
        topBar: const GlossTopBar(
          title: Text('Books'),
        ),
        body: const GlossWell(
          children: [
            GlossListTile(
              title: Text('Middlemarch'),
            ),
          ],
        ),
        footer: GlossButton.filled(
          onPressed: () => showGlossToast(
            context,
            const Text('Added'),
          ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`GlossApp` takes the place of `MaterialApp`; for a router there is `GlossApp.router`. To keep your `MaterialApp`, put a `GlossHost` in its `builder:`.

`GlossAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. Each of them keeps the pages that were opened from it; for go_router's `StatefulShellRoute` use `GlossAppShell.router`.

Each page is a `GlossScreen`: a top bar, the content, at most 1080 wide, and a `footer` for its main action. Rows go in a `GlossWell`, one object goes in a `GlossCard`.

A swipe on a `GlossSwipeRow` shows its actions, but nothing tells people with a mouse that it does. Give the row a `GlossMenu` with the same ones.

## Change the colours

Jade green is the default. `gel` is the accent colour, and `finish` tints the page and the panels as well. Success stays green whatever the accent colour is.

```dart
GlossApp(
  theme: GlossThemeData.from(gel: const Color(0xFF7A3E8E)),
  darkTheme: GlossThemeData.from(
    gel: const Color(0xFF7A3E8E),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the surfaces

`GlossThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `glaze` | How glossy buttons are: `GlossGlaze.glossy`, `candy`, `satin` or `matte`. |
| `pageTexture` | The page: `GlossPageTexture.plain`, `brushed`, `linen`, `pinstripes()`, or a picture with `decoration()`. |
| `wellDepth` | How deep lists and fields are pressed in. |
| `shapeScheme` | How round the corners are. |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls are. |
| `typeface`, `glyphs` | Your own typeface and icons. |
| `motion` | The animations. `GlossMotion.none` turns them off. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
GlossButton(
  style: GlossButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:gloss_ui/gloss_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high and rows of a menu 36. On a phone and a tablet controls are 48 high and rows of a menu 44. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
GlossApp(
  device: GlossDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `GlossDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedGlossSurface` draws the coloured gel or the white pearl, and goes down and comes up by itself. For what else moves, `theme.motion` has Gloss's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = GlossTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final face = states.contains(WidgetState.disabled)
            ? GlossSurfaceDecoration.pearlOff(c)
            : chosen
            ? GlossSurfaceDecoration.gel(c)
            : GlossSurfaceDecoration.pearl(c);
        return AnimatedGlossSurface(
          decoration: face.copyWith(
            travel: states.contains(WidgetState.pressed) ? 1 : 0,
            focus: states.contains(WidgetState.focused) ? c.focus : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(color: face.foreground),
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
- To say one text in other words and keep all others in the user's language, extend `GlossLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<GlossLocalizations>` in `localizationsDelegates`.
- Give an icon button a `tooltip` and other controls without text a `semanticLabel`.
- A focused control lights up instead of having an outline. F6 moves between the navigation and the page.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(glossLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/porcelain.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/presets/porcelain.dart), [`presets/grand_piano.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/presets/grand_piano.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/default.md)
- [Parlour](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/parlour.md): Plum on cream, with smaller corners and shapes that stand out more.
- [Toybox](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/toybox.md): Raspberry red, with the tallest and roundest buttons and heavy text.
- [Instrument](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/instrument.md): Steel blue on brushed metal, with low buttons and small corners.
- [Tidepool](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/tidepool.md): Clear blue buttons with fully round corners, on a page with thin stripes.
- [Matte](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/matte.md): Without gloss: a warm brown on linen, flatter shapes and lighter text.
- [Grand piano](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/gloss/grand_piano.md): Like a grand piano: glossy black, ivory and brass, small corners, and red for what deletes.

Parlour, as an example:

```dart
import 'package:gloss_ui/gloss_ui.dart';

import 'presets/porcelain.dart' as preset;

GlossThemeData themeFor(
  Brightness brightness,
) => preset.parlourEdition(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Instrument sets everything in IBM Plex Sans: [the font](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/assets/fonts/IBMPlexSans.ttf), listed under `fonts:` in the app’s `pubspec.yaml` ([licence](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/assets/fonts/IBMPlexSans-OFL.txt)).

## Palettes

Jade, Sapphire, Amethyst, Amber, Rose, Teal. Jade is Gloss’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/code/palettes.dart), to copy into the app. Grand piano keeps to its own colours.

Sapphire, as an example:

```dart
import 'package:gloss_ui/gloss_ui.dart';

import 'palettes.dart' as palettes;

GlossThemeData themeFor(
  Brightness brightness,
) => palettes.glossPalettes
    .firstWhere((p) => p.id == 'sapphire')
    .theme(brightness);

void main() => runApp(
  GlossApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Gloss, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/gloss.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Gloss

- [GlossDialBead](https://pub.dev/documentation/gloss_ui/latest/gloss_parts/GlossDialBead-class.html): The round button with an arrow at the end of a select or a combobox, down while `pressed` or `open`.
- [GlossWell](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossWell-class.html): A panel for the rows of a list, with a line between them, and a `header` above and a `footer` below.
