# Keycap

A design system for Flutter that looks like a mechanical keyboard: keys that go down when pressed, in a case with recesses for lists and fields. The main button has another colour, as Enter has on many keyboards. It suits an app with a few actions that people repeat, such as a counter, a calculator or a remote control.

Themed: for apps with a creative or fun theme.

- Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui)
- Source: [packages/keycap_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/keycap_ui)
- A whole app in it, a team planner: [site/study/keycap_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/keycap_ui)

## Add the package

```sh
flutter pub add keycap_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill keycap-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:keycap_ui/keycap_ui.dart';

void main() => runApp(
  const KeycapApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      KeycapScreen(
        topBar: const KeycapAppBar(
          title: Text('Books'),
        ),
        body: const KeycapListGroup(
          children: [
            KeycapListTile(
              title: Text('Middlemarch'),
            ),
          ],
        ),
        footer: KeycapButton.accent(
          onPressed: () => showKeycapToast(
            context,
            const Text('Added'),
          ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`KeycapApp` takes the place of `MaterialApp`; for a router there is `KeycapApp.router`. To keep your `MaterialApp`, put a `KeycapHost` in its `builder:`.

`KeycapScaffold` is the frame of an app. It shows the main pages in a row of keys at the bottom of a phone, in a rail from 600 logical pixels wide and in a column at the side from 1024. With `KeycapScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is a `KeycapScreen`: a top bar, the content and a `footer` for its main action. It is at most 1040 wide; give a page with two columns `maxWidth: 1200` and a form 760. Its body scrolls by itself.

Put fields in a `RawForm`. Its `submit()` checks them and shows each error under its field.

## Change the colours

`accent` is the coloured key and `alpha` the plain ones; `modifier` and `background` change the darker keys and the case:

```dart
KeycapApp(
  theme: KeycapThemeData.from(
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
    brightness: Brightness.light,
  ),
  darkTheme: KeycapThemeData.from(
    accent: const Color(0xFF0E7C86),
    alpha: const Color(0xFFE6F1F3),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the keys

`KeycapThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `profile` | The shape of a key: its sides and its top. |
| `strength` | How much of a key shows: `KeycapStrength.full`, `half` or `low`, for rows of small keys. |
| `legend` | Where a label is: `KeycapLegendPlacement.centred`, `topStart` or `bottomStart`. |
| `finish` | The plastic: `KeycapFinish.smooth`, `pbt` with a fine grain, or `abs` with a shine. |
| `backlight` | What shines: the accent key in dark mode, every key, every label or nothing. |
| `wellDepth` | How deep the recesses for fields and lists are. |
| `tabTray` | Whether tabs share one recess and only the chosen one is a key. |
| `sockets` | Whether a key on a card is in a recess of its own. |
| `shapeScheme` | How round the corners are. |
| `glyphs` | Your own icons. |
| `motion` | The animations. `KeycapMotion.off` turns them off. |

Keys side by side take the `strength` of the strongest one. `KeycapKeyLine` does that for a row of your own.

`density` makes keys lower: `RawDensity.comfortable` or `compact`. A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
KeycapButton(
  style: KeycapButton.styleFrom(depth: 0),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:keycap_ui/keycap_parts.dart`.

## Choose the key

`KeycapButton.accent` is for the main action of a page, `KeycapButton` for others and `KeycapButton.modifier` for the less important. `KeycapButton.text` is a label without a key.

Keys don't change under the mouse, as real ones don't. Only the cursor shows what can be pressed.

## On a computer, a tablet and a phone

On a computer keys and fields are 40 high and rows of a menu 36. On a phone and a tablet keys and fields are 48 high and rows of a menu 44. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
KeycapApp(
  device: KeycapDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `RawDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `keycapKeyDecoration` says how a key looks in each state, and `AnimatedKeycapCap` draws it and lets it go down and come up. For what else moves, `theme.motion` has Keycap's springs; `RawMotion.durationOf` and `RawMotion.curveOf` make a duration and a curve of one.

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
    final theme = KeycapTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final face = keycapKeyDecoration(
          theme,
          KeycapKind.alpha,
          states,
          latched: chosen,
        );
        return AnimatedKeycapCap(
          decoration: face,
          walls: keycapWalls(theme, 56),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(color: face.legend),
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
- To say one text in other words and keep all others in the user's language, extend `KeycapLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<KeycapLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A light under the key, or inside a field, shows the focus.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(keycapLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/keycap_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/code/presets/keycap_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/default.md)
- [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/studio.md): A dark grey main key among warm white ones in a stone-grey case, with wide low keys and no light.
- [Arcade](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/arcade.md): Like a gaming keyboard: dark, also in light mode, with a magenta key and magenta light through the labels.
- [Retro](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/retro.md): Like an early computer: tall beige keys with round tops in a grey-beige case, and labels at the top of a key.
- [Low profile](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/low_profile.md): Like a laptop: flat keys in a silver case, a green main key and, in dark mode, white light through every label.
- [Typewriter](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/keycap/typewriter.md): Like a typewriter: round cream keys with nickel rings in a sand-coloured case, and a red main key.

Studio, as an example:

```dart
import 'package:keycap_ui/keycap_ui.dart';

import 'presets/keycap_presets.dart'
    as preset;

KeycapThemeData themeFor(
  Brightness brightness,
) => preset.studioStyle(
  preset.studioPalette(brightness),
  brightness,
);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Classic, Retro, Sage, Rose, Lilac, Ocean. Classic is Keycap’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/code/palettes.dart), to copy into the app.

Retro, as an example:

```dart
import 'package:keycap_ui/keycap_ui.dart';

import 'palettes.dart' as palettes;

KeycapThemeData themeFor(
  Brightness brightness,
) => palettes.keycapColourways
    .firstWhere((p) => p.id == 'retro')
    .theme(brightness);

void main() => runApp(
  KeycapApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Keycap, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/keycap.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Keycap

- [KeycapCap](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapCap-class.html): A raised surface like a key of a keyboard, drawn as `decoration` says, with `child` on top.
- [KeycapValueCap](https://pub.dev/documentation/keycap_ui/latest/keycap_parts/KeycapValueCap-class.html): The small button with the chosen value at the end of a row, for a row of your own.
