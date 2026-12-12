# comic_ui

A Flutter design system styled as a printed comic: hard outlines, Bangers lettering, panels on newsprint and speech
balloons, across navigation, forms, lists, overlays and charts.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/desktop_light.webp" width="72.7%" alt="Comic on a 1024 × 768 desktop in light mode: the book list in inked rows beside the open book's form, lettered in capitals on warm newsprint.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/phone_light.webp" width="25.2%" alt="Comic on a 375 × 812 phone in light mode: the book list with coloured status tags in inked rows, above the tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Comic on a 1024 × 768 desktop in dark mode: the same list and form in the night issue's dark inks.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/comic_ui/screenshots/phone_dark.webp" width="25.2%" alt="Comic on a 375 × 812 phone in dark mode: the book list and the tab bar in dark inks.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=comic) · [API
reference](https://pub.dev/documentation/comic_ui/latest/)

## Install

```sh
flutter pub add comic_ui
```

## A first app

```dart
import 'package:comic_ui/comic_ui.dart';

void main() => runApp(
  const ComicApp(
    home: ComicScaffold(
      topBar: ComicAppBar(title: Text('Books')),
      body: ComicListSection(children: [ComicListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

In the example, `lib/main.dart` is this app with a button that adds books, `lib/shelf.dart` is the app in the pictures
and `lib/gallery.dart` shows every part.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, adaptive shell, scaffold, app bar, navigation bar, rail and drawer, tabs, breadcrumb, pagination, page dots, steps, command palette |
| Forms | buttons, icon and split buttons, button groups, text, password, search and number fields, one-time code, selects, checkboxes, radios, switches, segmented buttons, chips, sliders, rating, date and time pickers, calendar, checkbox group, date-time picker, ruler picker, dial picker |
| Lists and data | list sections and tiles, swipe actions, tables, description lists, panels, cards, carousel, avatars, the 12-column grid, accordion, message bubble |
| Comic | speech and thought balloons, captions, bursts, stamps, sound effects, chapter and event panels, covers |
| Overlays | dialogs, bottom and action sheets, menus, popovers, tooltips, hover cards, tour |
| Feedback | toasts, snackbars, tags, badges, banners, empty and error states, skeletons, progress indicators, meters |
| Charts | line, bar, area and pie charts, sparklines, heatmap, gauge, stat |

## Colour

`ComicThemeData.offset(brightness)` is Comic's own palette: process yellow, pink and blue on warm newsprint.
`ComicThemeData.from(primary:, brightness:)` builds a whole theme from a brand colour, deriving readable text,
outlines, status colours and chart series. `ComicThemeData.fromPalette(palette, brightness)` builds one from a
`RawNamedPalette`'s swatches, and `ComicApp(palette:)` takes the palette directly. `copyWith(colors:)` sets every
colour yourself.

```dart
final app = ComicApp(
  theme: ComicThemeData.from(primary: const Color(0xFF1F6FA8)),
  darkTheme: ComicThemeData.from(
    primary: const Color(0xFF1F6FA8),
    brightness: Brightness.dark,
  ),
  home: const ComicScaffold(body: Text('Shelf')),
);
```

The example's `lib/presets/` has five presets written with the public API (Daily strip, Saturday adventure, Studio
press, Manga screentone and Noir pulp); each preset's style goes over any palette.

## Make it yours

Each of these is a theme value, set with `copyWith`.

- **Corners, stroke and depth.** `shapeScheme` starts from `comicShapeScheme` (square corners, a 2.5 stroke, depth
  1).
- **The comic's own marks.** `pen` (`ComicPen`: technical, brush, marker or nib), `screen` (Ben-Day `ComicDots`,
  `ComicLines`, `ComicCrosshatch`, `ComicStipple` or `ComicScreen.flat`), `print` (the offset shadow's direction,
  depth and colour) and `focusForm` (`pop` or `ring`). A balloon's style takes
  `ComicBalloonBorder(form: ComicBalloonForm.cloud)`: rounded, oval, cloud or jagged.
- **Type.** `ComicTypeface(display:, text:)` takes a ui_core `RawTypeface` for each role, with its cap height, so a
  label centres by its capitals.
- **Density and motion.** `ComicDensity.standard`, `.comfortable` or `.compact`. `ComicMotion.none`, or a
  `RawMotionScope` over the app, stops every move.
- **Icons.** `ComicGlyphs` names the Lucide icons the parts draw. The theme's `glyphs` maps ui_core's `RawGlyph` roles (close, chevrons, checks) to your own.
- **One part.** Every part takes a `style` (`ComicStyle`), read before its part theme in `components`
  (`filledButtonStyle`, `listTileStyle`) and then the theme: fill, foreground, side, shape, padding, text style and
  sizes, each by `WidgetState`. `ComicTheme` restyles a subtree.
- **Your own values.** `extensions: RawThemeExtensions([...])` carries an app's own tokens on the theme.
- **Copying a part.** Copy a component into your app, rename it and import `package:comic_ui/comic_parts.dart`: it
  exports the drawing helpers and the token tables a component reads.

## Good to know

- **The app.** `ComicApp` (and `.router`) is a `WidgetsApp` with Comic installed: its light and dark themes,
  its toaster and its page turn. An app that keeps `MaterialApp` puts `ComicHost` in its `builder:`, and
  `comicPageTransitions` in its `ThemeData`'s `pageTransitionsTheme` for Comic's page turn on a `MaterialPageRoute`.
  Its typefaces come with the package and need no setup; a widget test that draws text in them (a golden, say) calls
  `setUpAll(comicLoadFonts)`.
- **The shell.** `ComicAppShell` puts its destinations in a tab bar on a phone, a rail from 600 wide and the top
  bar's links from 1024. `ComicAppShell.branches` keeps a navigator for each destination.
- **Rows.** `ComicListSection` and `ComicList` tell their first row to draw no rule above it; a row's `isFirst`
  overrides that, so a lone `ComicSwitchRow` in a form takes `isFirst: true`. `ComicSwipeActions` hides a row's
  actions behind it, so give a desktop row a visible action too.
- **Forms.** ui_core's `RawForm` checks every field's `validator` on submit. `ComicTextField` and `ComicDateField`
  join it; selects, switches, checkboxes, radio groups, segmented buttons and sliders keep their own `value` and
  `onChanged`: check them on save and give each problem to `errorText`.
- **Dialogs.** `showComicDialog` returns what the pressed button pops, or null when dismissed.
- **Keyboard and touch.** Give icon-only controls a `semanticLabel`. Every control takes at least 40 by 40, and
  `RawTapTargetScope` raises it. For an in-app text size, put a `MediaQuery` text scaler in `ComicApp(builder:)`.
- **Languages.** Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`; `flutter_localizations` isn't
  needed. Bangers and Shantell Sans cover Latin; other
  scripts fall back to the platform's fonts.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.5.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Bangers and Shantell Sans use the SIL Open Font License 1.1. Lucide icons
use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in
`THIRD_PARTY_NOTICES/`.
