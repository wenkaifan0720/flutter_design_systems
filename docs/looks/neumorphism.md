# Neumorphism

A soft design system for Flutter: every component has the colour of the page and stands out by light and shadow alone, with one accent colour. What can be pressed is raised, what holds something or is chosen is pressed in, and the accent colour shows what is on. It suits an app with a few large controls, such as a timer, a player or a heating control.

Distinctive: for apps that want to stand out.

- Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui)
- Source: [packages/neumorphism_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/neumorphism_ui)
- A whole app in it, a team planner: [site/study/neumorphism_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/neumorphism_ui)

## Add the package

```sh
flutter pub add neumorphism_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill neumorphism-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(
  const NeumorphicApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      NeumorphicScaffold(
        topBar: const NeumorphicAppBar(
          title: Text('Books'),
        ),
        body: const NeumorphicListTile(
          title: Text('Middlemarch'),
        ),
        footer: NeumorphicButton.filled(
          onPressed: () =>
              showNeumorphicSnackBar(
                context,
                message: 'Added',
              ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`NeumorphicApp` takes the place of `MaterialApp`; for a router there is `NeumorphicApp.router`. To keep your `MaterialApp`, put a `NeumorphicHost` in its `builder:`.

`NeumorphicAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone and in a sidebar from 1024 logical pixels wide. With `branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `NeumorphicScaffold`: a top bar, the content, at most 1264 wide, and a `footer` for its main action. Its body scrolls by itself. Put what is on it in `NeumorphicSections`, one below the other, or in a `NeumorphicRow`, beside each other: both leave the space that a soft shadow needs. `NeumorphicTextFormField` takes part in Flutter's `Form`.

## Change the colours

Two colours make a theme: `background`, which every component has, and `pigment`, the accent. Take a pale, slightly tinted grey for the background, as light doesn't show on white or black. The dark theme makes a dark colour from the same one:

```dart
NeumorphicApp(
  theme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
  ),
  darkTheme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change light and shadow

`relief` sets how far everything stands out and how strong its light and shadow are, for the whole app:

```dart
NeumorphicThemeData.light().copyWith(
  relief: const NeumorphicReliefStyle(
    distance: 1.5, // 1 as designed, 0 flat
    intensity: .7, // 1 as designed, 0 none
  ),
)
```

Without light and shadow a thin outline takes the place of the shadow, so every control can still be seen. The light comes from the top left, and from the top right in a language that reads from right to left.

A card on a card has no second shadow. To draw it as if it stood alone, give the `NeumorphicCard` `merge: NeumorphicMerge.separate`.

## Change the rest

`NeumorphicThemeData.copyWith` also takes these:

| Value | What it changes |
| --- | --- |
| `shapeScheme` | How round the corners are. |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls and rows are. |
| `typeface`, `glyphs` | Your own typefaces and icons. |
| `motion` | The animations. `NeumorphicMotion.off` turns them off. |
| `buttonStyle`, `cardStyle` and more | Every component of one kind. |

A component's own `style` changes that one, and wins over the theme:

```dart
NeumorphicButton(
  style: const NeumorphicReliefStyle(
    intensity: .5,
  ).asStyle(),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:neumorphism_ui/neumorphism_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high. On a phone and a tablet they are 48 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
NeumorphicApp(
  device: NeumorphicDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `NeumorphicDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`NeumorphicTap` makes any widget a button that is pressed in under a finger and raised with the keyboard focus. `NeumorphicSurface` draws the surface, raised or pressed in. For what else moves, `NeumorphicMotion.of(context)` has the durations and curves.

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
    final theme = context.neumorphicTheme, c = theme.colors;
    return NeumorphicTap(
      onPressed: onPressed,
      selected: chosen,
      radius: theme.shapes.control,
      child: NeumorphicSurface(
        cast: chosen
            ? NeumorphicSurfaceLevel.well
            : NeumorphicSurfaceLevel.part,
        radius: theme.shapes.control,
        padding: const EdgeInsets.all(16),
        child: Text(
          seat,
          style: theme.textTheme.title.copyWith(
            color: onPressed == null
                ? c.textTertiary
                : chosen
                ? c.accentText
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
- To say one text in other words and keep all others in the user's language, extend `NeumorphicLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<NeumorphicLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A focused control stands out further, or is pressed in deeper, instead of having an outline.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(neumorphicLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/neumorphic_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/code/presets/neumorphic_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/default.md)
- [Pillow](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/pillow.md): Soft and round: buttons, chips and fields with round ends, wide soft shadows, tall controls and slow animations.
- [Console](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/console.md): For work: compact controls, small corners, short sharp shadows and fast animations.
- [Pebble](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/pebble.md): Like smooth stones: round checkboxes, tall rounded buttons and deep shadows.
- [Linen](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/linen.md): Calm and roomy: tall controls, small corners, low soft shadows, and slim checkboxes and switches.
- [Moonstone](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/moonstone.md): Made for dark mode first: buttons and fields that curve inwards, with a cool blue accent.
- [Hairline](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/neumorphism/hairline.md): Almost no shadows, and a thin line around everything in their place.

Pillow, as an example:

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'presets/neumorphic_presets.dart'
    as preset;

NeumorphicThemeData themeFor(
  Brightness brightness,
) => preset.pillowStyle(
  preset.pillowColors(brightness),
);

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Porcelain, Pompeii, Verona, Siena, Tyrian, Capri. Porcelain is Neumorphism’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/code/palettes.dart), to copy into the app.

Pompeii, as an example:

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'palettes.dart' as palettes;

NeumorphicThemeData themeFor(
  Brightness brightness,
) => palettes.neumorphicPaletteTheme(
  'pompeii',
  brightness,
);

void main() => runApp(
  NeumorphicApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Neumorphism, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/neumorphism.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Neumorphism

- [NeumorphicSurface](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicSurface-class.html): A surface, raised or pressed in.
- [NeumorphicKnob](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicKnob-class.html): A knob to choose a value from 0 to 1, such as the volume.
