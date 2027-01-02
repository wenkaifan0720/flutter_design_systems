# Claymorphism

A claymorphic design system for Flutter: soft, round controls that look like clay on a pale background, with one accent colour. What can be pressed stands up from the page, and what is filled in is pressed into it. It suits a friendly app for every day, such as habits, plants, food or something for children.

Distinctive: for apps that want to stand out.

- Package: [`clay_ui`](https://pub.dev/packages/clay_ui)
- Source: [packages/clay_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/clay_ui)
- A whole app in it, a team planner: [site/study/clay_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/clay_ui)

## Add the package

```sh
flutter pub add clay_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill clay-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:clay_ui/clay_ui.dart';

void main() => runApp(
  const ClayApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      ClayScreen(
        topBar: const ClayTopBar(
          title: Text('Books'),
        ),
        body: const ClayGroup(
          children: [
            ClayListTile(
              title: Text('Middlemarch'),
            ),
          ],
        ),
        footer: ClayButton.filled(
          onPressed: () => showClayToast(
            context,
            'Added',
          ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`ClayApp` takes the place of `MaterialApp`; for a router there is `ClayApp.router`. To keep your `MaterialApp`, put a `ClayHost` in its `builder:`.

`ClayScaffold` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a sidebar from 1024. With `ClayScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `ClayScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself; give a form `maxWidth: ClayMetrics.readingWidth`.

## Change the colours

The clay is white on pale lilac, and the accent coral. For your own accent make a theme for light and one for dark mode:

```dart
ClayApp(
  theme: ClayThemeData.from(
    accent: const Color(0xFF2F9E8F),
    brightness: Brightness.light,
  ),
  darkTheme: ClayThemeData.from(
    accent: const Color(0xFF3FB8A6),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

For any other colour change `ClayColors.light()` or `ClayColors.dark()` with `copyWith`.

## Change the clay

`ClayThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `relief` | How strong the light, the shade and the shadow are, and how soft: 1 as designed. |
| `sheen` | The surface: `ClaySheen.satin`, `matte` or `gloss`. |
| `light` | Where the light comes from: `ClayLight.topStart`, `top` or `topEnd`. |
| `press` | What a button does: `ClayPress.sink`, `squash` or `none`. |
| `shapeScheme` | How round the corners are. |
| `typeface` | Your own typeface. |
| `motion` | The animations. `ClayMotion.off` turns them off. |

`density` on `ClayApp` makes controls lower: `ClayDensity.comfortable` or `compact`. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
ClayButton(
  style: ClayButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

A row in a group follows the group's corners. To draw it as if it stood alone, put it in a `ClayMergeScope` with `ClayMerge.separate`.

To change more, copy a component's source into your app. What it is drawn with is in `package:clay_ui/clay_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high. On a phone and a tablet they are 48 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
ClayApp(
  device: ClayDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `ClayDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedClaySurface` draws the clay, and moves by itself when it is lifted, pressed or focused. For what else moves, `theme.motion` has Claymorphism's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = ClayTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final clay = off
            ? ClaySurfaceDecoration.flat(c)
            : ClaySurfaceDecoration.raised(c, color: chosen ? c.accent : null);
        return AnimatedClaySurface(
          decoration: clay.copyWith(
            press: states.contains(WidgetState.pressed) ? 1 : 0,
            lift: states.contains(WidgetState.hovered) ? 1 : 0,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
            focusColor: c.focus,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.title.copyWith(
                color: off
                    ? c.textDisabled
                    : chosen
                    ? c.onAccent
                    : c.text,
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
- To say one text in other words and keep all others in the user's language, extend `ClayLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ClayLocalizations>` in `localizationsDelegates`.
- An icon button's `tooltip` is also its name for a screen reader. Give other controls without text a `semanticLabel`.
- A line inside the control's edge shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(clayLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/clay_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/code/presets/clay_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/default.md)
- [Matte stone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/stone.md): Calm and matt: flatter shapes with grey shadows, smaller corners and compact controls.
- [Puffy toy](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/toy.md): The roundest and thickest clay, with strong light, a soft shadow and buttons that are squashed when pressed.
- [Studio lavender](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/studio.md): For a design tool: light straight from above, a lighter shadow and wider buttons.
- [Glossy candy](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/candy.md): Like sweets: glossy shapes with a bright reflection, shadows in the button’s own colour and buttons with round ends.
- [Paper cut](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/paper.md): Like layers of card: thin shapes with sharp dark shadows, light from above, small corners and a thin line around everything.
- [Cushion](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/clay/cushion.md): Like a stitched cushion: a seam at the top and the bottom of everything, a wide soft shadow, very round corners and pale colours.

Matte stone, as an example:

```dart
import 'package:clay_ui/clay_ui.dart';

import 'presets/clay_presets.dart'
    as preset;

ClayThemeData themeFor(
  Brightness brightness,
) => preset.stoneStyle(
  preset.stoneColors(brightness),
);

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Cushion, based on [1st-Pouf](https://1st-pouf.worksonmy.dev) (MIT)

## Palettes

Clay, Mint, Sky, Butter, Peach, Lavender. Clay is Claymorphism’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/code/palettes.dart), to copy into the app. Cushion has palettes of its own instead, in the same file as the style.

Mint, as an example:

```dart
import 'package:clay_ui/clay_ui.dart';

import 'palettes.dart' as palettes;

ClayThemeData themeFor(
  Brightness brightness,
) => palettes.mint.theme(brightness);

void main() => runApp(
  ClayApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Claymorphism, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/clay.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Claymorphism

- [ClaySurface](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClaySurface-class.html): A surface, raised or pressed in, as its `decoration` says, with `child` on it.
- [ClayWell](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayWell-class.html): A recessed surface with `child` in it, such as for a chart or a number.
