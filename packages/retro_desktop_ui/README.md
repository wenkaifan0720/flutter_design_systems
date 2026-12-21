# retro_desktop_ui

Retro Desktop is a design system for Flutter that draws an app as a desktop from the pixel era: square windows with
striped title bars, one-pixel bevels lit from the top left, a pixel font for the chrome and a clear one for the
reading, across a full set of navigation, forms, lists, menus and charts, in two appearances, in light and dark mode, in
its own colours or your brand's.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/desktop_light.webp" width="72.7%" alt="Retro Desktop on a 1024 × 768 desktop in light mode: the menu bar, the book list window beside the open book's form window, square bevelled fields, a default Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/phone_light.webp" width="25.2%" alt="Retro Desktop on a 375 × 812 phone in light mode: the book list in ruled rows with status tags, above the strip of places.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Retro Desktop on a 1024 × 768 desktop in dark mode: the same list and form windows in graphite, a bright indigo highlight.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/retro_desktop_ui/screenshots/phone_dark.webp" width="25.2%" alt="Retro Desktop on a 375 × 812 phone in dark mode: the book list and the strip of places in graphite.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=retro_desktop) · [API
reference](https://pub.dev/documentation/retro_desktop_ui/latest/)

## Install

```sh
flutter pub add retro_desktop_ui
```

## A first app

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() => runApp(
  const RetroDesktopApp(
    home: RetroDesktopScaffold(
      appBar: RetroDesktopAppBar(title: Text('Books')),
      body: RetroDesktopListTile(title: Text('Stoner')),
    ),
  ),
);
```

`RetroDesktopApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `RetroDesktopApp.router` for a router, `locale`,
`builder` and the rest, as `CupertinoApp` does) and Retro Desktop's own: `theme`, `darkTheme`, `palette`, `brightness`
(null follows the device), `density` and `duration`.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with the appearance and Retro Desktop's palette beside two of the app's own.

## What's inside

| Group | Parts |
|---|---|
| App and shell | app, host, theme, animated retro desktop theme, scroll behavior, app shell, scaffold, app bar, back button, page route and more |
| The desk | desktop, window, window scope, window shade, toolbar, tool rule, tool note, desk strip, desk icon, folder grid and more |
| Forms | button, icon button, split button, button group, toggle group, popup button, link, form field, text field, text area, checkbox group, date-time picker, date range field, ruler picker, dial picker and more |
| Lists and data | list section, list tile, list, task row, checklist, reorderable list view, table, data table, list table, description list, accordion, message bubble and more |
| Words and figures | headline, eyebrow, section header, part head, label, text, kbd, amount, big figure, stats and more |
| Overlays | dialog, bottom sheet, sheet, action sheet, menu, menu anchor, popover, tooltip, tour |
| Feedback | snack bar, toaster, banner, alert, tag, badge, flag, linear progress indicator, circular progress indicator, skeleton and more |
| Charts | chart, line chart, bar chart, area chart, pie chart, sparkline, scale bar, span bar, hatch bars, day bars, scatter chart, heatmap, gauge, stat and more |
| Colour | theme data, default palette, colors, palette swatch |

## Colour

Retro Desktop ships one palette, Classic, in light and dark mode: grey windows on a muted indigo desk with an indigo
highlight, and graphite with a bright indigo in dark mode (`RetroDesktopThemeData.classic(brightness)`).

- **Your brand's highlight.** `RetroDesktopThemeData.from(primary:, surface:, brightness:)` derives a whole palette
  from one brand colour.
- **Every colour your own.** Start from `RetroDesktopThemeData.classic(brightness).colors` and `copyWith` the desk,
  the paper, the text and the highlight; `RetroDesktopThemeData(colors:)` wears them.

```dart
final app = RetroDesktopApp(
  theme: RetroDesktopThemeData.from(
    primary: const Color(0xFF00626F),
    brightness: Brightness.light,
  ),
  darkTheme: RetroDesktopThemeData.from(
    primary: const Color(0xFF5FD3E0),
    brightness: Brightness.dark,
  ),
  home: const RetroDesktopScaffold(body: Text('Shelf')),
);
```

## Make it yours

Everything the look draws is a setting with the look's own as its default: an app changes what it likes and keeps the
rest.

- **Light and dark.** `RetroDesktopApp(brightness:)` left null follows the device; `Brightness.light` or
  `Brightness.dark` pins it.
- **Appearance.** `RetroDesktopAppearance.platinum` (the default: rounded push buttons, a dark outline and a soft
  bevel, a pinstriped title bar with the title centred, a ring in the accent for focus, the wristwatch while busy) or
  `.chisel` (square, a two-step bevel that turns in when pressed, a solid title band with its buttons at the end, a
  dotted rectangle for focus, the hourglass while busy).
