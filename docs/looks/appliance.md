# Appliance

A design system for Flutter that looks like a household appliance: warm plastic, buttons that go down, small lamps and displays behind glass. The main button is orange, and lamps show what is on. It suits an app that controls or measures something, such as heating, a timer or a home.

Distinctive: for apps that want to stand out.

- Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui)
- Source: [packages/appliance_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/appliance_ui)
- A whole app in it, a team planner: [site/study/appliance_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/appliance_ui)

## Add the package

```sh
flutter pub add appliance_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill appliance-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:appliance_ui/appliance_ui.dart';

void main() => runApp(
  const ApplianceApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      ApplianceScreen(
        topBar: const ApplianceAppBar(
          title: Text('Books'),
        ),
        body: const ApplianceListGroup(
          children: [
            ApplianceListTile(
              title: Text('Middlemarch'),
            ),
          ],
        ),
        footer: ApplianceButton.filled(
          onPressed: () =>
              showApplianceToast(
                context,
                'Added',
              ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`ApplianceApp` takes the place of `MaterialApp`; for a router there is `ApplianceApp.router`. To keep your `MaterialApp`, put an `ApplianceHost` in its `builder:`.

`ApplianceScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a panel at the side from 1024. With `ApplianceScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is an `ApplianceScreen`: a top bar, the content, at most 1200 wide, and a `footer` for its main action. Its body scrolls by itself; give a form `maxWidth: 760`.

In an `ApplianceForm`, `ApplianceForm.submit(context)` checks every `ApplianceTextFormField`, shows each error under its field and moves the focus to the first.

Buttons don't change under the mouse, as real ones don't. Only the cursor shows what can be pressed.

## Change the colours

The plastic is a warm white and the accent orange. `signal` is the accent, and `finish` the plastic:

```dart
ApplianceApp(
  theme: ApplianceThemeData.from(
    signal: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ApplianceThemeData.from(
    signal: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

For any other colour change `ApplianceColors.light` or `ApplianceColors.dark` with `copyWith`.

## Change the material

`ApplianceThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `texture` | The plastic: `ApplianceTexture(kind: ApplianceTextureKind.grain)`, `smooth`, `stipple`, `satin`, `ribbed` or `perforated`. |
| `moulding` | How far a button goes down, how wide the gaps are and how strong light and shade are. |
| `lamp` | The lamps: a dot, a pill, a ring, a square or a bar, their size and how far they glow. |
| `display` | The displays: `ApplianceDisplayKind.lcd`, `vfd`, whose numbers glow, or `eInk`. |
| `shapeScheme` | How round the corners are. |
| `typeface` | Your own typeface. |
| `motion` | The animations. `ApplianceMotion.off` turns them off. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
ApplianceButton(
  style: ApplianceButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:appliance_ui/appliance_parts.dart`.

## On a computer, a tablet and a phone

On a computer controls are 40 high and rows of a menu 36. On a phone and a tablet controls are 48 high and rows of a menu 44. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
ApplianceApp(
  device: ApplianceDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RawDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AnimatedApplianceSurface` draws a key, up or down, with the light of the keyboard focus, and moves from one to the other by itself. For what else moves, `theme.motion` has Appliance's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = context.applianceTheme, c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final key = chosen || states.contains(WidgetState.pressed)
            ? ApplianceSurfaceDecoration.keyDown(c)
            : ApplianceSurfaceDecoration.key(c);
        return AnimatedApplianceSurface(
          decoration: key.copyWith(
            focus: states.contains(WidgetState.focused) ? c.focus : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off ? c.textDisabled : c.text,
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
- To say one text in other words and keep all others in the user's language, extend `ApplianceLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ApplianceLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A line of light around a control shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(applianceLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/appliance_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/code/presets/appliance_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/appliance/default.md)
- [Lab bench](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/appliance/lab.md): Like a laboratory instrument: smooth white plastic with cobalt blue as the accent, small corners, lamps like rings and compact controls.
- [Toy radio](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/appliance/toy.md): Like a child’s radio: yellow plastic with a rough surface, violet as the accent, the roundest corners and smooth knobs.
- [Mixing desk](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/appliance/desk.md): Like a mixing desk: dark grey plastic with holes, red as the accent, lamps like bars and compact controls.
- [Pocket calculator](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/appliance/calculator.md): Like a pocket calculator: grey-beige plastic, round buttons, square lamps and an e-ink display.
- [Bakelite](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/appliance/bakelite.md): Like a radio of the 1940s: polished plastic, golden brown in light mode and dark brown in dark mode, with brass and round corners.

Lab bench, as an example:

```dart
import 'package:appliance_ui/appliance_ui.dart';

import 'presets/appliance_presets.dart'
    as preset;

ApplianceThemeData themeFor(
  Brightness brightness,
) => preset.labStyle(
  preset.labColors(brightness),
);

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

- Bakelite, based on [Bevel](https://bevel-ui.vercel.app) (MIT)

## Palettes

Warm, Mint, Butter, Powder, Blush, Slate. Warm is Appliance’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/code/palettes.dart), to copy into the app. Bakelite has palettes of its own instead, in the same file as the style.

Mint, as an example:

```dart
import 'package:appliance_ui/appliance_ui.dart';

import 'palettes.dart' as palettes;

ApplianceThemeData themeFor(
  Brightness brightness,
) => palettes.mint.theme(brightness);

void main() => runApp(
  ApplianceApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Appliance, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/appliance.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Appliance

- [ApplianceHousing](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceHousing-class.html): The background of a page or a bar: plastic from `ApplianceColors.housingTop` to `ApplianceColors.housingBottom` with the texture of the theme.
- [ApplianceKnob](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceKnob-class.html): A knob that turns to one of several options, whose labels stand round it, as for the modes of an oven.
- [ApplianceControlLamp](https://pub.dev/documentation/appliance_ui/latest/appliance_parts/ApplianceControlLamp-class.html): The small light of a control, which gets brighter with the keyboard focus.
