# Frosted Glass

A glassmorphic design system for Flutter: panels of frosted glass with bright edges over a softly coloured background, and one solid button. Numbers are set large, and the solid button is for the main action. It suits an app with few things on a page and a calm look, such as money, weather or health.

General: for apps that follow an established design language.

- Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui)
- Source: [packages/frosted_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/frosted_ui)
- A whole app in it, a team planner: [site/study/frosted_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/frosted_ui)

## Add the package

```sh
flutter pub add frosted_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill frosted-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:frosted_ui/frosted_ui.dart';

void main() => runApp(
  const FrostedApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      FrostedScaffold(
        topBar: const FrostedAppBar(
          title: Text('Books'),
        ),
        body: const FrostedListTile(
          title: Text('Middlemarch'),
        ),
        footer: FrostedButton(
          onPressed: () =>
              showFrostedSnackBar(
                context,
                const Text('Added'),
              ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`FrostedApp` takes the place of `MaterialApp`; for a router there is `FrostedApp.router`. To keep your `MaterialApp`, put a `FrostedHost` in its `builder:`.

`FrostedAppShell` is the frame of an app. It shows the main pages in a floating bar at the bottom of a phone and in a sidebar from 1024 logical pixels wide. Each of them keeps the pages that were opened from it.

Each page is a `FrostedScaffold`: a top bar, the content and a `footer` for its buttons. `maxWidth` holds all three to one column. Its body scrolls by itself, so a `Row` in it can't stretch to the height of the page.

`FrostedTextFormField` takes part in Flutter's `Form` and shows its error under the field.

## Change the colours

Make a theme from one accent colour, for light and for dark mode:

```dart
FrostedApp(
  theme: FrostedThemeData.from(
    accent: const Color(0xFF00834A),
    brightness: Brightness.light,
  ),
  darkTheme: FrostedThemeData.from(
    accent: const Color(0xFF00834A),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

## Change the glass

`FrostedThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `thickness` | How much the glass blurs and how milky it is, from `FrostedGlassThickness.ultraThin` to `ultraThick`. |
| `backdrop` | What is behind the glass: `FrostedBackdrop.dawn()`, `night()`, `plain(color)`, `image(provider)` or `decoration(decoration)`. |
| `shapeScheme` | How round the corners are. |
| `device` | Whether controls have the sizes for a computer or the larger ones for a phone and a tablet. |
| `density` | How tall controls are: `FrostedDensity.standard`, `comfortable` or `compact`. |
| `typeface`, `displayTypeface` | Your own typefaces, for text and for titles. |
| `motion` | The animations. `FrostedMotion.still` turns them off. |
| `components` | A style for every component of one kind. |

A component's own `style` changes that one. On a card, glass is a little brighter and doesn't blur again; To draw it as on the page, put it in a `FrostedMergeScope` with `merge: FrostedMerge.separate`.

To change more, copy a component's source into your app. What it is drawn with is in `package:frosted_ui/frosted_parts.dart`.

## Keep pages fast

The panels of a page share one blur, so many cards cost little more than one. Put rows in one `FrostedListSection` rather than in a card each. Every bar, menu and sheet over the page adds a blur of its own.

For a panel of your own use a `FrostedSurface`. A browser blurs a `BackdropFilter` again in every frame.

## On a computer, a tablet and a phone

On a computer controls are 36 high. On a phone and a tablet they are 44 high. That comes by itself. `device` sets one of the two for the whole app, here the larger one for a till or a screen on a wall, where a mouse gets the larger sizes too:

```dart
FrostedApp(
  device: FrostedDevice.mobile,
  home: const HomePage(),
)
```

For a part of a page, set `device` in a theme around it. A `density` in the theme, such as `FrostedDensity.comfortable`, sets the sizes whatever the device is. A phone's browser is a phone, and a narrow window on a computer is still a computer's. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Make a component of your own

`FrostedPressable` makes any widget a button that gets a little smaller when pressed and clearer with the keyboard focus, as Frosted's components do. `FrostedSurface` draws the glass. For what else moves, `FrostedMotion.of(context)` has the durations and their curve.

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
    final theme = context.frostedTheme;
    final ink = onPressed == null
        ? theme.colorScheme.textTertiary
        : theme.colorScheme.textPrimary;
    return FrostedPressable(
      onPressed: onPressed,
      selected: chosen,
      radius: 18,
      child: FrostedSurface(
        material: chosen ? FrostedMaterial.slab : FrostedMaterial.pane,
        borderRadius: BorderRadius.circular(18),
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (chosen)
              IconTheme.merge(
                data: IconThemeData(size: 16, color: ink),
                child: const FrostedGlyph(RawGlyph.check),
              ),
            Text(seat, style: theme.textTheme.titleMedium.copyWith(color: ink)),
          ],
        ),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `FrostedLocalizationsEn` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<FrostedLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- The glass of a focused control clears and its edge lights up.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(frostedLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/frosted_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/code/presets/frosted_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/default.md)
- [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/studio.md): For work: a plain background, compact controls, smaller corners, one typeface and fast animations.
- [Wallpaper](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/wallpaper.md): The thickest glass over a picture, with tall controls, rounder corners and the typeface Bricolage.
- [Porcelain](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/porcelain.md): Solid panels on a plain background, in porcelain blue, with smaller corners and outlined fields and chips.
- [Thick glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/thick.md): Thick glass with a fine grain and a soft edge, and tall controls that stand out more.
- [Clear](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/frosted/clear.md): The thinnest glass with a bright edge over soft colours, with small checkboxes and slim controls.

Studio, as an example:

```dart
import 'package:frosted_ui/frosted_ui.dart';

import 'presets/frosted_presets.dart'
    as preset;

FrostedThemeData themeFor(
  Brightness brightness,
) => preset.studioStyle(
  preset.quartzPalette(brightness),
);

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Opal, Quartz, Garnet, Glacier, Jade, Copper. Opal is Frosted Glass’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/code/palettes.dart), to copy into the app.

Quartz, as an example:

```dart
import 'package:frosted_ui/frosted_ui.dart';

import 'palettes.dart' as palettes;

FrostedThemeData themeFor(
  Brightness brightness,
) => palettes.frostedPalettes
    .firstWhere((p) => p.id == 'quartz')
    .theme(brightness);

void main() => runApp(
  FrostedApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Frosted Glass, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/frosted.md`. In place of `<component>` stands one of: `button`, `icon-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Frosted Glass

- [FrostedBackdropView](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedBackdropView-class.html): Draws a `backdrop`, or the theme's when that is null.
- [FrostedPanel](https://pub.dev/documentation/frosted_ui/latest/frosted_parts/FrostedPanel-class.html): The panel of thick glass on which menus, popovers and lists open.
