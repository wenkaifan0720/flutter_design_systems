# material_expressive_ui

Material 3 Expressive for Flutter, after the AndroidX Compose implementation: buttons that morph on springs, form
fields, pickers, charts and adaptive navigation.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/desktop_light.webp" width="72.7%" alt="Material Expressive on a desktop in light mode: a navigation rail, the book list and the open book's form.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/phone_light.webp" width="25.2%" alt="Material Expressive on a phone in light mode: the book list above a navigation bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Material Expressive on a desktop in dark mode: the same rail, list and form.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/material_expressive_ui/screenshots/phone_dark.webp" width="25.2%" alt="Material Expressive on a phone in dark mode: the book list and the navigation bar.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=material_expressive) · [API
reference](https://pub.dev/documentation/material_expressive_ui/latest/)

## Install

```sh
flutter pub add material_expressive_ui
```

## A first app

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() => runApp(
  const ExpressiveApp(
    title: 'Books',
    home: ExpressiveScaffold(
      topBar: ExpressiveAppBar(title: Text('Books')),
      body: ExpressiveListTile(title: Text('Stoner')),
    ),
  ),
);
```

In the example, `lib/main.dart` is this app with a button that adds books, `lib/shelf.dart` is the app in the pictures
and `lib/gallery.dart` shows every part.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, adaptive shell, scaffold, app bar, navigation bar, rail and drawer, tabs, menu bar, search bar, toolbars, pagination, breadcrumb, steps, splash screen, floating toolbar, docked toolbar |
| Forms | buttons of every kind, floating action button and menu, text fields, one-time code, selects, comboboxes, file upload, checkboxes, radios, switches, segmented buttons, chips, sliders, rating, colour picker, date and time pickers, checkbox group, date-time picker, ruler picker, dial picker |
| Lists and data | list sections and tiles, swipe actions, reorderable lists, disclosure, grid, cards, carousel, timeline, data tables, stats, avatars, media, message bubbles, accordion, message bubble |
| Overlays | dialogs, bottom and side sheets, menus, popovers, tooltips, coach marks, tour |
| Feedback | snackbars, banners, status views, tags, badges, skeletons, progress indicators, meters, pull to refresh |
| Charts | line, area, bar and pie charts, sparklines, scatter chart, heatmap, gauge, stat |

## Colour

`ExpressiveThemeData.baseline(brightness)` is Material's baseline scheme (seed #6750A4); `baseline(brightness, 1)` is
its high-contrast form. `ExpressiveThemeData.from(seed:, brightness:)` grows a scheme from a brand colour in any of
Material's nine variants (`variant:`, `tonalSpot` by default) at a contrast level from -1 to 1 (`contrastLevel:`).
Success and warning stay Baseline's unless `harmonizeStatus: true` pulls them toward the seed; give a green or amber
seed its own with `copyWith(status:)`. `ExpressiveApp(theme:, darkTheme:)` takes one
per brightness, and `brightness:` pins one.

The example's `lib/presets/expressive_presets.dart` has five presets written with the public API (Ledger, Playground,
Reader, Monochrome and Vivid); each preset's style goes over any palette.

## Make it yours

Each of these is a theme value, set with `copyWith`.

- **Corners.** `shapeScheme: RawShapeScheme(corners: RawCornerScale(...))` sets the five steps and a corner `style`: `round`, `continuous`, `bevel`, `notch`, `step` or `concave`. Pills and circles
  stay round. `fullMaxRadius` caps a pill's ends, `stroke` scales outlines and `depth` shadows.
- **Shapes.** Any of Material's 35 shapes goes on a part as a part theme's `shape`:
  `ExpressiveMaterialShapeBorder(ExpressiveMaterialShape.cookie9Sided)`. A press still morphs it.
- **Motion.** `ExpressiveMotion(scheme:)` is `expressive` (springs that overshoot), `standard` or `none`. A
  `RawMotionScope` over the app calms or stops every part, and a part theme's `motion`
  gives one part its own curve.
- **Density and state layers.** `ExpressiveDensity.compact`, `comfortable` or `ExpressiveDensity(horizontal:,
  vertical:)`. `ExpressiveStateLayers` sets the state-layer opacities.
- **Type.** `type: theme.type.copyWith(display:, text:, overrides:)` takes a ui_core `RawTypeface` per role group.
  `ExpressiveTextTheme.robotoFlex` and `ExpressiveTextTheme.jost` come with the package; `overrides` lays a
  `TextStyle` over an `ExpressiveTextRole`.
- **Icons.** `ExpressiveIcon(ExpressiveSymbols.add)` fills its glyph when its part is selected. The theme's `glyphs` maps ui_core's `RawGlyph` roles (back, close, check) to icons.
- **One part.** Every part takes a `style` (`ExpressiveComponentThemeData`), read before its part theme
  (`cardTheme`) and then the theme: colours, shape, padding, sizes, text, elevation, motion
  and more, each by `WidgetState`.
- **Your own values and parts.** `extensions: RawThemeExtensions([...])` carries an app's own tokens on the theme.
  `ExpressivePressable` gives a widget Expressive's press, and `ExpressiveSpringValue` animates a value on the theme's springs.
- **Copying a part.** Copy a component's source into your app and import
  `package:material_expressive_ui/material_expressive_parts.dart`: it exports the drawing and animation helpers and
  the token tables a component reads.

## Good to know

- **The app.** `ExpressiveApp` (and `.router`) is a `WidgetsApp` with Expressive installed. It mounts an `ExpressiveHost`, which `showExpressiveSnackBar` needs; an app that keeps its
  `MaterialApp` puts `ExpressiveHost` in its `builder:`. Its typefaces come with the package and need no setup;
  a widget test that draws text in them (a golden, say) calls `setUpAll(expressiveLoadFonts)`.
- **The shell.** `ExpressiveAppShell` puts its destinations in a navigation bar on a phone, a rail from 600 wide and an
  expanded rail from 1200. `ExpressiveAppShell.branches` gives each destination its own navigator, whose pages keep
  their state: clear a form there after a save.
- **Rows.** `ExpressiveSwipeActions` hides a row's
  actions behind it, so give a desktop row a visible action too.
- **Forms.** `ExpressiveTextField` joins an enclosing `Form` only when it has a `validator`, `onSaved` or
  `autovalidateMode`; without them, `validate()` and `reset()` pass it by. Selects, pickers, radio groups,
  segmented buttons and switch and checkbox rows are not form fields: check their values on save, give each problem to
  `errorText` (wrap a picker in `ExpressiveFormField` for it), and after a save clear the controllers and values
  yourself.
- **Dialogs.** `showExpressiveDialog` returns the chosen `ExpressiveDialogAction`'s `value`, or null when dismissed.
- **Keyboard and touch.** Give icon-only controls a `semanticLabel`. Touch targets are at least 48 dp, and `RawTapTargetScope` raises them.
  For an in-app text size, put a `MediaQuery` text scaler in `ExpressiveApp(builder:)`.
- **Languages.** Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`;
  `flutter_localizations` isn't needed. Roboto Flex covers Latin, Greek and Cyrillic; other scripts fall back to the
  platform's fonts or to `ExpressiveTextTheme.fontFamilyFallback`.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0
and material_color_utilities alone. An app that puts Material or Cupertino widgets under the look gives them their words
itself (`GlobalMaterialLocalizations.delegates` in `ExpressiveApp(localizationsDelegates:)`).

## Licence and notices

The package uses the BSD 3-Clause License. It is an independent implementation of Material 3 Expressive. Its ripple,
iOS page slide and predictive back are copied from Flutter's Material and Cupertino libraries, under Flutter's BSD
license (in `LICENSE`). Roboto Flex
and Jost use the SIL Open Font License 1.1. Material Symbols Rounded and the AndroidX graphics-shapes port use the
Apache License 2.0, and the material_new_shapes port the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