- **Signature options.** On the theme, each over the appearance's: `desktop` (`RetroDesktopPattern.dither`,
  `.solid()`, `.checker`, `.bricks`, `.weave`, a `.bitmap` of your own rows or a tiled `.image`), `titleBar`
  (pinstripes, band, gradient, dither or plain; the title centred or at the start; boxes or buttons), `bevel` (depth,
  hard or soft, in on press), `busy` (wristwatch or hourglass), `scrollArrows` (split, together or none), `strokes`
  (the line widths), `focus` (any width, gap and colour, outside or inside, dotted) and `shapes`.
- **Type.** A theme's `typeface` sets other typefaces for a brand or a script the bundled ones lack, each a
  `RawTypeface` (`RawTypeface(family: 'Brand', capHeight: .7)`; its `fallback` reaching every style).
- **One part, or one subtree.** Each part has a theme on `RetroDesktopThemeData` (`buttonTheme`, `textFieldTheme`,
  `tableTheme`, `treeTheme`, `scrollThumbTheme` and the rest, through `copyWith`) and a `style:` of its own, both a
  `RetroDesktopStyle`.
- **Copying a part.** To change a part beyond its style, copy its file from `lib/src/retro_desktop/` into your app,
  rename its class and import `package:retro_desktop_ui/retro_desktop_parts.dart`, the shared helpers, in place of its
  sibling imports.

## Surfaces

A part can read what holds it. `RetroDesktopWindowScope.maybeOf(context)` gives the window it stands in (active,
compact), null outside one; `RetroDesktopInnerOutline.maybeOf(context)` the inner outline of the surface it sits
flush in; `RetroDesktopRowGround.maybeOf(context)` the paper a list box's rows stand on, null on the window's face.
A window inside another window's body is drawn inactive, rows take their group's inner corners on its first and last
rows, and bare media meets a card's top corners. That is a choice, `RetroDesktopMerge`: `separate` stands a part as
it does alone. Choose it for a subtree or one part (`RetroDesktopMergeScope`), or by kind in the theme. An app's own
host publishes itself with the same widgets, and the parts inside keep to it as to the look's own:

```dart
RetroDesktopThemeData.classic().copyWith(
  merges: const RetroDesktopMerges(byKind: {RetroDesktopWindow: RetroDesktopMerge.separate}),
);

RetroDesktopInnerOutline(
  outline: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
  child: RetroDesktopListTile(title: const Text('Inbox')),
)
```

## Good to know

- **Imports.** `package:retro_desktop_ui/retro_desktop_ui.dart` holds every part and re-exports Flutter's widgets and
  the ui_core types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:retro_desktop_ui/retro_desktop_parts.dart` carries what a
  part is built from, for parts of your own.
- **The app and the host.** `RetroDesktopApp` is the one mount: `RetroDesktopHost` (the light and dark themes, the
  palette, the desk's colour under the pages and the notices, which stand over the app above its bars), Retro
  Desktop's page change, its scroll bar (`RetroDesktopScrollBehavior`: one bar to a scroll view, the theme's, and no
  glow or stretch), ui_core's localizations, the direction of the app's language and the Material and Cupertino
  localizations a text field's menu reads.
- **The shell.** `RetroDesktopAppShell` puts its destinations in a strip at a phone's foot and, from 1024 wide, in the
  menu bar across the top with the app's `brand` at its start.
- **Pages and rows.** A `RetroDesktopScaffold` is an app bar and a body that stands in a window on the desktop from
  1024 wide and fills the screen under the bar on a phone.
- **Forms.** Retro Desktop has no form widget of its own: ui_core's `RawForm` checks every field's `validator` on
  submit, as Flutter's `Form` does.
- **Dialogs and notices.** A `RetroDesktopDialog` is a modal window that stands in place as it opens.
- **Touch and motion.** Every control takes at least 40 by 40 under a finger (ui_core's minimum, or the app's
  `RawTapTargetScope`), and the desk's rows and buttons stand at least 40 tall under a pointer.
- **Languages and right to left.** In a right-to-left locale every part mirrors, digits keeping their order. Give
  `RetroDesktopApp` `supportedLocales: RawWidgetsLocalizations.supportedLocales`: it loads the labels every look shares
  (Cancel, Close, Today) in ui_core's 30 languages, Retro Desktop's own (a pager's name, a stepper's More and Less)
  with its dates and numbers in the app's locale, and the direction of the app's language, so no
  `flutter_localizations` is needed; an app's own `localizationsDelegates` come first and win.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core
^3.7.0 and lucide_icons_flutter. An app with Material or Cupertino widgets of its own gives their words itself,
as the 5.0.0 changelog shows.

## Licence and notices

The package uses the BSD 3-Clause License. Jersey 15, Atkinson Hyperlegible Next and Atkinson Hyperlegible Mono use
the SIL Open Font License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT
license. Full notices are in `THIRD_PARTY_NOTICES/`.
