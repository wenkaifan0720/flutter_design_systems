# Material 3 Expressive

A design system for Flutter based on Google's Material 3 Expressive: large shapes, heavy text and buttons that change shape when pressed. Size and shape say what matters most. It suits an Android app, or any app that should feel lively.

General: for apps that follow an established design language.

Not affiliated with or endorsed by Google.

- Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui)
- Source: [packages/material_expressive_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/material_expressive_ui)
- A whole app in it, a team planner: [site/study/material_expressive_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/material_expressive_ui)

## Add the package

```sh
flutter pub add material_expressive_ui
```

It needs Flutter 3.47.0 or later and runs on Android, iOS, web, macOS, Windows and Linux.

The package carries a skill for coding agents. With it an agent picks the right components, uses their real names and keeps to the design system.

```sh
dart run skills@ get --skill material-expressive-ui-screens
```

If your app has no folder for your agent yet, add `--agent` with its name: `claude`, `cursor`, `codex` or another that the command lists.

## First app

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() => runApp(
  const ExpressiveApp(home: BooksPage()),
);

class BooksPage extends StatelessWidget {
  const BooksPage({super.key});

  @override
  Widget build(BuildContext context) =>
      ExpressiveScaffold(
        topBar: const ExpressiveAppBar(
          title: Text('Books'),
        ),
        body: const ExpressiveListTile(
          title: Text('Middlemarch'),
        ),
        footer: ExpressiveFilledButton(
          onPressed: () =>
              showExpressiveSnackBar(
                context,
                'Added',
              ),
          child: const Text('Add a book'),
        ),
      );
}
```

## Build an app

`ExpressiveApp` takes the place of `MaterialApp`; for a router there is `ExpressiveApp.router`. To keep your `MaterialApp`, put an `ExpressiveHost` in its `builder:`.

`ExpressiveAppShell` is the frame of an app. It shows the main pages in a bar at the bottom of a phone, in a rail from 600 logical pixels wide and in a rail with labels from 1200. With `ExpressiveAppShell.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

Each page is an `ExpressiveScaffold`. Its body scrolls by itself, so a `Row` in it can't stretch to the height of the page. A page's main action is its `floating` button, or in the `footer` of a form.

`ExpressiveSwipeActions` hides a row's actions behind it, so give people with a mouse a button for them too.

`ExpressiveTextField` takes part in a `Form` when it has a `validator`. For other controls, check the value when the form is sent and give the error as `errorText`; for a picker, to an `ExpressiveFormField` around it.

## Change the colours

One colour makes a whole scheme, as in Material:

```dart
ExpressiveApp(
  theme: ExpressiveThemeData.from(
    seed: const Color(0xFF1F6FA8),
    brightness: Brightness.light,
  ),
  darkTheme: ExpressiveThemeData.from(
    seed: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`variant` changes how strong the colours are: `ExpressiveSchemeVariant.tonalSpot`, the default, is calm, `vibrant` is the strongest and `neutral` is mostly grey. There are nine, with Material's names. `contrastLevel` goes from -1 to 1. The colours for success and warning don't change, unless `harmonizeStatus` is true.

## Change the rest

`ExpressiveThemeData.copyWith` takes these for the whole app:

| Value | What it changes |
| --- | --- |
| `motion` | `ExpressiveMotion(scheme:)`: `expressive`, which bounces a little, `standard` or `none`. |
| `shapeScheme` | The corners: how large they are, and their form, which is round, cut off, notched or stepped. |
| `density` | How tall controls are: `ExpressiveDensity.comfortable` or `compact`. |
| `type` | The text styles. `ExpressiveTextTheme.robotoFlex` and `jost` come with the package. |
| `glyphs` | Your own icons. |

A component's `style` changes only that component. In the theme, a style changes all components of its kind. Any of the 35 shapes can be a component's, and it still changes when it is pressed:

```dart
ExpressiveFilledButton(
  style: const ExpressiveComponentThemeData(
    shape: WidgetStatePropertyAll(
      ExpressiveMaterialShapeBorder(
        ExpressiveMaterialShape.cookie9Sided,
      ),
    ),
  ),
  onPressed: save,
  child: const Text('Save'),
)
```

To change more, copy a component's source into your app. What it is drawn with is in `package:material_expressive_ui/material_expressive_parts.dart`.

## On a computer, a tablet and a phone

There is no setting for the device: Google has one set of sizes, and the width of the window decides the rest, such as a bar or a rail. Only fields are lower on a computer, 48 and not 56.

## Make a component of your own

`ExpressivePressable` is the press area and the surface in one: it changes its shape and its colour in each state, with Material's ripple and focus ring. For what else moves, `ExpressiveSpringTween` moves a value on one of the springs that `ExpressiveMotionKey` names.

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
    final theme = context.expressiveTheme, c = theme.colors;
    final off = onPressed == null;
    return ExpressivePressable(
      onPressed: onPressed,
      role: ExpressivePressRole.toggle,
      selected: chosen,
      shapes: ExpressivePressShapes(
        shape: theme.shapes.large,
        pressed: theme.shapes.small,
      ),
      motion: ExpressiveMotionKey.fastSpatial,
      color: off
          ? c.onSurface.withValues(alpha: .1)
          : chosen
          ? c.primary
          : c.surfaceContainerHigh,
      contentColor: off
          ? c.onSurface.withValues(alpha: .38)
          : chosen
          ? c.onPrimary
          : c.onSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(seat, style: theme.type.titleMedium),
      ),
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `ExpressiveLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<ExpressiveLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A ring around the control shows the focus.
- Roboto Flex has Latin, Greek and Cyrillic letters. Other scripts take the typefaces of the device.
- The area that takes a tap is at least 48 by 48, as in Material; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(expressiveLoadFonts)`.

## Style presets

Default is how the package looks without a preset. The others are Dart code to copy into the app: [`presets/expressive_presets.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/code/presets/expressive_presets.dart). Each link leads to one of them.

- [Default](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/default.md)
- [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/ledger.md): For work: small corners, thin outlines on cards and rows, less space between rows and calm animations.
- [Playground](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/playground.md): The largest corners, more space between rows, the typeface Jost, and avatars in the shape of a clover.
- [Reader](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/reader.md): For long texts: smaller corners, calm animations, light headings and more space between lines.
- [Monochrome](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/monochrome.md): Only black, white and greys, with small square corners, headings in Jost and black for what is selected.
- [Vivid](https://wenkaifan0720.github.io/flutter_design_systems/docs/presets/material_expressive/vivid.md): Strong orange, rounder corners, heavy headings, and buttons and avatars in the shape of a cookie.

Ledger, as an example:

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'presets/expressive_presets.dart'
    as preset;

ExpressiveThemeData themeFor(
  Brightness brightness,
) => preset.ledgerStyle(
  preset.ledgerColors(brightness),
);

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Palettes

Baseline, Slate, Bloom, Grove, Ember, Tide. Baseline is Material 3 Expressive’s own. The others are in [`palettes.dart`](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/code/palettes.dart), to copy into the app.

Slate, as an example:

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palettes.dart' as palettes;

ExpressiveThemeData themeFor(
  Brightness brightness,
) => palettes.expressivePalettes
    .firstWhere((p) => p.id == 'slate')
    .theme(brightness);

void main() => runApp(
  ExpressiveApp(
    theme: themeFor(Brightness.light),
    darkTheme: themeFor(Brightness.dark),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Material 3 Expressive, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/material_expressive.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `filter-editor`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `month-picker`, `time-picker`, `time-range-picker`, `date-time-picker`, `calendar`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `table-of-contents`, `step-progress`, `page-dots`, `menu-bar`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `data-grid`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `timeline`, `chat-bubble`, `go-to-row`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `popover`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Material 3 Expressive

- [ExpressiveMaterialShapeBorder](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveMaterialShapeBorder-class.html): One of Material's special shapes as a border, for a picture.
- [ExpressiveShapes](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveShapes-class.html): The shapes of a theme, one for each step of its corners.
